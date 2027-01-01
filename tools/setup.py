"""Download RGBDS 1.0.5 into toolchain/rgbds and verify its checksum. Run it again to repair a broken copy.

python tools/setup.py
"""
import hashlib
import http.client
import pathlib
import shutil
import subprocess
import sys
import tempfile
import urllib.request

import extract

RELEASE = "https://github.com/gbdev/rgbds/releases/download/v1.0.5/"
ARCHIVES = {  # the file for each sys.platform and its SHA-256
    "win32": ("rgbds-win64.zip", "3d7dda693251331fe851acc565fc7f24fb29a10877bf8d108b635cf34159b735"),
    "linux": ("rgbds-linux-x86_64.tar.xz", "442bcfc3c18e0ca8c1746640a4808cee3f4c5b234c2965d5f8d648aba1b9dba8"),
    "darwin": ("rgbds-macos.zip", "4fe65fcf3383de06e048e6af2b7524fff1966315307a49c6a37d2c2df1ad969c"),
}


def unpack(data, name, sha256, folder):
    """Unpack the downloaded archive into FOLDER, or raise ValueError and write nothing if its checksum is wrong."""
    found = hashlib.sha256(data).hexdigest()
    if found != sha256:
        raise ValueError(f"{name} has the wrong checksum.\nExpected SHA-256 {sha256}\nDownloaded file  {found}")
    with tempfile.TemporaryDirectory() as tmp:
        path = pathlib.Path(tmp) / name
        path.write_bytes(data)
        shutil.unpack_archive(path, folder)


def main():
    if sys.platform not in ARCHIVES:
        raise ValueError(f"there is no download for {sys.platform}.")
    name, sha256 = ARCHIVES[sys.platform]
    print("Downloading", RELEASE + name, flush=True)
    with urllib.request.urlopen(RELEASE + name, timeout=60) as response:
        unpack(response.read(), name, sha256, extract.RGBDS)
    for tool in ("rgbasm", "rgblink", "rgbfix", "rgbgfx"):
        exe = pathlib.Path(extract.rgbds(tool))
        exe.chmod(0o755)  # Python does not restore the permissions in a ZIP.
        subprocess.run([exe, "--version"], check=True, capture_output=True, timeout=60)
    print("The checksum is right. RGBDS 1.0.5 is ready in", extract.RGBDS)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, http.client.HTTPException, subprocess.SubprocessError) as error:
        sys.exit(f"Could not install RGBDS: {error}\nREADME.md explains how to do it by hand.")
