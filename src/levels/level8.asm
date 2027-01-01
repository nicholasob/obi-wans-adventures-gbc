; Level 8 room data (11 rooms).
; Pieces sit in their original ROM banks/addresses. guess: because the linker packed small items into gaps.

; === Level 8 Room 00 ===

SECTION "Level8Room00Cells", ROMX[$6a00], BANK[$32]
; 69 2x2 metatile cells (8 bytes each, page-aligned).
Level8Room00Cells:
	INCBIN "assets/levels/l8r00_cells.bin"

SECTION "Level8Room00CellTypes", ROMX[$6c28], BANK[$32]
; Packed collision type of each metatile for wCellTypes (39 bytes; unpacked 69 bytes).
Level8Room00CellTypes:
	INCBIN "gen/levels/l8r00_celltypes.bin.lz"

SECTION "Level8Room00Tiles", ROMX[$6c4f], BANK[$32]
; 127 tiles of the background tile pool, by number.
Level8Room00Tiles:
	from_rom tiles, 127

SECTION "Level8Room00Spawns", ROMX[$6d4d], BANK[$32]
; 15 extra spawn entries.
Level8Room00Spawns:
	from_rom spawn_entry, 15
	db $ff

SECTION "Level8Room00Waypoints", ROMX[$6dc6], BANK[$32]
; 42 waypoint entries.
Level8Room00Waypoints:
	from_rom waypoint, 42

SECTION "Level8Room00Anim", ROMX[$6ec2], BANK[$32]
; 4 tile-animation frames.
Level8Room00Anim:
	from_rom cell_animation

SECTION "Level8Room00Map", ROMX[$6ece], BANK[$32]
; Room map: width (15), height (41), packed cell words (461 bytes; unpacked 1230 bytes).
Level8Room00Map:
	db ?*2
	INCBIN "gen/levels/l8r00_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level8Room00Palette:
	from_rom 32:709d
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level8Room00Name:
	from_rom 32:70dd
	from_rom ascii, 1
	ds 23, 0 ; zero padding to page-aligned cells or next item

; === Level 8 Room 01 ===

SECTION "Level8Room01Cells", ROMX[$7100], BANK[$32]
; 68 2x2 metatile cells (8 bytes each, page-aligned).
Level8Room01Cells:
	INCBIN "assets/levels/l8r01_cells.bin"

SECTION "Level8Room01CellTypes", ROMX[$7320], BANK[$32]
; Packed collision type of each metatile for wCellTypes (33 bytes; unpacked 68 bytes).
Level8Room01CellTypes:
	INCBIN "gen/levels/l8r01_celltypes.bin.lz"

SECTION "Level8Room01Tiles", ROMX[$7341], BANK[$32]
; 116 tiles of the background tile pool, by number.
Level8Room01Tiles:
	from_rom tiles, 116

SECTION "Level8Room01Spawns", ROMX[$7429], BANK[$32]
; 13 extra spawn entries.
Level8Room01Spawns:
	from_rom spawn_entry, 13
	db $ff

SECTION "Level8Room01Waypoints", ROMX[$7492], BANK[$32]
; 30 waypoint entries.
Level8Room01Waypoints:
	from_rom waypoint, 30

SECTION "Level8Room01Anim", ROMX[$7546], BANK[$32]
; 4 tile-animation frames.
Level8Room01Anim:
	from_rom cell_animation

SECTION "Level8Room01Map", ROMX[$7552], BANK[$32]
; Room map: width (15), height (37), packed cell words (456 bytes; unpacked 1110 bytes).
Level8Room01Map:
	db ?*2
	INCBIN "gen/levels/l8r01_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level8Room01Palette:
	from_rom 32:771c
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level8Room01Name:
	from_rom 32:775c
	from_rom ascii, 1
	ds 152, 0 ; zero padding to page-aligned cells or next item

; === Level 8 Room 02 ===

SECTION "Level8Room02Cells", ROMX[$7800], BANK[$32]
; 165 2x2 metatile cells (8 bytes each, page-aligned).
Level8Room02Cells:
	INCBIN "assets/levels/l8r02_cells.bin"

SECTION "Level8Room02CellTypes", ROMX[$7d28], BANK[$32]
; Packed collision type of each metatile for wCellTypes (61 bytes; unpacked 165 bytes).
Level8Room02CellTypes:
	INCBIN "gen/levels/l8r02_celltypes.bin.lz"

SECTION "Level8Room02Tiles", ROMX[$7d65], BANK[$32]
; 243 tiles of the background tile pool, by number.
Level8Room02Tiles:
	from_rom tiles, 243

SECTION "Level8Room02Spawns", ROMX[$7f4b], BANK[$32]
; 12 extra spawn entries.
Level8Room02Spawns:
	from_rom spawn_entry, 12
	db $ff

SECTION "Level8Room02Waypoints", ROMX[$4000], BANK[$33]
; 38 waypoint entries.
Level8Room02Waypoints:
	from_rom waypoint, 38

SECTION "Level8Room02Anim", ROMX[$7fac], BANK[$32]
; 4 tile-animation frames.
Level8Room02Anim:
	from_rom cell_animation

SECTION "Level8Room02Map", ROMX[$40e4], BANK[$33]
; Room map: width (22), height (31), packed cell words (596 bytes; unpacked 1364 bytes).
Level8Room02Map:
	db ?*2
	INCBIN "gen/levels/l8r02_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level8Room02Palette:
	from_rom 33:433a
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level8Room02Name:
	from_rom 33:437a
	from_rom ascii, 1
	ds 124, 0 ; zero padding to page-aligned cells or next item

; === Level 8 Room 03 ===

SECTION "Level8Room03Cells", ROMX[$4400], BANK[$33]
; 64 2x2 metatile cells (8 bytes each, page-aligned).
Level8Room03Cells:
	INCBIN "assets/levels/l8r03_cells.bin"

SECTION "Level8Room03CellTypes", ROMX[$7fb8], BANK[$32]
; Packed collision type of each metatile for wCellTypes (15 bytes; unpacked 64 bytes).
Level8Room03CellTypes:
	INCBIN "gen/levels/l8r03_celltypes.bin.lz"

SECTION "Level8Room03Tiles", ROMX[$4600], BANK[$33]
; 94 tiles of the background tile pool, by number.
Level8Room03Tiles:
	from_rom tiles, 94

SECTION "Level8Room03Spawns", ROMX[$7fc7], BANK[$32]
; 6 extra spawn entries.
Level8Room03Spawns:
	from_rom spawn_entry, 6
	db $ff

SECTION "Level8Room03Waypoints", ROMX[$46bc], BANK[$33]
; 18 waypoint entries.
Level8Room03Waypoints:
	from_rom waypoint, 18

SECTION "Level8Room03Anim", ROMX[$4728], BANK[$33]
; 4 tile-animation frames.
Level8Room03Anim:
	from_rom cell_animation

SECTION "Level8Room03Map", ROMX[$4734], BANK[$33]
; Room map: width (32), height (12), packed cell words (285 bytes; unpacked 768 bytes).
Level8Room03Map:
	db ?*2
	INCBIN "gen/levels/l8r03_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level8Room03Palette:
	from_rom 33:4853
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level8Room03Name:
	from_rom 33:4893
	from_rom ascii, 1
	ds 99, 0 ; zero padding to page-aligned cells or next item

; === Level 8 Room 04 ===

SECTION "Level8Room04Cells", ROMX[$4900], BANK[$33]
; 92 2x2 metatile cells (8 bytes each, page-aligned).
Level8Room04Cells:
	INCBIN "assets/levels/l8r04_cells.bin"

SECTION "Level8Room04CellTypes", ROMX[$4be0], BANK[$33]
; Packed collision type of each metatile for wCellTypes (49 bytes; unpacked 92 bytes).
Level8Room04CellTypes:
	INCBIN "gen/levels/l8r04_celltypes.bin.lz"

SECTION "Level8Room04Tiles", ROMX[$4c11], BANK[$33]
; 128 tiles of the background tile pool, by number.
Level8Room04Tiles:
	from_rom tiles, 128

SECTION "Level8Room04Spawns", ROMX[$4d11], BANK[$33]
; 7 extra spawn entries.
Level8Room04Spawns:
	from_rom spawn_entry, 7
	db $ff

SECTION "Level8Room04Waypoints", ROMX[$4d4a], BANK[$33]
; 16 waypoint entries.
Level8Room04Waypoints:
	from_rom waypoint, 16

SECTION "Level8Room04Anim", ROMX[$4daa], BANK[$33]
; 4 tile-animation frames.
Level8Room04Anim:
	from_rom cell_animation

SECTION "Level8Room04Map", ROMX[$4db6], BANK[$33]
; Room map: width (29), height (14), packed cell words (325 bytes; unpacked 812 bytes).
Level8Room04Map:
	db ?*2
	INCBIN "gen/levels/l8r04_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level8Room04Palette:
	from_rom 33:4efd
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level8Room04Name:
	from_rom 33:4f3d
	from_rom ascii, 1
	ds 183, 0 ; zero padding to page-aligned cells or next item

; === Level 8 Room 05 ===

SECTION "Level8Room05Cells", ROMX[$5000], BANK[$33]
; 33 2x2 metatile cells (8 bytes each, page-aligned).
Level8Room05Cells:
	INCBIN "assets/levels/l8r05_cells.bin"

SECTION "Level8Room05CellTypes", ROMX[$5108], BANK[$33]
; Packed collision type of each metatile for wCellTypes (12 bytes; unpacked 33 bytes).
Level8Room05CellTypes:
	INCBIN "gen/levels/l8r05_celltypes.bin.lz"

SECTION "Level8Room05Tiles", ROMX[$5114], BANK[$33]
; 61 tiles of the background tile pool, by number.
Level8Room05Tiles:
	from_rom tiles, 61

SECTION "Level8Room05Spawns", ROMX[$518e], BANK[$33]
; 6 extra spawn entries.
Level8Room05Spawns:
	from_rom spawn_entry, 6
	db $ff

SECTION "Level8Room05Waypoints", ROMX[$7ff8], BANK[$32]
; 1 waypoint entries.
Level8Room05Waypoints:
	from_rom waypoint, 1
	ds 2, 0 ; zero padding to end of bank $32

SECTION "Level8Room05Anim", ROMX[$51bf], BANK[$33]
; 4 tile-animation frames.
Level8Room05Anim:
	from_rom cell_animation

SECTION "Level8Room05Map", ROMX[$51cb], BANK[$33]
; Room map: width (13), height (14), packed cell words (128 bytes; unpacked 364 bytes).
Level8Room05Map:
	db ?*2
	INCBIN "gen/levels/l8r05_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level8Room05Palette:
	from_rom 33:524d
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level8Room05Name:
	from_rom 33:528d
	from_rom ascii, 1
	ds 103, 0 ; zero padding to page-aligned cells or next item

; === Level 8 Room 06 ===

SECTION "Level8Room06Cells", ROMX[$5300], BANK[$33]
; 47 2x2 metatile cells (8 bytes each, page-aligned).
Level8Room06Cells:
	INCBIN "assets/levels/l8r06_cells.bin"

SECTION "Level8Room06CellTypes", ROMX[$5478], BANK[$33]
; Packed collision type of each metatile for wCellTypes (22 bytes; unpacked 47 bytes).
Level8Room06CellTypes:
	INCBIN "gen/levels/l8r06_celltypes.bin.lz"

SECTION "Level8Room06Tiles", ROMX[$548e], BANK[$33]
; 95 tiles of the background tile pool, by number.
Level8Room06Tiles:
	from_rom tiles, 95

SECTION "Level8Room06Spawns", ROMX[$554c], BANK[$33]
; 4 extra spawn entries.
Level8Room06Spawns:
	from_rom spawn_entry, 4
	db $ff

SECTION "Level8Room06Waypoints", ROMX[$556d], BANK[$33]
; 10 waypoint entries.
Level8Room06Waypoints:
	from_rom waypoint, 10

SECTION "Level8Room06Params", ROMX[$7fff], BANK[$2d]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level8Room06Params:
	db ?

SECTION "Level8Room06Anim", ROMX[$55a9], BANK[$33]
; 4 tile-animation frames.
Level8Room06Anim:
	from_rom cell_animation

SECTION "Level8Room06Map", ROMX[$55b5], BANK[$33]
; Room map: width (20), height (12), packed cell words (159 bytes; unpacked 480 bytes).
Level8Room06Map:
	db ?*2
	INCBIN "gen/levels/l8r06_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level8Room06Palette:
	from_rom 33:5656
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level8Room06Name:
	from_rom 33:5696
	from_rom ascii, 1
	ds 93, 0 ; zero padding to page-aligned cells or next item

; === Level 8 Room 07 ===

SECTION "Level8Room07Cells", ROMX[$5700], BANK[$33]
; 73 2x2 metatile cells (8 bytes each, page-aligned).
Level8Room07Cells:
	INCBIN "assets/levels/l8r07_cells.bin"

SECTION "Level8Room07CellTypes", ROMX[$5948], BANK[$33]
; Packed collision type of each metatile for wCellTypes (47 bytes; unpacked 73 bytes).
Level8Room07CellTypes:
	INCBIN "gen/levels/l8r07_celltypes.bin.lz"

SECTION "Level8Room07Tiles", ROMX[$5977], BANK[$33]
; 130 tiles of the background tile pool, by number.
Level8Room07Tiles:
	from_rom tiles, 130

SECTION "Level8Room07Spawns", ROMX[$5a7b], BANK[$33]
; 6 extra spawn entries.
Level8Room07Spawns:
	from_rom spawn_entry, 6
	db $ff

SECTION "Level8Room07Waypoints", ROMX[$5aac], BANK[$33]
; 23 waypoint entries.
Level8Room07Waypoints:
	from_rom waypoint, 23

SECTION "Level8Room07Params", ROMX[$7fff], BANK[$2f]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level8Room07Params:
	db ?

SECTION "Level8Room07Anim", ROMX[$5b36], BANK[$33]
; 4 tile-animation frames.
Level8Room07Anim:
	from_rom cell_animation

SECTION "Level8Room07Map", ROMX[$5b42], BANK[$33]
; Room map: width (38), height (20), packed cell words (568 bytes; unpacked 1520 bytes).
Level8Room07Map:
	db ?*2
	INCBIN "gen/levels/l8r07_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level8Room07Palette:
	from_rom 33:5d7c
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level8Room07Name:
	from_rom 33:5dbc
	from_rom ascii, 1
	ds 56, 0 ; zero padding to page-aligned cells or next item

; === Level 8 Room 08 ===

SECTION "Level8Room08Cells", ROMX[$5e00], BANK[$33]
; 54 2x2 metatile cells (8 bytes each, page-aligned).
Level8Room08Cells:
	INCBIN "assets/levels/l8r08_cells.bin"

SECTION "Level8Room08CellTypes", ROMX[$5fb0], BANK[$33]
; Packed collision type of each metatile for wCellTypes (16 bytes; unpacked 54 bytes).
Level8Room08CellTypes:
	INCBIN "gen/levels/l8r08_celltypes.bin.lz"

SECTION "Level8Room08Tiles", ROMX[$5fc0], BANK[$33]
; 105 tiles of the background tile pool, by number.
Level8Room08Tiles:
	from_rom tiles, 105

SECTION "Level8Room08Spawns", ROMX[$6092], BANK[$33]
; 3 extra spawn entries.
Level8Room08Spawns:
	from_rom spawn_entry, 3
	db $ff

SECTION "Level8Room08Waypoints", ROMX[$60ab], BANK[$33]
; 14 waypoint entries.
Level8Room08Waypoints:
	from_rom waypoint, 14

SECTION "Level8Room08Anim", ROMX[$60ff], BANK[$33]
; 4 tile-animation frames.
Level8Room08Anim:
	from_rom cell_animation

SECTION "Level8Room08Map", ROMX[$610b], BANK[$33]
; Room map: width (26), height (12), packed cell words (227 bytes; unpacked 624 bytes).
Level8Room08Map:
	db ?*2
	INCBIN "gen/levels/l8r08_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level8Room08Palette:
	from_rom 33:61f0
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level8Room08Name:
	from_rom 33:6230
	from_rom ascii, 1
	ds 200, 0 ; zero padding to page-aligned cells or next item

; === Level 8 Room 09 ===

SECTION "Level8Room09Cells", ROMX[$6300], BANK[$33]
; 101 2x2 metatile cells (8 bytes each, page-aligned).
Level8Room09Cells:
	INCBIN "assets/levels/l8r09_cells.bin"

SECTION "Level8Room09CellTypes", ROMX[$6628], BANK[$33]
; Packed collision type of each metatile for wCellTypes (25 bytes; unpacked 101 bytes).
Level8Room09CellTypes:
	INCBIN "gen/levels/l8r09_celltypes.bin.lz"

SECTION "Level8Room09Tiles", ROMX[$6641], BANK[$33]
; 106 tiles of the background tile pool, by number.
Level8Room09Tiles:
	from_rom tiles, 106

SECTION "Level8Room09Spawns", ROMX[$6715], BANK[$33]
; 3 extra spawn entries.
Level8Room09Spawns:
	from_rom spawn_entry, 3
	db $ff

SECTION "Level8Room09Waypoints", ROMX[$672e], BANK[$33]
; 9 waypoint entries.
Level8Room09Waypoints:
	from_rom waypoint, 9

SECTION "Level8Room09Params", ROMX[$7fff], BANK[$30]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level8Room09Params:
	db ?

SECTION "Level8Room09Anim", ROMX[$6764], BANK[$33]
; 4 tile-animation frames.
Level8Room09Anim:
	from_rom cell_animation

SECTION "Level8Room09Map", ROMX[$6770], BANK[$33]
; Room map: width (14), height (15), packed cell words (191 bytes; unpacked 420 bytes).
Level8Room09Map:
	db ?*2
	INCBIN "gen/levels/l8r09_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level8Room09Palette:
	from_rom 33:6831
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level8Room09Name:
	from_rom 33:6871
	from_rom ascii, 1
	ds 130, 0 ; zero padding to page-aligned cells or next item

; === Level 8 Room 10 ===

SECTION "Level8Room10Cells", ROMX[$6900], BANK[$33]
; 45 2x2 metatile cells (8 bytes each, page-aligned).
Level8Room10Cells:
	INCBIN "assets/levels/l8r10_cells.bin"

SECTION "Level8Room10CellTypes", ROMX[$6a68], BANK[$33]
; Packed collision type of each metatile for wCellTypes (24 bytes; unpacked 45 bytes).
Level8Room10CellTypes:
	INCBIN "gen/levels/l8r10_celltypes.bin.lz"

SECTION "Level8Room10Tiles", ROMX[$6a80], BANK[$33]
; 88 tiles of the background tile pool, by number.
Level8Room10Tiles:
	from_rom tiles, 88

SECTION "Level8Room10Spawns", ROMX[$6b30], BANK[$33]
; 5 extra spawn entries.
Level8Room10Spawns:
	from_rom spawn_entry, 5
	db $ff

SECTION "Level8Room10Waypoints", ROMX[$6b59], BANK[$33]
; 17 waypoint entries.
Level8Room10Waypoints:
	from_rom waypoint, 17

SECTION "Level8Room10Anim", ROMX[$6bbf], BANK[$33]
; 4 tile-animation frames.
Level8Room10Anim:
	from_rom cell_animation

SECTION "Level8Room10Map", ROMX[$6bcb], BANK[$33]
; Room map: width (16), height (14), packed cell words (204 bytes; unpacked 448 bytes).
Level8Room10Map:
	db ?*2
	INCBIN "gen/levels/l8r10_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level8Room10Palette:
	from_rom 33:6c99
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level8Room10Name:
	from_rom 33:6cd9
	from_rom ascii, 1
	ds 27, 0 ; zero padding to page-aligned cells or next item
