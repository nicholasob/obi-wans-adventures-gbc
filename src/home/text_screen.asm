; LCD status interrupt handler installed via wStatMidPtr/wStatMidPtrHi. Waits for HBlank,
; sets rLCDC to $f9, copies 12 colors from wPalettes + 53 * 2 to rBGPD starting at color 4,
; sets scroll to ($28, hStatMidScy), then chains wStatHandler to wStatNextPtr/wStatNextPtrHi at LYC
; hStatNextLyc or falls through to StatHandlerEndFrame when hStatNextLyc is 0.
StatHandlerMid:
	push af
	push bc
	push hl
	ld [wStatSavedSp], sp
	ld hl, rSTAT
	ld a, $88
	ldh [rBGPI], a
	ld bc, (LOW(rBGPD) << 8) | LOW(rLCDC) ; constant, rBGPD high / rLCDC low
	ld sp, wPalettes + 53 * 2
	ld a, STAT_BUSY
.waitHBlank:
	and a, [hl]
	jr nz, .waitHBlank
	ld a, $f9
	ldh [c], a
	ld l, b
	REPT 12
		pop bc
		ld [hl], c
		ld [hl], b
	ENDR
	ld a, $28
	ldh [rSCX], a
	ldh a, [hStatMidScy]
	ldh [rSCY], a
	ld hl, wStatSavedSp
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld sp, hl
	ldh a, [hStatNextLyc]
	or a, a
	jr z, StatHandlerEndFrame
	ldh [rLYC], a
	ld hl, wRasterPaletteHandler.enter + 2
	ld a, [wStatNextPtrHi]
	ld [hl-], a
	ld a, [wStatNextPtr]
	ld [hl-], a
	pop hl
	pop bc
	pop af
	reti

; LCD status interrupt handler installed via wStatNextPtr by bank 03. Maps bank 03, waits
; for HBlank, sets rLCDC to $f9 and scroll to ($20, hStatLowerScy), copies 16 colors
; from DialogPortraitPalettes to rBGPD starting at color 0, restores bank and SP, and
; falls through to StatHandlerEndFrame.
StatHandlerLower:
	push af
	push bc
	push hl
	ld [wStatSavedSp], sp
	ld a, BANK("bank03")
	ld [rROMB0 + $100], a
	ld hl, rSTAT
	ld a, $80
	ldh [rBGPI], a
	ld bc, (LOW(rBGPD) << 8) | LOW(rLCDC) ; constant, rBGPD high / rLCDC low
	ld sp, DialogPortraitPalettes
	ld a, STAT_BUSY
.waitHBlank:
	and a, [hl]
	jr nz, .waitHBlank
	ld a, $f9
	ldh [c], a
	ld a, $20
	ldh [rSCX], a
	ldh a, [hStatLowerScy]
	ldh [rSCY], a
	ld l, b
	REPT 16
		pop bc
		ld [hl], c
		ld [hl], b
	ENDR
	ldh a, [hRomBank]
	ld [rROMB0 + $100], a
	ld hl, wStatSavedSp
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld sp, hl

; End-of-frame tail for StatHandlerMid and StatHandlerLower. Restores LYC to
; hRasterSpanStartLine and points the jump at wRasterPaletteHandler back to RunRasterPaletteHandler.
StatHandlerEndFrame:
	ldh a, [hRasterSpanStartLine]
	ldh [rLYC], a
	ld a, LOW(RunRasterPaletteHandler)
	ld [wRasterPaletteHandler.enter + 1], a
	ld a, HIGH(RunRasterPaletteHandler)
	ld [wRasterPaletteHandler.enter + 2], a
	pop hl
	pop bc
	pop af
	reti

; Call DrawHudStrip (unpack HUD tiles to vHudOverlayTiles and map to vHudOverlayMap), then leave
; bank 01 mapped.
LoadHudOverlayBank3f:
	ld a, BANK(DrawHudStrip)
	set_rom_bank
	call DrawHudStrip
	ld a, BANK("bank01")
	set_rom_bank
	ret

; Map bank 3c, store it in wTextScriptBank, run the text/menu script renderer
; RenderTextScript starting at HL, and restore hRomBank.
DrawTextFromScript:
	ldh a, [hRomBank]
	push af
	ld a, BANK(RenderTextScript)
	set_rom_bank
	ld a, BANK(RenderTextScript)
	ld [wTextScriptBank], a
	call RenderTextScript
	pop af
	set_rom_bank
	ret

; Call ShowCutsceneScript (display text screen described by DE).
ShowTextScreen:
	ld hl, ShowCutsceneScript
	jr ShowLevelOutroScreen.callBank3c

; Call ShowLevelIntro (load palette and show text screen for wLevel).
ShowLevelIntroScreen:
	ld hl, ShowLevelIntro
	jr ShowLevelOutroScreen.callBank3c

; Call ShowLevelOutro (load alternate palette and show text screen for wLevel).
ShowLevelOutroScreen:
	ld hl, ShowLevelOutro
.callBank3c:
	ldh a, [hRomBank]
	push af
	ld a, BANK(ShowLevelOutro)
	set_rom_bank
	rst CallHl
	pop af
	set_rom_bank
	ret

; Read byte [HL] from the bank in wTextScriptBank, restore bank 3c, and return it in A.
ReadTextScriptByte:
	ld a, [wTextScriptBank]
	set_rom_bank
	ld a, [hl]
	push af
	ld a, BANK("bank3c")
	set_rom_bank
	pop af
	ret
