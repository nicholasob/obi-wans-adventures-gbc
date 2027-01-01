; Pushed return address for all selector states. Draw the cursor and save the object header.
DrawLanguageCursor:
	call QueueScreenFrame
	pop hl
	save_fields hObjType, hObjState, hObjList
	ret

; Handle the five-way selector at DE. wPlayerXHi holds the pending language until confirmation.
UpdateLanguageMenu:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	ld hl, DrawLanguageCursor
	push hl
	ldh a, [hObjState]
	or a, a
	jp z, .init
	dec a
	jp nz, .finish
	ld a, [wPaletteFadeActive]
	or a, a
	ret nz
	ld a, [wJoypadPressed]
	ld b, a
	and a, PAD_A | PAD_SELECT | PAD_START
	jp nz, .confirm
	ld a, [wPlayerXHi]
	ld c, a
	bit B_PAD_LEFT, b
	jr z, .checkRight
	sub a, $03
	jr z, .select
	ld a, $02
	jr .select

.checkRight:
	bit B_PAD_RIGHT, b
	jr z, .checkUp
	sub a, $02
	jr z, .select
	ld a, $03
	jr .select

.checkUp:
	bit B_PAD_UP, b
	jr z, .checkDown
	sub a, $04
	jr z, .select
	ld a, $01
	jr .select

.checkDown:
	bit B_PAD_DOWN, b
	jr z, .noInput
	dec a
	jr z, .select
	ld a, $04
.select:
	cp a, c
	jr z, .redraw
	ld [wPlayerXHi], a
	ld a, $0c
	rst RstPlaySound
	jr .redraw

.noInput:
	ret

.redraw:
	ld bc, $3838 ; constant, center cursor X and Y
	ld a, [wPlayerXHi]
	dec a
	jr nz, .checkLeftFlag
	ld c, $10
.checkLeftFlag:
	dec a
	jr nz, .checkRightFlag
	ld b, $00
.checkRightFlag:
	dec a
	jr nz, .checkBottomFlag
	ld b, $70
.checkBottomFlag:
	dec a
	jr nz, .positionCursor
	ld c, $60
.positionCursor:
	ld a, b
	ldh [hObjX], a
	ld a, c
	ldh [hObjY], a
	ld hl, wBgPalette1
	ld de, LanguageCenterDimPalette
	ld bc, $0028 ; constant, five palettes
	call CopyBytesDeToHl
	ld a, [wPlayerXHi]
	add a, a
	add a, a
	add a, a
	ld b, a
	add a, LOW(LanguagePicture.highlight)
	ld e, a
	ld d, HIGH(LanguagePicture.highlight)
	jr nc, .copyHighlight
	inc d
.copyHighlight:
	ld a, LOW(wBgPalette1)
	add a, b
	ld l, a
	ld h, HIGH(wBgPalette1)
	ld bc, $0008 ; constant, eight bytes
	call CopyBytesDeToHl
	ld hl, wBgPalette1
	ld bc, $1404 ; constant, 20 colors from color 4
	ld a, $03
	call FadePalettesToColors
	ret

.init:
	ld a, $01
	ld [wSoundInMainLoop], a
	ld a, $e3
	ld [wLcdc], a
	ld de, LanguagePicture
	call LoadPicture
	ld hl, wBgPalette2
	ld de, LanguageDimPalettes
	ld bc, $0020 ; constant, four palettes
	call CopyBytesDeToHl
	ld hl, wSpritePalette0Color1
	ld de, LanguageCursorColors
	ld bc, $000e ; constant, seven colors
	call CopyBytesDeToHl
	ld hl, wPalettes
	ld bc, $2800 ; constant, 40 colors from color 0
	ld a, $03
	call FadePalettesToColors
	ld a, [wLanguage]
	ld [wPlayerXHi], a
	xor a, a
	ld [wPlayerX], a
	ldh [hObjFrame], a
	ld a, $08
	ldh [hObjAttr], a
	ld a, LOW(SpriteAnimList39 + 12 * 3)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList39 + 12 * 3)
	ldh [hObjAnimHi], a
	; Start at the center even when the saved language is elsewhere.
	ld a, $38
	ldh [hObjX], a
	ld a, $38
	ldh [hObjY], a
	ld a, $01
	ldh [hObjState], a
	ret

.confirm:
	ld a, $0f
	rst RstPlaySound
	ld a, $03
	ld bc, $4000 ; constant, $40 colors from color 0
	call FadePalettesToBlack
	ld a, [wPlayerXHi]
	ld [wLanguage], a
	ld l, a
	ld h, HIGH(LanguageTextBanks)
	ld a, [hl]
	ld [wLanguageBank], a
	ld a, $02
	ldh [hObjState], a
	ret

.finish:
	ld a, [wPaletteFadeActive]
	or a, a
	ret nz
	xor a, a
	ld [wStateRunning], a
	ld a, GAME_INTRO
	ld [wGameState], a
	ret

; First of five contiguous dim palettes. The initial screen leaves this center flag bright.
LanguageCenterDimPalette:
	from_rom 02:78b1
	dw ?*4 ; constant, BGR555 colors

; Four unselected flag palettes after the center palette, each four BGR555 words.
LanguageDimPalettes:
	from_rom 02:78b9
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors

; Seven BGR555 words copied to sprite colors 1 through 7.
LanguageCursorColors:
	from_rom 02:78d9
	dw ?*4 ; constant, BGR555 colors
	dw ?*3 ; constant, BGR555 colors

; Eight background palettes, map dimensions and far pointer, then tile count and far pointer.
LanguagePicture:
	from_rom 02:78e7
	dw ?*4 ; constant, BGR555 colors
.highlight:
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	db ?*2
	farptr LanguagePictureMap
	dw ? ; constant, tile count
	farptr LanguagePictureTiles
