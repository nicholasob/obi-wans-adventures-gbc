; Return HL = A * C. Changes A, BC.
MultiplyAByC:
	ld b, $00

; Return the low 16 bits of HL = A * BC. Changes A, BC.
MultiplyAByBc:
	ld hl, $0000
	REPT 7
		rrca
		jr nc, :+
		add hl, bc
	:
		sla c
		rl b
	ENDR
		rrca
		ret nc
		add hl, bc
		ret
.bit1:
.bit2:
.bit3:
.bit4:
.bit5:
.bit6:
.bit7:

; Multiply HL by BC. Returns the 32-bit product with the high word in BC and the low word in HL. Keeps DE.
; Called only by the unreferenced ScaleMusicTempo.
MultiplyHlByBc:
	push de
	ld e, l
	ld d, h
	ld hl, $0000
	xor a, a
	ld [wSoundTemp], a
	ld [wSoundTemp + 1], a
	ld [wSoundTemp + 2], a
	ld [wSoundTemp + 3], a
	ld a, $10
.nextBit:
	ld [wSoundTemp + 4], a
	rr b
	rr c
	jr nc, .noAdd
	add hl, de
	push hl
	ld a, [wSoundTemp + 2]
	ld l, a
	ld a, [wSoundTemp]
	adc a, l
	ld [wSoundTemp], a
	ld a, [wSoundTemp + 3]
	ld l, a
	ld a, [wSoundTemp + 1]
	adc a, l
	ld [wSoundTemp + 1], a
	pop hl
	ld a, [wSoundTemp]
	adc a, $00
	ld [wSoundTemp], a
	ld a, [wSoundTemp + 1]
	adc a, $00
	ld [wSoundTemp + 1], a
.noAdd:
	sla e
	rl d
	ld a, [wSoundTemp + 2]
	rla
	ld [wSoundTemp + 2], a
	ld a, [wSoundTemp + 3]
	rla
	ld [wSoundTemp + 3], a
	ld a, [wSoundTemp + 4]
	dec a
	jr nz, .nextBit
	ld a, [wSoundTemp]
	ld c, a
	ld a, [wSoundTemp + 1]
	ld b, a
	pop de
	ret

; DivideHlByBc with DE preserved.
DivideHlByBcKeepDe:
	push de
	call DivideHlByBc
	pop de
	ret

; Divide HL by BC. Returns the quotient in HL and the remainder in BC.
; HL = BC gives 1, and BC = 0 gives 0.
DivideHlByBc:
	call SoundCompareHlBc
	jr z, .equal
	ld a, b
	or a, c
	jr z, .byZero
	ld a, l
	ld [wSoundTemp], a
	ld a, h
	ld [wSoundTemp + 1], a
	ld a, c
	ld [wSoundTemp + 2], a
	ld a, b
	ld [wSoundTemp + 3], a
	ld e, $0f
	ld a, $01
	ld [wSoundTemp + 4], a
	xor a, a
	ld [wSoundTemp + 5], a
	ld a, [wSoundTemp]
	ld l, a
	ld a, [wSoundTemp + 1]
	ld h, a
	ld a, [wSoundTemp + 2]
.align:
	ld c, a
	ld a, [wSoundTemp + 3]
	ld b, a
	call SoundCompareHlBc
	jr c, .reduce
	ld a, [wSoundTemp + 2]
	sla a
	ld [wSoundTemp + 2], a
	ld a, [wSoundTemp + 3]
	rla
	ld [wSoundTemp + 3], a
	ld a, [wSoundTemp + 4]
	sla a
	ld [wSoundTemp + 4], a
	ld a, [wSoundTemp + 5]
	rla
	ld [wSoundTemp + 5], a
	ld a, e
	dec a
	ld e, a
	bit 7, a
	jr z, .align
	ld hl, $0000
	ld a, [wSoundTemp]
	ld c, a
	ld a, [wSoundTemp + 1]
	ld b, a
	ret
.equal:
	ld hl, $0001
	ld bc, $0000
	ret
.byZero:
	ld hl, $0000
	ld bc, $0000
	ret
.reduce:
	xor a, a
	ld e, a
	ld d, a
.nextBit:
	ld a, [wSoundTemp + 5]
	srl a
	ld [wSoundTemp + 5], a
	ld b, a
	ld a, [wSoundTemp + 4]
	rra
	ld [wSoundTemp + 4], a
	or a, b
	jr z, .done
	ld a, [wSoundTemp + 3]
	srl a
	ld [wSoundTemp + 3], a
	ld a, [wSoundTemp + 2]
	rra
	ld [wSoundTemp + 2], a
	ld a, [wSoundTemp]
	ld l, a
	ld a, [wSoundTemp + 1]
	ld h, a
	ld a, [wSoundTemp + 2]
	ld c, a
	ld a, [wSoundTemp + 3]
	ld b, a
	call SoundCompareHlBc
	jr c, .nextBit
	ld a, c
	cpl
	add a, $01
	ld c, a
	ld a, b
	cpl
	adc a, $00
	ld b, a
	add hl, bc
	ld a, l
	ld [wSoundTemp], a
	ld a, h
	ld [wSoundTemp + 1], a
	ld a, [wSoundTemp + 4]
	ld l, a
	ld a, [wSoundTemp + 5]
	ld h, a
	add hl, de
	ld e, l
	ld d, h
	jr .nextBit
.done:
	ld l, e
	ld h, d
	ld a, [wSoundTemp]
	ld c, a
	ld a, [wSoundTemp + 1]
	ld b, a
	ret

; Set the flags as for HL - BC: carry if HL < BC, zero if equal. Changes A.
SoundCompareHlBc:
	ld a, h
	cp a, b
	ret c
	jr z, .lowBytes
	xor a, a
	inc a
	ret
.lowBytes:
	ld a, l
	cp a, c
	ret

; Set the flags as for HL - DE: carry if HL < DE, zero if equal. Changes A.
SoundCompareHlDe:
	ld a, h
	cp a, d
	ret c
	jr z, .lowBytes
	xor a, a
	inc a
	ret
.lowBytes:
	ld a, l
	cp a, e
	ret

; Step the driver's 8-bit random number generator (shift left, xor $e9) and return it in A.
SoundRandom:
	ld a, [wAudioRandom]
	rla
	jr c, .noXor
	xor a, $e9
.noXor:
	ld [wAudioRandom], a
	ret

; Return in A a pseudo-random number below B.
SoundRandomBelowB:
	call SoundRandom
	cp a, b
	ret c
.reduce:
	sub a, b
	cp a, b
	jr nc, .reduce
	ret

; Return in HL a pseudo-random number bounded by HL. Changes A.
; Quirk: with H = 0 the bound for L is what A held on entry.
SoundRandomBelowHl:
	push bc
	inc h
	dec h
	jr z, .highZero
	ld b, h
	call SoundRandomBelowB
	cp a, h
	ld h, a
	jr nc, .highBelow
	ld a, [wAudioRandom]
	rla
	jr c, .noXor
	xor a, $e9
.noXor:
	ld [wAudioRandom], a
	ld l, a
	pop bc
	ret
.highBelow:
	ld b, l
	call SoundRandomBelowB
	ld l, a
	pop bc
	ret
.highZero:
	inc l
	dec l
	jr nz, .lowNonzero
	pop bc
	ret
.lowNonzero:
	ld b, a
	call SoundRandomBelowB
	ld l, a
	pop bc
	ret
