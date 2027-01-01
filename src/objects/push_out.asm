; Horizontal push-out against box HL with half-width B (called only by the unreferenced FarPushObjOutOfBoxX).
; Calls CheckObjInBox; on overlap, halves hObjVelXHi:hObjVelX and moves hObjXHi:hObjX.hObjXFrac
; away from wPlayerXHi:wPlayerX.wPlayerXFrac by (c - 2*yOffset)/2 clamped (unsigned) to b, usually clearing
; bit 0 of hObjXFrac (except the clamped moving-right branch).
PushObjOutOfBoxX:
	call CheckObjInBox
	ret nc
	add hl, hl
	xor a, a
	sub a, l
	ld l, a
	ld a, c
	sbc a, h
	ld h, a
	sra h
	rr l
	ldh a, [hObjVelXHi]
	sra a
	ld d, a
	ldh [hObjVelXHi], a
	ldh a, [hObjVelX]
	rra
	ld e, a
	ldh [hObjVelX], a
	bit 7, d
	jr z, .movingRight
	ld a, h
	cp a, b
	jr c, .pushRight
	ld a, [wPlayerXFrac]
	res 0, a
	ldh [hObjXFrac], a
	ld a, [wPlayerX]
	add a, b
	ldh [hObjX], a
	ld a, [wPlayerXHi]
	adc a, $00
	ldh [hObjXHi], a
	ret

.pushRight:
	ld a, [wPlayerXFrac]
	add a, l
	res 0, a
	ldh [hObjXFrac], a
	ld a, [wPlayerX]
	adc a, h
	ldh [hObjX], a
	ld a, [wPlayerXHi]
	adc a, $00
	ldh [hObjXHi], a
	ret

.movingRight:
	ld a, h
	cp a, b
	jr c, .pushLeft
	ld a, [wPlayerXFrac]
	ldh [hObjXFrac], a
	ld a, [wPlayerX]
	sub a, b
	ldh [hObjX], a
	ld a, [wPlayerXHi]
	sbc a, $00
	ldh [hObjXHi], a
	ret

.pushLeft:
	ld a, [wPlayerXFrac]
	sub a, l
	res 0, a
	ldh [hObjXFrac], a
	ld a, [wPlayerX]
	sbc a, h
	ldh [hObjX], a
	ld a, [wPlayerXHi]
	sbc a, $00
	ldh [hObjXHi], a
	ret

; Vertical push-out against box HL with half-width B (called only by the unreferenced FarPushObjOutOfBoxY).
; Calls CheckObjInBox; on overlap, halves hObjVelYHi:hObjVelY and moves hObjYHi:hObjY.hObjYFrac
; away from wPlayerYHi:wPlayerY.wPlayerYFrac by (c - 2*xOffset)/4 clamped (unsigned before the final >>1) to b/2.
PushObjOutOfBoxY:
	call CheckObjInBox
	ret nc
	ld l, e
	ld h, d
	add hl, hl
	xor a, a
	sub a, l
	ld l, a
	ld a, c
	sbc a, h
	sra a
	rr l
	ld h, a
	ldh a, [hObjVelYHi]
	sra a
	ld d, a
	ldh [hObjVelYHi], a
	ldh a, [hObjVelY]
	rra
	ld e, a
	ldh [hObjVelY], a
	bit 7, d
	jr z, .movingDown
	ld a, h
	cp a, b
	jr c, .pushDown
	ld a, [wPlayerYFrac]
	ldh [hObjYFrac], a
	ld a, [wPlayerY]
	sra b
	add a, b
	ldh [hObjY], a
	ld a, [wPlayerYHi]
	adc a, $00
	ldh [hObjYHi], a
	ret

.pushDown:
	sra h
	rr l
	ld a, [wPlayerYFrac]
	add a, l
	ldh [hObjYFrac], a
	ld a, [wPlayerY]
	adc a, h
	ldh [hObjY], a
	ld a, [wPlayerYHi]
	adc a, $00
	ldh [hObjYHi], a
	ret

.movingDown:
	ld a, h
	cp a, b
	jr c, .pushUp
	ld a, [wPlayerYFrac]
	ldh [hObjYFrac], a
	ld a, [wPlayerY]
	sra b
	sub a, b
	ldh [hObjY], a
	ld a, [wPlayerYHi]
	sbc a, $00
	ldh [hObjYHi], a
	ret

.pushUp:
	sra h
	rr l
	ld a, [wPlayerYFrac]
	sub a, l
	ldh [hObjYFrac], a
	ld a, [wPlayerY]
	sbc a, h
	ldh [hObjY], a
	ld a, [wPlayerYHi]
	sbc a, $00
	ldh [hObjYHi], a
	ret
