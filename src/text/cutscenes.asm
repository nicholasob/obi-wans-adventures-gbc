; Intro cutscene script pointers indexed by wLevel (0..8).
LevelIntroScripts:
	dw Level1IntroScript
	dw Level2IntroScript
	dw Level3IntroScript
	dw Level4IntroScript
	dw Level5IntroScript
	dw Level6IntroScript
	dw Level7IntroScript
	dw Level8IntroScript
	dw Level9IntroScript

; Outro cutscene script pointers indexed by wLevel (0..8).
LevelOutroScripts:
	dw NullCutsceneScript
	dw Level2OutroScript
	dw NullCutsceneScript
	dw Level4OutroScript
	dw Level5OutroScript
	dw NullCutsceneScript
	dw NullCutsceneScript
	dw Level8OutroScript
	dw NullCutsceneScript

; Shared 1-byte empty cutscene script (CMD_END) for levels without an outro.
NullCutsceneScript:
	db CMD_END

; Cutscene script command jump table indexed by even opcode bytes $00..$10.
CutsceneCmdTable:
	dw CutsceneCmdShowPic            ; $00
	dw CutsceneCmdSetBox             ; $02
	dw CutsceneCmdShowText           ; $04
	dw CutsceneCmdWaitButton         ; $06
	dw CutsceneCmdWaitFrames         ; $08
	dw CutsceneCmdWaitOrButton       ; $0a
	dw ShowCutsceneScript.clearScreen ; $0c
	dw CutsceneCmdEnd                ; $0e
	dw CutsceneCmdRet                ; $10

; Cutscene opcode $00: close any open picture, load and fade in a picture at (x, y)
; from two far pointers, and wait for the fade or a button press.
CutsceneCmdShowPic:
	call CloseCutscenePic
	call ReadTileMapPos
	push hl
	call LoadRasterImage
	call BuildFadedRasterPalettes
	ld a, $01
	ld [wSoundInMainLoop], a
	ldh [hPictureShown], a ; nonzero while a cutscene picture is active
	ld a, $02
	call StartRasterFadeIn
	call EnableStatInterrupt
.waitFade:
	call WaitVBlank
	call ReadJoypad
	ld a, [wJoypadPressed]
	and a, PAD_BUTTONS
	call nz, FinishRasterFade
	call StepRasterFade
	ld a, [wRasterFadeDirection]
	or a, a
	jr nz, .waitFade
	pop hl
	ld de, $0006
	add hl, de
	ld d, h
	ld e, l
	jp ShowCutsceneScript.loop

; Look up and display the outro cutscene script for the current level (wLevel).
ShowLevelOutro:
	ld a, [wLevel]
	add a, a
	add a, LOW(LevelOutroScripts)
	ld l, a
	ld h, HIGH(LevelOutroScripts)
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	jr ShowLevelIntro.run

; Look up and display the intro cutscene script for the current level (wLevel).
ShowLevelIntro:
	ld a, [wLevel]
	add a, a
	add a, LOW(LevelIntroScripts)
	ld l, a
	ld h, HIGH(LevelIntroScripts)
	ld a, [hl+]
	ld d, [hl]
	ld e, a
.run:
	push de
	call SetPalettesBlack
	pop de

; Initialize the screen and run the cutscene command script at DE.
ShowCutsceneScript:
	push de
	call ResetObjects
	xor a, a
	ld [wPlayerList], a
	call InitRasterStatHandler
	ld a, $c7
	call BuildFadeTable
	pop de
	ld hl, wLcdc
	set 4, [hl]
	xor a, a
	ldh [hPictureShown], a ; picture active flag
	xor a, a
	ldh [hTextShown], a ; text overlay active flag
	ldh [hNextTextTile], a ; next free text tile index
	ldh [hTextBankWrapped], a ; current text tile VRAM bank overflow flag (0 or 1)
	inc a
	ld [wFadePaletteBuffer], a
.clearScreen:
	call CloseTextOverlay
	call CloseCutscenePic
	push de
	ld hl, vTileMap0
	ld de, $0020
	ld b, $12
.clearMapRow:
	xor a, a
	ldh [rVBK], a
.waitStatMap0:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitStatMap0
.waitHBlankMap0:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlankMap0
	ld a, $80
	REPT 19
		ld [hl+], a
	ENDR
	ld [hl], a
	ld a, $01
	ldh [rVBK], a
.waitStatMap1:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitStatMap1
.waitHBlankMap1:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlankMap1
	ld a, $07
	REPT 19
		ld [hl-], a
	ENDR
	ld [hl], a
	add hl, de
	dec b
	jr nz, .clearMapRow
	xor a, a
	ldh [rVBK], a
	ld hl, vSignedTileDataLow
.waitBlankTile:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitBlankTile
	xor a, a
	REPT 16
		ld [hl+], a
	ENDR
	pop de
.loop:
	ld a, [de]
	inc de
	add a, LOW(CutsceneCmdTable)
	ld l, a
	ld h, HIGH(CutsceneCmdTable)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl

; Cutscene opcode $10: return immediately without fading out.
CutsceneCmdRet:
	ret

; Cutscene opcode $02: allocate and map a text box region (x, y, width, height).
CutsceneCmdSetBox:
	call SetupTextBox
	jr ShowCutsceneScript.loop

; Read (x, y, width, height) from DE, save text-box metrics, and fill tilemap entries
; starting at the next free tile index in hNextTextTile (wrapping from VRAM bank 1 to bank 0 via hTextBankWrapped).
SetupTextBox:
	call CloseTextOverlay
	call ReadTileMapPos
	ld a, [hl+]
	ld [wMapRowWidthTiles], a ; box width in tiles
	ld e, a
	swap a
	rrca
	ld [wTextBoxWidthPx], a ; box width in pixels (width * 8)
	rlca
	and a, $f0
	ld [wTextRowStride], a ; VRAM byte stride per text row low (width * 16)
	ld a, e
	swap a
	and a, $0f
	ld [wTextRowStrideHi], a ; VRAM byte stride per text row high
	ld a, [hl+]
	push hl
	push bc
	ld h, a
	call MultiplyHByE
	ld e, l
	ld d, h
	pop hl
	ldh a, [hNextTextTile]
	ld c, a
	add a, e
	ldh [hNextTextTile], a
	jr nc, .noBankWrap
	ld a, $01
	ldh [hTextBankWrapped], a
	push de
	xor a, a
	sub a, c
	ld e, a
	call FillBgMapTilesBank1
	ld c, $00
	ldh a, [hNextTextTile]
	ld d, c
	ld e, a
	call FillBgMapTiles
	pop bc
	pop de
	ret

.noBankWrap:
	push de
	ldh a, [hTextBankWrapped]
	or a, a
	jr z, .useBank1
	call FillBgMapTilesFromImageWidth
	pop bc
	pop de
	ret

.useBank1:
	call FillBgMapTilesBank1
	pop bc
	pop de
	ret

; Cutscene opcode $04: set up a text box, clear its VRAM tiles, render the inline text script,
; and fade in TextBoxPalette.
CutsceneCmdShowText:
	call SetupTextBox
	ldh a, [hTextBankWrapped]
	xor a, $01
	ldh [rVBK], a
	push de
	ld hl, vUnsignedTileData
	srl c
	srl c
	ld b, c
.clearGroup:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .clearGroup
.waitHBlankClear:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlankClear
	xor a, a
	REPT 64
		ld [hl+], a
	ENDR
	dec b
	jr nz, .clearGroup
	ldh a, [hTextBankWrapped]
	or a, a
	jr z, .render
	ldh [rVBK], a
	ld hl, vUnsignedTileData
	ld b, $40
.clearOverflow:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .clearOverflow
.waitHBlankOverflow:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlankOverflow
	xor a, a
	REPT 64
		ld [hl+], a
	ENDR
	dec b
	jr nz, .clearOverflow
.render:
	pop hl
	ld a, BANK(RenderTextScript)
	ld [wTextScriptBank], a
	ld b, $02
	ld de, vUnsignedTileData
	ld a, $01
	ldh [rVBK], a
	call RenderTextScript
	push hl
	ld a, $01
	ldh [hTextShown], a
	ld bc, $041c ; constant, 4 colors starting at BG palette slot $1c
	ld hl, TextBoxPalette
	call FadePalettesToColors
.waitFade:
	call UpdateObjects
	call WaitVBlank
	call ReadJoypad
	ld a, [wJoypadPressed]
	and a, PAD_BUTTONS
	jr nz, .fadeDone
	ld a, [wPaletteFadeSteps]
	or a, a
	jr nz, .waitFade
.fadeDone:
	call WaitForPaletteFade
	pop de
	jp ShowCutsceneScript.loop

; Cutscene opcode $06: wait until any of A, B, Select, or Start is pressed.
CutsceneCmdWaitButton:
	push de
	call ReadJoypad
.wait:
	call WaitVBlank
	call ReadJoypad
	ld a, [wJoypadPressed]
	and a, PAD_BUTTONS
	jr z, .wait
	pop de
	jp ShowCutsceneScript.loop

; Cutscene opcode $08: wait for (next byte) * 4 VBlanks.
CutsceneCmdWaitFrames:
	ld a, [de]
	inc de
	push de
	ld b, a
.wait:
	call WaitVBlank
	call WaitVBlank
	call WaitVBlank
	call WaitVBlank
	dec b
	jr nz, .wait
	pop de
	jp ShowCutsceneScript.loop

; Cutscene opcode $0a: wait up to (next byte) * 4 VBlanks, stopping early on A/B/Select/Start.
CutsceneCmdWaitOrButton:
	ld a, [de]
	inc de
	push de
	ld d, a
	call ReadJoypad
.wait:
	call WaitVBlank
	call WaitVBlank
	call WaitVBlank
	call WaitVBlank
	call ReadJoypad
	ld a, [wJoypadPressed]
	and a, PAD_BUTTONS
	jr nz, .done
	dec d
	jr nz, .wait
.done:
	pop de
	jp ShowCutsceneScript.loop

; Cutscene opcode $0e: fade out text and picture, restore display state, and return with carry clear.
CutsceneCmdEnd:
	call CloseTextOverlay
	call CloseCutscenePic
	call DisableStatInterrupt
	call ClearScreenAndPalettes
	or a, a
	ret

; Read tilemap coordinates (x, y) from [DE] and return BC = vTileMap0 + y*32 + x, HL = DE + 2.
ReadTileMapPos:
	ld h, d
	ld l, e
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	xor a, a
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
	ret

; Fade out the active text overlay palette (if hTextShown is nonzero) and reset text tile counters.
CloseTextOverlay:
	ldh a, [hTextShown]
	or a, a
	ret z
	push de
	ld a, $01
	ld bc, $041c ; constant, 4 colors starting at BG palette slot $1c
	call FadePalettesToBlack
.waitFade:
	call UpdateObjects
	call WaitVBlank
	call ReadJoypad
	ld a, [wJoypadPressed]
	and a, PAD_BUTTONS
	jr nz, .fadeDone
	ld a, [wPaletteFadeSteps]
	or a, a
	jr nz, .waitFade
.fadeDone:
	call WaitForPaletteFade
	pop de
	xor a, a
	ldh [hTextShown], a
	ldh [hNextTextTile], a
	ldh [hTextBankWrapped], a
	ret

; Fade out and close the active cutscene picture (if hPictureShown is nonzero), restore BG palette 7,
; and return sound updates to VBlank.
CloseCutscenePic:
	ldh a, [hPictureShown]
	or a, a
	ret z
	push de
	ld a, $02
	call StartRasterFadeOut
.waitFade:
	call WaitVBlank
	call ReadJoypad
	ld a, [wJoypadPressed]
	and a, PAD_BUTTONS
	jr nz, .fadeDone
	call StepRasterFade
	ld a, [wRasterFadeDirection]
	or a, a
	jr nz, .waitFade
.fadeDone:
	call DisableStatInterrupt
	call ClearBgPalettes
	ld hl, wFadePaletteBuffer + 28 * 2
	ld a, $b8 ; constant, rBGPI auto-increment offset for BG palette 7 ($80 | $38)
	ld c, LOW(rBGPI)
	ldh [c], a
	inc c
.waitStat:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitStat
	REPT 8
		ld a, [hl+]
		ldh [c], a
	ENDR
	xor a, a
	ld [wSoundInMainLoop], a
	pop de
	ldh [hPictureShown], a
	ret
