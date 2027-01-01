; Save a 15-tile vertical column of tilemap indices and attributes starting at HL
; into the backup buffer at [BC] (low byte wraps), drawing vertical border tile $7d
; and attribute $89 (VRAM bank 1, palette 1, BG priority). Wraps within a 1 KiB tilemap.
SaveAndDrawBorderColumn:
	ld de, $0020 ; constant, tilemap row stride (32 tiles)
	xor a, a
	ldh [rVBK], a
	push hl
	REPT 15
.waitTile\@:
		ldh a, [rSTAT]
		and a, STAT_BUSY
		jr nz, .waitTile\@
		ld a, [hl]
		ld [hl], $7d
		ld [bc], a
		inc c
		add hl, de
		res 2, h
	ENDR
	pop hl
	ld a, $01
	ldh [rVBK], a
	REPT 15
.waitAttr\@:
		ldh a, [rSTAT]
		and a, STAT_BUSY
		jr nz, .waitAttr\@
		ld a, [hl]
		ld [hl], $89
		ld [bc], a
		inc c
		add hl, de
		res 2, h
	ENDR
	ret

; Restore a 15-tile vertical column of tilemap indices (VRAM bank 0) and attributes
; (VRAM bank 1) at HL from the backup buffer at [BC] (low byte wraps).
RestoreBorderColumn:
	ld de, $0020 ; constant, tilemap row stride (32 tiles)
	xor a, a
	ldh [rVBK], a
	push hl
	call CopyVramColumnFromBuf
	pop hl
	ld a, $01
	ldh [rVBK], a

; Copy 15 bytes from [BC] (low byte wraps) to a vertical tilemap column starting at HL
; in the active VRAM bank, stepping by DE = $0020 and wrapping within the 1 KiB tilemap.
CopyVramColumnFromBuf:
	REPT 15
.wait\@:
		ldh a, [rSTAT]
		and a, STAT_BUSY
		jr nz, .wait\@
		ld a, [bc]
		ld [hl], a
		inc c
		add hl, de
		res 2, h
	ENDR
	ret

; Save a 21-tile horizontal row of tilemap indices and attributes starting at HL into
; the backup buffer at [BC] (low byte wraps), drawing corner tile $7e at both ends,
; horizontal border tile $7f between them, and attribute $89 across all 21 cells.
SaveAndDrawBorderRow:
	push hl
	xor a, a
	ldh [rVBK], a
.waitLeftCorner:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitLeftCorner
	ld a, [hl]
	ld [hl], $7e
	ld [bc], a
	inc c
	inc l
	res 5, l
	REPT 19
.waitTile\@:
		ldh a, [rSTAT]
		and a, STAT_BUSY
		jr nz, .waitTile\@
		ld a, [hl]
		ld [hl], $7f
		ld [bc], a
		inc c
		inc l
		res 5, l
	ENDR
	; Note: last corner omits the wait for STAT_BUSY in the original ROM.
	ld a, [hl]
	ld [bc], a
	ld [hl], $7e
	inc c
	pop hl
	ld a, $01
	ldh [rVBK], a
	REPT 21
.waitAttr\@:
		ldh a, [rSTAT]
		and a, STAT_BUSY
		jr nz, .waitAttr\@
		ld a, [hl]
		ld [hl], $89
		ld [bc], a
		inc c
		inc l
		res 5, l
	ENDR
	ret

; Restore a 21-tile horizontal row of tilemap indices (VRAM bank 0) and attributes
; (VRAM bank 1) at HL from the backup buffer at [BC] (low byte wraps).
RestoreBorderRow:
	push hl
	xor a, a
	ldh [rVBK], a
	call CopyVramRowFromBuf
	pop hl
	ld a, $01
	ldh [rVBK], a

; Copy 21 bytes from [BC] (low byte wraps) to a horizontal tilemap row starting at HL
; in the active VRAM bank, wrapping within the 32-tile row via res 5, l.
CopyVramRowFromBuf:
	REPT 21
.wait\@:
		ldh a, [rSTAT]
		and a, STAT_BUSY
		jr nz, .wait\@
		ld a, [bc]
		ld [hl+], a
		inc c
		res 5, l
	ENDR
	ret

; Compute the screen-border tilemap origin from cell coordinates (wBorderCellY, wBorderCellX),
; back up the existing tiles and attributes into vBorderBackup (both VRAM banks), and draw
; a 21x17 hollow border frame (top, bottom, left, right).
DrawScreenBorderFrame:
	ld l, $00
	ld a, [wBorderCellY]
	and a, $0f
	rra
	rr l
	rra
	rr l
	add a, HIGH(vTileMap0)
	ld h, a
	ld a, [wBorderCellX]
	and a, $0f
	add a, a
	add a, l
	ld l, a
	push hl
	push hl
	push hl
	ld bc, vBorderBackup
	call SaveAndDrawBorderRow
	pop hl
	inc h
	inc h
	res 2, h
	call SaveAndDrawBorderRow
	pop hl
	set 5, l
	call SaveAndDrawBorderColumn
	pop hl
	ld a, l
	add a, $14
	ld l, a
	set 5, l
	jp SaveAndDrawBorderColumn

; Restore the 21x17 tilemap border frame area previously backed up into vBorderBackup
; by DrawScreenBorderFrame using cell coordinates (wBorderCellY, wBorderCellX).
RestoreScreenBorderFrame:
	ld l, $00
	ld a, [wBorderCellY]
	and a, $0f
	rra
	rr l
	rra
	rr l
	add a, HIGH(vTileMap0)
	ld h, a
	ld a, [wBorderCellX]
	and a, $0f
	add a, a
	add a, l
	ld l, a
	push hl
	push hl
	push hl
	ld bc, vBorderBackup
	call RestoreBorderRow
	pop hl
	inc h
	inc h
	res 2, h
	call RestoreBorderRow
	pop hl
	set 5, l
	call RestoreBorderColumn
	pop hl
	ld a, l
	add a, $14
	ld l, a
	set 5, l
	jp RestoreBorderColumn
