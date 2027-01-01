; Level 2 room data (11 rooms).
; Pieces sit in their original ROM banks/addresses. guess: because the linker packed small items into gaps.

; === Level 2 Room 00 ===

SECTION "Level2Room00Cells", ROMX[$4a00], BANK[$2b]
; 37 2x2 metatile cells (8 bytes each, page-aligned).
Level2Room00Cells:
	INCBIN "assets/levels/l2r00_cells.bin"

SECTION "Level2Room00CellTypes", ROMX[$7fbb], BANK[$29]
; Packed collision type of each metatile for wCellTypes (37 bytes; unpacked 37 bytes).
Level2Room00CellTypes:
	INCBIN "gen/levels/l2r00_celltypes.bin.lz"

SECTION "Level2Room00Tiles", ROMX[$4b28], BANK[$2b]
; 41 tiles of the background tile pool, by number.
Level2Room00Tiles:
	from_rom tiles, 41

SECTION "Level2Room00Spawns", ROMX[$4b7a], BANK[$2b]
; 4 extra spawn entries.
Level2Room00Spawns:
	from_rom spawn_entry, 4
	db $ff

SECTION "Level2Room00Waypoints", ROMX[$7fe1], BANK[$28]
; 2 waypoint entries.
Level2Room00Waypoints:
	from_rom waypoint, 2

SECTION "Level2Room00Anim", ROMX[$7fed], BANK[$28]
; 4 tile-animation frames.
Level2Room00Anim:
	from_rom cell_animation

SECTION "Level2Room00Map", ROMX[$4b9b], BANK[$2b]
; Room map: width (18), height (11), packed cell words (139 bytes; unpacked 396 bytes).
Level2Room00Map:
	db ?*2
	INCBIN "gen/levels/l2r00_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level2Room00Palette:
	from_rom 2b:4c28
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level2Room00Name:
	from_rom 2b:4c68
	from_rom ascii, 1
	ds 141, 0 ; zero padding to page-aligned cells or next item

; === Level 2 Room 01 ===

SECTION "Level2Room01Cells", ROMX[$4d00], BANK[$2b]
; 79 2x2 metatile cells (8 bytes each, page-aligned).
Level2Room01Cells:
	INCBIN "assets/levels/l2r01_cells.bin"

SECTION "Level2Room01CellTypes", ROMX[$4f78], BANK[$2b]
; Packed collision type of each metatile for wCellTypes (51 bytes; unpacked 79 bytes).
Level2Room01CellTypes:
	INCBIN "gen/levels/l2r01_celltypes.bin.lz"

SECTION "Level2Room01Tiles", ROMX[$4fab], BANK[$2b]
; 120 tiles of the background tile pool, by number.
Level2Room01Tiles:
	from_rom tiles, 120

SECTION "Level2Room01Spawns", ROMX[$7fe0], BANK[$29]
; 3 extra spawn entries.
Level2Room01Spawns:
	from_rom spawn_entry, 3
	db $ff

SECTION "Level2Room01Waypoints", ROMX[$509b], BANK[$2b]
; 6 waypoint entries.
Level2Room01Waypoints:
	from_rom waypoint, 6

SECTION "Level2Room01Params", ROMX[$7fff], BANK[$1b]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level2Room01Params:
	db ?

SECTION "Level2Room01Anim", ROMX[$7fec], BANK[$2a]
; 4 tile-animation frames.
Level2Room01Anim:
	from_rom cell_animation

SECTION "Level2Room01Map", ROMX[$50bf], BANK[$2b]
; Room map: width (20), height (12), packed cell words (206 bytes; unpacked 480 bytes).
Level2Room01Map:
	db ?*2
	INCBIN "gen/levels/l2r01_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level2Room01Palette:
	from_rom 2b:518f
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level2Room01Name:
	from_rom 2b:51cf
	from_rom ascii, 1
	ds 40, 0 ; zero padding to page-aligned cells or next item

; === Level 2 Room 02 ===

SECTION "Level2Room02Cells", ROMX[$5200], BANK[$2b]
; 43 2x2 metatile cells (8 bytes each, page-aligned).
Level2Room02Cells:
	INCBIN "assets/levels/l2r02_cells.bin"

SECTION "Level2Room02CellTypes", ROMX[$5358], BANK[$2b]
; Packed collision type of each metatile for wCellTypes (42 bytes; unpacked 43 bytes).
Level2Room02CellTypes:
	INCBIN "gen/levels/l2r02_celltypes.bin.lz"

SECTION "Level2Room02Tiles", ROMX[$5382], BANK[$2b]
; 51 tiles of the background tile pool, by number.
Level2Room02Tiles:
	from_rom tiles, 51

SECTION "Level2Room02Spawns", ROMX[$7ff6], BANK[$22]
; 1 extra spawn entries.
Level2Room02Spawns:
	from_rom spawn_entry, 1
	db $ff

SECTION "Level2Room02Waypoints", ROMX[$53e8], BANK[$2b]
; 2 waypoint entries.
Level2Room02Waypoints:
	from_rom waypoint, 2

SECTION "Level2Room02Params", ROMX[$7fff], BANK[$1c]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level2Room02Params:
	db ?

SECTION "Level2Room02Anim", ROMX[$53f4], BANK[$2b]
; 4 tile-animation frames.
Level2Room02Anim:
	from_rom cell_animation

SECTION "Level2Room02Map", ROMX[$5400], BANK[$2b]
; Room map: width (20), height (12), packed cell words (133 bytes; unpacked 480 bytes).
Level2Room02Map:
	db ?*2
	INCBIN "gen/levels/l2r02_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level2Room02Palette:
	from_rom 2b:5487
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level2Room02Name:
	from_rom 2b:54c7
	from_rom ascii, 1
	ds 49, 0 ; zero padding to page-aligned cells or next item

; === Level 2 Room 03 ===

SECTION "Level2Room03Cells", ROMX[$5500], BANK[$2b]
; 50 2x2 metatile cells (8 bytes each, page-aligned).
Level2Room03Cells:
	INCBIN "assets/levels/l2r03_cells.bin"

SECTION "Level2Room03CellTypes", ROMX[$5690], BANK[$2b]
; Packed collision type of each metatile for wCellTypes (49 bytes; unpacked 50 bytes).
Level2Room03CellTypes:
	INCBIN "gen/levels/l2r03_celltypes.bin.lz"

SECTION "Level2Room03Tiles", ROMX[$56c1], BANK[$2b]
; 62 tiles of the background tile pool, by number.
Level2Room03Tiles:
	from_rom tiles, 62

SECTION "Level2Room03Spawns", ROMX[$7ff5], BANK[$23]
; 1 extra spawn entries.
Level2Room03Spawns:
	from_rom spawn_entry, 1
	db $ff

SECTION "Level2Room03Waypoints", ROMX[$7ff9], BANK[$20]
; 1 waypoint entries.
Level2Room03Waypoints:
	from_rom waypoint, 1

SECTION "Level2Room03Params", ROMX[$7fff], BANK[$1e]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level2Room03Params:
	db ?

SECTION "Level2Room03Anim", ROMX[$573d], BANK[$2b]
; 4 tile-animation frames.
Level2Room03Anim:
	from_rom cell_animation

SECTION "Level2Room03Map", ROMX[$5749], BANK[$2b]
; Room map: width (20), height (12), packed cell words (139 bytes; unpacked 480 bytes).
Level2Room03Map:
	db ?*2
	INCBIN "gen/levels/l2r03_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level2Room03Palette:
	from_rom 2b:57d6
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level2Room03Name:
	from_rom 2b:5816
	from_rom ascii, 1
	ds 226, 0 ; zero padding to page-aligned cells or next item

; === Level 2 Room 04 ===

SECTION "Level2Room04Cells", ROMX[$5900], BANK[$2b]
; 54 2x2 metatile cells (8 bytes each, page-aligned).
Level2Room04Cells:
	INCBIN "assets/levels/l2r04_cells.bin"

SECTION "Level2Room04CellTypes", ROMX[$5ab0], BANK[$2b]
; Packed collision type of each metatile for wCellTypes (48 bytes; unpacked 54 bytes).
Level2Room04CellTypes:
	INCBIN "gen/levels/l2r04_celltypes.bin.lz"

SECTION "Level2Room04Tiles", ROMX[$5ae0], BANK[$2b]
; 89 tiles of the background tile pool, by number.
Level2Room04Tiles:
	from_rom tiles, 89

SECTION "Level2Room04Spawns", ROMX[$7ff7], BANK[$27]
; 1 extra spawn entries.
Level2Room04Spawns:
	from_rom spawn_entry, 1
	db $ff

SECTION "Level2Room04Waypoints", ROMX[$7ff9], BANK[$24]
; 1 waypoint entries.
Level2Room04Waypoints:
	from_rom waypoint, 1

SECTION "Level2Room04Params", ROMX[$7fff], BANK[$20]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level2Room04Params:
	db ?

SECTION "Level2Room04Anim", ROMX[$5b92], BANK[$2b]
; 4 tile-animation frames.
Level2Room04Anim:
	from_rom cell_animation

SECTION "Level2Room04Map", ROMX[$5b9e], BANK[$2b]
; Room map: width (20), height (12), packed cell words (171 bytes; unpacked 480 bytes).
Level2Room04Map:
	db ?*2
	INCBIN "gen/levels/l2r04_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level2Room04Palette:
	from_rom 2b:5c4b
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level2Room04Name:
	from_rom 2b:5c8b
	from_rom ascii, 1
	ds 107, 0 ; zero padding to page-aligned cells or next item

; === Level 2 Room 05 ===

SECTION "Level2Room05Cells", ROMX[$5d00], BANK[$2b]
; 185 2x2 metatile cells (8 bytes each, page-aligned).
Level2Room05Cells:
	INCBIN "assets/levels/l2r05_cells.bin"

SECTION "Level2Room05CellTypes", ROMX[$62c8], BANK[$2b]
; Packed collision type of each metatile for wCellTypes (76 bytes; unpacked 185 bytes).
Level2Room05CellTypes:
	INCBIN "gen/levels/l2r05_celltypes.bin.lz"

SECTION "Level2Room05Tiles", ROMX[$6314], BANK[$2b]
; 298 tiles of the background tile pool, by number.
Level2Room05Tiles:
	from_rom tiles, 298

SECTION "Level2Room05Spawns", ROMX[$6568], BANK[$2b]
; 13 extra spawn entries.
Level2Room05Spawns:
	from_rom spawn_entry, 13
	db $ff

SECTION "Level2Room05Waypoints", ROMX[$65d1], BANK[$2b]
; 28 waypoint entries.
Level2Room05Waypoints:
	from_rom waypoint, 28

SECTION "Level2Room05Params", ROMX[$6679], BANK[$2b]
; 16-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level2Room05Params:
	db ?*16

SECTION "Level2Room05Anim", ROMX[$6689], BANK[$2b]
; 4 tile-animation frames.
Level2Room05Anim:
	from_rom cell_animation

SECTION "Level2Room05Map", ROMX[$6695], BANK[$2b]
; Room map: width (39), height (13), packed cell words (464 bytes; unpacked 1014 bytes).
Level2Room05Map:
	db ?*2
	INCBIN "gen/levels/l2r05_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level2Room05Palette:
	from_rom 2b:6867
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level2Room05Name:
	from_rom 2b:68a7
	from_rom ascii, 1
	ds 81, 0 ; zero padding to page-aligned cells or next item

; === Level 2 Room 06 ===

SECTION "Level2Room06Cells", ROMX[$6900], BANK[$2b]
; 110 2x2 metatile cells (8 bytes each, page-aligned).
Level2Room06Cells:
	INCBIN "assets/levels/l2r06_cells.bin"

SECTION "Level2Room06CellTypes", ROMX[$6c70], BANK[$2b]
; Packed collision type of each metatile for wCellTypes (42 bytes; unpacked 110 bytes).
Level2Room06CellTypes:
	INCBIN "gen/levels/l2r06_celltypes.bin.lz"

SECTION "Level2Room06Tiles", ROMX[$6c9a], BANK[$2b]
; 192 tiles of the background tile pool, by number.
Level2Room06Tiles:
	from_rom tiles, 192

SECTION "Level2Room06Spawns", ROMX[$6e1a], BANK[$2b]
; 3 extra spawn entries.
Level2Room06Spawns:
	from_rom spawn_entry, 3
	db $ff

SECTION "Level2Room06Waypoints", ROMX[$6e33], BANK[$2b]
; 7 waypoint entries.
Level2Room06Waypoints:
	from_rom waypoint, 7

SECTION "Level2Room06Params", ROMX[$6e5d], BANK[$2b]
; 11-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level2Room06Params:
	db ?*11

SECTION "Level2Room06Anim", ROMX[$6e68], BANK[$2b]
; 4 tile-animation frames.
Level2Room06Anim:
	from_rom cell_animation

SECTION "Level2Room06Map", ROMX[$6fd4], BANK[$2b]
; Room map: width (20), height (12), packed cell words (201 bytes; unpacked 480 bytes).
Level2Room06Map:
	db ?*2
	INCBIN "gen/levels/l2r06_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level2Room06Palette:
	from_rom 2b:709f
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level2Room06Name:
	from_rom 2b:70df
	from_rom ascii, 1
	ds 22, 0 ; zero padding to page-aligned cells or next item

; === Level 2 Room 07 ===

SECTION "Level2Room07Cells", ROMX[$7100], BANK[$2b]
; 157 2x2 metatile cells (8 bytes each, page-aligned).
Level2Room07Cells:
	INCBIN "assets/levels/l2r07_cells.bin"

SECTION "Level2Room07CellTypes", ROMX[$75e8], BANK[$2b]
; Packed collision type of each metatile for wCellTypes (50 bytes; unpacked 157 bytes).
Level2Room07CellTypes:
	INCBIN "gen/levels/l2r07_celltypes.bin.lz"

SECTION "Level2Room07Tiles", ROMX[$761a], BANK[$2b]
; 285 tiles of the background tile pool, by number.
Level2Room07Tiles:
	from_rom tiles, 285

SECTION "Level2Room07Spawns", ROMX[$7854], BANK[$2b]
; 12 extra spawn entries.
Level2Room07Spawns:
	from_rom spawn_entry, 12
	db $ff

SECTION "Level2Room07Waypoints", ROMX[$78b5], BANK[$2b]
; 23 waypoint entries.
Level2Room07Waypoints:
	from_rom waypoint, 23

SECTION "Level2Room07Params", ROMX[$793f], BANK[$2b]
; 17-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level2Room07Params:
	db ?*17

SECTION "Level2Room07Anim", ROMX[$7950], BANK[$2b]
; 4 tile-animation frames.
Level2Room07Anim:
	from_rom cell_animation

SECTION "Level2Room07Map", ROMX[$7a2c], BANK[$2b]
; Room map: width (40), height (18), packed cell words (504 bytes; unpacked 1440 bytes).
Level2Room07Map:
	db ?*2
	INCBIN "gen/levels/l2r07_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level2Room07Palette:
	from_rom 2b:7c26
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level2Room07Name:
	from_rom 2b:7c66
	from_rom ascii, 1

; === Level 2 Room 08 ===

SECTION "Level2Room08Cells", ROMX[$4000], BANK[$2c]
; 106 2x2 metatile cells (8 bytes each, page-aligned).
Level2Room08Cells:
	INCBIN "assets/levels/l2r08_cells.bin"

SECTION "Level2Room08CellTypes", ROMX[$7c6f], BANK[$2b]
; Packed collision type of each metatile for wCellTypes (42 bytes; unpacked 106 bytes).
Level2Room08CellTypes:
	INCBIN "gen/levels/l2r08_celltypes.bin.lz"

SECTION "Level2Room08Tiles", ROMX[$7c99], BANK[$2b]
; 221 tiles of the background tile pool, by number.
Level2Room08Tiles:
	from_rom tiles, 221

SECTION "Level2Room08Spawns", ROMX[$7e53], BANK[$2b]
; 4 extra spawn entries.
Level2Room08Spawns:
	from_rom spawn_entry, 4
	db $ff

SECTION "Level2Room08Waypoints", ROMX[$7e74], BANK[$2b]
; 2 waypoint entries.
Level2Room08Waypoints:
	from_rom waypoint, 2

SECTION "Level2Room08Params", ROMX[$7ff8], BANK[$2a]
; 8-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level2Room08Params:
	db ?*8

SECTION "Level2Room08Anim", ROMX[$7e80], BANK[$2b]
; 4 tile-animation frames.
Level2Room08Anim:
	from_rom cell_animation

SECTION "Level2Room08Map", ROMX[$4350], BANK[$2c]
; Room map: width (34), height (15), packed cell words (445 bytes; unpacked 1020 bytes).
Level2Room08Map:
	db ?*2
	INCBIN "gen/levels/l2r08_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level2Room08Palette:
	from_rom 2c:450f
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level2Room08Name:
	from_rom 2c:454f
	from_rom ascii, 1
	ds 166, 0 ; zero padding to page-aligned cells or next item

; === Level 2 Room 09 ===

SECTION "Level2Room09Cells", ROMX[$4600], BANK[$2c]
; 111 2x2 metatile cells (8 bytes each, page-aligned).
Level2Room09Cells:
	INCBIN "assets/levels/l2r09_cells.bin"

SECTION "Level2Room09CellTypes", ROMX[$7f4c], BANK[$2b]
; Packed collision type of each metatile for wCellTypes (49 bytes; unpacked 111 bytes).
Level2Room09CellTypes:
	INCBIN "gen/levels/l2r09_celltypes.bin.lz"

SECTION "Level2Room09Tiles", ROMX[$4978], BANK[$2c]
; 234 tiles of the background tile pool, by number.
Level2Room09Tiles:
	from_rom tiles, 234

SECTION "Level2Room09Spawns", ROMX[$7f7d], BANK[$2b]
; 10 extra spawn entries.
Level2Room09Spawns:
	from_rom spawn_entry, 10
	db $ff

SECTION "Level2Room09Waypoints", ROMX[$4b4c], BANK[$2c]
; 21 waypoint entries.
Level2Room09Waypoints:
	from_rom waypoint, 21

SECTION "Level2Room09Params", ROMX[$7ffd], BANK[$21]
; 3-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level2Room09Params:
	db ?*3

SECTION "Level2Room09Anim", ROMX[$7fce], BANK[$2b]
; 4 tile-animation frames.
Level2Room09Anim:
	from_rom cell_animation

SECTION "Level2Room09Map", ROMX[$4bca], BANK[$2c]
; Room map: width (15), height (25), packed cell words (309 bytes; unpacked 750 bytes).
Level2Room09Map:
	db ?*2
	INCBIN "gen/levels/l2r09_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level2Room09Palette:
	from_rom 2c:4d01
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level2Room09Name:
	from_rom 2c:4d41
	from_rom ascii, 1
	ds 179, 0 ; zero padding to page-aligned cells or next item

; === Level 2 Room 10 ===

SECTION "Level2Room10Cells", ROMX[$4e00], BANK[$2c]
; 118 2x2 metatile cells (8 bytes each, page-aligned).
Level2Room10Cells:
	INCBIN "assets/levels/l2r10_cells.bin"

SECTION "Level2Room10CellTypes", ROMX[$7fda], BANK[$2b]
; Packed collision type of each metatile for wCellTypes (24 bytes; unpacked 118 bytes).
Level2Room10CellTypes:
	INCBIN "gen/levels/l2r10_celltypes.bin.lz"

SECTION "Level2Room10Tiles", ROMX[$51b0], BANK[$2c]
; 239 tiles of the background tile pool, by number.
Level2Room10Tiles:
	from_rom tiles, 239

SECTION "Level2Room10Spawns", ROMX[$538e], BANK[$2c]
; 6 extra spawn entries.
Level2Room10Spawns:
	from_rom spawn_entry, 6
	db $ff

SECTION "Level2Room10Waypoints", ROMX[$7ff9], BANK[$28]
; 1 waypoint entries.
Level2Room10Waypoints:
	from_rom waypoint, 1

SECTION "Level2Room10Params", ROMX[$7ff2], BANK[$2b]
; 11-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level2Room10Params:
	db ?*11

SECTION "Level2Room10Anim", ROMX[$53bf], BANK[$2c]
; 4 tile-animation frames.
Level2Room10Anim:
	from_rom cell_animation

SECTION "Level2Room10Map", ROMX[$56ab], BANK[$2c]
; Room map: width (15), height (14), packed cell words (162 bytes; unpacked 420 bytes).
Level2Room10Map:
	db ?*2
	INCBIN "gen/levels/l2r10_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level2Room10Palette:
	from_rom 2c:574f
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level2Room10Name:
	from_rom 2c:578f
	from_rom ascii, 1
	ds 106, 0 ; zero padding to page-aligned cells or next item
