; Two signed XY displacement pairs per even facing angle.
VehicleMuzzleOffsets:
	db $fa, $0a, $02, $0a
	db $00, $0a, $07, $07
	db $06, $08, $0a, $05
	db $09, $06, $0c, $02
	db $0b, $03, $0b, $fe
	db $0c, $fe, $07, $fa
	db $0a, $fb, $05, $f8
	db $06, $f8, $00, $f7
	db $02, $f7, $fa, $f7
	db $fc, $f7, $f6, $f9
	db $f7, $f8, $f3, $fb
	db $f6, $fa, $f1, $ff
	db $f1, $fe, $f1, $03
	db $f2, $00, $f5, $06
	db $f2, $05, $f7, $09
	db $f5, $07, $fc, $0a

; Accumulate the fire cooldown and spawn two bolts from signed offsets for the current angle.
FireVehicleBolts:
	ld a, [wVehicleFireCooldown]
	cp a, $0f
	ret nc
	add a, $0c
	ld [wVehicleFireCooldown], a
	ldh a, [hObjZ]
	add a, $02
	ldh [hSpawnZ], a
	ld a, $45
	rst RstPlaySound
	ldh a, [hObjAngle]
	inc a
	and a, $1e
	add a, a
	add a, LOW(VehicleMuzzleOffsets)
	ld h, HIGH(VehicleMuzzleOffsets)
	jr nc, .firePair
	inc h
.firePair:
	ld l, a
	call SpawnVehicleBolt

; Read a signed XY pair at HL and advance HL. Fire forward without a target, or aim at the selected object.
SpawnVehicleBolt:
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
	ld a, [hl+]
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
	push hl
	ld a, [wBlasterAimDist]
	inc a
	jr nz, .aimAtTarget
	ldh a, [hObjAngle]
	inc a
	and a, $1e
	ldh [hSpawnAngle], a
	ld c, $0f
	call SpawnAngledBolt
	pop hl
	ret

.aimAtTarget:
	ld b, $ff
	ld a, [wBlasterAimObj]
	add a, $03
	ld l, a
	ld a, [wBlasterAimObjHi]
	ld h, a
	call GetNextPosDistanceAndDir
	ld c, $0f
	call SpawnAimedBolt
	pop hl
	ret

; Stop the vehicle sound, spawn the explosion and start a twenty-tick delay.
StartVehicleExplosion:
	ld a, PLAYER_VEHICLE_EXPLOSION
	ldh [hObjState], a
	ld a, [wVehicleSfxHandle]
	call ReleaseSoundEffect
	xor a, a
	ld [wVehicleSfxHandle], a
	ld a, $03
	ld [wPlayerInvulnTimer], a
	ld a, $f0
	ldh [hObjZ], a
	call SpawnExplosion
	ld a, $14
	ldh [hObjAnimPos], a
	jp LosePlayerLife

; Maintain invulnerability during the explosion delay, then select game state GAME_RESPAWN.
UpdateVehicleExplosion:
	ld a, $03
	ld [wPlayerInvulnTimer], a
	ld hl, hObjAnimPos
	dec [hl]
	ret nz
	ld a, GAME_RESPAWN
	ld [wGameState], a
	call StartPlayerRespawnFade
	ld a, PLAYER_VEHICLE_INVULNERABLE
	ldh [hObjState], a
	ret

; Keep the player invulnerability timer at three.
MaintainVehicleInvulnerability:
	ld a, $03
	ld [wPlayerInvulnTimer], a
	ret
