; Place a low turret at the right edge of the cell firing toward positive X.
SpawnEastLowTurret:
	ld b, $01
	jr SpawnWestLowTurret.allocate

; Place a low turret at the left edge of the cell firing toward negative X.
SpawnWestLowTurret:
	ld b, $00
.allocate:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_FIXED_TURRET
	inc l
	ld [hl], $01
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ld c, $19
	ld a, b
	or a, a
	ld a, $1c
	jr z, .storeAngle
	ld a, $04
	ld bc, $0f99 ; constant, X offset and saved turret parameter
.storeAngle:
	ld [hl+], a
	ld a, c
	jr SpawnDualTurret.storeHeight

; Place a two-height turret in the cell at hSpawnCellX,hSpawnCellY. C selects the side.
SpawnDualTurret:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_FIXED_TURRET
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ld a, c
	sub a, $5c
	ld b, $0c
	ld a, $04
	jr nz, .storeAngle
	ld a, $1c
	ld b, $04
.storeAngle:
	ld [hl+], a
	ld a, $17
.storeHeight:
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ldh a, [hSpawnCellX]
	ld d, a
	ldh a, [hSpawnCellY]
	ld e, a
	ld a, d
	swap a
	and a, $f0
	add a, b
	ld [hl+], a
	ld a, d
	swap a
	and a, $0f
	ld [hl+], a
	ld a, e
	swap a
	and a, $f0
	add a, $0c
	ld [hl+], a
	ld a, e
	swap a
	and a, $0f
	ld [hl+], a
	ld a, $01
	ld [hl+], a
	xor a, a
	ld [hl], a
	ret

; Eight phases. Bits zero and one fire at heights 8 and 23. Bit two is ignored.
TurretShotPattern:
	db %101, %010, 0, 0, 0, 0, 0, 0

; Run the turret at DE. Hits disable it for 200 ticks. Only visible turrets fire.
UpdateFixedTurret:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hSpawnAngle
	ld d, h
	ld e, l
	ld a, [hl+]
	ldh [hObjCounterIndex], a ; preserved, unused by either firing pattern
	load_fields hObjFrame, hObjAnimFrac, hObjX
	ldh [hSpawnX], a
	ld a, [hl+]
	ldh [hObjXHi], a
	ldh [hSpawnXHi], a
	ld a, [hl+]
	ldh [hObjY], a
	ldh [hSpawnY], a
	ld a, [hl+]
	ldh [hObjYHi], a
	ldh [hSpawnYHi], a
	ld a, [hl+]
	ldh [hObjVar1], a
	ld a, [hl+]
	or a, a
	jr z, .checkDisabled
	dec a
.checkDisabled:
	ldh [hObjVar2], a ; disabled ticks remaining
	jp nz, .save
	call UpdatePlayerTarget
	ld b, $02
	call CheckBoltListHit
	jr c, .boltHit
	ld b, $08
	call CheckPlayerAttackHit
	jr c, .checkVisible
	ld b, $0a
	call SpawnHitSparkOffset
	jr .damage

.boltHit:
	dec l
	dec l
	ld [hl], BOLT_REMOVE
.damage:
	ld hl, hObjVar1
	dec [hl]
	jr nz, .checkVisible
	inc [hl]
	ld a, $c8
	ldh [hObjVar2], a
	ld a, $46
	rst RstPlaySound
.checkVisible:
	ldh a, [hCameraX]
	ld l, a
	ldh a, [hCameraXHi]
	ld h, a
	ldh a, [hObjX]
	sub a, l
	ld c, a
	ldh a, [hObjXHi]
	sbc a, h
	jr nz, .save
	ld a, c
	cp a, $a0
	jr nc, .save
	ldh a, [hCameraY]
	ld l, a
	ldh a, [hCameraYHi]
	ld h, a
	ldh a, [hObjY]
	sub a, l
	ld c, a
	ldh a, [hObjYHi]
	sbc a, h
	jr nz, .save
	ld a, c
	cp a, $90
	jr nc, .save
	ldh a, [hObjAnimFrac]
	inc a
	and a, $03
	ldh [hObjAnimFrac], a
	jr nz, .save
	ldh a, [hObjState]
	or a, a
	jr nz, .lowTurret
	ldh a, [hObjFrame]
	inc a
	and a, $07
	ldh [hObjFrame], a
	add a, LOW(TurretShotPattern)
	ld l, a
	ld h, HIGH(TurretShotPattern)
	ld b, [hl]
	ld c, $0e
	rr b
	jr nc, .highShot
	push bc
	ld a, $08
	ldh [hSpawnZ], a
	call SpawnAngledBolt
	ld a, $05
	rst RstPlaySound
	pop bc
.highShot:
	rr b
	jr nc, .save
	ld a, $17
	ldh [hSpawnZ], a
	call SpawnAngledBolt
	ld a, $05
	rst RstPlaySound
.save:
	pop hl
	save_fields hObjType, hObjState, hObjList, hSpawnAngle, hObjCounterIndex
	save_fields hObjFrame, hObjAnimFrac, hObjX, hObjXHi, hObjY, hObjYHi, hObjVar1, hObjVar2
	ret

.lowTurret:
	ldh a, [hObjFrame]
	inc a
	and a, $03
	ldh [hObjFrame], a
	jr nz, .save
	ld a, $06
	ldh [hSpawnZ], a
	ld c, $0e
	call SpawnAngledBolt
	ld a, $05
	rst RstPlaySound
	jr .save
