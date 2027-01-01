; Packed HUD tiles for VRAM bank 1 at vUnsignedTileData.
HudPackedTiles:
	INCBIN "gen/tiles/hud.2bpp.lz"
	ds 8, 0

; Four BGR555 words per palette. The HUD loader converts the first 16 colors.
HudPalettes:
	from_rom 01:49b5
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	ds 8, 0

; Packed HUD tiles for VRAM bank 1 at vHudEndTiles.
HudPackedEndTiles:
	INCBIN "gen/tiles/hud_end.2bpp.lz"

; Load HUD tiles and colors, draw two bars in HBlank and install the mid-screen STAT handler.
InitHudWindow:
	ld a, $01
	ldh [rVBK], a
	ld hl, HudPackedTiles
	ld de, vUnsignedTileData
	call UnpackToVram
	ld hl, HudPackedEndTiles
	ld de, vHudEndTiles
	call UnpackToVram
	call LoadHudOverlayBank3f
	ld de, HudPalettes
	ld hl, wHudPaletteComponents
	ld a, $10
	call ExpandBgr555Colors
	ld a, $01
	ldh [rVBK], a
	ld hl, vHudWeaponIcon
	ld b, $04
.waitAttrBusy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitAttrBusy
.waitAttrFree:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAttrFree
	ld a, $09
	REPT 16
		ld [hl+], a
	ENDR
	dec b
	jr nz, .waitAttrBusy
	xor a, a
	ldh [rVBK], a
	ld hl, vHudHealthBar - 1
.waitLowerBusy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitLowerBusy
.waitLowerFree:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitLowerFree
	ld [hl], $0d
	ld l, LOW(vHudForceBar - 1)
	ld [hl], $0f
	ld l, LOW(vHudForceBar)
	ld a, $10
	ld [hl+], a
	inc a
	REPT 8
		ld [hl+], a
	ENDR
	inc a
	ld [hl], a
.waitUpperBusy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitUpperBusy
.waitUpperFree:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitUpperFree
	ld l, LOW(vHudHealthBar)
	ld a, $10
	ld [hl+], a
	inc a
	REPT 8
		ld [hl+], a
	ENDR
	inc a
	ld [hl], a
.waitIconsBusy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitIconsBusy
.waitIconsFree:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitIconsFree
	inc l
	ld [hl], $26
	inc l
	ld [hl], $25
	inc l
	ld [hl], $24
	inc l
	ld [hl], $24
	inc l
	ld [hl], $26
	ld l, LOW(vHudForceBar + 10)
	ld [hl], $28
	REPT 3
		inc l
		ld [hl], $2a
	ENDR
	inc l
	ld [hl], $29
	call UpdateHudWeaponIcon
	call UpdateHudForceBar
	call UpdateHudHealthBar
	call UpdateHudInteractionIcon
	call UpdateHudAmmo
	call UpdateHudLives
	ld a, LOW(StatHandlerMid)
	ld [wStatMidPtr], a
	ld a, HIGH(StatHandlerMid)
	ld [wStatMidPtrHi], a
	ld a, $7f
	ldh [hStatMidLyc], a
	xor a, a
	ldh [hStatNextLyc], a
	ld a, $80
	ldh [hStatMidScy], a
	ret

; Unreferenced. Eight palettes with a blank first slot and the same five HUD palettes.
HudPaletteCopy:
	from_rom 01:4af0
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	dw ?*4 ; constant, BGR555 colors
	ds 16, 0
