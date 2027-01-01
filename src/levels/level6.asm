; Level 6 room data (12 rooms).
; Pieces sit in their original ROM banks/addresses. guess: because the linker packed small items into gaps.

; === Level 6 Room 00 ===

SECTION "Level6Room00Cells", ROMX[$7800], BANK[$2f]
; 139 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room00Cells:
	INCBIN "assets/levels/l6r00_cells.bin"

SECTION "Level6Room00CellTypes", ROMX[$7c58], BANK[$2f]
; Packed collision type of each metatile for wCellTypes (84 bytes; unpacked 139 bytes).
Level6Room00CellTypes:
	INCBIN "gen/levels/l6r00_celltypes.bin.lz"

SECTION "Level6Room00Tiles", ROMX[$7cac], BANK[$2f]
; 304 tiles of the background tile pool, by number.
Level6Room00Tiles:
	from_rom tiles, 304

SECTION "Level6Room00Spawns", ROMX[$7f0c], BANK[$2f]
; 8 extra spawn entries.
Level6Room00Spawns:
	from_rom spawn_entry, 8
	db $ff

SECTION "Level6Room00Waypoints", ROMX[$7f4d], BANK[$2f]
; 22 waypoint entries.
Level6Room00Waypoints:
	from_rom waypoint, 22

SECTION "Level6Room00Anim", ROMX[$7fd1], BANK[$2f]
; 4 tile-animation frames.
Level6Room00Anim:
	from_rom cell_animation

SECTION "Level6Room00Map", ROMX[$4000], BANK[$30]
; Room map: width (35), height (20), packed cell words (942 bytes; unpacked 1400 bytes).
Level6Room00Map:
	db ?*2
	INCBIN "gen/levels/l6r00_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room00Palette:
	from_rom 30:43b0
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room00Name:
	from_rom 30:43f0
	from_rom ascii, 1
	ds 4, 0 ; zero padding to page-aligned cells or next item

; === Level 6 Room 01 ===

SECTION "Level6Room01Cells", ROMX[$4400], BANK[$30]
; 226 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room01Cells:
	INCBIN "assets/levels/l6r01_cells.bin"

SECTION "Level6Room01CellTypes", ROMX[$4b10], BANK[$30]
; Packed collision type of each metatile for wCellTypes (110 bytes; unpacked 226 bytes).
Level6Room01CellTypes:
	INCBIN "gen/levels/l6r01_celltypes.bin.lz"

SECTION "Level6Room01Tiles", ROMX[$4b7e], BANK[$30]
; 509 tiles of the background tile pool, by number.
Level6Room01Tiles:
	from_rom tiles, 509

SECTION "Level6Room01Spawns", ROMX[$4f78], BANK[$30]
; 9 extra spawn entries.
Level6Room01Spawns:
	from_rom spawn_entry, 9
	db $ff

SECTION "Level6Room01Waypoints", ROMX[$4fc1], BANK[$30]
; 6 waypoint entries.
Level6Room01Waypoints:
	from_rom waypoint, 6

SECTION "Level6Room01Params", ROMX[$7ffc], BANK[$26]
; 4-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level6Room01Params:
	db ?*4

SECTION "Level6Room01Anim", ROMX[$7fdd], BANK[$2f]
; 4 tile-animation frames.
Level6Room01Anim:
	from_rom cell_animation

SECTION "Level6Room01Map", ROMX[$4fe5], BANK[$30]
; Room map: width (43), height (24), packed cell words (1245 bytes; unpacked 2064 bytes).
Level6Room01Map:
	db ?*2
	INCBIN "gen/levels/l6r01_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room01Palette:
	from_rom 30:54c4
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room01Name:
	from_rom 30:5504
	from_rom ascii, 1
	ds 240, 0 ; zero padding to page-aligned cells or next item

; === Level 6 Room 02 ===

SECTION "Level6Room02Cells", ROMX[$5600], BANK[$30]
; 64 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room02Cells:
	INCBIN "assets/levels/l6r02_cells.bin"

SECTION "Level6Room02CellTypes", ROMX[$5800], BANK[$30]
; Packed collision type of each metatile for wCellTypes (42 bytes; unpacked 64 bytes).
Level6Room02CellTypes:
	INCBIN "gen/levels/l6r02_celltypes.bin.lz"

SECTION "Level6Room02Tiles", ROMX[$582a], BANK[$30]
; 167 tiles of the background tile pool, by number.
Level6Room02Tiles:
	from_rom tiles, 167

SECTION "Level6Room02Spawns", ROMX[$7fe9], BANK[$2f]
; 2 extra spawn entries.
Level6Room02Spawns:
	from_rom spawn_entry, 2
	db $ff

SECTION "Level6Room02Waypoints", ROMX[$7ff9], BANK[$2d]
; 1 waypoint entries.
Level6Room02Waypoints:
	from_rom waypoint, 1

SECTION "Level6Room02Anim", ROMX[$5978], BANK[$30]
; 4 tile-animation frames.
Level6Room02Anim:
	from_rom cell_animation

SECTION "Level6Room02Map", ROMX[$5984], BANK[$30]
; Room map: width (11), height (12), packed cell words (203 bytes; unpacked 264 bytes).
Level6Room02Map:
	db ?*2
	INCBIN "gen/levels/l6r02_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room02Palette:
	from_rom 30:5a51
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room02Name:
	from_rom 30:5a91
	from_rom ascii, 1
	ds 99, 0 ; zero padding to page-aligned cells or next item

; === Level 6 Room 03 ===

SECTION "Level6Room03Cells", ROMX[$5b00], BANK[$30]
; 105 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room03Cells:
	INCBIN "assets/levels/l6r03_cells.bin"

SECTION "Level6Room03CellTypes", ROMX[$5e48], BANK[$30]
; Packed collision type of each metatile for wCellTypes (34 bytes; unpacked 105 bytes).
Level6Room03CellTypes:
	INCBIN "gen/levels/l6r03_celltypes.bin.lz"

SECTION "Level6Room03Tiles", ROMX[$5e6a], BANK[$30]
; 240 tiles of the background tile pool, by number.
Level6Room03Tiles:
	from_rom tiles, 240

SECTION "Level6Room03Spawns", ROMX[$604a], BANK[$30]
; 5 extra spawn entries.
Level6Room03Spawns:
	from_rom spawn_entry, 5
	db $ff

SECTION "Level6Room03Waypoints", ROMX[$6073], BANK[$30]
; 2 waypoint entries.
Level6Room03Waypoints:
	from_rom waypoint, 2

SECTION "Level6Room03Params", ROMX[$7ffc], BANK[$2e]
; 4-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level6Room03Params:
	db ?*4

SECTION "Level6Room03Anim", ROMX[$607f], BANK[$30]
; 4 tile-animation frames.
Level6Room03Anim:
	from_rom cell_animation

SECTION "Level6Room03Map", ROMX[$608b], BANK[$30]
; Room map: width (30), height (11), packed cell words (468 bytes; unpacked 660 bytes).
Level6Room03Map:
	db ?*2
	INCBIN "gen/levels/l6r03_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room03Palette:
	from_rom 30:6261
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room03Name:
	from_rom 30:62a1
	from_rom ascii, 1
	ds 84, 0 ; zero padding to page-aligned cells or next item

; === Level 6 Room 04 ===

SECTION "Level6Room04Cells", ROMX[$6300], BANK[$30]
; 125 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room04Cells:
	INCBIN "assets/levels/l6r04_cells.bin"

SECTION "Level6Room04CellTypes", ROMX[$66e8], BANK[$30]
; Packed collision type of each metatile for wCellTypes (52 bytes; unpacked 125 bytes).
Level6Room04CellTypes:
	INCBIN "gen/levels/l6r04_celltypes.bin.lz"

SECTION "Level6Room04Tiles", ROMX[$671c], BANK[$30]
; 230 tiles of the background tile pool, by number.
Level6Room04Tiles:
	from_rom tiles, 230

SECTION "Level6Room04Spawns", ROMX[$68e8], BANK[$30]
; 10 extra spawn entries.
Level6Room04Spawns:
	from_rom spawn_entry, 10
	db $ff

SECTION "Level6Room04Waypoints", ROMX[$6939], BANK[$30]
; 5 waypoint entries.
Level6Room04Waypoints:
	from_rom waypoint, 5

SECTION "Level6Room04Params", ROMX[$7ffd], BANK[$2b]
; 3-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level6Room04Params:
	db ?*3

SECTION "Level6Room04Anim", ROMX[$6957], BANK[$30]
; 4 tile-animation frames.
Level6Room04Anim:
	from_rom cell_animation

SECTION "Level6Room04Map", ROMX[$6963], BANK[$30]
; Room map: width (38), height (13), packed cell words (568 bytes; unpacked 988 bytes).
Level6Room04Map:
	db ?*2
	INCBIN "gen/levels/l6r04_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room04Palette:
	from_rom 30:6b9d
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room04Name:
	from_rom 30:6bdd
	from_rom ascii, 1
	ds 26, 0 ; zero padding to page-aligned cells or next item

; === Level 6 Room 05 ===

SECTION "Level6Room05Cells", ROMX[$6c00], BANK[$30]
; 143 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room05Cells:
	INCBIN "assets/levels/l6r05_cells.bin"

SECTION "Level6Room05CellTypes", ROMX[$7078], BANK[$30]
; Packed collision type of each metatile for wCellTypes (61 bytes; unpacked 143 bytes).
Level6Room05CellTypes:
	INCBIN "gen/levels/l6r05_celltypes.bin.lz"

SECTION "Level6Room05Tiles", ROMX[$70b5], BANK[$30]
; 328 tiles of the background tile pool, by number.
Level6Room05Tiles:
	from_rom tiles, 328

SECTION "Level6Room05Spawns", ROMX[$7345], BANK[$30]
; 12 extra spawn entries.
Level6Room05Spawns:
	from_rom spawn_entry, 12
	db $ff

SECTION "Level6Room05Waypoints", ROMX[$73a6], BANK[$30]
; 3 waypoint entries.
Level6Room05Waypoints:
	from_rom waypoint, 3

SECTION "Level6Room05Params", ROMX[$7ffa], BANK[$2f]
; 5-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level6Room05Params:
	db ?*5

SECTION "Level6Room05Anim", ROMX[$73b8], BANK[$30]
; 4 tile-animation frames.
Level6Room05Anim:
	from_rom cell_animation

SECTION "Level6Room05Map", ROMX[$73c4], BANK[$30]
; Room map: width (32), height (20), packed cell words (628 bytes; unpacked 1280 bytes).
Level6Room05Map:
	db ?*2
	INCBIN "gen/levels/l6r05_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room05Palette:
	from_rom 30:763a
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room05Name:
	from_rom 30:767a
	from_rom ascii, 1
	ds 121, 0 ; zero padding to page-aligned cells or next item

; === Level 6 Room 06 ===

SECTION "Level6Room06Cells", ROMX[$7700], BANK[$30]
; 51 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room06Cells:
	INCBIN "assets/levels/l6r06_cells.bin"

SECTION "Level6Room06CellTypes", ROMX[$7898], BANK[$30]
; Packed collision type of each metatile for wCellTypes (26 bytes; unpacked 51 bytes).
Level6Room06CellTypes:
	INCBIN "gen/levels/l6r06_celltypes.bin.lz"

SECTION "Level6Room06Tiles", ROMX[$78b2], BANK[$30]
; 164 tiles of the background tile pool, by number.
Level6Room06Tiles:
	from_rom tiles, 164

SECTION "Level6Room06Spawns", ROMX[$79fa], BANK[$30]
; 3 extra spawn entries.
Level6Room06Spawns:
	from_rom spawn_entry, 3
	db $ff

SECTION "Level6Room06Waypoints", ROMX[$7a13], BANK[$30]
; 2 waypoint entries.
Level6Room06Waypoints:
	from_rom waypoint, 2

SECTION "Level6Room06Anim", ROMX[$7a1f], BANK[$30]
; 4 tile-animation frames.
Level6Room06Anim:
	from_rom cell_animation

SECTION "Level6Room06Map", ROMX[$7a2b], BANK[$30]
; Room map: width (18), height (8), packed cell words (196 bytes; unpacked 288 bytes).
Level6Room06Map:
	db ?*2
	INCBIN "gen/levels/l6r06_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room06Palette:
	from_rom 30:7af1
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room06Name:
	from_rom 30:7b31
	from_rom ascii, 1
	ds 198, 0 ; zero padding to page-aligned cells or next item

; === Level 6 Room 07 ===

SECTION "Level6Room07Cells", ROMX[$7c00], BANK[$30]
; 80 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room07Cells:
	INCBIN "assets/levels/l6r07_cells.bin"

SECTION "Level6Room07CellTypes", ROMX[$7e80], BANK[$30]
; Packed collision type of each metatile for wCellTypes (24 bytes; unpacked 80 bytes).
Level6Room07CellTypes:
	INCBIN "gen/levels/l6r07_celltypes.bin.lz"

SECTION "Level6Room07Tiles", ROMX[$4000], BANK[$31]
; 191 tiles of the background tile pool, by number.
Level6Room07Tiles:
	from_rom tiles, 191

SECTION "Level6Room07Spawns", ROMX[$7e98], BANK[$30]
; 7 extra spawn entries.
Level6Room07Spawns:
	from_rom spawn_entry, 7
	db $ff

SECTION "Level6Room07Waypoints", ROMX[$7ed1], BANK[$30]
; 12 waypoint entries.
Level6Room07Waypoints:
	from_rom waypoint, 12

SECTION "Level6Room07Params", ROMX[$7f19], BANK[$30]
; 6-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level6Room07Params:
	db ?*6

SECTION "Level6Room07Anim", ROMX[$7f1f], BANK[$30]
; 4 tile-animation frames.
Level6Room07Anim:
	from_rom cell_animation

SECTION "Level6Room07Map", ROMX[$417e], BANK[$31]
; Room map: width (30), height (11), packed cell words (374 bytes; unpacked 660 bytes).
Level6Room07Map:
	db ?*2
	INCBIN "gen/levels/l6r07_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room07Palette:
	from_rom 31:42f6
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room07Name:
	from_rom 31:4336
	from_rom ascii, 1
	ds 192, 0 ; zero padding to page-aligned cells or next item

; === Level 6 Room 08 ===

SECTION "Level6Room08Cells", ROMX[$4400], BANK[$31]
; 36 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room08Cells:
	INCBIN "assets/levels/l6r08_cells.bin"

SECTION "Level6Room08CellTypes", ROMX[$7f2b], BANK[$30]
; Packed collision type of each metatile for wCellTypes (22 bytes; unpacked 36 bytes).
Level6Room08CellTypes:
	INCBIN "gen/levels/l6r08_celltypes.bin.lz"

SECTION "Level6Room08Tiles", ROMX[$7f41], BANK[$30]
; 94 tiles of the background tile pool, by number.
Level6Room08Tiles:
	from_rom tiles, 94

SECTION "Level6Room08Spawns", ROMX[$4520], BANK[$31]
; 7 extra spawn entries.
Level6Room08Spawns:
	from_rom spawn_entry, 7
	db $ff

SECTION "Level6Room08Waypoints", ROMX[$4559], BANK[$31]
; 9 waypoint entries.
Level6Room08Waypoints:
	from_rom waypoint, 9

SECTION "Level6Room08Anim", ROMX[$458f], BANK[$31]
; 4 tile-animation frames.
Level6Room08Anim:
	from_rom cell_animation

SECTION "Level6Room08Map", ROMX[$459b], BANK[$31]
; Room map: width (12), height (16), packed cell words (202 bytes; unpacked 384 bytes).
Level6Room08Map:
	db ?*2
	INCBIN "gen/levels/l6r08_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room08Palette:
	from_rom 31:4667
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room08Name:
	from_rom 31:46a7
	from_rom ascii, 1
	ds 78, 0 ; zero padding to page-aligned cells or next item

; === Level 6 Room 09 ===

SECTION "Level6Room09Cells", ROMX[$4700], BANK[$31]
; 77 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room09Cells:
	INCBIN "assets/levels/l6r09_cells.bin"

SECTION "Level6Room09CellTypes", ROMX[$4968], BANK[$31]
; Packed collision type of each metatile for wCellTypes (32 bytes; unpacked 77 bytes).
Level6Room09CellTypes:
	INCBIN "gen/levels/l6r09_celltypes.bin.lz"

SECTION "Level6Room09Tiles", ROMX[$4988], BANK[$31]
; 166 tiles of the background tile pool, by number.
Level6Room09Tiles:
	from_rom tiles, 166

SECTION "Level6Room09Spawns", ROMX[$7fff], BANK[$28]
; 0 extra spawn entries.
Level6Room09Spawns:
	db $ff

SECTION "Level6Room09Waypoints", ROMX[$4ad4], BANK[$31]
; 2 waypoint entries.
Level6Room09Waypoints:
	from_rom waypoint, 2

SECTION "Level6Room09Params", ROMX[$7ffe], BANK[$2c]
; 2-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level6Room09Params:
	db ?*2

SECTION "Level6Room09Anim", ROMX[$4ae0], BANK[$31]
; 4 tile-animation frames.
Level6Room09Anim:
	from_rom cell_animation

SECTION "Level6Room09Map", ROMX[$4aec], BANK[$31]
; Room map: width (11), height (16), packed cell words (193 bytes; unpacked 352 bytes).
Level6Room09Map:
	db ?*2
	INCBIN "gen/levels/l6r09_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room09Palette:
	from_rom 31:4baf
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room09Name:
	from_rom 31:4bef
	from_rom ascii, 1
	ds 6, 0 ; zero padding to page-aligned cells or next item

; === Level 6 Room 10 ===

SECTION "Level6Room10Cells", ROMX[$4c00], BANK[$31]
; 56 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room10Cells:
	INCBIN "assets/levels/l6r10_cells.bin"

SECTION "Level6Room10CellTypes", ROMX[$4dc0], BANK[$31]
; Packed collision type of each metatile for wCellTypes (33 bytes; unpacked 56 bytes).
Level6Room10CellTypes:
	INCBIN "gen/levels/l6r10_celltypes.bin.lz"

SECTION "Level6Room10Tiles", ROMX[$4de1], BANK[$31]
; 131 tiles of the background tile pool, by number.
Level6Room10Tiles:
	from_rom tiles, 131

SECTION "Level6Room10Spawns", ROMX[$4ee7], BANK[$31]
; 4 extra spawn entries.
Level6Room10Spawns:
	from_rom spawn_entry, 4
	db $ff

SECTION "Level6Room10Waypoints", ROMX[$4f08], BANK[$31]
; 1 waypoint entries.
Level6Room10Waypoints:
	from_rom waypoint, 1

SECTION "Level6Room10Params", ROMX[$7ffd], BANK[$30]
; 2-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level6Room10Params:
	db ?*2

SECTION "Level6Room10Anim", ROMX[$4f0e], BANK[$31]
; 4 tile-animation frames.
Level6Room10Anim:
	from_rom cell_animation

SECTION "Level6Room10Map", ROMX[$4f1a], BANK[$31]
; Room map: width (10), height (15), packed cell words (195 bytes; unpacked 300 bytes).
Level6Room10Map:
	db ?*2
	INCBIN "gen/levels/l6r10_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room10Palette:
	from_rom 31:4fdf
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room10Name:
	from_rom 31:501f
	from_rom ascii, 1
	ds 210, 0 ; zero padding to page-aligned cells or next item

; === Level 6 Room 11 ===

SECTION "Level6Room11Cells", ROMX[$5100], BANK[$31]
; 72 2x2 metatile cells (8 bytes each, page-aligned).
Level6Room11Cells:
	INCBIN "assets/levels/l6r11_cells.bin"

SECTION "Level6Room11CellTypes", ROMX[$5340], BANK[$31]
; Packed collision type of each metatile for wCellTypes (23 bytes; unpacked 72 bytes).
Level6Room11CellTypes:
	INCBIN "gen/levels/l6r11_celltypes.bin.lz"

SECTION "Level6Room11Tiles", ROMX[$5357], BANK[$31]
; 150 tiles of the background tile pool, by number.
Level6Room11Tiles:
	from_rom tiles, 150

SECTION "Level6Room11Spawns", ROMX[$5483], BANK[$31]
; 5 extra spawn entries.
Level6Room11Spawns:
	from_rom spawn_entry, 5
	db $ff

SECTION "Level6Room11Waypoints", ROMX[$54ac], BANK[$31]
; 5 waypoint entries.
Level6Room11Waypoints:
	from_rom waypoint, 5

SECTION "Level6Room11Params", ROMX[$54ca], BANK[$31]
; 2-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level6Room11Params:
	db ?*2

SECTION "Level6Room11Anim", ROMX[$54cc], BANK[$31]
; 4 tile-animation frames.
Level6Room11Anim:
	from_rom cell_animation

SECTION "Level6Room11Map", ROMX[$54d8], BANK[$31]
; Room map: width (14), height (17), packed cell words (304 bytes; unpacked 476 bytes).
Level6Room11Map:
	db ?*2
	INCBIN "gen/levels/l6r11_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level6Room11Palette:
	from_rom 31:560a
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level6Room11Name:
	from_rom 31:564a
	from_rom ascii, 1
	ds 164, 0 ; zero padding to page-aligned cells or next item
