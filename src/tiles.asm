INCLUDE "common.inc"

; Background tile pool (7,168 8x8 2bpp tiles across banks $05-$0b).
; Indexed sequentially from tile 0 by the `tiles` lists in src/levels/ and loaded
; per tile by TransferTilesByGdma. Sheets are split in level order
; (with Levels 3 and 4 sharing one sheet); no earlier level references a tile in
; a later sheet. The trailing 211 tiles at the end of bank $0b are all zero.
; No room uses 794 of the other 6,957 tiles. The comments below name only some of them.

SECTION "BgTilesBank05", ROMX[$4000], BANK[$05]

; Level 1 background tiles 0-1023 (of 0-1045); also the pool base referenced by src/levels/macros.inc.
BgTilePool:
	INCBIN "gen/tiles/level1.2bpp", $0000, $4000

SECTION "BgTilesBank06", ROMX[$4000], BANK[$06]

; Level 1 background tiles 1024-1045 (continued from bank $05; tile 1045 is unused).
Level1BgTilesPart2:
	INCBIN "gen/tiles/level1.2bpp", $4000, $0160

; Level 2 background tiles 1046-1634 (tile 1634 is unused).
Level2BgTiles:
	INCBIN "gen/tiles/level2.2bpp"

; Levels 3 and 4 shared background tiles 1635-2047 (of 1635-2893).
Level3And4BgTiles:
	INCBIN "gen/tiles/level3_4.2bpp", $0000, $19d0

SECTION "BgTilesBank07", ROMX[$4000], BANK[$07]

; Levels 3 and 4 shared background tiles 2048-2893 (continued from bank $06; tile 2893 is unused).
Level3And4BgTilesPart2:
	INCBIN "gen/tiles/level3_4.2bpp", $19d0, $34e0

; Level 5 background tiles 2894-3071 (of 2894-3729).
Level5BgTiles:
	INCBIN "gen/tiles/level5.2bpp", $0000, $0b20

SECTION "BgTilesBank08", ROMX[$4000], BANK[$08]

; Level 5 background tiles 3072-3729 (continued from bank $07).
Level5BgTilesPart2:
	INCBIN "gen/tiles/level5.2bpp", $0b20, $2920

; Level 6 background tiles 3730-4095 (of 3730-4982).
Level6BgTiles:
	INCBIN "gen/tiles/level6.2bpp", $0000, $16e0

SECTION "BgTilesBank09", ROMX[$4000], BANK[$09]

; Level 6 background tiles 4096-4982 (continued from bank $08; includes 108 unused artwork tiles 4769-4876).
Level6BgTilesPart2:
	INCBIN "gen/tiles/level6.2bpp", $16e0, $3770

; Level 7 background tiles 4983-5119 (of 4983-5733).
Level7BgTiles:
	INCBIN "gen/tiles/level7.2bpp", $0000, $0890

SECTION "BgTilesBank0A", ROMX[$4000], BANK[$0a]

; Level 7 background tiles 5120-5733 (continued from bank $09; tiles 5704-5733 are unused).
Level7BgTilesPart2:
	INCBIN "gen/tiles/level7.2bpp", $0890, $2660

; Level 8 background tiles 5734-6143 (of 5734-6347).
Level8BgTiles:
	INCBIN "gen/tiles/level8.2bpp", $0000, $19a0

SECTION "BgTilesBank0B", ROMX[$4000], BANK[$0b]

; Level 8 background tiles 6144-6347 (continued from bank $0a; tiles 6314-6347 are unused).
Level8BgTilesPart2:
	INCBIN "gen/tiles/level8.2bpp", $19a0, $0cc0

; Level 9 background tiles 6348-6956 (tiles 6934-6956 are unused artwork tiles).
Level9BgTiles:
	INCBIN "gen/tiles/level9.2bpp"

; 211 trailing zero tiles (6957-7167) padding out the last bank of the tile pool.
BgTilePoolPadding:
	ds $0d30, 0
