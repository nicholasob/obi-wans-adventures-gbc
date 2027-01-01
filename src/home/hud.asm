; Call InitHudWindow (loads HUD tiles into VRAM bank 1 and map) and restore hRomBank.
LoadHudGraphics:
	ldh a, [hRomBank]
	push af
	ld a, BANK(InitHudWindow)
	set_rom_bank
	call InitHudWindow
	pop af
	set_rom_bank
	ret

; Unreferenced. From a picture descriptor at HL (tile info at +$45, map info
; at +$40), copy tiles to VRAM bank 0 at $8700 via CopyTilesAt9000.copy and the map
; to BC via CopyVramMapRectangle, preserving hRomBank.
LoadPictureTilesAndMap:
	ldh a, [hRomBank]
	push af
	push bc
	push hl
	ld bc, $0045 ; constant, tile descriptor offset
	add hl, bc
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	xor a, a
	ldh [rVBK], a
	ldh a, [hRomBank]
	push af
	ld a, d
	set_rom_bank
	ld de, vUnsignedTileData + $70 * 16
	call CopyTilesAt9000.copy
	pop af
	set_rom_bank
	pop hl
	ld bc, $0040 ; constant, map descriptor offset
	add hl, bc
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, d
	set_rom_bank
	pop de
	call CopyVramMapRectangle
	pop af
	set_rom_bank
	ret

; Draw HUD two-digit value wPlayerAmmo at vHudAmmo (VRAM bank 0).
UpdateHudAmmo:
	ld hl, DrawHudAmmo
	jr UpdateHudHealthBar.callBank03

; Draw HUD two-digit value wPlayerLives at vHudLives (VRAM bank 0).
UpdateHudLives:
	ld hl, DrawHudLives
	jr UpdateHudHealthBar.callBank03

; Draw HUD 2x2 tile icon for wPlayerWeapon at vHudWeaponIcon (VRAM bank 0).
UpdateHudWeaponIcon:
	ld hl, DrawHudWeaponIcon
	jr UpdateHudHealthBar.callBank03

; Draw HUD 10-tile bar for wPlayerForce at vHudForceBar (VRAM bank 1).
UpdateHudForceBar:
	ld hl, DrawHudForceBar
	jr UpdateHudHealthBar.callBank03

; Draw HUD 2x2 tile icon for wInteractionAvailable at vHudInteractionIcon (VRAM bank 0).
UpdateHudInteractionIcon:
	ld hl, DrawHudInteractionIcon
	jr UpdateHudHealthBar.callBank03

; Draw HUD 10-tile bar for wPlayerHealth at vHudHealthBar (VRAM bank 1).
UpdateHudHealthBar:
	ld hl, DrawHudHealthBar
.callBank03:
	ldh a, [hRomBank]
	push af
	ld a, BANK(DrawHudHealthBar)
	set_rom_bank
	rst CallHl
	pop af
	set_rom_bank
	ret

; Unreferenced. Unpack the font PackedAsciiFont to vSignedTileDataZero in VRAM bank 1.
UnpackAsciiFontToVram1:
	ld a, $01
	ldh [rVBK], a
	ld de, vSignedTileDataZero
	jr UnpackAsciiFontToVram0.unpack

; Unpack the font PackedAsciiFont to vUnsignedTileData in VRAM bank 0.
UnpackAsciiFontToVram0:
	xor a, a
	ldh [rVBK], a
	ld de, vUnsignedTileData
.unpack:
	ldh a, [hRomBank]
	push af
	ld a, BANK("bank02")
	set_rom_bank
	ld hl, PackedAsciiFont
	call UnpackToVram
	pop af
	set_rom_bank
	ret

; Unreferenced. Set rWX to wWinX and rWY to wWinY + 3, preserving AF.
SetWindowPositionOffset:
	push af
	ld a, [wWinX]
	ldh [rWX], a
	ld a, [wWinY]
	add a, $03
	ldh [rWY], a
	pop af
	ret
