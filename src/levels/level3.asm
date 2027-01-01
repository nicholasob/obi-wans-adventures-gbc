; Level 3 room data (5 rooms).
; Pieces sit in their original ROM banks/addresses. guess: because the linker packed small items into gaps.

; === Level 3 Room 00 ===

SECTION "Level3Room00Cells", ROMX[$5800], BANK[$2c]
; 183 2x2 metatile cells (8 bytes each, page-aligned).
Level3Room00Cells:
	INCBIN "assets/levels/l3r00_cells.bin"

SECTION "Level3Room00CellTypes", ROMX[$5db8], BANK[$2c]
; Packed collision type of each metatile for wCellTypes (69 bytes; unpacked 183 bytes).
Level3Room00CellTypes:
	INCBIN "gen/levels/l3r00_celltypes.bin.lz"

SECTION "Level3Room00Tiles", ROMX[$5dfd], BANK[$2c]
; 484 tiles of the background tile pool, by number.
Level3Room00Tiles:
	from_rom tiles, 484

SECTION "Level3Room00Spawns", ROMX[$61c5], BANK[$2c]
; 7 extra spawn entries.
Level3Room00Spawns:
	from_rom spawn_entry, 7
	db $ff

SECTION "Level3Room00Waypoints", ROMX[$61fe], BANK[$2c]
; 18 waypoint entries.
Level3Room00Waypoints:
	from_rom waypoint, 18

SECTION "Level3Room00Anim", ROMX[$626a], BANK[$2c]
; 4 tile-animation frames.
Level3Room00Anim:
	from_rom cell_animation

SECTION "Level3Room00Map", ROMX[$6276], BANK[$2c]
; Room map: width (37), height (19), packed cell words (1017 bytes; unpacked 1406 bytes).
Level3Room00Map:
	db ?*2
	INCBIN "gen/levels/l3r00_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level3Room00Palette:
	from_rom 2c:6671
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level3Room00Name:
	from_rom 2c:66b1
	from_rom ascii, 1
	ds 70, 0 ; zero padding to page-aligned cells or next item

; === Level 3 Room 01 ===

SECTION "Level3Room01Cells", ROMX[$6700], BANK[$2c]
; 177 2x2 metatile cells (8 bytes each, page-aligned).
Level3Room01Cells:
	INCBIN "assets/levels/l3r01_cells.bin"

SECTION "Level3Room01CellTypes", ROMX[$6c88], BANK[$2c]
; Packed collision type of each metatile for wCellTypes (64 bytes; unpacked 177 bytes).
Level3Room01CellTypes:
	INCBIN "gen/levels/l3r01_celltypes.bin.lz"

SECTION "Level3Room01Tiles", ROMX[$6cc8], BANK[$2c]
; 484 tiles of the background tile pool, by number.
Level3Room01Tiles:
	from_rom tiles, 484

SECTION "Level3Room01Spawns", ROMX[$7090], BANK[$2c]
; 12 extra spawn entries.
Level3Room01Spawns:
	from_rom spawn_entry, 12
	db $ff

SECTION "Level3Room01Waypoints", ROMX[$70f1], BANK[$2c]
; 38 waypoint entries.
Level3Room01Waypoints:
	from_rom waypoint, 38

SECTION "Level3Room01Anim", ROMX[$71d5], BANK[$2c]
; 4 tile-animation frames.
Level3Room01Anim:
	from_rom cell_animation

SECTION "Level3Room01Map", ROMX[$71e1], BANK[$2c]
; Room map: width (50), height (18), packed cell words (1171 bytes; unpacked 1800 bytes).
Level3Room01Map:
	db ?*2
	INCBIN "gen/levels/l3r01_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level3Room01Palette:
	from_rom 2c:7676
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level3Room01Name:
	from_rom 2c:76b6
	from_rom ascii, 1
	ds 70, 0 ; zero padding to page-aligned cells or next item

; === Level 3 Room 02 ===

SECTION "Level3Room02Cells", ROMX[$7700], BANK[$2c]
; 123 2x2 metatile cells (8 bytes each, page-aligned).
Level3Room02Cells:
	INCBIN "assets/levels/l3r02_cells.bin"

SECTION "Level3Room02CellTypes", ROMX[$7ad8], BANK[$2c]
; Packed collision type of each metatile for wCellTypes (59 bytes; unpacked 123 bytes).
Level3Room02CellTypes:
	INCBIN "gen/levels/l3r02_celltypes.bin.lz"

SECTION "Level3Room02Tiles", ROMX[$7b13], BANK[$2c]
; 340 tiles of the background tile pool, by number.
Level3Room02Tiles:
	from_rom tiles, 340

SECTION "Level3Room02Spawns", ROMX[$7dbb], BANK[$2c]
; 15 extra spawn entries.
Level3Room02Spawns:
	from_rom spawn_entry, 15
	db $ff

SECTION "Level3Room02Waypoints", ROMX[$7e34], BANK[$2c]
; 46 waypoint entries.
Level3Room02Waypoints:
	from_rom waypoint, 46

SECTION "Level3Room02Anim", ROMX[$7f48], BANK[$2c]
; 4 tile-animation frames.
Level3Room02Anim:
	from_rom cell_animation

SECTION "Level3Room02Map", ROMX[$4000], BANK[$2d]
; Room map: width (51), height (10), packed cell words (608 bytes; unpacked 1020 bytes).
Level3Room02Map:
	db ?*2
	INCBIN "gen/levels/l3r02_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level3Room02Palette:
	from_rom 2d:4262
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level3Room02Name:
	from_rom 2d:42a2
	from_rom ascii, 1
	ds 78, 0 ; zero padding to page-aligned cells or next item

; === Level 3 Room 03 ===

SECTION "Level3Room03Cells", ROMX[$4300], BANK[$2d]
; 168 2x2 metatile cells (8 bytes each, page-aligned).
Level3Room03Cells:
	INCBIN "assets/levels/l3r03_cells.bin"

SECTION "Level3Room03CellTypes", ROMX[$7f54], BANK[$2c]
; Packed collision type of each metatile for wCellTypes (77 bytes; unpacked 168 bytes).
Level3Room03CellTypes:
	INCBIN "gen/levels/l3r03_celltypes.bin.lz"

SECTION "Level3Room03Tiles", ROMX[$4840], BANK[$2d]
; 480 tiles of the background tile pool, by number.
Level3Room03Tiles:
	from_rom tiles, 480

SECTION "Level3Room03Spawns", ROMX[$7fa1], BANK[$2c]
; 5 extra spawn entries.
Level3Room03Spawns:
	from_rom spawn_entry, 5
	db $ff

SECTION "Level3Room03Waypoints", ROMX[$4c00], BANK[$2d]
; 16 waypoint entries.
Level3Room03Waypoints:
	from_rom waypoint, 16

SECTION "Level3Room03Anim", ROMX[$7fca], BANK[$2c]
; 4 tile-animation frames.
Level3Room03Anim:
	from_rom cell_animation

SECTION "Level3Room03Map", ROMX[$4c60], BANK[$2d]
; Room map: width (23), height (16), packed cell words (543 bytes; unpacked 736 bytes).
Level3Room03Map:
	db ?*2
	INCBIN "gen/levels/l3r03_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level3Room03Palette:
	from_rom 2d:4e81
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level3Room03Name:
	from_rom 2d:4ec1
	from_rom ascii, 1
	ds 56, 0 ; zero padding to page-aligned cells or next item

; === Level 3 Room 04 ===

SECTION "Level3Room04Cells", ROMX[$4f00], BANK[$2d]
; 78 2x2 metatile cells (8 bytes each, page-aligned).
Level3Room04Cells:
	INCBIN "assets/levels/l3r04_cells.bin"

SECTION "Level3Room04CellTypes", ROMX[$7fd6], BANK[$2c]
; Packed collision type of each metatile for wCellTypes (40 bytes; unpacked 78 bytes).
Level3Room04CellTypes:
	INCBIN "gen/levels/l3r04_celltypes.bin.lz"

SECTION "Level3Room04Tiles", ROMX[$5170], BANK[$2d]
; 241 tiles of the background tile pool, by number.
Level3Room04Tiles:
	from_rom tiles, 241

SECTION "Level3Room04Spawns", ROMX[$5352], BANK[$2d]
; 1 extra spawn entries.
Level3Room04Spawns:
	from_rom spawn_entry, 1
	db $ff

SECTION "Level3Room04Waypoints", ROMX[$535b], BANK[$2d]
; 2 waypoint entries.
Level3Room04Waypoints:
	from_rom waypoint, 2

SECTION "Level3Room04Anim", ROMX[$5367], BANK[$2d]
; 4 tile-animation frames.
Level3Room04Anim:
	from_rom cell_animation

SECTION "Level3Room04Map", ROMX[$5373], BANK[$2d]
; Room map: width (22), height (11), packed cell words (270 bytes; unpacked 484 bytes).
Level3Room04Map:
	db ?*2
	INCBIN "gen/levels/l3r04_map.bin.lz"

; The eight background palettes, expanded into WRAM bank 3.
Level3Room04Palette:
	from_rom 2d:5483
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors
	dw ?*8 ; constant, BGR555 colors

; Original developer room name string (NUL-terminated).
Level3Room04Name:
	from_rom 2d:54c3
	from_rom ascii, 1
	ds 52, 0 ; zero padding to page-aligned cells or next item
