; Rise from ground level then loop from index fourteen while awaiting input.
LiftHeights:
	db $00, $00, $01, $01, $02, $02, $03, $03, $04, $04, $05, $05, $06, $06, $07, $07
	db $08, $08, $09, $09, $09, $0a, $0a, $0a, $0a, $09, $09, $09, $08, $08, $07, $07
	db $ff

; Six handlers indexed by the even state of the movable object.
LiftedObjectStates:
	dw ClearRoomTransitionCells.markGroundTileAndInc
	dw TargetLiftedObject
	dw StartObjectLift
	dw ControlLiftedObject
	dw SlideLiftedObject
	dw BounceLiftedObject
	ASSERT @ - LiftedObjectStates == LIFTED_OBJECT_BOUNCE + 2

; TYPE_LIFTED_OBJECT. Draw the object at DE and its shadow, then handle selection and movement.
UpdateLiftedObject:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ld b, $c8
	call CheckPlayerInRange
	ldh [hPlayerDist], a
	call DirectionFromQuadrantVector
	ldh [hPlayerAngle], a
	ldh a, [hObjZ]
	or a, a
	jr z, .drawObject
	push af
	ld de, SpriteAnimList32Mid
	xor a, a
	ldh [hObjZ], a
	ld b, $04
	ld a, $0d
	call QueueWorldFrameWithAttributes
	pop af
	ldh [hObjZ], a
.drawObject:
	ld de, SpriteAnimList32 + 16 * 3
	ld a, [wFallingHazardPalette]
	call QueueCurrentFrameWithDescriptor
	ldh a, [hObjState]
	bit 7, a
	jr z, .dispatch
	and a, $7f
	cp a, LIFTED_OBJECT_WAIT
	jr nz, .release
	call StartObjectLift
	jr .dispatch
.release:
	ldh [hObjState], a
	ld a, PLAYER_WALK
	ld [wPlayerState], a
.dispatch:
	ld hl, .save
	push hl
	ldh a, [hObjState]
	add a, LOW(LiftedObjectStates)
	ld l, a
	ld h, HIGH(LiftedObjectStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.save:
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ret

; Pass the saved object pointer to the targeting code without disturbing the return address.
TargetLiftedObject:
	pop de
	pop hl
	push hl
	push de
	jp UpdateAimTarget

; Begin lifting and update the underlying map cell.
StartObjectLift:
	ld a, $ff
	ldh [hObjAnimPos], a
	xor a, a
	ldh [hObjAnimFrac], a
	ld a, LIFTED_OBJECT_CONTROL
	ldh [hObjState], a
	call DecMetatileAtObjectPos

; Bob above the ground. A direction launches the object, while a button drops it.
ControlLiftedObject:
	ldh a, [hObjAnimPos]
	inc a
.lookup:
	ldh [hObjAnimPos], a
	add a, LOW(LiftHeights)
	ld l, a
	ld h, HIGH(LiftHeights)
	ld a, [hl]
	cp a, $ff
	jr nz, .setHeight
	ld a, $0e
	jr .lookup
.setHeight:
	ldh [hObjZ], a
	cp a, $07
	ret c
	ldh a, [hObjAnimFrac]
	add a, $0c
	ldh [hObjAnimFrac], a
	rla
	jr c, .readInput
	ldh a, [hObjZ]
	push af
	ld a, $12
	ldh [hObjZ], a
	ld b, $00
	ld a, $0d
	ld de, SpriteAnimList32Mid + 3 * 3
	call QueueWorldFrameWithAttributes
	pop af
	ldh [hObjZ], a
.readInput:
	ld a, [wJoypadPressed]
	ld b, a
	and a, PAD_A | PAD_B | PAD_SELECT
	jp nz, DropLiftedObject
	ld a, b
	and a, PAD_CTRL_PAD
	ret z
	bit B_PAD_LEFT, a
	jr z, .right
	ld a, $00
	ldh [hObjVelX], a
	ld a, $fa
	ldh [hObjVelXHi], a
	ld a, $03
	jr .launch
.right:
	bit B_PAD_RIGHT, a
	jr z, .up
	ld a, $00
	ldh [hObjVelX], a
	ld a, $06
	ldh [hObjVelXHi], a
	ld a, $01
	jr .launch
.up:
	bit B_PAD_UP, a
	jr z, .down
	ld a, $00
	ldh [hObjVelY], a
	ld a, $fa
	ldh [hObjVelYHi], a
	ld a, $02
	jr .launch
.down:
	bit B_PAD_DOWN, a
	jr z, .launch
	ld a, $00
	ldh [hObjVelY], a
	ld a, $06
	ldh [hObjVelYHi], a
	xor a, a
.launch:
	ldh [hObjAngle], a
	ld a, LIFTED_OBJECT_SLIDE
	ldh [hObjState], a
	ret

; Test movement eight pixels ahead. On tile $1c process the adjacent cell and retire.
SlideLiftedObject:
	ldh a, [hObjAngle]
	ld b, a
	or a, a
	jr nz, .offsetRight
	ldh a, [hObjY]
	add a, $08
	ldh [hObjY], a
	ldh a, [hObjYHi]
	adc a, $00
	ldh [hObjYHi], a
.offsetRight:
	dec b
	jr nz, .offsetUp
	ldh a, [hObjX]
	add a, $08
	ldh [hObjX], a
	ldh a, [hObjXHi]
	adc a, $00
	ldh [hObjXHi], a
.offsetUp:
	dec b
	jr nz, .offsetLeft
	ldh a, [hObjY]
	add a, $f8
	ldh [hObjY], a
	ldh a, [hObjYHi]
	adc a, $ff
	ldh [hObjYHi], a
.offsetLeft:
	dec b
	jr nz, .move
	ldh a, [hObjX]
	add a, $f8
	ldh [hObjX], a
	ldh a, [hObjXHi]
	adc a, $ff
	ldh [hObjXHi], a
.move:
	call MoveObjectXY
	; Take the eight pixels back. Direction: 0 down, 1 right, 2 up, 3 left.
	ldh a, [hObjAngle]
	ld b, a
	or a, a
	jr nz, .undoRight
	ldh a, [hObjY]
	sub a, $08
	ldh [hObjY], a
	ldh a, [hObjYHi]
	sbc a, $00
	ldh [hObjYHi], a
.undoRight:
	dec b
	jr nz, .undoUp
	ldh a, [hObjX]
	sub a, $08
	ldh [hObjX], a
	ldh a, [hObjXHi]
	sbc a, $00
	ldh [hObjXHi], a
.undoUp:
	dec b
	jr nz, .undoLeft
	ldh a, [hObjY]
	sub a, $f8
	ldh [hObjY], a
	ldh a, [hObjYHi]
	sbc a, $ff
	ldh [hObjYHi], a
.undoLeft:
	dec b
	jr nz, .collision
	ldh a, [hObjX]
	sub a, $f8
	ldh [hObjX], a
	ldh a, [hObjXHi]
	sbc a, $ff
	ldh [hObjXHi], a
.collision:
	ldh a, [hLastCollisionTile]
	or a, a
	ret z
	; Only tile $1c takes the object, every other obstacle stops it.
	cp a, $1c
	jr nz, DropLiftedObject
	ld a, BANK(wMapRowPointers)
	ldh [rWBK], a
	ldh a, [hObjX]
	swap a
	and a, $0f
	ld c, a
	ldh a, [hObjXHi]
	swap a
	and a, $f0
	or a, c
	ld h, a
	ldh a, [hObjY]
	swap a
	and a, $0f
	ld c, a
	ldh a, [hObjYHi]
	swap a
	and a, $f0
	or a, c
	ld l, a
	ldh a, [hObjAngle]
	ld b, a
	or a, a
	jr nz, .right
	inc l
.right:
	dec b
	jr nz, .up
	inc h
.up:
	dec b
	jr nz, .left
	dec l
.left:
	dec b
	jr nz, .adjacentCell
	dec h
.adjacentCell:
	ld a, h
	ldh [hObjCellX], a
	ld a, l
	ldh [hObjCellY], a
	ld e, h
	rl l
	ld h, HIGH(wMapRowPointers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld d, $00
	add hl, de
	add hl, de
	inc l
	ld a, [hl]
	srl a
	dec a
	cp a, $20
	jr nc, .trigger
	dec a
	add a, LOW(wRoomCounters)
	ld l, a
	ld h, HIGH(wRoomCounters)
	inc [hl]
	jr .remove
.trigger:
	call IncMetatileAtCursor
.remove:
	xor a, a
	ldh [hObjList], a

; Release control and reuse Y velocity and fraction for vertical motion.
DropLiftedObject:
	ld a, LIFTED_OBJECT_BOUNCE
	ldh [hObjState], a
	ld a, PLAYER_WALK
	ld [wPlayerState], a
	xor a, a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjYFrac], a
	ret

; Halve the rebound speed, settle on small impacts and kill a player in the same cell (state PLAYER_DEATH_START).
BounceLiftedObject:
	ldh a, [hObjVelY]
	add a, $9c
	ld c, a
	ldh a, [hObjVelYHi]
	adc a, $ff
	ld b, a
	ldh a, [hObjYFrac]
	ld l, a
	ldh a, [hObjZ]
	ld h, a
	add hl, bc
	bit 7, h
	jr z, .apply
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
	jr nz, .bounce
	ld a, l
	cp a, $40
	jr nc, .bounce
	call ClearRoomTransitionCells.markGroundTileAndInc
	ld bc, 0 ; constant, stop bouncing
	ld h, b
	ld l, c
	jr .apply
.bounce:
	xor a, a
	sub a, c
	ld c, a
	ld a, $00
	sbc a, b
	ld b, a
	sra b
	rr c
.apply:
	ld a, c
	ldh [hObjVelY], a
	ld a, b
	ldh [hObjVelYHi], a
	ld a, l
	ldh [hObjYFrac], a
	ld a, h
	ldh [hObjZ], a
	ld a, [wPlayerState]
	cp a, PLAYER_FROZEN
	jr nc, .target
	ld hl, wPlayerX
	ldh a, [hObjX]
	xor a, [hl]
	and a, $f0
	ret nz
	inc l
	ldh a, [hObjXHi]
	xor a, [hl]
	jr nz, .target
	inc l
	ldh a, [hObjY]
	xor a, [hl]
	and a, $f0
	ret nz
	inc l
	ldh a, [hObjYHi]
	xor a, [hl]
	jr nz, .target
	ld a, $17
	rst RstPlaySound
	ld a, PLAYER_DEATH_START
	ld [wPlayerState], a
.target:
	pop de
	pop hl
	push hl
	push de
	jp UpdateAimTarget
