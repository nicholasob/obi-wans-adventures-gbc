; Take an object from the free pool. Returns carry if empty, otherwise HL points to the object.
AllocateObjectSlot:
	ld hl, wFreeObjCount
	ld a, [hl]
	ld l, a
	sub a, $01
	ret c
	ld [wFreeObjCount], a
	ld a, [hl]
	add a, LOW(ObjectSlotAddresses)
	ld l, a
	ld h, HIGH(ObjectSlotAddresses)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ret

; Rebuild the object lists, then dispatch the special object and each of the three active lists.
; Each list is visited from its last entry to its first. Restores the caller's ROM bank.
UpdateObjects:
	ldh a, [hRomBank]
	push af
	ld a, BANK(RebuildObjectLists)
	set_rom_bank
	call RebuildObjectLists
	ld a, [wPlayerList]
	or a, a
	ld hl, wPlayerObject
	call nz, DispatchObjectUpdate
	ld hl, wObjectUpdateList1
	ld a, [hl]
	cp a, l
	jr z, .secondList
	ld l, a
.updateFirstList:
	ld a, [hl-]
	push hl
	call UpdateObjectByOffset
	pop hl
	ld a, l
	cp a, LOW(wObjectUpdateList1)
	jr nz, .updateFirstList
.secondList:
	ld hl, wObjectUpdateList2
	ld a, [hl]
	cp a, l
	jr z, .thirdList
	ld l, a
.updateSecondList:
	ld a, [hl-]
	push hl
	call UpdateObjectByOffset
	pop hl
	ld a, l
	cp a, LOW(wObjectUpdateList2)
	jr nz, .updateSecondList
.thirdList:
	ld hl, wObjectUpdateList3
	ld a, [hl]
	cp a, l
	jr z, .checkSpecialObject
	ld l, a
.updateThirdList:
	ld a, [hl-]
	push hl
	call UpdateObjectByOffset
	pop hl
	ld a, l
	cp a, LOW(wObjectUpdateList3)
	jr nz, .updateThirdList
.checkSpecialObject:
	ld a, [wPlayerList]
	or a, a
	jr z, .restoreBank
	ld a, [wPlayerObject]
	cp a, TYPE_PLAYER
	jr nz, .restoreBank
	ld a, BANK(FinishPlayerUpdate)
	set_rom_bank
	ld de, wPlayerObject
	call FinishPlayerUpdate
.restoreBank:
	pop af
	set_rom_bank
	ret

; Record object pointer-table byte offset A, resolve it to HL and dispatch its update.
UpdateObjectByOffset:
	ld [wCurrentObjectSlotOffset], a
	add a, LOW(ObjectSlotAddresses)
	ld l, a
	ld h, HIGH(ObjectSlotAddresses)
	ld a, [hl+]
	ld h, [hl]
	ld l, a

; Tail-call the update for the object at HL. DE receives the object's address.
; The first object byte is a byte offset into the far handler table.
DispatchObjectUpdate:
	ld e, l
	ld d, h
	ld l, [hl]
	ld h, HIGH(ObjectUpdateRoutines)
	ld a, [hl+]
	set_rom_bank
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl

; Reset the object slots and rebuild the lists, restoring the caller's ROM bank.
ResetObjects:
	ldh a, [hRomBank]
	push af
	ld a, BANK(ClearObjectSlots)
	set_rom_bank
	call ClearObjectSlots
	pop af
	set_rom_bank
	ret
