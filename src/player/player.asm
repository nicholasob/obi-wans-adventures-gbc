; 34 player handlers indexed by the state byte with bit 7 masked out.
PlayerStates:
	dw InitPlayer
	dw ResetPlayerPosition
	dw PlayerStateWalk
	dw PlayerStateSaberAttack
	dw PlayerStateShootBlaster
	dw PlayerStateJump
	dw PlayerStateWaypointWalk
	dw PlayerStateIdleNoop
	dw PlayerStateForcePush
	dw PlayerStateForcePushWait
	dw PlayerStateVehicleWaypoint
	dw PlayerStateVehicle
	dw UpdateTankRoute
	dw PlayerStateHurtStart
	dw ApplyVehicleDamage
	dw PlayerStateHurt
	dw PlayerStateKnockbackStart
	dw PlayerStateKnockback
	dw PlayerStateLaunchStart
	dw PlayerStateLaunched
	dw PlayerStateLaunched
	dw PlayerStateFrozen
	dw PlayerStateDeathStart
	dw PlayerStateDeathAnim
	dw StartPlayerShortFailure
	dw UpdatePlayerShortFailure
	dw StartPlayerDrown
	dw UpdatePlayerDrown
	dw UpdatePlayerClimbOut
	dw StartVehicleExplosion
	dw UpdateVehicleExplosion
	dw MaintainVehicleInvulnerability
	dw StartPlayerFloorFall
	dw UpdatePlayerFloorFall
	ASSERT @ - PlayerStates == PLAYER_FLOOR_FALL + 2

; Walking frames, looped by resetting the index at 15. Two trailing $ff bytes.
PlayerWalkFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $0c, $0d, $0e, $ff
	db $ff

; Fast movement frames with footfalls on frames 3 and 7, followed by short holds separated by $ff.
PlayerRunFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $ff
	db $ff, $ff
	db $05, $05, $05, $05, $ff
	db $08, $08, $08, $08, $ff

; Hurt frames of state PLAYER_HURT, terminated by $ff.
PlayerHurtFrames:
	db $00, $01, $02, $03, $04, $ff

; Death frames of state PLAYER_DEATH, terminated by $ff.
PlayerDeathFrames:
	db $00, $01, $02, $03, $04, $05, $06, $ff

; Blaster shot frames of PLAYER_SHOOT_BLASTER, terminated by $ff.
PlayerShootFrames:
	db $00, $01, $02, $ff

; State PLAYER_JUMP sequence holds frame 8 until the $ff terminator.
PlayerJumpFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07
	ds 15, $08
	db $ff

; Frames for the jump with initial upward velocity 5.5.
PlayerHighJumpFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07
	db $08, $09, $0a, $ff

; Unreferenced. Five sequential frames and a terminator.
PlayerUnusedFrames:
	db $00, $01, $02, $03, $04, $ff

; Force push frames of state PLAYER_FORCE_PUSH, terminated by $ff.
PlayerForcePushFrames:
	db $05, $06, $07, $06, $05, $04, $ff

; Combo numbers 1 to 3 select sequences. The first is a suffix of the longer sequence.
PlayerComboFrames:
	dw PlayerComboOne, PlayerComboTwo, PlayerComboThree

; Drowning frames of state PLAYER_DROWN. They run on through the first combo up to its $ff.
PlayerDrownFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $0c, $0d, $0e, $0f, $10, $11, $12, $13, $14, $15, $16, $17, $18

; First attack, terminated by $ff.
PlayerComboOne:
	db $19, $1a, $1b, $1c, $1d, $ff

; Second attack, terminated by $ff.
PlayerComboTwo:
	db $20, $21, $25, $26, $27, $28, $29, $ff

; Third attack, terminated by $ff.
PlayerComboThree:
	db $31, $32, $33, $34, $35, $36, $37, $38, $39, $ff

; Climbing out of the water in state PLAYER_CLIMB_OUT, terminated by $ff.
PlayerClimbOutFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $0c, $0d, $0e, $0f, $10, $11, $12, $13, $14, $15, $ff

; Falling through a collapsed floor in state PLAYER_FLOOR_FALL, terminated by $ff.
PlayerFloorFallFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $ff

; State PLAYER_SHORT_FAILURE holds frame zero until the terminator.
PlayerStillFrame:
	db $00, $ff
	ds 2, 0

; Signed 8.8 X,Y velocity increments toward a nearby target, one pair per angle.
PlayerAttackAcceleration:
	dw 0, 128
	dw 24, 125
	dw 48, 118
	dw 71, 106
	dw 90, 90
	dw 106, 71
	dw 118, 48
	dw 125, 24
	dw 128, 0
	dw 125, -24
	dw 118, -48
	dw 106, -71
	dw 90, -90
	dw 71, -106
	dw 48, -118
	dw 24, -125
	dw 0, -128
	dw -24, -125
	dw -48, -118
	dw -71, -106
	dw -90, -90
	dw -106, -71
	dw -118, -48
	dw -125, -24
	dw -128, 0
	dw -125, 24
	dw -118, 48
	dw -106, 71
	dw -90, 90
	dw -71, 106
	dw -48, 118
	dw -24, 125

; Run the player at DE before other objects. Latch buttons, handle pause and interactions, then save.
UpdatePlayer:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjZFrac, hObjVelZ, hObjVelZHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	load_fields hObjSpeed, hObjSteerTimer
	ld hl, wPlayerPrevXFrac
	save_fields hObjXFrac, hObjX, hObjXHi, hObjYFrac, hObjY, hObjYHi
	; Keep button presses. Only A is used from here, by switches and by the attacks.
	ld a, [wJoypadPressed]
	ld d, a
	ld a, [wPlayerBufferedButtons]
	or a, d
	ld [wPlayerBufferedButtons], a
	; Arena: lock the view and play its music while enemies are in view, follow the player again when none is.
	ld a, [wCameraMode]
	cp a, CAMERA_LOCK_REQUEST
	jr nz, .checkClear
	ld a, [wOnScreenObjectCount]
	or a, a
	jr nz, .lockView
	ld [wCameraMode], a
	jr .checkPause

.lockView:
	ld a, CAMERA_LOCKING
	ld [wCameraMode], a
	ld a, [wViewLeftX]
	sub a, $08
	ld [wCameraTargetX], a
	ld a, [wViewLeftXHi]
	sbc a, $00
	ld [wCameraTargetXHi], a
	ld a, [wViewTopY]
	sub a, $18
	ld [wCameraTargetY], a
	ld a, [wViewTopYHi]
	sbc a, $00
	ld [wCameraTargetYHi], a
	ld a, $08
	ld [wCameraFollowLeft], a
	ld a, $90
	ld [wCameraFollowWidth], a
	ld a, $18
	ld [wCameraFollowTop], a
	ld a, $60
	ld [wCameraFollowHeight], a
	call SaveMusicState
	ld a, $02
	rst RstPlayMusic
	jr .checkPause

.checkClear:
	or a, a
	jr z, .checkPause
	ld b, a
	ld a, [wOnScreenObjectCount]
	or a, a
	jr nz, .checkPause
	ld a, b
	cp a, CAMERA_LOCKED
	call z, RestoreScreenBorderFrame
	ld a, CAMERA_RETURN
	ld [wCameraMode], a
	call StopMusic
	call RestoreMusicState
.checkPause:
	; Start pauses the game here, but only at fade level $21.
	ld a, [wJoypadPressed]
	bit B_PAD_START, a
	jr z, .checkInteraction
	ld a, [wPaletteFade]
	cp a, $21
	jr nz, .checkInteraction
	call PauseMusic
	ld a, [wVehicleSfxHandle]
	call ReleaseSoundEffect
	xor a, a
	ld [wVehicleSfxHandle], a
	ld a, [wPlayerSoundHandle]
	call ReleaseSoundEffect
	xor a, a
	ld [wPlayerSoundHandle], a
	ld a, $0d
	rst RstPlaySound
	ld a, $90
	ldh [hStatMidScy], a
.paused:
	call WaitVBlank
	call ReadJoypad
	ld a, [wJoypadPressed]
	bit B_PAD_START, a
	jr z, .paused
	ld a, $0e
	rst RstPlaySound
	ld a, $80
	ldh [hStatMidScy], a
	call ResumeMusic
	ldh a, [hObjState]
	cp a, PLAYER_TANK_ROUTE
	jr nz, .checkInteraction
	ld a, $2e
	rst RstPlaySound
	ld a, b
	ld [wVehicleSfxHandle], a
.checkInteraction:
	; Show the prompt when a switch is near and in front of the player.
	ld a, [wInteractionDistance]
	cp a, $14
	jr nc, .hidePrompt
	ld a, [wInteractionAngle]
	ld b, a
	ld a, [wPlayerAngle]
	sub a, b
	add a, $08
	and a, $1f
	cp a, $11
	jr nc, .hidePrompt
	ld a, $01
	ld [wInteractionAvailable], a
	call UpdateHudInteractionIcon
	jr .resetDistance

.hidePrompt:
	ld a, [wInteractionAvailable]
	or a, a
	jr z, .resetDistance
	xor a, a
	ld [wInteractionAvailable], a
	call UpdateHudInteractionIcon
.resetDistance:
	ld a, $ff
	ld [wInteractionDistance], a
	ld a, [wPlayerInvulnTimer]
	or a, a
	jr z, .dispatch
	dec a
	ld [wPlayerInvulnTimer], a
.dispatch:
	; Handlers return here before interaction and position bookkeeping.
	ld hl, .afterState
	push hl
	ldh a, [hObjState]
	and a, $7f
	add a, LOW(PlayerStates)
	ld l, a
	ld h, HIGH(PlayerStates)
	jr nc, .readHandler
	inc h
.readHandler:
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.afterState:
	call UpdatePlayerCamera
	xor a, a
	ld [wOnScreenObjectCount], a
	ld a, [wInteractionAvailable]
	or a, a
	jp z, .checkExit
	ld a, [wExitFadePending]
	or a, a
	jr nz, .checkExit
	; A uses the switch: a plain one toggles its counter, one of a sequence must come in order.
	ld hl, wPlayerBufferedButtons
	bit B_PAD_A, [hl]
	jr z, .checkExit
	res B_PAD_A, [hl]
	ld a, [wInteractionKind]
	or a, a
	jr nz, .checkSequence
	ld a, [wInteractionIndex]
	add a, LOW(wRoomCounters)
	ld l, a
	ld h, HIGH(wRoomCounters)
	ld a, [hl]
	xor a, $01
	ld [hl], a
	ld a, $1b
	rst RstPlaySound
	jr .checkExit

.checkSequence:
	ld a, [wInteractionIndex]
	ld b, a
	ld a, [wRoomCounters + 63]
	cp a, b
	jr nz, .wrongOrder
	inc a
	cp a, $03
	ld b, $1a
	jr nz, .playFeedback
	ld [wRoomCounters + 31], a
	ld b, $31
	jr .playFeedback

.wrongOrder:
	ld a, PLAYER_KNOCKBACK_START
	ldh [hObjState], a
	ld a, $8f
	ld [wKnockbackTimer], a
	; Apply an impulse away from the interaction using the signed sine table.
	ld a, [wInteractionAngle]
	xor a, $10
	add a, LOW(SineTable)
	ld l, a
	ld h, HIGH(SineTable)
	jr nc, .readImpulse
	inc h
.readImpulse:
	ld b, [hl]
	xor a, a
	REPT 3
		sra b
		rra
	ENDR
	ldh [hObjVelX], a
	ld a, b
	ldh [hObjVelXHi], a
	ld a, l
	add a, $08
	and a, $1f
	add a, LOW(SineTable)
	ld l, a
	ld b, [hl]
	xor a, a
	REPT 3
		sra b
		rra
	ENDR
	ldh [hObjVelY], a
	ld a, b
	ldh [hObjVelYHi], a
	ld b, $43
	xor a, a
.playFeedback:
	ld [wRoomCounters + 63], a
	ld a, b
	rst RstPlaySound
.checkExit:
	; Once the fade that ends the room, level or life is complete, leave the main loop.
	ld a, [wExitFadePending]
	or a, a
	jr z, .resetCandidates
	ld a, [wPaletteFade]
	ld c, a
	ld a, [wPaletteFadeTarget]
	cp a, c
	jr nz, .resetCandidates
	ld a, PLAYER_RESET_POSITION
	ldh [hObjState], a
	xor a, a
	ld [wStateRunning], a
.resetCandidates:
	; Reset what the other objects report to the player during this frame.
	ld a, $ff
	ld [wAimTargetDist], a
	ld [wBlasterAimDist], a
	ld [wAttackHitAngleDiff], a
	ld [wClosestObjDist], a
	xor a, a
	ld [wPlayerPushX], a
	ld [wPlayerPushXHi], a
	ld [wPlayerPushY], a
	ld [wPlayerPushYHi], a
	ldh a, [hObjX]
	swap a
	and a, $0f
	ld b, a
	ldh a, [hObjXHi]
	swap a
	and a, $f0
	or a, b
	ld [wPlayerCellX], a
	ldh a, [hObjY]
	swap a
	and a, $0f
	ld b, a
	ldh a, [hObjYHi]
	swap a
	and a, $f0
	or a, b
	ld [wPlayerCellY], a
	xor a, a
	ld [wPlayerGroundZ], a
	ld [wPlayerSoundRequested], a
.save:
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjZFrac, hObjVelZ, hObjVelZHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	save_fields hObjSpeed, hObjSteerTimer
	ret

; Reload the player at DE after the object lists, apply accumulated motion, update targeting and draw.
FinishPlayerUpdate:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjZFrac, hObjVelZ, hObjVelZHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	load_fields hObjSpeed, hObjSteerTimer
	ld a, [wPlayerSoundHandle]
	or a, a
	jr z, .startSound
	ld a, [wPlayerSoundRequested]
	or a, a
	jr nz, .applyMotion
	ld a, [wPlayerSoundHandle]
	call ReleaseSoundEffect
	xor a, a
	ld [wPlayerSoundHandle], a
	jr .applyMotion

.startSound:
	ld a, [wPlayerSoundRequested]
	or a, a
	jr z, .applyMotion
	ld a, $2d
	rst RstPlaySound
	ld a, b
	ld [wPlayerSoundHandle], a
.applyMotion:
	ld a, [wPlayerPushX]
	ld c, a
	ld a, [wPlayerPushXHi]
	ld b, a
	call MoveObjectX
	ld a, [wPlayerPushY]
	ld c, a
	ld a, [wPlayerPushYHi]
	ld b, a
	call MoveObjectY
	ldh a, [hObjState]
	and a, $7f
	cp a, PLAYER_FORCE_PUSH
	jr z, .clearTarget
	cp a, PLAYER_FORCE_PUSH_WAIT
	jr z, .clearTarget
	ld a, [wPlayerWeapon]
	cp a, WEAPON_FORCE
	jr nz, .clearTarget
	ld a, [wAimTargetDist]
	cp a, $ff
	jr z, .clearTarget
	ld a, [wLockedTarget]
	ld l, a
	ld a, [wLockedTargetHi]
	ld h, a
	ld a, [wAimTargetObj]
	ld e, a
	cp a, l
	ld a, [wAimTargetObjHi]
	jr nz, .changeTarget
	cp a, h
	jr z, .checkBlink
.changeTarget:
	ld [wLockedTargetHi], a
	ld a, e
	ld [wLockedTarget], a
	ld a, [wAimTargetAngle]
	ld [wLockedTargetAngle], a
	call SpawnTargetMarker
	jr .checkBlink

.clearTarget:
	xor a, a
	ld [wLockedTargetHi], a
.checkBlink:
	ld a, [wPlayerInvulnTimer]
	and a, $02
	jr nz, .save
	call DrawPlayerAndShadow
	call DrawPlayerSaber
.save:
	jp UpdatePlayer.save

; With the lightsaber equipped, draw its sprite over the player.
DrawPlayerSaber:
	ld a, [wPlayerWeapon]
	dec a
	ret nz
	ld a, [wSaberAnimPtr]
	ld e, a
	ld a, [wSaberAnimPtrHi]
	ld d, a
	ld a, $0f
	jp QueueCurrentFrameWithDescriptor

; Draw a height-dependent shadow unless the ground excludes it, then draw the player.
DrawPlayerAndShadow:
	ld a, [wPlayerGroundZ]
	ld b, a
	ldh a, [hObjZ]
	sub a, b
	bit 7, a
	jr nz, .draw
	srl a
	ld b, a
	srl b
	sub a, b
	jr z, .draw
	push af
	call GetGroundTileType
	dec a
	jr nz, .limitShadow
	ldh a, [hGroundTile]
	sub a, $29
	jr z, .skipShadow
	cp a, $02
	jr nc, .limitShadow
.skipShadow:
	pop af
	jr .draw

.limitShadow:
	pop af
	cp a, $03
	jr c, .drawShadow
	ld a, $03
.drawShadow:
	ld b, a
	ldh a, [hObjZ]
	ldh [hSpawnZ], a
	ld a, [wPlayerGroundZ]
	ldh [hObjZ], a
	ld de, SpriteAnimList32Mid
	ld a, $0d
	call QueueWorldFrameWithAttributes
	ldh a, [hSpawnZ]
	ldh [hObjZ], a
.draw:
	ld a, $08
	call QueueCurrentFrameWithAttributes
	jp PrepareRasterPaletteSpan

; Restore the player start coordinates and camera, then choose a level-specific entry state.
ResetPlayerPosition:
	call UpdateHudHealthBar
	ld a, [wPlayerStartX]
	ldh [hObjX], a
	ld a, [wPlayerStartXHi]
	ldh [hObjXHi], a
	ld a, [wPlayerStartY]
	ldh [hObjY], a
	ld a, [wPlayerStartYHi]
	ldh [hObjYHi], a
	ld a, [wPlayerStartWaypoint]
	ldh [hObjWaypoint], a
	xor a, a
	ldh [hObjSteerTimer], a
	xor a, a
	ldh [hObjZ], a
	call ResetCameraFollowBounds
	ldh a, [hObjX]
	ld [wCameraTargetX], a
	ldh a, [hObjXHi]
	ld [wCameraTargetXHi], a
	ldh a, [hObjY]
	ld [wCameraTargetY], a
	ldh a, [hObjYHi]
	ld [wCameraTargetYHi], a
	ldh a, [hObjXFrac]
	ld [wCameraTargetXFrac], a
	ldh a, [hObjYFrac]
	ld [wCameraTargetYFrac], a
	call SnapCameraToTarget
	call DrawInitialMapScreen
	xor a, a
	ld [wCameraMode], a
	ld a, [wSpecialExitFlag]
	or a, a
	jp nz, StartTankRoute
	ld a, [wLevel]
	cp a, LEVEL_VEHICLE
	jr nz, .normalStart
	ld a, BANK(VehicleRasterColors0)
	ld [wRasterPaletteHandler.loadColorBank + 1], a
	ld b, $16
	call SetPlayerSpriteDiv2
	jp PlayerEnterVehicleIntro

.normalStart:
	ld a, BANK(PlayerRasterColors)
	ld [wRasterPaletteHandler.loadColorBank + 1], a
	xor a, a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjVelZ], a
	ld b, $02
	call SetPlayerSpriteDiv2
	jp PlayerEnterCutsceneWalk

; Set the player list, weapon, health and sound handles before positioning.
InitPlayer:
	ld a, LOW(wObjectUpdateList1)
	ldh [hObjList], a
	xor a, a
	ld [wPlayerSoundRequested], a
	ld [wPlayerSoundHandle], a
	ld [wVehicleSfxHandle], a
	ld a, [wLevel]
	cp a, LEVEL_VEHICLE
	ld a, WEAPON_SABER
	jr nz, .setMode
	xor a, a
.setMode:
	ld [wPlayerWeapon], a
	ld a, $c8
	ldh [hObjSpeed], a
	ld a, $04
	ldh [hObjPushRadius], a
	ld a, $0a
	ld [wPlayerHealth], a
	jp ResetPlayerPosition

; Set the horizontal and vertical camera thresholds for normal play.
ResetCameraFollowBounds:
	ld a, $48
	ld [wCameraFollowLeft], a
	ld a, $10
	ld [wCameraFollowWidth], a
	ld a, $48
	ld [wCameraFollowTop], a
	ld a, $18
	ld [wCameraFollowHeight], a
	ret

; Count down the combo window, handle Select and consume a buffered A press outside interactions.
CheckPlayerAction:
	ld a, [wSaberComboTimer]
	or a, a
	jr z, .checkButtons
	dec a
	ld [wSaberComboTimer], a
	jr nz, .checkButtons
	ld [wSaberComboStep], a
.checkButtons:
	ld a, [wJoypadPressed]
	bit B_PAD_SELECT, a
	jp nz, CyclePlayerWeapon
	ld a, [wInteractionAvailable]
	or a, a
	ret nz
	ld hl, wPlayerBufferedButtons
	bit B_PAD_A, [hl]
	ret z
	res B_PAD_A, [hl]
	ld a, [wPlayerWeapon]
	or a, a
	jp z, PlayerTryFireBlaster
	dec a
	jr z, StartForcePush.combo

; Check Force and marker, flag the target and enter state PLAYER_FORCE_PUSH. With the lightsaber equipped start the combo below.
StartForcePush:
	ld a, [wPlayerForce]
	or a, a
	jr nz, .checkLock
	ld a, [wPlayerAmmo]
	or a, a
	jr nz, .noCharge
	xor a, a
	ld [wPlayerWeapon], a
.noCharge:
	call CyclePlayerWeapon
	ld a, $43
	rst RstPlaySound
	ret

.checkLock:
	ld a, [wTargetReady]
	or a, a
	ret z
	ld a, [wLockedTargetHi]
	or a, a
	ret z
	ld h, a
	ld a, [wLockedTarget]
	ld l, a
	inc l
	set 7, [hl]
	ld hl, wTargetSerial
	inc [hl]
	xor a, a
	ld [wLockedTargetHi], a
	ld a, $14
	rst RstPlaySound
	ld a, PLAYER_FORCE_PUSH
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [PlayerForcePushFrames]
	ldh [hObjFrame], a
	ld a, [wLockedTargetAngle]
	ldh [hObjAngle], a
	ld b, $12
	call SetPlayerSpriteDiv4
	ld hl, wPlayerForce
	dec [hl]
	call UpdateHudForceBar
	ret

.combo:
	ld a, [wSaberComboStep]
	add a, $03
	cp a, $05
	jr nz, .playSwing
	inc a
.playSwing:
	rst RstPlaySound
	ld a, PLAYER_SABER_ATTACK
	ldh [hObjState], a
	ld a, [wSaberComboStep]
	inc a
	cp a, $04
	jr nz, .setCombo
	ld a, $01
.setCombo:
	ld [wSaberComboStep], a
	add a, a
	add a, LOW(PlayerComboFrames - 2)
	ld l, a
	ld h, HIGH(PlayerComboFrames - 2)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, [hl]
	ldh [hObjFrame], a
	ld b, $06
	call SetPlayerSpriteDiv4
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ret
