; Spawn a Battle Droid (TYPE_BATTLE_DROID, update list 2) at hObjX/Y with waypoint hSpawnParam1,
; speed tier hSpawnParam2, and doubly-linked list hSpawnParam3. Called from ExtraSpawnTable entry 0.
SpawnBattleDroid:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_BATTLE_DROID
	inc l
	ld [hl], BATTLE_DROID_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ld a, [hSpawnParam3]
	call AddObjectToList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	ld a, l
	add a, $12
	ld l, a
	ld a, [hSpawnParam1]
	ld [hl+], a
	ld a, [hSpawnParam2]
	ld [hl+], a
	xor a, a
	ld [hl], a
	ld hl, BattleDroidPalette
	ld de, wBattleDroidPalette
	jp AllocSpritePalette

; Three sprite colors (tan/beige) for Battle Droid, each red, blue, green, copied to WRAM3 by AllocSpritePalette.
BattleDroidPalette:
	db $0a, $09, $08, $1e, $1e, $1c, $16, $15, $13

; State jump table for UpdateBattleDroid, indexed by even hObjState ($00..$16).
BattleDroidStates:
	dw BattleDroidInit
	dw BattleDroidPatrol
	dw BattleDroidTurnToPlayer
	dw BattleDroidAim
	dw BattleDroidFire
	dw BattleDroidTakeHit
	dw BattleDroidHitRecover
	dw BattleDroidLaunched
	dw BattleDroidFall
	dw BattleDroidProne
	dw BattleDroidGetUp
	dw BattleDroidExplode
	ASSERT @ - BattleDroidStates == BATTLE_DROID_EXPLODE + 2

; Walk cycle frame indices ($00..$0e, $ff-terminated with 2 trailing $ff bytes).
BattleDroidWalkAnim:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $0c, $0d, $0e, $ff
	db $ff, $ff

; Blaster firing frame sequence ($ff-terminated; shots fire at steps 3 and, on Hard, 10).
BattleDroidFireAnim:
	db $01, $01, $01, $00, $00, $01, $01, $01, $01, $01, $00, $00, $ff

; Hit-recoil frame sequence ($ff-terminated).
BattleDroidHitAnim:
	db $00, $01, $02, $03, $ff

; Death explosion frame sequence ($ff-terminated).
BattleDroidExplodeAnim:
	db $00, $01, $02, $03, $04, $05, $06, $07, $ff

; Force-Push tumble and flicker-out sequence ($80 hides sprite, $ff-terminated).
BattleDroidLaunchAnim:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $08, $08, $08, $08, $08, $08, $08
	db $08, $80, $80, $08, $08, $80, $80, $08, $08, $80, $80, $08, $08, $80, $80, $08
	db $08, $80, $80, $08, $08, $ff

; Knockdown fall frame sequence ($ff-terminated), used by state BATTLE_DROID_FALL (unreferenced entry).
BattleDroidFallAnim:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $ff

; Stand-up frame sequence ($ff-terminated), reverse of BattleDroidFallAnim.
BattleDroidGetUpAnim:
	db $08, $07, $06, $05, $04, $03, $02, $01, $00, $ff

; Update routine of TYPE_BATTLE_DROID. Copies the 31-byte struct at DE
; to HRAM, handles Force Push (hObjState bit 7) or dispatches BattleDroidStates.
UpdateBattleDroid:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	load_fields hObjSpeed, hObjSteerTimer, hObjVar1, hObjVar2, hObjVar3
	ldh a, [hObjState]
	and a, $7f
	cp a, BATTLE_DROID_LAUNCHED
	call c, UpdatePlayerTarget
	call CountOnScreenObject
	ld a, [wBattleDroidPalette]
	ldh [hObjAttr], a
	ldh a, [hObjState]
	rla
	jr nc, .dispatch
	call LaunchBattleDroid
	jr FinishBattleDroidUpdate

.dispatch:
	ld hl, FinishBattleDroidUpdate
	push hl
	ldh a, [hObjState]
	add a, LOW(BattleDroidStates)
	ld l, a
	ld h, HIGH(BattleDroidStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl

; Epilogue of UpdateBattleDroid: queue the sprite unless hidden ($80), register as
; an aim target outside level 4 and launched state BATTLE_DROID_LAUNCHED, and write HRAM back to the struct.
FinishBattleDroidUpdate:
	ldh a, [hObjFrame]
	cp a, $80
	call nz, QueueCurrentFrame
	ld a, [wLevel]
	cp a, LEVEL_VEHICLE
	jr z, .writeBack
	ldh a, [hObjState]
	cp a, BATTLE_DROID_LAUNCHED
	pop hl
	push hl
	call nz, UpdateAimTarget
.writeBack:
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	save_fields hObjSpeed, hObjSteerTimer, hObjVar1, hObjVar2, hObjVar3
	ret

; State BATTLE_DROID_INIT: initialize velocity, push radius, health (hObjVar3 = wEnemyBaseHealth), and enter patrol.
BattleDroidInit:
	xor a, a
	ldh [hObjVar2], a
	ldh [hObjVar1], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjAngle], a
	ld a, $03
	ldh [hObjPushRadius], a
	ld a, [wEnemyBaseHealth]
	ldh [hObjVar3], a
.startPatrol:
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BattleDroidWalkAnim]
	ldh [hObjFrame], a
	ld a, BATTLE_DROID_PATROL
	ldh [hObjState], a
	ld b, $18
	jp SetDirectionAnim8

; State BATTLE_DROID_PATROL: patrol waypoints and animate walk; enter turn state if player < $40.
BattleDroidPatrol:
	call CheckBattleDroidHit
	ret nc
	call FollowWaypoint
	call IsPlayerFarFromBattleDroid
	jr nc, .enterTurn
	call MoveObjectWithPlayerPush
	call GetObjectSpeed
	cp a, $02
	jr nc, .stepWalkAnim
	ld b, $18
	call SetDirectionAnim8
	xor a, a
	ldh [hObjFrame], a
	ret

.stepWalkAnim:
	ld h, $00
	add a, a
	add a, a
	rl h
	add a, a
	rl h
	ld l, a
	push hl
	call UpdateObjectAngle
	ld b, $18
	call SetDirectionAnim8
	pop hl
	ld de, BattleDroidWalkAnim
	call AdvanceAnimFrame
	ret

.enterTurn:
	ld b, $1a
	call SetDirectionAnim8
	xor a, a
	ldh [hObjFrame], a
	ld a, BATTLE_DROID_TURN
	ldh [hObjState], a

; State BATTLE_DROID_TURN: wait out timer hObjVar2, then rotate 1 step/frame toward the player.
BattleDroidTurnToPlayer:
	call CheckBattleDroidHit
	ret nc
	call TickBattleDroidTimer
	ret nz
	call IsPlayerFarFromBattleDroid
	jr c, BattleDroidInit.startPatrol
	call CheckBattleDroidFacingPlayer
	jp nc, IsPlayerFarFromBattleDroid.enterAim
	ld c, a
	sub a, b
	and a, $1f
	cp a, $10
	jr c, .applyTurn
	inc c
	inc c
.applyTurn:
	dec c
	ld a, c
	and a, $1f
	ldh [hObjAngle], a
	ld b, $1a
	call SetDirectionAnim8
	ret

; Compare hObjAngle against the direction toward the player (hPlayerAngle ^ $10).
; Returns A = hObjAngle, B = target angle, carry clear if aligned, carry set otherwise.
CheckBattleDroidFacingPlayer:
	ldh a, [hPlayerAngle]
	xor a, $10
	ld b, a
	ldh a, [hObjAngle]
	cp a, b
	ret z
	scf
	ret

; Carry set if hPlayerDist >= $40 (out of firing range), carry clear if in range.
IsPlayerFarFromBattleDroid:
	ldh a, [hPlayerDist]
	cp a, $40
	ccf
	ret

.enterAim:
	call IsObjOnScreen
	ret nc
	ld a, BATTLE_DROID_AIM
	ldh [hObjState], a
	ld a, $05
	ldh [hObjVar2], a
	ret

; Eight signed (dX, dY) blaster muzzle spawn offsets, indexed by 8-way facing direction.
BattleDroidMuzzleOffsets:
	db $00, $07, $03, $06, $05, $05, $05, $02, $03, $ff, $fe, $00, $fb, $01, $fb, $04

; State BATTLE_DROID_AIM: brief aim delay before firing, aborting if an ally blocks line of sight.
BattleDroidAim:
	call CheckBattleDroidHit
	ret nc
	call TickBattleDroidTimer
	ret nz
	call IsPlayerFarFromBattleDroid
	jp c, BattleDroidInit.startPatrol
	call CheckBattleDroidFacingPlayer
	jr c, BattleDroidPatrol.enterTurn
	call FindVisibleLinkedObject
	ret c
	ld a, $1e
	ldh [hObjVar2], a
	ld a, BATTLE_DROID_FIRE
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BattleDroidFireAnim]
	ldh [hObjFrame], a
	ld b, $1a
	jp SetDirectionAnim8

; State BATTLE_DROID_FIRE: play BattleDroidFireAnim and spawn a blaster bolt at step 3
; (and a second bolt at step 10 on Hard difficulty, wDifficulty != 0).
BattleDroidFire:
	call CheckBattleDroidHit
	ret nc
	ld hl, $0100
	ld de, BattleDroidFireAnim
	call AdvanceAnimFrame
	jp nc, BattleDroidPatrol.enterTurn
	ldh a, [hObjAnimPos]
	cp a, $03
	jr z, .fireShot
	cp a, $0a
	ret nz
	ld a, [wDifficulty]
	or a, a
	ret z
.fireShot:
	ldh a, [hObjAngle]
	rra
	inc a
	rra
	and a, $07
	add a, a
	add a, LOW(BattleDroidMuzzleOffsets)
	ld h, HIGH(BattleDroidMuzzleOffsets)
	jr nc, .gotOffset
	inc h
.gotOffset:
	ld l, a
	ld a, [hl+]
	ld e, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjX]
	add a, e
	ldh [hSpawnX], a
	ldh a, [hObjXHi]
	adc a, d
	ldh [hSpawnXHi], a
	ld a, [hl]
	ld e, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjY]
	add a, e
	ldh [hSpawnY], a
	ldh a, [hObjYHi]
	adc a, d
	ldh [hSpawnYHi], a
	ldh a, [hObjZ]
	add a, $0e
	ldh [hSpawnZ], a
	ld a, $00
	rst RstPlaySound
	ldh a, [hPlayerDist]
	cp a, $0c
	jr nc, .fireAimed
	ldh a, [hObjAngle]
	ldh [hSpawnAngle], a
	ld c, $0e
	jp SpawnAngledBolt

.fireAimed:
	ld hl, wPlayerX
	call GetNextPosDistanceJittered
	ld c, $0e
	jp SpawnAimedBolt

; Decrement Battle Droid cooldown timer hObjVar2 if nonzero; returns Z when elapsed.
TickBattleDroidTimer:
	ldh a, [hObjVar2]
	or a, a
	ret z
	dec a
	ldh [hObjVar2], a
	ret

; Check bolts in flight and player attacks against the Battle Droid.
; Returns carry set if unharmed, carry clear after entering BattleDroidTakeHit.
CheckBattleDroidHit:
	ld b, $05
	call CheckBoltListHit
	jr c, .boltHit
	ld b, $05
	call CheckPlayerAttackHit
	ret c
	call BattleDroidTakeHit
	or a, a
	ret

.boltHit:
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	call BattleDroidTakeHit
	or a, a
	ret

; State BATTLE_DROID_TAKE_HIT (and direct hit entry): enter hit recoil, spawn a hit spark,
; decrement health hObjVar3, and transition to explosion death when it reaches 0.
BattleDroidTakeHit:
	ld a, BATTLE_DROID_RECOVER
	ldh [hObjState], a
	ld b, $1c
	call SetDirectionAnim8
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BattleDroidHitAnim]
	ldh [hObjFrame], a
	ld a, $46
	rst RstPlaySound
	ld b, $0a
	call SpawnHitSparkOffset
	ldh a, [hObjVar3]
	dec a
	ldh [hObjVar3], a
	jr z, BattleDroidHitRecover.startDeath
	ret

; State BATTLE_DROID_RECOVER: play hit-recoil animation while still taking hits, then resume patrol.
BattleDroidHitRecover:
	call CheckBattleDroidHit
	ret nc
	ld hl, $0040
	ld de, BattleDroidHitAnim
	call AdvanceAnimFrame
	ret c
	jp BattleDroidInit.startPatrol

.startDeath:
	ld a, BATTLE_DROID_EXPLODE
	ldh [hObjState], a
	call RemoveObjectFromList
	ld hl, SpriteAnimList22.smallExplosion
	ld a, l
	ldh [hObjAnim], a
	ld a, h
	ldh [hObjAnimHi], a
	ld a, $0d
	ldh [hObjAttr], a
	call Random
	and a, $03
	add a, $08
	rst RstPlaySound
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BattleDroidExplodeAnim]
	ldh [hObjFrame], a
	ret

; State BATTLE_DROID_EXPLODE: play explosion animation with fire palette $0d, then despawn permanently.
BattleDroidExplode:
	ld a, $0d
	ldh [hObjAttr], a
	ld hl, $0080
	ld de, BattleDroidExplodeAnim
	call AdvanceAnimFrame
	ret c
	xor a, a
	jp RecordMapObjectRemovalAndClearState

; Handle Force Push (hObjState bit 7) on Battle Droid: launch away from the player
; into state BATTLE_DROID_LAUNCHED with upward Z velocity $0400 and acknowledge in wPlayerState bit 7.
LaunchBattleDroid:
	ld a, BATTLE_DROID_LAUNCHED
	ldh [hObjState], a
	ld hl, wPlayerState
	set 7, [hl]
	call RemoveObjectFromList
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BattleDroidLaunchAnim]
	ldh [hObjFrame], a
	call CalcPlayerShotVel
	add hl, hl
	xor a, a
	sub a, l
	ldh [hObjVelY], a
	ld a, $00
	sbc a, h
	ldh [hObjVelYHi], a
	ld l, e
	ld h, d
	add hl, hl
	xor a, a
	sub a, l
	ldh [hObjVelX], a
	ld a, $00
	sbc a, h
	ldh [hObjVelXHi], a
	call UpdateObjectAngle
	rra
	inc a
	rra
	and a, $07
	xor a, $04
	ld b, $1e
	call GetDirectionAnimPtr
	ldh [hObjAnim], a
	ld a, h
	ldh [hObjAnimHi], a
	ld a, $00
	ldh [hObjVar1], a
	ld a, $04
	ldh [hObjVar2], a
	ret

; State BATTLE_DROID_LAUNCHED: fly and bounce under gravity (Z vel in hObjVar2:hObjVar1, Z frac in hObjVar3)
; while flickering out, then permanently remove the object.
BattleDroidLaunched:
	call ApplyDragBothEighth
	call MoveObjectXY
	ldh a, [hObjVar1]
	ld l, a
	ldh a, [hObjVar2]
	ld h, a
	ld de, $ff9c ; constant, gravity (-$64 in signed 8.8)
	add hl, de
	ldh a, [hObjVar3]
	add a, l
	ldh [hObjVar3], a
	ldh a, [hObjZ]
	adc a, h
	ldh [hObjZ], a
	ldh a, [hObjZ]
	bit 7, a
	jr z, .storeVelZ
	ld b, a
	xor a, a
	sub a, b
	ldh [hObjZ], a
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
	sra h
	rr l
.storeVelZ:
	ld a, l
	ldh [hObjVar1], a
	ld a, h
	ldh [hObjVar2], a
	ld hl, $0100
	ld de, BattleDroidLaunchAnim
	call AdvanceAnimFrame
	ret c
	ld a, $80
	ldh [hObjFrame], a
	jp RecordMapObjectRemovalAndClearState

; Unreferenced. Enter the non-lethal knockdown state BATTLE_DROID_FALL, disabling push collision (hObjPushRadius = 0).
BattleDroidEnterKnockdown:
	ld a, BATTLE_DROID_FALL
	ldh [hObjState], a
	xor a, a
	ldh [hObjPushRadius], a
	ld b, $1e
	call SetDirectionAnim8
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BattleDroidFallAnim]
	ldh [hObjFrame], a
	ret

; State BATTLE_DROID_FALL: play BattleDroidFallAnim, then wait 128..159 frames in state BATTLE_DROID_PRONE.
BattleDroidFall:
	ld hl, $0100
	ld de, BattleDroidFallAnim
	call AdvanceAnimFrame
	ret c
	call Random
	and a, $1f
	add a, $80
	ldh [hObjVar2], a
	ld a, BATTLE_DROID_PRONE
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BattleDroidGetUpAnim]
	ldh [hObjFrame], a
	ret

; State BATTLE_DROID_PRONE: stay prone until hObjVar2 reaches 0, then restore hObjPushRadius = 3 and enter state BATTLE_DROID_GET_UP.
BattleDroidProne:
	ldh a, [hObjVar2]
	dec a
	ldh [hObjVar2], a
	ret nz
	ld a, BATTLE_DROID_GET_UP
	ldh [hObjState], a
	ld a, $03
	ldh [hObjPushRadius], a
	ret

; State BATTLE_DROID_GET_UP: play BattleDroidGetUpAnim, then resume patrol.
BattleDroidGetUp:
	ld hl, $0080
	ld de, BattleDroidGetUpAnim
	call AdvanceAnimFrame
	ret c
	jp BattleDroidInit.startPatrol
