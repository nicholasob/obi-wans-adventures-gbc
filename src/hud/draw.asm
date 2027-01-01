; Draw 2-digit hex/BCD value wPlayerAmmo at vHudAmmo in VRAM bank 0.
; Entry .drawAtHl takes tilemap destination HL and byte value A.
DrawHudAmmo:
	ld hl, vHudAmmo
	ld a, [wPlayerAmmo]
.drawAtHl:
	ld b, a
	xor a, a
	ldh [rVBK], a
.waitScanStart:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitScanStart
.waitHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlank
	ld a, b
	and a, $f0
	swap a
	add a, $1b
	ld [hl+], a
	ld a, b
	and a, $0f
	add a, $1b
	ld [hl], a
	ret

; Draw 2-digit hex/BCD value wPlayerLives at vHudLives in VRAM bank 0.
DrawHudLives:
	ld hl, vHudLives
	ld a, [wPlayerLives]
	jr DrawHudAmmo.drawAtHl

; Draw 2x2 tile icon for wPlayerWeapon (tiles A*4 + 0..3) at vHudWeaponIcon in VRAM bank 0.
DrawHudWeaponIcon:
	xor a, a
	ldh [rVBK], a
	ld hl, vHudWeaponIcon
.waitScanStart:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitScanStart
.waitHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlank
	ld a, [wPlayerWeapon]
	add a, a
	add a, a
	ld [hl+], a
	inc a
	ld [hl], a
	inc a
	ld l, LOW(vHudWeaponIcon) + $20
	ld [hl+], a
	inc a
	ld [hl], a
	ret

; Draw 10-tile HUD bar for wPlayerForce (0..10) at vHudForceBar in VRAM bank 1
; using attribute $0a for filled tiles and $09 for empty tiles.
DrawHudForceBar:
	ld hl, vHudForceBar
	ld a, $01
	ldh [rVBK], a
	ld a, [wPlayerForce]
	ld c, a
	or a, a
	jr z, .emptyPart
	ld b, a
.waitFillScan:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitFillScan
.waitFillHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitFillHBlank
	ld a, $0a
.fillLoop:
	ld [hl+], a
	dec b
	jr nz, .fillLoop
.emptyPart:
	ld a, $0a
	sub a, c
	ret z
	ld b, a
.waitEmptyScan:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitEmptyScan
.waitEmptyHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitEmptyHBlank
	ld a, $09
.emptyLoop:
	ld [hl+], a
	dec b
	jr nz, .emptyLoop
	ret

; Draw 10-tile HUD bar for wPlayerHealth (0..10) at vHudHealthBar in VRAM bank 1
; using attribute $0b for filled tiles and $09 for empty tiles.
DrawHudHealthBar:
	ld hl, vHudHealthBar
	ld a, $01
	ldh [rVBK], a
	ld a, [wPlayerHealth]
	ld c, a
	or a, a
	jr z, .emptyPart
	ld b, a
.waitFillScan:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitFillScan
.waitFillHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitFillHBlank
	ld a, $0b
.fillLoop:
	ld [hl+], a
	dec b
	jr nz, .fillLoop
.emptyPart:
	ld a, $0a
	sub a, c
	ret z
	ld b, a
.waitEmptyScan:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitEmptyScan
.waitEmptyHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitEmptyHBlank
	ld a, $09
.emptyLoop:
	ld [hl+], a
	dec b
	jr nz, .emptyLoop
	ret

; Draw 2x2 tile icon for wInteractionAvailable (tiles A*4 + $13..$16) at vHudInteractionIcon in VRAM bank 0.
DrawHudInteractionIcon:
	xor a, a
	ldh [rVBK], a
	ld hl, vHudInteractionIcon
.waitScanStart:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitScanStart
.waitHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlank
	ld a, [wInteractionAvailable]
	add a, a
	add a, a
	add a, $13
	ld [hl+], a
	inc a
	ld [hl], a
	inc a
	ld l, LOW(vHudInteractionIcon) + $20
	ld [hl+], a
	inc a
	ld [hl], a
	ret
