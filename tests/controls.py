"""Good cases and planted mistakes for tools/check.py. Run through python tools/check.py --controls.

Every case works on a fixture appended to or cut from a private copy of src/, so it does not depend on finished items.
The VBlank wait at 00:01ec is the fixture: eleven bytes that end before the joypad routine at 00:01f7.
Two cases test the checksum in tools/setup.py instead.
"""
import concurrent.futures
import hashlib
import io
import pathlib
import re
import shutil
import sys
import tempfile
import zipfile

import content
import check
import setup
from build import BuildError
from extract import ROOT, original

GOOD = """; Halt until the VBlank handler reports a finished frame.
ControlWait:
	xor a, a
	ldh [hControlFlag], a
.wait:
	halt
	nop
	ldh a, [hControlFlag]
	and a, a
	jr z, .wait
	ret

"""
ID = "00:01ec"


def find(src):
    """Return (path, text, start, end) of the fixture's source."""
    for path in src.rglob("*.asm"):
        text = path.read_text(encoding="utf-8")
        m = re.search(r"(?m)^(?:;.*\n)*" + NAME + r"::?[^\n]*\n(?:(?![A-Za-z_;]).*\n)*", text)
        if m:
            return path, text, m.start(), m.end()
    raise SystemExit(f"fixture {ID} not found")


def run(body, edit=None):
    """Replace the fixture by BODY, call EDIT(src), check. Return (item, all items, identical)."""
    rom = original()
    with tempfile.TemporaryDirectory(dir=ROOT / "build", prefix="controls_") as work:
        work = pathlib.Path(work)
        src = work / "src"
        shutil.copytree(ROOT / "src", src)
        if body is not None:
            path, text, a, b = find(src)
            path.write_text(text[:a] + body.replace("ControlWait", NAME_NEW) + text[b:], encoding="utf-8", newline="\n")
            for other in src.rglob("*"):
                if other.suffix in (".asm", ".inc") and NAME != NAME_NEW:
                    t = other.read_text(encoding="utf-8")
                    u = re.sub(rf"\b{NAME}\b", NAME_NEW, t)
                    if u != t:
                        other.write_text(u, encoding="utf-8", newline="\n")
            common = src / "common.inc"
            common.write_text(common.read_text(encoding="utf-8") + "\nIF !DEF(hControlFlag)\nDEF hControlFlag EQU $ff8c\nENDC\n", encoding="utf-8", newline="\n")
        if edit:
            edit(src)
        items, built, _ = check.evaluate(src, work, rom)
        return next((i for i in items if i["id"] == ID), None), items, built == rom


def drop_include(src):
    path = src / "bank_01.asm"
    lines = path.read_text(encoding="utf-8").splitlines()
    last = max(i for i, line in enumerate(lines) if line.startswith("INCLUDE"))
    path.write_text("\n".join(lines[:last] + lines[last + 1:]) + "\n", encoding="utf-8", newline="\n")


def macro_number(src):
    path = src / "common.inc"
    path.write_text(path.read_text(encoding="utf-8").replace("ldh a, [hTilesetBaseHi]", "ldh a, [$ff9b]"), encoding="utf-8", newline="\n")


def wrong_place(src):
    path = src / "objects" / "palette_cycle.asm"
    text = path.read_text(encoding="utf-8")
    path.write_text(re.sub(r"from_rom (\w\w):(\w{4})", lambda m: f"from_rom {m[1]}:{int(m[2], 16) + 2:04x}", text, count=1), encoding="utf-8", newline="\n")


def download(archive, sha256):
    """Hand an archive to tools/setup.py. Return the names of the files it unpacks, none if it refuses."""
    with tempfile.TemporaryDirectory() as folder:
        try:
            setup.unpack(archive, "test.zip", sha256, folder)
        except ValueError:
            pass
        return [path.name for path in pathlib.Path(folder).iterdir()]


def main():
    global NAME, NAME_NEW
    (ROOT / "build" / "assets").mkdir(parents=True, exist_ok=True)
    old = check.inventory()
    NAME = old[ID]["name"]
    NAME_NEW = "ControlWait"
    failed, builds = [], []

    def expect(title, ok, seen):
        print(("ok    " if ok else "WRONG ") + title)
        if not ok:
            failed.append(title)
            print("      saw", seen)

    def built(title, body, judge, edit=None):
        """Queue a case that needs a build. JUDGE(item, items, same) returns (ok, what was seen)."""
        builds.append((title, body, judge, edit))

    def done(item, items, same):
        return item["status"] == "done" and same, item["problems"]

    def rejected(title, body, reason):
        built(title, body, lambda item, items, same: (
            item["status"] == "open" and same and any(reason in p for p in item["problems"]), (item["status"], item["problems"])))

    def rule(title, body, name="ControlWait", bad=True):
        """Look at the rules alone, because the extra instructions would move the code."""
        lines = list(enumerate(body.split("ControlWait:\n")[1].split("\n"), 1))
        found = check.problems({"name": name, "comment": ["a description"], "lines": lines}, True, set())
        expect(title, len(found) == bad and all(any(w in f for w in ("constant", "bank", "plus", "placeholder", "section")) for f in found), found)

    archive = io.BytesIO()
    with zipfile.ZipFile(archive, "w") as file:
        file.writestr("rgbasm", "")
    archive = archive.getvalue()
    seen = download(archive, hashlib.sha256(archive).hexdigest())
    expect("a download with the right checksum is unpacked", seen == ["rgbasm"], seen)
    seen = download(archive, hashlib.sha256(b"").hexdigest())
    expect("a download with another checksum is refused", not seen, seen)

    built("the committed source gives the original ROM", None, lambda item, items, same: (same and not any(i["bad"] for i in items), same))
    built("items cover every byte outside the zero fill once", None,
          lambda item, items, same: (sum(i["size"] for i in items) == sum(b - a for a, b in spans_of(items)), "gap or overlap"))
    built("a readable, matching routine is done", GOOD, done)
    built("another spelling of the same bytes is done",
          GOOD.replace("xor a, a\n\tldh [hControlFlag], a", "xor a\n\tldh [hControlFlag], a ; clear the flag"), done)
    built("a changed condition differs, in this item only", GOOD.replace("jr z", "jr nz"), lambda item, items, same: (
        item["status"] == "differs" and not same and [i["id"] for i in items if i["bad"] and i["id"] != "00:0100"] == [ID],
        [i["id"] for i in items if i["bad"]][:5]))
    rejected("a missing description is found", GOOD.split("\n", 1)[1], "no description")
    rejected("a hard-coded RAM address is found", GOOD.replace("[hControlFlag]", "[$ff8c]"), "address as a number")
    rule("a return address pushed as a number is found", GOOD.replace("\thalt\n", "\tld hl, $0437\n\thalt\n"))
    rule("a bank written as a number is found", GOOD.replace("\thalt\n", "\tld a, $3d\n\tset_rom_bank\n\thalt\n"))
    rule("a bank stored as a number is found", GOOD.replace("\thalt\n", "\tld a, $3d\n\tld [wTrackBank], a\n\thalt\n"))
    rule("the high byte of an address as a number is found", GOOD.replace("\thalt\n", "\tld h, $6c\n\thalt\n"))
    rule("a jump behind a label is found", GOOD.replace("\thalt\n", "\tcall RunFrames + 3\n\thalt\n"))
    rule("a section start plus a number is found", GOOD.replace("\thalt\n", "\tld hl, STARTOF(\"bank01\") + $83 ; bank 01\n\thalt\n"))
    rule("SpawnMapAnim4d9c is an address in disguise", GOOD, "SpawnMapAnim4d9c")
    rule("CopyTilesAt9000 is a fair name", GOOD, "CopyTilesAt9000", False)
    rule("Level1Room05Spawns is a fair name", GOOD, "Level1Room05Spawns", False)
    rejected("a hard-coded jump target is found", GOOD.replace("jr z, .wait", "jr z, $01ef"), "address as a number")
    rejected("a leftover placeholder label is found", GOOD.replace(".wait", ".x01ef"), "placeholder references")
    rule("a placeholder name in a comment is found", GOOD.replace("\thalt\n", "\thalt ; until wC001 changes\n"))
    rejected("code written as bytes is found",
             "; Halt until the VBlank handler is done.\nControlWait:\n\tdb $af, $e0, $8c, $76, $00, $f0, $8c, $a7, $28, $f9, $c9 ; wait\n\n", "code replaced by data")
    rejected("bytes hidden between instructions are found", GOOD.replace("\thalt\n\tnop", "\tdb $76, $00"), "unexplained data in code")
    rejected("bytes included from an undeclared file are found",
             "; Halt until the VBlank handler is done.\nControlWait:\n\tINCBIN \"assets/planted.bin\"\n\n", "undeclared")
    built("game data written into the source is found", None, lambda item, items, same: (
        same and not any(i["status"] == "external" and "INCBIN" not in str(i["lines"]) for i in items)
        and any("game data written" in p for i in items for p in i["problems"]), same), lambda src: content.fill_tree(src, original()))
    built("an address as a number in a macro is found", None, lambda item, items, same: (
        same and any("address as a number" in p for i in items if i["id"] == "common.inc" for p in i["problems"]), same), macro_number)
    built("values from the wrong place in the ROM differ", None,
          lambda item, items, same: (not same and sum(bool(i["bad"]) and i["id"] != "00:0100" for i in items) == 1, same), wrong_place)
    for title, body, edit in (("a dropped source file is found", None, drop_include), ("a lost instruction is found", GOOD.replace("\tand a, a\n", ""), None)):
        built(title, body, lambda item, items, same: (not same and any(i["bad"] for i in items), same), edit)

    def attempt(case):
        title, body, judge, edit = case
        try:
            return title, *judge(*run(body, edit))
        except BuildError as error:  # Only the two lost pieces may stop the build.
            return title, title.startswith(("a lost", "a dropped")) and "undefined symbol" in str(error).lower(), str(error)[:200]

    planted = ROOT / "build" / "assets" / "planted.bin"
    planted.write_bytes(bytes.fromhex("afe08c7600f08ca728f9c9"))
    try:
        with concurrent.futures.ThreadPoolExecutor(4) as pool:
            for result in pool.map(attempt, builds):
                expect(*result)
    finally:
        planted.unlink()
    print("controls passed" if not failed else f"{len(failed)} controls FAILED")
    return 1 if failed else 0


def spans_of(items):
    """Merge the items' ranges. A gap between sections starts a new span, an overlap shrinks the total."""
    out = []
    for i in sorted(items, key=lambda i: i["offset"]):
        a, b = i["offset"], i["offset"] + i["size"]
        if out and a <= out[-1][1]:
            out[-1][1] = max(out[-1][1], b)
        else:
            out.append([a, b])
    return out


if __name__ == "__main__":
    sys.exit(main())
