; Direction jump table for UpdateTileScroller, indexed by hObjState (right, left, up, down).
TileScrollerStates:
	dw ScrollVramTilesRight
	dw ScrollVramTilesLeft
	dw ScrollVramTileUp
	dw ScrollVramTileDown
	ASSERT @ - TileScrollerStates == TILE_SCROLLER_DOWN + 2

; Update routine of TYPE_TILE_SCROLLER: VRAM background tile pixel scroller (for conveyors/water).
; Copies 10 struct bytes to HRAM (frame mask hObjAnimRate and two bank:addr tile pointers from hTileBank on)
; and runs TileScrollerStates[hObjState] whenever (hFrameCounter & hObjAnimRate) == 0.
UpdateTileScroller:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hObjAnimRate, hTileBank, hTileAddress, hTileAddressHi, hTile2Bank, hTile2Address
	load_fields hTile2AddressHi
	ldh a, [hFrameCounter]
	ld b, a
	ldh a, [hObjAnimRate]
	and a, b
	jr nz, FinishTileScrollerUpdate
	ld hl, FinishTileScrollerUpdate
	push hl
	ldh a, [hObjState]
	add a, LOW(TileScrollerStates)
	ld l, a
	ld h, HIGH(TileScrollerStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl

; Epilogue of UpdateTileScroller: write the 10 HRAM fields back to the object struct.
FinishTileScrollerUpdate:
	pop hl
	save_fields hObjType, hObjState, hObjList, hObjAnimRate, hTileBank, hTileAddress, hTileAddressHi, hTile2Bank, hTile2Address
	save_fields hTile2AddressHi
	ret

; State TILE_SCROLLER_RIGHT: rotate the VRAM tiles at hTileBank:hTileAddress and hTile2Bank:hTile2Address
; right by 1 pixel during HBlank.
ScrollVramTilesRight:
	ldh a, [hTileBank]
	ldh [rVBK], a
	ldh a, [hTileAddress]
	ld l, a
	ldh a, [hTileAddressHi]
	ld h, a
.waitNotHBlank1:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitNotHBlank1
.waitHBlank1:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlank1
REPT 15
	rrc [hl]
	inc l
ENDR
	rrc [hl]
	ldh a, [hTile2Bank]
	ldh [rVBK], a
	ldh a, [hTile2Address]
	ld l, a
	ldh a, [hTile2AddressHi]
	ld h, a
.waitNotHBlank2:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitNotHBlank2
.waitHBlank2:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlank2
REPT 15
	rrc [hl]
	inc l
ENDR
	rrc [hl]
	ret

; State TILE_SCROLLER_LEFT: rotate the VRAM tiles at hTileBank:hTileAddress and hTile2Bank:hTile2Address
; left by 1 pixel during HBlank.
ScrollVramTilesLeft:
	ldh a, [hTileBank]
	ldh [rVBK], a
	ldh a, [hTileAddress]
	ld l, a
	ldh a, [hTileAddressHi]
	ld h, a
.waitNotHBlank1:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitNotHBlank1
.waitHBlank1:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlank1
REPT 15
	rlc [hl]
	inc l
ENDR
	rlc [hl]
	ldh a, [hTile2Bank]
	ldh [rVBK], a
	ldh a, [hTile2Address]
	ld l, a
	ldh a, [hTile2AddressHi]
	ld h, a
.waitNotHBlank2:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitNotHBlank2
.waitHBlank2:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlank2
REPT 15
	rlc [hl]
	inc l
ENDR
	rlc [hl]
	ret

; Rotate one VRAM tile up a row during HBlank. Object bytes +4..6 give bank and address.
ScrollVramTileUp:
	ldh a, [hTileBank]
	ldh [rVBK], a
	ldh a, [hTileAddress]
	ld l, a
	ldh a, [hTileAddressHi]
	ld h, a
	ld d, h
	ld e, l
.waitBusy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitBusy
.waitBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitBlank
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	REPT 14
		ld a, [hl+]
		ld [de], a
		inc e
	ENDR
	ld a, c
	ld [de], a
	inc e
	ld a, b
	ld [de], a
	ret

; Rotate one VRAM tile down a row during HBlank. Save the last row for the top.
ScrollVramTileDown:
	ldh a, [hTileBank]
	ldh [rVBK], a
	ldh a, [hTileAddress]
	ld l, a
	ldh a, [hTileAddressHi]
	ld h, a
	ld de, $000f ; constant, last byte of tile
	add hl, de
	ld d, h
	ld e, l
.waitBusy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitBusy
.waitBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitBlank
	ld a, [hl-]
	ld c, a
	ld a, [hl-]
	ld b, a
	REPT 14
		ld a, [hl-]
		ld [de], a
		dec e
	ENDR
	ld a, c
	ld [de], a
	dec e
	ld a, b
	ld [de], a
	ret
