; Compute signed vector from the 16-bit point at [HL] to the current object
; (hObjX:hObjXHi, hObjY:hObjYHi), with Y doubled for isometric scaling. Shifts down until
; both magnitudes fit in 0..127 and returns L = |dX|, E = 2 * |dY|, A = distance,
; B = sign bits (bit 0 = dX < 0, bit 1 = dY < 0).
CalcVectorToPoint:
	ld b, $00
	ldh a, [hObjX]
	sub a, [hl]
	ld e, a
	inc hl
	ldh a, [hObjXHi]
	sbc a, [hl]
	ld d, a
	rlca
	jr nc, .xPositive
	xor a, a
	sub a, e
	ld e, a
	ld a, b
	sbc a, d
	ld d, a
	inc b
.xPositive:
	inc hl
	ldh a, [hObjY]
	sub a, [hl]
	ld c, a
	inc hl
	ldh a, [hObjYHi]
	sbc a, [hl]
	ld l, c
	sla l
	rla
	ld h, a
	jr nc, .fitCheck
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
	inc b
	inc b
.fitCheck:
	ld a, h
	or a, d
	jr z, .checkSevenBit
.shiftDown:
	sra h
	rr l
	sra d
	rr e
	jr .fitCheck

.checkSevenBit:
	ld a, $7f
	cp a, e
	jr c, .shiftDown
	cp a, l
	jr c, .shiftDown
	push hl
	ld h, e
	call MultiplyHByE
	ld d, b
	pop bc
	push bc
	push de
	ld b, h
	ld h, c
	ld c, l
	ld e, h
	call MultiplyHByE
	add hl, bc
	ld b, h
	ld c, l
	call SquareRootHl
	pop hl
	pop de
	ld b, h
	ret

; Clear the doubly-linked active projectile list head (wBoltListHead:wBoltListHeadHi).
ClearBoltList:
	xor a, a
	ld [wBoltListHead], a
	ld [wBoltListHeadHi], a
	ret

; Prepend the projectile whose position starts at HL (obj+3) to the active
; projectile list at wBoltListHead:wBoltListHeadHi. Links use offsets +$11 (prev) and +$13 (next)
; relative to HL (obj+$14 and obj+$16). Preserves HL = obj+3.
AddToBoltList:
	ld a, [wBoltListHead]
	ld e, a
	ld a, [wBoltListHeadHi]
	ld d, a
	ld a, l
	ld [wBoltListHead], a
	ld a, h
	ld [wBoltListHeadHi], a
	ld a, l
	ld b, a
	add a, $13
	ld l, a
	ld a, e
	ld [hl+], a
	ld [hl], d
	ld l, b
	or a, d
	ret z
	ld a, e
	add a, $11
	ld e, a
	ld a, l
	ld [de], a
	inc e
	ld a, h
	ld [de], a
	ret

; Unlink the current object from the active projectile list using hObjPrev:hObjPrevHi
; (prev) and hObjNext:hObjNextHi (next). Does nothing if hObjPrevHi == $ff; sets hObjPrevHi = $ff.
RemoveFromBoltList:
	ldh a, [hObjPrevHi]
	ld h, a
	inc a
	ret z
	ldh a, [hObjPrev]
	ld l, a
	or a, h
	jr nz, .hasPrev
	ld hl, wBoltListHead
	jr .writeNext

.hasPrev:
	ld a, l
	add a, $13
	ld l, a
.writeNext:
	ldh a, [hObjNext]
	ld e, a
	ld [hl+], a
	ldh a, [hObjNextHi]
	ld [hl], a
	ld h, a
	or a, e
	jr z, .markUnlinked
	ld a, e
	add a, $11
	ld l, a
	ldh a, [hObjPrev]
	ld [hl+], a
	ldh a, [hObjPrevHi]
	ld [hl], a
.markUnlinked:
	ld a, $ff
	ldh [hObjPrevHi], a
	ret

; Walk the active projectile list (wBoltListHead:wBoltListHeadHi) and test each bolt against
; the current object via CheckObjInBox with radius B. Returns carry set and
; HL pointing to the hit bolt's position (obj+3), or carry clear if none hit.
CheckBoltListHit:
	ld a, [wBoltListHead]
	ld l, a
	ld a, [wBoltListHeadHi]
	ld h, a
	or a, l
	ret z
.loop:
	push bc
	push hl
	call CheckObjInBox
	pop hl
	pop bc
	ret c
	ld a, l
	add a, $13
	ld l, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	or a, h
	jr nz, .loop
	ret

; Compute projectile velocity (DE = vX, HL = vY, speed 6.0 px/frame) directed
; from the current object toward the player using cached vector hPlayerDx to hPlayerQuad, hPlayerDist.
CalcPlayerShotVel:
	ld a, [hPlayerDx]
	ld l, a
	ld a, [hPlayerDxHi]
	ld h, a
	ld a, [hPlayerDy]
	ld e, a
	ld a, [hPlayerDyHi]
	ld d, a
	ld a, [hPlayerQuad]
	ld b, a
	ld a, [hPlayerDist]

; Scale the unit vector from (L = |dX|, E = 2 * |dY|, A = dist, B = sign bits) by 6.
; Returns DE = vX, HL = vY (signed 8.8 fixed point). Quirk: the low byte of vX stays that of the unit vector.
CalcShotVel:
	call CalcUnitVector
	ld b, h
	ld c, l
	ld h, d
	ld l, e
	add hl, hl
	add hl, de
	add hl, hl
	ld d, h
	ld l, e
	ld h, b
	ld l, c
	add hl, hl
	add hl, bc
	add hl, hl
	ret

; Convert (L = |dX|, E = 2 * |dY|, A = dist, B = sign bits) into signed 8.8 unit
; vector (DE = X, HL = Y). Signs are negated when the corresponding bit of B is 0.
CalcUnitVector:
	push de
	ld c, a
	ld h, l
	ld l, $00
	call DivideHlByC
	rr b
	jr c, .xReady
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
.xReady:
	pop de
	push hl
	ld h, e
	ld l, $00
	call DivideHlByC
	rr b
	jr c, .yReady
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
.yReady:
	pop de
	ret

; Spawn a projectile (TYPE_BOLT, update list 1) at saved position hSpawnX to hSpawnZ, hObjXFrac:hObjYFrac
; with velocity CalcShotVel(L, E, A, B), attribute C and lifetime $64 (100).
; Links the new projectile into the active bolt list.
SpawnAimedBolt:
	push bc
	call CalcShotVel
	push de
	push hl
	call AllocateObjectSlot
	jr c, .noSlot
	ld [hl], TYPE_BOLT
	inc l
	ld [hl], BOLT_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList1)
	inc l
	call AddToBoltList
	save_fields hSpawnX, hSpawnXHi, hSpawnY, hSpawnYHi, hSpawnZ
	save_fields hObjXFrac, hObjYFrac
	pop bc
	pop de
	ld [hl], e
	inc l
	ld [hl], d
	inc l
	ld [hl], c
	inc l
	ld [hl], b
	inc l
	xor a, a
	ld [hl+], a
	inc l
	inc l
	inc l
	ld [hl+], a
	inc l
	xor a, a
	ld [hl+], a
	ld [hl+], a
	inc l
	inc l
	pop bc
	ld a, c
	ld [hl+], a
	ld a, $64
	ld [hl+], a
	ret

.noSlot:
	add sp, 6
	ret

	db $00 ; unused padding byte before BoltSinTable

; 32-entry signed 8.8 sine table scaled by $0500 (5.0 px/frame).
; Index 0..31 corresponds to 0..360 degrees; offset +8 gives cosine.
BoltSinTable:
	dw $0000, $00f9, $01e9, $02c7, $0389, $0428, $049e, $04e7
	dw $0500, $04e7, $049e, $0428, $0389, $02c7, $01e9, $00f9
	dw $0000, $ff07, $fe17, $fd39, $fc77, $fbd8, $fb62, $fb19
	dw $fb00, $fb19, $fb62, $fbd8, $fc77, $fd39, $fe17, $ff07

; Spawn a projectile (TYPE_BOLT, update list 1) at saved position hSpawnX to hSpawnZ flying
; along angle hSpawnAngle (0..31) at speed 5.0 px/frame (BoltSinTable), with attribute
; C and lifetime $64 (100). Links the projectile into the active bolt list.
SpawnAngledBolt:
	call AllocateObjectSlot
	ret c
	push bc
	ld [hl], TYPE_BOLT
	inc l
	ld [hl], BOLT_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList1)
	inc l
	call AddToBoltList
	save_fields hSpawnX, hSpawnXHi, hSpawnY, hSpawnYHi, hSpawnZ
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ldh a, [hSpawnAngle]
	add a, a
	add a, LOW(BoltSinTable)
	ld e, a
	ld d, HIGH(BoltSinTable)
	jr nc, .readX
	inc d
.readX:
	ld a, [de]
	ld [hl+], a
	inc e
	ld a, [de]
	ld [hl+], a
	ldh a, [hSpawnAngle]
	add a, $08
	and a, $1f
	add a, a
	add a, LOW(BoltSinTable)
	ld e, a
	ld d, HIGH(BoltSinTable)
	jr nc, .readY
	inc d
.readY:
	ld a, [de]
	ld [hl+], a
	inc e
	ld a, [de]
	ld [hl+], a
	xor a, a
	ld [hl+], a
	inc l
	inc l
	inc l
	ld [hl+], a
	ldh a, [hSpawnAngle]
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld [hl+], a
	inc l
	inc l
	pop bc
	ld a, c
	ld [hl+], a
	ld a, $64
	ld [hl+], a
	ret
