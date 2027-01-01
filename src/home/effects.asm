; Spawn an explosion object (TYPE_EFFECT_8_FRAMES, update list 3) at (hObjX:hObjXHi, hObjY:hObjYHi, hObjZ)
; with animation descriptor EffectExplosion and no sound effect.
SpawnExplosion:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_EFFECT_8_FRAMES
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList3)
	inc l
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	xor a, a
	ld [hl+], a
	ld a, LOW(SpriteAnimList22 + 9 * 3)
	ld [hl+], a
	ld a, HIGH(SpriteAnimList22 + 9 * 3)
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ret

; Turn the current object into an explosion (TYPE_EFFECT_8_FRAMES, animation EffectExplosion) with
; a random explosion SFX ($08..$0b). Does not return to caller.
SpawnExplosionSfx:
	ld a, BANK(SpawnEffect8Frame)
	set_rom_bank
	ld hl, SpriteAnimList22 + 9 * 3
	jp SpawnEffect8Frame

; Unreferenced. Same as SpawnExplosionSfx, with EffectSmallExplosion.
SpawnSmallExplosionSfx:
	ld a, BANK(SpawnEffect8Frame)
	set_rom_bank
	ld hl, SpriteAnimList22 + 8 * 3
	jp SpawnEffect8Frame

; Turn the current object into a smoke/spark puff (TYPE_EFFECT_5_FRAMES, animation EffectSmokeAnim)
; and play SFX $47. Does not return to caller.
SpawnSmokeSfx:
	ld a, BANK(SpawnEffect5Frame)
	set_rom_bank
	ld hl, SpriteAnimList39 + 10 * 3
	jp SpawnEffect5Frame

; Unreferenced. Same as SpawnHitSparkOffset with variant C = 1.
SpawnHitSparkAlt:
	ld c, $01
	jr SpawnHitSparkOffset.start

; Spawn a hit spark (TYPE_HIT_SPARK, update list 2, animation EffectHitSpark) at the current
; object's position with height offset B and variant C = 0.
SpawnHitSparkOffset:
	ld c, $00
.start:
	ldh a, [hObjZ]
	add a, b
	ldh [hSpawnZ], a
	ld b, $01
	ld de, SpriteAnimList22 + 10 * 3
.spawnWithDescriptor:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_HIT_SPARK
	inc l
	xor a, a
	ld [hl+], a
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	ldh a, [hSpawnZ]
	jr SpawnHitSpark.storeRest

; Spawn a hit spark (TYPE_HIT_SPARK) at saved position hSpawnX to hSpawnZ with variant C = 1.
SpawnHitSparkB:
	ld c, $01
	jr SpawnHitSpark

; Unreferenced. Spawn a hit spark (TYPE_HIT_SPARK) at saved position hSpawnX to hSpawnZ with variant C = 0.
SpawnHitSparkA:
	ld c, $00

; Spawn a hit spark (TYPE_HIT_SPARK, update list 2, animation EffectHitSpark) at saved position
; hSpawnX to hSpawnZ with variant C and first frame B = 1. With C = 0 a spark that starts inside a plain wall vanishes at
; once, see InitHitSpark.
SpawnHitSpark:
	ld b, $01
	ld de, SpriteAnimList22 + 10 * 3
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_HIT_SPARK
	inc l
	xor a, a
	ld [hl+], a
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	save_fields hSpawnX, hSpawnXHi, hSpawnY, hSpawnYHi
	ldh a, [hSpawnZ]
.storeRest:
	ld [hl+], a
	ld a, l
	add a, $0a
	ld l, a
	ld a, c
	ld [hl+], a
	ld a, b
	ld [hl+], a
	ld a, e
	ld [hl+], a
	ld [hl], d
	ret
