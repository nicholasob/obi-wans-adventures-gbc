; Clear carry if object X (hObjXHi:hObjX) lies in [wViewLeftX, wViewLeftX + $90]; set carry otherwise.
CheckObjectInViewX:
	ldh a, [hObjX]
	ld l, a
	ldh a, [hObjXHi]
	ld h, a
	ld a, [wViewLeftX]
	ld c, a
	sub a, l
	ld e, a
	ld a, [wViewLeftXHi]
	ld b, a
	sbc a, h
	jr c, .checkRight
	or a, e
	jr z, .checkRight
.outOfView:
	scf
	ret

.checkRight:
	ld a, c
	add a, $90
	ld c, a
	jr nc, .noCarry
	inc b
.noCarry:
	sub a, l
	ld a, b
	sbc a, h
	jr c, .outOfView
	ret

; Clear carry if object Y (hObjYHi:hObjY) lies in [wViewTopY, wViewTopY + $60]; set carry otherwise.
CheckObjectInViewY:
	ldh a, [hObjY]
	ld e, a
	ldh a, [hObjYHi]
	ld d, a
	ld a, [wViewTopY]
	ld c, a
	sub a, e
	ld l, a
	ld a, [wViewTopYHi]
	ld b, a
	sbc a, d
	jr c, .checkBottom
	or a, l
	jr z, .checkBottom
.outOfView:
	scf
	ret

.checkBottom:
	ld a, c
	add a, $60
	ld c, a
	jr nc, .noCarry
	inc b
.noCarry:
	sub a, e
	ld a, b
	sbc a, d
	jr c, .outOfView
	ret

; Zero the 8 doubly-linked object list heads at wObjectLists.
ClearObjectLists:
	ld hl, wObjectLists
	ld b, $10
	xor a, a
.loop:
	ld [hl+], a
	dec b
	jr nz, .loop
	ret

; Insert an object at the head of list A (0..7). HL points to its position field (object + 3) and is preserved. Stores (listIndex, 0) in
; the head's prev slot (HL + $0c) so RemoveObjectFromList can tell head from interior nodes.
AddObjectToList:
	push af
	add a, a
	add a, LOW(wObjectLists)
	ld c, a
	ld b, HIGH(wObjectLists)
	ld a, [bc]
	ld e, a
	ld a, l
	ld [bc], a
	inc bc
	ld a, [bc]
	ld d, a
	ld a, h
	ld [bc], a
	pop bc
	jr AddObjectToList7.link

; The same for list 7 (wObjectList7).
AddObjectToList7:
	ld a, [wObjectList7]
	ld e, a
	ld a, [wObjectList7 + 1]
	ld d, a
	ld a, l
	ld [wObjectList7], a
	ld a, h
	ld [wObjectList7 + 1], a
	ld b, $07
.link:
	ld a, l
	ld c, a
	add a, $0c
	ld l, a
	ld a, b
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld a, e
	ld [hl+], a
	ld [hl], d
	ld l, c
	or a, d
	ret z
	ld a, e
	add a, $0c
	ld e, a
	ld a, l
	ld [de], a
	inc e
	ld a, h
	ld [de], a
	ret

; Unlink the current object (prev in hObjPrevHi:hObjPrev, next in hObjNextHi:hObjNext) from its
; doubly-linked list. When hObjPrevHi is 0, hObjPrev holds the list index (0..7).
RemoveObjectFromList:
	ld a, [hObjPrev]
	ld l, a
	ld a, [hObjPrevHi]
	or a, a
	jr nz, .notHead
	ld a, l
	add a, a
	add a, LOW(wObjectLists)
	ld h, HIGH(wObjectLists)
	jr .storeNext

.notHead:
	ld h, a
	ld a, l
	add a, $0e
.storeNext:
	ld l, a
	ld a, [hObjNext]
	ld e, a
	ld [hl+], a
	ld a, [hObjNextHi]
	ld [hl], a
	ld h, a
	or a, e
	ret z
	ld a, e
	add a, $0c
	ld l, a
	ld a, [hObjPrev]
	ld [hl+], a
	ld a, [hObjPrevHi]
	ld [hl], a
	ret

; Search the current object's doubly-linked list forward (hObjNextHi:hObjNext, +$0e) and
; then backward (hObjPrevHi:hObjPrev, +$0c) for a neighbor within distance $20 whose angle
; from DirectionFromQuadrantVector matches hObjAngle (tighter cone at $10..$20, wider below $10).
; Returns carry set and the position field of the neighbor in HL, or carry clear and H = 0 if none. Callers hold
; their fire when one is found.
FindVisibleLinkedObject:
	ld a, [hObjNext]
	ld l, a
	ld a, [hObjNextHi]
	ld h, a
.nextLoop:
	ld a, h
	or a, a
	jr z, .searchPrev
	push hl
	push bc
	ld b, $20
	call CheckObjectInRange
	jr c, .nextSkip
	cp a, $10
	jr c, .nextClose
	call DirectionFromQuadrantVector
	ld b, a
	ld a, [hObjAngle]
	add a, $11
	sub a, b
	and a, $1f
	cp a, $03
	jr nc, .nextSkip
.nextFound:
	pop bc
	pop hl
	ret

.nextClose:
	call DirectionFromQuadrantVector
	ld b, a
	ld a, [hObjAngle]
	add a, $1c
	sub a, b
	and a, $1f
	cp a, $17
	jr c, .nextFound
.nextSkip:
	pop bc
	pop hl
	ld a, l
	add a, $0e
	ld l, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jr .nextLoop

.searchPrev:
	ld a, [hObjPrev]
	ld l, a
	ld a, [hObjPrevHi]
	ld h, a
.prevLoop:
	ld a, h
	or a, a
	ret z
	push hl
	push bc
	ld b, $20
	call CheckObjectInRange
	jr c, .prevSkip
	cp a, $10
	jr c, .prevClose
	call DirectionFromQuadrantVector
	ld b, a
	ld a, [hObjAngle]
	add a, $11
	sub a, b
	and a, $1f
	cp a, $03
	jr nc, .prevSkip
.prevFound:
	pop bc
	pop hl
	ret

.prevClose:
	call DirectionFromQuadrantVector
	ld b, a
	ld a, [hObjAngle]
	add a, $1c
	sub a, b
	and a, $1f
	cp a, $17
	jr c, .prevFound
.prevSkip:
	pop bc
	pop hl
	ld a, l
	add a, $0c
	ld l, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jr .prevLoop

; Unreferenced. Call PushObjOutOfBoxX and restore hRomBank.
FarPushObjOutOfBoxX:
	ldh a, [hRomBank]
	push af
	ld a, BANK(PushObjOutOfBoxX)
	set_rom_bank
	call PushObjOutOfBoxX
	pop af
	set_rom_bank
	ret

; Unreferenced. Call PushObjOutOfBoxY and restore hRomBank.
FarPushObjOutOfBoxY:
	ldh a, [hRomBank]
	push af
	ld a, BANK(PushObjOutOfBoxY)
	set_rom_bank
	call PushObjOutOfBoxY
	pop af
	set_rom_bank
	ret
