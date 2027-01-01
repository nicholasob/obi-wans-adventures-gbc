; Signed horizontal displacement for 256 phases. Y uses a quarter turn ahead at half scale.
OrbitSine:
	db $00, $00, $01, $02, $03, $03, $04, $05, $06, $07, $07, $08, $09, $0a, $0a, $0b
	db $0c, $0c, $0d, $0e, $0f, $0f, $10, $11, $11, $12, $13, $13, $14, $14, $15, $16
	db $16, $17, $17, $18, $18, $19, $19, $1a, $1a, $1b, $1b, $1b, $1c, $1c, $1c, $1d
	db $1d, $1d, $1e, $1e, $1e, $1e, $1f, $1f, $1f, $1f, $1f, $1f, $1f, $1f, $1f, $1f
	db $1f, $1f, $1f, $1f, $1f, $1f, $1f, $1f, $1f, $1f, $1f, $1e, $1e, $1e, $1e, $1d
	db $1d, $1d, $1c, $1c, $1c, $1b, $1b, $1b, $1a, $1a, $19, $19, $18, $18, $17, $17
	db $16, $16, $15, $14, $14, $13, $13, $12, $11, $11, $10, $0f, $0f, $0e, $0d, $0c
	db $0c, $0b, $0a, $0a, $09, $08, $07, $07, $06, $05, $04, $03, $03, $02, $01, $00
	db $00, $00, $ff, $fe, $fd, $fd, $fc, $fb, $fa, $f9, $f9, $f8, $f7, $f6, $f6, $f5
	db $f4, $f4, $f3, $f2, $f1, $f1, $f0, $ef, $ef, $ee, $ed, $ed, $ec, $ec, $eb, $ea
	db $ea, $e9, $e9, $e8, $e8, $e7, $e7, $e6, $e6, $e5, $e5, $e5, $e4, $e4, $e4, $e3
	db $e3, $e3, $e2, $e2, $e2, $e2, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1
	db $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e2, $e2, $e2, $e2, $e3
	db $e3, $e3, $e4, $e4, $e4, $e5, $e5, $e5, $e6, $e6, $e7, $e7, $e8, $e8, $e9, $e9
	db $ea, $ea, $eb, $ec, $ec, $ed, $ed, $ee, $ef, $ef, $f0, $f1, $f1, $f2, $f3, $f4
	db $f4, $f5, $f6, $f6, $f7, $f8, $f9, $f9, $fa, $fb, $fc, $fd, $fd, $fe, $ff, $00

; Forward and reverse frame indices for the orbiting objects, terminated by $ff.
OrbitFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $06, $05, $04, $03, $02, $01, $ff

; Space three objects around one center at phases 0, 85 and 170.
SpawnOrbitTrio:
	ld b, $00
	call SpawnOrbitObject
	ld b, $55
	call SpawnOrbitObject
	ld b, $aa

; Spawn TYPE_ORBIT_OBJECT at phase B around current XY with signed angular rate hSpawnParam1.
SpawnOrbitObject:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_ORBIT_OBJECT
	inc l
	xor a, a
	ld [hl+], a
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	push bc
	call AddObjectToList7
	pop bc
	ld a, b
	add a, LOW(OrbitSine)
	ld e, a
	ld d, HIGH(OrbitSine)
	jr nc, .readX
	inc d
.readX:
	ld a, [de]
	ld e, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjX]
	add a, e
	ld [hl+], a
	ldh a, [hObjXHi]
	adc a, d
	ld [hl+], a
	ld a, b
	add a, $40
	add a, LOW(OrbitSine)
	ld e, a
	ld d, HIGH(OrbitSine)
	jr nc, .readY
	inc d
.readY:
	ld a, [de]
	sra a
	ld e, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjY]
	add a, e
	ld [hl+], a
	ldh a, [hObjYHi]
	adc a, d
	ld [hl+], a
	xor a, a
	REPT 7
		ld [hl+], a
	ENDR
	ld a, $10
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
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ld a, b
	ld [hl+], a
	ldh a, [hSpawnParam1]
	ld [hl], a
	ld hl, MinePalette
	ld de, wMinePalette
	jp AllocSpritePalette

; Animate object DE, absorbing bolts. Subtract the old ellipse offset and add the new one on phase changes.
UpdateOrbitObject:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjRate, hOrbitFrac
	ld b, $08
	call CheckBoltListHit
	jr nc, .animate
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	ld b, $0a
	call SpawnHitSparkOffset
.animate:
	ld hl, $0080 ; constant, half frame per tick
	ld de, OrbitFrames
	call AdvanceAnimFrame
	; Accumulate four times the signed rate in the phase fraction.
	ldh a, [hObjRate]
	add a, a
	ld b, a
	sbc a, a
	sla b
	rla
	ld c, a
	ldh a, [hOrbitFrac]
	add a, b
	ldh [hOrbitFrac], a
	ldh a, [hObjAngle]
	ld b, a
	adc a, c
	cp a, b
	jr z, .draw
	ld c, a
	ld a, b
	add a, LOW(OrbitSine)
	ld l, a
	ld h, HIGH(OrbitSine)
	jr nc, .oldX
	inc h
.oldX:
	ld a, [hl]
	ld e, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjX]
	sub a, e
	ld e, a
	ldh a, [hObjXHi]
	sbc a, d
	ld d, a
	ld a, c
	add a, LOW(OrbitSine)
	ld l, a
	ld h, HIGH(OrbitSine)
	jr nc, .newX
	inc h
.newX:
	ld a, [hl]
	ld l, a
	rla
	sbc a, a
	ld h, a
	ld a, e
	add a, l
	ldh [hObjX], a
	ld a, d
	adc a, h
	ldh [hObjXHi], a
	ldh a, [hObjAngle]
	add a, $40
	add a, LOW(OrbitSine)
	ld l, a
	ld h, HIGH(OrbitSine)
	jr nc, .oldY
	inc h
.oldY:
	ld a, [hl]
	sra a
	ld e, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjY]
	sub a, e
	ld e, a
	ldh a, [hObjYHi]
	sbc a, d
	ld d, a
	ld a, c
	ldh [hObjAngle], a
	add a, $40
	add a, LOW(OrbitSine)
	ld l, a
	ld h, HIGH(OrbitSine)
	jr nc, .newY
	inc h
.newY:
	ld a, [hl]
	sra a
	ld l, a
	rla
	sbc a, a
	ld b, a
	ld a, e
	add a, l
	ldh [hObjY], a
	ld a, d
	adc a, b
	ldh [hObjYHi], a
.draw:
	ld a, [wMinePalette]
	call QueueCurrentFrameWithAttributes
	pop hl
	push hl
	call UpdateAimTarget
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjRate, hOrbitFrac
	ret

; Unreferenced. Add X acceleration and drag, then draw or explode according to hLastCollisionTile. Expects the object pointer on the stack.
DriftOrExplode:
	ldh a, [hObjVelX]
	add a, $40
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, $00
	ldh [hObjVelXHi], a
	call ApplyDragBothQuarter
	ldh a, [hLastCollisionTile]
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
	call RemoveObjectFromList
	jp SpawnExplosionSfx
.draw:
	ld a, [wMinePalette]
	call QueueCurrentFrameWithAttributes
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjRate, hOrbitFrac
	ret
