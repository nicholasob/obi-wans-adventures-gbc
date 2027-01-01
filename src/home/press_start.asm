; State GAME_PRESS_START: show the title screen text and wait for Start, then return to the menu.
PressStartScreenState:
	call ResetDisplayForScreen
	call FillSolidBgScreen
	ld de, TitleScreenScript
	call ShowTextScreen
	ld a, BANK(WaitForTextScreenStart)
	set_rom_bank
	jp WaitForTextScreenStart

; Generate the 5-character password for the current wLevel into wPasswordChars by
; seeding hRandom deterministically from wLevel and drawing 5 chars via
; PickPasswordChar, then re-seed hRandom from rDIV.
GenerateLevelPassword:
	ld a, [wLevel]
	cpl
	ldh [hRandom], a
	add a, $7b
	ldh [hRandom + 1], a
	ld b, $05
	ld hl, wPasswordChars
.nextChar:
	push hl
	push bc
	call PickPasswordChar
	pop bc
	pop hl
	ld [hl+], a
	dec b
	jr nz, .nextChar
	ldh a, [rDIV]
	ldh [hRandom], a
	ret

; Placeholder handler of GAME_EMPTY in GameStates: 47 NOPs that fall
; straight through into SoundSetRomBank.
EmptyGameState:
	REPT 47
		nop
	ENDR
