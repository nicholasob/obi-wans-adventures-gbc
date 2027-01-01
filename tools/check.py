"""The project check.

python tools/check.py                check every item and list all failures, closest first
python tools/check.py ITEM ...       check just these items, with details (BB:AAAA or label)
python tools/check.py --file FILE    check the items defined in one source file, with details
python tools/check.py --show ITEM    compare both versions side by side
python tools/check.py --draft FILE   use FILE in place of src/<same path below build/NAME/src> for this run
python tools/check.py --controls     test the check with good cases and planted mistakes
python tools/check.py --write        check everything and update docs/items.tsv

An item is everything from one global ROM label to the next. Its bytes must equal the original. It is then
  done      its source is readable: see problems() for the rules
  open      the bytes match but the source still breaks a rule
  external  the values come from the original ROM, through build/assets or tools/content.py
  differs   the bytes do not match
"""
import argparse
import collections
import os
import pathlib
import re
import shutil
import sys
import tempfile

import content
import rename
from build import BuildError, build
from dis import decode, offset
from extract import ROOT, manifest, original

ITEMS = ROOT / "docs" / "items.tsv"
COLUMNS = ["id", "size", "kind", "name", "file", "status", "owner"]
LABEL = re.compile(r"^([A-Za-z_]\w*):{1,2}(?:\s|$)")
# Names made from an address by the first pass.
PLACEHOLDER = re.compile(r"\b(?:Func|Data|Asset)_[0-9a-f]{2}_[0-9a-f]{4}\b|\.x[0-9a-f]{4}\b|\bw(?:[1-7X]_)?[0-9A-F]{4}\b"
                         r"|\bh[0-9A-F]{2}\b|\bv[89][0-9A-F]{3}\b")
RAW = re.compile(r"\[\$[0-9a-f]{4}\]|\[\$ff[0-9a-f]{2}\]|\b(?:call|jp|jr)\b[^;]*\$[0-9a-f]+|\bld (?:bc|de|hl|sp), \$[4-9a-f][0-9a-f]{3}\b", re.I)
LOW = re.compile(r"\bld (?:bc|de|hl), \$(?:01[5-9a-f]|0[2-9a-f]|[1-3][0-9a-f])[0-9a-f]+\b", re.I)
HALF = re.compile(r"\bld (?:h, \$(?:0[1-9a-f]|[1-9cd][0-9a-f])|d, \$(?:[4-9cd][0-9a-f]))\b", re.I)
OFFSET = re.compile(r"\b(?:call|jp|jr)\b.*[+-] *\$?\d", re.I)
BANKNUMBER = re.compile(r"^ld a, \$[0-9a-f]+$", re.I)
RAWDW = re.compile(r"\bdw\b.*\$[4-7c-d][0-9a-f]{3}\b", re.I)
INCBINS = {"raw": "assets/{}", "lzss": "gen/{}.lz", "2bpp": "gen/{}.2bpp", "2bpp+lzss": "gen/{}.2bpp.lz"}
DATA = re.compile(r"^(db|dw|dbw|bigdw|instrument_map|rest|play|note|loop|inst_\w+|room_entry|lane_stop|pattern_end|sprite_frame|sprite_piece|raster_span|room_desc|raster_header|tiles|spawn_entry|waypoint|anim_entry|dl|ds|incbin|farptr)\b", re.I)
DIRECTIVE = re.compile(r"^(rept|for|endr|macro|endm|if|elif|else|endc|def|redef|assert|static_assert|section|include|load|endl|align|pushs|pops|charmap|setcharmap|newcharmap|pushc|popc|union|nextu|endu|println|export|purge|opt|rsreset|rsset|shift|break|fatal|warn)\b", re.I)


def code_of(line):
    """Drop the comment and blank out strings."""
    line = re.sub(r'"(?:\\.|[^"\\])*"', lambda m: '"' + "_" * (len(m[0]) - 2) + '"', line)
    return line.split(";", 1)[0].strip()


def read_sources(src):
    """Return {label: {file, lines, comment}} for the global labels of every source file."""
    found = {}
    for path in sorted(src.rglob("*.asm")):
        if path.name == "ram.asm":
            continue
        rel = path.relative_to(src).as_posix()
        current, note, ram = None, [], False
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            # Code that runs in RAM keeps its RAM labels inside the ROM item it is copied from.
            ram = not line.startswith("ENDL") and (ram or line.startswith("LOAD"))
            m = not ram and LABEL.match(line)
            if m:
                if m[1] in found:
                    raise BuildError(f"duplicate label {m[1]}")
                current = found[m[1]] = {"file": rel, "line": number, "lines": [], "comment": list(note)}
                note = [line.split(";", 1)[1]] if ";" in line else []
                current["comment"] += note
                note = []
                rest = line[m.end():].strip()
                if rest and not rest.startswith(";"):
                    current["lines"].append((number, rest))
                continue
            if line.startswith(";"):
                note.append(line[1:])
            elif line.strip():
                note = []
            if line.startswith("SECTION"):
                current = None
            if current is not None:
                current["lines"].append((number, line))
    return found


def rom_symbols(sym):
    out = []
    for line in sym.read_text().splitlines():
        m = re.match(r"([0-9a-f]{2}):([0-9a-f]{4}) ([\w]+)$", line)
        if m and int(m[2], 16) < 0x8000:
            out.append((int(m[1], 16), int(m[2], 16), m[3]))
    return sorted(out)


def sections(path):
    """Return [(first ROM offset, end, name)] from the linker map."""
    out, bank = [], None
    for line in path.read_text().splitlines():
        m = re.match(r"(ROM0|ROMX|VRAM|SRAM|WRAM0|WRAMX|OAM|HRAM) bank #(\d+)", line)
        if m:
            bank = int(m[2]) if m[1] in ("ROM0", "ROMX") else None
        m = re.match(r'\s+SECTION: \$([0-9a-f]{4})(?:-\$([0-9a-f]{4}))? \(\$([0-9a-f]+) bytes?\) \["(.*)"\]', line)
        if m and bank is not None and int(m[3], 16):
            start = offset(bank, int(m[1], 16))
            out.append((start, start + int(m[3], 16), m[4]))
    return sorted(out)


def problems(item, known_code, assets):
    """List what keeps a matching item from being done."""
    out, code, data = [], 0, 0
    # CopyTilesAt9000 names a fixed place, CallBank02_5bf1 only repeats an address.
    if PLACEHOLDER.search(item["name"]) or re.search(r"\d(?=\d*[a-f])[0-9a-f]{3}$", item["name"]):
        out.append("placeholder name")
    if not any(re.search(r"[A-Za-z]{3}", c) for c in item["comment"]):
        out.append("no description")
    if any(PLACEHOLDER.search(x) for x in item["comment"] + [line.partition(";")[2] for _, line in item["lines"]]):
        out.append("placeholder name in a comment")
    names, before = collections.Counter(), ""
    for number, line in item["lines"]:
        text = code_of(line)
        m = re.match(r"^\.\w+:?:?", text)
        if m:
            names.update(PLACEHOLDER.findall(m[0]))
            text = text[m.end():].strip()
        names.update(x for x in PLACEHOLDER.findall(text) if x != item["name"])
        if not text:
            continue
        constant = re.search(r";.*\bconstant\b", line)
        if re.match(r"incbin\b", text, re.I):
            path = re.search(r'incbin\s+"([^"]*)"', line, re.I)
            item["external"] = True
            if not path or path[1] not in assets:
                out.append(f"line {number}: INCBIN of an undeclared file")
        if DATA.match(text):
            data += 1
            if "STARTOF" in text or RAWDW.search(text) and not constant:
                out.append(f"line {number}: possible pointer as a number")
            if known_code and not re.search(r";.*\w", line) and not re.match(r"ds\b", text, re.I):
                out.append(f"line {number}: unexplained data in code")
        elif not DIRECTIVE.match(text):
            code += 1
            if RAW.search(text) and not constant:
                out.append(f"line {number}: address as a number")
            if LOW.search(text) and not constant:
                out.append(f"line {number}: a label or a constant? Use the label, or a comment with the word constant")
            if HALF.search(text) and not constant:
                out.append(f"line {number}: high byte of an address? Use HIGH(label), or a comment with the word constant")
            if "STARTOF" in text:
                out.append(f"line {number}: section start plus a number, use a label")
            if OFFSET.search(text):
                out.append(f"line {number}: jump to a label plus a number, give the target a label")
            if (text == "set_rom_bank" or re.match(r"ldh? \[[\w.]*Bank\b", text)) and BANKNUMBER.match(before):
                out.append(f"line {number}: bank as a number, use BANK()")
            before = "" if constant else text
    if code and item.get("external"):
        out.append("code together with data from the ROM, give the data its own label")
    if known_code and not code:
        out.append("code replaced by data")
    if names:
        out.append(f"{len(names)} placeholder references: {' '.join(sorted(names)[:6])}{' ...' if len(names) > 6 else ''}")
    item["kind"] = "asset" if item.get("external") else "code" if code or known_code else "data"
    return out


def inventory():
    if not ITEMS.exists():
        return {}
    lines = ITEMS.read_text(encoding="utf-8").splitlines()
    return {row.split("\t")[0]: dict(zip(COLUMNS, row.split("\t"))) for row in lines[1:]}


def evaluate(src, work, rom):
    """Fill in SRC, a private copy, build it into WORK and return (items in ROM order, built ROM)."""
    try:
        from_rom = content.fill_tree(src, rom)
    except content.ContentError as error:
        raise BuildError(str(error)) from None
    out = build(work / "check.gbc", src)
    built = out.read_bytes()
    if len(built) != len(rom):
        raise BuildError(f"the ROM has {len(built)} bytes instead of {len(rom)}")
    source, old, assets = read_sources(src), inventory(), {INCBINS[row[3]].format(row[0]) for row in manifest()}
    spans, symbols = sections(out.with_suffix(".map")), rom_symbols(out.with_suffix(".sym"))
    starts = collections.OrderedDict()
    for bank, address, name in symbols:
        if name not in source:
            raise BuildError(f"label {name} not found in a source file")
        starts.setdefault(offset(bank, address), (bank, address, []))[2].append(name)
    items, covered = [], 0
    for first, end, section in spans:
        inside = [o for o in starts if first <= o < end]
        if not inside or inside[0] != first and first != 0:
            raise BuildError(f"section {section} does not begin with a label")
        covered += end - first
        for o, stop in zip(inside, inside[1:] + [end]):
            bank, address, names = starts[o]
            key = f"{bank:02x}:{address:04x}"
            entry = {"lines": [], "comment": []}
            for name in names:
                entry["lines"] += source[name]["lines"]
                entry["comment"] += source[name]["comment"]
            entry.update(id=key, offset=o, size=stop - o, name=names[0], file=source[names[0]]["file"])
            entry["owner"] = old.get(key, {}).get("owner", "")
            entry["external"] = bool(from_rom & set(names))
            entry["problems"] = problems(entry, old.get(key, {}).get("kind") == "code", assets)
            if old.get(key, {}).get("kind") == "asset" and entry["kind"] != "asset":
                entry["problems"].append("game data written into the source, take it from the ROM (tools/content.py)")
            bad = [i for i in range(o, stop) if built[i] != rom[i]]
            entry["bad"] = bad
            entry["status"] = ("differs" if bad else "external" if entry["kind"] == "asset" and not any("undeclared" in p or "code together" in p for p in entry["problems"])
                               else "open" if entry["problems"] else "done")
            items.append(entry)
    # A macro belongs to no item, so the include files are looked at here.
    for path in sorted(src.rglob("*.inc")):
        lines = list(enumerate(path.read_text(encoding="utf-8").splitlines(), 1))
        wrong = path.name != "hardware.inc" and problems({"name": path.stem, "comment": [" macros"], "lines": lines}, False, assets)
        if wrong:
            items.append({"id": path.name, "offset": 0, "size": 0, "name": path.stem, "file": path.relative_to(src).as_posix(), "owner": "",
                          "kind": "code", "problems": wrong, "bad": [], "status": "open", "lines": [], "comment": []})
    # Bytes outside every section are linker fill and must be zero in both.
    inside = bytearray(len(rom))
    for first, end, _ in spans:
        inside[first:end] = b"\1" * (end - first)
    fill = [i for i in range(len(rom)) if not inside[i] and built[i] != rom[i]]
    if fill:
        items.append({"id": "fill", "offset": fill[0], "size": len(fill), "name": "linker fill", "file": "", "owner": "", "kind": "data",
                      "problems": [], "bad": fill, "status": "differs", "lines": [], "comment": []})
    return items, built, len(rom) - covered


def summary(items, fill, scope):
    print(f"{scope}: {len(items)} items, {sum(i['size'] for i in items)} bytes, {fill} bytes of zero fill outside them")
    for kind in ("code", "data", "asset"):
        rows = [i for i in items if i["kind"] == kind]
        parts = []
        for status in ("done", "open", "external", "differs"):
            some = [i for i in rows if i["status"] == status]
            if some:
                parts.append(f"{len(some)} {status} ({sum(i['size'] for i in some)} bytes)")
        print(f"  {kind:5} {len(rows):5} items  {', '.join(parts)}")


def describe(item, rom, built):
    print(f"{item['id']} {item['name']} [{item['kind']}, {item['size']} bytes, {item['file']}] {item['status']}")
    for text in item["problems"]:
        print(f"    {text}")
    if item["bad"]:
        o = item["bad"][0]
        print(f"    first difference at ROM offset {o:06x}: expected {rom[o:o + 8].hex()} got {built[o:o + 8].hex()}, {len(item['bad'])} bytes differ")


def show(item, rom, built):
    a = b = item["offset"]
    end = a + item["size"]
    while a < end or b < end:
        left = decode(rom, a) if a < end else ("", 0)
        right = decode(built, b) if b < end else ("", 0)
        same = rom[a:a + left[1]] == built[b:b + right[1]]
        print(f"{a & 0x3fff | (0x4000 if a > 0x3fff else 0):04x} {rom[a:a + left[1]].hex():8}{left[0]:28}{' ' if same else '|'} "
              f"{built[b:b + right[1]].hex():8}{right[0]}")
        a += left[1] or 1
        b += right[1] or 1


def write(items):
    old = inventory()
    new = {i["id"]: i for i in items}
    print("new items:", " ".join(sorted(new.keys() - old.keys())[:40]) or "none")
    print("merged items:", " ".join(sorted(old.keys() - new.keys())[:40]) or "none")
    lost = [k for k in old if k in new and old[k]["status"] == "done" and new[k]["status"] != "done"]
    if lost:
        print("no longer done:", " ".join(lost))
    rows = ["\t".join(COLUMNS)]
    for i in items:
        rows.append("\t".join([i["id"], f"{i['size']:x}", i["kind"], i["name"], i["file"], i["status"], i["owner"]]))
    temp = ITEMS.with_suffix(".tmp")
    temp.write_text("\n".join(rows) + "\n", encoding="utf-8", newline="\n")
    os.replace(temp, ITEMS)


def overlay(work, drafts):
    """Copy src/ and put each draft over the file with the same path below its own src/ directory."""
    src = work / "src"
    shutil.copytree(ROOT / "src", src)
    for draft in map(pathlib.Path, drafts):
        parts = draft.resolve().parts
        if "src" not in parts:
            sys.exit(f"{draft}: keep a draft below a directory named src, such as build/NAME/src/objects/crate.asm")
        rel = pathlib.Path(*parts[len(parts) - parts[::-1].index("src"):])
        if not draft.is_file():
            sys.exit(f"{draft}: no such file")
        if not (src / rel).exists():
            print(f"note: {rel.as_posix()} is a new file")
        (src / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(draft, src / rel)
    # A draft's names.tsv and ram.tsv lie beside its src/. Apply them, so that files outside the draft follow its renames.
    homes = {next(p.parent for p in pathlib.Path(d).resolve().parents if p.name == "src") for d in drafts}
    if homes:
        rename.SRC = src
        names = rename.log()
        for home in homes:
            if (home / "names.tsv").exists():
                names.update({old: new for _, old, new, _ in rename.rows(home / "names.tsv") if old not in names})
        rename.rewrite(src, names)
        for home in homes:
            if (home / "ram.tsv").exists():
                rename.add_variables(home / "ram.tsv")
    return src


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("items", nargs="*")
    parser.add_argument("--show")
    parser.add_argument("--file")
    parser.add_argument("--draft", action="append", default=[])
    parser.add_argument("--controls", action="store_true")
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    if args.controls:
        sys.path.insert(0, str(ROOT / "tests"))
        import controls
        return controls.main()
    if args.write and (args.draft or args.items or args.file or args.show):
        sys.exit("--write needs a complete run without drafts")
    rom = original()
    (ROOT / "build").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=ROOT / "build", prefix="check_") as work:
        work = pathlib.Path(work)
        try:
            items, built, fill = evaluate(overlay(work, args.draft), work, rom)
        except BuildError as error:
            sys.exit(f"UNVERIFIED, the build failed: {error}")
    wanted = [args.show] if args.show else args.items
    if args.file:
        rel = args.file.replace("\\", "/").split("src/")[-1]
        wanted = [i["id"] for i in items if i["file"] == rel]
        if not wanted:
            sys.exit(f"no items in {rel}")
    if wanted:
        chosen = []
        for key in wanted:
            match = [i for i in items if key in (i["id"], i["name"])]
            if not match:
                sys.exit(f"unknown item {key}")
            chosen += match
        for item in chosen:
            describe(item, rom, built)
            if args.show:
                show(item, rom, built)
        summary(chosen, 0, "PARTIAL run")
        other = sum(len(i["bad"]) for i in items)
        if other:
            print(f"{other} bytes differ in the whole ROM")
        return 0 if all(i["status"] in ("done", "external") for i in chosen) and not other else 1
    left = sorted((i for i in items if i["status"] in ("open", "differs")), key=lambda i: (i["status"] == "open", len(i["problems"]), i["size"]))
    report = ROOT / "build" / "check_report.txt"
    if not args.draft:
        report.write_text("".join(f"{i['id']} {i['name']} {i['file']} {i['status']} {'; '.join(i['problems'])}\n" for i in left), encoding="utf-8")
    for item in left[:15]:
        describe(item, rom, built)
    if len(left) > 15:
        print(f"... {len(left)} in all, full list in build/check_report.txt")
    summary(items, fill, "DRAFT run" if args.draft else "Full run")
    print("ROM identical to the original" if built == rom else "ROM DIFFERS from the original")
    if args.write:
        write(items)
    return 0 if built == rom and not left else 1


if __name__ == "__main__":
    sys.exit(main())
