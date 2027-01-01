; 4 BG palettes (16 BGR555 colors) followed by 32 zero bytes, read directly by
; StatHandlerLower (src/home/text_screen.asm) and as the base of the 74-byte portrait
; descriptor passed to LoadPictureTilesAndMap by ShowDialogWindow.
DialogPortraitPalettes:
	from_rom 03:483f
	dw ?*4 ; constant, BG palette 0 (BGR555)
	dw ?*4 ; constant, BG palette 1 (BGR555)
	dw ?*4 ; constant, BG palette 2 (BGR555)
	dw ?*4 ; constant, BG palette 3 (BGR555)
	ds 32, 0

; Map (+$40) and tile (+$45) descriptors for DialogPortraitPalettes:
; 4x4 map at bank $3b:$4f48 and $000d tiles at bank $3b:$4f68.
DialogPortraitDesc:
	db $04, $04
	farptr DialogPortraitMap
	db $0d, $00
	farptr DialogPortraitTiles

; Only used by ShowDialogWindow. Draw dialog window scroll arrows in the window tilemap:
; up arrow (tiles $60/$61) at vWinMap / +$20 when scroll line hDialogScroll != 0,
; down arrow (tiles $62/$63) at +$40 / +$60 when hDialogLines - 4 > hDialogScroll.
DrawDialogScrollArrows:
	ldh a, [hDialogScroll]
	cp a, $00
	jr z, .clearUpArrow
.waitUpSet:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitUpSet
	xor a, a
	ldh [rVBK], a
	ld hl, vWinMap
	ld [hl], $60
	ld hl, vWinMap + $20
	ld [hl], $61
	ld a, $01
	ldh [rVBK], a
	ld hl, vWinMap
	ld [hl], $01
	ld hl, vWinMap + $20
	ld [hl], $01
	jr .checkDownArrow

.clearUpArrow:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .clearUpArrow
	xor a, a
	ldh [rVBK], a
	ld hl, vWinMap
	ld [hl], $00
	ld hl, vWinMap + $20
	ld [hl], $00
	ld a, $01
	ldh [rVBK], a
	ld hl, vWinMap
	ld [hl], $01
	ld hl, vWinMap + $20
	ld [hl], $01
.checkDownArrow:
	ldh a, [hDialogScroll]
	ld d, a
	ldh a, [hDialogLines]
	sub a, $04
	cp a, d
	jr z, .clearDownArrow
	jr c, .clearDownArrow
.waitDownSet:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitDownSet
	xor a, a
	ldh [rVBK], a
	ld hl, vWinMap + $40
	ld [hl], $62
	ld hl, vWinMap + $60
	ld [hl], $63
	ld a, $01
	ldh [rVBK], a
	ld hl, vWinMap + $40
	ld [hl], $01
	ld hl, vWinMap + $60
	ld [hl], $01
	jr .done

.clearDownArrow:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .clearDownArrow
	xor a, a
	ldh [rVBK], a
	ld hl, vWinMap + $40
	ld [hl], $00
	ld hl, vWinMap + $60
	ld [hl], $00
	ld a, $01
	ldh [rVBK], a
	ld hl, vWinMap + $40
	ld [hl], $01
	ld hl, vWinMap + $60
	ld [hl], $01
.done:
	ret

; Unreferenced. Open a scrolling text dialog window displaying the ASCII
; text at HL (a code below $20 ends a line, a zero after it the text) alongside the portrait in
; DialogPortraitPalettes. Up/Down scroll; A/B/Start close.
ShowDialogWindow:
	push hl
	ld hl, DialogArrowTiles
	ld de, $8600 ; constant, VRAM bank 0 tile $60 (shares range with vSpriteTiles in bank 1)
	ld c, $04
	call CopyTilesAt9000.copy
	ld a, $7f
	ld [wWinX], a
	ld a, $90
	ld [wWinY], a
	ld hl, SetWindowPositionOffset
	call AppendVBlankCall
	pop hl
	xor a, a
	ldh [hDialogScroll], a
	ld a, $a0
	ldh [rWX], a
	ld a, $93
	ldh [rWY], a
	ld a, [wLcdc]
	or a, $20
	ld [wLcdc], a
	; Write the text. Codes below $20 end a line, a zero after that ends the text.
	ld de, vWinMap + $a4
	xor a, a
	ldh [rVBK], a
	ld b, $00
.nextLine:
	push de
.waitCharHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitCharHBlank
	ld a, [hl+]
	sub a, $20
	jr c, .endOfLine
	ld [de], a
	inc e
	jr .waitCharHBlank

.endOfLine:
	pop de
	ld a, [hl]
	or a, a
	jr z, .textDone
	inc b
	ld a, e
	add a, $20
	ld e, a
	ld a, d
	adc a, $00
	ld d, a
	jr nz, .nextLine
	inc d
	jr .nextLine

.textDone:
	ld a, b
	cp a, $04
	jr nc, .storeLineCount
	ld a, $04
.storeLineCount:
	ldh [hDialogLines], a
	ld a, $01
	ldh [rVBK], a
	; Clear the attributes of 28 rows.
	ld hl, vWinMap + $80
	ld b, $1c
.clearAttrRow:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .clearAttrRow
.waitAttrHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAttrHBlank
	xor a, a
	REPT 32
		ld [hl+], a
	ENDR
	dec b
	jr nz, .clearAttrRow
	ld hl, DialogPortraitPalettes
	ld bc, vWinMap + $01
	call LoadPictureTilesAndMap
	call DrawDialogScrollArrows
	call WaitVBlank
	; Slide the window up by two lines per frame, first below the split line of the screen, then above it.
	ld a, LOW(StatHandlerLower)
	ld [wStatNextPtr], a
	ld a, HIGH(StatHandlerLower)
	ld [wStatNextPtr + 1], a
	ld a, $8f
	ldh [hStatNextLyc], a
	ld a, $96
	ldh [hStatLowerScy], a
	ld a, $01
	ld [wSoundInMainLoop], a
.slideOpenLower:
	call WaitVBlank
	ld hl, hStatLowerScy
	inc [hl]
	inc [hl]
	ldh a, [hStatNextLyc]
	dec a
	dec a
	ldh [hStatNextLyc], a
	ld [wWinY], a
	add a, $03
	ldh [rWY], a
	cp a, $82
	jr z, .startUpperOpen
	call TickSoundDriver
	jr .slideOpenLower

.startUpperOpen:
	xor a, a
	ldh [hStatNextLyc], a
	ld a, LOW(StatHandlerLower)
	ld [wStatMidPtr], a
	ld a, HIGH(StatHandlerLower)
	ld [wStatMidPtr + 1], a
.slideOpenUpper:
	ld hl, hStatLowerScy
	inc [hl]
	inc [hl]
	ldh a, [hStatMidLyc]
	dec a
	dec a
	ldh [hStatMidLyc], a
	ld [wWinY], a
	add a, $03
	ldh [rWY], a
	call TickSoundDriver
	call WaitVBlank
	ldh a, [hStatMidLyc]
	cp a, $6b
	jr nz, .slideOpenUpper
.inputLoop:
	call DrawDialogScrollArrows
	call WaitVBlank
	call TickSoundDriver
	call ReadJoypad
	ld a, [wJoypadPressed]
	ld a, [wJoypadHeld]
	and a, PAD_UP
	call nz, .scrollUp
	ld a, [wJoypadHeld]
	and a, PAD_DOWN
	call nz, .scrollDown
	ld a, [wJoypadPressed]
	and a, PAD_A | PAD_B | PAD_START
	jr z, .inputLoop
.waitRelease:
	call ReadJoypad
	ld a, [wJoypadPressed]
	or a, a
	jr nz, .waitRelease
	; Slide it down the same way and restore the screen split.
.slideCloseUpper:
	call TickSoundDriver
	call WaitVBlank
	ld hl, hStatLowerScy
	dec [hl]
	dec [hl]
	ldh a, [hStatMidLyc]
	inc a
	inc a
	ldh [hStatMidLyc], a
	ld [wWinY], a
	add a, $03
	ldh [rWY], a
	cp a, $82
	jr nz, .slideCloseUpper
	call TickSoundDriver
	call WaitVBlank
	ld a, $7f
	ldh [hStatNextLyc], a
	ld a, LOW(StatHandlerLower)
	ld [wStatNextPtr], a
	ld a, HIGH(StatHandlerLower)
	ld [wStatNextPtr + 1], a
	ld a, LOW(StatHandlerMid)
	ld [wStatMidPtr], a
	ld a, HIGH(StatHandlerMid)
	ld [wStatMidPtr + 1], a
.slideCloseLower:
	ld hl, hStatLowerScy
	dec [hl]
	dec [hl]
	ldh a, [hStatNextLyc]
	inc a
	inc a
	ldh [hStatNextLyc], a
	ld [wWinY], a
	add a, $03
	ldh [rWY], a
	cp a, $92
	jr z, .closeDone
	call TickSoundDriver
	call WaitVBlank
	jr .slideCloseLower

.closeDone:
	ld hl, SetWindowPositionOffset
	call RemoveVBlankCall
	xor a, a
	ldh [hStatNextLyc], a
	ld hl, wLcdc
	res 5, [hl]
	ld a, $ff
	ldh [rWY], a
	xor a, a
	ld [wSoundInMainLoop], a
	ret

.scrollDown:
	ldh a, [hDialogScroll]
	ld d, a
	ldh a, [hDialogLines]
	sub a, $04
	cp a, d
	ret z
	ret c
	ldh a, [hDialogScroll]
	inc a
	ldh [hDialogScroll], a
	ld c, $08
.downStep:
	call WaitVBlank
	ldh a, [hStatLowerScy]
	inc a
	ldh [hStatLowerScy], a
	dec c
	jr nz, .downStep
	ret

.scrollUp:
	ldh a, [hDialogScroll]
	or a, a
	ret z
	dec a
	ldh [hDialogScroll], a
	ld c, $08
.upStep:
	call WaitVBlank
	ldh a, [hStatLowerScy]
	dec a
	ldh [hStatLowerScy], a
	dec c
	jr nz, .upStep
	ret

; 4 2bpp tiles (64 bytes) for dialog window scroll arrows loaded to $8600.
DialogArrowTiles:
	from_rom 03:4b00
	db ?*16
	db ?*16
	db ?*16
	db ?*16
