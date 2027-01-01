; Allocate a marker for the selected object and assign a fresh serial number. Return carry if full.
SpawnTargetMarker:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_TARGET_MARKER
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList1)
	inc l
	ld a, [wTargetSerial]
	inc a
	ld [wTargetSerial], a
	ld [hl+], a
	ld a, [wLockedTarget]
	ld e, a
	ld a, [wLockedTargetHi]
	ld d, a
	REPT 3
		inc e
	ENDR
	REPT 4
		ld a, [de]
		inc e
		ld [hl+], a
	ENDR
	ld a, $08
	ld [hl+], a
	xor a, a
	ld [hl], a
	ld [wTargetReady], a
	ret

; Signed X,Y offsets for one arm of the marker. Loop from entry 16 after contraction.
TargetMarkerOffsets:
	db 0, 104
	db 9, 97
	db 17, 90
	db 24, 82
	db 30, 73
	db 34, 65
	db 37, 56
	db 39, 47
	db 39, 39
	db 38, 31
	db 36, 24
	db 33, 17
	db 29, 12
	db 24, 7
	db 19, 3
	db 13, 1
	db 8, 0
	db 10, 0
	db 11, 0
	db 13, 0
	db 14, 0
	db 15, 0
	db 15, 0
	db 15, 0
	db 14, 0
	db 13, 0
	db 12, 0
	db 10, 0

; Update the marker at DE. Draw four quarter-turns around the target until selection changes.
UpdateTargetMarker:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hMarkerTarget, hSpawnX, hSpawnXHi, hSpawnY, hSpawnYHi, hObjZ
	load_fields hObjAnimPos
	ld a, [wPlayerWeapon]
	cp a, WEAPON_FORCE
	jr nz, .discard
	ld a, [wTargetSerial]
	ld b, a
	ldh a, [hMarkerTarget]
	cp a, b
	jr z, .track
.discard:
	xor a, a
	ldh [hObjList], a
	jp .save

.track:
	ld a, $0f
	ldh [hObjAttr], a
	ld a, LOW(SpriteAnimList32Mid + 6)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList32Mid + 6)
	ldh [hObjAnimHi], a
	; Copy X and Y of the target, which may move. The marker keeps its own height.
	ld a, [wLockedTarget]
	ld e, a
	ld a, [wLockedTargetHi]
	ld d, a
	REPT 3
		inc e
	ENDR
	ld hl, hSpawnX
	REPT 4
		ld a, [de]
		inc e
		ld [hl+], a
	ENDR
	xor a, a
	ldh [hObjXFrac], a
	ldh [hObjYFrac], a
	; DE and BC = offset of this step. Each part gets it turned by another 90 degrees.
	ldh a, [hObjAnimPos]
	add a, a
	add a, LOW(TargetMarkerOffsets)
	ld l, a
	ld h, HIGH(TargetMarkerOffsets)
	ld a, [hl]
	rla
	sbc a, a
	ld d, a
	ld a, [hl+]
	ld e, a
	ld a, [hl]
	rla
	sbc a, a
	ld b, a
	ld a, [hl+]
	ld c, a
	ldh a, [hSpawnX]
	add a, e
	ldh [hObjX], a
	ldh a, [hSpawnXHi]
	adc a, d
	ldh [hObjXHi], a
	ldh a, [hSpawnY]
	add a, c
	ldh [hObjY], a
	ldh a, [hSpawnYHi]
	adc a, b
	ldh [hObjYHi], a
	push de
	push bc
	ld a, $04
	ldh [hObjFrame], a
	call QueueCurrentFrame
	pop bc
	pop de
	ldh a, [hSpawnX]
	sub a, c
	ldh [hObjX], a
	ldh a, [hSpawnXHi]
	sbc a, b
	ldh [hObjXHi], a
	ldh a, [hSpawnY]
	add a, e
	ldh [hObjY], a
	ldh a, [hSpawnYHi]
	adc a, d
	ldh [hObjYHi], a
	push de
	push bc
	ld a, $02
	ldh [hObjFrame], a
	call QueueCurrentFrame
	pop bc
	pop de
	ldh a, [hSpawnX]
	sub a, e
	ldh [hObjX], a
	ldh a, [hSpawnXHi]
	sbc a, d
	ldh [hObjXHi], a
	ldh a, [hSpawnY]
	sub a, c
	ldh [hObjY], a
	ldh a, [hSpawnYHi]
	sbc a, b
	ldh [hObjYHi], a
	push de
	push bc
	ld a, $00
	ldh [hObjFrame], a
	call QueueCurrentFrame
	pop bc
	pop de
	ldh a, [hSpawnX]
	add a, c
	ldh [hObjX], a
	ldh a, [hSpawnXHi]
	adc a, b
	ldh [hObjXHi], a
	ldh a, [hSpawnY]
	sub a, e
	ldh [hObjY], a
	ldh a, [hSpawnYHi]
	sbc a, d
	ldh [hObjYHi], a
	ld a, $06
	ldh [hObjFrame], a
	call QueueCurrentFrame
	; The marker closes in once, then the last steps repeat.
	ldh a, [hObjAnimPos]
	inc a
	cp a, $1c
	jr nz, .setFrame
	ld a, $01
	ld [wTargetReady], a
	ld a, $10
.setFrame:
	ldh [hObjAnimPos], a
.save:
	pop hl
	save_fields hObjType, hObjState, hObjList, hMarkerTarget, hSpawnX, hSpawnXHi, hSpawnY, hSpawnYHi, hObjZ
	save_fields hObjAnimPos
	ret
