; Unused Qui-Gon dialog portrait map and tiles referenced by DialogPortraitDesc
; and loaded to VRAM bank 0 ($8700) / window map by LoadPictureTilesAndMap.

SECTION "DialogPortraitMap", ROMX[$4f48], BANK[$3b]
; 4x4 tilemap of (tile_id, CGB BG attr) pairs for the unused Qui-Gon dialog portrait.
; Tiles $70..$7c come from DialogPortraitTiles; attributes select BG palettes 1..2 of DialogPortraitPalettes.
DialogPortraitMap:
	db $70, $02,  $71, $02,  $72, $02,  $70, $02
	db $70, $02,  $73, $01,  $74, $01,  $75, $01
	db $76, $02,  $77, $02,  $78, $01,  $79, $01
	db $7a, $02,  $7b, $02,  $7c, $01,  $70, $01

SECTION "DialogPortraitTiles", ROMX[$4f68], BANK[$3b]
; 13 8x8 2bpp tiles (208 bytes) for the unused Qui-Gon dialog portrait.
DialogPortraitTiles:
	INCBIN "gen/sprites/dialog_portrait.2bpp"
