; Level 5 room data (9 rooms).
; Pieces sit in their original ROM banks/addresses. guess: because the linker packed small items into gaps.

; === Level 5 Room 00 ===

SECTION "Level5Room00Cells", ROMX[$6500], BANK[$2e]
; 155 2x2 metatile cells (8 bytes each, page-aligned).
Level5Room00Cells:
	INCBIN "assets/levels/l5r00_cells.bin"

SECTION "Level5Room00CellTypes", ROMX[$7f5d], BANK[$2d]
; Packed collision type of each metatile for wCellTypes (83 bytes; unpacked 155 bytes).
Level5Room00CellTypes:
	INCBIN "gen/levels/l5r00_celltypes.bin.lz"

SECTION "Level5Room00Tiles", ROMX[$69d8], BANK[$2e]
; 146 tiles of the background tile pool, by number.
Level5Room00Tiles:
	from_rom tiles, 146

SECTION "Level5Room00Spawns", ROMX[$7fb0], BANK[$2d]
; 9 extra spawn entries.
Level5Room00Spawns:
	from_rom spawn_entry, 9
	db $ff

SECTION "Level5Room00Waypoints", ROMX[$6afc], BANK[$2e]
; 36 waypoint entries.
Level5Room00Waypoints:
	from_rom waypoint, 36

SECTION "Level5Room00Anim", ROMX[$6bd4], BANK[$2e]
; 4 tile-animation frames.
Level5Room00Anim:
	from_rom cell_animation

SECTION "Level5Room00Map", ROMX[$6be0], BANK[$2e]
; Room map: width (49), height (22), packed cell words (1003 bytes; unpacked 2156 bytes).
Level5Room00Map:
	db ?*2
	INCBIN "gen/levels/l5r00_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level5Room00Palette:
	from_rom 2e:6fcd
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level5Room00Name:
	from_rom 2e:700d
	from_rom ascii, 1
	ds 232, 0 ; zero padding to page-aligned cells or next item

; === Level 5 Room 01 ===

SECTION "Level5Room01Cells", ROMX[$7100], BANK[$2e]
; 106 2x2 metatile cells (8 bytes each, page-aligned).
Level5Room01Cells:
	INCBIN "assets/levels/l5r01_cells.bin"

SECTION "Level5Room01CellTypes", ROMX[$7450], BANK[$2e]
; Packed collision type of each metatile for wCellTypes (79 bytes; unpacked 106 bytes).
Level5Room01CellTypes:
	INCBIN "gen/levels/l5r01_celltypes.bin.lz"

SECTION "Level5Room01Tiles", ROMX[$749f], BANK[$2e]
; 140 tiles of the background tile pool, by number.
Level5Room01Tiles:
	from_rom tiles, 140

SECTION "Level5Room01Spawns", ROMX[$75b7], BANK[$2e]
; 2 extra spawn entries.
Level5Room01Spawns:
	from_rom spawn_entry, 2
	db $ff

SECTION "Level5Room01Waypoints", ROMX[$75c8], BANK[$2e]
; 11 waypoint entries.
Level5Room01Waypoints:
	from_rom waypoint, 11

SECTION "Level5Room01Anim", ROMX[$760a], BANK[$2e]
; 4 tile-animation frames.
Level5Room01Anim:
	from_rom cell_animation

SECTION "Level5Room01Map", ROMX[$7616], BANK[$2e]
; Room map: width (36), height (25), packed cell words (564 bytes; unpacked 1800 bytes).
Level5Room01Map:
	db ?*2
	INCBIN "gen/levels/l5r01_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level5Room01Palette:
	from_rom 2e:784c
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level5Room01Name:
	from_rom 2e:788c
	from_rom ascii, 1
	ds 106, 0 ; zero padding to page-aligned cells or next item

; === Level 5 Room 02 ===

SECTION "Level5Room02Cells", ROMX[$7900], BANK[$2e]
; 103 2x2 metatile cells (8 bytes each, page-aligned).
Level5Room02Cells:
	INCBIN "assets/levels/l5r02_cells.bin"

SECTION "Level5Room02CellTypes", ROMX[$7c38], BANK[$2e]
; Packed collision type of each metatile for wCellTypes (62 bytes; unpacked 103 bytes).
Level5Room02CellTypes:
	INCBIN "gen/levels/l5r02_celltypes.bin.lz"

SECTION "Level5Room02Tiles", ROMX[$7c76], BANK[$2e]
; 183 tiles of the background tile pool, by number.
Level5Room02Tiles:
	from_rom tiles, 183

SECTION "Level5Room02Spawns", ROMX[$7de4], BANK[$2e]
; 4 extra spawn entries.
Level5Room02Spawns:
	from_rom spawn_entry, 4
	db $ff

SECTION "Level5Room02Waypoints", ROMX[$7e05], BANK[$2e]
; 13 waypoint entries.
Level5Room02Waypoints:
	from_rom waypoint, 13

SECTION "Level5Room02Params", ROMX[$7fff], BANK[$24]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level5Room02Params:
	db ?

SECTION "Level5Room02Anim", ROMX[$7e53], BANK[$2e]
; 4 tile-animation frames.
Level5Room02Anim:
	from_rom cell_animation

SECTION "Level5Room02Map", ROMX[$4000], BANK[$2f]
; Room map: width (24), height (20), packed cell words (348 bytes; unpacked 960 bytes).
Level5Room02Map:
	db ?*2
	INCBIN "gen/levels/l5r02_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level5Room02Palette:
	from_rom 2f:415e
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level5Room02Name:
	from_rom 2f:419e
	from_rom ascii, 1
	ds 83, 0 ; zero padding to page-aligned cells or next item

; === Level 5 Room 03 ===

SECTION "Level5Room03Cells", ROMX[$4200], BANK[$2f]
; 48 2x2 metatile cells (8 bytes each, page-aligned).
Level5Room03Cells:
	INCBIN "assets/levels/l5r03_cells.bin"

SECTION "Level5Room03CellTypes", ROMX[$7e5f], BANK[$2e]
; Packed collision type of each metatile for wCellTypes (39 bytes; unpacked 48 bytes).
Level5Room03CellTypes:
	INCBIN "gen/levels/l5r03_celltypes.bin.lz"

SECTION "Level5Room03Tiles", ROMX[$7e86], BANK[$2e]
; 68 tiles of the background tile pool, by number.
Level5Room03Tiles:
	from_rom tiles, 68

SECTION "Level5Room03Spawns", ROMX[$7f0e], BANK[$2e]
; 5 extra spawn entries.
Level5Room03Spawns:
	from_rom spawn_entry, 5
	db $ff

SECTION "Level5Room03Waypoints", ROMX[$7f37], BANK[$2e]
; 5 waypoint entries.
Level5Room03Waypoints:
	from_rom waypoint, 5

SECTION "Level5Room03Anim", ROMX[$7f55], BANK[$2e]
; 4 tile-animation frames.
Level5Room03Anim:
	from_rom cell_animation

SECTION "Level5Room03Map", ROMX[$4380], BANK[$2f]
; Room map: width (20), height (15), packed cell words (184 bytes; unpacked 600 bytes).
Level5Room03Map:
	db ?*2
	INCBIN "gen/levels/l5r03_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level5Room03Palette:
	from_rom 2f:443a
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level5Room03Name:
	from_rom 2f:447a
	from_rom ascii, 1
	ds 128, 0 ; zero padding to page-aligned cells or next item

; === Level 5 Room 04 ===

SECTION "Level5Room04Cells", ROMX[$4500], BANK[$2f]
; 104 2x2 metatile cells (8 bytes each, page-aligned).
Level5Room04Cells:
	INCBIN "assets/levels/l5r04_cells.bin"

SECTION "Level5Room04CellTypes", ROMX[$7f61], BANK[$2e]
; Packed collision type of each metatile for wCellTypes (67 bytes; unpacked 104 bytes).
Level5Room04CellTypes:
	INCBIN "gen/levels/l5r04_celltypes.bin.lz"

SECTION "Level5Room04Tiles", ROMX[$4840], BANK[$2f]
; 136 tiles of the background tile pool, by number.
Level5Room04Tiles:
	from_rom tiles, 136

SECTION "Level5Room04Spawns", ROMX[$7fa4], BANK[$2e]
; 6 extra spawn entries.
Level5Room04Spawns:
	from_rom spawn_entry, 6
	db $ff

SECTION "Level5Room04Waypoints", ROMX[$4950], BANK[$2f]
; 26 waypoint entries.
Level5Room04Waypoints:
	from_rom waypoint, 26

SECTION "Level5Room04Anim", ROMX[$7fd5], BANK[$2e]
; 4 tile-animation frames.
Level5Room04Anim:
	from_rom cell_animation

SECTION "Level5Room04Map", ROMX[$49ec], BANK[$2f]
; Room map: width (36), height (27), packed cell words (546 bytes; unpacked 1944 bytes).
Level5Room04Map:
	db ?*2
	INCBIN "gen/levels/l5r04_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level5Room04Palette:
	from_rom 2f:4c10
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level5Room04Name:
	from_rom 2f:4c50
	from_rom ascii, 1
	ds 168, 0 ; zero padding to page-aligned cells or next item

; === Level 5 Room 05 ===

SECTION "Level5Room05Cells", ROMX[$4d00], BANK[$2f]
; 175 2x2 metatile cells (8 bytes each, page-aligned).
Level5Room05Cells:
	INCBIN "assets/levels/l5r05_cells.bin"

SECTION "Level5Room05CellTypes", ROMX[$5278], BANK[$2f]
; Packed collision type of each metatile for wCellTypes (117 bytes; unpacked 175 bytes).
Level5Room05CellTypes:
	INCBIN "gen/levels/l5r05_celltypes.bin.lz"

SECTION "Level5Room05Tiles", ROMX[$52ed], BANK[$2f]
; 201 tiles of the background tile pool, by number.
Level5Room05Tiles:
	from_rom tiles, 201

SECTION "Level5Room05Spawns", ROMX[$547f], BANK[$2f]
; 15 extra spawn entries.
Level5Room05Spawns:
	from_rom spawn_entry, 15
	db $ff

SECTION "Level5Room05Waypoints", ROMX[$54f8], BANK[$2f]
; 36 waypoint entries.
Level5Room05Waypoints:
	from_rom waypoint, 36

SECTION "Level5Room05Params", ROMX[$7fe1], BANK[$2e]
; 15-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level5Room05Params:
	db ?*15

SECTION "Level5Room05Anim", ROMX[$7ff0], BANK[$2e]
; 4 tile-animation frames.
Level5Room05Anim:
	from_rom cell_animation

SECTION "Level5Room05Map", ROMX[$55d0], BANK[$2f]
; Room map: width (58), height (23), packed cell words (989 bytes; unpacked 2668 bytes).
Level5Room05Map:
	db ?*2
	INCBIN "gen/levels/l5r05_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level5Room05Palette:
	from_rom 2f:59af
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level5Room05Name:
	from_rom 2f:59ef
	from_rom ascii, 1
	ds 13, 0 ; zero padding to page-aligned cells or next item

; === Level 5 Room 06 ===

SECTION "Level5Room06Cells", ROMX[$5a00], BANK[$2f]
; 193 2x2 metatile cells (8 bytes each, page-aligned).
Level5Room06Cells:
	INCBIN "assets/levels/l5r06_cells.bin"

SECTION "Level5Room06CellTypes", ROMX[$6008], BANK[$2f]
; Packed collision type of each metatile for wCellTypes (124 bytes; unpacked 193 bytes).
Level5Room06CellTypes:
	INCBIN "gen/levels/l5r06_celltypes.bin.lz"

SECTION "Level5Room06Tiles", ROMX[$6084], BANK[$2f]
; 280 tiles of the background tile pool, by number.
Level5Room06Tiles:
	from_rom tiles, 280

SECTION "Level5Room06Spawns", ROMX[$62b4], BANK[$2f]
; 8 extra spawn entries.
Level5Room06Spawns:
	from_rom spawn_entry, 8
	db $ff

SECTION "Level5Room06Waypoints", ROMX[$62f5], BANK[$2f]
; 25 waypoint entries.
Level5Room06Waypoints:
	from_rom waypoint, 25

SECTION "Level5Room06Params", ROMX[$638b], BANK[$2f]
; 14-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level5Room06Params:
	db ?*14

SECTION "Level5Room06Anim", ROMX[$6399], BANK[$2f]
; 4 tile-animation frames.
Level5Room06Anim:
	from_rom cell_animation

SECTION "Level5Room06Map", ROMX[$63a5], BANK[$2f]
; Room map: width (60), height (25), packed cell words (904 bytes; unpacked 3000 bytes).
Level5Room06Map:
	db ?*2
	INCBIN "gen/levels/l5r06_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level5Room06Palette:
	from_rom 2f:672f
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level5Room06Name:
	from_rom 2f:676f
	from_rom ascii, 1
	ds 141, 0 ; zero padding to page-aligned cells or next item

; === Level 5 Room 07 ===

SECTION "Level5Room07Cells", ROMX[$6800], BANK[$2f]
; 100 2x2 metatile cells (8 bytes each, page-aligned).
Level5Room07Cells:
	INCBIN "assets/levels/l5r07_cells.bin"

SECTION "Level5Room07CellTypes", ROMX[$6b20], BANK[$2f]
; Packed collision type of each metatile for wCellTypes (32 bytes; unpacked 100 bytes).
Level5Room07CellTypes:
	INCBIN "gen/levels/l5r07_celltypes.bin.lz"

SECTION "Level5Room07Tiles", ROMX[$6b40], BANK[$2f]
; 157 tiles of the background tile pool, by number.
Level5Room07Tiles:
	from_rom tiles, 157

SECTION "Level5Room07Spawns", ROMX[$6c7a], BANK[$2f]
; 12 extra spawn entries.
Level5Room07Spawns:
	from_rom spawn_entry, 12
	db $ff

SECTION "Level5Room07Waypoints", ROMX[$6cdb], BANK[$2f]
; 29 waypoint entries.
Level5Room07Waypoints:
	from_rom waypoint, 29

SECTION "Level5Room07Params", ROMX[$7ffb], BANK[$26]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level5Room07Params:
	db ?

SECTION "Level5Room07Anim", ROMX[$6d89], BANK[$2f]
; 4 tile-animation frames.
Level5Room07Anim:
	from_rom cell_animation

SECTION "Level5Room07Map", ROMX[$6d95], BANK[$2f]
; Room map: width (45), height (14), packed cell words (471 bytes; unpacked 1260 bytes).
Level5Room07Map:
	db ?*2
	INCBIN "gen/levels/l5r07_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level5Room07Palette:
	from_rom 2f:6f6e
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level5Room07Name:
	from_rom 2f:6fae
	db ?
	ds 81, 0 ; zero padding to page-aligned cells or next item

; === Level 5 Room 08 ===

SECTION "Level5Room08Cells", ROMX[$7000], BANK[$2f]
; 104 2x2 metatile cells (8 bytes each, page-aligned).
Level5Room08Cells:
	INCBIN "assets/levels/l5r08_cells.bin"

SECTION "Level5Room08CellTypes", ROMX[$7340], BANK[$2f]
; Packed collision type of each metatile for wCellTypes (74 bytes; unpacked 104 bytes).
Level5Room08CellTypes:
	INCBIN "gen/levels/l5r08_celltypes.bin.lz"

SECTION "Level5Room08Tiles", ROMX[$738a], BANK[$2f]
; 149 tiles of the background tile pool, by number.
Level5Room08Tiles:
	from_rom tiles, 149

SECTION "Level5Room08Spawns", ROMX[$74b4], BANK[$2f]
; 4 extra spawn entries.
Level5Room08Spawns:
	from_rom spawn_entry, 4
	db $ff

SECTION "Level5Room08Waypoints", ROMX[$74d5], BANK[$2f]
; 14 waypoint entries.
Level5Room08Waypoints:
	from_rom waypoint, 14

SECTION "Level5Room08Anim", ROMX[$7529], BANK[$2f]
; 4 tile-animation frames.
Level5Room08Anim:
	from_rom cell_animation

SECTION "Level5Room08Map", ROMX[$7535], BANK[$2f]
; Room map: width (28), height (25), packed cell words (439 bytes; unpacked 1400 bytes).
Level5Room08Map:
	db ?*2
	INCBIN "gen/levels/l5r08_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level5Room08Palette:
	from_rom 2f:76ee
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level5Room08Name:
	from_rom 2f:772e
	db ?
	ds 209, 0 ; zero padding to page-aligned cells or next item
