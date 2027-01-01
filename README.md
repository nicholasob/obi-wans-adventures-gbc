# Star Wars Episode I: Obi-Wan's Adventures (Game Boy Color)

An unofficial matching disassembly of the European release. It rebuilds the ROM byte for byte from commented assembly and data taken from your own copy.
The source is assembly for [RGBDS](https://rgbds.gbdev.io), because the original program is handwritten assembly.

**You need your own original ROM.** The pictures, tiles, animation frames, level data, music, sounds and texts are taken from it, 90 % of its bytes in all.
They are not in this repository, and the game cannot be built without them.
Keep the ROM, everything under `build/` and every ROM you build private.

## Build

You need Python 3.10 or newer. GNU Make is optional. Only tested on Windows.

1. Put your ROM into `orig/`. Any file name ending in `.gbc` works.
2. Run these commands.

```
python tools/setup.py      download RGBDS 1.0.5 into toolchain/rgbds and verify its checksum, needed once
python tools/extract.py    check the ROM and take the game data from it
python tools/build.py      build build/obiwan.gbc
python tools/check.py      build again and compare with the original, item by item
```

With GNU Make, run `make setup` once. Then `make` takes the game data and builds the ROM, and `make check` compares it.
`make` takes the game data only once, so it never overwrites your changes in `build/`. `make extract` takes it again.

To install RGBDS by hand, unpack version 1.0.5 for [Windows](https://github.com/gbdev/rgbds/releases/download/v1.0.5/rgbds-win64.zip), [Linux](https://github.com/gbdev/rgbds/releases/download/v1.0.5/rgbds-linux-x86_64.tar.xz) or [macOS](https://github.com/gbdev/rgbds/releases/download/v1.0.5/rgbds-macos.zip) so that the programs lie directly in `toolchain/rgbds`.
On other systems, [build it from source](https://rgbds.gbdev.io/install/source). `tools/setup.py` lists the checksums.

| Required ROM | Value |
|---|---|
| Release | Europe (En, Fr, De, Es, It), game code `BOWP`, version 0 |
| Size | 1,048,576 bytes |
| SHA-256 | `0a0dc2ff39d2b2fc1854970d2518c0536edac4b467f0ddb19a39268320d84c22` |

## What is here and what comes from your ROM

| Part | Items | Bytes | Where it is |
|---|---:|---:|---|
| Code | 880 | 57,349 | `src/` |
| Small tables that belong to the code | 288 | 28,636 | `src/` |
| Game data | 1,677 | 946,521 | your ROM |
| Zeros between the sections | | 16,070 | |

`python tools/check.py` counts them. Game data is what a player sees, hears or reads: pictures, tiles, animation frames, level data, music, sounds and texts, with most of the colors.
The small tables are what the code works with: lists of routines, sine values, speeds, the order of animation frames, the colors of enemies and objects, the layout of menus and cutscenes and the like.

- **Pictures, tiles and maps** go to `build/assets`. `tools/assets.tsv` lists their places in the ROM.
- **The other game data** has files in `src/` with its labels, structure and comments. A `?` or a `from_rom` line stands in place of the values.
  `extract.py` writes the complete files to `build/content`, with notes, texts and frames in readable form. `tools/content.py` explains the notation.

To try a change to the game data, edit the files in `build/` and run `tools/build.py`. `extract.py` overwrites them.

## Where things are

| Path | Contents |
|---|---|
| `src/bank_XX.asm` | What a code bank contains, in ROM order |
| `src/home/`, `src/game/` | Routines in the fixed bank. Game states, camera, startup |
| `src/player/`, `src/objects/` | The player. One file per kind of enemy or object |
| `src/hud/`, `src/menu/`, `src/text/` | Display, menus, text engine and the structure of the texts |
| `src/sound/`, `src/music/` | Sound driver, instruments and effects. The format of the music |
| `src/levels/`, `src/pictures/`, `src/sprites/` | Structure of rooms, full-screen pictures and animations |
| `src/ram.asm` | Variables |
| `docs/facts.md` | What is known and how it was found |
| `docs/items.tsv` | State of each routine and table |
| `CONTRIBUTING.md` | How to change the source and check it |

## Keep game data out of Git

Run `python tests/private.py` before you commit. It looks for game data in the files Git tracks. Before you share a repository, run it with `--history`: a deleted file is still in the older commits.
If the history contains game data, keep that repository private and start a new one from the current files.

This is an independent research project without any connection to the publishers and rights holders. The game and its trademarks belong to their owners.
