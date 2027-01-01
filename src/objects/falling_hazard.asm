; Extra spawn. Store the center, spread, initial delay and repeat period from hSpawnParam1 through hSpawnParam3.
SpawnFallingHazardEmitter:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_HAZARD_EMITTER
	inc l
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ld [hl], $04
	inc l
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hSpawnParam1, hSpawnParam2, hSpawnParam3
	ld a, $04
	ld [hl+], a
	ld hl, FallingHazardPalette
	ld de, wFallingHazardPalette
	jp AllocSpritePalette

; Three red, blue, green triples for the falling hazard and its fragments.
FallingHazardPalette:
	db $08, $03, $07
	db $15, $08, $12
	db $10, $05, $0d

; TYPE_HAZARD_EMITTER. Every fourth tick count down to the next drop. DE points to the emitter.
UpdateFallingHazardEmitter:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hHazardTick
	load_fields hObjX, hObjXHi, hObjY, hObjYHi
	load_fields hObjPushRadius, hObjVar2, hObjRate, hHazardIdleTimer
	ld hl, hHazardTick
	dec [hl]
	jr nz, .save
	ld [hl], $04
	ld l, LOW(hObjVar2)
	dec [hl]
	jr nz, .secondaryTimer
	ldh a, [hObjRate]
	ld [hl], a
	call SpawnFallingHazard
.secondaryTimer:
	ld hl, hHazardIdleTimer
	dec [hl]
	jr nz, .save
	call Random
	and a, $07
	add a, $04
	ldh [hHazardIdleTimer], a
.save:
	pop hl
	save_fields hObjType, hObjState, hObjList, hHazardTick
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	save_fields hObjPushRadius, hObjVar2, hObjRate, hHazardIdleTimer
	ret

; Write two independently scattered coordinates around the emitter to HL and advance HL.
WriteScatteredPosition:
	call RandomEmitterOffset
	ldh a, [hObjX]
	add a, c
	ld [hl+], a
	ldh a, [hObjXHi]
	adc a, b
	ld [hl+], a
	call RandomEmitterOffset
	ldh a, [hObjY]
	add a, c
	ld [hl+], a
	ldh a, [hObjYHi]
	adc a, b
	ld [hl+], a
	ret

; Return a signed offset in BC from minus the spread through spread minus one.
RandomEmitterOffset:
	push hl
	call Random
	ldh a, [hObjPushRadius]
	ld b, a
	add a, a
	ld c, a
	call DivideHlByC
	pop hl
	sub a, b
	ld c, a
	sbc a, a
	ld b, a
	ret

; Eight frame indices followed by the animation terminator.
FallingDebrisFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $ff

; Unreferenced. Drop a single fragment from height 100 near the emitter.
SpawnFallingFragment:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_FALLING_FRAGMENT
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	call WriteScatteredPosition
	ld a, $64
	ld [hl+], a
	ret

; TYPE_FALLING_FRAGMENT. Update and draw the fragment at DE, including its first tick.
UpdateBouncingFragment:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi, hObjZFrac, hObjVelZ
	load_fields hObjVelZHi, hObjCountdown, hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos
	load_fields hObjAngle
	ldh a, [hObjState]
	or a, a
	call z, InitFallingFragment
	call BounceFragment
	ld a, [wFallingHazardPalette]
	ldh [hObjAttr], a
	call QueueCurrentFrame
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi, hObjZFrac, hObjVelZ
	save_fields hObjVelZHi, hObjCountdown, hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos
	save_fields hObjAngle
	ret

; Start a fragment at rest. Impact fragments skip this state.
InitFallingFragment:
	ld a, $01
	ldh [hObjState], a
	xor a, a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelZ], a
	ldh [hObjVelZHi], a
	ldh [hObjCountdown], a
	ld a, LOW(SpriteAnimList32 + 17 * 3)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList32 + 17 * 3)
	ldh [hObjAnimHi], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [FallingDebrisFrames]
	ldh [hObjFrame], a
	ret

; Accelerate downward and reverse a quarter of the vertical speed on impact.
BounceFragment:
	ld hl, $0080 ; constant, animation rate
	ld de, FallingDebrisFrames
	call AdvanceAnimFrame
	ld hl, -16 ; constant, vertical acceleration
	ldh a, [hObjVelZ]
	ld c, a
	ldh a, [hObjVelZHi]
	ld b, a
	add hl, bc
	ld a, l
	ldh [hObjVelZ], a
	ld a, h
	ldh [hObjVelZHi], a
	call MoveObjectXYZ
	ldh a, [hObjZ]
	bit 7, a
	jr z, .tickLifetime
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
	REPT 2
		sra h
		rr l
	ENDR
	ld a, l
	ldh [hObjVelZ], a
	ld a, h
	ldh [hObjVelZHi], a
	ldh a, [hObjState]
	cp a, $02
	jr z, .tickLifetime
	ld a, $02
	ldh [hObjState], a
	call Random
	and a, $1f
	ld l, a
	ld h, HIGH(SetLanePattern + $1c) ; The original reads instruction bytes as velocities.
	ld a, [hl]
	ldh [hObjVelX], a
	rla
	sbc a, a
	ldh [hObjVelXHi], a
	ld a, l
	add a, $08
	and a, $1f
	ld l, a
	ld a, [hl]
	ldh [hObjVelY], a
	rla
	sbc a, a
	ldh [hObjVelYHi], a
	ld a, $0a
	ldh [hObjCountdown], a
.tickLifetime:
	ld hl, hObjCountdown
	dec [hl]
	ret nz
	xor a, a
	ldh [hObjList], a
	ret

; Drop a hazard from height 100 at a random point near the emitter.
SpawnFallingHazard:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_FALLING_HAZARD
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	call WriteScatteredPosition
	ld a, $64
	ld [hl+], a
	ret

; TYPE_FALLING_HAZARD. Draw the falling object at DE and a shadow sized by height.
UpdateFallingHazard:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi, hObjZFrac, hObjVelZ
	load_fields hObjVelZHi, hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ldh a, [hObjState]
	or a, a
	call z, InitFallingHazard
	call DropHazard
	ld a, [wFallingHazardPalette]
	ldh [hObjAttr], a
	call QueueCurrentFrame
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi, hObjZFrac, hObjVelZ
	save_fields hObjVelZHi, hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ldh a, [hObjZ]
	cpl
	add a, $64
	REPT 4
		srl a
	ENDR
	cp a, $04
	jr c, .drawMarker
	ld a, $04
.drawMarker:
	ldh [hObjFrame], a
	ld a, LOW(SpriteAnimList32Mid)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList32Mid)
	ldh [hObjAnimHi], a
	xor a, a
	ldh [hObjZ], a
	ld a, $0d
	ldh [hObjAttr], a
	jp QueueCurrentFrame

; Start the descent at -400 units of 1/256 pixel per tick.
InitFallingHazard:
	ld a, $01
	ldh [hObjState], a
	xor a, a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ld a, LOW(-400)
	ldh [hObjVelZ], a
	ld a, HIGH(-400)
	ldh [hObjVelZHi], a
	ld a, LOW(SpriteAnimList32 + 16 * 3)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList32 + 16 * 3)
	ldh [hObjAnimHi], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [FallingDebrisFrames]
	ldh [hObjFrame], a
	ret

; Below height 24 a hit on the player sets state PLAYER_DEATH_START, which kills. On impact scatter two or three fragments.
DropHazard:
	ld hl, $0080 ; constant, animation rate
	ld de, FallingDebrisFrames
	call AdvanceAnimFrame
	ld hl, -16 ; constant, vertical acceleration
	ldh a, [hObjVelZ]
	ld c, a
	ldh a, [hObjVelZHi]
	ld b, a
	add hl, bc
	ld a, l
	ldh [hObjVelZ], a
	ld a, h
	ldh [hObjVelZHi], a
	call MoveObjectXYZ
	ldh a, [hObjZ]
	cp a, $18
	jr nc, .checkImpact
	ld b, $10
	call CheckPlayerInRange
	cp a, $10
	jr nc, .checkImpact
	ld a, [wPlayerState]
	cp a, PLAYER_KNOCKBACK_START
	jr nc, .checkImpact
	ld a, PLAYER_DEATH_START
	ld [wPlayerState], a
	ld a, $17
	rst RstPlaySound
.checkImpact:
	ldh a, [hObjZ]
	bit 7, a
	ret z
	xor a, a
	ldh [hObjList], a
	ld a, $18
	rst RstPlaySound
	call Random
	and a, $1f
	ld e, a
	bit 7, h
	call z, ScatterImpactFragment
	call ScatterImpactFragment

; Spawn a short-lived bouncing fragment. E seeds the horizontal direction.
ScatterImpactFragment:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_FALLING_FRAGMENT
	inc l
	ld [hl], $02
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	xor a, a
	REPT 3
		ld [hl+], a
	ENDR
	push hl
	push de
	call Random
	pop de
	and a, $07
	sub a, $02
	add a, e
	add a, LOW(SineTable)
	ld e, a
	ld d, HIGH(SineTable)
	pop hl
	ld a, [de]
	add a, a
	ld [hl+], a
	sbc a, a
	ld [hl+], a
	ld a, e
	add a, $08
	and a, $1f
	add a, LOW(SineTable)
	ld e, a
	ld a, [de]
	add a, a
	ld [hl+], a
	sbc a, a
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld [hl], a
	push hl
	push de
	call Random
	pop de
	pop hl
	and a, $03
	add a, $02
	rra
	rr [hl]
	inc l
	ld [hl+], a
	ld a, $0f
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld a, LOW(SpriteAnimList32 + 17 * 3)
	ld [hl+], a
	ld a, HIGH(SpriteAnimList32 + 17 * 3)
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ret
