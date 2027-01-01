; Deduplicated sprite tile pool: 14,280 8x8 2bpp tiles filling banks 0c..18 (1,024 tiles each)
; and 968 tiles at 19:4000..7c7f (followed by 896 bytes of linker zero fill).
; Every tile is referenced by at least one sprite_piece and copied to VRAM bank 1 by RunFrames.

SECTION "SpriteTilePool", ROMX[$4000], BANK[$0c]
; Start of the deduplicated sprite tile pool (tiles 0..1023, 1024 2bpp tiles).
SpriteTilePool:
	INCBIN "gen/sprites/tiles_0c.2bpp"

SECTION "SpriteTilesBank0d", ROMX[$4000], BANK[$0d]
; Sprite tile pool bank $0d (tiles 1024..2047, 1024 2bpp tiles).
SpriteTilesBank0d:
	INCBIN "gen/sprites/tiles_0d.2bpp"

SECTION "SpriteTilesBank0e", ROMX[$4000], BANK[$0e]
; Sprite tile pool bank $0e (tiles 2048..3071, 1024 2bpp tiles).
SpriteTilesBank0e:
	INCBIN "gen/sprites/tiles_0e.2bpp"

SECTION "SpriteTilesBank0f", ROMX[$4000], BANK[$0f]
; Sprite tile pool bank $0f (tiles 3072..4095, 1024 2bpp tiles).
SpriteTilesBank0f:
	INCBIN "gen/sprites/tiles_0f.2bpp"

SECTION "SpriteTilesBank10", ROMX[$4000], BANK[$10]
; Sprite tile pool bank $10 (tiles 4096..5119, 1024 2bpp tiles).
SpriteTilesBank10:
	INCBIN "gen/sprites/tiles_10.2bpp"

SECTION "SpriteTilesBank11", ROMX[$4000], BANK[$11]
; Sprite tile pool bank $11 (tiles 5120..6143, 1024 2bpp tiles).
SpriteTilesBank11:
	INCBIN "gen/sprites/tiles_11.2bpp"

SECTION "SpriteTilesBank12", ROMX[$4000], BANK[$12]
; Sprite tile pool bank $12 (tiles 6144..7167, 1024 2bpp tiles).
SpriteTilesBank12:
	INCBIN "gen/sprites/tiles_12.2bpp"

SECTION "SpriteTilesBank13", ROMX[$4000], BANK[$13]
; Sprite tile pool bank $13 (tiles 7168..8191, 1024 2bpp tiles).
SpriteTilesBank13:
	INCBIN "gen/sprites/tiles_13.2bpp"

SECTION "SpriteTilesBank14", ROMX[$4000], BANK[$14]
; Sprite tile pool bank $14 (tiles 8192..9215, 1024 2bpp tiles).
SpriteTilesBank14:
	INCBIN "gen/sprites/tiles_14.2bpp"

SECTION "SpriteTilesBank15", ROMX[$4000], BANK[$15]
; Sprite tile pool bank $15 (tiles 9216..10239, 1024 2bpp tiles).
SpriteTilesBank15:
	INCBIN "gen/sprites/tiles_15.2bpp"

SECTION "SpriteTilesBank16", ROMX[$4000], BANK[$16]
; Sprite tile pool bank $16 (tiles 10240..11263, 1024 2bpp tiles).
SpriteTilesBank16:
	INCBIN "gen/sprites/tiles_16.2bpp"

SECTION "SpriteTilesBank17", ROMX[$4000], BANK[$17]
; Sprite tile pool bank $17 (tiles 11264..12287, 1024 2bpp tiles).
SpriteTilesBank17:
	INCBIN "gen/sprites/tiles_17.2bpp"

SECTION "SpriteTilesBank18", ROMX[$4000], BANK[$18]
; Sprite tile pool bank $18 (tiles 12288..13311, 1024 2bpp tiles).
SpriteTilesBank18:
	INCBIN "gen/sprites/tiles_18.2bpp"

SECTION "SpriteTilesBank19", ROMX[$4000], BANK[$19]
; Final 968 tiles of the sprite tile pool (tiles 13312..14279; remaining 896 bytes of bank $19 are zero fill).
SpriteTilesBank19:
	INCBIN "gen/sprites/tiles_19.2bpp"
