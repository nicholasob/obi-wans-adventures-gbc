; Level 7 room data (10 rooms).
; Pieces sit in their original ROM banks/addresses. guess: because the linker packed small items into gaps.

; === Level 7 Room 00 ===

SECTION "Level7Room00Cells", ROMX[$5700], BANK[$31]
; 128 2x2 metatile cells (8 bytes each, page-aligned).
Level7Room00Cells:
	INCBIN "assets/levels/l7r00_cells.bin"

SECTION "Level7Room00CellTypes", ROMX[$5b00], BANK[$31]
; Packed collision type of each metatile for wCellTypes (73 bytes; unpacked 128 bytes).
Level7Room00CellTypes:
	INCBIN "gen/levels/l7r00_celltypes.bin.lz"

SECTION "Level7Room00Tiles", ROMX[$5b49], BANK[$31]
; 175 tiles of the background tile pool, by number.
Level7Room00Tiles:
	from_rom tiles, 175

SECTION "Level7Room00Spawns", ROMX[$5ca7], BANK[$31]
; 10 extra spawn entries.
Level7Room00Spawns:
	from_rom spawn_entry, 10
	db $ff

SECTION "Level7Room00Waypoints", ROMX[$5cf8], BANK[$31]
; 16 waypoint entries.
Level7Room00Waypoints:
	from_rom waypoint, 16

SECTION "Level7Room00Anim", ROMX[$5d58], BANK[$31]
; 4 tile-animation frames.
Level7Room00Anim:
	from_rom cell_animation

SECTION "Level7Room00Map", ROMX[$5d64], BANK[$31]
; Room map: width (40), height (21), packed cell words (743 bytes; unpacked 1680 bytes).
Level7Room00Map:
	db ?*2
	INCBIN "gen/levels/l7r00_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level7Room00Palette:
	from_rom 31:604d
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level7Room00Name:
	from_rom 31:608d
	from_rom ascii, 1
	ds 106, 0 ; zero padding to page-aligned cells or next item

; === Level 7 Room 01 ===

SECTION "Level7Room01Cells", ROMX[$6100], BANK[$31]
; 269 2x2 metatile cells (8 bytes each, page-aligned).
Level7Room01Cells:
	INCBIN "assets/levels/l7r01_cells.bin"

SECTION "Level7Room01CellTypes", ROMX[$6968], BANK[$31]
; Packed collision type of each metatile for wCellTypes (110 bytes; unpacked 269 bytes).
Level7Room01CellTypes:
	INCBIN "gen/levels/l7r01_celltypes.bin.lz"

SECTION "Level7Room01Tiles", ROMX[$69d6], BANK[$31]
; 436 tiles of the background tile pool, by number.
Level7Room01Tiles:
	from_rom tiles, 436

SECTION "Level7Room01Spawns", ROMX[$6d3e], BANK[$31]
; 12 extra spawn entries.
Level7Room01Spawns:
	from_rom spawn_entry, 12
	db $ff

SECTION "Level7Room01Waypoints", ROMX[$6d9f], BANK[$31]
; 18 waypoint entries.
Level7Room01Waypoints:
	from_rom waypoint, 18

SECTION "Level7Room01Anim", ROMX[$6e0b], BANK[$31]
; 4 tile-animation frames.
Level7Room01Anim:
	from_rom cell_animation

SECTION "Level7Room01Map", ROMX[$6e17], BANK[$31]
; Room map: width (43), height (22), packed cell words (1085 bytes; unpacked 1892 bytes).
Level7Room01Map:
	db ?*2
	INCBIN "gen/levels/l7r01_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level7Room01Palette:
	from_rom 31:7256
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level7Room01Name:
	from_rom 31:7296
	from_rom ascii, 1
	ds 99, 0 ; zero padding to page-aligned cells or next item

; === Level 7 Room 02 ===

SECTION "Level7Room02Cells", ROMX[$7300], BANK[$31]
; 142 2x2 metatile cells (8 bytes each, page-aligned).
Level7Room02Cells:
	INCBIN "assets/levels/l7r02_cells.bin"

SECTION "Level7Room02CellTypes", ROMX[$7770], BANK[$31]
; Packed collision type of each metatile for wCellTypes (68 bytes; unpacked 142 bytes).
Level7Room02CellTypes:
	INCBIN "gen/levels/l7r02_celltypes.bin.lz"

SECTION "Level7Room02Tiles", ROMX[$77b4], BANK[$31]
; 180 tiles of the background tile pool, by number.
Level7Room02Tiles:
	from_rom tiles, 180

SECTION "Level7Room02Spawns", ROMX[$791c], BANK[$31]
; 8 extra spawn entries.
Level7Room02Spawns:
	from_rom spawn_entry, 8
	db $ff

SECTION "Level7Room02Waypoints", ROMX[$795d], BANK[$31]
; 18 waypoint entries.
Level7Room02Waypoints:
	from_rom waypoint, 18

SECTION "Level7Room02Anim", ROMX[$79c9], BANK[$31]
; 4 tile-animation frames.
Level7Room02Anim:
	from_rom cell_animation

SECTION "Level7Room02Map", ROMX[$79d5], BANK[$31]
; Room map: width (38), height (20), packed cell words (727 bytes; unpacked 1520 bytes).
Level7Room02Map:
	db ?*2
	INCBIN "gen/levels/l7r02_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level7Room02Palette:
	from_rom 31:7cae
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level7Room02Name:
	from_rom 31:7cee
	from_rom ascii, 1
	ds 14, 0 ; zero padding to page-aligned cells or next item

; === Level 7 Room 03 ===

SECTION "Level7Room03Cells", ROMX[$7d00], BANK[$31]
; 58 2x2 metatile cells (8 bytes each, page-aligned).
Level7Room03Cells:
	INCBIN "assets/levels/l7r03_cells.bin"

SECTION "Level7Room03CellTypes", ROMX[$7ed0], BANK[$31]
; Packed collision type of each metatile for wCellTypes (41 bytes; unpacked 58 bytes).
Level7Room03CellTypes:
	INCBIN "gen/levels/l7r03_celltypes.bin.lz"

SECTION "Level7Room03Tiles", ROMX[$7ef9], BANK[$31]
; 112 tiles of the background tile pool, by number.
Level7Room03Tiles:
	from_rom tiles, 112

SECTION "Level7Room03Spawns", ROMX[$4000], BANK[$32]
; 6 extra spawn entries.
Level7Room03Spawns:
	from_rom spawn_entry, 6
	db $ff

SECTION "Level7Room03Waypoints", ROMX[$7fd9], BANK[$31]
; 5 waypoint entries.
Level7Room03Waypoints:
	from_rom waypoint, 5

SECTION "Level7Room03Anim", ROMX[$4031], BANK[$32]
; 4 tile-animation frames.
Level7Room03Anim:
	from_rom cell_animation

SECTION "Level7Room03Map", ROMX[$403d], BANK[$32]
; Room map: width (24), height (19), packed cell words (357 bytes; unpacked 912 bytes).
Level7Room03Map:
	db ?*2
	INCBIN "gen/levels/l7r03_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level7Room03Palette:
	from_rom 32:41a4
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level7Room03Name:
	from_rom 32:41e4
	from_rom ascii, 1
	ds 19, 0 ; zero padding to page-aligned cells or next item

; === Level 7 Room 04 ===

SECTION "Level7Room04Cells", ROMX[$4200], BANK[$32]
; 30 2x2 metatile cells (8 bytes each, page-aligned).
Level7Room04Cells:
	INCBIN "assets/levels/l7r04_cells.bin"

SECTION "Level7Room04CellTypes", ROMX[$42f0], BANK[$32]
; Packed collision type of each metatile for wCellTypes (27 bytes; unpacked 30 bytes).
Level7Room04CellTypes:
	INCBIN "gen/levels/l7r04_celltypes.bin.lz"

SECTION "Level7Room04Tiles", ROMX[$430b], BANK[$32]
; 47 tiles of the background tile pool, by number.
Level7Room04Tiles:
	from_rom tiles, 47

SECTION "Level7Room04Spawns", ROMX[$7ff7], BANK[$31]
; 1 extra spawn entries.
Level7Room04Spawns:
	from_rom spawn_entry, 1
	db $ff

SECTION "Level7Room04Waypoints", ROMX[$4369], BANK[$32]
; 2 waypoint entries.
Level7Room04Waypoints:
	from_rom waypoint, 2

SECTION "Level7Room04Anim", ROMX[$4375], BANK[$32]
; 4 tile-animation frames.
Level7Room04Anim:
	from_rom cell_animation

SECTION "Level7Room04Map", ROMX[$4381], BANK[$32]
; Room map: width (10), height (10), packed cell words (136 bytes; unpacked 200 bytes).
Level7Room04Map:
	db ?*2
	INCBIN "gen/levels/l7r04_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level7Room04Palette:
	from_rom 32:440b
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level7Room04Name:
	from_rom 32:444b
	from_rom ascii, 1
	ds 166, 0 ; zero padding to page-aligned cells or next item

; === Level 7 Room 05 ===

SECTION "Level7Room05Cells", ROMX[$4500], BANK[$32]
; 46 2x2 metatile cells (8 bytes each, page-aligned).
Level7Room05Cells:
	INCBIN "assets/levels/l7r05_cells.bin"

SECTION "Level7Room05CellTypes", ROMX[$4670], BANK[$32]
; Packed collision type of each metatile for wCellTypes (28 bytes; unpacked 46 bytes).
Level7Room05CellTypes:
	INCBIN "gen/levels/l7r05_celltypes.bin.lz"

SECTION "Level7Room05Tiles", ROMX[$468c], BANK[$32]
; 73 tiles of the background tile pool, by number.
Level7Room05Tiles:
	from_rom tiles, 73

SECTION "Level7Room05Spawns", ROMX[$471e], BANK[$32]
; 4 extra spawn entries.
Level7Room05Spawns:
	from_rom spawn_entry, 4
	db $ff

SECTION "Level7Room05Waypoints", ROMX[$473f], BANK[$32]
; 4 waypoint entries.
Level7Room05Waypoints:
	from_rom waypoint, 4

SECTION "Level7Room05Anim", ROMX[$4757], BANK[$32]
; 4 tile-animation frames.
Level7Room05Anim:
	from_rom cell_animation

SECTION "Level7Room05Map", ROMX[$4763], BANK[$32]
; Room map: width (10), height (12), packed cell words (174 bytes; unpacked 240 bytes).
Level7Room05Map:
	db ?*2
	INCBIN "gen/levels/l7r05_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level7Room05Palette:
	from_rom 32:4813
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level7Room05Name:
	from_rom 32:4853
	from_rom ascii, 1
	ds 163, 0 ; zero padding to page-aligned cells or next item

; === Level 7 Room 06 ===

SECTION "Level7Room06Cells", ROMX[$4900], BANK[$32]
; 108 2x2 metatile cells (8 bytes each, page-aligned).
Level7Room06Cells:
	INCBIN "assets/levels/l7r06_cells.bin"

SECTION "Level7Room06CellTypes", ROMX[$4c60], BANK[$32]
; Packed collision type of each metatile for wCellTypes (70 bytes; unpacked 108 bytes).
Level7Room06CellTypes:
	INCBIN "gen/levels/l7r06_celltypes.bin.lz"

SECTION "Level7Room06Tiles", ROMX[$4ca6], BANK[$32]
; 147 tiles of the background tile pool, by number.
Level7Room06Tiles:
	from_rom tiles, 147

SECTION "Level7Room06Spawns", ROMX[$4dcc], BANK[$32]
; 4 extra spawn entries.
Level7Room06Spawns:
	from_rom spawn_entry, 4
	db $ff

SECTION "Level7Room06Waypoints", ROMX[$4ded], BANK[$32]
; 20 waypoint entries.
Level7Room06Waypoints:
	from_rom waypoint, 20

SECTION "Level7Room06Anim", ROMX[$4e65], BANK[$32]
; 4 tile-animation frames.
Level7Room06Anim:
	from_rom cell_animation

SECTION "Level7Room06Map", ROMX[$4e71], BANK[$32]
; Room map: width (39), height (19), packed cell words (626 bytes; unpacked 1482 bytes).
Level7Room06Map:
	db ?*2
	INCBIN "gen/levels/l7r06_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level7Room06Palette:
	from_rom 32:50e5
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level7Room06Name:
	from_rom 32:5125
	from_rom ascii, 1
	ds 208, 0 ; zero padding to page-aligned cells or next item

; === Level 7 Room 07 ===

SECTION "Level7Room07Cells", ROMX[$5200], BANK[$32]
; 105 2x2 metatile cells (8 bytes each, page-aligned).
Level7Room07Cells:
	INCBIN "assets/levels/l7r07_cells.bin"

SECTION "Level7Room07CellTypes", ROMX[$5548], BANK[$32]
; Packed collision type of each metatile for wCellTypes (58 bytes; unpacked 105 bytes).
Level7Room07CellTypes:
	INCBIN "gen/levels/l7r07_celltypes.bin.lz"

SECTION "Level7Room07Tiles", ROMX[$5582], BANK[$32]
; 178 tiles of the background tile pool, by number.
Level7Room07Tiles:
	from_rom tiles, 178

SECTION "Level7Room07Spawns", ROMX[$56e6], BANK[$32]
; 5 extra spawn entries.
Level7Room07Spawns:
	from_rom spawn_entry, 5
	db $ff

SECTION "Level7Room07Waypoints", ROMX[$570f], BANK[$32]
; 19 waypoint entries.
Level7Room07Waypoints:
	from_rom waypoint, 19

SECTION "Level7Room07Anim", ROMX[$5781], BANK[$32]
; 4 tile-animation frames.
Level7Room07Anim:
	from_rom cell_animation

SECTION "Level7Room07Map", ROMX[$578d], BANK[$32]
; Room map: width (28), height (22), packed cell words (583 bytes; unpacked 1232 bytes).
Level7Room07Map:
	db ?*2
	INCBIN "gen/levels/l7r07_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level7Room07Palette:
	from_rom 32:59d6
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level7Room07Name:
	from_rom 32:5a16
	from_rom ascii, 1
	ds 223, 0 ; zero padding to page-aligned cells or next item

; === Level 7 Room 08 ===

SECTION "Level7Room08Cells", ROMX[$5b00], BANK[$32]
; 147 2x2 metatile cells (8 bytes each, page-aligned).
Level7Room08Cells:
	INCBIN "assets/levels/l7r08_cells.bin"

SECTION "Level7Room08CellTypes", ROMX[$5f98], BANK[$32]
; Packed collision type of each metatile for wCellTypes (46 bytes; unpacked 147 bytes).
Level7Room08CellTypes:
	INCBIN "gen/levels/l7r08_celltypes.bin.lz"

SECTION "Level7Room08Tiles", ROMX[$5fc6], BANK[$32]
; 222 tiles of the background tile pool, by number.
Level7Room08Tiles:
	from_rom tiles, 222

SECTION "Level7Room08Spawns", ROMX[$6182], BANK[$32]
; 3 extra spawn entries.
Level7Room08Spawns:
	from_rom spawn_entry, 3
	db $ff

SECTION "Level7Room08Waypoints", ROMX[$619b], BANK[$32]
; 14 waypoint entries.
Level7Room08Waypoints:
	from_rom waypoint, 14

SECTION "Level7Room08Params", ROMX[$7fff], BANK[$29]
; 1-byte parameter stream read by ReadParamByte and SpawnMapAnimLoop3Sfx.
Level7Room08Params:
	db ?

SECTION "Level7Room08Anim", ROMX[$61ef], BANK[$32]
; 4 tile-animation frames.
Level7Room08Anim:
	from_rom cell_animation

SECTION "Level7Room08Map", ROMX[$61fb], BANK[$32]
; Room map: width (32), height (17), packed cell words (514 bytes; unpacked 1088 bytes).
Level7Room08Map:
	db ?*2
	INCBIN "gen/levels/l7r08_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level7Room08Palette:
	from_rom 32:63ff
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level7Room08Name:
	from_rom 32:643f
	from_rom ascii, 1
	ds 184, 0 ; zero padding to page-aligned cells or next item

; === Level 7 Room 09 ===

SECTION "Level7Room09Cells", ROMX[$6500], BANK[$32]
; 41 2x2 metatile cells (8 bytes each, page-aligned).
Level7Room09Cells:
	INCBIN "assets/levels/l7r09_cells.bin"

SECTION "Level7Room09CellTypes", ROMX[$6648], BANK[$32]
; Packed collision type of each metatile for wCellTypes (24 bytes; unpacked 41 bytes).
Level7Room09CellTypes:
	INCBIN "gen/levels/l7r09_celltypes.bin.lz"

SECTION "Level7Room09Tiles", ROMX[$6660], BANK[$32]
; 56 tiles of the background tile pool, by number.
Level7Room09Tiles:
	from_rom tiles, 56

SECTION "Level7Room09Spawns", ROMX[$66d0], BANK[$32]
; 5 extra spawn entries.
Level7Room09Spawns:
	from_rom spawn_entry, 5
	db $ff

SECTION "Level7Room09Waypoints", ROMX[$66f9], BANK[$32]
; 11 waypoint entries.
Level7Room09Waypoints:
	from_rom waypoint, 11

SECTION "Level7Room09Anim", ROMX[$673b], BANK[$32]
; 4 tile-animation frames.
Level7Room09Anim:
	from_rom cell_animation

SECTION "Level7Room09Map", ROMX[$6747], BANK[$32]
; Room map: width (40), height (31), packed cell words (501 bytes; unpacked 2480 bytes).
Level7Room09Map:
	db ?*2
	INCBIN "gen/levels/l7r09_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level7Room09Palette:
	from_rom 32:693e
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level7Room09Name:
	from_rom 32:697e
	from_rom ascii, 1
	ds 119, 0 ; zero padding to page-aligned cells or next item
