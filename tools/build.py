"""Assemble src/ into a ROM. Needs src/, toolchain/rgbds and what tools/extract.py took from the ROM.

python tools/build.py [OUTPUT]     default build/obiwan.gbc
"""
import concurrent.futures
import os
import pathlib
import subprocess
import sys
import tempfile

import content
import extract
import lzss

ROOT = pathlib.Path(__file__).resolve().parent.parent
FIX = ["-v", "-p", "0", "-j", "-C", "-i", "BOWP", "-k", "78", "-l", "0x33", "-m", "MBC5", "-n", "0", "-r", "0", "-t", "STAR WARS E"]


class BuildError(Exception):
    pass


def run(tool, *args, cwd=ROOT):
    done = subprocess.run([extract.rgbds(tool), *map(str, args)], cwd=cwd, capture_output=True, text=True, timeout=60)
    if done.returncode or "warning" in done.stderr:
        raise BuildError(f"{tool}: {done.stderr.strip()[:3000]}")


def convert_tiles(assets, gen=None, manifest_path=extract.MANIFEST):
    """Convert every 2bpp and 2bpp+lzss PNG from assets into gen/<path>.2bpp."""
    gen = pathlib.Path(gen) if gen is not None else assets.parent / "gen"
    entries = [row for row in extract.manifest(manifest_path) if row[3] in ("2bpp", "2bpp+lzss")]
    if not entries:
        return gen
    manifest_mtime = pathlib.Path(manifest_path).stat().st_mtime_ns
    for rel, _, size, fmt in entries:
        src_path = assets / (rel + ".png")
        dst_path = gen / (rel + ".2bpp")
        if not src_path.exists():
            raise BuildError(f"missing extracted asset {src_path}. Put your own ROM into orig/ and run python tools/extract.py")
        if fmt == "2bpp" and (size <= 0 or size % 16 != 0):
            raise BuildError(f"{rel}: 2bpp manifest size {size} is not a positive multiple of 16")
        if dst_path.exists():
            dm = dst_path.stat().st_mtime_ns
            wrong_size = fmt == "2bpp" and dst_path.stat().st_size != size
            if not wrong_size and src_path.stat().st_mtime_ns <= dm and manifest_mtime <= dm:
                continue
        trim = extract.sheet(size // 16, fmt)[1]
        extra = ["-x", str(trim)] if trim else []
        with tempfile.TemporaryDirectory() as tmp:
            tmp_out = pathlib.Path(tmp) / "tiles.2bpp"
            run("rgbgfx", *extra, "-o", tmp_out, src_path)
            data = tmp_out.read_bytes()
        if fmt == "2bpp" and len(data) != size:
            raise BuildError(f"{rel}: rgbgfx produced {len(data)} bytes, manifest size is {size}")
        if fmt == "2bpp+lzss" and (not data or len(data) % 16 != 0):
            raise BuildError(f"{rel}: rgbgfx produced {len(data)} bytes, not a positive multiple of 16")
        dst_path.parent.mkdir(parents=True, exist_ok=True)
        if not dst_path.exists() or dst_path.read_bytes() != data:
            dst_path.write_bytes(data)
        else:
            os.utime(dst_path, None)
    return gen


def pack_assets(assets, gen=None, manifest_path=extract.MANIFEST):
    """Pack every lzss and 2bpp+lzss entry into gen in manifest order, sharing one window."""
    gen = pathlib.Path(gen) if gen is not None else assets.parent / "gen"
    entries = [row for row in extract.manifest(manifest_path) if row[3] in ("lzss", "2bpp+lzss")]
    if not entries:
        return gen
    packer_mtime = pathlib.Path(lzss.__file__).stat().st_mtime_ns
    need = False
    inputs = []
    outputs = []
    for rel, _, _, fmt in entries:
        if fmt == "2bpp+lzss":
            src_path = gen / (rel + ".2bpp")
            dst_path = gen / (rel + ".2bpp.lz")
        else:
            src_path = assets / rel
            dst_path = gen / (rel + ".lz")
        if not src_path.exists():
            raise BuildError(f"missing extracted asset {src_path}")
        inputs.append(src_path)
        outputs.append(dst_path)
        if not dst_path.exists():
            need = True
        else:
            dm = dst_path.stat().st_mtime_ns
            if src_path.stat().st_mtime_ns > dm or packer_mtime > dm:
                need = True
    if not need:
        return gen
    window = bytearray([lzss.FILL]) * lzss.WINDOW_SIZE
    for src_path, dst_path in zip(inputs, outputs):
        packed = lzss.pack(src_path.read_bytes(), window)
        dst_path.parent.mkdir(parents=True, exist_ok=True)
        if not dst_path.exists() or dst_path.read_bytes() != packed:
            dst_path.write_bytes(packed)
        else:
            os.utime(dst_path, None)
    return gen


def build(out, src=ROOT / "src", assets=ROOT / "build" / "assets", gen=None, manifest_path=extract.MANIFEST):
    """Convert 2bpp PNGs, pack lzss assets, assemble every src/*.asm and link OUT. Writes OUT, its .sym and its .map."""
    out = pathlib.Path(out).resolve()
    assets = pathlib.Path(assets)
    inc = [src]
    if content.templates(src):
        old = content.outdated() if src == content.SRC else ["a private copy of src/ that is not filled in"]
        if old:
            raise BuildError(f"missing or outdated game data: {', '.join(old[:3])}. Put your own ROM into orig/ and run python tools/extract.py")
        inc.insert(0, content.OUT)
    convert_tiles(assets, gen=gen, manifest_path=manifest_path)
    pack_assets(assets, gen=gen, manifest_path=manifest_path)
    objects = out.parent / (out.stem + "_obj")
    objects.mkdir(parents=True, exist_ok=True)
    for old in objects.glob("*.o"):
        old.unlink()
    # rgbds reads include paths with forward slashes. INCBIN "assets/..." and "gen/..." resolve through the parent of assets.
    inc = [x for path in (*inc, assets.parent) for x in ("-I", path.as_posix())]
    sources = sorted(src.glob("*.asm"))

    def one(path):
        run("rgbasm", "-E", "-Wall", "-Wextra", *inc, "-o", objects / (path.stem + ".o"), path)

    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        list(pool.map(one, sources))
    run("rgblink", "-p", "0", "-n", out.with_suffix(".sym"), "-m", out.with_suffix(".map"), "-o", out,
        *[objects / (path.stem + ".o") for path in sources])
    run("rgbfix", *FIX, out)
    return out


if __name__ == "__main__":
    try:
        print(build(sys.argv[1] if len(sys.argv) > 1 else ROOT / "build" / "obiwan.gbc"))
    except BuildError as error:
        sys.exit(str(error))
