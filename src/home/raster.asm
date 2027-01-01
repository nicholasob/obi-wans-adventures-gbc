; Install the 120-byte raster LCD status handler template into wStatHandler,
; disabling the STAT interrupt first and clearing wSkipRasterSoundTick and wFadePaletteBuffer.
InitRasterStatHandler:
	call DisableStatInterrupt
	ld hl, RasterStatHandlerTemplate
	ld de, wStatHandler
	ld bc, RasterStatHandlerTemplate.end - RasterStatHandlerTemplate
.copy:
	ld a, [hl+]
	ld [de], a
	inc de
	dec bc
	ld a, b
	or a, c
	jr nz, .copy
	xor a, a
	ld [wSkipRasterSoundTick], a
	ld [wFadePaletteBuffer], a
	ret

; Set the raster image bottom scanline from top wRasterTopLine and height A (clamped
; to $8f), storing the bottom LY in the operand of wRasterStatHandler.checkLastLine and height-1 to wRasterLastLineOffset.
SetRasterWindowHeight:
	ld c, a
	ld a, [wRasterTopLine]
	ld b, a
	add a, c
	dec a
	cp a, $90
	jr c, .inScreen
	ld a, $8f
.inScreen:
	ld [wRasterStatHandler.checkLastLine + 1], a
	sub a, b
	ld [wRasterLastLineOffset], a
	ret

; Load a raster image descriptor at HL onto the BG map at BC:
;   +0    palette data ROM bank (wRasterStatHandler.loadRomBank + 1)
;   +1..2 palette data pointer (wRasterPaletteSource:wRasterPaletteSourceHi)
;   +3    image data ROM bank
;   +4..5 image header + packed attribute/tile data pointer
; Unpacks BG map attributes via the start of the mapped switchable WRAM bank, unpacks tiles ending at vTileMap0 (and
; spilling into VRAM bank 1 at vUnsignedTileData when tile count DE >= 384), sets LYC/SCY
; parameters for RasterStatHandlerTemplate, and clears wRasterStatHandler.checkSecondary + 1.
LoadRasterImage:
	ldh a, [hRomBank]
	push af
	push bc
	ld a, [hl+]
	ld [wRasterStatHandler.loadRomBank + 1], a
	ld a, [hl+]
	ld [wRasterPaletteSource], a
	ld a, [hl+]
	ld [wRasterPaletteSourceHi], a
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, d
	set_rom_bank
	call ReadRasterImageHeader
	push de
	push bc
	ld de, wBankedRamStart
	call Unpack
	pop bc
	pop de
	push de
	push bc
	push hl
	ld hl, wBankedRamStart
	call WriteBgMapAttributes
	pop bc
	pop hl
	pop de
	push bc
	ld a, e
	sub a, $80
	ld c, a
	ld a, d
	sbc a, $01
	jr c, .singleBank
	ld e, c
	ld d, a
	push de
	ld c, $00
	ld de, $0180 ; constant, 384 tiles per VRAM bank threshold
	call FillBgMapTilesBank1
	pop de
	push de
	ld a, $80
	sub a, e
	ld c, a
	call FillBgMapTiles
	pop hl
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld b, h
	ld c, l
	pop hl
	push bc
	ld a, $01
	ldh [rVBK], a
	ld de, vUnsignedTileData
	call UnpackToVram
	pop bc
	xor a, a
	sub a, c
	ld e, a
	ld a, $98
	sbc a, b
	ld d, a
	xor a, a
	ldh [rVBK], a
	call UnpackToVram
	jr .tilesDone

.singleBank:
	push de
	ld a, $80
	sub a, e
	ld c, a
	call FillBgMapTilesFromImageWidth
	pop hl
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld b, h
	ld c, l
	xor a, a
	sub a, c
	ld [wRasterTileDest], a
	ld e, a
	ld a, $98
	sbc a, b
	ld [wRasterTileDestHi], a
	ld d, a
	xor a, a
	ldh [rVBK], a
	pop hl
	call UnpackToVram
.tilesDone:
	pop de
	pop af
	set_rom_bank
	ld a, [wRasterPaletteSource]
	ld l, a
	ld a, [wRasterPaletteSourceHi]
	ld h, a
	push de
	ld a, l
	ld [wRasterStatHandler.loadSource + 1], a
	ld a, h
	ld [wRasterStatHandler.loadSource + 2], a
	ld a, l
	ld [wRasterPaletteSource], a
	ld a, h
	ld [wRasterPaletteSourceHi], a
	pop de
	ld a, [wScrollY]
	ld [wRasterStatHandler.loadScy + 1], a
	ld b, a
	ld a, e
	rr d
	rra
	rr d
	rra
	and a, $f8
	sub a, b
	ld [wRasterTopLine], a
	ld b, a
	sub a, $02
	jr nc, .lycOk
	ld a, $98
.lycOk:
	ld [wRasterStartLyc], a
	ldh [rLYC], a
	ld [wRasterLyc], a
	ld a, [wRasterHeightPixels]
	call SetRasterWindowHeight
	ld a, [wRasterStatHandler.checkTileLine + 1]
	add a, b
	jr nc, .lineOk
	ld a, $ff
.lineOk:
	ld [wRasterStatHandler.checkTileLine + 1], a
	call PrepareDoubleSpeed
	xor a, a
	ld [wRasterStatHandler.checkSecondary + 1], a
	ret

; Enable the LYC=LY LCD status interrupt (rSTAT = $40) and clear pending flags.
EnableStatInterrupt:
	di
	ld hl, rIE
	set 1, [hl]
	ld a, $40
	ldh [rSTAT], a
	xor a, a
	ldh [rIF], a
	ei
	ret

; Disable the LCD status interrupt and clear pending interrupt flags.
DisableStatInterrupt:
	di
	ld hl, rIE
	res 1, [hl]
	xor a, a
	ldh [rIF], a
	ei
	ret

; Parse a 12-byte raster image header (raster_header in src/pictures/macros.inc) from HL into wMapRowWidthTiles,
; the wRaster variables and wStatHandler slots. Sets wRasterFadeBuffer:wRasterFadeBufferHi = $d000 (WRAMX faded palette buffer)
; and writes the adjusted wLcdc byte into the operand of
; wRasterStatHandler.loadLcdc. Returns HL past the header.
ReadRasterImageHeader:
	ld a, [hl+]
	ld [wMapRowWidthTiles], a
	ld a, [hl+]
	ld [wRasterHeightTiles], a
	add a, a
	add a, a
	add a, a
	ld [wRasterHeightPixels], a
	ld a, [hl+]
	ld [wRasterCommandCount], a
	ld a, [hl+]
	ld [wRasterCommandCountHi], a
	ld a, $00
	ld [wRasterFadeBuffer], a
	ld a, $d0
	ld [wRasterFadeBufferHi], a
	ld a, [hl+]
	ld [wRasterSecondaryCount], a
	ld a, [hl+]
	ld [wRasterSecondaryCountHi], a
	ld a, [hl+]
	ld [wRasterSecondaryOffset], a
	ld a, [hl+]
	ld [wRasterSecondaryOffsetHi], a
	ld a, [hl+]
	ld [wRasterStreamSwitchLine], a
	ld a, [hl+]
	ld e, a
	ld [wRasterTileCount], a
	ld a, [hl+]
	ld d, a
	ld [wRasterTileCountHi], a
	or a, a
	ld a, [wLcdc]
	res 4, a
	jr z, .use8800
	set 4, a
.use8800:
	ld [wRasterStatHandler.loadLcdc + 1], a
	ld a, [hl+]
	ld [wRasterStatHandler.checkTileLine + 1], a
	ret

; Copy DE BG map attribute bytes (masked with $07) from HL to VRAM bank 1 at
; BC in rows of width wMapRowWidthTiles, advancing by 32 - wMapRowWidthTiles after each row while
; polling STAT_BUSY. Trailing 3 bytes are unused leftover data.
WriteBgMapAttributes:
	ld a, [wMapRowWidthTiles]
	push af
	ld a, $01
	ldh [rVBK], a
	pop af
.nextTile:
	dec de
	bit 7, d
	ret nz
	push af
.waitAccess:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAccess
	ld a, [hl+]
	and a, $07
	ld [bc], a
	pop af
	inc bc
	dec a
	jr nz, .nextTile
	ld a, [wMapRowWidthTiles]
	cpl
	add a, $21
	add a, c
	ld c, a
	ld a, [wMapRowWidthTiles]
	jr nc, .nextTile
	inc b
	jr .nextTile
	db $16, $1f, $01 ; unused trailing bytes

; Build an 8-level BGR555 channel fade lookup table at page A (wRasterFadeTablePage),
; interpolating from 0 (wRasterStatHandler.loadTarget + 1:wRasterStatHandler.loadTarget + 2 = $0000) to col across 32-byte rows.
; Original quirk: the counter of 3 (one table per color component) is never looped on, so only one table is built.
BuildFadeTable:
	ld d, $00
	ld b, d
	ld c, d
	ld [wRasterFadeTablePage], a
	ld e, a
	ld h, d
	ld a, b
	add a, a
	add a, a
	add a, a
	add a, a
	rl h
	add a, a
	rl h
	or a, c
	ld [wRasterStatHandler.loadTarget + 1], a
	ld a, h
	ld [wRasterStatHandler.loadTarget + 2], a
	ld h, e
	ld a, $03
	push af
	push bc
	ld e, $00
	ld l, e
.nextCol:
	push de
	ld a, l
	sub a, d
	ld b, a
	xor a, a
	ld e, a
	sra b
	rra
	sra b
	rra
	sra b
	rra
	ld c, a
.nextLevel:
	ld [hl], d
	ld a, e
	add a, c
	ld e, a
	ld a, d
	adc a, b
	ld d, a
	ld a, l
	add a, $20
	ld l, a
	jr nc, .nextLevel
	pop de
	inc l
	cp a, $1f
	jr nz, .nextCol
	inc h
	pop de
	pop af
	ld b, e
	dec a
	ret

; Precompute 7 faded copies (brightness rows $20..$e0) of the active raster
; palette stream from ROM bank wRasterStatHandler.loadRomBank + 1. Secondary stream (if wRasterSecondaryCount:wRasterSecondaryCountHi != 0)
; writes sequentially to $ba00, which is cartridge RAM that this game does not have, with pointers in
; wRasterSecondaryPointers. No picture has one (raster_header writes the count 0);
; primary stream writes to wRasterFadeBuffer:wRasterFadeBufferHi ($d000) across WRAM banks 1..7.
BuildFadedRasterPalettes:
	ldh a, [hRomBank]
	push af
	ld a, [wRasterStatHandler.loadRomBank + 1]
	set_rom_bank
	ld a, $01
	ldh [rWBK], a
	ld a, [wRasterSecondaryCount]
	ld c, a
	ld a, [wRasterSecondaryCountHi]
	ld b, a
	or a, c
	jp z, .primaryStream
	ld a, [wRasterSecondaryOffset]
	ld e, a
	ld a, [wRasterSecondaryOffsetHi]
	ld d, a
	ld a, [wRasterStatHandler.loadSource + 1]
	add a, e
	ld l, a
	ld a, [wRasterStatHandler.loadSource + 2]
	adc a, d
	ld h, a
	ld de, $ba00 ; constant, secondary faded palette buffer (unused when wRasterSecondaryCount:wRasterSecondaryCountHi is 0)
	ld a, e
	ld [wRasterSecondaryPointers], a
	ld a, d
	ld [wRasterSecondaryPointers + 1], a
	ld a, $20
	push af
	push hl
	push bc
	call BuildFadedRasterCommands
	ld a, e
	ld [wRasterSecondaryPointers + 2], a
	ld a, d
	ld [wRasterSecondaryPointers + 3], a
	pop bc
	pop hl
	pop af
	add a, $20
	push af
	push hl
	push bc
	call BuildFadedRasterCommands
	ld a, e
	ld [wRasterSecondaryPointers + 4], a
	ld a, d
	ld [wRasterSecondaryPointers + 5], a
	pop bc
	pop hl
	pop af
	add a, $20
	push af
	push hl
	push bc
	call BuildFadedRasterCommands
	ld a, e
	ld [wRasterSecondaryPointers + 6], a
	ld a, d
	ld [wRasterSecondaryPointers + 7], a
	pop bc
	pop hl
	pop af
	add a, $20
	push af
	push hl
	push bc
	call BuildFadedRasterCommands
	ld a, e
	ld [wRasterSecondaryPointers + 8], a
	ld a, d
	ld [wRasterSecondaryPointers + 9], a
	pop bc
	pop hl
	pop af
	add a, $20
	push af
	push hl
	push bc
	call BuildFadedRasterCommands
	ld a, e
	ld [wRasterSecondaryPointers + 10], a
	ld a, d
	ld [wRasterSecondaryPointers + 11], a
	pop bc
	pop hl
	pop af
	add a, $20
	push af
	push hl
	push bc
	call BuildFadedRasterCommands
	ld a, e
	ld [wRasterSecondaryPointers + 12], a
	ld a, d
	ld [wRasterSecondaryPointers + 13], a
	pop bc
	pop hl
	pop af
	add a, $20
	push af
	push hl
	push bc
	call BuildFadedRasterCommands
	add sp, 6
.primaryStream:
	ld a, [wRasterFadeBuffer]
	ld e, a
	ld a, [wRasterFadeBufferHi]
	ld d, a
	ld a, [wRasterStatHandler.loadSource + 1]
	ld l, a
	ld a, [wRasterStatHandler.loadSource + 2]
	ld h, a
	ld a, [wRasterCommandCount]
	ld c, a
	ld a, [wRasterCommandCountHi]
	ld b, a
	ld a, $20
.nextLevel:
	push af
	push bc
	push de
	push hl
	call BuildFadedRasterFrame
	ld hl, rWBK
	inc [hl]
	pop hl
	pop de
	pop bc
	pop af
	add a, $20
	jr nz, .nextLevel
	pop af
	set_rom_bank
	ret

; Read one little-endian BGR555 color from [HL++], fade R, G and B through
; the 256-byte table at page wRasterFadeTablePage row A ($20..$e0), and write the result to
; [DE++]. Preserves A.
FadeRgb555Color:
	push af
	push de
	ld e, a
	ld a, [wRasterFadeTablePage]
	ld d, a
	ld a, [hl+]
	ld b, a
	and a, $1f
	or a, e
	ld e, a
	ld a, [de]
	ld c, a
	ld a, e
	and a, $e0
	ld e, a
	ld a, [hl]
	rl b
	rla
	rl b
	rla
	rl b
	rla
	and a, $1f
	or a, e
	ld e, a
	ld a, [de]
	ld b, $00
	swap a
	rrca
	add a, a
	rl b
	add a, a
	rl b
	or a, c
	ld c, a
	ld a, e
	and a, $e0
	ld e, a
	ld a, [hl+]
	rra
	rra
	and a, $1f
	or a, e
	ld e, a
	ld a, [de]
	add a, a
	add a, a
	or a, b
	ld b, a
	pop de
	ld a, c
	ld [de], a
	inc de
	ld a, b
	ld [de], a
	inc de
	pop af
	ret

; Fade the 32 initial BGR555 colors (8 BG palettes) from HL to DE using fade
; table row A, then fall through to fade the BC groups of raster commands.
BuildFadedRasterFrame:
	push bc
	ld b, $20
.nextColor:
	push bc
	call FadeRgb555Color
	pop bc
	dec b
	jr nz, .nextColor
	pop bc

; Fade BC groups of up to 4 scanline-palette commands from HL to DE using fade
; table row A. If wRasterStatHandler.checkSecondary + 1 is nonzero, resets HL to wRasterPaletteSource:wRasterPaletteSourceHi first. For slots 1
; and 2, a nonzero control byte triggers 4 faded colors; for slots 3 and 4, the
; XOR of the control bytes since slot 2 (hControlBits) does. Trailing
; .copyToVramSafe is unreferenced.
BuildFadedRasterCommands:
	push af
	ld a, [wRasterStatHandler.checkSecondary + 1]
	or a, a
	jr z, .keepSource
	ld a, [wRasterPaletteSource]
	ld l, a
	ld a, [wRasterPaletteSourceHi]
	ld h, a
.keepSource:
	pop af
.nextGroup:
	dec bc
	bit 7, b
	ret nz
	push bc
	push af
	ld a, [hl+]
	ld [de], a
	inc de
	or a, a
	jr z, .slot1Done
	pop af
	REPT 4
		call FadeRgb555Color
	ENDR
	push af
.slot1Done:
	pop af
	pop bc
	dec bc
	bit 7, b
	ret nz
	push bc
	push af
	ld a, [hl+]
	ldh [hControlBits], a
	ld [de], a
	inc de
	or a, a
	jr z, .slot2Done
	pop af
	REPT 4
		call FadeRgb555Color
	ENDR
	push af
.slot2Done:
	pop af
	pop bc
	dec bc
	bit 7, b
	ret nz
	push bc
	push af
	ldh a, [hControlBits]
	xor a, [hl]
	ldh [hControlBits], a
	ld a, [hl+]
	ld [de], a
	inc de
	jr z, .slot3Done
	pop af
	REPT 4
		call FadeRgb555Color
	ENDR
	push af
.slot3Done:
	pop af
	pop bc
	dec bc
	bit 7, b
	ret nz
	push bc
	push af
	ldh a, [hControlBits]
	xor a, [hl]
	ldh [hControlBits], a
	ld a, [hl+]
	ld [de], a
	inc de
	jr z, .slot4Done
	pop af
	REPT 4
		call FadeRgb555Color
	ENDR
	push af
.slot4Done:
	pop af
	pop bc
	jr .nextGroup

.copyToVramSafe:
	di
.waitStat:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitStat
	ld a, [hl+]
	ld [de], a
	ei
	inc de
	dec bc
	ld a, b
	or a, c
	jr nz, .copyToVramSafe
	ret

; Fill DE sequential tile indices starting at C into BG map at HL (VRAM bank 0),
; using row width wMapRowWidthTiles.
FillBgMapTilesFromImageWidth:
	ld a, [wMapRowWidthTiles]
	ld b, a

; Fill DE sequential tile indices starting at C into BG map at HL (VRAM bank 0)
; in rows of width B (reloaded from wMapRowWidthTiles), skipping 32 - wMapRowWidthTiles bytes per row
; while polling STAT_BUSY.
FillBgMapTiles:
	xor a, a
	ldh [rVBK], a
.nextTile:
	dec de
	bit 7, d
	ret nz
.waitAccess:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAccess
	ld a, c
	ld [hl+], a
	inc c
	dec b
	jr nz, .nextTile
	ld a, [wMapRowWidthTiles]
	ld b, a
	ld a, $20
	sub a, b
	add a, l
	ld l, a
	jr nc, .nextTile
	inc h
	jr .nextTile

; Same as FillBgMapTiles, then set bit 3 (VRAM bank 1) on the corresponding
; DE attribute bytes in VRAM bank 1.
FillBgMapTilesBank1:
	ld a, [wMapRowWidthTiles]
	ld b, a
	push bc
	push de
	push hl
	call FillBgMapTiles
	pop hl
	pop de
	pop bc
	ld a, $01
	ldh [rVBK], a
.nextAttr:
	dec de
	bit 7, d
	ret nz
.waitAccess:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAccess
	set 3, [hl]
	inc hl
	dec b
	jr nz, .nextAttr
	ld a, [wMapRowWidthTiles]
	ld b, a
	ld a, $20
	sub a, b
	add a, l
	ld l, a
	jr nc, .nextAttr
	inc h
	jr .nextAttr

; Fade the active raster image out to the target color (wRasterStatHandler.loadTarget + 1:wRasterStatHandler.loadTarget + 2) with A
; frames per step, blocking until complete.
FadeOutRasterImage:
	call StartRasterFadeOut
	jr FadeInRasterImage.wait

; Fade the active raster image in from the target color with A frames per step,
; enabling the STAT interrupt and blocking until complete. If the fade ends at
; level 0, disables STAT and fills the 16 colors of BG palettes 0 to 3 with wRasterStatHandler.loadTarget + 1:wRasterStatHandler.loadTarget + 2.
FadeInRasterImage:
	call StartRasterFadeIn
	call EnableStatInterrupt
.wait:
	call WaitVBlank
	call StepRasterFade
	ld a, [wRasterFadeDirection]
	or a, a
	jr nz, .wait
	ld a, [wRasterStatHandler.loadWramBank + 1]
	or a, a
	ret nz
	call DisableStatInterrupt
	ld a, [wRasterStatHandler.loadTarget + 1]
	ld c, a
	ld a, [wRasterStatHandler.loadTarget + 2]
	ld b, a
	ld a, $80
	ldh [rBGPI], a
	ld hl, rBGPD
	ld d, $04
.fillPalette:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .fillPalette
	REPT 4
		ld [hl], c
		ld [hl], b
	ENDR
	dec d
	jr nz, .fillPalette
	ret

; Begin a raster fade-out (brightness 8 down to 0) with frame delay A.
StartRasterFadeOut:
	ld [wRasterFadeInterval], a
	ld a, $08 ; constant, brightness level, which is also the WRAM bank of its colors
	ld [wRasterStatHandler.loadWramBank + 1], a
	ld a, $ff
	ld [wRasterFadeDirection], a
	jr StartRasterFadeIn.init

; Begin a raster fade-in (brightness 0 up to 8) with frame delay A and step
; immediately.
StartRasterFadeIn:
	ld [wRasterFadeInterval], a
	xor a, a
	ld [wRasterStatHandler.loadWramBank + 1], a
	ld a, $01
	ld [wRasterFadeDirection], a
.init:
	ld a, [wRasterFadeBuffer]
	ld [wRasterStatHandler.loadSource + 1], a
	ld a, [wRasterFadeBufferHi]
	ld [wRasterStatHandler.loadSource + 2], a
	ld a, $01
	ld [wRasterFadeTimer], a

; Advance the active raster fade by one frame if wRasterFadeDirection is nonzero. Updates
; brightness level wRasterStatHandler.loadWramBank + 1 every wRasterFadeInterval frames, loads the matching secondary
; palette pointer from wRasterSecondaryPointers into wRasterStatHandler.loadSecondary + 1:wRasterStatHandler.loadSecondary + 2, and calls
; FinishRasterFade when level hits 0 or 8.
StepRasterFade:
	ld a, [wRasterFadeDirection]
	or a, a
	ret z
	ld b, a
	ld a, [wRasterFadeTimer]
	dec a
	jr nz, .storeDelay
	ld a, [wRasterStatHandler.loadWramBank + 1]
	add a, b
	ld [wRasterStatHandler.loadWramBank + 1], a
	and a, $07
	jr z, FinishRasterFade
	add a, a
	add a, LOW(wRasterSecondaryPointers - 2) ; the levels are 1 to 7
	ld l, a
	ld h, HIGH(wRasterSecondaryPointers - 2)
	jr nc, .noCarry
	inc h
.noCarry:
	ld a, [hl+]
	ld [wRasterStatHandler.loadSecondary + 1], a
	ld a, [hl]
	ld [wRasterStatHandler.loadSecondary + 2], a
	ld a, [wRasterStreamSwitchLine]
	ld [wRasterStatHandler.checkSwitchLine + 1], a
	ld a, [wRasterFadeInterval]
.storeDelay:
	ld [wRasterFadeTimer], a
	ret

; Finish the active raster fade by restoring wRasterStatHandler.loadSource + 1:wRasterStatHandler.loadSource + 2 from wRasterPaletteSource:wRasterPaletteSourceHi and
; clearing wRasterFadeDirection. Local label .scanlineUpdate is the HBlank raster palette
; interpreter jumped to by wStatHandler; it pops (rBGPI_index, 4 BGR555 colors)
; groups from SP and returns to wRasterStatHandler.checkSwitchLine with rLY in A.
FinishRasterFade:
	ld a, [wRasterPaletteSource]
	ld l, a
	ld a, [wRasterPaletteSourceHi]
	ld h, a
	ld a, l
	ld [wRasterStatHandler.loadSource + 1], a
	ld a, h
	ld [wRasterStatHandler.loadSource + 2], a
	ld a, $ff
	ld [wRasterStatHandler.checkSwitchLine + 1], a
	xor a, a
	ld [wRasterFadeDirection], a
	ret

.scanlineUpdate:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .scanlineUpdate
.nextLine:
	ld bc, (LOW(rBGPD) << 8) | LOW(rBGPI) ; constant, rBGPD high / rBGPI low
	pop de
	ld a, e
	or a, a
	jr nz, .writePalettes
.waitReady:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitReady
	jr .consumeEndWord

.writePalettes:
	ldh [c], a
	ld l, LOW(rSTAT)
	ld a, STAT_BUSY
.waitHBlank:
	and a, [hl]
	jr nz, .waitHBlank
	ld l, b
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	xor a, d
	jr z, .consumeEndWord
	ldh [c], a
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	xor a, e
	jr z, .waitNextScanline
	ldh [c], a
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	xor a, d
	jr z, .waitNextScanline
	ldh [c], a
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	pop de
	ld [hl], e
	ld [hl], d
	; $3e begins `ld a, $d1`, swallowing the `pop de` ($d1) below when falling
	; through after the 4th palette; jumps to .consumeEndWord execute `pop de`.
	db $3e ; first byte of `ld a, $d1`, swallows `pop de` on fallthrough
.consumeEndWord:
	pop de
.waitNextScanline:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitNextScanline
	ldh a, [rLY]
	jp wRasterStatHandler.checkSwitchLine

; LCD status interrupt handler for pictures, copied to wStatHandler by InitRasterStatHandler. It uploads eight palettes,
; then FinishRasterFade.scanlineUpdate changes colors on every line and comes back to .checkSwitchLine with the line in A.
; Operands written as 0 are patched in WRAM. The main menu also turns .uploadPalettes into a jump to .menuEntry.
RasterStatHandlerTemplate:
LOAD UNION "wram0", WRAM0[$c000]
wRasterStatHandler:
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
.loadRomBank:
	ld a, $00
	ld [rROMB0 + $100], a
.loadWramBank:
	ld a, $00
	ldh [rWBK], a
.uploadPalettes:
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
	ld b, $04
	dec c
	jr nz, .nextGroup
.loadLcdc:
	ld a, $00
	ldh [rLCDC], a
.loadScy:
	ld a, $0a
	ldh [rSCY], a
	ld a, [wRasterFadeDirection]
	dec a
.checkSecondary:
	and a, $00
	jr z, .firstLine
	ld sp, 0 ; constant, never used because the operand of .checkSecondary stays 0
.firstLine:
	jp FinishRasterFade.scanlineUpdate

.menuEntry:
	ld hl, rSTAT
	jp FinishRasterFade.scanlineUpdate

.checkSwitchLine:
	cp a, $ff
	jr nz, .checkTileLine
.loadSecondary:
	ld sp, 0 ; constant, patched with the address of the secondary stream
.checkTileLine:
	cp a, $ff
	jr nz, .checkLastLine
	ld l, LOW(rLCDC)
	res 4, [hl]
.checkLastLine:
	cp a, $8f
	jp nz, FinishRasterFade.nextLine
.loadTarget:
	ld de, 0 ; constant, patched with the color to fade to
.restoreSp:
	ld sp, 0 ; constant, patched with the saved stack pointer
	jp FinishRasterStatHandler
ENDL
.end:

; Epilogue jumped to by wStatHandler at the end of a raster frame. Writes
; palette 7 from wFadePaletteBuffer + 28 * 2 (if wFadePaletteBuffer != 0) or color 3 from DE, restores rLCDC and
; rSCY, ticks the sound driver (UpdateAudioDriver) if wSkipRasterSoundTick == 0, restores saved
; ROM/WRAM banks and registers, waits until STAT_BUSY is clear, and returns from interrupt.
FinishRasterStatHandler:
	ld a, [wFadePaletteBuffer]
	or a, a
	jr z, .writeSingleColor
	ld hl, wFadePaletteBuffer + 28 * 2
	ld a, $b8
	ldh [c], a
	inc c
.waitPalette:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitPalette
	REPT 8
		ld a, [hl+]
		ldh [c], a
	ENDR
	jr .restoreState

.writeSingleColor:
	ld a, $be
	ldh [c], a
.waitColor:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitColor
	ld [hl], e
	ld [hl], d
.restoreState:
	ld a, [wLcdc]
	ldh [rLCDC], a
	ld a, [wScrollY]
	ldh [rSCY], a
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, BANK(UpdateAudioDriver)
	set_rom_bank
	ld a, [wSkipRasterSoundTick]
	or a, a
	call z, UpdateAudioDriver
	pop de
	ld a, e
	set_rom_bank
	ld a, d
	ldh [rWBK], a
	pop hl
	pop de
	pop bc
.waitExit:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitExit
	pop af
	reti

; Returns immediately; the trailing unreachable instructions would arm GBC
; double-speed mode via rKEY1.
PrepareDoubleSpeed:
	ret
	ld c, LOW(rKEY1)
	ld a, $01
	ldh [c], a
	ret

; Bank-02 wrapper calling FillRasterBackground (fills tile $80 in VRAM bank 1 with
; $ff and fills the visible 20x18 BG map at vTileMap0 with tile $80, attr $0f).
FillSolidBgScreen:
	ldh a, [hRomBank]
	push af
	ld a, BANK(FillRasterBackground)
	set_rom_bank
	call FillRasterBackground
	pop af
	set_rom_bank
	ret

; Bank-02 wrapper saving A to hSequenceFlags and calling PlayRasterSequence to display a
; sequence of raster images pointed to by HL.
ShowImageSequence:
	ldh [hSequenceFlags], a
	ldh a, [hRomBank]
	push af
	ld a, BANK(PlayRasterSequence)
	set_rom_bank
	call PlayRasterSequence
	pop af
	set_rom_bank
	ret

; Black out all 8 BG palettes and zero all $2000 bytes of both VRAM banks in
; 64-byte bursts synchronized to HBlank/VBlank. Leaves VRAM bank 1 selected.
ClearScreenAndPalettes:
	call ClearBgPalettes
	xor a, a
	ldh [rVBK], a
	ld hl, vUnsignedTileData
	ld b, $80
.clearBank0:
	di
.waitBank0Busy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitBank0Busy
.waitBank0Free:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitBank0Free
	xor a, a
	REPT 64
		ld [hl+], a
	ENDR
	ei
	dec b
	jr nz, .clearBank0
	ld a, $01
	ldh [rVBK], a
	ld hl, vUnsignedTileData
	ld b, $80
.clearBank1:
	di
.waitBank1Busy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitBank1Busy
.waitBank1Free:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitBank1Free
	xor a, a
	REPT 64
		ld [hl+], a
	ENDR
	ei
	dec b
	jr nz, .clearBank1
	ld a, $01
	ldh [rVBK], a
	ret

; Write $00 to all 64 bytes (8 palettes x 4 colors) of rBGPD, polling STAT_BUSY
; once per palette.
ClearBgPalettes:
	ld a, $80
	ldh [rBGPI], a
	ld b, $08
.nextPalette:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .nextPalette
	xor a, a
	REPT 8
		ldh [rBGPD], a
	ENDR
	dec b
	jr nz, .nextPalette
	ret
