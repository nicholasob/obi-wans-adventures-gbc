; Advance 8.8 fixed-point animation counter hObjAnimPos:hObjAnimFrac by HL, index frame table
; DE by hObjAnimPos (wrapping to 0 on $ff), and store the frame byte in hObjFrame.
AdvanceAnimFrame:
	ldh a, [hObjAnimFrac]
	ld c, a
	ldh a, [hObjAnimPos]
	ld b, a
	add hl, bc
	ld a, l
	ldh [hObjAnimFrac], a
	ld a, h
	ldh [hObjAnimPos], a
	ld a, e
	add a, h
	ld l, a
	ld h, d
	jr nc, .noCarry
	inc h
.noCarry:
	ld a, [hl]
	cp a, $ff
	jr c, .store
	xor a, a
	ldh [hObjAnimPos], a
	ld a, [de]
.store:
	ldh [hObjFrame], a
	ret

; Select animation descriptor ((hObjAngle + 1) >> 1) & $0f of animation list B (16
; directions) and store its 3-byte far-pointer entry address in hObjAnimHi:hObjAnim.
SetDirectionAnim16:
	ldh a, [hObjAngle]
	inc a
	rra
	and a, $0f
	call GetDirectionAnimPtr
	ldh [hObjAnim], a
	ld a, h
	ldh [hObjAnimHi], a
	ret

; Select animation descriptor (((hObjAngle >> 1) + 1) >> 1) & $07 of animation list B
; (8 directions) and store its 3-byte far-pointer entry address in hObjAnimHi:hObjAnim.
SetDirectionAnim8:
	ldh a, [hObjAngle]
	rra
	inc a
	rra
	and a, $07
	call GetDirectionAnimPtr
	ldh [hObjAnim], a
	ld a, h
	ldh [hObjAnimHi], a
	ret

; Select animation descriptor hObjAngle of animation list B (32 directions) and store
; its 3-byte far-pointer entry address in hObjAnimHi:hObjAnim.
SetDirectionAnim32:
	ldh a, [hObjAngle]
	call GetDirectionAnimPtr
	ldh [hObjAnim], a
	ld a, h
	ldh [hObjAnimHi], a
	ret

; Read the base pointer at SpriteAnimTable + B, restore hRomBank, and
; return base + A * 3 in HL (low byte also in A).
GetDirectionAnimPtr:
	ld c, a
	ldh a, [hRomBank]
	push af
	ld a, BANK(SpriteAnimTable)
	set_rom_bank
	ld h, HIGH(SpriteAnimTable)
	ld l, b
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	pop af
	set_rom_bank
	ld a, c
	add a, a
	add a, c
	add a, l
	jr nc, .noCarry
	inc h
.noCarry:
	ld l, a
	ret
