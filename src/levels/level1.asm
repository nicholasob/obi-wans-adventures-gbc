; Level 1 room data (10 rooms).
; Pieces sit in their original ROM banks/addresses. guess: because the linker packed small items into gaps.

; === Level 1 Room 00 ===

SECTION "Level1Room00Cells", ROMX[$5500], BANK[$2a]
; 256 2x2 metatile cells (8 bytes each, page-aligned).
Level1Room00Cells:
	INCBIN "assets/levels/l1r00_cells.bin"

SECTION "Level1Room00CellTypes", ROMX[$7f1d], BANK[$1a]
; Packed collision type of each metatile for wCellTypes (129 bytes; unpacked 256 bytes).
Level1Room00CellTypes:
	INCBIN "gen/levels/l1r00_celltypes.bin.lz"

SECTION "Level1Room00Tiles", ROMX[$7d0d], BANK[$1b]
; 370 tiles of the background tile pool, by number.
Level1Room00Tiles:
	from_rom tiles, 370

SECTION "Level1Room00Spawns", ROMX[$7ce5], BANK[$1c]
; 13 extra spawn entries.
Level1Room00Spawns:
	from_rom spawn_entry, 13
	db $ff

SECTION "Level1Room00Waypoints", ROMX[$7d4e], BANK[$1c]
; 31 waypoint entries.
Level1Room00Waypoints:
	from_rom waypoint, 31

SECTION "Level1Room00Params", ROMX[$7f9e], BANK[$1a]
; 5-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level1Room00Params:
	db ?*5

SECTION "Level1Room00Anim", ROMX[$7fa3], BANK[$1a]
; 4 tile-animation frames.
Level1Room00Anim:
	from_rom cell_animation

SECTION "Level1Room00Map", ROMX[$7b64], BANK[$23]
; Room map: width (50), height (35), packed cell words (1075 bytes; unpacked 3500 bytes).
Level1Room00Map:
	db ?*2
	INCBIN "gen/levels/l1r00_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level1Room00Palette:
	from_rom 23:7f99
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level1Room00Name:
	from_rom 23:7fd9
	from_rom ascii, 1

; === Level 1 Room 01 ===

SECTION "Level1Room01Cells", ROMX[$7900], BANK[$24]
; 152 2x2 metatile cells (8 bytes each, page-aligned).
Level1Room01Cells:
	INCBIN "assets/levels/l1r01_cells.bin"

SECTION "Level1Room01CellTypes", ROMX[$7e08], BANK[$1c]
; Packed collision type of each metatile for wCellTypes (98 bytes; unpacked 152 bytes).
Level1Room01CellTypes:
	INCBIN "gen/levels/l1r01_celltypes.bin.lz"

SECTION "Level1Room01Tiles", ROMX[$7cd0], BANK[$20]
; 278 tiles of the background tile pool, by number.
Level1Room01Tiles:
	from_rom tiles, 278
	ds 4, 0 ; zero padding to page-aligned cells

SECTION "Level1Room01Spawns", ROMX[$7faf], BANK[$1a]
; 6 extra spawn entries.
Level1Room01Spawns:
	from_rom spawn_entry, 6
	db $ff

SECTION "Level1Room01Waypoints", ROMX[$7e6a], BANK[$1c]
; 9 waypoint entries.
Level1Room01Waypoints:
	from_rom waypoint, 9

SECTION "Level1Room01Params", ROMX[$7fe0], BANK[$1a]
; 2-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level1Room01Params:
	db ?*2

SECTION "Level1Room01Anim", ROMX[$7fe2], BANK[$1a]
; 4 tile-animation frames.
Level1Room01Anim:
	from_rom cell_animation

SECTION "Level1Room01Map", ROMX[$7dc0], BANK[$24]
; Room map: width (38), height (23), packed cell words (463 bytes; unpacked 1748 bytes).
Level1Room01Map:
	db ?*2
	INCBIN "gen/levels/l1r01_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level1Room01Palette:
	from_rom 24:7f91
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level1Room01Name:
	from_rom 24:7fd1
	from_rom ascii, 1

; === Level 1 Room 02 ===

SECTION "Level1Room02Cells", ROMX[$5d00], BANK[$2a]
; 198 2x2 metatile cells (8 bytes each, page-aligned).
Level1Room02Cells:
	INCBIN "assets/levels/l1r02_cells.bin"

SECTION "Level1Room02CellTypes", ROMX[$7ea0], BANK[$1c]
; Packed collision type of each metatile for wCellTypes (121 bytes; unpacked 198 bytes).
Level1Room02CellTypes:
	INCBIN "gen/levels/l1r02_celltypes.bin.lz"

SECTION "Level1Room02Tiles", ROMX[$795e], BANK[$25]
; 317 tiles of the background tile pool, by number.
Level1Room02Tiles:
	from_rom tiles, 317

SECTION "Level1Room02Spawns", ROMX[$7f19], BANK[$1c]
; 6 extra spawn entries.
Level1Room02Spawns:
	from_rom spawn_entry, 6
	db $ff

SECTION "Level1Room02Waypoints", ROMX[$7f4a], BANK[$1c]
; 13 waypoint entries.
Level1Room02Waypoints:
	from_rom waypoint, 13

SECTION "Level1Room02Params", ROMX[$7fee], BANK[$1a]
; 4-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level1Room02Params:
	db ?*4

SECTION "Level1Room02Anim", ROMX[$7ff2], BANK[$1a]
; 4 tile-animation frames.
Level1Room02Anim:
	from_rom cell_animation

SECTION "Level1Room02Map", ROMX[$7bd8], BANK[$25]
; Room map: width (40), height (31), packed cell words (724 bytes; unpacked 2480 bytes).
Level1Room02Map:
	db ?*2
	INCBIN "gen/levels/l1r02_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level1Room02Palette:
	from_rom 25:7eae
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level1Room02Name:
	from_rom 25:7eee
	from_rom ascii, 1

; === Level 1 Room 03 ===

SECTION "Level1Room03Cells", ROMX[$7b00], BANK[$27]
; 139 2x2 metatile cells (8 bytes each, page-aligned).
Level1Room03Cells:
	INCBIN "assets/levels/l1r03_cells.bin"

SECTION "Level1Room03CellTypes", ROMX[$7f98], BANK[$1c]
; Packed collision type of each metatile for wCellTypes (72 bytes; unpacked 139 bytes).
Level1Room03CellTypes:
	INCBIN "gen/levels/l1r03_celltypes.bin.lz"

SECTION "Level1Room03Tiles", ROMX[$7e8f], BANK[$1d]
; 173 tiles of the background tile pool, by number.
Level1Room03Tiles:
	from_rom tiles, 173

SECTION "Level1Room03Spawns", ROMX[$7fe0], BANK[$1c]
; 2 extra spawn entries.
Level1Room03Spawns:
	from_rom spawn_entry, 2
	db $ff

SECTION "Level1Room03Waypoints", ROMX[$7f25], BANK[$1f]
; 6 waypoint entries.
Level1Room03Waypoints:
	from_rom waypoint, 6

SECTION "Level1Room03Params", ROMX[$7ffe], BANK[$1a]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level1Room03Params:
	db ?

SECTION "Level1Room03Anim", ROMX[$7ff1], BANK[$1b]
; 4 tile-animation frames.
Level1Room03Anim:
	from_rom cell_animation

SECTION "Level1Room03Map", ROMX[$7b42], BANK[$26]
; Room map: width (23), height (18), packed cell words (365 bytes; unpacked 828 bytes).
Level1Room03Map:
	db ?*2
	INCBIN "gen/levels/l1r03_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level1Room03Palette:
	from_rom 26:7cb1
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level1Room03Name:
	from_rom 26:7cf1
	from_rom ascii, 1
	ds 10, 0 ; zero padding to page-aligned cells or next item

; === Level 1 Room 04 ===

SECTION "Level1Room04Cells", ROMX[$7d00], BANK[$26]
; 87 2x2 metatile cells (8 bytes each, page-aligned).
Level1Room04Cells:
	INCBIN "assets/levels/l1r04_cells.bin"

SECTION "Level1Room04CellTypes", ROMX[$7f49], BANK[$1f]
; Packed collision type of each metatile for wCellTypes (68 bytes; unpacked 87 bytes).
Level1Room04CellTypes:
	INCBIN "gen/levels/l1r04_celltypes.bin.lz"

SECTION "Level1Room04Tiles", ROMX[$7ef4], BANK[$25]
; 133 tiles of the background tile pool, by number.
Level1Room04Tiles:
	from_rom tiles, 133

SECTION "Level1Room04Spawns", ROMX[$7fe6], BANK[$1e]
; 3 extra spawn entries.
Level1Room04Spawns:
	from_rom spawn_entry, 3
	db $ff

SECTION "Level1Room04Waypoints", ROMX[$7f8d], BANK[$1f]
; 6 waypoint entries.
Level1Room04Waypoints:
	from_rom waypoint, 6

SECTION "Level1Room04Params", ROMX[$7ffd], BANK[$1b]
; 2-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level1Room04Params:
	db ?*2

SECTION "Level1Room04Anim", ROMX[$7ff1], BANK[$1c]
; 4 tile-animation frames.
Level1Room04Anim:
	from_rom cell_animation

SECTION "Level1Room04Map", ROMX[$7d21], BANK[$28]
; Room map: width (20), height (12), packed cell words (240 bytes; unpacked 480 bytes).
Level1Room04Map:
	db ?*2
	INCBIN "gen/levels/l1r04_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level1Room04Palette:
	from_rom 28:7e13
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level1Room04Name:
	from_rom 28:7e53
	from_rom ascii, 1

; === Level 1 Room 05 ===

SECTION "Level1Room05Cells", ROMX[$7f00], BANK[$20]
; 29 2x2 metatile cells (8 bytes each, page-aligned).
Level1Room05Cells:
	INCBIN "assets/levels/l1r05_cells.bin"

SECTION "Level1Room05CellTypes", ROMX[$7fe9], BANK[$1d]
; Packed collision type of each metatile for wCellTypes (23 bytes; unpacked 29 bytes).
Level1Room05CellTypes:
	INCBIN "gen/levels/l1r05_celltypes.bin.lz"

SECTION "Level1Room05Tiles", ROMX[$7fb1], BANK[$1f]
; 38 tiles of the background tile pool, by number.
Level1Room05Tiles:
	from_rom tiles, 38

SECTION "Level1Room05Spawns", ROMX[$7e57], BANK[$28]
; 23 extra spawn entries.
Level1Room05Spawns:
	from_rom spawn_entry, 23
	db $ff

SECTION "Level1Room05Waypoints", ROMX[$7f58], BANK[$27]
; 21 waypoint entries.
Level1Room05Waypoints:
	from_rom waypoint, 21

SECTION "Level1Room05Anim", ROMX[$6330], BANK[$2a]
; 4 tile-animation frames.
Level1Room05Anim:
	from_rom cell_animation

SECTION "Level1Room05Map", ROMX[$663c], BANK[$2a]
; Room map: width (36), height (37), packed cell words (524 bytes; unpacked 2664 bytes).
Level1Room05Map:
	db ?*2
	INCBIN "gen/levels/l1r05_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level1Room05Palette:
	from_rom 2a:684a
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level1Room05Name:
	from_rom 2a:688a
	from_rom ascii, 1
	ds 105, 0 ; zero padding to page-aligned cells or next item

; === Level 1 Room 06 ===

SECTION "Level1Room06Cells", ROMX[$6900], BANK[$2a]
; 152 2x2 metatile cells (8 bytes each, page-aligned).
Level1Room06Cells:
	INCBIN "assets/levels/l1r06_cells.bin"

SECTION "Level1Room06CellTypes", ROMX[$7fb5], BANK[$22]
; Packed collision type of each metatile for wCellTypes (65 bytes; unpacked 152 bytes).
Level1Room06CellTypes:
	INCBIN "gen/levels/l1r06_celltypes.bin.lz"

SECTION "Level1Room06Tiles", ROMX[$6dc0], BANK[$2a]
; 285 tiles of the background tile pool, by number.
Level1Room06Tiles:
	from_rom tiles, 285

SECTION "Level1Room06Spawns", ROMX[$7f10], BANK[$28]
; 12 extra spawn entries.
Level1Room06Spawns:
	from_rom spawn_entry, 12
	db $ff

SECTION "Level1Room06Waypoints", ROMX[$7f07], BANK[$29]
; 30 waypoint entries.
Level1Room06Waypoints:
	from_rom waypoint, 30

SECTION "Level1Room06Params", ROMX[$7fe8], BANK[$20]
; 5-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level1Room06Params:
	db ?*5

SECTION "Level1Room06Anim", ROMX[$7fed], BANK[$20]
; 4 tile-animation frames.
Level1Room06Anim:
	from_rom cell_animation

SECTION "Level1Room06Map", ROMX[$6ffa], BANK[$2a]
; Room map: width (59), height (21), packed cell words (690 bytes; unpacked 2478 bytes).
Level1Room06Map:
	db ?*2
	INCBIN "gen/levels/l1r06_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level1Room06Palette:
	from_rom 2a:72ae
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level1Room06Name:
	from_rom 2a:72ee
	from_rom ascii, 1
	ds 4, 0 ; zero padding to page-aligned cells or next item

; === Level 1 Room 07 ===

SECTION "Level1Room07Cells", ROMX[$7300], BANK[$2a]
; 68 2x2 metatile cells (8 bytes each, page-aligned).
Level1Room07Cells:
	INCBIN "assets/levels/l1r07_cells.bin"

SECTION "Level1Room07CellTypes", ROMX[$7fb8], BANK[$26]
; Packed collision type of each metatile for wCellTypes (55 bytes; unpacked 68 bytes).
Level1Room07CellTypes:
	INCBIN "gen/levels/l1r07_celltypes.bin.lz"

SECTION "Level1Room07Tiles", ROMX[$7520], BANK[$2a]
; 145 tiles of the background tile pool, by number.
Level1Room07Tiles:
	from_rom tiles, 145

SECTION "Level1Room07Spawns", ROMX[$7ff4], BANK[$21]
; 1 extra spawn entries.
Level1Room07Spawns:
	from_rom spawn_entry, 1
	db $ff

SECTION "Level1Room07Waypoints", ROMX[$7fdd], BANK[$23]
; 2 waypoint entries.
Level1Room07Waypoints:
	from_rom waypoint, 2

SECTION "Level1Room07Params", ROMX[$7ffd], BANK[$1c]
; 2-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level1Room07Params:
	db ?*2

SECTION "Level1Room07Anim", ROMX[$7fe9], BANK[$23]
; 4 tile-animation frames.
Level1Room07Anim:
	from_rom cell_animation

SECTION "Level1Room07Map", ROMX[$7642], BANK[$2a]
; Room map: width (16), height (11), packed cell words (172 bytes; unpacked 352 bytes).
Level1Room07Map:
	db ?*2
	INCBIN "gen/levels/l1r07_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level1Room07Palette:
	from_rom 2a:76f0
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level1Room07Name:
	from_rom 2a:7730
	from_rom ascii, 1
	ds 187, 0 ; zero padding to page-aligned cells or next item

; === Level 1 Room 08 ===

SECTION "Level1Room08Cells", ROMX[$7800], BANK[$2a]
; 68 2x2 metatile cells (8 bytes each, page-aligned).
Level1Room08Cells:
	INCBIN "assets/levels/l1r08_cells.bin"

SECTION "Level1Room08CellTypes", ROMX[$7fd5], BANK[$24]
; Packed collision type of each metatile for wCellTypes (36 bytes; unpacked 68 bytes).
Level1Room08CellTypes:
	INCBIN "gen/levels/l1r08_celltypes.bin.lz"

SECTION "Level1Room08Tiles", ROMX[$7a20], BANK[$2a]
; 117 tiles of the background tile pool, by number.
Level1Room08Tiles:
	from_rom tiles, 117

SECTION "Level1Room08Spawns", ROMX[$7fd6], BANK[$27]
; 4 extra spawn entries.
Level1Room08Spawns:
	from_rom spawn_entry, 4
	db $ff

SECTION "Level1Room08Waypoints", ROMX[$7f71], BANK[$28]
; 6 waypoint entries.
Level1Room08Waypoints:
	from_rom waypoint, 6

SECTION "Level1Room08Params", ROMX[$7ffd], BANK[$1f]
; 3-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level1Room08Params:
	db ?*3

SECTION "Level1Room08Anim", ROMX[$7b0a], BANK[$2a]
; 4 tile-animation frames.
Level1Room08Anim:
	from_rom cell_animation

SECTION "Level1Room08Map", ROMX[$7d66], BANK[$2a]
; Room map: width (26), height (12), packed cell words (245 bytes; unpacked 624 bytes).
Level1Room08Map:
	db ?*2
	INCBIN "gen/levels/l1r08_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level1Room08Palette:
	from_rom 2a:7e5d
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level1Room08Name:
	from_rom 2a:7e9d
	from_rom ascii, 1

; === Level 1 Room 09 ===

SECTION "Level1Room09Cells", ROMX[$4000], BANK[$2b]
; 158 2x2 metatile cells (8 bytes each, page-aligned).
Level1Room09Cells:
	INCBIN "assets/levels/l1r09_cells.bin"

SECTION "Level1Room09CellTypes", ROMX[$7f95], BANK[$28]
; Packed collision type of each metatile for wCellTypes (76 bytes; unpacked 158 bytes).
Level1Room09CellTypes:
	INCBIN "gen/levels/l1r09_celltypes.bin.lz"

SECTION "Level1Room09Tiles", ROMX[$44f0], BANK[$2b]
; 260 tiles of the background tile pool, by number.
Level1Room09Tiles:
	from_rom tiles, 260

SECTION "Level1Room09Spawns", ROMX[$7eb1], BANK[$2a]
; 16 extra spawn entries.
Level1Room09Spawns:
	from_rom spawn_entry, 16
	db $ff

SECTION "Level1Room09Waypoints", ROMX[$7f32], BANK[$2a]
; 31 waypoint entries.
Level1Room09Waypoints:
	from_rom waypoint, 31

SECTION "Level1Room09Params", ROMX[$7fff], BANK[$1a]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level1Room09Params:
	db ?

SECTION "Level1Room09Anim", ROMX[$7fef], BANK[$26]
; 4 tile-animation frames.
Level1Room09Anim:
	from_rom cell_animation

SECTION "Level1Room09Map", ROMX[$46f8], BANK[$2b]
; Room map: width (40), height (20), packed cell words (503 bytes; unpacked 1600 bytes).
Level1Room09Map:
	db ?*2
	INCBIN "gen/levels/l1r09_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level1Room09Palette:
	from_rom 2b:48f1
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level1Room09Name:
	from_rom 2b:4931
	from_rom ascii, 1
	ds 203, 0 ; zero padding to page-aligned cells or next item
