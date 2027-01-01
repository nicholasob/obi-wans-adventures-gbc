; Level 9 room data (2 rooms).
; Pieces sit in their original ROM banks/addresses. guess: because the linker packed small items into gaps.

; === Level 9 Room 00 ===

SECTION "Level9Room00Cells", ROMX[$6d00], BANK[$33]
; 169 2x2 metatile cells (8 bytes each, page-aligned).
Level9Room00Cells:
	INCBIN "assets/levels/l9r00_cells.bin"

SECTION "Level9Room00CellTypes", ROMX[$7248], BANK[$33]
; Packed collision type of each metatile for wCellTypes (50 bytes; unpacked 169 bytes).
Level9Room00CellTypes:
	INCBIN "gen/levels/l9r00_celltypes.bin.lz"

SECTION "Level9Room00Tiles", ROMX[$727a], BANK[$33]
; 377 tiles of the background tile pool, by number.
Level9Room00Tiles:
	from_rom tiles, 377

SECTION "Level9Room00Spawns", ROMX[$756c], BANK[$33]
; 5 extra spawn entries.
Level9Room00Spawns:
	from_rom spawn_entry, 5
	db $ff

SECTION "Level9Room00Waypoints", ROMX[$7595], BANK[$33]
; 9 waypoint entries.
Level9Room00Waypoints:
	from_rom waypoint, 9

SECTION "Level9Room00Params", ROMX[$75cb], BANK[$33]
; 6-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level9Room00Params:
	db ?*6

SECTION "Level9Room00Anim", ROMX[$75d1], BANK[$33]
; 4 tile-animation frames.
Level9Room00Anim:
	from_rom cell_animation

SECTION "Level9Room00Map", ROMX[$75dd], BANK[$33]
; Room map: width (28), height (25), packed cell words (582 bytes; unpacked 1400 bytes).
Level9Room00Map:
	db ?*2
	INCBIN "gen/levels/l9r00_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level9Room00Palette:
	from_rom 33:7825
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level9Room00Name:
	from_rom 33:7865
	from_rom ascii, 1
	ds 142, 0 ; zero padding to page-aligned cells or next item

; === Level 9 Room 01 ===

SECTION "Level9Room01Cells", ROMX[$7900], BANK[$33]
; 86 2x2 metatile cells (8 bytes each, page-aligned).
Level9Room01Cells:
	INCBIN "assets/levels/l9r01_cells.bin"

SECTION "Level9Room01CellTypes", ROMX[$7bb0], BANK[$33]
; Packed collision type of each metatile for wCellTypes (25 bytes; unpacked 86 bytes).
Level9Room01CellTypes:
	INCBIN "gen/levels/l9r01_celltypes.bin.lz"

SECTION "Level9Room01Tiles", ROMX[$7bc9], BANK[$33]
; 162 tiles of the background tile pool, by number.
Level9Room01Tiles:
	from_rom tiles, 162

SECTION "Level9Room01Spawns", ROMX[$7d0d], BANK[$33]
; 6 extra spawn entries.
Level9Room01Spawns:
	from_rom spawn_entry, 6
	db $ff

SECTION "Level9Room01Waypoints", ROMX[$7d3e], BANK[$33]
; 5 waypoint entries.
Level9Room01Waypoints:
	from_rom waypoint, 5

SECTION "Level9Room01Params", ROMX[$7d5c], BANK[$33]
; 3-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level9Room01Params:
	db ?*3

SECTION "Level9Room01Anim", ROMX[$7d5f], BANK[$33]
; 4 tile-animation frames.
Level9Room01Anim:
	from_rom cell_animation

SECTION "Level9Room01Map", ROMX[$7d6b], BANK[$33]
; Room map: width (19), height (25), packed cell words (403 bytes; unpacked 950 bytes).
Level9Room01Map:
	db ?*2
	INCBIN "gen/levels/l9r01_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level9Room01Palette:
	from_rom 33:7f00
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level9Room01Name:
	from_rom 33:7f40
	from_rom ascii, 1
