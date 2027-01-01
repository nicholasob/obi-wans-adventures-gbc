; Clear the 54 ordinary object slots, then rebuild the lists with every slot free.
ClearObjectSlots:
	ld hl, wObjects
	ld b, 54
.nextSlot:
	xor a, a
REPT 32
	ld [hl+], a
ENDR
	dec b
	jr nz, .nextSlot

; Each list head holds the low byte of its last entry, initially the head itself.
; Object byte 2 selects a list. Append the object's byte offset in the pointer table.
RebuildObjectLists:
	ld hl, wObjectUpdateList1
	ld [hl], l
	ld l, LOW(wObjectUpdateList2)
	ld [hl], l
	ld l, LOW(wObjectUpdateList3)
	ld [hl], l
	ld l, LOW(wFreeObjCount)
	ld [hl], l
FOR n, 54
	ld a, [wObjects + n * 32 + 2]
	ld l, a
	inc [hl]
	ld l, [hl]
	ld [hl], n * 2
ENDR
	ret
