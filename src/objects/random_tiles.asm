; Object DE supplies the VRAM destination. Refresh metatiles every 16 ticks and randomize four tiles each tick.
UpdateRandomTiles:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjFrame, hTileBank, hTileAddress, hTileAddressHi
	ldh a, [hFrameCounter]
	and a, $0f
	call z, UpdateAnimatedMetatiles
	call UploadRandomTileFrame
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjFrame, hTileBank, hTileAddress, hTileAddressHi
	ret

; Five groups of four 2bpp tiles. The random mask selects only the first four groups.
RandomTileFrames:
	INCBIN "gen/tiles/random_flicker.2bpp"

; Choose one of four 64-byte frames and write one tile per HBlank to hTileBank:hTileAddress.
UploadRandomTileFrame:
	ldh a, [hTileBank]
	ldh [rVBK], a
	call Random
	and a, $c0
	add a, LOW(RandomTileFrames)
	ld l, a
	ld a, HIGH(RandomTileFrames)
	adc a, $00
	ld h, a
	ld b, $04
	ldh a, [hTileAddress]
	ld e, a
	ldh a, [hTileAddressHi]
	ld d, a
.waitBusy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitBusy
.waitBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitBlank
	REPT 15
		ld a, [hl+]
		ld [de], a
		inc e
	ENDR
	ld a, [hl+]
	ld [de], a
	inc de
	dec b
	jr nz, .waitBusy
	ret
