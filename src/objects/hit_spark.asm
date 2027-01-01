; Update routine of TYPE_HIT_SPARK: hit spark particle spawned by SpawnHitSpark*.
; Copies 25 struct bytes to HRAM, initializes on state 0 or steps physics, draws with palette $0d.
UpdateHitSpark:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi, hObjZFrac, hObjVelZ
	load_fields hObjVelZHi, hObjCountdown, hSparkIgnoresWalls
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ldh a, [hObjState]
	or a, a
	jr nz, .step
	call InitHitSpark
	cp a, a ; force Z so StepHitSpark is not called twice (InitHitSpark runs it)
.step:
	call nz, StepHitSpark
	ld a, $0d
	call QueueCurrentFrameWithAttributes
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi, hObjZFrac, hObjVelZ
	save_fields hObjVelZHi, hObjCountdown, hSparkIgnoresWalls
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ret

; Hit spark state 0: pick random horizontal velocity (from SineTable) and
; upward Z velocity, set 10-frame lifetime, reject spawns inside solid tiles (except some special types) if hSparkIgnoresWalls == 0,
; and fall through into StepHitSpark.
InitHitSpark:
	ld a, $0a
	ldh [hObjCountdown], a
	; Look up random angle (0..31) in SineTable.
	call Random
	and a, $1f
	add a, LOW(SineTable)
	ld l, a
	ld h, HIGH(SineTable)
	jr nc, .gotSinPtr
	inc h
.gotSinPtr:
	ld a, [hl]
	add a, a
	ldh [hObjVelX], a
	sbc a, a
	ldh [hObjVelXHi], a
	ld a, l
	add a, $08
	and a, $1f
	add a, LOW(SineTable)
	ld l, a
	ld a, [hl]
	add a, a
	ldh [hObjVelY], a
	sbc a, a
	ldh [hObjVelYHi], a
	call Random
	ldh [hObjVelZ], a
	call Random
	and a, $03
	add a, $01
	ldh [hObjVelZHi], a
	xor a, a
	ldh [hObjAngle], a
	ld a, $01
	ldh [hObjState], a
	ldh a, [hSparkIgnoresWalls]
	or a, a
	jr nz, StepHitSpark
	call GetGroundTileType
	or a, a
	jr z, StepHitSpark
	dec a
	jr nz, .checkSlope
	ldh a, [hGroundTile]
	dec a
	cp a, $0a
	jr c, StepHitSpark
	cp a, $28
	jr z, StepHitSpark
.despawn:
	jp StepHitSpark.despawn

.checkSlope:
	dec a
	cp a, $04
	jr nc, .despawn
	ld b, a
	call ClipHorizontalSlope
	jr c, .despawn

; Hit spark active physics step (continued from InitHitSpark): apply gravity (-$a0),
; move with or without wall collision (hSparkIgnoresWalls), bounce off Z = 0, and free on wall hit or timeout.
StepHitSpark:
	ld hl, $ff60 ; constant, gravity (-$a0 in signed 8.8)
	ldh a, [hObjVelZ]
	ld c, a
	ldh a, [hObjVelZHi]
	ld b, a
	add hl, bc
	ld a, l
	ldh [hObjVelZ], a
	ld a, h
	ldh [hObjVelZHi], a
	ldh a, [hSparkIgnoresWalls]
	or a, a
	jr z, .moveWithCollide
	call MoveObjectXYNoCollide
	call UpdateObjectZ
	xor a, a
	ldh [hLastCollisionTile], a
	jr .checkFloor

.moveWithCollide:
	call MoveObjectXYZ
.checkFloor:
	ldh a, [hObjZ]
	bit 7, a
	jr z, .checkLifetime
	ld b, a
	xor a, a
	sub a, b
	ldh [hObjZ], a
	ldh a, [hObjVelZ]
	ld l, a
	ldh a, [hObjVelZHi]
	ld h, a
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
	sra h
	rr l
	ld a, l
	ldh [hObjVelZ], a
	ld a, h
	ldh [hObjVelZHi], a
.checkLifetime:
	ldh a, [hLastCollisionTile]
	or a, a
	jr nz, .despawn
	ldh a, [hObjCountdown]
	dec a
	or a, a
	jr z, .despawn
	ldh [hObjCountdown], a
	ret

.despawn:
	xor a, a
	ldh [hObjList], a
	ret
