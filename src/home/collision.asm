; Compute radial push-out vector (BC = dX, DE = dY, 8.8 signed) for the
; candidate position (hSpawnX to hSpawnYFrac) against the player (wPlayerX) at radius 16.
; Returns carry set on collision.
CollidePlayerRadius16:
	ld hl, wPlayerX

; Compute radial push-out vector (BC = dX, DE = dY, 8.8 signed) for the
; candidate position (hSpawnX to hSpawnYFrac) against the target struct at HL at
; radius 16. Returns carry set on collision.
CollideBoxRadius16:
	ld b, $10
	call CheckSpawnInBox
	ret nc
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, d
	call LookupPushoutVector
	ret nc
	sla c
	rl b
	sla e
	rl d
	scf
	ret

; Same as CollidePlayerRadius16, with radius 8.
CollidePlayerRadius8:
	ld hl, wPlayerX

; Same as CollideBoxRadius16, with radius 8.
CollideBoxRadius8:
	ld b, $08
	call CheckSpawnInBox
	ret nc
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, d
	rl e
	rla

; Read a signed 8.8 push-out vector (BC = dX, DE = dY) from the symmetric
; 128x128 radial collision table in ROM bank 4. Entry A (X) and H (Y) are
; 7-bit indices; Y push-out reuses the transposed table entry.
; Returns carry set if either component is nonzero.
LookupPushoutVector:
	rl e
	rla
	rl e
	rla
	rla
	srl h
	rra
	ld l, a
	ldh a, [hRomBank]
	push af
	ld a, BANK(PushoutVectors)
	set_rom_bank
	set 6, h
	ld b, [hl]
	; Transpose (h, l) to read the Y component from the same 128x128 table.
	ld a, l
	add a, a
	rl h
	rl h
	ld l, h
	rra
	rra
	rr l
	ld h, a
	ld l, [hl]
	ld a, b
	or a, l
	jr nz, .nonzero
	pop af
	set_rom_bank
	or a, a
	ret

.nonzero:
	ld a, l
	rla
	sbc a, a
	ld h, a
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld e, l
	ld d, h
	xor a, a
	sra b
	rra
	sra b
	rra
	sra b
	rra
	ld c, a
	pop af
	set_rom_bank
	scf
	ret

; Unreferenced. Test candidate position (hSpawnX to hSpawnYFrac) against player box at wPlayerX.
CheckSpawnHitPlayer:
	ld hl, wPlayerX

; Test if candidate position (hSpawnX:hSpawnXHi.hSpawnXFrac, hSpawnY:hSpawnYHi.hSpawnYFrac) lies within the
; box centered at HL ([xLo, xHi, yLo, yHi, zIgnored, xFrac, yFrac]) with
; half-width B and half-height B/2. Returns carry set if inside, with
; D:E = dX and H:L = dY relative to the box top-left.
CheckSpawnInBox:
	ld a, [hl+]
	sub a, b
	ld d, a
	ld a, [hl+]
	sbc a, $00
	ld c, a
	ld a, [hl+]
	sra b
	sub a, b
	ld e, a
	ld a, d
	ld d, [hl]
	push de
	inc l
	inc l
	ld d, a
	ldh a, [hSpawnXFrac]
	sub a, [hl]
	ld e, a
	ldh a, [hSpawnX]
	sbc a, d
	ld d, a
	ldh a, [hSpawnXHi]
	sbc a, c
	inc l
	ld l, [hl]
	or a, a
	ld a, b
	pop bc
	ret nz
	ld h, c
	add a, a
	ld c, a
	add a, a
	cp a, d
	ccf
	ret nc
	ldh a, [hSpawnYFrac]
	sub a, l
	ld l, a
	ldh a, [hSpawnY]
	sbc a, h
	ld h, a
	ldh a, [hSpawnYHi]
	sbc a, b
	or a, a
	ret nz
	ld a, h
	cp a, c
	ret

; Test if the current object (hObjX to hObjYFrac) overlaps the player box at wPlayerX.
CheckObjHitPlayer:
	ld hl, wPlayerX

; Same as CheckSpawnInBox, testing the current object (hObjX:hObjXHi.hObjXFrac, hObjY:hObjYHi.hObjYFrac)
; against the box centered at HL with half-width B and half-height B/2.
CheckObjInBox:
	ld a, [hl+]
	sub a, b
	ld d, a
	ld a, [hl+]
	sbc a, $00
	ld c, a
	ld a, [hl+]
	sra b
	sub a, b
	ld e, a
	ld a, d
	ld d, [hl]
	push de
	inc l
	inc l
	ld d, a
	ldh a, [hObjXFrac]
	sub a, [hl]
	ld e, a
	ldh a, [hObjX]
	sbc a, d
	ld d, a
	ldh a, [hObjXHi]
	sbc a, c
	inc l
	ld l, [hl]
	or a, a
	ld a, b
	pop bc
	ret nz
	ld h, c
	add a, a
	ld c, a
	add a, a
	cp a, d
	ccf
	ret nc
	ldh a, [hObjYFrac]
	sub a, l
	ld l, a
	ldh a, [hObjY]
	sbc a, h
	ld h, a
	ldh a, [hObjYHi]
	sbc a, b
	or a, a
	ret nz
	ld a, h
	cp a, c
	ret
