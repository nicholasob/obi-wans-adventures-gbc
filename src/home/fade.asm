; Unreferenced. Start a fade to white, then wait for its steps and final upload.
FadeToWhiteAndWait:
	call FadePalettesToWhite
	jr FadeToPaletteAndWait.advanceFade

; Unreferenced. Start a fade to black, then wait for its steps and final upload.
FadeToBlackAndWait:
	call FadePalettesToBlack
	jr FadeToPaletteAndWait.advanceFade

; Unreferenced. Start a fade between palettes, then wait for its steps and final upload.
FadeToPaletteAndWait:
	call FadePalettesToColors

.advanceFade:
	call UpdateObjects
	call WaitVBlank
	ld a, [wPaletteFadeSteps]
	or a, a
	jr nz, FadeToPaletteAndWait.advanceFade

.waitForUpload:
	halt
	nop
	ld a, [wPaletteFadeActive]
	or a, a
	jr nz, .waitForUpload
	ret

; Advance fade steps until the remaining-step counter reaches zero, then wait for the last upload.
WaitForPaletteFade:
	push bc
	push hl
	ldh a, [hRomBank]
	push af
	ld a, BANK(AdvancePaletteFade)
	set_rom_bank
	ld a, [wPaletteFadeSteps]
	or a, a
	jr z, .waitForUpload
.advance:
	call AdvancePaletteFade
	ld a, [wPaletteFadeSteps]
	or a, a
	jr nz, .advance
.waitForUpload:
	halt
	nop
	ld a, [wPaletteFadeActive]
	or a, a
	jr nz, .waitForUpload
	pop af
	set_rom_bank
	pop hl
	pop bc
	ret

; Copy B packed colors from HL into the palette buffer at color index C and upload them.
CopyAndUploadPaletteColors:
	call GetPaletteSlot
	push af
	push bc
	push de
	ldh a, [rWBK]
	push af
	ld a, $00
	ldh [rWBK], a
.copyColor:
	ld a, [hl+]
	ld [de], a
	inc e
	ld a, [hl+]
	ld [de], a
	inc e
	dec b
	jr nz, .copyColor
	pop af
	ldh [rWBK], a
	pop de
	pop bc
	pop af
	jp UploadPaletteColors

; Apply one fixed-point RGB fade step to B packed colors at DE using the component accumulators at wFadeComponentSteps.
StepPaletteFadeColors:
	push bc
	push de
	ld hl, wFadeComponentSteps
.nextColor:
	push bc
	ld a, [de]
	ld c, a
	inc e
	ld a, [de]
	ld b, a
	ld a, [hl+]
	add a, a
	jr c, .subtractRed
	add a, [hl]
	ld [hl+], a
	jr nc, .stepGreen
	inc c
	jr .stepGreen

.subtractRed:
	add a, [hl]
	ld [hl+], a
	jr c, .stepGreen
	dec c
.stepGreen:
	ld a, [hl+]
	add a, a
	jr c, .subtractGreen
	add a, [hl]
	ld [hl+], a
	jr nc, .storeLowByte
	ld a, c
	add a, $20
	ld c, a
	jr nc, .storeLowByte
	inc b
	jr .storeLowByte

.subtractGreen:
	add a, [hl]
	ld [hl+], a
	jr c, .storeLowByte
	ld a, c
	sub a, $20
	ld c, a
	jr nc, .storeLowByte
	dec b
.storeLowByte:
	ld a, c
	dec e
	ld [de], a
	inc e
	ld a, [hl+]
	add a, a
	jr c, .subtractBlue
	add a, [hl]
	ld [hl+], a
	jr nc, .storeHighByte
	ld a, b
	add a, $04
	ld b, a
	jr .storeHighByte

.subtractBlue:
	add a, [hl]
	ld [hl+], a
	jr c, .storeHighByte
	ld a, b
	sub a, $04
	ld b, a
.storeHighByte:
	ld a, b
	and a, $7f
	ld [de], a
	inc de
	pop bc
	dec b
	jr nz, .nextColor
	pop de
	pop bc
	ret

; Fill both palette buffers with $ff and upload them.
SetPalettesWhite:
	ld b, $ff
	jr SetPalettesBlack.fillAndUpload

; Fill both palette buffers with zero and upload them.
SetPalettesBlack:
	ld b, $00
.fillAndUpload:
	ldh a, [rWBK]
	push af
	ld a, $00
	ldh [rWBK], a
	ld a, b
	ld hl, wFadePaletteBuffer
	ld bc, $0080 ; constant, both 64-byte palettes
	call FillBytesHl
	pop af
	ldh [rWBK], a
	ld bc, ($40 << 8) | LOW(rBGPI)
	ld de, wFadePaletteBuffer
	xor a, a
	jr UploadPaletteColors

; Upload B colors at DE to the palette data port after index port C, starting at color index A.
UploadPaletteColors:
	push af
	push bc
	push de
	push hl
	add a, a
	or a, $80
	ldh [c], a
	inc c
	ldh a, [rWBK]
	push af
	ld a, $00
	ldh [rWBK], a
	ld h, d
	ld l, e
.waitAccessible:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAccessible
	ld a, [hl+]
	ldh [c], a
	ld a, [hl+]
	ldh [c], a
	ld a, l
	cp a, $c0
	jr nz, .countColor
	inc c
	ld a, $80
	ldh [c], a
	inc c
.countColor:
	dec b
	jr nz, .waitAccessible
	pop af
	ldh [rWBK], a
	pop hl
	pop de
	pop bc
	pop af
	ret

; Set the fade target to maximum intensity and join the solid-color fade setup.
FadePalettesToWhite:
	ld h, $1f ; constant, maximum color component
	db $11 ; LD DE,d16 consumes the next entry point's LD H,0 and leaves H intact.

; Set the solid-color fade target to zero. Build component deltas from the selected buffered colors.
FadePalettesToBlack:
	ld h, $00
	ld [wFadeStepsPerUpdate], a
	ld a, [wPaletteFadeActive]
	or a, a
	call nz, WaitForPaletteFade
	ldh a, [rWBK]
	push af
	ld a, $00
	ldh [rWBK], a
	call GetPaletteSlot
	ld [wFadeColorStart], a
	ld a, c
	ld [wFadePaletteIndexPort], a
	ld a, b
	ld [wFadeColorCount], a
	ld a, e
	ld [wFadeColorBufferLo], a
	ld a, d
	ld [wFadeColorBufferHi], a
	ld c, h
	ld hl, wFadeComponentSteps
.buildSolidDeltas:
	push bc
	ld a, [de]
	inc e
	ld b, a
	and a, $1f
	sub a, c
	cpl
	inc a
	add a, a
	add a, a
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld a, [de]
	rl b
	rla
	rl b
	rla
	rl b
	rla
	and a, $1f
	sub a, c
	cpl
	inc a
	add a, a
	add a, a
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld a, [de]
	inc e
	rra
	rra
	and a, $1f
	sub a, c
	cpl
	inc a
	add a, a
	add a, a
	ld [hl+], a
	xor a, a
	ld [hl+], a
	pop bc
	dec b
	jr nz, .buildSolidDeltas
	jr FadePalettesToColors.startFade

; Build component deltas from the selected buffered colors to the packed target colors at HL and schedule the fade.
FadePalettesToColors:
	ld [wFadeStepsPerUpdate], a
	ld a, [wPaletteFadeActive]
	or a, a
	call nz, WaitForPaletteFade
	ldh a, [rWBK]
	push af
	ld a, $00
	ldh [rWBK], a
	call GetPaletteSlot
	ld [wFadeColorStart], a
	ld a, c
	ld [wFadePaletteIndexPort], a
	ld a, b
	ld [wFadeColorCount], a
	ld a, e
	ld [wFadeColorBufferLo], a
	ld a, d
	ld [wFadeColorBufferHi], a
	push bc
	push hl
	ld hl, wFadeComponentSteps
.unpackStartColors:
	ld a, [de]
	inc e
	ld c, a
	and a, $1f
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld a, [de]
	rl c
	rla
	rl c
	rla
	rl c
	rla
	and a, $1f
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld a, [de]
	inc e
	rra
	rra
	and a, $1f
	ld [hl+], a
	xor a, a
	ld [hl+], a
	dec b
	jr nz, .unpackStartColors
	pop de
	pop bc
	ld hl, wFadeComponentSteps
.buildTargetDeltas:
	ld a, [de]
	inc de
	ld c, a
	and a, $1f
	sub a, [hl]
	add a, a
	add a, a
	ld [hl+], a
	inc hl
	ld a, [de]
	rl c
	rla
	rl c
	rla
	rl c
	rla
	and a, $1f
	sub a, [hl]
	add a, a
	add a, a
	ld [hl+], a
	inc hl
	ld a, [de]
	inc de
	rra
	rra
	and a, $1f
	sub a, [hl]
	add a, a
	add a, a
	ld [hl+], a
	inc hl
	dec b
	jr nz, .buildTargetDeltas
.startFade:
	ld a, $20
	ld [wPaletteFadeSteps], a
	ld [wPaletteFadeActive], a
	ld hl, UploadFadedPalettes
	call AppendVBlankCall
	call AllocateObjectSlot
	jr c, .restoreBank
	ld [hl], TYPE_FADE
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList1)
.restoreBank:
	pop af
	ldh [rWBK], a
	ret

; Convert palette color index C (0..63; bit 5 selects OBJ over BG) to its
; WRAM buffer pointer DE (wFadePaletteBuffer + 2 * C), palette index register low byte
; C (LOW(rBGPI) or LOW(rOBPI)), and bank-local color index A (0..31).
GetPaletteSlot:
	ld a, c
	add a, a
	add a, LOW(wFadePaletteBuffer)
	ld e, a
	ld d, HIGH(wFadePaletteBuffer)
	jr nc, .noCarry
	inc d
.noCarry:
	push de
	ld d, c
	ld a, c
	and a, $20
	swap a
	add a, LOW(rBGPI)
	ld c, a
	ld a, d
	and a, $1f
	pop de
	ret

; VBlank callback registered by AppendVBlankCall. Uploads the palette range
; described by wFadeColorStart to wFadeColorBufferHi via UploadPaletteColors; when wPaletteFadeSteps reaches 0, unregisters
; itself via RemoveVBlankCall and clears wPaletteFadeActive.
UploadFadedPalettes:
	push af
	push bc
	push de
	push hl
	ld a, [wFadePaletteIndexPort]
	ld c, a
	ld a, [wFadeColorCount]
	ld b, a
	ld a, [wFadeColorBufferLo]
	ld e, a
	ld a, [wFadeColorBufferHi]
	ld d, a
	ld a, [wFadeColorStart]
	call UploadPaletteColors
	ld a, [wPaletteFadeSteps]
	or a, a
	jr nz, .done
	ld hl, UploadFadedPalettes
	call RemoveVBlankCall
	xor a, a
	ld [wPaletteFadeActive], a
.done:
	pop hl
	pop de
	pop bc
	pop af
	ret
