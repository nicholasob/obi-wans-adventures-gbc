; Spawn TYPE_DUELIST at the current XY on list hSpawnParam3. Store hSpawnParam1 and hSpawnParam2 at offsets 25 and 26.
SpawnDuelist:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_DUELIST
	inc l
	ld [hl], DUELIST_INIT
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
	ld hl, DuelistPalette
	ld de, wDuelistPalette
	jp AllocSpritePalette

; Three colors of the duelist, each red, blue, green.
DuelistPalette:
	db $01, $02, $01, $14, $1f, $12, $08, $1f, $08

; Handler addresses indexed by the even state byte, from $00 through $18.
DuelistStates:
	dw InitDuelist
	dw MoveDuelist
	dw TurnDuelist
	dw PrepareDuelistAttackOne
	dw PrepareDuelistAttackTwo
	dw DuelistAttackOne
	dw DuelistAttackTwo
	dw HurtDuelist
	dw DuelistRecoil
	dw DuelistBlock
	dw SlideDuelist
	dw DuelistDeath
	dw DuelistDisappear
	ASSERT @ - DuelistStates == DUELIST_DISAPPEAR + 2

; Run the melee fighter at DE and queue its sprite. Only states below DUELIST_SLIDE update the aim target.
UpdateDuelist:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	load_fields hObjSpeed, hObjSteerTimer, hObjVar1, hObjVar2, hObjVar3, hDuelistUnused
	call UpdatePlayerTarget
	call CountOnScreenObject
	ldh a, [hObjState]
	add a, a
	jr nc, .dispatch
	srl a
	cp a, DUELIST_DIE
	jr nc, .restoreState
	call KnockBackDuelist
	jr .signalHit

.restoreState:
	ldh [hObjState], a
.signalHit:
	ld hl, wPlayerState
	set 7, [hl]
.dispatch:
	ld hl, .afterState
	push hl
	ldh a, [hObjState]
	add a, LOW(DuelistStates)
	ld l, a
	ld h, HIGH(DuelistStates)
	jr nc, .readHandler
	inc h
.readHandler:
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.afterState:
	ld a, [wDuelistPalette]
	call QueueCurrentFrameWithAttributes
	ldh a, [hObjState]
	cp a, DUELIST_SLIDE
	jr nc, .saveObject
	pop hl
	push hl
	call UpdateAimTarget
.saveObject:
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	save_fields hObjSpeed, hObjSteerTimer, hObjVar1, hObjVar2, hObjVar3, hDuelistUnused
	ret

; Return carry if the player is fewer than 100 units away.
DuelistInPursuitRange:
	ldh a, [hPlayerDist]
	cp a, $64
	ret

; Start with ten health in hObjVar3 and clear the movement and delay counters.
InitDuelist:
	xor a, a
	ldh [hObjVar2], a
	ldh [hObjVar1], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjAngle], a
	ldh [hDuelistUnused], a
	ld a, $03
	ldh [hObjPushRadius], a
	ld a, $0a
	ldh [hObjVar3], a
.resumePursuit:
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [MeleeEnemyWalkAnim]
	ldh [hObjFrame], a
	ld a, DUELIST_MOVE
	ldh [hObjState], a
	ld b, $2e
	call SetDirectionAnim8
	ret

; Follow waypoints until the player is close enough to chase. Scale the walk cycle by speed.
MoveDuelist:
	call CheckDuelistHits
	ret nc
	call DuelistInPursuitRange
	jr nc, .waypoint
	call SteerTowardPlayer
	xor a, a
	ldh [hObjSteerTimer], a
	jr .move

.waypoint:
	call FollowWaypoint
.move:
	call DuelistInStrikeRange
	jr c, BeginDuelistTurn
	call MoveObjectWithPlayerPush
	call GetObjectSpeed
	cp a, $02
	jr nc, .animate
	xor a, a
	ldh [hObjFrame], a
	ret

.animate:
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

; Unreferenced. Move and animate without changing the facing direction.
MoveDuelistFixedFacing:
	call DuelistInStrikeRange
	jr c, BeginDuelistTurn
	call MoveObjectXY
	call GetObjectSpeed
	cp a, $02
	jr nc, .animate
	xor a, a
	ldh [hObjFrame], a
	ret

.animate:
	ld h, $00
	add a, a
	add a, a
	ld l, a
	add hl, hl
	push hl
	ld b, $2e
	call SetDirectionAnim8
	pop hl
	ld de, MeleeEnemyWalkAnim
	call AdvanceAnimFrame
	ret

; Switch to the combat pose and turn on this same update.
BeginDuelistTurn:
	ld b, $30
	call SetDirectionAnim8
	xor a, a
	ldh [hObjFrame], a
	ld a, DUELIST_TURN
	ldh [hObjState], a

; Check hits and range, then turn one step on the 32-direction circle or choose an attack.
TurnDuelist:
	call CheckDuelistHits
	ret nc
	call CheckDuelistDelay
	ret nz
	call DuelistInStrikeRange
	jp nc, InitDuelist.resumePursuit
	call CheckDuelistFacing
	jp nc, CheckDuelistFacing.chooseAttack
	ld c, a
	sub a, b
	and a, $1f
	cp a, $10
	jr c, .turnStep
	inc c
	inc c
.turnStep:
	dec c
	ld a, c
	and a, $1f
	ldh [hObjAngle], a
	ld b, $30
	call SetDirectionAnim8
	ld a, $01
	ldh [hObjVar2], a
	ret

; Return carry if the player is fewer than 20 units away.
DuelistInStrikeRange:
	ldh a, [hPlayerDist]
	cp a, $14
	ret

; Return A = current angle, B = direction toward player, carry if they differ.
CheckDuelistFacing:
	ldh a, [hPlayerAngle]
	xor a, $10
	ld b, a
	ldh a, [hObjAngle]
	cp a, b
	ret z
	scf
	ret

.chooseAttack:
	call Random
	and a, $01
	jr nz, .firstAttack
	ld a, DUELIST_PREPARE_ATTACK_2
	jr .windup

.firstAttack:
	ld a, DUELIST_PREPARE_ATTACK_1
.windup:
	ldh [hObjState], a
	ld a, $04
	ldh [hObjVar2], a
	ret

; After the windup, recheck range and facing before starting the first attack.
PrepareDuelistAttackOne:
	call CheckDuelistHits
	ret nc
	call CheckDuelistDelay
	ret nz
	call DuelistInStrikeRange
	jp nc, InitDuelist.resumePursuit
	call CheckDuelistFacing
	jr c, BeginDuelistTurn
	ld a, DUELIST_ATTACK_1
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [MeleeEnemyLightAttackAnim]
	ldh [hObjFrame], a
	ld b, $30
	jp SetDirectionAnim8

; Play the first attack at half speed and attempt damage on frame 7 with sound.
DuelistAttackOne:
	call CheckDuelistHits
	ret nc
	ld hl, $0080 ; constant, half frame
	ld de, MeleeEnemyLightAttackAnim
	call AdvanceAnimFrame
	jp nc, BeginDuelistTurn
	ldh a, [hObjFrame]
	cp a, $07
	ret nz
	ld b, $14
	call DuelistInStrikeRange
	ret nc
	ld a, $4a
	rst RstPlaySound
	jp KnockbackPlayer

; Recheck range and facing after the delay for the second attack.
PrepareDuelistAttackTwo:
	call CheckDuelistHits
	ret nc
	call CheckDuelistDelay
	ret nz
	call DuelistInStrikeRange
	jp nc, InitDuelist.resumePursuit
	call CheckDuelistFacing
	jp c, BeginDuelistTurn
	ld a, DUELIST_ATTACK_2
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [MeleeEnemyHeavyAttackAnim]
	ldh [hObjFrame], a
	ld b, $30
	jp SetDirectionAnim8

; Play the second attack at half speed and attempt damage on frame 17.
DuelistAttackTwo:
	call CheckDuelistHits
	ret nc
	ld hl, $0080 ; constant, half frame
	ld de, MeleeEnemyHeavyAttackAnim
	call AdvanceAnimFrame
	jp nc, BeginDuelistTurn
	ldh a, [hObjFrame]
	cp a, $11
	ret nz
	ld b, $14
	call DuelistInStrikeRange
	ret nc
	jp KnockbackPlayer

; Decrement hObjVar2 if nonzero. Return Z when the delay has expired.
CheckDuelistDelay:
	ldh a, [hObjVar2]
	or a, a
	ret z
	dec a
	ldh [hObjVar2], a
	ret

; Return carry to continue the current state. A hit or a block replaces it and clears carry.
CheckDuelistHits:
	ld b, $03
	call CheckBoltListHit
	jr c, .bolt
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
	cp a, $20
	jp nc, DuelistDisappear.blockPlayer
.takeHit:
	call HurtDuelist
	or a, a
	ret

.bolt:
	push hl
	ld de, $0010 ; constant, offset from bolt position to angle
	add hl, de
	ld a, [hl]
	ld b, a
	ldh a, [hObjAngle]
	sub a, b
	add a, $08
	; Unlike the melee test, this difference is not masked to five bits.
	cp a, $10
	jp nc, DuelistDisappear.blockBolt
	pop hl
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	call HurtDuelist
	or a, a
	ret

; Spawn a hit spark and subtract one hit point. Start dying at zero.
HurtDuelist:
	ld a, DUELIST_RECOIL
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
	jr z, DuelistRecoil.beginDeath
	ret

; Slow movement while playing the hit reaction, then resume pursuit.
DuelistRecoil:
	call CheckDuelistHits
	ret nc
	call ApplyDragBothQuarter
	call MoveObjectWithPlayerPush
	ld hl, $0100 ; constant, one frame
	ld de, MeleeEnemyHitAnim
	call AdvanceAnimFrame
	ret c
	jp InitDuelist.resumePursuit

.beginDeath:
	ld a, DUELIST_DIE
	ldh [hObjState], a
	ld b, $32
	call SetDirectionAnim8
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [MeleeEnemyFallAnim]
	ldh [hObjFrame], a
	ret

; Finish the first death animation before removing the fighter from the map and active list.
DuelistDeath:
	ld hl, $0080 ; constant, half frame
	ld de, MeleeEnemyFallAnim
	call AdvanceAnimFrame
	ret c
	jp .removeFromMap

.removeFromMap:
	ld a, DUELIST_DISAPPEAR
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

; Clear the update list byte when the final animation ends.
DuelistDisappear:
	ld hl, $0080 ; constant, half frame
	ld de, MeleeEnemyDisappearAnim
	call AdvanceAnimFrame
	ret c
	xor a, a
	ldh [hObjList], a
	ret

.blockBolt:
	pop hl
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	jr .startBlock

.blockPlayer:
	ld a, PLAYER_WALK
	ld [wPlayerState], a
.startBlock:
	ld a, DUELIST_BLOCK
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [MeleeEnemyBlockAnim]
	ldh [hObjFrame], a
	ld b, $30
	jp SetDirectionAnim8

; Play the block animation, then resume pursuit.
DuelistBlock:
	ld hl, $00ff ; constant, just under one frame
	ld de, MeleeEnemyBlockAnim
	call AdvanceAnimFrame
	ret c
	jp InitDuelist.resumePursuit

; Handle state bit 7. Subtract three health and recoil at twice the reversed shot velocity if alive.
KnockBackDuelist:
	ld hl, wPlayerState
	set 7, [hl]
	ld a, DUELIST_SLIDE
	ldh [hObjState], a
	ld a, $0f
	ldh [hObjVar2], a
	ldh a, [hObjVar3]
	sub a, $03
	ldh [hObjVar3], a
	jr nc, .checkHealth
	xor a, a
.checkHealth:
	jp z, DuelistRecoil.beginDeath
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

; Apply drag for fifteen updates after knockback, then stop and resume pursuit.
SlideDuelist:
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
	jp InitDuelist.resumePursuit
