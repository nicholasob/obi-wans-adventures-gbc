; Center a mine on the map cell and allocate its palette.
SpawnMine:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_MINE
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnCellX]
	swap a
	ld b, a
	and a, $f0
	add a, $08
	ldh [hObjX], a
	ld a, b
	and a, $0f
	ldh [hObjXHi], a
	ldh a, [hSpawnCellY]
	swap a
	ld b, a
	and a, $f0
	add a, $08
	ldh [hObjY], a
	ld a, b
	and a, $0f
	ldh [hObjYHi], a
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	xor a, a
	REPT 3
		ld [hl+], a
	ENDR
	REPT 3
		ld [hl+], a
	ENDR
	ld [hl+], a
	ld a, $08
	ld [hl+], a
	xor a, a
	REPT 4
		inc l
	ENDR
	ld [hl+], a
	ld a, LOW(SpriteAnimList32Mid + 6 * 3)
	ld [hl+], a
	ld a, HIGH(SpriteAnimList32Mid + 6 * 3)
	ld [hl+], a
	ld hl, MinePalette
	ld de, wMinePalette
	jp AllocSpritePalette

; Three red, blue, green triples for the mine.
MinePalette:
	db $08, $06, $08
	db $0f, $0f, $0f
	db $0b, $0b, $0b

; TYPE_MINE. React to bolts and player contact. In motion, count a tile impact and explode.
UpdateMine:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ld b, $08
	call CheckBoltListHit
	jr nc, .move
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	ld b, $0a
	call SpawnHitSparkOffset
.move:
	call MoveObjectXYNoCollide
	ld b, $14
	call CheckObjHitPlayer
	jr nc, .checkState
	ld a, [wPlayerState]
	cp a, PLAYER_VEHICLE_EXPLOSION_START
	jr nc, .checkState
	ld a, PLAYER_VEHICLE_EXPLOSION_START
	ld [wPlayerState], a
	jp SpawnExplosionSfx
.checkState:
	ldh a, [hObjState]
	or a, a
	jp nz, .moving
	ld a, [wMinePalette]
	call QueueCurrentFrameWithAttributes
	ld b, $c8
	call CheckPlayerInRange
	ldh [hPlayerDist], a
	pop hl
	push hl
	call UpdateAimTarget
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ret
.moving:
	ldh a, [hObjVelX]
	add a, $80
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, $00
	ldh [hObjVelXHi], a
	call ApplyDragBothQuarter
	call GetGroundTileType
	or a, a
	jr z, .draw
	ldh a, [hGroundCell]
	and a, $fe
	jr z, .explode
	rra
	dec a
	dec a
	add a, LOW(wRoomCounters)
	ld l, a
	ld h, HIGH(wRoomCounters)
	inc [hl]
	jr nz, .explode
	dec [hl]
.explode:
	jp SpawnExplosionSfx
.draw:
	ld a, [wMinePalette]
	call QueueCurrentFrameWithAttributes
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ret

; Unreferenced. Draw a marker and accelerate along one of eight exact joypad directions.
SteerObjectWithPad:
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
	ld a, [wJoypadHeld]
	bit B_PAD_A, a
	jr nz, .direction
.direction:
	ld hl, 0 ; constant, steering increment
	ld d, h
	ld e, l
	ld b, a
	cp a, PAD_LEFT
	jr nz, .upLeft
	ld hl, -128 ; constant, steering increment
	jr .accelerate
.upLeft:
	cp a, PAD_UP | PAD_LEFT
	jr nz, .up
	ld hl, -90 ; constant, steering increment
	ld d, h
	ld e, l
	jr .accelerate
.up:
	cp a, PAD_UP
	jr nz, .upRight
	ld de, -128 ; constant, steering increment
	jr .accelerate
.upRight:
	cp a, PAD_UP | PAD_RIGHT
	jr nz, .right
	ld de, -90 ; constant, steering increment
	ld hl, 90 ; constant, steering increment
	jr .accelerate
.right:
	cp a, PAD_RIGHT
	jr nz, .downRight
	ld hl, 128 ; constant, steering increment
	jr .accelerate
.downRight:
	cp a, PAD_DOWN | PAD_RIGHT
	jr nz, .down
	ld hl, 90 ; constant, steering increment
	ld d, h
	ld e, l
	jr .accelerate
.down:
	cp a, PAD_DOWN
	jr nz, .downLeft
	ld de, 128 ; constant, steering increment
	jr .accelerate
.downLeft:
	cp a, PAD_DOWN | PAD_LEFT
	jr nz, .accelerate
	ld de, 90 ; constant, steering increment
	ld hl, -90 ; constant, steering increment
.accelerate:
	ldh a, [hObjVelX]
	add a, l
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, h
	ldh [hObjVelXHi], a
	ldh a, [hObjVelY]
	add a, e
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	adc a, d
	ldh [hObjVelYHi], a
	call ApplyDragBothEighth
	jp MoveObjectXY
