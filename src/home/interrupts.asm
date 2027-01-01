; Three VBlank configurations indexed by the display mode.
DisplayInterruptInstallers:
	dw InstallPaletteAndScrollVBlank
	dw InstallScrollVBlank
	dw InstallObjectPalettesAndLcdcVBlank

; Enable VBlank, LCD STAT and timer interrupts, reset their RAM handlers and install the VBlank callbacks for the selected display mode.
InstallDisplayInterrupts:
	di
	ld a, $07
	ldh [rIE], a
	ld a, $ff
	ldh [rLYC], a
	xor a, a
	ldh [rIF], a
	ei
	call ResetInterruptHandlers
	ld a, [wDisplayInterruptMode]
	add a, a
	add a, LOW(DisplayInterruptInstallers)
	ld l, a
	ld h, HIGH(DisplayInterruptInstallers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl

; Install the VBlank scroll and LCD control callback.
InstallScrollVBlank:
	ld hl, ApplyScrollAndLcdc
	jp AppendVBlankCall

; Install the palette upload callback followed by the scroll and LCD control callback.
InstallPaletteAndScrollVBlank:
	ld hl, UploadBufferedPalettes
	call AppendVBlankCall
	ld hl, ApplyScrollAndLcdc
	call AppendVBlankCall
	ret

; Install the partial object palette upload callback followed by the LCD control callback.
InstallObjectPalettesAndLcdcVBlank:
	ld hl, UploadBufferedObjectPalettes
	call AppendVBlankCall
	ld hl, ApplyBufferedLcdc
	jp AppendVBlankCall

; VBlank callback. Upload colors 1 to 3 of object palettes 1 to 4 from wPalettes + 32 * 2. The last byte is
; written twice more into the transparent color 0 of the next palette.
UploadBufferedObjectPalettes:
	push af
	push bc
	push hl
	ld hl, wPalettes + 32 * 2
	ld c, LOW(rOBPD)
	ld a, $8a
	ldh [rOBPI], a
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	ldh [c], a
	ldh [c], a
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	ldh [c], a
	ldh [c], a
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	ldh [c], a
	ldh [c], a
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	pop hl
	pop bc
	pop af
	ret

; VBlank callback. Write the shadow LCD control byte to LCDC.
ApplyBufferedLcdc:
	push af
	ld a, [wLcdc]
	ldh [rLCDC], a
	pop af
	ret

; VBlank callback. Apply buffered LCD control and scroll and, if enabled here, tick the sound driver.
ApplyScrollAndLcdc:
	push af
	push hl
	ld a, [wLcdc]
	ldh [rLCDC], a
	ldh a, [hShownScrollX]
	ldh [rSCX], a
	ldh a, [hShownScrollY]
	ldh [rSCY], a
	ld a, [wSoundInMainLoop]
	or a, a
	jr nz, .restoreRegisters
	ei
	push bc
	push de
	call TickSoundDriver
	pop de
	pop bc
.waitAccessible:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAccessible
.restoreRegisters:
	pop hl
	pop af
	ret

; Unreferenced. Apply the next five-byte LCD register row and advance the low byte of its pointer.
ApplyNextLcdRegisterRow:
	push af
	push hl
	ldh a, [hLcdRegisterRowLo]
	ld l, a
	ldh a, [hLcdRegisterRowHi]
	ld h, a

.waitAccessible:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAccessible
	ld a, [hl+]
	ldh [rSCX], a
	ld a, [hl+]
	ldh [rSCY], a
	ld a, [hl+]
	ldh [rLCDC], a
	ld a, [hl+]
	ldh [rWX], a
	ld a, [hl+]
	ldh [rLYC], a
	ld a, l
	ldh [hLcdRegisterRowLo], a
	pop hl
	pop af
	ret

; Disable the line match and copy the raster palette interrupt stub to wStatHandler.
InstallRasterPaletteHandler:
	ld a, $ff
	ld [wRasterLyc], a
	ldh [rLYC], a
	ld hl, RasterPaletteHandlerTemplate
	ld de, wStatHandler
	ld b, RunRasterPaletteHandler - RasterPaletteHandlerTemplate
.copyByte:
	ld a, [hl+]
	ld [de], a
	inc e
	dec b
	jr nz, .copyByte
	ret

; Initialize the live palette pointer, bank, starting scanline and line count from the prepared raster settings.
PrimeRasterPaletteHandler:
	ld a, [wRasterSpanSourceLo]
	ldh [hRasterSpanSource], a
	ld [wRasterPaletteHandler.source], a
	ld a, [wRasterSpanSourceHi]
	ldh [hRasterSpanSourceHi], a
	ld [wRasterPaletteHandler.source + 1], a
	ld a, [wRasterSpanSourceBank]
	ld [wRasterPaletteHandler.loadSourceBank + 1], a
	ld a, [wRasterSpanLineCount]
	ldh [hRasterSpanLineCount], a
	ld a, [wRasterSpanStartLine]
	ldh [hRasterSpanStartLine], a
	ldh [rLYC], a
	ret

; Copied into wStatHandler. The first interrupt jumps into ROM to patch this stub, then HBlank interrupts upload three object colors per line.
RasterPaletteHandlerTemplate:
LOAD UNION "wram0", WRAM0[$c000]
; RunRasterPaletteHandler turns the jump into push af, push hl and the opcode of ld hl, whose operand is .source.
wRasterPaletteHandler:
.enter:
	jp RunRasterPaletteHandler
.source:
	dw 0 ; current entry of the list of color indices
	ld l, [hl]
.loadPage:
	ld h, HIGH(PlayerRasterColors) / 2 ; add hl, hl doubles it. VehicleRasterColors0 lies at the same address.
	add hl, hl
.loadColorBank:
	ld a, BANK(PlayerRasterColors) ; the vehicle has its own colors in another bank
	ld [rROMB0 + $100], a
	ld a, $82
	ldh [rOBPI], a
	REPT 6
		ld a, [hl+]
		ldh [rOBPD], a
	ENDR
.loadSourceBank:
	ld a, BANK(RasterPaletteHandlerTemplate)
	ld [rROMB0 + $100], a
	ld hl, .source
	inc [hl]
	jr nz, .countScanline
	inc l
	inc [hl]

.countScanline:
	ld hl, hRasterLinesRemaining
	dec [hl]
	pop hl
	pop af
	reti
ENDL

; Turn the stub at wStatHandler into the per-line palette upload and wait until it has run for the last line of the span.
; In the second frame of each pair (hVBlankCount is not 0) take over the newly prepared span, otherwise rewind this one.
; One more upload preloads the first colors for the next frame. Then the stub jumps to the handler at wStatMidPtr.
RunRasterPaletteHandler:
	push af
	push hl
	ld a, [wRasterPaletteHandler.loadSourceBank + 1]
	ld [rROMB0 + $100], a
	ld hl, wStatHandler
	ld a, $f5
	ld [hl+], a
	ld a, $e5
	ld [hl+], a
	ld [hl], $21
	ldh a, [hRasterSpanLineCount]
	ldh [hRasterLinesRemaining], a
	ei
	nop
	di
	ld a, $08
	ldh [rSTAT], a
	xor a, a
	ldh [rIF], a
.waitLastLine:
	ei
	halt
	nop
	di
	ldh a, [hRasterLinesRemaining]
	or a, a
	jr nz, .waitLastLine
	ldh a, [hVBlankCount]
	or a, a
	jr nz, .reloadSpan
	ldh a, [hRasterSpanSource]
	ld [wRasterPaletteHandler.source], a
	ldh a, [hRasterSpanSourceHi]
	ld [wRasterPaletteHandler.source + 1], a
	jr .waitPreload

.reloadSpan:
	ld a, [wRasterSpanSourceLo]
	ldh [hRasterSpanSource], a
	ld [wRasterPaletteHandler.source], a
	ld a, [wRasterSpanSourceHi]
	ldh [hRasterSpanSourceHi], a
	ld [wRasterPaletteHandler.source + 1], a
	ld a, [wRasterSpanSourceBank]
	ld [wRasterPaletteHandler.loadSourceBank + 1], a
	ld [rROMB0 + $100], a
	ld a, [wRasterSpanStartLine]
	ldh [hRasterSpanStartLine], a
	ldh [rLYC], a
	ld a, [wRasterSpanLineCount]
	ldh [hRasterSpanLineCount], a
.waitPreload:
	ei
	halt
	nop
	di
	ldh a, [hRasterLinesRemaining]
	or a, a
	jr z, .waitPreload
	ld a, $40
	ldh [rSTAT], a
	xor a, a
	ldh [rIF], a
	ldh a, [hStatMidLyc]
	ldh [rLYC], a
	ld a, [wStatMidPtrHi]
	ld [hl-], a
	ld a, [wStatMidPtr]
	ld [hl-], a
	ld [hl], $c3
	ldh a, [hRomBank]
	ld [rROMB0 + $100], a
	pop hl
.waitAccessible:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAccessible
	pop af
	reti

; Select a raster palette stream from a bank 3 far pointer and clip its scanline start and length to the visible span.
PrepareRasterPaletteSpan:
	ldh a, [hRomBank]
	push af
	ld a, BANK(SpriteAnimTable)
	set_rom_bank
	ld a, [hObjAnim]
	ld l, a
	ld a, [hObjAnimHi]
	ld h, a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, b
	ld [wRasterSpanSourceBank], a
	set_rom_bank
	ld a, [hObjFrame]
	add a, a
	ld c, a
	ld b, $00
	rl b
	add hl, bc
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, [hObjZ]
	ld c, a
	ldh a, [hCameraY]
	ld b, a
	ld a, [hObjYFrac]
	add a, a
	ld a, [hObjY]
	adc a, $00
	sub a, b
	sub a, c
	ld c, a
	ld b, $00
	dec hl
	ld a, [hl-]
	add a, c
	jr c, .storeStart
	cpl
	ld b, a
	inc b
	xor a, a
.storeStart:
	ld [wRasterSpanStartLine], a
	ld c, a
	ld a, [hl-]
	sub a, b
	dec a
	ld b, a
	cpl
	inc a
	add a, l
	ld [wRasterSpanSourceLo], a
	ld a, h
	adc a, $ff
	ld [wRasterSpanSourceHi], a
	ld a, b
	add a, c
	sub a, $7e
	ld a, b
	jr c, .storeLength
	ld a, $7d
	sub a, c
.storeLength:
	ld [wRasterSpanLineCount], a
	pop af
	set_rom_bank
	ret

; Unreferenced. Append the palette upload callback to the VBlank list.
InstallPaletteUploadVBlank:
	ld hl, UploadBufferedPalettes
	jp AppendVBlankCall

; VBlank callback. Upload the eight background palettes and colors 1 to 3 of object palettes 1 to 7.
UploadBufferedPalettes:
	push af
	push bc
	push hl
	ld c, LOW(rBGPI)
	ld hl, wPalettes
	ld a, $80
	ldh [c], a
	inc c
	REPT 64
		ld a, [hl+]
		ldh [c], a
	ENDR
	ld c, LOW(rOBPI)
	ld a, $8a
	ldh [c], a
	inc c
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	ldh [c], a
	ldh [c], a
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	ldh [c], a
	ldh [c], a
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	ldh [c], a
	ldh [c], a
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	ldh [c], a
	ldh [c], a
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	ldh [c], a
	ldh [c], a
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	ldh [c], a
	ldh [c], a
	REPT 6
		ld a, [hl+]
		ldh [c], a
	ENDR
	pop hl
	pop bc
	pop af
	ret

; Three groups of four packed BGR555 colors. Unreferenced, use unknown.
PackedColorGroups:
	from_rom 00:15f9
	dw ?*4 ; constant, packed colors
	dw ?*4 ; constant, packed colors
	dw ?*4 ; constant, packed colors

; Install empty VBlank and STAT handlers in RAM and reset the VBlank counter.
ResetInterruptHandlers:
	di
	ld a, $c9
	ld [wVBlankCalls], a
	ld a, $d9
	ld [wStatHandler], a
	xor a, a
	ldh [hVBlankCount], a
	ei
	ret

; Append an unconditional call to HL to the VBlank callback list.
AppendVBlankCall:
	ld b, $cd
	jr AppendVBlankInstruction

; Unreferenced. Append a call to HL that runs when Z is set.
AppendVBlankCallZ:
	ld b, $cc
	jr AppendVBlankInstruction

; Unreferenced. Append a call to HL that runs when Z is clear.
AppendVBlankCallNz:
	ld b, $c4

; Append a three-byte call instruction with opcode B and target HL to wVBlankCalls, followed by RET.
AppendVBlankInstruction:
	ld de, wVBlankCalls
.seekEnd:
	ld a, [de]
	cp a, $c9
	jr z, .append
	inc de
	inc de
	inc de
	jr .seekEnd

.append:
	di
	ld a, b
	ld [de], a
	inc de
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	inc de
	ld a, $c9
	ld [de], a
	ei
	ret

; Find the VBlank callback whose target is HL and remove it by sliding the remaining instructions back over it.
RemoveVBlankCall:
	ld de, wVBlankCalls + 1
	ld bc, $feff ; constant, initial removal counters
.seekTarget:
	inc c
	ld a, [de]
	inc de
	cp a, l
	ld a, [de]
	inc de
	inc de
	jr nz, .seekTarget
	cp a, h
	jr nz, .seekTarget
	dec de
	ld h, d
	ld l, e
	dec de
	dec de
	dec de
	di
.shiftInstruction:
	ld a, [hl+]
	ld [de], a
	cp a, $c9
	jr z, .finish
	inc de
	ld a, [hl+]
	ld [de], a
	inc de
	ld a, [hl+]
	ld [de], a
	inc de
	inc c
	jr .shiftInstruction

.finish:
	ei
	ret
