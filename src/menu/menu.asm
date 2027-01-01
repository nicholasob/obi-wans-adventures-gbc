; State GAME_INIT_MENU (main menu / options / password). Resets display state,
; initializes the raster STAT handler and fade table, installs a TYPE_MENU object at
; wPlayerObject (update list 2), and runs frames.
InitMenuState:
	call ResetDisplayForScreen
	call ResetSpriteDrawList
	call ResetObjects
	call InitRasterStatHandler
	ld a, $c5
	call BuildFadeTable
	ld hl, wPlayerObject
	ld [hl], TYPE_MENU
	inc l
	ld [hl], MENU_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	jp RunFrames

; Eight-entry state jump table for UpdateMenuObject, indexed by hObjState (even bytes).
MenuStateTable:
	dw InitMainMenu
	dw UpdateActiveMenu
	dw UpdatePasswordMenu
	dw SubmitPassword
	dw InitOptionsMenu
	dw InitMainMenuSubmenu
	dw InitPasswordMenu
	dw InitWrongPasswordMenu
	ASSERT @ - MenuStateTable == MENU_OPEN_WRONG_PASSWORD + 2

; Update routine for TYPE_MENU (menu state machine at wPlayerObject). Copies type,
; state, and list bytes to HRAM and dispatches through MenuStateTable[hObjState].
UpdateMenuObject:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	ld hl, .writeBack
	push hl
	ldh a, [hObjState]
	add a, LOW(MenuStateTable)
	ld l, a
	ld h, HIGH(MenuStateTable)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.writeBack:
	pop hl
	save_fields hObjType, hObjState, hObjList
	ret
	; Unreferenced. Falls through into InitMainMenu.
	call ExitMenuScreen

; State MENU_INIT. Loads the menu background raster image from
; MainMenuBgHeader, renders MainMenuData text and bank-1 tilemap attributes, installs
; the wMenuPaletteHandler palette VBlank handler with patched stack pointers, fades in, and sets
; hObjState = MENU_ACTIVE.
InitMainMenu:
	ld hl, MainMenuBgHeader
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	push hl
	ld h, [hl]
	ld l, a
	push bc
	push hl
	call FillSolidBgScreen
	call ClearOamAndUpload
	pop hl
	pop bc
	xor a, a
	ldh [hShownScrollX], a
	ldh [hShownScrollY], a
	ld [wScrollX], a
	ld [wScrollY], a
	call LoadRasterImage
	call BuildFadedRasterPalettes
	pop hl
	inc hl
	ld a, [hl+]
	ld [wPlayerXHi], a ; menu item count (reuses player object field at wPlayerXHi)
	xor a, a
	ld [wPlayerX], a ; selected menu item index (reuses player object field at wPlayerX)
	ld a, [hl+]
	ld [wMapRowWidthTiles], a
	swap a
	rrca
	ld [wTextBoxWidthPx], a
	rlca
	ld e, a
	and a, $f0
	ld [wTextRowStride], a
	ld a, e
	and a, $0f
	ld [wTextRowStrideHi], a
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld e, a
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	push hl
	push bc
	push de
	ld h, [hl]
	ld l, a
	ld a, $01
	ldh [rVBK], a
	ld de, vMenuTextTiles
	ld b, $07
	call DrawTextFromScript
	pop hl
	pop de
	ld c, $81
	push hl
	push de
	call FillBgMapTilesBank1
	pop de
	pop hl
	ld a, $01
	ldh [rVBK], a
.attrRow:
	ld a, [wMapRowWidthTiles]
	ld b, a
.attrCol:
	dec de
	bit 7, d
	jr nz, .attrsDone
.waitAttr:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAttr
	ld a, $0f
	ld [hl+], a
	dec b
	jr nz, .attrCol
	ld a, [wMapRowWidthTiles]
	cpl
	add a, $21
	add a, l
	ld l, a
	ld a, [wMapRowWidthTiles]
	jr nc, .attrRow
	inc h
	jr .attrRow

.attrsDone:
	pop hl
	inc hl
	ld a, l
	ld [wPlayerY], a ; active menu cancel/items pointer low (reuses wPlayerY)
	ld a, h
	ld [wPlayerYHi], a ; active menu cancel/items pointer high (reuses wPlayerYHi)
	ld hl, wMenuPaletteHandler
	ld de, MenuPaletteIrqTemplate
	ld bc, MenuPaletteIrqTemplate.end - MenuPaletteIrqTemplate
	call CopyBytesDeToHl
	; Patch primary (wMenuPaletteHandler.loadSource + 1) and secondary (wMenuPaletteHandler.loadFaded + 1) palette SP operands inside wMenuPaletteHandler.
	ld hl, wRasterStatHandler.loadSource + 1
	ld a, [hl]
	ld [wMenuPaletteHandler.loadSource + 1], a
	add a, $ac
	ld [hl+], a
	ld [wRasterPaletteSource], a
	ld a, [hl]
	ld [wMenuPaletteHandler.loadSource + 2], a
	jr nc, .noCarryPrimary
	inc [hl]
.noCarryPrimary:
	ld a, [hl]
	ld [wRasterPaletteSourceHi], a
	ld a, $18 ; opcode of JR
	ld [wRasterStatHandler.uploadPalettes], a
	ld a, wRasterStatHandler.menuEntry - wRasterStatHandler.uploadPalettes - 2
	ld [wRasterStatHandler.uploadPalettes + 1], a
	ld hl, wRasterFadeBuffer
	ld a, [hl]
	ld [wMenuPaletteHandler.loadFaded + 1], a
	add a, $ac
	ld [hl+], a
	jr nc, .noCarrySecondary
	inc [hl]
.noCarrySecondary:
	ld a, [hl]
	ld [wMenuPaletteHandler.loadFaded + 2], a
	ld a, $1b
	ldh [rLYC], a
	ld [wRasterLyc], a
	ld a, $01
	ld [wSkipRasterSoundTick], a
	ld a, $c9 ; constant, RET opcode initializing wVBlankCalls
	ld [wVBlankCalls], a
	ld hl, wMenuPaletteHandler
	call AppendVBlankCall
	ld hl, ApplyScrollAndLcdc
	call AppendVBlankCall
	ld a, $01
	call FadeInRasterImage
	call ResetSpriteDrawList
	ld a, $01
	ld [wSoundInMainLoop], a
	call WaitVBlank
	; Load OBJ palette 7 colors 1..3 (OCPS index $3a with auto-increment = $ba).
	ld hl, MenuFadeBaseColors
	ld c, LOW(rOCPS)
	ld a, $ba
	ldh [c], a
	inc c
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	; Note: copies 4 colors starting at index $1c; color 31 overreads 2 bytes of MenuPaletteIrqTemplate.
	ld bc, $041c ; constant, 4 colors starting at palette index $1c
	ld hl, MenuFadeBaseColors
	call CopyAndUploadPaletteColors
	ld a, MENU_ACTIVE
	ldh [hObjState], a
	call TickSoundDriver
	ld a, $03
	ld [wMenuPaletteHandler.loadGroupCount + 1], a
	xor a, a
	ld [wSoundInMainLoop], a
	ret

; State MENU_ACTIVE. Waits until palette fades finish, moves the menu cursor on Up/Down
; (playing SFX $0c), runs the active menu cancel callback on B/Select, then draws
; the cursor/items and checks A/Start.
UpdateActiveMenu:
	ld a, [wPaletteFadeActive]
	or a, a
	ret nz
	ld a, [wJoypadPressed]
	and a, LOW(~(PAD_RIGHT | PAD_LEFT))
	jr z, DrawAndHandleMenuSelect
	ld b, a
	ld a, [wPlayerXHi] ; menu item count
	or a, a
	jr z, .checkCancel
	ld c, a
	bit B_PAD_UP, b
	jr z, .checkDown
	ld a, [wPlayerX] ; selected menu item index
	or a, a
	jr z, .checkDown
	dec a
	jr .moved

.checkDown:
	bit B_PAD_DOWN, b
	jr z, .checkCancel
	dec c
	ld a, [wPlayerX]
	cp a, c
	jr z, .checkCancel
	inc a
	jr .moved

.checkCancel:
	ld a, b
	and a, PAD_B | PAD_SELECT
	jr z, DrawAndHandleMenuSelect
	ld hl, DrawAndHandleMenuSelect
	push hl
	ld a, [wPlayerY]
	ld l, a
	ld a, [wPlayerYHi]
	ld h, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl

.moved:
	ld [wPlayerX], a
	ld a, $0c
	rst RstPlaySound

; Draw the animated cursor sprite (MenuCursorAnim) at the selected menu item and call each
; item's draw callback when the item count is nonzero; on A/Start, jump to the
; selected item's callback.
DrawAndHandleMenuSelect:
	ld a, [wPlayerX]
	ld b, a
	add a, a
	add a, b
	add a, a
	add a, $02
	ld c, a
	ld a, [wPlayerY]
	add a, c
	ld l, a
	ld a, [wPlayerYHi]
	adc a, $00
	ld h, a
	ld a, [hl+]
	ldh [hObjX], a
	ld a, [hl+]
	ldh [hObjY], a
	ld a, [wPlayerXHi]
	or a, a
	jr z, .checkConfirm
	push hl
	ld a, $0f
	ldh [hObjAttr], a
	ld a, LOW(SpriteAnimList39 + 11 * 3)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList39 + 11 * 3)
	ldh [hObjAnimHi], a
	ldh a, [hObjVar2]
	inc a
	ldh [hObjVar2], a
	swap a
	and a, $01
	ldh [hObjFrame], a
	call QueueScreenFrame
	call CallMenuItemDrawCallbacks
	pop hl
.checkConfirm:
	ld a, [wJoypadPressed]
	and a, PAD_A | PAD_START
	ret z
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl

; Walk the $ff-terminated array of 6-byte menu item records at [wPlayerY:wPlayerYHi]+2
; (x, y, select_fn, draw_fn) and invoke each draw_fn with B = x, C = y.
CallMenuItemDrawCallbacks:
	ld a, [wPlayerY]
	ld l, a
	ld a, [wPlayerYHi]
	ld h, a
	inc hl
	inc hl
.nextItem:
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	inc hl
	inc hl
	ld a, [hl+]
	push hl
	ld h, [hl]
	ld l, a
	rst CallHl
	pop hl
	inc hl
	ld a, [hl]
	inc a
	jr nz, .nextItem
	ret

; Tear down the menu screen: clear OAM, fade out the raster image, remove wMenuPaletteHandler from
; wVBlankCalls, clear screen/palettes, enable Timer interrupt (IE_TIMER), and return
; with A = 0.
ExitMenuScreen:
	call WaitVBlank
	call ClearOamAndUpload
	ld a, $04
	ld [wMenuPaletteHandler.loadGroupCount + 1], a
	ld a, $01
	call FadeOutRasterImage
	ld hl, wMenuPaletteHandler
	call RemoveVBlankCall
	call WaitVBlank
	call ClearScreenAndPalettes
	di
	ld hl, rIE
	set 2, [hl]
	xor a, a
	ldh [rIF], a
	ei
	ret

; Main-menu "Start Game" callback. Exits the menu (A = 0), stores level 0 in wLevel,
; clears WRAM banks 1..7, and transitions to wGameState = GAME_NEW_GAME.
StartNewGame:
	call ExitMenuScreen
	ld [wLevel], a
.startLevel:
	call ClearWramBanks
	xor a, a
	ld [wStateRunning], a
	ld a, GAME_NEW_GAME
	ld [wGameState], a
	ret

; Fade menu colors 29..30 to MenuFadeDarkColors and schedule menu state MENU_OPEN_MAIN.
FadeToMainMenu:
	ld a, MENU_OPEN_MAIN
.fadeToState:
	ldh [hObjState], a
	ld a, $03
	ld bc, $021d ; constant, 2 colors starting at palette index $1d
	ld hl, MenuFadeDarkColors
	jp FadePalettesToColors

; State MENU_OPEN_MAIN. Once fade completes, loads MainMenuData (text indent 7).
InitMainMenuSubmenu:
	ld a, [wPaletteFadeActive]
	or a, a
	ret nz
	ld hl, MainMenuData
	ld a, $07
	jr LoadMenuSubmenu

; Main-menu "Options" callback. Fades to MenuFadeDarkColors and sets state MENU_OPEN_OPTIONS.
FadeToOptionsMenu:
	ld a, $04
	ld bc, $021d ; constant, 2 colors starting at palette index $1d
	ld hl, MenuFadeDarkColors
	call FadePalettesToColors
	ld a, MENU_OPEN_OPTIONS
	ldh [hObjState], a
	ret

; State MENU_OPEN_OPTIONS. Once fade completes, loads OptionsMenuData and draws both option values.
InitOptionsMenu:
	ld a, [wPaletteFadeActive]
	or a, a
	ret nz
	ld hl, OptionsMenuData
	ld a, $07
	call LoadMenuSubmenu
	call DrawDifficultyLabel

; Draw the music volume option string (MenuText_MusicOff, MenuText_MusicLow or MenuText_MusicHigh)
; at VRAM bank 1 tile vMusicVolumeTiles.
DrawMusicVolumeLabel:
	ld a, [wMusicVolume]
	or a, a
	ld hl, MenuText_MusicOff
	jr z, .draw
	ld hl, MenuText_MusicLow
	dec a
	jr z, .draw
	ld hl, MenuText_MusicHigh
.draw:
	ld de, vMusicVolumeTiles
	ld b, $07
	ld a, $01
	ldh [rVBK], a
	jp DrawTextFromScript

; Draw the difficulty option string (MenuText_DiffEasy when wDifficulty=0, else MenuText_DiffHard)
; at VRAM bank 1 tile vDifficultyTiles.
DrawDifficultyLabel:
	ld a, [wDifficulty]
	or a, a
	ld hl, MenuText_DiffEasy
	jr z, .draw
	ld hl, MenuText_DiffHard
.draw:
	ld de, vDifficultyTiles
	ld b, $07
	ld a, $01
	ldh [rVBK], a
	jp DrawTextFromScript

; Load submenu descriptor at HL with the text indented by A pixels: clears 2032 bytes at vMenuTextTiles
; (VRAM bank 1), renders the script and bank-1 tilemap attributes, saves the
; cancel/items pointer in wPlayerY:wPlayerYHi, fades colors 29..30 up to
; MenuFadeBrightColors, and sets hObjState = MENU_ACTIVE.
LoadMenuSubmenu:
	ldh [hMenuIndent], a
	ld a, [hl+]
	ld [wPlayerXHi], a ; menu item count
	xor a, a
	ld [wPlayerX], a ; selected menu item index
	ld a, [hl+]
	ld [wMapRowWidthTiles], a
	swap a
	ld e, a
	and a, $f0
	ld [wTextRowStride], a
	ld a, e
	and a, $0f
	ld [wTextRowStrideHi], a
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld e, a
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	push hl
	push bc
	push de
	ld h, [hl]
	ld l, a
	push hl
	ld a, $01
	ldh [rVBK], a
	ld hl, vMenuTextTiles
	ld b, $7f
.clearVram:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .clearVram
	xor a, a
	REPT 16
		ld [hl+], a
	ENDR
	dec b
	jr nz, .clearVram
	pop hl
	ld de, vMenuTextTiles
	ldh a, [hMenuIndent]
	ld b, a
	call DrawTextFromScript
	pop hl
	pop de
	ld c, $81
	call FillBgMapTilesBank1
	pop hl
	inc hl
	ld a, l
	ld [wPlayerY], a
	ld a, h
	ld [wPlayerYHi], a
	ld a, $04
	ld bc, $021d ; constant, 2 colors starting at palette index $1d
	ld hl, MenuFadeBrightColors
	call FadePalettesToColors
	ld a, MENU_ACTIVE
	ldh [hObjState], a
	ret

; Options-menu callback: cycle wMusicVolume (0 -> 1 -> 2 -> 0), redraw the label,
; and stop music (0), set quiet volume 4 and start (1), or set full volume $0f (2).
CycleMusicVolume:
	call DrawMusicVolumeLabel
	ld a, [wMusicVolume]
	inc a
	cp a, $03
	jr nz, .store
	xor a, a
.store:
	ld [wMusicVolume], a
	call DrawMusicVolumeLabel
	ld a, [wMusicVolume]
	or a, a
	jp z, PauseMusic
	dec a
	jr nz, .full
	ld a, $04
	call SetMusicVolume
	jp ResumeMusic

.full:
	ld a, $0f
	jp SetMusicVolume

; Options-menu callback: toggle difficulty flag wDifficulty and redraw its label.
ToggleDifficulty:
	call DrawDifficultyLabel
	ld a, [wDifficulty]
	cpl
	ld [wDifficulty], a
	jp DrawDifficultyLabel

; No-op callback used for menu draw hooks and main-menu cancel.
MenuNoOp:
	ret

; Initial 4-byte menu background header: tilemap destination ($9800) and pointer
; to the MainMenuPicture raster descriptor in bank 00.
MainMenuBgHeader:
	dw vTileMap0
	dw MainMenuPicture

; Main menu descriptor: item count (3), width ($0c), tile count ($0054), tilemap
; dest ($9947), pointer to MenuText_MainMenu in bank 3c, cancel callback, then 6-byte item
; records (x, y, select_fn, draw_fn) terminated by $ff.
MainMenuData:
	db $03, $0c
	dw $0054 ; constant, tile count (12 x 7)
	dw $9947 ; VRAM tilemap destination
	dw MenuText_MainMenu
	dw MenuNoOp
	db $36, $58
	dw StartNewGame, MenuNoOp
	db $36, $68
	dw FadeToOptionsMenu, MenuNoOp
	db $36, $78
	dw FadeToPasswordMenu, MenuNoOp
	db $ff

; Options menu descriptor (same layout as MainMenuData, text MenuText_Options).
OptionsMenuData:
	db $03, $0c
	dw $0054 ; constant, tile count (12 x 7)
	dw $9947 ; VRAM tilemap destination
	dw MenuText_Options
	dw FadeToMainMenu
	db $36, $58
	dw CycleMusicVolume, MenuNoOp
	db $36, $68
	dw ToggleDifficulty, MenuNoOp
	db $36, $78
	dw FadeToMainMenu, MenuNoOp
	db $ff

; Password entry screen header (8 bytes only; UpdatePasswordMenu replaces the
; generic menu loop). MenuText_PasswordKeyboard lists the 20 selectable consonants.
PasswordMenuData:
	db $03, $0c
	dw $0054 ; constant, tile count (12 x 7)
	dw $9947 ; VRAM tilemap destination
	dw MenuText_PasswordKeyboard

; Wrong-password message descriptor (count = 0; dummy item at +2 returns to
; password entry on A/Start). Its text is MenuText_IncorrectPassword.
WrongPasswordMenuData:
	db $00, $0c
	dw $0054 ; constant, tile count (12 x 7)
	dw $9947 ; VRAM tilemap destination
	dw MenuText_IncorrectPassword
	dw FadeToPasswordMenu
	db $00, $00
	dw FadeToPasswordMenu, MenuNoOp
	db $ff

; Two dark BGR555 colors, shared with MenuFadeBaseColors, for fading
; menu palette colors 29..30 out.
MenuFadeDarkColors:
	from_rom 01:7c53
	dw ? ; constant, dark BGR555 color

; Base BGR555 menu text/cursor color, followed immediately by
; MenuFadeBrightColors.
MenuFadeBaseColors:
	from_rom 01:7c55
	dw ? ; constant, dark BGR555 color

; Target BGR555 colors for fading menu palette colors 29..30 in.
MenuFadeBrightColors:
	from_rom 01:7c57
	dw ? ; constant, mid-gray BGR555 color
	dw ? ; constant, white BGR555 color

; VBlank routine of the main menu, copied to wCellTypes by InitMainMenu. It uploads the background palettes in place of
; wRasterStatHandler, from whose operands it takes the banks, LCDC and SCY. The stack points to the colors of the picture,
; or to their faded copy while wRasterFadeDirection is not 0. After four palettes come as many more as the operand of
; .loadGroupCount says: 4, or 3 while palette 7 holds the fading text colors.
MenuPaletteIrqTemplate:
LOAD UNION "wram0 cells", WRAM0[$c400]
wMenuPaletteHandler:
	push af
	push bc
	push de
	push hl
	ldh a, [hRomBank]
	ld e, a
	ldh a, [rWBK]
	ld d, a
	push de
	ld [.restoreSp + 1], sp
.loadSource:
	ld sp, 0 ; constant, patched with the address of the colors
	ld a, [wRasterStatHandler.loadRomBank + 1]
	ld [rROMB0 + $100], a
	ld a, [wRasterFadeDirection]
	or a, a
	jr z, .setWramBank
.loadFaded:
	ld sp, 0 ; constant, patched with the address of the faded colors
.setWramBank:
	ld a, [wRasterStatHandler.loadWramBank + 1]
	ldh [rWBK], a
	ld a, $80
	ldh [rBGPI], a
	ld bc, (4 << 8) | 2 ; constant, four palettes, then as many again
.nextGroup:
	ld a, STAT_BUSY
	ld hl, rSTAT
.waitHBlank:
	and a, [hl]
	jr nz, .waitHBlank
	ld l, LOW(rBGPD)
.nextPalette:
	REPT 4
		pop de
		ld [hl], e
		ld [hl], d
	ENDR
	dec b
	jr nz, .nextPalette
.loadGroupCount:
	ld b, $04
	dec c
	jr nz, .nextGroup
	ld a, [wRasterStatHandler.loadLcdc + 1]
	ldh [rLCDC], a
	ld a, [wRasterStatHandler.loadScy + 1]
	ldh [rSCY], a
.restoreSp:
	ld sp, 0 ; constant, patched with the saved stack pointer
	pop de
	ld a, e
	ldh [hRomBank], a
	ld [rROMB0 + $100], a
	ld a, d
	ldh [rWBK], a
	pop hl
	pop de
	pop bc
	pop af
	reti
ENDL
.end:
