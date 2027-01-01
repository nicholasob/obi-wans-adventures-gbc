; Packed font for the characters $20 to $7a, 91 tiles. UnpackAsciiFontToVram0 unpacks it to vUnsignedTileData at
; each level start. Only the unreferenced CopyAsciiTextToVram would write text with it.
PackedAsciiFont:
	INCBIN "gen/tiles/level_start.2bpp.lz"
