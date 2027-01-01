SECTION "LanguagePictureMap", ROMX[$5038], BANK[$3b]
; Language screen with five flags: 20 by 18 pairs of tile number and attributes, read through LanguagePicture.
LanguagePictureMap:
	INCBIN "assets/pictures/language_map.bin"

; The 18 tiles of the language screen.
LanguagePictureTiles:
	INCBIN "gen/pictures/language_tiles.2bpp"
