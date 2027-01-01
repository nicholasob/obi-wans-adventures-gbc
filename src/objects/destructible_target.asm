; Map-cell spawner for destructible targets (TYPE_DESTRUCTIBLE_TARGET, update list 2). C is the index in CellSpawnTable ($35 to $37),
; which selects room counter C - $25. Reads the map stamp shape as parameter byte into hObjAnimPos and B. If the counter
; is at 2 it only shifts the metatiles of the shape. Quirk: by the shape number, B is not set to 1 first.
SpawnDestructibleTarget:
	call ReadParamByte
	ld a, c
	sub a, $25
	ldh [hObjCounterIndex], a
	add a, LOW(wRoomCounters)
	ld e, a
	ld d, HIGH(wRoomCounters)
	ld a, [de]
	ld c, a
	cp a, $02
	jr nz, .spawn
	ldh a, [hSpawnCellX]
	ldh [hObjCellX], a
	ldh a, [hSpawnCellY]
	ldh [hObjCellY], a
	jp ShiftMetatileShape

.spawn:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_DESTRUCTIBLE_TARGET
	inc l
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnCellX]
	ld [hl+], a
	inc a
	swap a
	ld b, a
	ldh a, [hSpawnCellY]
	ld [hl+], a
	inc a
	swap a
	ld c, a
	ldh a, [hObjCounterIndex]
	ld [hl+], a
	ld a, b
	and a, $f0
	ld [hl+], a
	ld a, b
	and a, $0f
	ld [hl+], a
	ld a, c
	and a, $f0
	add a, $08
	ld [hl+], a
	ld a, c
	and a, $0f
	ld [hl+], a
	ldh a, [hObjAnimPos]
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld [hl], a
	ret

; Update routine for TYPE_DESTRUCTIBLE_TARGET (destructible map target). Counts projectile hits
; (radius $28) in wRoomCounters[hObjCounterIndex]; spawns random sparks from 4..19 hits and shifts metatiles
; (b = 1) then removes itself with SFX $0b at 20 hits.
UpdateDestructibleTarget:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY, hObjCounterIndex
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjAnimPos, hObjAnimFrac
	load_fields hObjFrame
	ld b, $28
	call CheckBoltListHit
	push af
	jr nc, .noBoltHit
	dec l
	dec l
	ld a, [hl]
	cp a, BOLT_INIT
	jr z, .noBoltHit
	ld [hl], BOLT_UNLINK
	ld a, $46
	rst RstPlaySound
.noBoltHit:
	ldh a, [hObjCounterIndex]
	add a, LOW(wRoomCounters)
	ld l, a
	ld h, HIGH(wRoomCounters)
	pop af
	jr nc, .checkHits
	inc [hl]
.checkHits:
	ld a, [hl]
	cp a, $14
	jr c, .maybeSpark
	ld b, $01
	call ShiftMetatileShape
	xor a, a
	ldh [hObjList], a
	ld a, $0b
	rst RstPlaySound
.maybeSpark:
	cp a, $04
	jr c, .writeBack
	add a, a
	add a, a
	ld b, a
	ldh a, [hObjAnimFrac]
	add a, b
	ldh [hObjAnimFrac], a
	jr nc, .writeBack
	call Random
	and a, $1f
	add a, LOW(SineTable)
	ld l, a
	ld h, HIGH(SineTable)
	jr nc, .noCarry
	inc h
.noCarry:
	ld c, [hl]
	ld a, c
	rla
	sbc a, a
	ld b, a
	sra c
	sra c
	sra c
	ldh a, [hObjX]
	add a, c
	ldh [hSpawnX], a
	ldh a, [hObjXHi]
	adc a, b
	ldh [hSpawnXHi], a
	ld a, l
	add a, $08
	and a, $1f
	add a, LOW(SineTable)
	ld l, a
	ld c, [hl]
	ld a, c
	rla
	sbc a, a
	ld b, a
	sra c
	sra c
	sra c
	sra c
	ldh a, [hObjY]
	add a, c
	ldh [hSpawnY], a
	ldh a, [hObjYHi]
	adc a, b
	ldh [hSpawnYHi], a
	ldh a, [hObjZ]
	add a, $08
	ldh [hSpawnZ], a
	call SpawnHitSparkB
.writeBack:
	pop hl
	save_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY, hObjCounterIndex
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjAnimPos, hObjAnimFrac
	save_fields hObjFrame
	ret
