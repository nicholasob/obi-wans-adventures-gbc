; Spawn a switch (TYPE_SWITCH, UpdateSwitch) at
; cell (hSpawnCellX, hSpawnCellY), which toggles wRoomCounters[C - $20].
SpawnSwitch:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_SWITCH
	inc l
	ld a, c
	sub a, $20
	add a, LOW(wRoomCounters)
	ld e, a
	ld d, HIGH(wRoomCounters)
	ld a, [de]
	or a, a
	ld a, SWITCH_OFF
	jr z, .storeState
	ldh a, [hSpawnCellX]
	ldh [hObjCellX], a
	ldh a, [hSpawnCellY]
	ldh [hObjCellY], a
	push bc
	push hl
	call IncMetatileAtCursor
	pop hl
	pop bc
	ld a, SWITCH_ON
.storeState:
	ld [hl+], a
	ld [hl], LOW(wObjectUpdateList2)
	inc l
.initCoords:
	ldh a, [hSpawnCellX]
	ld [hl+], a
	ld d, a
	ldh a, [hSpawnCellY]
	ld [hl+], a
	ld e, a
	ld a, c
	sub a, $20
	ld [hl+], a
	ld a, d
	swap a
	and a, $f0
	add a, $08
	ld [hl+], a
	ld a, d
	swap a
	and a, $0f
	ld [hl+], a
	ld a, e
	swap a
	and a, $f0
	add a, $08
	ld [hl+], a
	ld a, e
	swap a
	and a, $0f
	ld [hl+], a
	ret

; State jump table for UpdateSwitch, indexed by even hObjState ($00, $02).
SwitchStates:
	dw SwitchOn
	dw SwitchOff
	ASSERT @ - SwitchStates == SWITCH_OFF + 2

; Update the switch at DE (TYPE_SWITCH), which the player toggles with A. Reports player proximity
; in wInteractionDistance and wInteractionAngle (wInteractionKind = 0), dispatches SwitchStates using wRoomCounters[hObjCounterIndex],
; and animates/draws via DrawBobbingSwitchMarker.
UpdateSwitch:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY, hObjCounterIndex
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjAnimFrac, hObjAnimPos
	ld b, $18
	call CheckPlayerInRange
	cp a, $18
	jr nc, .checkFlag
	ld [wInteractionDistance], a
	call DirectionFromQuadrantVector
	ld [wInteractionAngle], a
	xor a, a
	ld [wInteractionKind], a
	ldh a, [hObjCounterIndex]
	ld [wInteractionIndex], a
.checkFlag:
	ldh a, [hObjCounterIndex]
	add a, LOW(wRoomCounters)
	ld e, a
	ld d, HIGH(wRoomCounters)
	ld a, [de]
	ld b, a
	ld hl, .afterState
	push hl
	ldh a, [hObjState]
	add a, LOW(SwitchStates)
	ld l, a
	ld h, HIGH(SwitchStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.afterState:
	call DrawBobbingSwitchMarker
	pop hl
	save_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY, hObjCounterIndex
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjAnimFrac, hObjAnimPos
	ret

; State SWITCH_ON: if counter B is clear, show the switch off (state SWITCH_OFF) with DecMetatileAtCursor.
SwitchOn:
	ld a, b
	or a, a
	ret nz
	ld a, SWITCH_OFF
	ldh [hObjState], a
	jp DecMetatileAtCursor

; State SWITCH_OFF: if counter B is nonzero, show the switch on (state SWITCH_ON) with IncMetatileAtCursor.
SwitchOff:
	ld a, b
	or a, a
	ret z
	ld a, SWITCH_ON
	ldh [hObjState], a
	jp IncMetatileAtCursor

; Spawn a switch of an ordered sequence (TYPE_SEQUENCE_SWITCH, UpdateSequenceSwitch)
; at cell (hSpawnCellX, hSpawnCellY). Its place in the order is C - $50, kept in hObjCounterIndex.
SpawnSequenceSwitch:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_SEQUENCE_SWITCH
	inc l
	ld [hl], SWITCH_OFF
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ld a, c
	sub a, $30
	ld c, a
	jp SpawnSwitch.initCoords

; State jump table for UpdateSequenceSwitch, indexed by even hObjState ($00, $02).
SequenceSwitchStates:
	dw UpdateSequenceSwitch.on
	dw UpdateSequenceSwitch.off
	ASSERT @ - SequenceSwitchStates == SWITCH_OFF + 2

; Update the sequence switch at DE (TYPE_SEQUENCE_SWITCH). Reports player proximity in
; wInteractionDistance and wInteractionAngle (wInteractionKind = 1), compares the steps done, wRoomCounters + 63, with hObjCounterIndex via
; SequenceSwitchStates, and animates/draws via DrawBobbingSwitchMarker.
UpdateSequenceSwitch:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY, hObjCounterIndex
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjAnimPos
	ld b, $18
	call CheckPlayerInRange
	jr c, .checkStep
	ld [wInteractionDistance], a
	call DirectionFromQuadrantVector
	ld [wInteractionAngle], a
	ld a, $01
	ld [wInteractionKind], a
	ldh a, [hObjCounterIndex]
	ld [wInteractionIndex], a
.checkStep:
	ld a, [wRoomCounters + 63]
	ld b, a
	ld hl, .afterState
	push hl
	ldh a, [hObjState]
	add a, LOW(SequenceSwitchStates)
	ld l, a
	ld h, HIGH(SequenceSwitchStates)
	jr nc, .noCarry
	inc h
.noCarry:
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.afterState:
	call DrawBobbingSwitchMarker
	pop hl
	save_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY, hObjCounterIndex
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjAnimPos
	ret

; State SWITCH_ON: if the sequence has restarted, hObjCounterIndex >= B, show the switch off (state SWITCH_OFF).
.on:
	ldh a, [hObjCounterIndex]
	cp a, b
	ret c
	ld a, SWITCH_OFF
	ldh [hObjState], a
	jp DecMetatileAtCursor

; State SWITCH_OFF: if this step is done, hObjCounterIndex < B, show the switch on (state SWITCH_ON).
.off:
	ldh a, [hObjCounterIndex]
	cp a, b
	ret nc
	ld a, SWITCH_ON
	ldh [hObjState], a
	jp IncMetatileAtCursor
