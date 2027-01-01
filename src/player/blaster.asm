; State PLAYER_SHOOT_BLASTER: play blaster recoil animation with physics, then return to walk (PLAYER_WALK).
PlayerStateShootBlaster:
	call UpdatePlayerPhysics
	ld hl, $0080 ; constant, animation speed (8.8 fixed-point)
	ld de, PlayerShootFrames
	call AdvanceAnimFrame
	jp nc, PlayerEnterCutsceneWalk.enterWalk
	ret

; Fire the player blaster if ammo (wPlayerAmmo, BCD) remains; otherwise cycle weapon and play
; refusal SFX ($43), also used without Force and for a wrong switch. Decrements ammo, updates HUD, spawns bolt, and enters state PLAYER_SHOOT_BLASTER.
PlayerTryFireBlaster:
	ld a, [wPlayerAmmo]
	or a, a
	jr nz, .hasAmmo
	call CyclePlayerWeapon
	ld a, $43
	rst RstPlaySound
	ret

.hasAmmo:
	dec a
	daa
	ld [wPlayerAmmo], a
	call UpdateHudAmmo
	xor a, a
	ldh [hObjFrame], a
	ld b, $0a ; constant, blaster sprite set ID
	call SetPlayerSpriteDiv2
	call SpawnPlayerBlasterBolt
	xor a, a
	ldh [hObjAnimPos], a
	ld a, PLAYER_SHOOT_BLASTER
	ldh [hObjState], a
	ret

; Two 16-entry tables of signed (dx, dy) byte offsets indexed by (hObjAngle + 1) & $1e.
; SpawnPlayerBlasterBolt reads the first 16 pairs; the second 16 pairs appear unused.
BlasterMuzzleOffsets:
	db $01, $09, $04, $09, $09, $07, $0b, $07, $0b, $01, $0a, $fe, $07, $fc, $04, $fb
	db $00, $fa, $fc, $fb, $f9, $fc, $f5, $fe, $f4, $00, $f4, $03, $f6, $06, $fa, $08
	db $00, $06, $04, $05, $08, $04, $0b, $02, $0c, $00, $0b, $fe, $08, $fc, $04, $fb
	db $00, $fa, $fc, $fb, $f8, $fc, $f5, $fe, $f4, $00, $f5, $02, $f8, $04, $fc, $05

; Spawn the player blaster bolt offset from the player using BlasterMuzzleOffsets
; at Z = hObjZ + $0e. Aims at wBlasterAimObj if set, otherwise fires straight along hObjAngle.
SpawnPlayerBlasterBolt:
	ldh a, [hObjZ]
	add a, $0e
	ldh [hSpawnZ], a
	ldh a, [hObjAngle]
	inc a
	and a, $1e
	add a, LOW(BlasterMuzzleOffsets)
	ld h, HIGH(BlasterMuzzleOffsets)
	jr nc, .noCarry
	inc h
.noCarry:
	ld l, a
	ld a, [hl+]
	ld e, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjX]
	add a, e
	ldh [hSpawnX], a
	ldh a, [hObjXHi]
	adc a, d
	ldh [hSpawnXHi], a
	ld a, [hl]
	ld e, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjY]
	add a, e
	ldh [hSpawnY], a
	ldh a, [hObjYHi]
	adc a, d
	ldh [hSpawnYHi], a
	ld a, $45
	rst RstPlaySound
	ld a, [wBlasterAimDist]
	inc a
	jr nz, .aimed
	ldh a, [hObjAngle]
	ldh [hSpawnAngle], a
	ld c, $0f ; constant, bolt attribute/palette
	jp SpawnAngledBolt

.aimed:
	ld b, $ff
	ld a, [wBlasterAimObj]
	add a, $03 ; constant, offset to target X field
	ld l, a
	ld a, [wBlasterAimObjHi]
	ld h, a
	call GetNextPosDistanceAndDir
	ld c, $0f ; constant, bolt attribute/palette
	jp SpawnAimedBolt
