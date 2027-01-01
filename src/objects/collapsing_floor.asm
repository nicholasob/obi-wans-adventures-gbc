; guess: a collapsing floor. Allocate a TYPE_COLLAPSING_FLOOR object at the cell in hSpawnCellX and hSpawnCellY. Carry means no slot.
SpawnCollapsingFloor:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_COLLAPSING_FLOOR
	inc l
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnCellX]
	ld [hl+], a
	ldh a, [hSpawnCellY]
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ret

; Advance the metatile every second grounded tick on this cell. After two changes the player falls through, state PLAYER_FLOOR_FALL_START.
UpdateCollapsingFloor:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY
	load_fields hObjFrame, hObjAnimFrac
	; This record does not load Z. Test the value already in HRAM.
	ldh a, [hObjZ]
	or a, a
	jr nz, .saveFloor
	ld a, [wPlayerCellX]
	ld b, a
	ldh a, [hObjCellX]
	cp a, b
	jr nz, .saveFloor
	ld a, [wPlayerCellY]
	ld c, a
	ldh a, [hObjCellY]
	cp a, c
	jr nz, .saveFloor
	ldh a, [hObjAnimFrac]
	add a, $80
	ldh [hObjAnimFrac], a
	jr nc, .saveFloor
	ldh a, [hObjFrame]
	cp a, $02
	jr nz, .advanceTile
	ld a, [wPlayerState]
	cp a, PLAYER_KNOCKBACK_START
	jr nc, .saveFloor
	ld a, PLAYER_FLOOR_FALL_START
	ld [wPlayerState], a
	jr .saveFloor

.advanceTile:
	inc a
	ldh [hObjFrame], a
	call IncMetatileAtCursor
.saveFloor:
	pop hl
	save_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY
	save_fields hObjFrame, hObjAnimFrac
	ret
