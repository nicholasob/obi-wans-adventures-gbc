; Blink two colors until Start, fade out and switch to GAME_INIT_MENU.
WaitForTextScreenStart:
	ld b, $00
.wait:
	ld a, [wJoypadPressed]
	and a, PAD_START
	jr nz, .exit
	call WaitVBlank
	bit 4, b
	jr nz, .poll
	ld hl, wTextBlinkColors
	bit 5, b
	jr nz, .light
	xor a, a
	REPT 4
		ld [hl+], a
	ENDR
	jr .poll

.light:
	ld [hl], $ef ; gray ($3def) and white ($7fff)
	inc l
	ld [hl], $3d
	inc l
	ld [hl], $ff
	inc l
	ld [hl], $7f
.poll:
	inc b
	push bc
	call ReadJoypad
	pop bc
	jr .wait

.exit:
	ld hl, wTextBlinkColors
	xor a, a
	REPT 4
		ld [hl+], a
	ENDR
	ld a, $01
	call FadeOutRasterImage
	xor a, a
	ld [wSoundInMainLoop], a
	ld a, GAME_INIT_MENU
	ld [wGameState], a
	call WaitVBlank
	jp ClearScreenAndPalettes
	ds 526, 0 ; pad to the next 4 KiB boundary
