; Place TYPE_ROLLING_HAZARD at the center of the cell in hSpawnCellX and hSpawnCellY. C minus $30 selects its direction.
SpawnRollingHazard:
	call AllocateObjectSlot
	ret c
	push bc
	ld [hl], TYPE_ROLLING_HAZARD
	inc l
	ld [hl], ROLLING_HAZARD_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	call AddObjectToList7
	ldh a, [hSpawnCellX]
	ld d, a
	swap a
	and a, $f0
	add a, $08
	ld [hl+], a
	ld a, d
	swap a
	and a, $0f
	ld [hl+], a
	ldh a, [hSpawnCellY]
	ld e, a
	swap a
	and a, $f0
	add a, $08
	ld [hl+], a
	ld a, e
	swap a
	and a, $0f
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld a, l
	add a, $06
	ld l, a
	ld a, $0e
	ld [hl+], a
	ld a, l
	add a, $04
	ld l, a
	pop bc
	ld a, c
	sub a, $30
	ld [hl+], a
	ld hl, RollingHazardPalette
	ld de, wRollingHazardPalette
	jp AllocSpritePalette

; Three colors for the rolling hazard, each red, blue, green.
RollingHazardPalette:
	db $03, $03, $03
	db $0e, $0f, $0e
	db $09, $0a, $09

; Initialization and movement handlers indexed by even state.
RollingHazardStates:
	dw InitRollingHazard
	dw MoveRollingHazard
	ASSERT @ - RollingHazardStates == ROLLING_HAZARD_MOVE + 2

; Dispatch the object at DE and derive its rolling frame from bits 2..5 of X.
UpdateRollingHazard:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi, hObjAngle
	ld hl, .draw
	push hl
	ldh a, [hObjState]
	add a, LOW(RollingHazardStates)
	ld l, a
	ld h, HIGH(RollingHazardStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.draw:
	xor a, a
	ldh [hObjFrame], a
	ld a, [wRollingHazardPalette]
	ldh [hObjAttr], a
	ld a, LOW(SpriteAnimList32Mid + 5 * 3)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList32Mid + 5 * 3)
	ldh [hObjAnimHi], a
	ldh a, [hObjX]
	rra
	rra
	and a, $0f
	ldh [hObjFrame], a
	call QueueCurrentFrame
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi, hObjAngle
	ret

; Start at rest and enter the movement state.
InitRollingHazard:
	xor a, a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ld a, ROLLING_HAZARD_MOVE
	ldh [hObjState], a
	ret

; Move horizontally and bounce off map markers $51..$55. A strike can reverse the roll.
MoveRollingHazard:
	call MoveObjectXYNoCollide
	call GetMapCellPtr
	jp c, .checkStrike
	ld a, [hl+]
	ld c, a
	ld a, [hl]
	ld d, a
	and a, $01
	add a, HIGH(wCellTypes)
	ld b, a
	ld a, [bc]
	or a, a
	jr z, .checkMarker
	push de
	ld b, $01
	call DecMetatileAtObjectPos.apply
	ld a, $08
	rst RstPlaySound
	pop de
.checkMarker:
	ld a, d
	srl a
	cp a, $51
	jr c, .checkStrike
	cp a, $56
	jr nc, .checkStrike
	cp a, $55
	jr z, .reverseSide
	ldh a, [hObjAngle]
	dec a
	jr nz, .snapLeft
.snapRight:
	xor a, a
	ldh [hObjXFrac], a
	ldh a, [hObjX]
	or a, $0f
	inc a
	ldh [hObjX], a
	jr nz, .bounce
	ldh a, [hObjXHi]
	inc a
	ldh [hObjXHi], a
	jr .bounce
.snapLeft:
	ld a, $ff
	ldh [hObjXFrac], a
	ldh a, [hObjX]
	and a, $f0
	dec a
	ldh [hObjX], a
	inc a
	jr nz, .bounce
	ldh a, [hObjXHi]
	dec a
	ldh [hObjXHi], a
	jr .bounce
.reverseSide:
	ldh a, [hObjAngle]
	dec a
	jr z, .snapLeft
	jr .snapRight
.bounce:
	; Reverse half the velocity and discard rebounds smaller than half a pixel per tick.
	ldh a, [hObjVelX]
	ld l, a
	ldh a, [hObjVelXHi]
	ld h, a
	sra h
	rr l
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
	bit 7, h
	jr nz, .negative
	ld a, h
	or a, a
	jr nz, .positive
	ld a, l
	cp a, $80
	jr nc, .positive
	ld l, $00
.positive:
	jr .storeBounce
.negative:
	ld a, h
	inc a
	jr nz, .storeBounce
	ld a, l
	cp a, $80
	jr c, .storeBounce
	ld hl, $0000 ; constant, stop rolling
.storeBounce:
	ld a, l
	ldh [hObjVelX], a
	ld a, h
	ldh [hObjVelXHi], a
	ret
.checkStrike:
	ld b, $ff
	call CheckPlayerInRange
	ldh [hPlayerDist], a
	call DirectionFromQuadrantVector
	ldh [hPlayerAngle], a
	ld b, $0e
	call CheckPlayerAttackHit
	jr c, .checkContact
	ldh a, [hObjAngle]
	dec a
	jr nz, .strikeLeft
	ld a, b
	cp a, $10
	jr nc, .checkContact
	ld a, $08
	ldh [hObjVelX], a
	ld a, $07
	ldh [hObjVelXHi], a
	ret
.strikeLeft:
	ld a, b
	cp a, $10
	jr c, .checkContact
	ld a, $f8
	ldh [hObjVelX], a
	ld a, $f8
	ldh [hObjVelXHi], a
	ret
.checkContact:
	ld b, $10
	call CheckObjHitPlayer
	jr nc, .accelerate
	ldh a, [hObjAngle]
	dec a
	jr nz, .checkRight
	ldh a, [hObjVelXHi]
	cp a, $80
	jr c, .pushLeft
	cp a, $ff
	jr z, .pushLeft
	ld a, [wPlayerState]
	cp a, PLAYER_HURT_START
	call c, QueuePlayerDamage1
.pushLeft:
	ld de, $ffb0 ; constant, left acceleration
	jr .push
.checkRight:
	ldh a, [hObjVelXHi]
	cp a, $80
	jr nc, .pushRight
	or a, a
	jr z, .pushRight
	call QueuePlayerDamage1
.pushRight:
	ld de, $0050 ; constant, right acceleration
.push:
	; Transfer the incoming speed to the player before applying acceleration and drag.
	ldh a, [hObjVelX]
	ld l, a
	ld [wPlayerPushX], a
	ldh a, [hObjVelXHi]
	ld h, a
	ld [wPlayerPushXHi], a
	add hl, de
	ld b, h
	ld c, l
	call ApplyDragEighth
	ld a, c
	ldh [hObjVelX], a
	ld a, b
	ldh [hObjVelXHi], a
	ret
.accelerate:
	ldh a, [hObjAngle]
	dec a
	jr nz, .accelerateRight
	ldh a, [hObjVelX]
	ld l, a
	ldh a, [hObjVelXHi]
	ld h, a
	ld de, $ffb0 ; constant, left acceleration
	add hl, de
	bit 7, h
	jr z, .storeSpeed
	ld a, h
	cp a, $fa
	jr c, .limitLeft
	jr nz, .storeSpeed
	ld a, l
	cp a, $00
	jr nc, .storeSpeed
.limitLeft:
	ld hl, $fa00 ; constant, minimum X velocity
.storeSpeed:
	ld a, l
	ldh [hObjVelX], a
	ld a, h
	ldh [hObjVelXHi], a
	ret
.accelerateRight:
	ldh a, [hObjVelX]
	ld l, a
	ldh a, [hObjVelXHi]
	ld h, a
	ld de, $0050 ; constant, right acceleration
	add hl, de
	bit 7, h
	jr nz, .storeSpeed
	ld a, h
	cp a, $06
	jr c, .storeSpeed
	jr nz, .limitRight
	ld a, l
	cp a, $00
	jr c, .storeSpeed
.limitRight:
	ld hl, $0600 ; constant, maximum X velocity
	jr .storeSpeed
