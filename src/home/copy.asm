; Copy BC bytes from DE to HL and leave both pointers past the copied data.
CopyBytesDeToHl:
	ld a, [de]
	ld [hl+], a
	inc de
	dec bc
	ld a, c
	or a, b
	jr nz, CopyBytesDeToHl
	ret

; Clear 64 tiles starting at HL in both VRAM banks, waiting for HBlank before each tile.
ClearVramTilesBothBanks:
	ld de, $0010 ; constant, bytes per tile
	ld bc, ($40 << 8) | LOW(rVBK)
.waitDrawing:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitDrawing
.waitHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlank
	REPT 15
		ld [hl+], a
	ENDR
	ld [hl], a
	inc a
	ldh [c], a
	xor a, a
	REPT 15
		ld [hl-], a
	ENDR
	ld [hl], a
	ldh [c], a
	add hl, de
	dec b
	jr nz, .waitDrawing
	ret

; Copy C rows of B tile and attribute pairs from HL into the two VRAM tilemap banks at DE. Wrap within the selected tilemap.
CopyVramMapRectangle:
	push bc
	ld c, LOW(rVBK)
	push de
.waitDrawing:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitDrawing
.waitHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlank
	ld a, [hl+]
	ld [de], a
	ld a, c
	ldh [c], a
	ld a, [hl+]
	ld [de], a
	xor a, a
	ldh [c], a
	dec b
	jr z, .nextRow
	inc e
	ld a, [hl+]
	ld [de], a
	ld a, c
	ldh [c], a
	ld a, [hl+]
	ld [de], a
	xor a, a
	ldh [c], a
	dec b
	jr z, .nextRow
	inc e
	ld a, [hl+]
	ld [de], a
	ld a, c
	ldh [c], a
	ld a, [hl+]
	ld [de], a
	xor a, a
	ldh [c], a
	dec b
	jr z, .nextRow
	inc e
	ld a, [hl+]
	ld [de], a
	ld a, c
	ldh [c], a
	ld a, [hl+]
	ld [de], a
	xor a, a
	ldh [c], a
	inc e
	dec b
	jr nz, .waitDrawing
.nextRow:
	pop de
	ld a, e
	add a, $20
	ld e, a
	jr nc, .countRow
	ld a, d
	and a, $fc
	ld b, a
	ld a, d
	inc a
	and a, $03
	or a, b
	ld d, a
.countRow:
	pop bc
	dec c
	jr nz, CopyVramMapRectangle
	ret

; Unreferenced. Copy tiles from HL to VRAM at vSignedTileDataLow with B indicating a second VRAM bank and C holding the tile count.
CopyTileGraphicsAt8800:
	xor a, a
	ldh [rVBK], a
	ld d, c
	ld a, b
	or a, a
	jr z, .copyRemaining
	ld b, d
	ld c, $00
	ld de, vSignedTileDataLow
	call CopyTilesAt9000.copy
	ld c, b
	ld a, $01
	ldh [rVBK], a

.copyRemaining:
	ld de, vSignedTileDataLow
	jr CopyTilesAt9000.copy

; Copy C tiles from HL to vSignedTileDataZero, wrapping to vSignedTileDataLow at vTileMap0. The secondary entry takes DE as destination.
CopyTilesAt9000:
	ld de, vSignedTileDataZero
.copy:
	push bc
.readCompareLine:
	ldh a, [rLYC]
	ld b, a
.waitDrawing:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitDrawing
.waitHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlank
	ldh a, [rLY]
	cp a, b
	jr z, .readCompareLine
	REPT 15
		ld a, [hl+]
		ld [de], a
		inc e
	ENDR
	ld a, [hl+]
	ld [de], a
	inc de
	ld a, d
	and a, $18
	cp a, $18
	jr nz, .countTile
	ld de, vSignedTileDataLow
.countTile:
	dec c
	jr nz, .readCompareLine
	pop bc
	ret

; Unreferenced. Add packed BCD from DE to the three-byte value and set its update flag.
AddPackedBcdValue:
	ld hl, wPackedBcdValue + 2
	ld a, [hl]
	add a, e
	daa
	ld [hl-], a
	ld a, [hl]
	adc a, d
	daa
	ld [hl-], a
	ld a, [hl]
	adc a, $00
	daa
	ld [hl], a
	ld a, $01
	ld [wPackedBcdUpdated], a
	ret

; Expand A packed BGR555 words at DE to three 5-bit components per color at HL, ordered red, blue and green.
ExpandBgr555Colors:
	push af
	ld a, [de]
	inc de
	ld c, a
	and a, $1f
	ld [hl+], a
	ld a, [de]
	inc de
	ld b, a
	rra
	rra
	and a, $1f
	ld [hl+], a
	ld a, b
	sla c
	rla
	sla c
	rla
	sla c
	rla
	and a, $1f
	ld [hl+], a
	pop af
	dec a
	jr nz, ExpandBgr555Colors
	ret

; Load the picture descriptor at DE. Copy its 64-byte palette, then copy its tile graphics and tilemap from their respective banks.
LoadPicture:
	ld bc, vTileMap0
	ldh a, [hRomBank]
	ldh [hSavedBank], a
	push bc
	push de
	ld hl, wPalettes
	ld bc, $0040 ; constant, palette byte count
	call CopyBytesDeToHl
	pop hl
	push hl
	ld bc, $0045 ; constant, offset of the tile graphics descriptor
	add hl, bc
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	push af
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	pop af
	set_rom_bank
	xor a, a
	ldh [rVBK], a
	ld a, b
	or a, a
	jr z, .copyRemainingTiles
	ld b, c
	ld c, $00
	call CopyTilesAt9000
	ld c, b
	ld a, $01
	ldh [rVBK], a
.copyRemainingTiles:
	call CopyTilesAt9000
	pop hl
	ld bc, $0040 ; constant, map descriptor offset
	add hl, bc
	ldh a, [hSavedBank]
	set_rom_bank
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, d
	set_rom_bank
	pop de
	call CopyVramMapRectangle
	ldh a, [hSavedBank]
	set_rom_bank
	ret

; Fill BC bytes at HL with A and return HL just beyond the filled range.
FillBytesHl:
	dec bc
	inc b
	inc c
.fill:
	ld [hl+], a
	dec c
	jr nz, .fill
	dec b
	jr nz, .fill
	ret

; Unreferenced. Write C to B bytes from HL, masking interrupts until each VRAM write completes.
FillVramBytesSafely:
.nextByte:
	di

.waitAccessible:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAccessible
	ld a, c
	ld [hl+], a
	ei
	dec b
	jr nz, .nextByte
	ret
