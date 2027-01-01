; Center a boulder for the Force, TYPE_LIFTED_OBJECT, in the cell and randomize its starting frame.
SpawnLiftedObject:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_LIFTED_OBJECT
	inc l
	ld [hl], LIFTED_OBJECT_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnCellX]
	swap a
	ld c, a
	and a, $f0
	add a, $08
	ld [hl+], a
	ld a, c
	and a, $0f
	ld [hl+], a
	ldh a, [hSpawnCellY]
	swap a
	ld c, a
	and a, $f0
	add a, $08
	ld [hl+], a
	ld a, c
	and a, $0f
	ld [hl+], a
	xor a, a
	REPT 7
		ld [hl+], a
	ENDR
	ld a, $0c
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld [hl+], a
	inc l
	inc l
	push hl
	call Random
	pop hl
	and a, $07
	ld [hl], a
	ld hl, LiftedObjectPalette
	ld de, wFallingHazardPalette
	jp AllocSpritePalette

; Three red, blue, green triples for the boulder.
LiftedObjectPalette:
	db 8, 3, 7
	db 21, 8, 18
	db 16, 5, 13
