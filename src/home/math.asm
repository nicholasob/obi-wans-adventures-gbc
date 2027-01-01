; Compare BC with DE. Unreferenced.
CompareBcDe:
	ld a, b
	cp a, d
	ret nz
	ld a, c
	cp a, e
	ret

; Compare HL with BC.
CompareHlBc:
	ld a, h
	cp a, b
	ret nz
	ld a, l
	cp a, c
	ret

; Compare HL with DE. Unreferenced.
CompareHlDe:
	ld a, h
	cp a, d
	ret nz
	ld a, l
	cp a, e
	ret

; Advance the random number: x = x * 17 + $5c93. Returns it in HL.
Random:
	ldh a, [hRandom]
	ld l, a
	ldh a, [hRandom + 1]
	ld h, a
	ld e, l
	ld d, h
REPT 4
	add hl, hl
ENDR
	add hl, de
	ld de, $5c93 ; constant, increment
	add hl, de
	ld a, l
	ldh [hRandom], a
	ld a, h
	ldh [hRandom + 1], a
	ret

; Multiply unsigned H by E and return the product in HL.
MultiplyHByE:
	ld l, $00
	ld d, l
REPT 7
	add hl, hl
	jr nc, :+
	add hl, de
:
ENDR
	add hl, hl
	ret nc
	add hl, de
	ret

; Unreferenced. Return the low word of BC times DE in HL.
MultiplyBcByDe:
	ld hl, 0
	ld a, d
REPT 8
	add a, a
	jr nc, :+
	add hl, bc
:
	add hl, hl
ENDR
	ld a, e
REPT 7
	add a, a
	jr nc, :+
	add hl, bc
:
	add hl, hl
ENDR
	add a, a
	ret nc
	add hl, bc
	ret

; Return the integer square root of unsigned HL in A.
SquareRootHl:
	ld bc, $0040
	ld e, b
	ld a, h
	sub a, c
	jr c, .rootBits
	ld h, a
.rootBits:
	; Bring down two bits, then test the next root bit against the remainder.
REPT 7
	ccf
	rl b
	add hl, hl
	rl e
	add hl, hl
	rl e
	ld a, e
	cp a, b
	jr c, :++
	jr nz, :+
	ld a, h
	cp a, c
	jr c, :++
:
	ld a, h
	sub a, c
	ld h, a
	ld a, e
	sbc a, b
	ld e, a
:
ENDR
	ccf
	ld a, b
	rla
	ret

; For signed BC with a magnitude below 4096, return |BC| × (|BC| with bit 0 set) in A:HL.
; The last addition is unconditional. The callers use the high word of the product.
MultiplyMagnitudeByOddMagnitude:
	bit 7, b
	jr z, .haveMagnitude
	xor a, a
	sub a, c
	ld c, a
	ld a, $00
	sbc a, b
	ld b, a
.haveMagnitude:
	ld d, c
	ld a, b
	swap a
	ld e, a
	ld hl, $0000
	xor a, a
	; The first multiplier nibble is in E, then the low byte is in D.
	sla e
	jr nc, .shiftHighBits
	add hl, bc
	adc a, $00
.shiftHighBits:
REPT 3
	add hl, hl
	rla
	adc a, $00
	sla e
	jr nc, :+
	add hl, bc
	adc a, $00
:
ENDR
REPT 7
	add hl, hl
	rla
	adc a, $00
	sla d
	jr nc, :+
	add hl, bc
	adc a, $00
:
ENDR
	add hl, hl
	rla
	adc a, $00
	add hl, bc
	adc a, $00
	ret

; Divide unsigned HL by C, returning the quotient in HL and the remainder in A.
; The byte remainder supports divisors from 1 through 128 throughout the input range.
DivideHlByC:
	push bc
	ld b, $10
	xor a, a
.divideBit:
	add hl, hl
	rla
	cp a, c
	jr c, .nextBit
	sub a, c
	inc l
.nextBit:
	dec b
	jr nz, .divideBit
	pop bc
	ret

; Unreferenced. With bit 7 of A clear, shift A:HL eight times and add
; twice signed DE on carry. With bit 7 set, start A at HIGH(-2*DE),
; add twice the negated operand on no carry for seven rounds, then add once more.
ShiftAddDoubleDe:
	ld b, 0
	add a, a
	jr c, .negative
	ld h, b
	ld l, b
	sla e
	rl d
	jr nc, :+
	dec b
:
REPT 7
	add hl, hl
	rla
	jr nc, :+
	add hl, de
	adc a, b
:
ENDR
	add hl, hl
	rla
	ret nc
	add hl, de
	adc a, b
	ret

.negative:
	push de
	xor a, a
	sub a, e
	ld e, a
	ld a, b
	sbc a, d
	sla e
	rla
	ld d, a
	ld h, b
	ld l, b
	jr nc, :+
	dec b
:
REPT 7
	add hl, hl
	rla
	jr c, :+
	add hl, de
	adc a, b
:
ENDR
	add hl, de
	adc a, b
	pop de
	ret

; Convert signed X in HL and signed Y in DE to a direction in A, from 0 to 31.
DirectionFromSignedVector:
	ld b, $00
	bit 7, h
	jr z, .checkY
	inc b
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
.checkY:
	bit 7, d
	jr z, DirectionFromQuadrantVector
	inc b
	inc b
	xor a, a
	sub a, e
	ld e, a
	ld a, $00
	sbc a, d
	ld d, a

; Convert the vector magnitudes in HL and DE to a direction in A.
; B bit 0 reflects X and bit 1 reflects Y.
DirectionFromQuadrantVector:
	ld c, $00
.normalize:
	ld a, d
	or a, h
	cp a, $08
	jr nc, .lookup
	rl e
	rl d
	add hl, hl
	inc c
	jr .normalize

.lookup:
	ld a, d
	swap a
	or a, h
	ld l, a
	ld h, HIGH(ArcTangentTable)
	ld a, [hl]
	srl b
	jr nc, .xPositive
	jr nz, .negativeY
	cpl
	add a, $41
	rra
	and a, $1f
	ret

.xPositive:
	jr z, .roundAngle
	cpl
.negativeY:
	add a, $21
	rra
	and a, $1f
	ret

.roundAngle:
	inc a
	rra
	and a, $1f
	ret
