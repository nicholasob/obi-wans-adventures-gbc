; Define solid tile $80 in VRAM bank 1 and fill the visible 20 by 18 cells using palette 7.
FillRasterBackground:
	ld hl, vSignedTileDataLow
	ld a, $01
	ldh [rVBK], a
.waitTileBusy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitTileBusy
.waitTileFree:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitTileFree
	ld a, $ff
	REPT 16
	ld [hl+], a
	ENDR
	ld hl, vTileMap0
	ld de, $0020 ; constant, tilemap stride
	ld b, $12
.row:
	xor a, a
	ldh [rVBK], a
.waitMapBusy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitMapBusy
.waitMapFree:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitMapFree
	ld a, $80
	REPT 19
	ld [hl+], a
	ENDR
	ld [hl], a
	ld a, $01
	ldh [rVBK], a
.waitAttrBusy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitAttrBusy
.waitAttrFree:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAttrFree
	ld a, $0f
	REPT 19
	ld [hl-], a
	ENDR
	ld [hl], a
	add hl, de
	dec b
	jr nz, .row
	ret

; HL points to eight-byte records with two position bytes and two far pointers. A leading $ff ends the list.
; Carry indicates a button skip. Each picture stays up for at least 120 VBlanks unless skipped.
PlayRasterSequence:
	push hl
	call InitRasterStatHandler
	ld a, $c4
	call BuildFadeTable
	pop hl
.nextPicture:
	push hl
	call FillSolidBgScreen
	pop hl
	push hl
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	srl b
	rra
	srl b
	rra
	srl b
	rra
	or a, c
	ld c, a
	ld a, b
	add a, HIGH(vTileMap0)
	ld b, a
	call LoadRasterImage
	call BuildFadedRasterPalettes
	ld a, $01
	ld [wSoundInMainLoop], a
	ld a, $01
	call FadeInRasterImage
	ld b, $78
.waitFrame:
	call WaitVBlank
	push bc
	call ReadJoypad
	pop bc
	; Flag 0 disables button skips. Flag 1 bypasses the final sound wait.
	ldh a, [hSequenceFlags]
	rra
	jr c, .countFrame
	ld a, [wJoypadPressed]
	and a, PAD_BUTTONS
	jr nz, .skip
.countFrame:
	dec b
	jr nz, .waitFrame
	inc b
	pop hl
	push hl
	ld bc, $0008 ; constant, eight bytes
	add hl, bc
	ld a, [hl]
	inc a
	jr nz, .fadeOut
	ldh a, [hSequenceFlags]
	bit 1, a
	jr nz, .fadeOut
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, [wMusicFlags]
	and a, $0f
	jr nz, .waitFrame
	ld a, [wLaneActive]
	or a, a
	jr nz, .waitFrame
.fadeOut:
	ld a, $01
	call FadeOutRasterImage
	call WaitVBlank
	call ClearBgPalettes
	xor a, a
	ld [wSoundInMainLoop], a
	pop hl
	ld bc, $0008 ; constant, eight bytes
	add hl, bc
	ld a, [hl]
	inc a
	jr nz, .nextPicture
	call DisableStatInterrupt
	call ClearScreenAndPalettes
	or a, a
	ret

.skip:
	ld a, $01
	ld [wSoundInMainLoop], a
	call WaitVBlank
	call DisableStatInterrupt
	call ClearScreenAndPalettes
	call TickSoundDriver
	pop hl
	scf
	ret
