DEF DroidekaShieldSprites EQUS "SpriteAnimList20 + 8 * 3"
DEF DroidekaRollSprites EQUS "SpriteAnimList16"

; Spawn a droideka, TYPE_DROIDEKA, at the current position with list hSpawnParam3, waypoint hSpawnParam1 and speed hSpawnParam2.
SpawnDroideka:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_DROIDEKA
	inc l
	ld [hl], DROIDEKA_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ld a, [hSpawnParam3]
	call AddObjectToList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	xor a, a
	ld [hl+], a
	ld a, l
	add a, $11
	ld l, a
	ld a, [hSpawnParam1]
	ld [hl+], a
	ld a, [hSpawnParam2]
	ld [hl+], a
	xor a, a
	ld [hl], a
	ld hl, DroidekaShieldPalette
	ld de, wDroidekaShieldPalette
	call AllocSpritePalette
	ld hl, DroidekaPalette
	ld de, wDroidekaPalette
	jp AllocSpritePalette

; Three colors of the droid, each red, blue, green.
DroidekaPalette:
	db $03, $02, $02, $07, $05, $06, $05, $03, $04

; Three colors of the shield, each red, blue, green.
DroidekaShieldPalette:
	db $01, $00, $10, $15, $15, $11, $06, $04, $1a

; Nine state handler pointers indexed by the object's even state byte.
DroidekaStates:
	dw InitDroideka
	dw RollDroideka
	dw DeployDroideka
	dw AimDroideka
	dw PrepareDroidekaFire
	dw FireDroideka
	dw RetractDroideka
	dw HitDroideka
	dw UpdateDroidekaHit
	ASSERT @ - DroidekaStates == DROIDEKA_RECOVER + 2

; Rolling frames with trailing $ff markers.
DroidekaRollFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $ff, $ff, $ff, $ff

; Ascending deployment frames terminated by $ff.
DroidekaDeployFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $ff

; Descending retraction frames terminated by $ff.
DroidekaRetractFrames:
	db $0b, $0a, $09, $08, $07, $06, $05, $04, $03, $02, $01, $00, $ff

; Firing frames with repeated initial frames and an $ff terminator.
DroidekaFireFrames:
	db $00, $00, $00, $01, $02, $03, $ff

; Hit reaction frames terminated by $ff.
DroidekaHitFrames:
	db $00, $01, $02, $03, $ff

; Unreferenced. Ascending frame sequence terminated by $ff.
DroidekaUnusedFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $ff

; One-based shield frames that flicker and fade. Zero shows no shield and $ff resets the counter.
DroidekaShieldFrames:
	db $01, $00, $02, $00, $03, $00, $01, $00, $02, $00, $03, $00, $01, $00, $02, $00
	db $03, $00, $01, $00, $02, $00, $03, $00, $01, $00, $02, $00, $03, $00, $01, $00
	db $02, $00, $03, $00, $01, $00, $02, $00, $03, $00, $01, $00, $00, $02, $00, $00
	db $03, $00, $00, $01, $00, $00, $00, $02, $00, $00, $00, $03, $00, $00, $00, $01
	db $00, $00, $00, $00, $02, $00, $00, $00, $00, $03, $ff

; Update the object at DE through its state table, draw its sprite, refresh the aim target and save its working bytes.
UpdateDroideka:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	load_fields hObjSpeed, hObjSteerTimer, hObjVar1, hObjVar2, hObjVar3, hDroidekaShieldFrame
	call UpdatePlayerTarget
	ldh a, [hObjState]
	bit 7, a
	jr z, .dispatchState
	and a, $7f
	ldh [hObjState], a
	ld a, $81
	ldh [hDroidekaShieldFrame], a
	ld a, $28
	ldh [hObjVar2], a
	ld hl, wPlayerState
	set 7, [hl]
.dispatchState:
	ld hl, .afterState
	push hl
	ldh a, [hObjState]
	add a, LOW(DroidekaStates)
	ld l, a
	ld h, HIGH(DroidekaStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.afterState:
	call CountOnScreenObject
	ldh a, [hObjVar3] ; Remaining hits for this type.
	or a, a
	jp z, ExplodeDroideka
	ldh a, [hDroidekaShieldFrame] ; Overlay cursor with a high-bit suppression flag.
	or a, a
	jr z, .drawBase
	bit 7, a
	jr nz, .drawBase
	inc a
	ldh [hDroidekaShieldFrame], a
	dec a
	add a, LOW(DroidekaShieldFrames)
	ld l, a
	ld h, HIGH(DroidekaShieldFrames)
	ld a, [hl]
	cp a, $ff
	jr z, .endOverlay
	or a, a
	jr z, .drawBase
	dec a
	ld b, a
	ld a, [wDroidekaShieldPalette]
	ld de, DroidekaShieldSprites
	call QueueWorldFrameWithAttributes
	jr .saveObject

.endOverlay:
	xor a, a
	ldh [hDroidekaShieldFrame], a
.drawBase:
	ld a, [wDroidekaPalette]
	call QueueCurrentFrameWithAttributes
.saveObject:
	pop hl
	push hl
	ldh a, [hDroidekaShieldFrame]
	bit 7, a
	call z, UpdateAimTarget
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	save_fields hObjSpeed, hObjSteerTimer, hObjVar1, hObjVar2, hObjVar3, hDroidekaShieldFrame
	ret

; Reset motion and animation and start rolling if speed is nonzero. Stationary droids start deployed.
InitDroideka:
	xor a, a
	ldh [hObjVar2], a
	ldh [hObjVar1], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjAngle], a
	ldh [hDroidekaShieldFrame], a
	ldh [hObjFrame], a
	ld a, $08
	ldh [hObjPushRadius], a
	ld a, [wEnemyBaseHealth]
	add a, $02
	ldh [hObjVar3], a
	ld a, LOW(DroidekaRollSprites)
	ldh [hObjAnim], a
	ld a, HIGH(DroidekaRollSprites)
	ldh [hObjAnimHi], a
	ldh a, [hObjSpeed]
	or a, a
	jp z, DeployDroideka.resumeAiming
.startMoving:
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [DroidekaRollFrames]
	ldh [hObjFrame], a
	ld a, DROIDEKA_ROLL
	ldh [hObjState], a

; Roll along the waypoints, deploying when the object is visible and the player is close.
RollDroideka:
	call CheckDroidekaShield
	call IsObjOnScreen
	jr nc, .followRoute
	ldh a, [hPlayerDist]
	cp a, $64
	jr nc, .followRoute
	cp a, $64
	jr c, .startDeploy
	; The two preceding tests leave this steering path unreachable.
	call SteerTowardPlayer
	xor a, a
	ldh [hObjSteerTimer], a
	jr .move

.followRoute:
	call nc, FollowWaypoint
.move:
	call MoveObjectWithPlayerPush
	call GetObjectSpeed
	cp a, $02
	jr nc, .animate
	xor a, a
	ldh [hObjFrame], a
	ret

.animate:
	add a, a
	ld h, $00
	ld l, a
	add hl, hl
	push hl
	call UpdateObjectAngle
	ld b, $20
	call SetDirectionAnim8
	pop hl
	ld de, DroidekaRollFrames
	call AdvanceAnimFrame
	ret nc
	call IsObjOnScreen
	ret nc
	ld a, $1e
	rst RstPlaySound
	ret

.startDeploy:
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [DroidekaDeployFrames]
	ldh [hObjFrame], a
	ld a, DROIDEKA_DEPLOY
	ldh [hObjState], a
	ld a, $1f
	rst RstPlaySound
	ld b, $22
	jp SetDirectionAnim8

; Turn toward the player while deploying, then enter the deployed aiming state.
DeployDroideka:
	call CheckDroidekaShield
	call CompareDroidekaAim
	jr nc, .animate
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
	ld b, $22
	call SetDirectionAnim8
.animate:
	ld hl, $0080
	ld de, DroidekaDeployFrames
	call AdvanceAnimFrame
	ret c
.resumeAiming:
	ld b, $26
	call SetDirectionAnim8
	xor a, a
	ldh [hObjFrame], a
	ld a, DROIDEKA_AIM
	ldh [hObjState], a

; Wait for the firing delay, rotate toward the player or retract if the player leaves range.
AimDroideka:
	call CheckDroidekaHit
	ret nc
	call TickDroidekaDelay
	ret nz
	call IsObjOnScreen
	jp nc, ExplodeDroideka.startRetracting
	ldh a, [hPlayerDist]
	cp a, $6e
	jp nc, ExplodeDroideka.startRetracting
	call CompareDroidekaAim
	jp nc, CompareDroidekaAim.readyToFire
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
	ld b, $26
	call SetDirectionAnim8
	ret

; Return current angle in A and desired angle in B. Carry is set if the angles differ.
CompareDroidekaAim:
	ldh a, [hPlayerAngle]
	xor a, $10
	ld b, a
	ldh a, [hObjAngle]
	cp a, b
	ret z
	scf
	ret

.readyToFire:
	ld a, DROIDEKA_PREPARE_FIRE
	ldh [hObjState], a
	ret

; Recheck range and alignment and begin the firing animation.
PrepareDroidekaFire:
	call CheckDroidekaHit
	ret nc
	call TickDroidekaDelay
	ret nz
	ldh a, [hObjSpeed]
	or a, a
	jr z, .checkAlignment
	call IsObjOnScreen
	jp nc, ExplodeDroideka.startRetracting
	ldh a, [hPlayerDist]
	cp a, $6e
	jp nc, ExplodeDroideka.startRetracting
	cp a, $0e
	call c, RepelPlayerFromDroid
.checkAlignment:
	call CompareDroidekaAim
	jr c, DeployDroideka.resumeAiming
	ld a, DROIDEKA_FIRE
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [DroidekaFireFrames]
	ldh [hObjFrame], a
	ld b, $26
	jp SetDirectionAnim8

; Advance the firing sequence and spawn bolts from two direction-indexed muzzle offsets. Set the delay before the next shot.
FireDroideka:
	call CheckDroidekaHit
	ret nc
	ld hl, $0100
	ld de, DroidekaFireFrames
	call AdvanceAnimFrame
	jr c, .checkMuzzleFrame
	ld a, [wDifficulty]
	or a, a
	ld a, $23
	jr z, .setFireDelay
	ld a, $0f
.setFireDelay:
	ldh [hObjVar2], a
	jp DeployDroideka.resumeAiming

.checkMuzzleFrame:
	ldh a, [hObjAnimPos]
	sub a, $02
	ret c
	srl a
	ret nc
	ld hl, DroidekaFirstMuzzles
	jr z, .indexOffset
	ld hl, DroidekaSecondMuzzles
.indexOffset:
	ldh a, [hObjAngle]
	rra
	inc a
	rra
	and a, $07
	add a, a
	add a, l
	jr nc, .readOffset
	inc h
.readOffset:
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
	add a, $0a
	ldh [hSpawnZ], a
	ld a, $4d
	rst RstPlaySound
	ldh a, [hPlayerDist]
	cp a, $10
	jr nc, .aimAtPlayer
	ldh a, [hObjAngle]
	ldh [hSpawnAngle], a
	ld c, $0e
	jp SpawnAngledBolt

.aimAtPlayer:
	ld hl, wPlayerX
	call GetNextPosDistanceJittered
	ld c, $0e
	jp SpawnAimedBolt

; Count down the firing delay. Z is set when it is zero.
TickDroidekaDelay:
	ldh a, [hObjVar2]
	or a, a
	ret z
	dec a
	ldh [hObjVar2], a
	ret

; The shield stops a bolt within radius eight and repels a player attack.
CheckDroidekaShield:
	ld b, $08
	call CheckBoltListHit
	jr nc, .checkPlayerAttack
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	ret

.checkPlayerAttack:
	ld b, $08
	call CheckPlayerAttackHit
	ret c

; Show the shield if needed, then hurt the player and knock them back. Does nothing while bit 7 of the shield frame is set.
RepelPlayerFromDroid:
	ldh a, [hDroidekaShieldFrame]
	bit 7, a
	ret nz
	or a, a
	jr nz, .damagePlayer
	inc a
	ldh [hDroidekaShieldFrame], a
.damagePlayer:
	jp DamagePlayerWithKnockback

; Check for hits while deployed. The shield takes them for its first fifty frames. Later a hit starts the reaction and reduces health.
CheckDroidekaHit:
	ldh a, [hDroidekaShieldFrame]
	dec a
	bit 7, a
	jr nz, .checkDeployedContact
	cp a, $32
	jr c, CheckDroidekaShield
.checkDeployedContact:
	ld b, $08
	call CheckBoltListHit
	jr c, UpdateDroidekaHit.markBoltForRemoval
	ld b, $08
	call CheckPlayerAttackHit
	ret c
	call RepelPlayerFromDroid
	jr UpdateDroidekaHit.enterHitState

; Advance the hit animation until the droid resumes aiming.
UpdateDroidekaHit:
	call CheckDroidekaHit
	ret nc
	ld hl, $0040
	ld de, DroidekaHitFrames
	call AdvanceAnimFrame
	ret c
	jp DeployDroideka.resumeAiming

.markBoltForRemoval:
	dec l
	dec l
	ld [hl], BOLT_REMOVE
.enterHitState:
	call HitDroideka
	or a, a
	ret

; Begin the hit animation, spawn a spark and take one health. Three hits in four raise the shield again.
HitDroideka:
	ld a, DROIDEKA_RECOVER
	ldh [hObjState], a
	ld b, $28
	call SetDirectionAnim8
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [DroidekaHitFrames]
	ldh [hObjFrame], a
	ld b, $0a
	call SpawnHitSparkOffset
	ldh a, [hObjVar3]
	dec a
	ldh [hObjVar3], a
	call Random
	ld a, h
	cp a, $c0
	ret nc
	ldh a, [hDroidekaShieldFrame]
	bit 7, a
	ret nz
	ld a, $01
	ldh [hDroidekaShieldFrame], a
	ret

; Record the map removal, unlink the object and spawn an explosion.
ExplodeDroideka:
	call RecordMapObjectRemoval
	call RemoveObjectFromList
	jp SpawnExplosionSfx

.startRetracting:
	ldh a, [hObjSpeed]
	or a, a
	ret z
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [DroidekaRetractFrames]
	ldh [hObjFrame], a
	ld a, DROIDEKA_RETRACT
	ldh [hObjState], a
	ld a, $4e
	rst RstPlaySound
	ld b, $22
	jp SetDirectionAnim8

; Run the reverse deployment sequence before resuming movement.
RetractDroideka:
	call CheckDroidekaShield
	ld hl, $0080
	ld de, DroidekaRetractFrames
	call AdvanceAnimFrame
	ret c
	ld a, DROIDEKA_ROLL
	ldh [hObjState], a
	jp InitDroideka.startMoving

; One signed XY muzzle displacement for each of the eight directions.
DroidekaFirstMuzzles:
	db $f6, $05
	db $ff, $0a
	db $06, $07
	db $0b, $02
	db $08, $fb
	db $07, $f8
	db $fb, $fa
	db $f6, $fc

; One signed XY muzzle displacement for each of the eight directions.
DroidekaSecondMuzzles:
	db $08, $05
	db $08, $ff
	db $06, $fb
	db $04, $fe
	db $f6, $fb
	db $f5, $fe
	db $fb, $06
	db $02, $08
