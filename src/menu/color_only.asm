; Tile count (122) header preceding DmgMessageTiles; skipped by DisplayColorOnlyMessage.
DmgMessageTileCount:
	db 122

; LZSS-packed 2bpp tiles (122 tiles, 1952 bytes unpacked) for the Game Boy Color only message.
DmgMessageTiles:
	INCBIN "gen/tiles/dmg_message.2bpp.lz"

; 20x18 tilemap for the Game Boy Color only message: width, height, then 18 rows of 20 tile IDs.
DmgMessageMap:
	from_rom 3c:693e
	db ?*2
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20
	db ?*20

; Show the Game Boy Color only message screen on original DMG hardware and halt in an input loop.
DisplayColorOnlyMessage:
	ld a, $00
	ldh [rBGP], a
	ld a, $91
	ld [wLcdc], a
	ldh [rLCDC], a
	ld hl, DmgMessageTiles
	ld de, vUnsignedTileData
	call UnpackToVram
	ld hl, DmgMessageMap
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	ld de, vTileMap0
	call CopyTileMapRows
	ld a, $e4
	ldh [rBGP], a
.loop:
	call WaitVBlank
	call ReadJoypad
	jr .loop
