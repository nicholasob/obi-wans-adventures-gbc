; Link a TYPE_STAP_DROID battle droid on a STAP to list hSpawnParam3 with waypoint hSpawnParam1 and speed hSpawnParam2.
SpawnStapDroid:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_STAP_DROID
	inc l
	ld [hl], STAP_DROID_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnParam3]
	call AddObjectToList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	ld a, l
	add a, $12
	ld l, a
	ldh a, [hSpawnParam1]
	ld [hl+], a
	ldh a, [hSpawnParam2]
	ld [hl+], a
	xor a, a
	ld [hl], a
	ld hl, StapRiderPalette
	ld de, wBattleDroidPalette
	call AllocSpritePalette
	ld hl, StapPalette
	ld de, wStapPalette
	jp AllocSpritePalette

; Three red, blue, green triples for the battle droid on top.
StapRiderPalette:
	db 10, 9, 8
	db 30, 30, 28
	db 22, 21, 19

; Three red, blue, green triples for the STAP below.
StapPalette:
	db 4, 3, 2
	db 25, 24, 21
	db 16, 15, 13

; State offsets in steps of two select a handler returning to the drawing code.
StapDroidStates:
	dw InitStapDroid
	dw StapDroidPatrol
	dw StapDroidBurst
	dw StapDroidCoast
	dw StapDroidBrake
	dw StapDroidWait
	ASSERT @ - StapDroidStates == STAP_DROID_WAIT + 2

; Frame sequence for a burst. Normal difficulty starts at index three.
StapDroidBurstFrames:
	ds 8, 0
	db $ff

; Single frame and end marker for the coasting state.
StapDroidCoastFrames:
	db 0, $ff

; Unreferenced. Same two bytes as the coasting animation.
StapDroidSpareFrames:
	db 0, $ff

; Dispatch the object at DE and draw the STAP and its droid while it has health.
UpdateStapDroid:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	load_fields hObjSpeed, hObjSteerTimer, hObjVar1, hObjVar2, hObjVar3
	call UpdatePlayerTarget
	ld hl, .draw
	push hl
	ldh a, [hObjState]
	add a, LOW(StapDroidStates)
	ld l, a
	ld h, HIGH(StapDroidStates)
	jr nc, .dispatch
	inc h
.dispatch:
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.draw:
	ldh a, [hObjVar3] ; health
	or a, a
	jp z, StapDroidCoast.destroy
	ld a, [wStapPalette]
	call QueueCurrentFrameWithAttributes
	ldh a, [hObjAnim]
	add a, $18
	ld e, a
	ldh a, [hObjAnimHi]
	adc a, $00
	ld d, a
	ld a, [wBattleDroidPalette]
	call QueueCurrentFrameWithDescriptor
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	save_fields hObjSpeed, hObjSteerTimer, hObjVar1, hObjVar2, hObjVar3
	ret

; Start with six health, no cooldown and zero velocity.
InitStapDroid:
	xor a, a
	ldh [hObjVar2], a
	ldh [hObjVar1], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjAngle], a
	ld a, $06
	ldh [hObjVar3], a
.resume:
	ld a, STAP_DROID_PATROL
	ldh [hObjState], a
	ld b, $36
	call SetDirectionAnim8
	xor a, a
	ldh [hObjFrame], a
	ret

; Follow waypoints and brake for a burst when close, visible and ready.
StapDroidPatrol:
	call MoveObjectXYNoCollide
	call FollowWaypoint
	ldh a, [hObjVar2] ; burst cooldown
	or a, a
	jr z, .checkRange
	dec a
	ldh [hObjVar2], a
.checkRange:
	call IsObjOnScreen
	jr nc, .steer
	ld a, $01
	ld [wPlayerSoundRequested], a
	ldh a, [hObjVar2] ; burst cooldown
	or a, a
	jr nz, .steer
	ldh a, [hPlayerDist]
	cp a, $40
	jp c, StapDroidCoast.brake
.steer:
	call UpdateObjectAngle
	ld b, $36
	jp SetDirectionAnim8

.fire:
	ldh a, [hPlayerAngle]
	rra
	inc a
	rra
	and a, $07
	add a, a
	add a, LOW(StapDroidMuzzleOffsets)
	ld h, HIGH(StapDroidMuzzleOffsets)
	jr nc, .readOffset
	inc h
.readOffset:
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
	ldh a, [hObjZ]
	add a, $0e
	ldh [hSpawnZ], a
	ld a, $05
	rst RstPlaySound
	ld hl, wPlayerX
	call GetNextPosDistanceAndDir
	ld c, $0e
	jp SpawnAimedBolt

; Return carry if neither a bolt nor a close attack hit. Mark a colliding bolt spent.
CheckStapDroidHit:
	ld b, $02
	call CheckBoltListHit
	jr c, .boltHit
	ld b, $04
	call CheckPlayerAttackHit
	ret c
	call DamageStapDroid
	or a, a
	ret

.boltHit:
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	call DamageStapDroid
	or a, a
	ret

; Emit a spark, lose one health and return to patrol.
DamageStapDroid:
	ld b, $0a
	call SpawnHitSparkOffset
	ldh a, [hObjVar3]
	dec a
	ldh [hObjVar3], a
	jp InitStapDroid.resume

; Check for damage and drift until the short animation ends.
StapDroidCoast:
	call CheckStapDroidHit
	ret nc
	call MoveObjectXYNoCollide
	ld hl, $0040 ; constant, quarter frame
	ld de, StapDroidCoastFrames
	call AdvanceAnimFrame
	ret c
	jp InitStapDroid.resume

.destroy:
	call RemoveObjectFromList
	call RecordMapObjectRemoval
	jp SpawnExplosionSfx

.brake:
	ld a, STAP_DROID_BRAKE
	ldh [hObjState], a
	ret

; Face the player while slowing down, then start a burst with a forty-tick cooldown.
StapDroidBrake:
	call MoveObjectXYNoCollide
	call ApplyDragBothQuarter
	call CheckStapDroidHit
	ldh a, [hPlayerAngle]
	xor a, $10
	ldh [hObjAngle], a
	ld b, $36
	call SetDirectionAnim8
	ld hl, hObjVelX
	ld a, [hl+]
	or a, [hl]
	inc l
	or a, [hl]
	inc l
	or a, [hl]
	ret nz
	ld a, $28
	ldh [hObjVar2], a
	ld a, STAP_DROID_BURST
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [StapDroidBurstFrames]
	ldh [hObjFrame], a
	ld a, [wDifficulty]
	or a, a
	ret nz
	ld a, $03
	ldh [hObjAnimPos], a
	ret

; Fire on even animation positions while visible, then resume patrol.
StapDroidBurst:
	call CheckStapDroidHit
	ld hl, $0100 ; constant, one frame
	ld de, StapDroidBurstFrames
	call AdvanceAnimFrame
	jp nc, InitStapDroid.resume
	ldh a, [hObjAnimPos]
	and a, $01
	ret nz
	call IsObjOnScreen
	ret nc
	jp StapDroidPatrol.fire

; Check hits and resume patrol when the timer expires.
StapDroidWait:
	call CheckStapDroidHit
	ldh a, [hObjVar2]
	dec a
	ldh [hObjVar2], a
	ret nz
	ld a, $28
	ldh [hObjVar2], a
	jp InitStapDroid.resume

; Signed X,Y offsets for eight directions starting at up.
StapDroidMuzzleOffsets:
	db 0, -4
	db -5, -2
	db -8, 0
	db -5, 2
	db 0, 4
	db 5, 2
	db 8, 0
	db 5, -2
