# Contributing

`python tools/check.py` must end with "ROM identical to the original", and every item must be `done` or `external`. An item is everything from one global ROM label to the next. Its ID is `BB:AAAA`, bank and address in hex.

## Keep game files local

- Use a ROM from your own cartridge. Never put ROMs, extracted files, screenshots or built ROMs into commits, issues or comments.
- Git ignores `orig/`, `build/` and `toolchain/`. Keep it that way.
- Do not write game data into `src/` and do not repeat it in comments. Put `from_rom` or `?` in its place, see `tools/content.py`.
  `README.md` says what counts as game data. A few words that tell which text is meant are fine.
- Run `python tests/private.py` before every commit and look at `git diff --cached`. Run it with `--history` before you share a branch.
- Contribute your own work. Do not use leaked source.

## Writing source

- Put a comment above each global label: what it does, and what it takes and returns if that is not obvious. Describe data by format and use.
- `PascalCase` for ROM labels, `.camelCase` for local labels, `wName` for WRAM, `hName` for HRAM, `vName` for VRAM, `UPPER_CASE` for constants.
- Write buttons with the `PAD_` (masks) and `B_PAD_` (bit numbers) constants of `src/hardware.inc`.
- Write `BANK(Label)`, `HIGH(Label)`, `LOW(Label)` and `dw Label` instead of numbers. If a 16-bit number is not an address, end the line with `; constant, WHAT`.
- Use `load_fields` and `save_fields` from `src/common.inc` where a routine copies an object between its record and HRAM. List the fields in the order of the record.
- `src/common.inc` also has `draw_metatile` and the constants for weapons, camera modes and levels.
- Write object types and states with the constants of `src/states.inc`. Its lists follow the tables of routines, so change both together.
- Nobody here knows the original names. Ours say what the code does. Mark an inference you cannot prove with `guess:`.
- Keep the quirks of the original. `docs/facts.md` lists its bugs and the tables that must keep their place.

## Checks

```
python tools/extract.py              again after each change to a file with from_rom or ? in it
python tools/check.py                check every item and list all failures
python tools/check.py ITEM ...       check just these items (BB:AAAA or label), with details
python tools/check.py --show ITEM    compare both versions side by side
python tools/check.py --controls     test the check itself with good cases and planted mistakes
python tools/check.py --write        check everything and update docs/items.tsv
python tests/shift.py --static       move code and data to new places, list values that still hold an old address
python tests/shift.py --runs all     also play both games side by side, needs Mesen 2.1.1 in toolchain/mesen
python tests/private.py              look for game data in the files Git tracks
```

With GNU Make, `make test` runs `--controls`, `shift.py --static` and `private.py`.

`docs/example.md` follows one routine from beginning to end.
