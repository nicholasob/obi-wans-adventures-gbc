; State PLAYER_SABER_ATTACK: active lightsaber swing (combo step 1..3 in wSaberComboStep).
; Applies drag and ground physics, optionally turns toward wAttackHitAngle or nudges
; toward wClosestObjAngle, checks for hittable tiles mid-swing, and returns to
; walking (state PLAYER_WALK) when the animation finishes unless A is pressed.
PlayerStateSaberAttack:
	call UpdatePlayerPhysics
	ld a, [wAttackHitAngleDiff]
	inc a
	jr z, .checkAutoAim
	dec a
	jr z, .checkAutoAim
	ld a, [wAttackHitAngle]
	ldh [hObjAngle], a
	ld b, $06 ; constant, saber attack sprite set ID
	call SetPlayerSpriteDiv4
	jr .applyInput

.checkAutoAim:
	ld a, [wClosestObjDist]
	cp a, $14
	jr nc, .applyInput
	; One signed 8.8 X,Y acceleration of length one half per angle.
	ld a, [wClosestObjAngle]
	add a, a
	add a, a
	add a, LOW(PlayerAttackAcceleration)
	ld l, a
	ld h, HIGH(PlayerAttackAcceleration)
	jr nc, .noCarry
	inc h
.noCarry:
	ldh a, [hObjVelX]
	add a, [hl]
	inc l
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, [hl]
	inc l
	ldh [hObjVelXHi], a
	ldh a, [hObjVelY]
	add a, [hl]
	inc l
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	adc a, [hl]
	ldh [hObjVelYHi], a
.applyInput:
	call ApplyDpadAccelSmall
	ldh a, [hObjAnimFrac]
	or a, a
	jr z, .advanceAnim
	ldh a, [hObjAnimPos]
	cp a, $01
	jr nz, .advanceAnim
	ld a, [wSaberComboStep]
	ld [wAttackActive], a
	call ProbeSaberTileHit
.advanceAnim:
	; Combo steps count from one.
	ld a, [wSaberComboStep]
	add a, a
	add a, LOW(PlayerComboFrames - 2)
	ld l, a
	ld h, HIGH(PlayerComboFrames - 2)
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	ld hl, $00a0 ; constant, animation speed (8.8 fixed-point)
	call AdvanceAnimFrame
	ret c
	xor a, a
	ld [wAttackActive], a
	ld a, $06
	ld [wSaberComboTimer], a
	ld a, [wJoypadPressed]
	bit B_PAD_A, a
	jp z, PlayerEnterCutsceneWalk.enterWalk
	ret

; State PLAYER_HURT_START: start hurt recoil animation unless still invulnerable.
PlayerStateHurtStart:
	ld a, [wPlayerInvulnTimer]
	or a, a
	jp nz, PlayerReturnToWalk
	ld a, PLAYER_HURT
	ldh [hObjState], a
	xor a, a
	ld [wAttackActive], a
	ld b, $08 ; constant, hurt sprite set ID
	call SetPlayerSpriteDiv4
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [PlayerHurtFrames]
	ldh [hObjFrame], a
	ret

; Add +/-$30 (signed 8.8) to player X/Y velocity for each held D-pad direction.
ApplyDpadAccelSmall:
	ld a, [wJoypadHeld]
	and a, PAD_CTRL_PAD
	ret z
	ld d, a
	bit B_PAD_LEFT, d
	jr z, .checkRight
	ldh a, [hObjVelX]
	sub a, $30
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	sbc a, $00
	ldh [hObjVelXHi], a
.checkRight:
	bit B_PAD_RIGHT, d
	jr z, .checkUp
	ldh a, [hObjVelX]
	add a, $30
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, $00
	ldh [hObjVelXHi], a
.checkUp:
	bit B_PAD_UP, d
	jr z, .checkDown
	ldh a, [hObjVelY]
	sub a, $30
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	sbc a, $00
	ldh [hObjVelYHi], a
.checkDown:
	bit B_PAD_DOWN, d
	ret z
	ldh a, [hObjVelY]
	add a, $30
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	adc a, $00
	ldh [hObjVelYHi], a
	ret

; State PLAYER_HURT: play hurt animation, then apply queued damage (capped at 4),
; start invulnerability frames ($19), and enter death or return to walking.
PlayerStateHurt:
	call UpdatePlayerPhysics
	ld hl, $0080 ; constant, animation speed (8.8 fixed-point)
	ld de, PlayerHurtFrames
	call AdvanceAnimFrame
	ret c
	ld a, $19
	ld [wPlayerInvulnTimer], a
	ld a, [wPendingDamage]
	cp a, $04
	jr c, .applyDamage
	ld a, $04
.applyDamage:
	ld b, a
	xor a, a
	ld [wPendingDamage], a
	ld a, [wPlayerHealth]
	sub a, b
	jr z, .dead
	jr nc, .alive
	xor a, a
.dead:
	ld [wPlayerHealth], a
	call UpdateHudHealthBar
	jp PlayerStateDeathStart

.alive:
	ld [wPlayerHealth], a
	call UpdateHudHealthBar

; Trampoline to enter player walk state (PLAYER_WALK).
PlayerReturnToWalk:
	jp PlayerEnterCutsceneWalk.enterWalk

; Trigger a directional jump/launch pad (state PLAYER_LAUNCH_START) from special ground tiles $25..$28.
; Input: A = launch direction (0 = +Y, 1 = +X, 2 = -Y, 3 = -X); reads speed from hGroundCell >> 1.
PlayerStartLaunch:
	ld [wLaunchDir], a
	ld a, $16
	rst RstPlaySound
	ldh a, [hGroundCell]
	srl a
	ld [wLaunchSpeed], a
	ld a, PLAYER_LAUNCH_START
	ldh [hObjState], a
	ret

; State PLAYER_LAUNCH_START: set initial velocity and animation for a jump/launch pad.
; Uses speed wLaunchSpeed * 128 in state PLAYER_LAUNCHED_LOCKED (no air control) when 1 <= wLaunchSpeed <= $20,
; otherwise defaults to $0400 in state PLAYER_LAUNCHED (air control allowed).
PlayerStateLaunchStart:
	ld hl, $0400 ; constant, default horizontal launch speed (4.0 px/frame)
	ld a, PLAYER_LAUNCHED
	ldh [hObjState], a
	ld a, [wLaunchSpeed]
	or a, a
	jr z, .setVelocity
	cp a, $21
	jr nc, .setVelocity
	ld h, a
	xor a, a
	sra h
	rra
	ld l, a
	ld a, PLAYER_LAUNCHED_LOCKED
	ldh [hObjState], a
.setVelocity:
	ld a, [wLaunchDir]
	or a, a
	jr nz, .notDown
	ld a, l
	ldh [hObjVelY], a
	ld a, h
	ldh [hObjVelYHi], a
	xor a, a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	jr .launch

.notDown:
	dec a
	jr nz, .notRight
	ld a, l
	ldh [hObjVelX], a
	ld a, h
	ldh [hObjVelXHi], a
	xor a, a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	jr .launch

.notRight:
	dec a
	jr nz, .left
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
	ld a, l
	ldh [hObjVelY], a
	ld a, h
	ldh [hObjVelYHi], a
	xor a, a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	jr .launch

.left:
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
	ld a, l
	ldh [hObjVelX], a
	ld a, h
	ldh [hObjVelXHi], a
	xor a, a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
.launch:
	ld a, $80
	ldh [hObjVelZ], a
	ld a, $05
	ldh [hObjVelZHi], a
	call UpdateObjectAngle
	ld b, $10 ; constant, launch sprite set ID
	call SetPlayerSpriteDiv4
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [PlayerHighJumpFrames]
	ldh [hObjFrame], a
	ret

; States PLAYER_LAUNCHED (air control) and PLAYER_LAUNCHED_LOCKED (locked trajectory): airborne launch/fall.
; Moves without tile collision, applies gravity, and either lands on empty tiles
; near Z=0 or triggers the fall death screen (wGameState = GAME_FALL_DEATH).
; Sub-entry .startJump starts a normal player jump (state PLAYER_JUMP) from walking.
PlayerStateLaunched:
	ld hl, $0060 ; constant, animation speed (8.8 fixed-point)
	ld de, PlayerHighJumpFrames
	call AdvanceAnimFrame
	call MoveObjectXYNoCollide
	call UpdateObjectZ
	ld hl, $ff9c ; constant, gravity acceleration (-100)
	add hl, bc
	ld a, l
	ldh [hObjVelZ], a
	ld a, h
	ldh [hObjVelZHi], a
	bit 7, h
	jr z, .checkAirControl
	ldh a, [hObjZ]
	add a, a ; carry = sign bit (below ground level Z < 0)
	jr nc, .checkAirControl
	call GetGroundTileType
	or a, a
	jr nz, .fallDeath
	ldh a, [hObjZ]
	cp a, $f8
	jp nc, PlayerEnterCutsceneWalk.enterWalk
.fallDeath:
	ld a, GAME_FALL_DEATH
	ld [wGameState], a
	call LosePlayerLife
	jp StartPlayerRespawnFade

.checkAirControl:
	ldh a, [hObjState]
	and a, $7f
	cp a, PLAYER_LAUNCHED_LOCKED
	ret z
	ld a, [wJoypadHeld]
	ld d, a
	and a, PAD_CTRL_PAD
	jp z, .done
	ld a, d
	bit B_PAD_LEFT, d
	jr z, .checkRight
	and a, PAD_UP | PAD_DOWN
	jr nz, .leftDiag
	ldh a, [hObjVelX]
	sub a, $0f
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	sbc a, $00
	ldh [hObjVelXHi], a
	jr .checkVertical

.leftDiag:
	ldh a, [hObjVelX]
	sub a, $0a
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	sbc a, $00
	ldh [hObjVelXHi], a
.checkRight:
	bit B_PAD_RIGHT, d
	jr z, .checkVertical
	and a, PAD_UP | PAD_DOWN
	jr nz, .rightDiag
	ldh a, [hObjVelX]
	add a, $0f
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, $00
	ldh [hObjVelXHi], a
	jr .checkVertical

.rightDiag:
	ldh a, [hObjVelX]
	add a, $0a
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, $00
	ldh [hObjVelXHi], a
.checkVertical:
	ld a, d
	bit B_PAD_UP, d
	jr z, .checkDown
	and a, PAD_RIGHT | PAD_LEFT
	jr nz, .upDiag
	ldh a, [hObjVelY]
	sub a, $0f
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	sbc a, $00
	ldh [hObjVelYHi], a
	jr .done

.upDiag:
	ldh a, [hObjVelY]
	sub a, $0a
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	sbc a, $00
	ldh [hObjVelYHi], a
.checkDown:
	bit B_PAD_DOWN, d
	jr z, .done
	and a, PAD_RIGHT | PAD_LEFT
	jr nz, .downDiag
	ldh a, [hObjVelY]
	add a, $0f
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	adc a, $00
	ldh [hObjVelYHi], a
	jr .done

.downDiag:
	ldh a, [hObjVelY]
	add a, $0a
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	adc a, $00
	ldh [hObjVelYHi], a
.done:
	ret

.startJump:
	ld a, PLAYER_JUMP
	ldh [hObjState], a
	ld a, $80
	ldh [hObjVelZ], a
	ld a, $01
	ldh [hObjVelZHi], a
	ld b, $0e ; constant, jump sprite set ID
	call SetPlayerSpriteDiv2
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [PlayerJumpFrames]
	ldh [hObjFrame], a
	ld a, $15
	rst RstPlaySound
	ret

; State PLAYER_JUMP: normal airborne jump. Holding B adds upward thrust ($0032/frame)
; for variable jump height; D-pad steers in midair.
PlayerStateJump:
	ld hl, $0100 ; constant, animation speed (8.8 fixed-point)
	ld de, PlayerJumpFrames
	call AdvanceAnimFrame
	call ApplyDragBothEighth
	call UpdatePlayerPhysicsNoDrag
	ldh a, [hObjZ]
	or a, a
	jp z, PlayerEnterCutsceneWalk.land
	ld a, [wJoypadHeld]
	bit B_PAD_B, a
	jr z, .checkAirMove
	ldh a, [hObjVelZ]
	ld c, a
	ldh a, [hObjVelZHi]
	ld b, a
	ld hl, $0032 ; constant, extra upward velocity while B is held
	add hl, bc
	ld a, l
	ldh [hObjVelZ], a
	ld a, h
	ldh [hObjVelZHi], a
.checkAirMove:
	ld a, [wJoypadHeld]
	ld d, a
	and a, PAD_CTRL_PAD
	jp z, .updateFacing
	ld a, d
	bit B_PAD_LEFT, d
	jr z, .checkRight
	and a, PAD_UP | PAD_DOWN
	jr nz, .leftDiag
	ldh a, [hObjVelX]
	sub a, $64
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	sbc a, $00
	ldh [hObjVelXHi], a
	jr .checkVertical

.leftDiag:
	ldh a, [hObjVelX]
	sub a, $46
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	sbc a, $00
	ldh [hObjVelXHi], a
.checkRight:
	bit B_PAD_RIGHT, d
	jr z, .checkVertical
	and a, PAD_UP | PAD_DOWN
	jr nz, .rightDiag
	ldh a, [hObjVelX]
	add a, $64
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, $00
	ldh [hObjVelXHi], a
	jr .checkVertical

.rightDiag:
	ldh a, [hObjVelX]
	add a, $46
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, $00
	ldh [hObjVelXHi], a
.checkVertical:
	ld a, d
	bit B_PAD_UP, d
	jr z, .checkDown
	and a, PAD_RIGHT | PAD_LEFT
	jr nz, .upDiag
	ldh a, [hObjVelY]
	sub a, $64
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	sbc a, $00
	ldh [hObjVelYHi], a
	jr .updateFacing

.upDiag:
	ldh a, [hObjVelY]
	sub a, $46
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	sbc a, $00
	ldh [hObjVelYHi], a
.checkDown:
	bit B_PAD_DOWN, d
	jr z, .updateFacing
	and a, PAD_RIGHT | PAD_LEFT
	jr nz, .downDiag
	ldh a, [hObjVelY]
	add a, $64
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	adc a, $00
	ldh [hObjVelYHi], a
	jr .updateFacing

.downDiag:
	ldh a, [hObjVelY]
	add a, $46
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	adc a, $00
	ldh [hObjVelYHi], a
.updateFacing:
	call CalcPlayerMoveSpeed
	cp a, $02
	ret c
	call UpdateObjectAngle
	ld b, $0e ; constant, jump sprite set ID
	jp SetPlayerSpriteDiv2

; Enter waypoint-follow walk state (PLAYER_WAYPOINT_WALK); sub-entries .land and .enterWalk enter
; normal walking (state PLAYER_WALK), resetting animation position and updating sprites.
PlayerEnterCutsceneWalk:
	ld a, PLAYER_WAYPOINT_WALK
	jr .setState

.land:
	xor a, a
	ldh [hObjZ], a
.enterWalk: ; entry for walk state (PLAYER_WALK)
	ld a, PLAYER_WALK
.setState:
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	jp UpdatePlayerMoveAnim

; State PLAYER_WAYPOINT_WALK: scripted/intro walk following a waypoint without collision.
; Switches to normal walk state (PLAYER_WALK) once FollowWaypoint clears hWaypointAhead.
PlayerStateWaypointWalk:
	call MoveObjectXYNoCollide
	call FollowWaypoint
	ldh a, [hWaypointAhead]
	or a, a
	jr z, PlayerEnterCutsceneWalk.enterWalk
	jp UpdatePlayerMoveAnim

; State PLAYER_WALK: normal standing, walking, and running on foot.
; B starts a jump; D-pad accelerates X/Y (Y cardinal slightly faster for isometric feel).
PlayerStateWalk:
	call UpdatePlayerPhysics
	ld a, [wJoypadPressed]
	bit B_PAD_B, a
	jp nz, PlayerStateLaunched.startJump
	ld a, [wJoypadHeld]
	ld d, a
	and a, PAD_CTRL_PAD
	jp z, .updateAnim
	ld a, d
	bit B_PAD_LEFT, d
	jr z, .checkRight
	and a, PAD_UP | PAD_DOWN
	jr nz, .leftDiag
	ldh a, [hObjVelX]
	sub a, $c8
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	sbc a, $00
	ldh [hObjVelXHi], a
	jr .checkVertical

.leftDiag:
	ldh a, [hObjVelX]
	sub a, $8d
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	sbc a, $00
	ldh [hObjVelXHi], a
.checkRight:
	bit B_PAD_RIGHT, d
	jr z, .checkVertical
	and a, PAD_UP | PAD_DOWN
	jr nz, .rightDiag
	ldh a, [hObjVelX]
	add a, $c8
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, $00
	ldh [hObjVelXHi], a
	jr .checkVertical

.rightDiag:
	ldh a, [hObjVelX]
	add a, $8d
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, $00
	ldh [hObjVelXHi], a
.checkVertical:
	ld a, d
	bit B_PAD_UP, d
	jr z, .checkDown
	and a, PAD_RIGHT | PAD_LEFT
	jr nz, .upDiag
	ldh a, [hObjVelY]
	sub a, $f0
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	sbc a, $00
	ldh [hObjVelYHi], a
	jr .updateAnim

.upDiag:
	ldh a, [hObjVelY]
	sub a, $8d
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	sbc a, $00
	ldh [hObjVelYHi], a
.checkDown:
	bit B_PAD_DOWN, d
	jr z, .updateAnim
	and a, PAD_RIGHT | PAD_LEFT
	jr nz, .downDiag
	ldh a, [hObjVelY]
	add a, $f0
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	adc a, $00
	ldh [hObjVelYHi], a
	jr .updateAnim

.downDiag:
	ldh a, [hObjVelY]
	add a, $8d
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	adc a, $00
	ldh [hObjVelYHi], a
.updateAnim:
	call UpdatePlayerMoveAnim
	call CheckPlayerAction
	ret

; Update player facing, sprite set, and animation frame from actual ground speed.
; Speed >= $14 plays the run cycle (with footstep SFX $2b/$2c); slower speeds fall
; through to UpdatePlayerSlowAnim.
UpdatePlayerMoveAnim:
	call CalcPlayerMoveSpeed
	cp a, $14
	jr c, UpdatePlayerSlowAnim
	push hl
	call UpdateObjectAngle
	ld b, $04 ; constant, run sprite set ID
	call SetPlayerSpriteDiv2
	pop hl
	ld hl, $0080 ; constant, run animation speed (8.8 fixed-point)
	ld de, PlayerRunFrames
	call AdvanceAnimFrame
	ldh a, [hObjFrame]
	cp a, $03
	jr z, .stepLeft
	cp a, $07
	ret nz
	ld a, $2c
	rst RstPlaySound
	ret

.stepLeft:
	ld a, $2b
	rst RstPlaySound
	ret

.calcAndUpdateSlow: ; Unreferenced entry.
	call CalcPlayerMoveSpeed

; Select idle sprite (speed < 3, depending on equipped weapon wPlayerWeapon) or walk cycle
; (3 <= speed < $14) using speed * 8 in HL.
UpdatePlayerSlowAnim:
	cp a, $03
	jr nc, .walkCycle
	ld a, [wPlayerWeapon]
	dec a
	ld b, $06 ; constant, saber idle sprite set ID
	jr z, .setIdle8Dir
	ld b, $12 ; constant, Force push idle sprite set ID
	dec a
	ld a, $04
	jr z, .setIdle8Dir
	xor a, a
	ld b, $0a ; constant, blaster idle sprite set ID
	ldh [hObjFrame], a
	jp SetPlayerSpriteDiv2

.setIdle8Dir:
	ldh [hObjFrame], a
	call SetPlayerSpriteDiv4
	ret

.walkCycle:
	push hl
	call UpdateObjectAngle
	ld b, $02 ; constant, walk sprite set ID
	call SetPlayerSpriteDiv2
	pop hl
	ldh a, [hObjAnimPos]
	cp a, $0f
	jr c, .advanceWalk
	xor a, a
	ldh [hObjAnimPos], a
.advanceWalk:
	ld de, PlayerWalkFrames
	jp AdvanceAnimFrame

; Set 8-direction player sprite table B and save companion saber overlay pointer
; (hl + $18) in wSaberAnimPtrHi:wSaberAnimPtr.
SetPlayerSpriteDiv4:
	call SetDirectionAnim8
	ld bc, $0018 ; constant, offset to companion saber overlay anim
	add hl, bc
	ld a, l
	ld [wSaberAnimPtr], a
	ld a, h
	ld [wSaberAnimPtrHi], a
	ret

; Set 16-direction player sprite table B and save companion saber overlay pointer
; (hl + $30) in wSaberAnimPtrHi:wSaberAnimPtr.
SetPlayerSpriteDiv2:
	call SetDirectionAnim16
	ld bc, $0030 ; constant, offset to companion saber overlay anim
	add hl, bc
	ld a, l
	ld [wSaberAnimPtr], a
	ld a, h
	ld [wSaberAnimPtrHi], a
	ret

; Compute isometric ground displacement since start of frame: sqrt(dx^2 + (2*dy)^2).
; Stores speed in A and wPlayerMoveSpeed, and returns speed * 8 in HL for animation scaling.
CalcPlayerMoveSpeed:
	ld a, [wPlayerXFrac]
	ld c, a
	ld a, [wConveyorNudgeX]
	ld b, a
	ld a, [wPlayerX]
	add a, b
	ld b, a
	ldh a, [hObjXFrac]
	sub a, c
	ld c, a
	ldh a, [hObjX]
	sbc a, b
	ld b, a
	call MultiplyMagnitudeByOddMagnitude
	ld l, h
	ld h, a
	push hl
	ld a, [wPlayerYFrac]
	ld c, a
	ld a, [wPlayerY]
	ld b, a
	ldh a, [hObjYFrac]
	sub a, c
	ld c, a
	ldh a, [hObjY]
	sbc a, b
	sla c
	rla
	ld b, a
	call MultiplyMagnitudeByOddMagnitude
	pop de
	ld l, h
	ld h, a
	add hl, de
	ld b, h
	ld c, l
	call SquareRootHl
	ld [wPlayerMoveSpeed], a
	ld h, $00
	ld l, a
	add hl, hl
	add hl, hl
	add hl, hl
	ret

; Queue 1 point of damage on the player and switch to hurt state (PLAYER_HURT_START, or PLAYER_VEHICLE_HURT in the vehicle of level 4)
; if currently vulnerable. Returns carry set if damage was applied.
TryDamagePlayer:
	ldh a, [hObjState]
	and a, $7f
	cp a, PLAYER_KNOCKBACK_START
	ret nc
	cp a, PLAYER_HURT_START
	jr nc, .queueDamage
	ld a, [wPlayerInvulnTimer]
	or a, a
	ret nz
	ld a, [wLevel]
	cp a, LEVEL_VEHICLE
	ld a, PLAYER_HURT_START
	jr nz, .setState
	ld a, PLAYER_VEHICLE_HURT
.setState:
	ldh [hObjState], a
.queueDamage:
	ld hl, wPendingDamage
	inc [hl]
	scf
	ret

; Check if an active lightsaber swing (wPlayerWeapon == WEAPON_SABER and wSaberComboStep != 0) blocks an incoming
; projectile from angle hObjAngle. Returns A = 1, carry clear when blocked; otherwise
; queues 1 damage and returns A = 0, carry set.
CheckSaberBlockOrDamage:
	ld a, [wPlayerWeapon]
	dec a
	jr nz, .takeDamage
	ldh a, [hObjAngle]
	ld b, a
	ld a, [wPlayerAngle]
	add a, $18 ; shift to center opposite-facing arc ([-8, +7] mod 32)
	sub a, b
	and a, $1f
	cp a, $10
	jr nc, .takeDamage
	ld a, [wSaberComboStep]
	or a, a
	jr z, .takeDamage
	ld a, $01
	ret

.takeDamage:
	call QueuePlayerDamage1
	xor a, a
	scf
	ret
