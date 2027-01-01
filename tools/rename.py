"""Rename labels in src/ and take over drafts.

python tools/rename.py NAMES.tsv               apply a list of names to src/ and add it to docs/names.tsv
python tools/rename.py --integrate NAME ...    take over the drafts in build/NAME/src with their build/NAME/names.tsv

A line of a list holds the old name, the new name and the evidence, separated by tabs. Local labels are not listed.
For a variable the evidence becomes its comment in src/ram.asm, so it should say what the variable holds.
build/NAME/ram.tsv adds variables: address as BB:AAAA (bank 00 unless it lies in $d000-$dfff), name, what it holds.
docs/names.tsv is the log of every rename, so a draft that still uses old names can be brought up to date.
"""
import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "src"
LOG = ROOT / "docs" / "names.tsv"
WORD = re.compile(r"(?<![\w.$])[A-Za-z_]\w*")
NAME = re.compile(r"[A-Za-z_]\w*$")


def rows(path):
    for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if line.strip() and not line.startswith("#"):
            old, new, *rest = (x.strip() for x in line.split("\t") + [""])
            if old != "old":
                yield n, old, new, rest[0] if rest else ""


def log():
    """Every old name with its name today, also when it was renamed twice."""
    names = {}
    for _, old, new, _ in rows(LOG) if LOG.exists() else ():
        names = {a: new if b == old else b for a, b in names.items()}
        names[old] = new
    return names


def sources(folder):
    return [p for p in folder.rglob("*") if p.suffix in (".asm", ".inc") and p.name != "hardware.inc"]


def rewrite(folder, names):
    """Replace whole names everywhere, comments included."""
    for path in sources(folder):
        text = path.read_text(encoding="utf-8")
        new = WORD.sub(lambda m: names.get(m[0], m[0]), text)
        if new != text:
            path.write_text(new, encoding="utf-8", newline="\n")


def words(folder):
    found = set()
    for path in sources(folder):
        for line in path.read_text(encoding="utf-8").splitlines():
            found.update(WORD.findall(line.split(";")[0]))
    return found


def collect(path, done):
    """Return the new renames of one list. Print what is skipped."""
    used, fresh = words(SRC), {}
    for n, old, new, evidence in rows(path):
        where = f"{path.name}:{n}: {old} -> {new}: "
        if not NAME.match(old) or not NAME.match(new):
            print(where + "SKIPPED, not a pair of global names")
        elif done.get(old) == new or old == new:
            continue
        elif old in done:
            print(where + f"SKIPPED, already named {done[old]}")
        elif old not in used:
            print(where + "SKIPPED, old name not found")
        elif new in used or new in [v for v, _ in fresh.values()]:
            print(where + "SKIPPED, new name already in use")
        else:
            fresh[old] = (new, evidence)
    return fresh


def note_variables(comments):
    """Put the comment above each renamed variable. It replaces a comment of one line."""
    path, out = SRC / "ram.asm", []
    for line in path.read_text(encoding="utf-8").split("\n"):
        m = re.match(r"(\w+):", line)
        if m and comments.get(m[1]):
            above = [x.startswith(";") for x in out[-2:]]
            if above[-1:] == [True] and above != [True, True]:
                out.pop()
            if above != [True, True]:
                out.append("; " + comments[m[1]])
        out.append(line)
    path.write_text("\n".join(out), encoding="utf-8", newline="\n")


def add_variables(path):
    """Insert the variables of a ram.tsv. Splits the ds that covers the address."""
    ram, common = SRC / "ram.asm", SRC / "common.inc"
    for n, where, name, comment in rows(path):
        bank, address = (int(x, 16) for x in where.split(":"))
        text = ram.read_text(encoding="utf-8")
        if re.search(rf"(?m)^{name}:", text):
            continue
        out, here, at, added = [], None, 0, False
        for line in text.split("\n"):
            m = re.match(r'SECTION "[^"]*", (\w+)\[\$([0-9a-f]+)\](?:, BANK\[(\d)\])?', line)
            if m:
                here, at = int(m[3] or 0), int(m[2], 16)
            m = re.match(r"\tds (.+?)(\s*;.*)?$", line)
            size = eval(re.sub(r"\$", "0x", m[1]).replace("@", str(at))) if m and here is not None else 0
            if here == bank and not added and at <= address < at + size:
                if address > at:
                    out.append(f"\tds {address - at}")
                out += [f"; {comment}", f"{name}:", f"\tds {at + size - address}"]
                added = True
            else:
                out.append(line)
            at += size
        if not added:
            print(f"{path.name}:{n}: {where} {name}: SKIPPED, no space at that address")
            continue
        ram.write_text("\n".join(out), encoding="utf-8", newline="\n")
        defs = common.read_text(encoding="utf-8")
        common.write_text(re.sub(rf"(?m)^DEF {name} EQU.*\n", "", defs), encoding="utf-8", newline="\n")
        print(f"added {where} {name}")


def apply(fresh):
    with LOG.open("a", encoding="utf-8", newline="\n") as out:
        for old, (new, evidence) in fresh.items():
            out.write(f"{old}\t{new}\t{evidence}\n")
    rewrite(SRC, {old: new for old, (new, _) in fresh.items()})
    note_variables({new: evidence for new, evidence in fresh.values() if new[0] in "hwv"})
    return log()


def main():
    if not LOG.exists():
        LOG.write_text("old\tnew\tevidence\n", encoding="utf-8", newline="\n")
    if sys.argv[1:2] != ["--integrate"]:
        for file in sys.argv[1:]:
            fresh = collect(pathlib.Path(file), log())
            apply(fresh)
            print(f"{file}: {len(fresh)} renamed")
        return
    for name in sys.argv[2:]:
        home = ROOT / "build" / name
        listed = home / "names.tsv"
        # Drafts already define the new ROM names, so the list is compared with src/ before they arrive.
        fresh, before, used = {}, log(), words(SRC)
        if listed.exists():
            fresh = collect(listed, before)
        done = apply(fresh)
        # Where another name was settled first, the draft still uses the one it proposed.
        if listed.exists():
            done.update({new: before[old] for _, old, new, _ in rows(listed) if before.get(old, new) != new and new not in used})
        if (home / "ram.tsv").exists():
            add_variables(home / "ram.tsv")
        stage = home / "integrated"
        if stage.exists():
            shutil.rmtree(stage)
        drafts = home / "src"
        if drafts.exists():
            shutil.copytree(drafts, stage)
            rewrite(stage, done)
            for path in sources(stage):
                target = SRC / path.relative_to(stage)
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(path, target)
                print("took", path.relative_to(stage).as_posix())
        print(f"{name}: {len(fresh)} renamed")


if __name__ == "__main__":
    main()
