; The four bolt handlers, in the order of the BOLT_ states.
BoltStates:
	dw InitBolt
	dw FlyBolt
	dw RemoveBolt
	dw UnlinkAndResumeBolt
	ASSERT @ - BoltStates == BOLT_UNLINK + 2
	db 0 ; skipped by the angle lookup

; Signed X,Y displacement for each of 32 bolt directions.
BoltOffsets:
	db 0, 3
	db 1, 2
	db 2, 2
	db 3, 2
	db 4, 2
	db 4, 1
	db 5, 1
	db 5, 0
	db 6, 0
	db 5, 0
	db 5, -1
	db 4, -1
	db 4, -2
	db 3, -2
	db 2, -2
	db 1, -2
	db 0, -3
	db -1, -2
	db -2, -2
	db -3, -2
	db -4, -2
	db -4, -1
	db -5, -1
	db -5, 0
	db -6, 0
	db -5, 0
	db -5, 1
	db -4, 1
	db -4, 2
	db -3, 2
	db -2, 2
	db -1, 2

; Load the projectile at DE, run its state handler and save its 27 working bytes.
UpdateBolt:
	; hObjCountdown counts down flight time. hObjFrameTableHi prevents a second deflection.
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	load_fields hObjPrev, hObjPrevHi, hObjNext, hObjNextHi, hObjAttr, hObjCountdown, hObjFrameTableHi
	ld hl, .save
	push hl
	ldh a, [hObjState]
	add a, LOW(BoltStates)
	ld l, a
	ld h, HIGH(BoltStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.save:
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	save_fields hObjPrev, hObjPrevHi, hObjNext, hObjNextHi, hObjAttr, hObjCountdown, hObjFrameTableHi
	ret

; Set the flight angle and sprite, check for deflection and advance past the muzzle.
InitBolt:
	call UpdateObjectAngle
	ld b, $2a
	call SetDirectionAnim32
	xor a, a
	ldh [hObjFrameTableHi], a
	ld a, [wAttackActive]
	or a, a
	jr z, .checkPlayer
	ld b, $14
	call CheckPlayerInRange
	ld [hPlayerDist], a
	call DirectionFromQuadrantVector
	ld [hPlayerAngle], a
	call TryParryBolt
.checkPlayer:
	ldh a, [hObjAttr]
	cp a, $0f
	jr z, .advance
	ld a, [wLevel]
	cp a, LEVEL_VEHICLE
	ld b, $04
	jr nz, .hitTest
	ld b, $08
.hitTest:
	call CheckObjHitPlayer
	jr nc, .advance
	call CheckSaberBlockOrDamage
	jr c, RemoveBolt
	cp a, $02
	push af
	call z, TurnBoltAside
	pop af
	cp a, $01
	call z, ReflectBolt
.advance:
	call OffsetBolt
	ld a, BOLT_FLY
	ldh [hObjState], a
	jr RemoveBolt.checkGround

; Enter the flying state and process its first tick immediately.
ResumeBolt:
	ld a, BOLT_FLY
	ldh [hObjState], a

; Draw the bolt and count down its remaining lifetime.
FlyBolt:
	call QueueCurrentFrame
	ldh a, [hObjCountdown]
	dec a
	jr nz, RemoveBolt.continueFlight

; Release the slot and unlink the bolt. The flight path below also ends here on impact.
RemoveBolt:
	xor a, a
	ldh [hObjList], a
	jp RemoveFromBoltList

.continueFlight:
	ldh [hObjCountdown], a
	ld a, [wAttackActive]
	or a, a
	jr z, .checkPlayer
	ld b, $14
	call CheckPlayerInRange
	ld [hPlayerDist], a
	call DirectionFromQuadrantVector
	ld [hPlayerAngle], a
	call TryParryBolt
.checkPlayer:
	ldh a, [hObjAttr]
	cp a, $0f
	jr z, .move
	ld a, [wLevel]
	cp a, LEVEL_VEHICLE
	ld b, $04
	jr nz, .hitTest
	ld b, $08
.hitTest:
	call CheckObjHitPlayer
	jr nc, .move
	call CheckSaberBlockOrDamage
	jr c, RemoveBolt
	cp a, $02
	push af
	call z, TurnBoltAside
	pop af
	cp a, $01
	call z, ReflectBolt
.move:
	call MoveObjectXYNoCollide
.checkGround:
	call GetGroundTileType
	or a, a
	jr z, .done
	dec a
	jr nz, .checkSlope
	ldh a, [hGroundTile]
	dec a
	cp a, $0a
	jr c, .done
	sub a, $28
	jr z, .done
	dec a
	jr z, .done
.impact:
	ld b, $00
	call SpawnHitSparkOffset
	jr RemoveBolt

.checkSlope:
	dec a
	cp a, $04
	jr nc, .impact
	ld b, a
	call ClipHorizontalSlope
	jr c, .impact
.done:
	ret

; Compare player distance and angle against the active attack and reflect a close bolt in its arc.
TryParryBolt:
	ld b, $04
	ldh a, [hObjFrameTableHi]
	or a, a
	ret nz
	ld a, [wAttackActive]
	or a, a
	scf
	ret z
	ld a, [hPlayerDist]
	sub a, $08
	jr c, .near
	cp a, b
	ccf
	ret c
.near:
	ld a, [hPlayerAngle]
	ld b, a
	ld a, [wAttackHitAngleDiff]
	ld c, a
	ld a, [wPlayerAngle]
	sub a, b
	jr nc, .magnitude
	cpl
	inc a
.magnitude:
	cp a, c
	jr nc, .testArc
	ld [wAttackHitAngleDiff], a
	ldh a, [hObjAngle]
	xor a, $10
	ld [wAttackHitAngle], a
.testArc:
	ld a, [wPlayerAngle]
	add a, $05
	sub a, b
	and a, $1f
	cp a, $0b
	ccf
	ret c
	ld a, [wAttackActive]
	ld c, a
	xor a, a
	ld [wAttackActive], a

; Reverse both velocity components or bias the return angle by the player animation position.
ReflectBolt:
	ldh a, [hObjFrameTableHi]
	or a, a
	ret nz
	inc a
	ldh [hObjFrameTableHi], a
	ld a, $46
	rst RstPlaySound
	ld a, [wPlayerAnimPos]
	sub a, $03
	jr z, .reverse
	ld b, a
	ldh a, [hObjAngle]
	add a, b
	add a, $10
	and a, $1f
	ldh [hObjAngle], a
	add a, a
	add a, LOW(BoltSinTable)
	ld l, a
	ld h, HIGH(BoltSinTable)
	jr nc, .readX
	inc h
.readX:
	ld a, [hl+]
	ldh [hObjVelX], a
	ld a, [hl]
	ldh [hObjVelXHi], a
	ldh a, [hObjAngle]
	add a, $08
	and a, $1f
	add a, a
	add a, LOW(BoltSinTable)
	ld l, a
	ld h, HIGH(BoltSinTable)
	jr nc, .readY
	inc h
.readY:
	ld a, [hl+]
	ldh [hObjVelY], a
	ld a, [hl]
	ldh [hObjVelYHi], a
	ld b, $2a
	call SetDirectionAnim32
	jp OffsetBolt

.reverse:
	ldh a, [hObjVelX]
	ld l, a
	ldh a, [hObjVelXHi]
	ld h, a
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
	ld a, l
	ldh [hObjVelX], a
	ld a, h
	ldh [hObjVelXHi], a
	ldh a, [hObjVelY]
	ld l, a
	ldh a, [hObjVelYHi]
	ld h, a
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
	ld a, l
	ldh [hObjVelY], a
	ld a, h
	ldh [hObjVelYHi], a
	ldh a, [hObjAngle]
	xor a, $10
	ldh [hObjAngle], a
	ld b, $2a
	call SetDirectionAnim32
	call OffsetBolt
	ret

; Rotate velocity a quarter turn according to the bolt's Y relative to the player.
TurnBoltAside:
	ldh a, [hObjFrameTableHi]
	or a, a
	ret nz
	ldh a, [hObjY]
	ld l, a
	ldh a, [hObjYHi]
	ld h, a
	ld a, [wPlayerY]
	ld c, a
	ld a, [wPlayerYHi]
	ld b, a
	call CompareHlBc
	jr nc, .belowPlayer
	inc a
	ldh [hObjFrameTableHi], a
	ldh a, [hObjVelY]
	ld l, a
	ldh a, [hObjVelYHi]
	ld h, a
	ldh a, [hObjVelX]
	cpl
	inc a
	ldh [hObjVelY], a
	ldh a, [hObjVelXHi]
	jr z, .negateX
	dec a
.negateX:
	cpl
	ldh [hObjVelYHi], a
	ld a, l
	ldh [hObjVelX], a
	ld a, h
	ldh [hObjVelXHi], a
	call UpdateObjectAngle
	ld b, $2a
	call SetDirectionAnim16
	jp MoveObjectXY

.belowPlayer:
	inc a
	ldh [hObjFrameTableHi], a
	ldh a, [hObjVelX]
	ld l, a
	ldh a, [hObjVelXHi]
	ld h, a
	ldh a, [hObjVelY]
	cpl
	inc a
	ldh [hObjVelX], a
	ldh a, [hObjVelYHi]
	jr z, .negateY
	dec a
.negateY:
	cpl
	ldh [hObjVelXHi], a
	ld a, l
	ldh [hObjVelY], a
	ld a, h
	ldh [hObjVelYHi], a
	call UpdateObjectAngle
	ld b, $2a
	call SetDirectionAnim16
	jp MoveObjectXY

; Advance the projectile by one signed displacement pair for its angle.
OffsetBolt:
	ldh a, [hObjAngle]
	add a, a
	add a, LOW(BoltOffsets)
	ld e, a
	ld d, HIGH(BoltOffsets)
	jr nc, .readOffset
	inc d
.readOffset:
	ld a, [de]
	ld c, a
	rla
	sbc a, a
	ld b, a
	ldh a, [hObjX]
	add a, c
	ldh [hObjX], a
	ldh a, [hObjXHi]
	adc a, b
	ldh [hObjXHi], a
	inc e
	ld a, [de]
	ld c, a
	rla
	sbc a, a
	ld b, a
	ldh a, [hObjY]
	add a, c
	ldh [hObjY], a
	ldh a, [hObjYHi]
	adc a, b
	ldh [hObjYHi], a
	ret

; State BOLT_UNLINK: remove the bolt from the active list, then resume the flight.
UnlinkAndResumeBolt:
	call RemoveFromBoltList
	jp ResumeBolt
