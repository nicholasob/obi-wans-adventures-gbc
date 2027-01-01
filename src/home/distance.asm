; Test whether the player (wPlayerX) is within radius B of the current object.
CheckPlayerInRange:
	ld hl, wPlayerX

; Test whether the target XY words at [HL] are within isometric distance B of
; the current object (hObjXHi:hObjX, hObjYHi:hObjY; Y delta doubled). In range it returns carry
; clear, the distance in A and C, |dX| in HL, 2 * |dY| in DE and the signs in B (bit 0: object left of the target,
; bit 1: above). Otherwise carry is set, with A = $ff if an axis alone is out of range.
CheckObjectInRange:
	ldh a, [hObjX]
	sub a, [hl]
	ld e, a
	inc hl
	ldh a, [hObjXHi]
	sbc a, [hl]
	jr z, .xInByte
	inc a
	jp nz, .outOfRange
	sub a, e
	jr z, .outOfRange
	ld e, a
	ld a, $01
.xInByte:
	ld d, a
	ld a, b
	cp a, e
	jr c, .outOfRange
	inc hl
	push de
	ldh a, [hObjY]
	sub a, [hl]
	ld e, a
	inc hl
	ldh a, [hObjYHi]
	sbc a, [hl]
	sla e
	adc a, a
	jr z, .yInByte
	inc a
	jp nz, .outOfRangePop
	sub a, e
	jr z, .outOfRangePop
	ld e, a
	ld a, $02
.yInByte:
	ld d, a
	ld a, b
	cp a, e
	jr c, .outOfRangePop
	ldh [hRangeLimit], a
	ld b, d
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
	jr c, .outOfRangePop2
	ld b, h
	ld c, l
	call SquareRootHl
	pop de
	pop hl
	push af
	ld a, d
	or a, h
	ld b, a
	ld h, $00
	ldh a, [hRangeLimit]
	ld d, a
	pop af
	ld c, a
	or a, a
	cp a, d
	ld d, h
	ccf
	ret

.outOfRangePop2:
	pop bc
.outOfRangePop:
	pop bc
.outOfRange:
	ld a, $ff
	scf
	ret

; Unreferenced directly. Tail-sets HL = wPlayerX (player) and falls into
; GetNextPosDistanceAndDir.
GetPlayerNextPosDistanceAndDir:
	ld hl, wPlayerX

; Compute isometric distance (dx, 2 * dy) from tentative object position
; (hSpawnXHi:hSpawnX, hSpawnYHi:hSpawnY) to target XY words at [HL]. Returns distance in A/C and
; sign bits in B (carry clear), or A = $ff and carry set on overflow.
GetNextPosDistanceAndDir:
	push hl
	ldh a, [hSpawnX]
	sub a, [hl]
	ld e, a
	inc l
	ldh a, [hSpawnXHi]
	sbc a, [hl]
	jr z, .xInByte
	inc a
	jp nz, .outOfRange
	sub a, e
	jr z, .outOfRange
	ld e, a
	ld a, $01
.xInByte:
	ld d, a
	inc l
	push de
	ld c, l
	ld b, h
	ld h, e
	call MultiplyHByE
	push hl
	ld h, b
	ld l, c
	ldh a, [hSpawnY]
	sub a, [hl]
	ld e, a
	inc l
	ldh a, [hSpawnYHi]
	sbc a, [hl]
	sla e
	adc a, a
	jr z, .yInByte
	inc a
	jp nz, .outOfRangePop
	sub a, e
	jr z, .outOfRangePop
	ld e, a
	ld a, $02
.yInByte:
	ld b, a
	ld h, e
	call MultiplyHByE
	ld d, b
	pop bc
	push de
	add hl, bc
	jr c, .outOfRangePop
	ld b, h
	ld c, l
	call SquareRootHl
	pop de
	pop hl
	pop bc
	push af
	ld a, d
	or a, h
	ld b, a
	ld h, $00
	ld d, h
	pop af
	ld c, a
	ret

.outOfRangePop:
	pop hl
	pop bc
.outOfRange:
	pop bc
	ld a, $ff
	scf
	ret

; Same as GetNextPosDistanceAndDir, adding random jitter [-8, +7] to X and
; [-4, +3] to Y via Random.
GetNextPosDistanceJittered:
	push hl
	call Random
	pop hl
	push hl
	and a, $0f
	sub a, $08
	ld e, a
	sbc a, a
	ld d, a
	ldh a, [hSpawnX]
	add a, e
	ld e, a
	ldh a, [hSpawnXHi]
	adc a, d
	ld d, a
	ld a, e
	sub a, [hl]
	ld e, a
	inc l
	ld a, d
	sbc a, [hl]
	jr z, .xInByte
	inc a
	jp nz, .outOfRange
	sub a, e
	jr z, .outOfRange
	ld e, a
	ld a, $01
.xInByte:
	ld d, a
	inc l
	push de
	ld c, l
	ld b, h
	ld h, e
	call MultiplyHByE
	push hl
	ld h, b
	ld l, c
	push hl
	call Random
	pop hl
	and a, $07
	sub a, $04
	ld e, a
	sbc a, a
	ld d, a
	ldh a, [hSpawnY]
	add a, e
	ld e, a
	ldh a, [hSpawnYHi]
	adc a, d
	ld d, a
	ld a, e
	sub a, [hl]
	ld e, a
	inc l
	ld a, d
	sbc a, [hl]
	sla e
	adc a, a
	jr z, .yInByte
	inc a
	jp nz, .outOfRangePop
	sub a, e
	jr z, .outOfRangePop
	ld e, a
	ld a, $02
.yInByte:
	ld b, a
	ld h, e
	call MultiplyHByE
	ld d, b
	pop bc
	push de
	add hl, bc
	jr c, .outOfRangePop
	ld b, h
	ld c, l
	call SquareRootHl
	pop de
	pop hl
	pop bc
	push af
	ld a, d
	or a, h
	ld b, a
	ld h, $00
	ld d, h
	pop af
	ld c, a
	ret

.outOfRangePop:
	pop hl
	pop bc
.outOfRange:
	pop bc
	scf
	sbc a, a
	ret
