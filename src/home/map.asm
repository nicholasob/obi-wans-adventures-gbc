; Update the visible scroll and draw origins. Refresh newly exposed metatile rows
; and columns in both VRAM banks when the camera crosses a 16-pixel boundary.
UpdateMapScroll:
	ld a, [wMapScrollDisabled]
	or a, a
	ret nz
	xor a, a
	ldh [rVBK], a
	ld a, BANK(wMapRowPointers)
	ldh [rWBK], a
	ldh a, [hRomBank]
	push af
	ldh a, [hTilesetBank]
	set_rom_bank
	; Cache the low byte of each camera coordinate in metatile units.
	ld b, $0f
	ldh a, [hCameraYHi]
	and a, b
	swap a
	ld l, a
	ld a, [wScrollYOffset]
	ld c, a
	ldh a, [hCameraY]
	add a, c
	ld [wScrollY], a
	swap a
	and a, b
	or a, l
	ldh [hNewCameraCellY], a
	ldh a, [hCameraCellX]
	ld h, a
	ldh a, [hCameraXHi]
	and a, b
	swap a
	ld l, a
	ldh a, [hCameraX]
	ld [wScrollX], a
	swap a
	and a, b
	or a, l
	ldh [hCameraCellX], a
	cp a, h
	jp z, .checkRow
	jr c, .columnPosition
	; Moved right: the new column is ten cells further, at the right edge.
	add a, $0a
	; DE = tile map address of the top of the column, HL = its first map cell.
.columnPosition:
	ld c, a
	and a, b
	ld e, a
	ld d, HIGH(vTileMap0) >> 2
	ldh a, [hNewCameraCellY]
	ld l, a
	and a, b
	swap a
	rla
	rl d
	or a, e
	rla
	rl d
	ld e, a
	rl l
	ld h, HIGH(wMapRowPointers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld b, $00
	add hl, bc
	add hl, bc
	ld a, $09
.columnMetatile:
	ldh [hCellsLeft], a
	push hl
	ld a, [hl+]
	ld c, a
	ld a, [hl]
	and a, $01
	ld l, c
	ld h, a
	draw_metatile
	ld a, e
	add a, b ; B is TILEMAP_WIDTH from draw_metatile
	ld e, a
	ld a, d
	adc a, $00
	and a, $fb ; Wrap within the 32-row tile map.
	ld d, a
	pop bc
	ldh a, [hMapWidth]
	ld l, a
	ld h, $00
	add hl, hl
	add hl, bc
	ldh a, [hCellsLeft]
	dec a
	jr nz, .columnMetatile
	ld a, [hl+]
	ld c, a
	ld a, [hl]
	and a, $01
	ld l, c
	ld h, a
	draw_metatile
	ld b, $0f
.checkRow:
	ldh a, [hCameraCellX]
	ld c, a
	and a, b
	ld e, a
	ld d, HIGH(vTileMap0) >> 2
	ldh a, [hCameraCellY]
	ld h, a
	ldh a, [hNewCameraCellY]
	ldh [hCameraCellY], a
	cp a, h
	jp z, .updateDrawOrigins
	jr c, .rowPosition
	; Moved down: the new row is nine cells further, at the lower edge.
	add a, $09
	; DE = tile map address of the left end of the row, HL = its first map cell.
.rowPosition:
	ld l, a
	and a, b
	swap a
	rla
	rl d
	or a, e
	rla
	rl d
	ld e, a
	rl l
	ld h, HIGH(wMapRowPointers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld b, $00
	add hl, bc
	add hl, bc
	ld a, $0a
.rowMetatile:
	ldh [hCellsLeft], a
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	and a, $01
	push hl
	ld l, c
	ld h, a
	draw_metatile
	ld a, e
	sub a, $1e
	and a, $de
	ld e, a
	pop hl
	ldh a, [hCellsLeft]
	dec a
	jr nz, .rowMetatile
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	and a, $01
	ld l, c
	ld h, a
	draw_metatile
.updateDrawOrigins:
	ld b, $00
	ldh a, [hCameraCellX]
	cpl
	inc a
	ldh [hNegCamCellX], a
	ldh a, [hCameraCellY]
	cpl
	inc a
	ldh [hNegCamCellY], a
	ldh a, [hCameraX]
	sub a, $35
	cpl
	ldh [hDrawOriginX], a
	ldh a, [hCameraXHi]
	sbc a, b
	cpl
	ldh [hDrawOriginXHi], a
	ldh a, [hCameraY]
	ld l, a
	ldh a, [hCameraYHi]
	ld h, a
	ld a, [wScrollYOffset]
	ld e, a
	rla
	sbc a, a
	ld d, a
	add hl, de
	ld a, l
	sub a, $41
	cpl
	ldh [hDrawOriginY], a
	ld a, h
	sbc a, b
	cpl
	ldh [hDrawOriginYHi], a
	pop af
	set_rom_bank
	ret

; Replace map cell H (column), L (row) with metatile BC. Update both VRAM tilemap banks when it is on screen.
ReplaceMapMetatile:
	ld a, BANK(wMapRowPointers)
	ldh [rWBK], a
	ldh a, [hNegCamCellY]
	add a, l
	cp a, $0a
	jr nc, .offscreen
	ldh a, [hNegCamCellX]
	add a, h
	cp a, $0b
	jr nc, .offscreen
	ldh a, [hRomBank]
	push af
	ldh a, [hTilesetBank]
	set_rom_bank
	push bc
	ld c, h
	ld a, h
	and a, $0f
	ld e, a
	ld d, HIGH(vTileMap0) >> 2
	ld a, l
	and a, $0f
	swap a
	rla
	rl d
	or a, e
	rla
	rl d
	ld e, a
	rl l
	ld h, HIGH(wMapRowPointers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld b, $00
	add hl, bc
	add hl, bc
	pop bc
	ld [hl], c
	inc l
	ld a, [hl]
	and a, $fe
	or a, b
	ld [hl], a
	ld l, c
	ld h, b
	draw_metatile
	pop af
	set_rom_bank
	ret

.offscreen:
	ld e, h
	rl l
	ld h, HIGH(wMapRowPointers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld d, $00
	add hl, de
	add hl, de
	ld [hl], c
	inc l
	ld a, [hl]
	and a, $fe
	or a, b
	ld [hl], a
	ret

; Unreferenced. Use metatile BC to select the destination tile and VRAM bank, then copy four tiles from bank E at HL.
CopyReplacementTileGraphics:
	ldh a, [hRomBank]
	push af
	push hl
	push de
	ldh a, [hTilesetBank]
	set_rom_bank
	ld l, c
	ld h, b
	add hl, hl
	add hl, hl
	add hl, hl
	ldh a, [hTilesetBaseHi]
	add a, h
	ld h, a
	ld a, [hl+]
	add a, $80
	swap a
	ld d, a
	and a, $f0
	ld e, a
	ld a, d
	and a, $0f
	add a, HIGH(vSignedTileDataLow)
	ld d, a
	inc l
	inc l
	inc l
	ld a, [hl]
	rra
	rra
	rra
	and a, $01
	ldh [rVBK], a
	pop bc
	ld a, c
	set_rom_bank
	pop hl
	ld c, $04
	call CopyTilesAt9000.copy
	pop af
	set_rom_bank
	ret
