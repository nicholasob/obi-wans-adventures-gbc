; Run up to wFadeStepsPerUpdate palette steps. Return remaining steps in A, Z when done.
AdvancePaletteFade:
	ldh a, [rWBK]
	push af
	ld a, $00
	ldh [rWBK], a
	ld a, [wFadePaletteIndexPort]
	ld c, a
	ld a, [wFadeColorCount]
	ld b, a
	ld a, [wFadeColorBufferLo]
	ld e, a
	ld a, [wFadeColorBufferHi]
	ld d, a
	ld a, [wPaletteFadeSteps]
	ld h, a
	or a, a
	jr z, .finish
	rst WaitHdma
	ld a, [wFadeStepsPerUpdate]
	ld l, a
.step:
	push hl
	call StepPaletteFadeColors
	pop hl
	dec h
	jr z, .finish
	dec l
	jr nz, .step
.finish:
	pop af
	ldh [rWBK], a
	ld a, h
	ld [wPaletteFadeSteps], a
	or a, a
	ret

; Advance the palette fade and retire the object at DE when no steps remain.
UpdateFadeObject:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	call AdvancePaletteFade
	jr nz, .save
	xor a, a
	ldh [hObjList], a
.save:
	pop hl
	save_fields hObjType, hObjState, hObjList
	ret
