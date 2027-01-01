# Facts

Addresses are `bank:address` in hex. Most entries name the routine, table or address that shows them.

## The original

- Header: title `STAR WARS E`, game code `BOWP`, Color only (`$c0`), licensee `78`, MBC5, 1 MiB, no RAM, destination 1, version 0. `xxd -s 0x100 -l 80 orig/*.gbc`
- Developed by HotGen Studios, published by THQ. The logos appear at startup.
- The program is handwritten assembly. Evidence: register arguments with no common convention, flags used as return values, jump tables reached with `add a, n / ld l, a / ld h, n`,
  code entered in the middle of an unrolled loop (`RunFrames`), a byte `$3e` that swallows the next instruction at 00:3667. No C runtime or stack frames were seen.
  In all 880 code items only three instructions address through the stack pointer (two `add sp, 6`, one `ld hl, sp+1`). C compilers for this processor do so in most functions.
  Three interrupt handlers also patch their own instructions in RAM.
- The legal notice in the ROM (`3c:5839`) names two tools: "Musyx Audio Tools Licensed by Factor 5" made the sound driver in bank 3d and its data, and "HiColour Tools by Icarus Productions"
  made the 45 raster pictures. guess: the driver is the vendor's code, used unchanged.
- guess: the original assembler is unknown. It encodes `ld [$ffbf], a` with three bytes where a shorter form exists, so the authors chose between `ld` and `ldh` by hand.

## Toolchain

- [RGBDS 1.0.5](https://github.com/gbdev/rgbds/releases/tag/v1.0.5) is a substitute for the unknown original assembler.
  rgbfix computes the logo and both checksums of the header. `tools/setup.py` downloads RGBDS and lists the SHA-256 of the archives.
- `src/hardware.inc` is gbdev hardware.inc 6.0.0, CC0, SHA-256 `0fdc838feed0911844610ba229912e08f3ddec4a93b1a0a7ae320bd80bc1f4f9`.
- Mesen 2.1.1 (`toolchain/mesen`) runs the ROM headless with Lua: `Mesen.exe --testRunner script.lua rom.gbc`. ZIP SHA-256 `23ccc2bc060b663c68dad3a8c5d6da7d23a50f872d04f135bafa2b04ff7d5cbe`.
- No other disassembly of this game was found on 2027-01-01.

## Memory

- `hRomBank` shadows the mapped ROM bank. `$2100` is the register the game writes, an alias of `rROMB0`.
- Three interrupt handlers run from RAM and patch their own operands. They stand in `LOAD` blocks, so the patched places have names:
  `wRasterPaletteHandler` and `wRasterStatHandler` at `wStatHandler`, `wMenuPaletteHandler` at `wCellTypes`.
- The LCD status vector jumps to `wStatHandler` in WRAM, and the VBlank interrupt calls a list of `call` instructions built at `wVBlankCalls`.

## Objects

- 00:3f00 holds 46 far pointers, one per object type: the update routines (`DispatchObjectUpdate` reads the type from the first byte of the object).
- Objects are 32 bytes from `$c900`. 00:3f8a holds their addresses. `UpdateObjectByOffset` turns an index into the address.
- Most update routines copy the object to HRAM (`hObjType` and up), then jump through a table indexed with the state in `hObjState`, which counts in steps of two.
- Object layout: +0 type, +1 state, +2 low byte of its `wObjectUpdateList` or 0. Moving objects go on with +3 X, +5 Y, +7 Z, +8 and +9 fractions of X and Y, +$a and +$c velocity, objects of a map cell with its column at +3 and its row at +4. The rest depends on the type.
  The player object is at $cfc0. Evidence: copies to `hObjType` and up in the update routines 01:5170, 02:5e01, 01:4d04 and 03:4de8.
- `hObjPrev` to `hObjNextHi` link the projectiles in flight. `CellSpawnTable` (00:2951) gives the spawn routine of a map cell. Its index is (high byte of the cell word - $42) / 2.
- `AllocSpritePalette` hands out the sprite palettes of a room: three colors (red, blue, green) to WRAM bank 3, and the OAM attribute, from 9 on, to a variable.
- The fields behind the third byte differ per object type. `load_fields` and `save_fields` list them at each copy. The macros are our notation, guess: the original may have used some too.
- `hPlayerAngle` points from the player to the object, 32 directions. `hPlayerDx` and `hPlayerDy` are distances without sign, Y doubled.
- `TYPE_SWITCH` and `TYPE_SEQUENCE_SWITCH` are switches. The second wants three in order and counts the steps in `wRoomCounters + 63`.
- `TYPE_CIVILIAN` is a civilian of level 7. Six freed set room counter 0, three killed lead to `CiviliansKilledState`.
- Exit cells: $f4 ends the level. $f6, only in level 7, sets `wSpecialExitFlag` and leads to room entry 31, the ride on the tank.
- Bit 7 in the state of an object means a Force push. It dazes the boss for 60 frames, the only time he can be hurt, and makes a crate rise and burst.
- Open: no code was found that enters `PLAYER_SHORT_FAILURE_START`, `PLAYER_IDLE`, `STAP_DROID_COAST` or `STAP_DROID_WAIT`.
- The first byte of a waypoint (17 of 1006 are not 0) goes doubled into `wWaypointParam`, which nothing reads.
- Names of enemies come from their looks in the emulator and from the code. The game's texts name none of them, so droideka and STAP are names from the film.
- Bank 04 is a 128 by 128 table of signed push-out vectors (`LookupPushoutVector`).
- The eight list heads are at `wObjectLists`. A node keeps (list number, 0) or the previous node at +$0c and the next node at +$0e.

## Screen, colors and text

- `wStatHandler` ($c000) is patched at run time. `RasterPaletteHandlerTemplate` holds `ld h, $38` at $c006, and `StepPaletteFade` changes its operand to $38 to $3f.
  The raster image screens copy `RasterStatHandlerTemplate` (00:3674, 120 bytes) there, which then also covers `wPalettes` ($c040).
- Colors wait in WRAM bank 3 from $d000 as three bytes each in the order red, blue, green. `UpdatePaletteFade` rebuilds 69 of them through the tables at 02:4d00.
  Color 68 is read with green and blue swapped.
- Text banks per language from `LanguageTextBanks` (02:4000): English 3c, Spanish 3d, Italian 02, German 3d, French 3c.
- `GenerateLevelPassword` (00:3872) seeds `hRandom` with the level and draws five characters from a table of 20 at 01:7cc1.
- `GetGroundTileType` (00:22b2) looks up the collision type of a map cell in `wCellTypes`.
- `DispatchObjectUpdate` steps through 00:3f00 by the type byte, so types are multiples of three.

## Packed data

- `Unpack` in `src/home/vectors.asm` describes the format: literal runs and copies of 3 to 34 bytes from up to 1024 bytes back.
- The packer was Mark Nelson's LZSS from The Data Compression Book with a 10-bit index, a 5-bit length and byte-oriented tokens. Evidence: no match ever starts at or
  reaches position 1023 modulo 1024, because his code uses tree node 0 as "unused" and starts at window position 1. A reimplementation that keeps the window between files
  reproduces all 249 packed streams of the ROM from a cleared window in this order: 45 pictures, level data by room with cell types before map, five other tile streams.
  This is probably the original order, because other orders need a window that starts with something else. `tools/lzss.py`, order in `tools/assets.tsv`.

## Sprites

- `SpriteAnimTable` (03:4100) leads through 43 lists to 513 animations in banks 33 to 3b: a table of frames, each frame a count and pieces of four bytes (`src/sprites/macros.inc`).
- 14,280 sprite tiles fill banks 0c to 19. Each one is used, and none is stored twice. The frames refer to them by number.
- Player frames carry one color index per scanline just before the frame. The interrupt handler writes these colors to sprite palette 0. They index the tables at 03:7000, in the vehicle level (level 4) those at 3f:7000.
- A portrait of Qui-Gon with a dialog window (03:487f, 3b:4f48) has no caller.

## Pictures

- 45 raster pictures fill banks 1a to 2a: a header (`raster_header`), packed attributes, packed tiles, and a stream that changes palettes on every scanline.
  `src/pictures/macros.inc` explains it.

## Levels

- 00:03e5 points to nine level descriptions in bank 3f: 32 entries of six bytes copied to `wLevelRoomEntries`, a byte with the number of rooms at +$c0, then one record of 30 bytes per room.
  `LoadRoomMap` reads them. Room counts are 10, 11, 5, 7, 9, 12, 10, 11 and 2, together 77.
- Room record: `room_desc` in `src/levels/macros.inc` explains its 30 bytes. Tiles of a room are a list of numbers into the tile pool of banks 05 to 0b.
- After each map stands the original name of the room as text, then zeros up to the next page.
- Waypoint lists have no end mark. The four tile animation frames of a room are lists of (column, row, cell number).
- Map: width, height, packed cell numbers (one word per cell), then 32 colors of two bytes. A map cell is 2 by 2 tiles in 8 bytes.
- Rooms fill banks 1a to 33 together with the story pictures.

- The structure of all five languages is in `src/text/` (`en.asm`, `fr.asm`, `it.asm`, `es.asm`, `de.asm`), the texts are in `build/content/text` after extraction. A message about the Queen is unused in Spanish, Italian, German and French. English has none.
  Typing errors of the original are kept. The five language files were read against the font, and each accent they use fits its words. `scripts.asm` has no accents.
  guess: `ë` ($8b), `Ç` ($94, as tall as `C`) and `Æ` ($96). No text uses them, so only their pictures count. $7f is unused and looks like `â` ($8f).

## Sound

- The driver in bank 3d keeps its state in WRAM bank 7. Instruments and sound effects are scripts with 42 opcodes (`ScriptOpcodes`, 3d:4da6). All 92 scripts split exactly by the
  operand lengths of the handlers. Names of opcodes come from reading the handlers, not from listening.
- `TrackDirectory` gives bank and address of each track. `src/music/macros.inc` explains the format of the 16 tracks in banks 3e and 3f. Notes are MIDI numbers and a beat has 24 ticks. Tables for envelopes, wave samples and note samples are empty in this ROM.
- Some parts have no caller: the sample stream on the timer interrupt (the vector only returns) and the blocking sample player `PlayPcmLoop`.

## Banks

- 00 home, 01 to 03 and 3f game code, 3c text and menus, 3d sound driver and music. Sprite tiles 0c to 19, pictures 1a to 2a, level data 1a to 33, sprite animations 33 to 3b.
- 04: push-out vectors, the distance from each of 128 by 128 points to a circle of radius 65, rounded away from zero. `src/pushout.asm` computes all 16,384 bytes.
- 05 to 0b: background tiles in level order, levels 3 and 4 share theirs. The last 211 tiles are empty.
- 3e: nine music tracks. Seven more stand at 3f:4000. `TrackDirectory` lists all of them.

## What must keep its place

Found by moving almost all code and data and playing both games side by side (`tests/shift.py`): levels 1 to 9, death to game over, and the menus,
4500 frames each, are the same in three layouts (seeds 1 to 3). 550 of 880 code items ran. For the other 330 only the comparison of values counts. Keep these rules when you change the source.
| Need | Items | Why |
|---|---|---|
| fixed | `rst` vectors, header | hardware |
| fixed, same address, multiple of 512, end at $8000 | `PlayerRasterColors` (03:7000), `VehicleRasterColors0` (3f:7000) | one handler with `HIGH / 2` reads either. Index $fe and $ff of the last fade level read on into VRAM at $8000 |
| ALIGN 8 | `LanguageTextBanks`, `LevelMusicTracks`, `SpriteAnimTable`, `ArcTangentTable`, `ObjectUpdateRoutines`, `PaletteFadeRedTable`, `PaletteFadeBlueTable`, `PaletteFadeGreenLowTable`, every room cell table | only the high byte is loaded |
| next page | `PaletteFadeGreenHighTable` behind `PaletteFadeGreenLowTable` | `inc h` |
| ALIGN 5 | `SineTable` | the second index is `(L + 8) & $1f` |
| ALIGN 1 | `BoltSinTable`, `BoltOffsets`, `PlayerAttackAcceleration` | `inc e` or `inc l` between the two bytes of an entry. The stray `db 0` before the two Bolt tables is this padding |
| inside one page | 41 tables with `LOW` and `HIGH` but no carry, below | index added to the low byte only |
| kept together | `MainMenuBgHeader` to `MainMenuData`, `PackedHudStripTiles` to `HudStripMap` | the reader goes on into the next item |
| kept together | `SpriteAnimList00` to `SpriteAnimList39` | the blade's list is the body's list + $30 or + $18 (`SetPlayerSpriteDiv2`, `Div4`). Moved as one block, so not every list is shown to need it |
| kept together | `MenuFadeDarkColors` to `MenuPaletteIrqTemplate` | the fade reads two bytes past the last color, in the template |
| kept together | `VehicleRasterColors0` to `7` | level added to the high byte |
| not moved | background and sprite tile pools | tile numbers count from the first bank. The bank number is in the low four bits |

Tables inside one page: `AmbientSoundIds`, `BattleDroidStates`, `BlasterAimTolerance`, `BobbingMarkerHeights`, `BoltStates`, `BossStrikeSequences - 2`, `CivilianStates`, `CrateBounceHeights`, `CutsceneCmdTable`, `DisplayInterruptInstallers`, `DroidekaShieldFrames`, `DroidekaStates`, `DuelingBossStates`, `HoverEnemyStates`, `LevelIntroScripts`, `LevelObjPalette6Select`, `LevelOutroScripts`, `LiftHeights`, `LiftedObjectStates`, `MapStampExplosionPositions - 4`, `MapStampFrames`, `MeleeEnemyStates`, `MenuStateTable`, `ObjectSlotAddresses`, `PaletteCycleTable`, `PasswordAlphabet`, `PasswordShuffledAlphabet`, `PickupDropBits`, `PickupDropHandlers`, `PickupStates`, `PlatformHeights`, `PlayerComboFrames - 2`, `RollingHazardStates`, `ScanningTurretStates`, `SwitchStates`, `TargetMarkerOffsets`, `TileScrollerFrameMasks`, `TileScrollerFrameMasks + 4`, `TileScrollerStates`, `TrackingTurretStates`, `TurretShotPattern`.

## Bugs of the original, all kept
- `PrepareRasterPaletteSpan` stores the bank of the sprite colors long before their address. An interrupt in between shows the old
  address in the new bank. In level 4 from frame 3971 on the original reads 35:53d3 in `DuelingBossAttackDir0`, although
  `PlayerWalkDir8` lies at 34:53d3.
- The scrolling code draws one metatile row below the map from what an earlier room left in `wMapCells`. Such cell numbers can lie
  behind the room's cell table (seen in level 3 at frame 1720, `UpdateMapScroll`).
- Colors that no room sets keep leftovers above 31 and index past the fade tables, into `StepPaletteFade` and `UpdatePaletteFade`.
- The bouncing fragment (03:54c8 and on) reads 32 instruction bytes at 00:3d00 as velocities (`SetLanePattern + $1c`).
- The menu leaves a pointer in the player's position. The first animation step of a level measures the distance from it.
