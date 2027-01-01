; Spawn a melee enemy (TYPE_MELEE_ENEMY, update list 2) at hObjX/Y with waypoint hSpawnParam1,
; speed tier hSpawnParam2, and doubly-linked list hSpawnParam3. Called from ExtraSpawnTable entry 2
; (brown-palette Coruscant and Catacombs melee fighter).
SpawnMeleeEnemy:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_MELEE_ENEMY
	inc l
	ld [hl], MELEE_ENEMY_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnParam3]
	call AddObjectToList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	ld a, l
	add a, $12
	ld l, a
	ldh a, [hSpawnParam1]
	ld [hl+], a
	ldh a, [hSpawnParam2]
	ld [hl+], a
	xor a, a
	ld [hl], a
	ld hl, MeleeEnemyPalette
	ld de, wMeleeEnemyPalette
	jp AllocSpritePalette

; Three sprite colors (black/tan/brown) for the melee enemy, each red, blue, green, copied to WRAM3.
MeleeEnemyPalette:
	db $02, $01, $01, $18, $14, $12, $0c, $09, $08

; State jump table for UpdateMeleeEnemy, indexed by even hObjState ($00..$18).
MeleeEnemyStates:
	dw MeleeEnemyInit
	dw MeleeEnemyPatrol
	dw MeleeEnemyTurnToPlayer
	dw MeleeEnemyStartLightAttack
	dw MeleeEnemyStartHeavyAttack
	dw MeleeEnemyLightAttack
	dw MeleeEnemyHeavyAttack
	dw MeleeEnemyTakeHit
	dw MeleeEnemyHitRecover
	dw MeleeEnemyBlock
	dw MeleeEnemyPushed
	dw MeleeEnemyFall
	dw MeleeEnemyDisappear
	ASSERT @ - MeleeEnemyStates == MELEE_ENEMY_DISAPPEAR + 2

; Walk cycle frame indices ($00..$0e, $ff-terminated; 5 trailing unused bytes).
; Shared with the blue duelist in src/objects/duelist.asm.
MeleeEnemyWalkAnim:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $0c, $0d, $0e, $ff
	db $ff, $ff, $00, $01, $ff

; Hit-recoil frame sequence ($ff-terminated), followed by two unreferenced sequences
; ($00..$07 and $00,$01,$02,$02,$02). Shared with src/objects/duelist.asm.
MeleeEnemyHitAnim:
	db $00, $01, $01, $00, $ff
	db $00, $01, $02, $03, $04, $05, $06, $07, $ff
	db $00, $01, $02, $02, $02, $ff

; Light melee attack frame sequence ($03..$09, $ff-terminated; hits on frame $07).
; Shared with src/objects/duelist.asm.
MeleeEnemyLightAttackAnim:
	db $03, $04, $05, $06, $07, $08, $09, $ff

; Heavy knockback melee attack sequence ($0a..$13, $ff-terminated; hits on frame $11),
; plus 3 trailing unused bytes ($14, $15, $ff). Shared with src/objects/duelist.asm.
MeleeEnemyHeavyAttackAnim:
	db $0a, $0b, $0c, $0d, $0e, $0f, $10, $11, $12, $13, $ff
	db $14, $15, $ff

; Lightsaber block/parry frame sequence ($ff-terminated). Shared with src/objects/duelist.asm.
MeleeEnemyBlockAnim:
	db $10, $10, $10, $10, $11, $12, $13, $ff

; First-stage death fall frame sequence ($00..$06, $ff-terminated). Shared with src/objects/duelist.asm.
MeleeEnemyFallAnim:
	db $00, $01, $02, $03, $04, $05, $06, $ff

; Frame sequence of the disappearing body ($00..$05, $ff-terminated). Shared with src/objects/duelist.asm.
MeleeEnemyDisappearAnim:
	db $00, $01, $02, $03, $04, $05, $ff

; Update routine of TYPE_MELEE_ENEMY: patrolling melee enemy (Coruscant and Catacombs)
; with light/heavy attacks, 50% frontal lightsaber block, and 3-damage Force Push knockback.
UpdateMeleeEnemy:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	load_fields hObjSpeed, hObjSteerTimer, hObjVar1, hObjVar2, hObjVar3
	call UpdatePlayerTarget
	call CountOnScreenObject
	ldh a, [hObjState]
	add a, a
	jr nc, .dispatch
	srl a
	cp a, MELEE_ENEMY_FALL
	jr nc, .clearPushBit
	call PushMeleeEnemy
	jr .ackPush

.clearPushBit:
	ldh [hObjState], a
.ackPush:
	ld hl, wPlayerState
	set 7, [hl]
.dispatch:
	ld hl, .afterState
	push hl
	ldh a, [hObjState]
	add a, LOW(MeleeEnemyStates)
	ld l, a
	ld h, HIGH(MeleeEnemyStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl

.afterState:
	ld a, [wMeleeEnemyPalette]
	ldh [hObjAttr], a
	call QueueCurrentFrame
	ldh a, [hObjState]
	cp a, MELEE_ENEMY_PUSHED
	jr nc, .writeBack
	pop hl
	push hl
	call UpdateAimTarget
.writeBack:
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	save_fields hObjSpeed, hObjSteerTimer, hObjVar1, hObjVar2, hObjVar3
	ret

; State MELEE_ENEMY_INIT: initialize velocity, push radius, health (hObjVar3 = wEnemyBaseHealth), and enter patrol.
MeleeEnemyInit:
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
	ld a, [MeleeEnemyWalkAnim]
	ldh [hObjFrame], a
	ld a, MELEE_ENEMY_PATROL
	ldh [hObjState], a
	ld b, $2e
	jp SetDirectionAnim8

; State MELEE_ENEMY_PATROL: patrol waypoints and animate walk; enter turn state if player < $14.
MeleeEnemyPatrol:
	call CheckMeleeEnemyHit
	ret nc
	call FollowWaypoint
	call IsPlayerInMeleeRange
	jr c, .enterTurn
	call MoveObjectWithPlayerPush
	call GetObjectSpeed
	cp a, $02
	jr nc, .stepWalkAnim
	xor a, a
	ldh [hObjFrame], a
	ret

.stepWalkAnim:
	ld h, $00
	add a, a
	add a, a
	ld l, a
	add hl, hl
	push hl
	call UpdateObjectAngle
	ld b, $2e
	call SetDirectionAnim8
	pop hl
	ld de, MeleeEnemyWalkAnim
	call AdvanceAnimFrame
	ret

.enterTurn:
	ld b, $30
	call SetDirectionAnim8
	xor a, a
	ldh [hObjFrame], a
	ld a, MELEE_ENEMY_TURN
	ldh [hObjState], a

; State MELEE_ENEMY_TURN: turn 1 step every 2 frames toward the player, then pick an attack.
MeleeEnemyTurnToPlayer:
	call CheckMeleeEnemyHit
	ret nc
	call TickMeleeEnemyTimer
	ret nz
	call IsPlayerInMeleeRange
	jr nc, MeleeEnemyInit.startPatrol
	call CheckMeleeEnemyFacingPlayer
	jp nc, CheckMeleeEnemyFacingPlayer.pickAttack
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
	ld b, $30
	call SetDirectionAnim8
	ld a, $01
	ldh [hObjVar2], a
	ret

; Carry set if hPlayerDist < $14 (in melee range), carry clear otherwise.
IsPlayerInMeleeRange:
	ldh a, [hPlayerDist]
	cp a, $14
	ret

; Compare hObjAngle against direction toward player (hPlayerAngle ^ $10).
; Returns A = hObjAngle, B = target angle, carry clear if aligned, carry set otherwise.
CheckMeleeEnemyFacingPlayer:
	ldh a, [hPlayerAngle]
	xor a, $10
	ld b, a
	ldh a, [hObjAngle]
	cp a, b
	ret z
	scf
	ret

.pickAttack:
	call Random
	and a, $01
	jr nz, .lightAttack
	ld a, MELEE_ENEMY_START_HEAVY_ATTACK
	jr .setAttackState

.lightAttack:
	ld a, MELEE_ENEMY_START_LIGHT_ATTACK
.setAttackState:
	ldh [hObjState], a
	ld a, $04
	ldh [hObjVar2], a
	ret

; Unreferenced. Eight signed (dX, dY) directional offsets (6x3 ellipse).
MeleeEnemyDirOffsets:
	db $00, $03, $04, $02, $06, $00, $04, $fe, $00, $fd, $fc, $fe, $fa, $00, $fc, $02

; State MELEE_ENEMY_START_LIGHT_ATTACK: wait out windup timer hObjVar2, then start light attack (state MELEE_ENEMY_LIGHT_ATTACK).
MeleeEnemyStartLightAttack:
	call CheckMeleeEnemyHit
	ret nc
	call TickMeleeEnemyTimer
	ret nz
	call IsPlayerInMeleeRange
	jp nc, MeleeEnemyInit.startPatrol
	call CheckMeleeEnemyFacingPlayer
	jr c, MeleeEnemyPatrol.enterTurn
	ld a, MELEE_ENEMY_LIGHT_ATTACK
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [MeleeEnemyLightAttackAnim]
	ldh [hObjFrame], a
	ld b, $30
	jp SetDirectionAnim8

; State MELEE_ENEMY_LIGHT_ATTACK: play MeleeEnemyLightAttackAnim; deal 1 damage on frame $07 if in range.
MeleeEnemyLightAttack:
	call CheckMeleeEnemyHit
	ret nc
	ld hl, $0080
	ld de, MeleeEnemyLightAttackAnim
	call AdvanceAnimFrame
	jp nc, MeleeEnemyPatrol.enterTurn
	ldh a, [hObjFrame]
	cp a, $07
	ret c
	cp a, $08
	ret nc
	ld b, $14
	call IsPlayerInMeleeRange
	ret nc
	call QueuePlayerDamage1
	ret

; State MELEE_ENEMY_START_HEAVY_ATTACK: wait out windup timer hObjVar2, then start heavy knockback attack (state MELEE_ENEMY_HEAVY_ATTACK).
MeleeEnemyStartHeavyAttack:
	call CheckMeleeEnemyHit
	ret nc
	call TickMeleeEnemyTimer
	ret nz
	call IsPlayerInMeleeRange
	jp nc, MeleeEnemyInit.startPatrol
	call CheckMeleeEnemyFacingPlayer
	jp c, MeleeEnemyPatrol.enterTurn
	ld a, MELEE_ENEMY_HEAVY_ATTACK
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [MeleeEnemyHeavyAttackAnim]
	ldh [hObjFrame], a
	ld b, $30
	jp SetDirectionAnim8

; State MELEE_ENEMY_HEAVY_ATTACK: play MeleeEnemyHeavyAttackAnim; on frame $11 knock back player if in range.
MeleeEnemyHeavyAttack:
	call CheckMeleeEnemyHit
	ret nc
	ld hl, $0080
	ld de, MeleeEnemyHeavyAttackAnim
	call AdvanceAnimFrame
	jp nc, MeleeEnemyPatrol.enterTurn
	ldh a, [hObjFrame]
	cp a, $11
	ret c
	cp a, $12
	ret nc
	ld b, $14
	call IsPlayerInMeleeRange
	ret nc
	ld a, $4a
	rst RstPlaySound
	jp KnockbackPlayer

; Decrement melee enemy cooldown timer hObjVar2 if nonzero; returns Z when elapsed.
TickMeleeEnemyTimer:
	ldh a, [hObjVar2]
	or a, a
	ret z
	dec a
	ldh [hObjVar2], a
	ret

; Check bolt and lightsaber hits against the melee enemy. Lightsaber attacks from
; the front have a 50% chance to trigger a block (state MELEE_ENEMY_BLOCK, forcing wPlayerState = PLAYER_WALK).
; Returns carry set if unharmed, carry clear after entering MeleeEnemyTakeHit.
CheckMeleeEnemyHit:
	ld b, $03
	call CheckBoltListHit
	jr c, .boltHit
	ld b, $05
	call CheckPlayerAttackHit
	ret c
	ldh a, [hPlayerAngle]
	ld b, a
	ldh a, [hObjAngle]
	sub a, b
	add a, $18
	and a, $1f
	cp a, $10
	jr nc, .takeHit
	call Random
	cp a, $80
	jp nc, MeleeEnemyDisappear.startBlock
.takeHit:
	call MeleeEnemyTakeHit
	or a, a
	ret

.boltHit:
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	call MeleeEnemyTakeHit
	or a, a
	ret

; State MELEE_ENEMY_TAKE_HIT (and direct hit entry): enter hit recoil, spawn a hit spark,
; decrement health hObjVar3, and start death fall when it reaches 0.
MeleeEnemyTakeHit:
	ld a, MELEE_ENEMY_RECOVER
	ldh [hObjState], a
	ld a, $46
	rst RstPlaySound
	ld b, $32
	call SetDirectionAnim8
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [MeleeEnemyHitAnim]
	ldh [hObjFrame], a
	ld b, $0a
	call SpawnHitSparkOffset
	ldh a, [hObjVar3]
	dec a
	ldh [hObjVar3], a
	jr z, MeleeEnemyHitRecover.startDeath
	ret

; State MELEE_ENEMY_RECOVER: play hit-recoil animation while still taking hits, then resume patrol.
MeleeEnemyHitRecover:
	call CheckMeleeEnemyHit
	ret nc
	ld hl, $0040
	ld de, MeleeEnemyHitAnim
	call AdvanceAnimFrame
	ret c
	jp MeleeEnemyInit.startPatrol

.startDeath:
	ld a, MELEE_ENEMY_FALL
	ldh [hObjState], a
	ld b, $32
	call SetDirectionAnim8
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [MeleeEnemyFallAnim]
	ldh [hObjFrame], a
	ret

; State MELEE_ENEMY_FALL: play first death fall sequence, then let the body disappear.
MeleeEnemyFall:
	ld hl, $0080
	ld de, MeleeEnemyFallAnim
	call AdvanceAnimFrame
	ret c
	jp .startDisappear

.startDisappear:
	ld a, MELEE_ENEMY_DISAPPEAR
	ldh [hObjState], a
	ld b, $34
	call SetDirectionAnim8
	call RemoveObjectFromList
	call RecordMapObjectRemoval
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [MeleeEnemyDisappearAnim]
	ldh [hObjFrame], a
	ret

; State MELEE_ENEMY_DISAPPEAR: the body disappears, then free the object slot.
MeleeEnemyDisappear:
	ld hl, $0080
	ld de, MeleeEnemyDisappearAnim
	call AdvanceAnimFrame
	ret c
	xor a, a
	ldh [hObjList], a
	ret

.startBlock:
	ld a, PLAYER_WALK
	ld [wPlayerState], a
	ld a, MELEE_ENEMY_BLOCK
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [MeleeEnemyBlockAnim]
	ldh [hObjFrame], a
	ld b, $30
	jp SetDirectionAnim8

; State MELEE_ENEMY_BLOCK: play block/parry animation, then resume patrol.
MeleeEnemyBlock:
	ld hl, $00ff
	ld de, MeleeEnemyBlockAnim
	call AdvanceAnimFrame
	ret c
	jp MeleeEnemyInit.startPatrol

; Handle Force Push (hObjState bit 7) on melee enemy: deal 3 damage (killing if <= 0),
; face the player, and launch backward into state MELEE_ENEMY_PUSHED for 15 frames.
PushMeleeEnemy:
	ld a, MELEE_ENEMY_PUSHED
	ldh [hObjState], a
	ld a, $0f
	ldh [hObjVar2], a
	ldh a, [hObjVar3]
	sub a, $03
	ldh [hObjVar3], a
	jr nc, .checkDead
	xor a, a
.checkDead:
	jp z, MeleeEnemyHitRecover.startDeath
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
	ldh a, [hPlayerAngle]
	xor a, $10
	ldh [hObjAngle], a
	ld b, $32
	call SetDirectionAnim8
	xor a, a
	ldh [hObjFrame], a
	ret

; State MELEE_ENEMY_PUSHED: slide back with quarter drag for hObjVar2 frames, then stop and patrol.
MeleeEnemyPushed:
	call ApplyDragBothQuarter
	call MoveObjectWithPlayerPush
	ldh a, [hObjVar2]
	dec a
	ldh [hObjVar2], a
	ret nz
	xor a, a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	jp MeleeEnemyInit.startPatrol
