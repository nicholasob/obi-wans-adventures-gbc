"""Look for game content in the files that Git tracks. Needs no ROM.

python tests/private.py             the files as they are now
python tests/private.py --history   every version in the local history too. Run it before sharing a repository

It knows the forms this project uses: binary files, texts, notes, animations, level data and colors with their values.
It cannot recognize every possible form of game data, so look at `git diff --cached` as well.
"""
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
TEXT = {"Makefile", ".asm", ".inc", ".py", ".md", ".tsv", ".gitignore", ".gitattributes"}
VALUES = re.compile(r"^\s*(note|play|instrument_map|sprite_piece|raster_span|tiles|waypoint|spawn_entry|anim_entry|room_entry)\s+[^;?\\]*\d")
STRING = re.compile(r'^\s*(?:[\w.]+:)?\s*db\b[^;]*"[^"]*[^\W\d_]{3}')
COLORS = re.compile(r"^\s*dw\s+\$[0-9a-f]{4}.*;.*\bcolors?\b|;.*\bBGR555\b.*\$[0-9a-f]{4}", re.I)
ALPHABET = re.compile(r'"[BCDFGHJKLMNPQRSTVWXZ]{20}"')  # The letters of a password, part of the routine that makes it.


def git(*args, data=None):
    return subprocess.run(["git", "-C", str(ROOT), *args], input=data, check=True, capture_output=True, timeout=120).stdout


def findings(name, data):
    path = pathlib.PurePosixPath(name)
    if (path.suffix or path.name) not in TEXT or b"\0" in data:
        return ["a file type that does not belong here"]
    if path.suffix not in (".asm", ".inc"):
        return []
    found, macro = [], False
    for number, line in enumerate(data.decode("utf-8").splitlines(), 1):
        macro = line.startswith("MACRO") or macro and not line.startswith("ENDM")
        plain = ALPHABET.sub("", re.sub(r'BANK\("[^"]*"\)', "", line))
        for kind, pattern in (("values", VALUES), ("text", STRING), ("colors", COLORS)):
            if not macro and pattern.search(plain):
                found.append(f"line {number}: game {kind} in the source")
    return found


def test():
    bad = ["\tnote C_4, 12, 15, 12", '\tdb "@Hello there", 0', "\tdw $7fff, $0000 ; constant, BGR555 colors", ".frame0: db 1, \"Some text\", 0", "; A white BGR555 color ($7fff)"]
    good = ["\tnote ?, ?, ?, ?", "\tfrom_rom text, 3", '\tdb 0, BANK("bank01")', "\tdw ?*8 ; constant, BGR555 colors", "; note 12 of \"Hello there\"",
            "MACRO note\n\tnote 1, 2\nENDM"]
    assert all(findings("src/a.asm", x.encode()) for x in bad), "a planted piece of content was not found"
    assert not any(findings("src/a.asm", x.encode()) for x in good), "a harmless line was reported"
    assert findings("a.gbc", b"") and findings("a.md", b"\0"), "a binary file was not found"


def main():
    test()
    names = git("ls-files", "-z", "--cached", "--others", "--exclude-standard").decode().split("\0")
    files = [(name, (ROOT / name).read_bytes()) for name in names if name and (ROOT / name).is_file()]
    if "--history" in sys.argv[1:]:
        for row in git("rev-list", "--objects", "--all").decode().splitlines():
            blob, _, name = row.partition(" ")
            if name and git("cat-file", "-t", blob).strip() == b"blob":
                files.append((f"{blob[:10]}:{name}", git("cat-file", "blob", blob)))
    bad = 0
    for name, data in files:
        found = findings(name.split(":", 1)[-1], data)
        bad += bool(found)
        if found and bad <= 20:
            print(f"{name}: {found[0]}" + (f", {len(found)} places" if len(found) > 1 else ""))
    print(f"{len(files)} files looked at, {bad} with game content")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
