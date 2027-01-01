; 20-byte shuffled consonant alphabet sampled by PickPasswordChar.
PasswordShuffledAlphabet:
	db "PQRCDWFGHZJLMKVSTXBN"

; 20-byte sorted consonant alphabet mapped from password entry grid indices 0..19.
PasswordAlphabet:
	db "BCDFGHJKLMNPQRSTVWXZ"

; Check whether the 5-character password at wPasswordChars matches any level 1..8 by seeding
; hRandom deterministically from the level and calling PickPasswordChar 5 times.
; Returns Z set and level number in A on match, NZ otherwise.
FindPasswordLevel:
	ld a, $01
.nextLevel:
	push af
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
	cp a, [hl]
	jr nz, .mismatch
	inc hl
	dec b
	jr nz, .nextChar
	pop af
	cp a, a
	ret

.mismatch:
	pop af
	inc a
	cp a, LEVEL_COUNT
	jr nz, .nextLevel
	or a, a
	ret

; Sample a random consonant from PasswordShuffledAlphabet (indices 0..19).
PickPasswordChar:
	call Random
	and a, $1f
	cp a, $14
	jr nc, PickPasswordChar
	add a, LOW(PasswordShuffledAlphabet)
	ld l, a
	ld h, HIGH(PasswordShuffledAlphabet)
	ld a, [hl]
	ret

; Main-menu "Password" callback. Sets wMenuPaletteHandler.loadGroupCount + 1 = 3, fades colors 29..30 to
; MenuFadeDarkColors, and sets menu state MENU_OPEN_PASSWORD.
FadeToPasswordMenu:
	ld a, $03
	ld [wMenuPaletteHandler.loadGroupCount + 1], a
	inc a
	ld bc, $021d ; constant, 2 colors starting at palette index $1d
	ld hl, MenuFadeDarkColors
	call FadePalettesToColors
	ld a, MENU_OPEN_PASSWORD
	ldh [hObjState], a
	ret

; State MENU_OPEN_PASSWORD. Once fade completes, loads PasswordMenuData (text indent 3), sets
; hObjState = MENU_PASSWORD, uploads OBJ palette 0 colors 1..3, clears the 6-byte password buffer
; at wPasswordChars (5 characters and a 0), and resets cursor/length/blink state.
InitPasswordMenu:
	ld a, [wPaletteFadeActive]
	or a, a
	ret nz
	ld hl, PasswordMenuData
	ld a, $03
	call LoadMenuSubmenu
	ld a, MENU_PASSWORD
	ldh [hObjState], a
.waitPalette:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitPalette
	ld hl, rOBPI
	ld a, $82
	ld [hl+], a
	ld [hl], $01
	ld [hl], $02
	ld [hl], $75
	ld [hl], $57
	ld [hl], $46
	ld [hl], $13
	ld hl, wPasswordChars + 5
	xor a, a
	REPT 5
		ld [hl-], a
	ENDR
	ld [hl], a
	xor a, a
	ld [wPlayerZ], a ; password cursor column 0..10 (reuses wPlayerZ)
	ld [wPlayerXFrac], a ; password cursor row 0..1 (reuses wPlayerXFrac)
	ld [wPlayerX], a ; entered password length 0..5 (reuses wPlayerX)
	ld [wPlayerYFrac], a ; cursor blink counter (reuses wPlayerYFrac)
	ret

; State MENU_PASSWORD. Handles D-pad navigation on the 2x11 password entry grid (col 0..10,
; row 0..1), B/delete, Select/cancel, Start/submit, and A/select (0..19 append letter
; from PasswordAlphabet, 20 submit, 21 cancel, 23 delete [unreachable on 2x11]).
UpdatePasswordMenu:
	ld hl, wPlayerYFrac
	inc [hl]
	ld a, [hl]
	and a, $07
	call z, DrawPasswordUnderscore
	ld a, [wPlayerZ]
	ld e, a
	ld a, [wPlayerXFrac]
	ld d, a
	ld a, [wJoypadPressed]
	ld b, a
	and a, PAD_CTRL_PAD
	jr z, .checkLeft
	push bc
	push de
	ld a, $0c
	rst RstPlaySound
	pop de
	pop bc
.checkLeft:
	bit B_PAD_LEFT, b
	jr z, .checkRight
	ld a, e
	or a, a
	jr nz, .noWrapLeft
	ld e, $0b
.noWrapLeft:
	dec e
.checkRight:
	bit B_PAD_RIGHT, b
	jr z, .checkUp
	ld a, e
	cp a, $0a
	jr nz, .noWrapRight
	ld e, $ff
.noWrapRight:
	inc e
.checkUp:
	bit B_PAD_UP, b
	jr z, .checkDown
	ld a, d
	or a, a
	jr nz, .noWrapUp
	ld d, $02
.noWrapUp:
	dec d
.checkDown:
	bit B_PAD_DOWN, b
	jr z, .storeCursor
	ld a, d
	cp a, $01
	jr nz, .noWrapDown
	ld d, $ff
.noWrapDown:
	inc d
.storeCursor:
	ld a, e
	ld [wPlayerZ], a
	ld a, d
	ld [wPlayerXFrac], a
	bit B_PAD_B, b
	jp nz, .deleteChar
	bit B_PAD_START, b
	jp nz, .submit
	bit B_PAD_SELECT, b
	jp nz, .cancel
	bit B_PAD_A, b
	jp z, DrawPasswordCursor
	; Compute flat index = row * 11 + col.
	ld a, d
	add a, a
	add a, d
	add a, a
	add a, a
	sub a, d
	add a, e
	cp a, $14
	jr nc, .checkDeleteCell
	ld b, a
	ld a, [wPlayerX]
	cp a, $05
	jp nc, DrawPasswordCursor
	ld a, b
	add a, LOW(PasswordAlphabet)
	ld l, a
	ld h, HIGH(PasswordAlphabet)
	ld c, [hl]
	ld a, [wPlayerX]
	add a, LOW(wPasswordChars)
	ld l, a
	ld h, HIGH(wPasswordChars)
	ld a, c
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld [hl-], a
	dec l
	push hl
	call ClearPasswordCursorBlink
	pop hl
	ld a, [wPlayerX]
	inc a
	ld [wPlayerX], a
	dec a
	swap a
	ld e, a
	ld d, HIGH(vPasswordEntryTiles)
	ld b, $05
	ld a, $01
	ldh [rVBK], a
	call DrawTextFromScript
	ld a, $0f
	rst RstPlaySound
	jr DrawPasswordCursor

.checkDeleteCell:
	cp a, $17
	jr nz, .checkSubmitCell
.deleteChar:
	ld a, [wPlayerX]
	or a, a
	jr z, .checkSubmitCell
	call ClearPasswordCursorBlink
	ld a, $44
	rst RstPlaySound
	ld a, [wPlayerX]
	dec a
	ld [wPlayerX], a
	ld b, a
	add a, LOW(wPasswordChars + 1)
	ld l, a
	ld h, HIGH(wPasswordChars + 1)
	xor a, a
	ld [hl+], a
	ld [hl-], a
	dec l
	ld a, b
	swap a
	ld e, a
	ld d, HIGH(vPasswordEntryTiles)
	ld b, $05
	ld a, $01
	ldh [rVBK], a
	call DrawTextFromScript
	jr DrawPasswordCursor

.checkSubmitCell:
	cp a, $14
	jr nz, .checkCancelCell
.submit:
	call ClearPasswordCursorBlink
	jp SubmitPassword

.checkCancelCell:
	cp a, $15
	jr nz, DrawPasswordCursor
.cancel:
	call DrawPasswordCursor
	jp FadeToMainMenu

; Draw the password grid selection cursor sprite (PasswordCursorAnim, attribute 8).
DrawPasswordCursor:
	ld a, [wPlayerZ]
	swap a
	rrca
	add a, $3b
	ldh [hObjX], a
	ld a, [wPlayerXFrac]
	swap a
	add a, $57
	ldh [hObjY], a
	ld a, LOW(SpriteAnimList39 + 13 * 3)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList39 + 13 * 3)
	ldh [hObjAnimHi], a
	xor a, a
	ldh [hObjFrame], a
	ld a, $08
	ldh [hObjAttr], a
	jp QueueScreenFrame

; State MENU_SUBMIT_PASSWORD. If 5 characters were entered and match a level password (1..8),
; set wLevel, exit the menu, and start that level; otherwise fade to wrong-password
; menu state MENU_OPEN_WRONG_PASSWORD.
SubmitPassword:
	ld a, [wPlayerX]
	cp a, $05
	jr nz, .wrong
	call FindPasswordLevel
	jr nz, .wrong
	ld [wLevel], a
	call ExitMenuScreen
	jp StartNewGame.startLevel

.wrong:
	ld a, MENU_OPEN_WRONG_PASSWORD
	jp FadeToMainMenu.fadeToState

; State MENU_OPEN_WRONG_PASSWORD. Once fade completes, plays error SFX $43 and displays
; WrongPasswordMenuData (text indent 0).
InitWrongPasswordMenu:
	ld a, [wPaletteFadeActive]
	or a, a
	ret nz
	ld a, $43
	rst RstPlaySound
	ld hl, WrongPasswordMenuData
	xor a, a
	jp LoadMenuSubmenu

; If the blinking cursor tile is currently shown (bit 3 of wPlayerYFrac), reset the
; timer to 7 and fall through to redraw/toggle the underscore at the current slot.
ClearPasswordCursorBlink:
	ld a, [wPlayerYFrac]
	bit 3, a
	ret z
	ld a, $07
	ld [wPlayerYFrac], a

; Draw the blinking underscore text script MenuText_PasswordCursor at the current password entry
; tile slot (VRAM bank 1 $8c00 + wPlayerX * 16, indent 5).
DrawPasswordUnderscore:
	ld a, [wPlayerX]
	swap a
	ld e, a
	ld d, HIGH(vPasswordEntryTiles)
	ld b, $05
	ld hl, MenuText_PasswordCursor
	ld a, $01
	ldh [rVBK], a
	jp DrawTextFromScript
