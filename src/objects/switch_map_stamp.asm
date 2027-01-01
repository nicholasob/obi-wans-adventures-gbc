; Seven XY word pairs for the explosions triggered by map stamp shape $0b.
MapStampExplosionPositions:
	dw $00ae, $004f
	dw $0053, $003e
	dw $008b, $0041
	dw $0033, $0049
	dw $00b9, $0052
	dw $0055, $0042
	dw $002a, $0053

; Allocate TYPE_SWITCH_STAMP using the map parameter and stamp shape. Apply an already active stamp during initialization.
SpawnSwitchMapStamp:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_SWITCH_STAMP
	inc l
	call ReadParamByte
	ld a, c
	add a, LOW(wRoomCounters)
	ld e, a
	ld d, HIGH(wRoomCounters)
	ld a, [de]
	or a, a
	ld a, SWITCH_STAMP_OFF
	jr z, .saveInitialState
	ld a, b
	ldh [hObjAnimPos], a
	add a, LOW(MapStampFrames)
	ld e, a
	ld d, HIGH(MapStampFrames)
	ld a, [de]
	ldh [hObjFrame], a
	ldh a, [hSpawnCellX]
	ldh [hObjCellX], a
	ldh a, [hSpawnCellY]
	ldh [hObjCellY], a
	ld a, SWITCH_STAMP_APPLY
	ldh [hObjState], a
	push bc
	push hl
.applyInitialStamp:
	call StepMapStamp
	ldh a, [hObjState]
	cp a, SWITCH_STAMP_ON
	jr nz, .applyInitialStamp
	pop hl
	pop bc
.saveInitialState:
	ld [hl+], a
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnCellX]
	ld [hl+], a
	ldh a, [hSpawnCellY]
	ld [hl+], a
	ld a, c
	ld [hl+], a
	ld a, b
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ret

; Four handler pointers indexed by the stamp's even state byte.
; The ON and OFF states watch the switch, APPLY and REVERT change the map.
SwitchMapStampStates:
	dw DisableSwitchMapStamp
	dw EnableSwitchMapStamp
	dw StepMapStampHalfRate
	dw RevertMapStampHalfRate
	ASSERT @ - SwitchMapStampStates == SWITCH_STAMP_REVERT + 2

; Load the stamp at DE, dispatch on its state with the switch value in B and save nine working bytes.
UpdateSwitchMapStamp:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY, hObjCounterIndex, hObjAnimPos
	load_fields hObjAnimFrac, hObjFrame
	ldh a, [hObjCounterIndex]
	add a, LOW(wRoomCounters)
	ld e, a
	ld d, HIGH(wRoomCounters)
	ld a, [de]
	ld b, a
	ld hl, .saveObject
	push hl
	ldh a, [hObjState]
	add a, LOW(SwitchMapStampStates)
	ld l, a
	ld h, HIGH(SwitchMapStampStates)
	jr nc, .dispatchState
	inc h
.dispatchState:
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.saveObject:
	pop hl
	save_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY, hObjCounterIndex, hObjAnimPos
	save_fields hObjAnimFrac, hObjFrame
	ret

; Enter state SWITCH_STAMP_APPLY when the switch value in B is nonzero and load the stamp frame count.
EnableSwitchMapStamp:
	ld a, b
	or a, a
	ret z
	ld a, SWITCH_STAMP_APPLY
	ldh [hObjState], a
	jr DisableSwitchMapStamp.loadFrameCount

; Enter state SWITCH_STAMP_REVERT when the switch value in B is zero and load the stamp frame count.
DisableSwitchMapStamp:
	ld a, b
	or a, a
	ret nz
	ld a, SWITCH_STAMP_REVERT
	ldh [hObjState], a
.loadFrameCount:
	ldh a, [hObjAnimPos]
	cp a, $0e
	jr nz, .readFrameCount
	ld a, $48
	rst RstPlaySound
	ld a, $0e
.readFrameCount:
	add a, LOW(MapStampFrames)
	ld e, a
	ld d, HIGH(MapStampFrames)
	ld a, [de]
	ldh [hObjFrame], a
	ret
