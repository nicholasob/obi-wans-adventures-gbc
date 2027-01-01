; Spawn TYPE_SCANNING_TURRET at current XY with angle, room flag index and rotation rate from hSpawnParam1, hSpawnParam3 and hSpawnParam2.
SpawnScanningTurret:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_SCANNING_TURRET
	inc l
	ld [hl], SCANNING_TURRET_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	call AddObjectToList7
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	ld a, l
	add a, $11
	ld l, a
	save_fields hSpawnParam1, hSpawnParam3, hSpawnParam2
	ld hl, ScanningTurretPalette
	ld de, wTurretPalette
	jp AllocSpritePalette

; Three colors for the scanning turret, each red, blue, green.
ScanningTurretPalette:
	db $06, $06, $06
	db $12, $14, $13
	db $0c, $0d, $0c

; Four state handlers indexed by even state.
ScanningTurretStates:
	dw InitScanningTurret
	dw ScanForPlayer
	dw FireScanningTurret
	dw WaitForTurretFlag
	ASSERT @ - ScanningTurretStates == SCANNING_TURRET_WAIT_FLAG + 2

; Mark incoming bolts spent with a spark, run the state for object DE and queue its sprite.
UpdateScanningTurret:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjCounterIndex
	load_fields hObjRate, hObjVar2, hTurretTurn, hTurretTurnTimer, hTurretSparkTimer
	ld b, $08
	call CheckBoltListHit
	jr nc, .dispatch
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	ld b, $04
	call SpawnHitSparkOffset
.dispatch:
	ld hl, .draw
	push hl
	ldh a, [hObjState]
	add a, LOW(ScanningTurretStates)
	ld l, a
	ld h, HIGH(ScanningTurretStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.draw:
	ld a, [wTurretPalette]
	call QueueCurrentFrameWithAttributes
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjCounterIndex
	save_fields hObjRate, hObjVar2, hTurretTurn, hTurretTurnTimer, hTurretSparkTimer
	ret

; Flag index $ff starts scanning immediately. Otherwise wait for the room flag.
InitScanningTurret:
	xor a, a
	ldh [hObjFrame], a
	ld a, $08
	ldh [hObjPushRadius], a
	ld b, $40
	call SetDirectionAnim16
	ldh a, [hObjCounterIndex]
	inc a
	jp nz, InitTurretSparks
.scan:
	ld a, SCANNING_TURRET_SCAN
	ldh [hObjState], a

; Accumulate angular speed and start a burst when facing the player within range.
ScanForPlayer:
	ldh a, [hObjRate]
	ld b, a
	ldh a, [hObjVar2]
	add a, b
	ldh [hObjVar2], a
	jr nc, .checkRange
	ldh a, [hObjAngle]
	inc a
	and a, $1f
	ldh [hObjAngle], a
	ld b, $40
	call SetDirectionAnim16
.checkRange:
	ld b, $80
	call CheckPlayerInRange
	jr c, .done
	call DirectionFromQuadrantVector
	ld c, a
	ldh a, [hObjAngle]
	xor a, $10
	cp a, c
	jr z, .beginBurst
.done:
	ret

.beginBurst:
	ld a, $19
	ldh [hObjVar2], a
	ld a, SCANNING_TURRET_FIRE
	ldh [hObjState], a
	ret

; Fire paired bolts at countdown values 24 and 21, then resume scanning after underflow.
FireScanningTurret:
	ldh a, [hObjVar2]
	dec a
	ldh [hObjVar2], a
	cp a, $18
	jr z, .fire
	inc a
	jr z, InitScanningTurret.scan
	cp a, $16
	ret nz
.fire:
	ldh a, [hObjAngle]
	inc a
	rra
	and a, $0f
	add a, a
	add a, a
	add a, LOW(ScanningTurretMuzzles)
	ld h, HIGH(ScanningTurretMuzzles)
	jr nc, .offsets
	inc h
.offsets:
	ld l, a
	call ReadMuzzleOffset
	push hl
	ldh a, [hObjZ]
	add a, $08
	ldh [hSpawnZ], a
	ldh a, [hObjAngle]
	ldh [hSpawnAngle], a
	ld c, $0e
	call SpawnAngledBolt
	pop hl
	call ReadMuzzleOffset
	ld c, $0e
	call SpawnAngledBolt
	ld a, $05
	rst RstPlaySound
	ret

; Two signed (X,Y) muzzle offsets for each of 16 directions.
ScanningTurretMuzzles:
	db $fe, $09, $02, $09
	db $02, $08, $05, $07
	db $05, $06, $07, $05
	db $09, $05, $0a, $03
	db $0a, $03, $0a, $00
	db $0a, $00, $09, $fd
	db $09, $fd, $06, $fb
	db $06, $fb, $02, $fa
	db $02, $fa, $ff, $fa
	db $fe, $fa, $fa, $fb
	db $fa, $fb, $f7, $fd
	db $f7, $fd, $f6, $00
	db $f6, $00, $f6, $03
	db $f6, $03, $f7, $05
	db $f7, $06, $fb, $08
	db $fb, $08, $fe, $09

; Set initial turn direction and timers for the inactive turret.
InitTurretSparks:
	ld a, $01
	ldh [hTurretTurn], a
	ld a, $05
	ldh [hTurretTurnTimer], a
	ld a, $0a
	ldh [hTurretSparkTimer], a
	ld a, SCANNING_TURRET_WAIT_FLAG
	ldh [hObjState], a

; Turn randomly and emit sparks until the indexed room counter becomes nonzero.
WaitForTurretFlag:
	ldh a, [hTurretTurn]
	ld b, a
	ldh a, [hObjAngle]
	add a, b
	and a, $1f
	ldh [hObjAngle], a
	ldh a, [hTurretTurnTimer]
	dec a
	jr nz, .setTimer
	call Random
	ld a, h
	and a, $03
	dec a
	cp a, $02
	jr nz, .setTurn
	xor a, a
.setTurn:
	ldh [hTurretTurn], a
	ld a, l
	and a, $1f
	add a, $04
.setTimer:
	ldh [hTurretTurnTimer], a
	ld b, $40
	call SetDirectionAnim16
	ldh a, [hObjCounterIndex]
	add a, LOW(wRoomCounters)
	ld l, a
	ld h, HIGH(wRoomCounters)
	ld a, [hl]
	or a, a
	jp nz, InitScanningTurret.scan
	ldh a, [hTurretSparkTimer]
	dec a
	ldh [hTurretSparkTimer], a
	ret nz
	call Random
	and a, $1f
	add a, $08
	ldh [hTurretSparkTimer], a
	ld b, $06
	call SpawnHitSparkOffset
	ret
