; guess: tile count prefix. The unpacked stream contains 39 tiles. DrawHudStrip skips this byte.
HudStripTileCount:
	db 39

; UnpackToVram stream for 39 tiles beginning at tile $2b.
PackedHudStripTiles:
	INCBIN "gen/tiles/hud_strip.2bpp.lz"
; Width and height followed by tile and attribute pairs. The last cell reuses tile $4f.
HudStripMap:
	db 20, 2
	FOR tile, $2b, $52
		db tile, $09
	ENDR
	db $4f, $09

; Unpack the HUD graphics and copy the following rectangle into both window map banks.
DrawHudStrip:
	ld hl, PackedHudStripTiles
	ld de, vHudOverlayTiles
	call UnpackToVram
	xor a, a
	ldh [rVBK], a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	ld de, vHudOverlayMap
	jp CopyVramMapRectangle
