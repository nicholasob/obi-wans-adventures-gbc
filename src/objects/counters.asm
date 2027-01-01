; Create a one-shot check on three room counters.
SpawnCounterGate:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_COUNTER_GATE
	inc l
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	ret

; TYPE_COUNTER_GATE. Once all three reach 20, copy the third to the next counter and retire.
UpdateCounterGate:
	ld a, [wGateCounterA]
	cp a, $14
	ret c
	ld a, [wGateCounterB]
	cp a, $14
	ret c
	ld a, [wGateCounterC]
	cp a, $14
	ret c
	ld [wGateCounterResult], a
	xor a, a
	inc l
	inc l
	ld [hl], a
	ret

; Map four consecutive cell indices in C to counters with threshold 20.
SpawnCellThreshold:
	ld a, c
	sub a, $28
	ld c, a
	ld b, $14
	jr SpawnCounterThreshold

; Unreferenced. Select counter one and use threshold B.
SpawnFirstThreshold:
	ld c, $01

; Store the cell coordinates and watch counter C for threshold B.
SpawnCounterThreshold:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_COUNTER_THRESHOLD
	inc l
	xor a, a
	ld [hl+], a
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnCellX]
	ld [hl+], a
	ld d, a
	ldh a, [hSpawnCellY]
	ld [hl+], a
	ld e, a
	ld a, c
	ld [hl+], a
	ld [hl], b
	ret

; TYPE_COUNTER_THRESHOLD. Trigger the stored map cell once the selected counter reaches its threshold.
UpdateCounterThreshold:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY, hObjCounterIndex, hCounterThreshold
	ldh a, [hCounterThreshold]
	ld b, a
	ldh a, [hObjCounterIndex]
	add a, LOW(wRoomCounters)
	ld l, a
	ld h, HIGH(wRoomCounters)
	ld a, [hl]
	cp a, b
	jr c, .belowThreshold
	call IncMetatileAtCursor
	pop hl
	inc l
	inc l
	xor a, a
	ld [hl], a
	ret
.belowThreshold:
	pop hl
	ret

; Extra spawn. The first parameter overwrites the list byte just initialized.
SpawnCounterSum:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_COUNTER_SUM
	inc l
	inc l
	ld [hl], LOW(wObjectUpdateList3)
	; No increment here. The list byte takes the first parameter.
	save_fields hSpawnParam1, hSpawnParam2, hSpawnParam3
	ret

; TYPE_COUNTER_SUM. Add the counters indexed by offsets 3 and 4 into the one indexed by offset 5.
UpdateCounterSum:
	REPT 3
		inc e
	ENDR
	ld a, [de]
	add a, LOW(wRoomCounters)
	ld l, a
	ld h, HIGH(wRoomCounters)
	ld b, [hl]
	inc e
	ld a, [de]
	add a, LOW(wRoomCounters)
	ld l, a
	ld h, HIGH(wRoomCounters)
	ld c, [hl]
	inc e
	ld a, [de]
	add a, LOW(wRoomCounters)
	ld l, a
	ld h, HIGH(wRoomCounters)
	ld a, b
	add a, c
	ld [hl], a
	ret
