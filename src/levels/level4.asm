; Level 4 room data (7 rooms).
; Pieces sit in their original ROM banks/addresses. guess: because the linker packed small items into gaps.

; === Level 4 Room 00 ===

SECTION "Level4Room00Cells", ROMX[$5500], BANK[$2d]
; 152 2x2 metatile cells (8 bytes each, page-aligned).
Level4Room00Cells:
	INCBIN "assets/levels/l4r00_cells.bin"

SECTION "Level4Room00CellTypes", ROMX[$59c0], BANK[$2d]
; Packed collision type of each metatile for wCellTypes (54 bytes; unpacked 152 bytes).
Level4Room00CellTypes:
	INCBIN "gen/levels/l4r00_celltypes.bin.lz"

SECTION "Level4Room00Tiles", ROMX[$59f6], BANK[$2d]
; 386 tiles of the background tile pool, by number.
Level4Room00Tiles:
	from_rom tiles, 386

SECTION "Level4Room00Spawns", ROMX[$5cfa], BANK[$2d]
; 5 extra spawn entries.
Level4Room00Spawns:
	from_rom spawn_entry, 5
	db $ff

SECTION "Level4Room00Waypoints", ROMX[$5d23], BANK[$2d]
; 2 waypoint entries.
Level4Room00Waypoints:
	from_rom waypoint, 2

SECTION "Level4Room00Anim", ROMX[$5d2f], BANK[$2d]
; 4 tile-animation frames.
Level4Room00Anim:
	from_rom cell_animation

SECTION "Level4Room00Map", ROMX[$5d3b], BANK[$2d]
; Room map: width (20), height (27), packed cell words (640 bytes; unpacked 1080 bytes).
Level4Room00Map:
	db ?*2
	INCBIN "gen/levels/l4r00_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level4Room00Palette:
	from_rom 2d:5fbd
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level4Room00Name:
	from_rom 2d:5ffd
	from_rom ascii, 1
	ds 255, 0 ; zero padding to page-aligned cells or next item

; === Level 4 Room 01 ===

SECTION "Level4Room01Cells", ROMX[$6100], BANK[$2d]
; 184 2x2 metatile cells (8 bytes each, page-aligned).
Level4Room01Cells:
	INCBIN "assets/levels/l4r01_cells.bin"

SECTION "Level4Room01CellTypes", ROMX[$66c0], BANK[$2d]
; Packed collision type of each metatile for wCellTypes (56 bytes; unpacked 184 bytes).
Level4Room01CellTypes:
	INCBIN "gen/levels/l4r01_celltypes.bin.lz"

SECTION "Level4Room01Tiles", ROMX[$66f8], BANK[$2d]
; 483 tiles of the background tile pool, by number.
Level4Room01Tiles:
	from_rom tiles, 483

SECTION "Level4Room01Spawns", ROMX[$6abe], BANK[$2d]
; 10 extra spawn entries.
Level4Room01Spawns:
	from_rom spawn_entry, 10
	db $ff

SECTION "Level4Room01Waypoints", ROMX[$6b0f], BANK[$2d]
; 2 waypoint entries.
Level4Room01Waypoints:
	from_rom waypoint, 2

SECTION "Level4Room01Params", ROMX[$7fff], BANK[$22]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level4Room01Params:
	db ?

SECTION "Level4Room01Anim", ROMX[$6b1b], BANK[$2d]
; 4 tile-animation frames.
Level4Room01Anim:
	from_rom cell_animation

SECTION "Level4Room01Map", ROMX[$6b27], BANK[$2d]
; Room map: width (40), height (16), packed cell words (770 bytes; unpacked 1280 bytes).
Level4Room01Map:
	db ?*2
	INCBIN "gen/levels/l4r01_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level4Room01Palette:
	from_rom 2d:6e2b
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level4Room01Name:
	from_rom 2d:6e6b
	from_rom ascii, 1
	ds 140, 0 ; zero padding to page-aligned cells or next item

; === Level 4 Room 02 ===

SECTION "Level4Room02Cells", ROMX[$6f00], BANK[$2d]
; 202 2x2 metatile cells (8 bytes each, page-aligned).
Level4Room02Cells:
	INCBIN "assets/levels/l4r02_cells.bin"

SECTION "Level4Room02CellTypes", ROMX[$7550], BANK[$2d]
; Packed collision type of each metatile for wCellTypes (79 bytes; unpacked 202 bytes).
Level4Room02CellTypes:
	INCBIN "gen/levels/l4r02_celltypes.bin.lz"

SECTION "Level4Room02Tiles", ROMX[$759f], BANK[$2d]
; 485 tiles of the background tile pool, by number.
Level4Room02Tiles:
	from_rom tiles, 485

SECTION "Level4Room02Spawns", ROMX[$7969], BANK[$2d]
; 8 extra spawn entries.
Level4Room02Spawns:
	from_rom spawn_entry, 8
	db $ff

SECTION "Level4Room02Waypoints", ROMX[$79aa], BANK[$2d]
; 2 waypoint entries.
Level4Room02Waypoints:
	from_rom waypoint, 2

SECTION "Level4Room02Params", ROMX[$7ffe], BANK[$23]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level4Room02Params:
	db ?

SECTION "Level4Room02Anim", ROMX[$79b6], BANK[$2d]
; 4 tile-animation frames.
Level4Room02Anim:
	from_rom cell_animation

SECTION "Level4Room02Map", ROMX[$79c2], BANK[$2d]
; Room map: width (40), height (22), packed cell words (868 bytes; unpacked 1760 bytes).
Level4Room02Map:
	db ?*2
	INCBIN "gen/levels/l4r02_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level4Room02Palette:
	from_rom 2d:7d28
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level4Room02Name:
	from_rom 2d:7d68
	from_rom ascii, 1

; === Level 4 Room 03 ===

SECTION "Level4Room03Cells", ROMX[$4000], BANK[$2e]
; 159 2x2 metatile cells (8 bytes each, page-aligned).
Level4Room03Cells:
	INCBIN "assets/levels/l4r03_cells.bin"

SECTION "Level4Room03CellTypes", ROMX[$7d70], BANK[$2d]
; Packed collision type of each metatile for wCellTypes (67 bytes; unpacked 159 bytes).
Level4Room03CellTypes:
	INCBIN "gen/levels/l4r03_celltypes.bin.lz"

SECTION "Level4Room03Tiles", ROMX[$44f8], BANK[$2e]
; 394 tiles of the background tile pool, by number.
Level4Room03Tiles:
	from_rom tiles, 394

SECTION "Level4Room03Spawns", ROMX[$7db3], BANK[$2d]
; 10 extra spawn entries.
Level4Room03Spawns:
	from_rom spawn_entry, 10
	db $ff

SECTION "Level4Room03Waypoints", ROMX[$7e04], BANK[$2d]
; 2 waypoint entries.
Level4Room03Waypoints:
	from_rom waypoint, 2

SECTION "Level4Room03Params", ROMX[$7ffe], BANK[$25]
; 2-byte parameter stream that nothing in this room reads. One byte for each SpawnEastLowTurret cell.
Level4Room03Params:
	db ?*2

SECTION "Level4Room03Anim", ROMX[$7e10], BANK[$2d]
; 4 tile-animation frames.
Level4Room03Anim:
	from_rom cell_animation

SECTION "Level4Room03Map", ROMX[$480c], BANK[$2e]
; Room map: width (22), height (28), packed cell words (728 bytes; unpacked 1232 bytes).
Level4Room03Map:
	db ?*2
	INCBIN "gen/levels/l4r03_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level4Room03Palette:
	from_rom 2e:4ae6
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level4Room03Name:
	from_rom 2e:4b26
	from_rom ascii, 1
	ds 209, 0 ; zero padding to page-aligned cells or next item

; === Level 4 Room 04 ===

SECTION "Level4Room04Cells", ROMX[$4c00], BANK[$2e]
; 99 2x2 metatile cells (8 bytes each, page-aligned).
Level4Room04Cells:
	INCBIN "assets/levels/l4r04_cells.bin"

SECTION "Level4Room04CellTypes", ROMX[$7e1c], BANK[$2d]
; Packed collision type of each metatile for wCellTypes (34 bytes; unpacked 99 bytes).
Level4Room04CellTypes:
	INCBIN "gen/levels/l4r04_celltypes.bin.lz"

SECTION "Level4Room04Tiles", ROMX[$4f18], BANK[$2e]
; 234 tiles of the background tile pool, by number.
Level4Room04Tiles:
	from_rom tiles, 234

SECTION "Level4Room04Spawns", ROMX[$7e3e], BANK[$2d]
; 4 extra spawn entries.
Level4Room04Spawns:
	from_rom spawn_entry, 4
	db $ff

SECTION "Level4Room04Waypoints", ROMX[$7ff9], BANK[$29]
; 1 waypoint entries.
Level4Room04Waypoints:
	from_rom waypoint, 1

SECTION "Level4Room04Anim", ROMX[$7e5f], BANK[$2d]
; 4 tile-animation frames.
Level4Room04Anim:
	from_rom cell_animation

SECTION "Level4Room04Map", ROMX[$50ec], BANK[$2e]
; Room map: width (35), height (20), packed cell words (418 bytes; unpacked 1400 bytes).
Level4Room04Map:
	db ?*2
	INCBIN "gen/levels/l4r04_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level4Room04Palette:
	from_rom 2e:5290
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level4Room04Name:
	from_rom 2e:52d0
	from_rom ascii, 1
	ds 34, 0 ; zero padding to page-aligned cells or next item

; === Level 4 Room 05 ===

SECTION "Level4Room05Cells", ROMX[$5300], BANK[$2e]
; 104 2x2 metatile cells (8 bytes each, page-aligned).
Level4Room05Cells:
	INCBIN "assets/levels/l4r05_cells.bin"

SECTION "Level4Room05CellTypes", ROMX[$7e6b], BANK[$2d]
; Packed collision type of each metatile for wCellTypes (45 bytes; unpacked 104 bytes).
Level4Room05CellTypes:
	INCBIN "gen/levels/l4r05_celltypes.bin.lz"

SECTION "Level4Room05Tiles", ROMX[$5640], BANK[$2e]
; 313 tiles of the background tile pool, by number.
Level4Room05Tiles:
	from_rom tiles, 313

SECTION "Level4Room05Spawns", ROMX[$7e98], BANK[$2d]
; 6 extra spawn entries.
Level4Room05Spawns:
	from_rom spawn_entry, 6
	db $ff

SECTION "Level4Room05Waypoints", ROMX[$7ec9], BANK[$2d]
; 2 waypoint entries.
Level4Room05Waypoints:
	from_rom waypoint, 2

SECTION "Level4Room05Anim", ROMX[$7ed5], BANK[$2d]
; 4 tile-animation frames.
Level4Room05Anim:
	from_rom cell_animation

SECTION "Level4Room05Map", ROMX[$58b2], BANK[$2e]
; Room map: width (28), height (18), packed cell words (485 bytes; unpacked 1008 bytes).
Level4Room05Map:
	db ?*2
	INCBIN "gen/levels/l4r05_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level4Room05Palette:
	from_rom 2e:5a99
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level4Room05Name:
	from_rom 2e:5ad9
	from_rom ascii, 1
	ds 33, 0 ; zero padding to page-aligned cells or next item

; === Level 4 Room 06 ===

SECTION "Level4Room06Cells", ROMX[$5b00], BANK[$2e]
; 148 2x2 metatile cells (8 bytes each, page-aligned).
Level4Room06Cells:
	INCBIN "assets/levels/l4r06_cells.bin"

SECTION "Level4Room06CellTypes", ROMX[$7ee1], BANK[$2d]
; Packed collision type of each metatile for wCellTypes (59 bytes; unpacked 148 bytes).
Level4Room06CellTypes:
	INCBIN "gen/levels/l4r06_celltypes.bin.lz"

SECTION "Level4Room06Tiles", ROMX[$5fa0], BANK[$2e]
; 372 tiles of the background tile pool, by number.
Level4Room06Tiles:
	from_rom tiles, 372

SECTION "Level4Room06Spawns", ROMX[$7f1c], BANK[$2d]
; 5 extra spawn entries.
Level4Room06Spawns:
	from_rom spawn_entry, 5
	db $ff

SECTION "Level4Room06Waypoints", ROMX[$7f45], BANK[$2d]
; 2 waypoint entries.
Level4Room06Waypoints:
	from_rom waypoint, 2

SECTION "Level4Room06Params", ROMX[$7fff], BANK[$23]
; 1-byte parameter stream that nothing in this room reads. One byte for each SpawnEastLowTurret cell.
Level4Room06Params:
	db ?

SECTION "Level4Room06Anim", ROMX[$7f51], BANK[$2d]
; 4 tile-animation frames.
Level4Room06Anim:
	from_rom cell_animation

SECTION "Level4Room06Map", ROMX[$6288], BANK[$2e]
; Room map: width (19), height (19), packed cell words (478 bytes; unpacked 722 bytes).
Level4Room06Map:
	db ?*2
	INCBIN "gen/levels/l4r06_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level4Room06Palette:
	from_rom 2e:6468
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level4Room06Name:
	from_rom 2e:64a8
	from_rom ascii, 1
	ds 81, 0 ; zero padding to page-aligned cells or next item
