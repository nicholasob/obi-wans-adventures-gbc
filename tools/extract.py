"""Extract everything that comes from the original ROM. It never leaves build/, which Git ignores.

python tools/extract.py

build/content gets the complete files with the texts, music, animations and level data, see tools/content.py.
build/assets gets pictures, tiles and maps. tools/assets.tsv lists their ranges:
path, ROM offset (hex), ROM size (hex), format (raw, lzss, 2bpp or 2bpp+lzss), contents.
Ranges marked lzss are unpacked into build/assets/<path>.
Ranges marked 2bpp are written as grayscale PNGs at build/assets/<path>.png, 16 tiles wide, the last row filled up.
Ranges marked 2bpp+lzss are unpacked first. Their sheets have no filling, so the width is the largest divisor up to 16.
"""
import hashlib
import os
import pathlib
import subprocess
import sys
import tempfile

import content
import lzss

ROOT = pathlib.Path(__file__).resolve().parent.parent
RGBDS = ROOT / "toolchain" / "rgbds"
SHA256 = "0a0dc2ff39d2b2fc1854970d2518c0536edac4b467f0ddb19a39268320d84c22"
MANIFEST = ROOT / "tools" / "assets.tsv"
TILE_WIDTH = 16
FORMATS = ("raw", "lzss", "2bpp", "2bpp+lzss")


def rgbds(tool):
    """Return the path of an RGBDS program, or stop and say how to get it."""
    exe = RGBDS / (tool + (".exe" if os.name == "nt" else ""))
    if not exe.is_file():
        sys.exit(f"RGBDS is missing, there is no {exe}.\n"
                 "Download it with make setup or python tools/setup.py.")
    return str(exe)


def original():
    for path in (ROOT / "orig").glob("*.gbc"):
        data = path.read_bytes()
        if hashlib.sha256(data).hexdigest() == SHA256:
            return data
    sys.exit("This project needs your own copy of the game. Put the European ROM (.gbc) into orig/.\n"
             f"Expected SHA-256 {SHA256}, no file there has it.")


def manifest(path=MANIFEST):
    rows = []
    for line in pathlib.Path(path).read_text(encoding="utf-8").splitlines()[1:]:
        if not line.strip():
            continue
        parts = line.split("\t")
        rel, offset, size = parts[:3]
        fmt = parts[3] if len(parts) > 3 else "raw"
        if fmt not in FORMATS:
            sys.exit(f"unknown asset format {fmt!r} for {rel}")
        rows.append((rel, int(offset, 16), int(size, 16), fmt))
    return rows


def sheet(ntiles, fmt):
    """Return the width of a tile sheet and the number of filling tiles at its end."""
    if fmt == "2bpp+lzss":
        return max(w for w in range(1, TILE_WIDTH + 1) if ntiles % w == 0), 0
    return TILE_WIDTH, -ntiles % TILE_WIDTH


def tiles_to_png(data, rel, fmt):
    if not data or len(data) % 16 != 0:
        sys.exit(f"{rel}: 2bpp size {len(data)} is not a positive multiple of 16 bytes")
    ntiles = len(data) // 16
    width, trim = sheet(ntiles, fmt)
    extra = ["-x", str(trim)] if trim else []
    with tempfile.TemporaryDirectory() as tmp:
        raw_path = pathlib.Path(tmp) / "tiles.2bpp"
        png_path = pathlib.Path(tmp) / "tiles.png"
        raw_path.write_bytes(data)
        done = subprocess.run(
            [rgbds("rgbgfx"), "--reverse", str(width), *extra, str(png_path), "-o", str(raw_path)],
            capture_output=True, text=True, timeout=60,
        )
        if done.returncode or "warning" in done.stderr:
            sys.exit(f"{rel}: rgbgfx --reverse: {done.stderr.strip()[:1000]}")
        return png_path.read_bytes()


def extract(out=None, manifest_path=MANIFEST):
    rom = original()
    out = pathlib.Path(out) if out is not None else ROOT / "build" / "assets"
    for rel, offset, size, fmt in manifest(manifest_path):
        raw = rom[offset:offset + size]
        if fmt in ("lzss", "2bpp+lzss"):
            data, consumed = lzss.unpack(raw)
            if consumed != size:
                sys.exit(f"{rel}: unpacked {consumed} bytes, manifest size is {size}")
        else:
            data = raw
        if fmt in ("2bpp", "2bpp+lzss"):
            data = tiles_to_png(data, rel, fmt)
            target = out / (rel + ".png")
        else:
            target = out / rel
        target.parent.mkdir(parents=True, exist_ok=True)
        if not target.exists() or target.read_bytes() != data:
            target.write_bytes(data)


def main():
    extract()
    print(f"extracted {len(manifest())} pictures, tile sets and maps and {content.extract(original())} source files with game data")


if __name__ == "__main__":
    main()
