; Main menu background raster picture descriptor (palette stream, then image data),
; referenced by MainMenuBgHeader.
MainMenuPicture:
	farptr PicMainMenuColors
	farptr PicMainMenuImage

; Intro sequence frames. Each 8-byte record gives destination tile column and row,
; a far pointer to the raster palette stream, and a far pointer to the image data.
; A leading $ff ends the list.
IntroPictureSequence:
	db $00, $04
	farptr PicIntroObiWanCloseUpColors
	farptr PicIntroObiWanCloseUpImage

	db $00, $04
	farptr PicIntroJediCloakedColors
	farptr PicIntroJediCloakedImage

	db $00, $04
	farptr PicIntroJarJarAndObiWanColors
	farptr PicIntroJarJarAndObiWanImage

	db $00, $04
	farptr PicIntroDroidekasColors
	farptr PicIntroDroidekasImage

	db $00, $04
	farptr PicIntroBattleDroidsColors
	farptr PicIntroBattleDroidsImage

	db $00, $04
	farptr PicIntroMaulStandoffColors
	farptr PicIntroMaulStandoffImage

	db $00, $04
	farptr PicIntroReactorShaftColors
	farptr PicIntroReactorShaftImage

	db $00, $04
	farptr PicIntroMaulDuelColors
	farptr PicIntroMaulDuelImage

	db $ff

; Fall death screen raster picture descriptor, referenced by FallDeathState.
FallDeathPicture:
	farptr PicObiWanFallingColors
	farptr PicObiWanFallingImage

; Unreferenced raster picture descriptor pointing to a duplicate of the ending Naboo parade.
UnusedCreditsPicture:
	farptr PicUnusedNabooParadeColors
	farptr PicUnusedNabooParadeImage

; Opening logo sequence shown before the intro, in the same format as IntroPictureSequence.
OpeningPictureSequence:
	db $00, $00
	farptr PicLogoLucasArtsColors
	farptr PicLogoLucasArtsImage

	db $01, $07
	farptr PicLogoThqColors
	farptr PicLogoThqImage

	db $00, $00
	farptr PicLogoHotGenColors
	farptr PicLogoHotGenImage

	db $ff

; Far pointers to level descriptors within the bank 3f data block, in level order.
LevelDescriptors:
	farptr Level1Descriptor
	farptr Level2Descriptor
	farptr Level3Descriptor
	farptr Level4Descriptor
	farptr Level5Descriptor
	farptr Level6Descriptor
	farptr Level7Descriptor
	farptr Level8Descriptor
	farptr Level9Descriptor

; The music track of each level, an index into TrackDirectory. RespawnLevel starts it.
LevelMusicTracks:
	db $0c, $0b, $08, $09, $0a, $07, $06, $05, $04

; Handler addresses indexed by twice the game state. Switchable handlers are in ROM bank 1.
GameStates:
	dw StartLevel
	dw LoadAndStartRoom
	dw InitIntroState
	dw GameOverState
	dw StartNewGameState
	dw FallDeathState
	dw EmptyGameState
	dw InitMenuState
	dw LevelCompleteState
	dw EndingTextState
	dw LanguageSelectState
	dw LegalNoticeState
	dw 0
	dw CiviliansKilledState
	dw RespawnLevel
	dw PressStartScreenState
	ASSERT (@ - GameStates) / 2 == GAME_PRESS_START + 1

; Run the game. Each state handler in GameStates ends with a return to .nextState.
RunGame:
	xor a, a
	ld [wLanguage], a
	ld a, BANK(TextEn_PasswordPrompt) 
	ld [wLanguageBank], a
	ld a, GAME_LEGAL_NOTICE
	ld [wGameState], a
.nextState:
	ld a, BANK("bank01")
	set_rom_bank
	ld a, $ff
	ld [wStateRunning], a
	xor a, a
	ld [wGameStateScratch], a
	ld bc, .nextState
	push bc
	ld a, [wGameState]
	add a, a
	ld l, a
	ld h, $00
	ld bc, GameStates
	add hl, bc
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl

; One frame of every screen that uses the sprite list: update, wait for VBlank, show, repeat
; until the state clears wStateRunning.
RunFrames:
	ld a, BANK(UpdatePaletteFade)
	set_rom_bank
	call UpdatePaletteFade
	ld a, BANK("bank01")
	set_rom_bank
	call BuildSpriteOam
	; Each of the hOamUsed / 4 sprites gets its tile through one 16-byte transfer to VRAM bank 1.
	; The return address enters .copyTiles just far enough before its end: twelve bytes of code per sprite.
	ld a, $01
	ldh [rVBK], a
	ld de, rROMB0 + $100
	ld a, HIGH(vSpriteTiles)
	ldh [rVDMA_DEST_HIGH], a
	ld a, LOW(vSpriteTiles)
	ldh [rVDMA_DEST_LOW], a
	xor a, a
	ld h, a
	ldh a, [hOamUsed]
	ld c, a
	rrca
	add a, c
	add a, a
	ld c, a
	rl h
	ld a, LOW(.tilesCopied)
	sub a, c
	ld l, a
	ld a, HIGH(.tilesCopied)
	sbc a, h
	ld h, a
	push hl
	ld a, $01
	ldh [rVBK], a
	ldh a, [hVBlankCount]
	or a, a
	call z, WaitVBlank
	ld a, $01
	ld [wSoundInMainLoop], a
	call WaitVBlank
	di
	xor a, a
	ldh [hVBlankCount], a
	ld [wSoundInMainLoop], a
	ld a, [wScrollX]
	ldh [rSCX], a
	ld [hShownScrollX], a
	ld a, [wScrollY]
	ldh [rSCY], a
	ld [hShownScrollY], a
	ld hl, wSpriteTileSources
	ld bc, $0f << 8 | LOW(rVDMA_LEN)
	jp hOamDma

; A source is its address with the bank minus 12 in the unused low four bits, low byte first.
.copyTiles:
REPT 40
	ld a, [hl+]
	ldh [rVDMA_SRC_LOW], a
	and a, b
	add a, BANK(SpriteTilePool)
	ld [de], a
	ld a, [hl+]
	ldh [rVDMA_SRC_HIGH], a
	ld a, e
	ldh [c], a
ENDR
.tilesCopied:
	ASSERT .tilesCopied - .copyTiles == 40 * 12
	ei
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, BANK(UpdateAudioDriver)
	set_rom_bank
	call UpdateAudioDriver
	xor a, a
	ldh [rVBK], a
	ld a, BANK("bank01")
	set_rom_bank
	call Random
	call ReadJoypad
	ldh a, [hFrameCounter]
	add a, $01
	ldh [hFrameCounter], a
	ldh a, [hFrameCounter + 1]
	adc a, $00
	ldh [hFrameCounter + 1], a
	call ClearOamYsAndDrawList
	call UpdateObjects
	ld a, [wStateRunning]
	and a, a
	jp nz, RunFrames
	ld a, $ff
	ldh [rLYC], a
	ret

; Fill the palette buffer with white, upload the palettes during VBlank and tick audio.
ShowWhitePalettes:
	ld a, $ff
	ld hl, wPalettes
	ld b, $90
.fill:
	ld [hl+], a
	dec b
	jr nz, .fill
	ld a, $01
	ld [wSoundInMainLoop], a
	call WaitVBlank
	call UploadBufferedPalettes
	call TickSoundDriver
	xor a, a
	ld [wSoundInMainLoop], a
	ret

; Show the message for the original Game Boy and never return.
ShowColorOnlyMessage:
	ld a, BANK(DisplayColorOnlyMessage)
	set_rom_bank
	jp DisplayColorOnlyMessage
