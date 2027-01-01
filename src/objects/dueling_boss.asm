; Extra spawn. Link the boss into list zero, copy waypoint parameters and allocate two palettes.
SpawnDuelingBoss:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_BOSS
	inc l
	ld [hl], BOSS_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	xor a, a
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
	ld hl, BossMeterPalette
	ld de, wBattleDroidPalette
	call AllocSpritePalette
	ld hl, BossPalette
	ld de, wBossPalette
	jp AllocSpritePalette

; Red, red and white for the health display, each as red, blue, green.
BossMeterPalette:
	db $1f, $00, $00
	db $1f, $00, $00
	db $1f, $1f, $1f

; Three red, blue, green triples for the boss sprite.
BossPalette:
	db $00, $00, $00
	db $1f, $0b, $06
	db $15, $15, $15

; Twelve handlers indexed by the even boss state.
DuelingBossStates:
	dw InitDuelingBoss
	dw ApproachBossWaypoint
	dw CircleBossTarget
	dw RetreatFromPlayer
	dw ApproachForLeap
	dw ApproachForStrike
	dw UpdateBossLeap
	dw SwingBossWeapon
	dw UpdateBossHurt
	dw UpdateBossDefeat
	dw UpdateBossDaze
	dw HoldDefeatedBoss
	ASSERT @ - DuelingBossStates == BOSS_DEFEATED + 2

; Walking frames followed by $ff and four more $ff bytes.
BossWalkFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $ff, $ff, $ff, $ff, $ff

; Four hit reaction frames followed by $ff.
BossHurtFrames:
	db $00, $01, $02, $03, $ff

; Eleven leap frames followed by three $ff bytes.
BossLeapFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $ff, $ff, $ff

; Seven defeat frames followed by $ff.
BossDefeatFrames:
	db $00, $01, $02, $03, $04, $05, $06, $ff

; Pointers for strike choices one through three.
BossStrikeSequences:
	dw BossShortStrikeFrames
	dw BossMediumStrikeFrames
	dw BossLongStrikeFrames

; Five strike frames followed by $ff.
BossShortStrikeFrames:
	db $19, $1a, $1b, $1c, $1d, $ff

; Seven strike frames followed by $ff.
BossMediumStrikeFrames:
	db $20, $21, $25, $26, $27, $28, $29, $ff

; Nine strike frames followed by $ff.
BossLongStrikeFrames:
	db $31, $32, $33, $34, $35, $36, $37, $38, $39, $ff

; Thirty frames of the dazed boss followed by $ff.
BossDazeFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $0c, $0d, $0e, $0f
	db $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $1a, $1b, $1c, $1d, $ff

; TYPE_BOSS. Track the player, handle the music transition and dispatch the boss at DE.
; Outside the leap, the Z fraction doubles as a timer or a remaining strike count.
UpdateDuelingBoss:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	ld a, l
	ldh [hBossNode], a
	ld a, h
	ldh [hBossNodeHi], a
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	load_fields hObjSpeed, hObjSteerTimer, hObjVelZ, hObjVelZHi, hObjZFrac, hObjVar3
	call UpdatePlayerTarget
	ldh a, [hObjVar3]
	bit 7, a
	jr z, .checkMusic
	call IsObjOnScreen
	jr nc, .checkHit
	ldh a, [hObjVar3]
	sub a, $40
	ldh [hObjVar3], a
	call SaveMusicState
	ld a, $03
	rst RstPlayMusic
	jr .checkHit
.checkMusic:
	bit 6, a
	jr z, .checkHit
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, [wMusicFlags]
	and a, $0f
	jr nz, .checkHit
	ld a, [wLaneActive]
	or a, a
	jr nz, .checkHit
	call RestoreMusicState
	ldh a, [hObjVar3]
	sub a, $40
	ldh [hObjVar3], a
.checkHit:
	ldh a, [hObjState]
	bit 7, a
	jr z, .dispatch
	and a, $7f
	ldh [hObjState], a
	cp a, BOSS_LEAP
	call c, StartBossDaze
	ld hl, wPlayerState
	set 7, [hl]
.dispatch:
	ld hl, .draw
	push hl
	ldh a, [hObjState]
	add a, LOW(DuelingBossStates)
	ld l, a
	ld h, HIGH(DuelingBossStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.draw:
	ldh a, [hObjY]
	sub a, $5c
	ldh a, [hObjYHi]
	sbc a, $01
	jr c, .lowerBound
	ld a, $5c
	ldh [hObjY], a
	ld a, $01
	ldh [hObjYHi], a
.lowerBound:
	ldh a, [hObjY]
	sub a, $80
	ldh a, [hObjYHi]
	sbc a, $00
	jr nc, .meter
	ld a, $80
	ldh [hObjY], a
	ld a, $00
	ldh [hObjYHi], a
.meter:
	ldh a, [hObjVar3]
	and a, $3f
	ld b, a
	ld de, SpriteAnimList39 + 15 * 3
	ld a, [wBattleDroidPalette]
	call QueueWorldFrameWithAttributes
	ld a, [wBossPalette]
	call QueueCurrentFrameWithAttributes
	ldh a, [hObjState]
	cp a, BOSS_DEFEAT
	jr nc, .save
	ld a, [wBossSaberAnimPtr]
	ld e, a
	ld a, [wBossSaberAnimPtrHi]
	ld d, a
	ld a, $0e
	call QueueCurrentFrameWithDescriptor
.save:
	pop hl
	push hl
	call UpdateAimTarget
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	save_fields hObjSpeed, hObjSteerTimer, hObjVelZ, hObjVelZHi, hObjZFrac, hObjVar3
	ret

; Set twelve health points with bit seven marking the pending music change.
InitDuelingBoss:
	xor a, a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjAngle], a
	ld [wBossAttackToggle], a
	ld a, $04
	ldh [hObjPushRadius], a
	ld a, $80 | 12
	ldh [hObjVar3], a
.walk:
	ld a, BOSS_WAYPOINT
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjFrame], a
	ld b, $42
	call SetBossWalkSprites
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BossWalkFrames]
	ldh [hObjFrame], a
	ret

; Follow waypoints until the player comes within 80 pixels.
ApproachBossWaypoint:
	call AllowBossMovement
	ret nc
	call FollowWaypoint
	ldh a, [hPlayerDist]
	cp a, $50
	jr c, .beginCircle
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
	ld l, a
	ld h, $00
	add hl, hl
	push hl
	call UpdateObjectAngle
	ld b, $42
	call SetBossWalkSprites
	pop hl
	ld de, BossWalkFrames
	jp AdvanceAnimFrame
.beginCircle:
	ld a, BOSS_CIRCLE
	ldh [hObjState], a
	xor a, a
	ldh [hObjFrame], a
	ldh [hObjAnimPos], a
	call Random
	and a, $1f
	add a, $08
	ldh [hObjZFrac], a
	call Random
	rra
	ld a, $17
	jr c, .setOffset
	ld a, $19
.setOffset:
	ldh [hObjVelZ], a

; Steer at an offset to the player angle for a random time, then alternate attacks.
CircleBossTarget:
	call AllowBossMovement
	ret nc
	ldh a, [hPlayerDist]
	cp a, $64
	jr nc, InitDuelingBoss.walk
	ldh a, [hObjZFrac]
	dec a
	ldh [hObjZFrac], a
	jr z, AccelerateBoss.chooseAttack
	; This state reuses the vertical speed byte as an angular offset.
	ldh a, [hObjVelZ]
	ld b, a
	ldh a, [hPlayerAngle]
	add a, b
.steer:
	call AccelerateBoss
	jr ApproachBossWaypoint.move

; Apply drag and add the vector for direction A modulo 32.
AccelerateBoss:
	and a, $1f
	ldh [hObjAngle], a
	call ApplyDragBothQuarter
	ldh a, [hObjAngle]
	ld bc, BossAccelerationVectors
	ld l, a
	ld h, $00
	add hl, hl
	add hl, hl
	add hl, bc
	ldh a, [hObjVelX]
	add a, [hl]
	inc hl
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, [hl]
	inc hl
	ldh [hObjVelXHi], a
	ldh a, [hObjVelY]
	add a, [hl]
	inc hl
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	adc a, [hl]
	inc hl
	ldh [hObjVelYHi], a
	ret
.chooseAttack:
	ld a, [wBossAttackToggle]
	xor a, $01
	ld [wBossAttackToggle], a
	ld a, BOSS_APPROACH_LEAP
	jr z, .switchState
	ld a, BOSS_APPROACH_STRIKE
.switchState:
	ldh [hObjState], a
	ret

; Close to within 30 pixels before jumping.
ApproachForLeap:
	ldh a, [hPlayerDist]
	cp a, $1e
	jp c, StartBossLeap
.checkDistance:
	cp a, $64
	jp nc, InitDuelingBoss.walk
	ldh a, [hPlayerAngle]
	add a, $10
	jr CircleBossTarget.steer

; Close to within 16 pixels before choosing a strike sequence.
ApproachForStrike:
	ldh a, [hPlayerDist]
	cp a, $10
	jr nc, ApproachForLeap.checkDistance
.startCombo:
	ld a, BOSS_SWING
	ldh [hObjState], a
	call Random
	and a, $03
	ldh [hObjZFrac], a
.chooseStrike:
	call Random
	and a, $03
	jr z, .chooseStrike
	ld [wBossStrikeChoice], a
	add a, a
	add a, LOW(BossStrikeSequences - 2)
	ld l, a
	ld h, HIGH(BossStrikeSequences - 2)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, [hl]
	ldh [hObjFrame], a
	ld b, $44
	call SetBossActionSprites
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld [wBossStrikeFlags], a
	call Random
	and a, $01
	add a, $4b
	rst RstPlaySound
	ret

; Test for a block, arm damage on frame position three and chain remaining strikes.
SwingBossWeapon:
	ldh a, [hPlayerAngle]
	xor a, $10
	ldh [hObjAngle], a
	ld b, $04
	call CheckPlayerAttackHit
	jr c, .checkDamage
	ld hl, wBossStrikeFlags
	set 1, [hl]
	ld a, $46
	rst RstPlaySound
.checkDamage:
	ld a, [wBossStrikeFlags]
	dec a
	jr nz, .checkFrame
	ld a, $03
	ld [wBossStrikeFlags], a
	call QueuePlayerDamage1
	xor a, a
	ldh [hObjZFrac], a
.checkFrame:
	ldh a, [hObjAnimPos]
	cp a, $03
	jr nz, .checkDistance
	ld hl, wBossStrikeFlags
	set 0, [hl]
.checkDistance:
	ldh a, [hPlayerDist]
	cp a, $0c
	jr nc, .move
	ldh a, [hObjAngle]
	call AccelerateBoss
.move:
	call ApplyDragBothQuarter
	call MoveObjectWithPlayerPush
	ld b, $44
	call SetBossActionSprites
	ld a, [wBossStrikeChoice]
	add a, a
	add a, LOW(BossStrikeSequences - 2)
	ld l, a
	ld h, HIGH(BossStrikeSequences - 2)
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	ld hl, $00a0 ; constant, animation rate
	call AdvanceAnimFrame
	ret c
	ldh a, [hObjZFrac]
	or a, a
	jp z, StartBossRetreat
	dec a
	ldh [hObjZFrac], a
	jp ApproachForStrike.chooseStrike

; Unlink the boss during the leap and set the horizontal launch velocity by angle.
StartBossLeap:
	ld a, BOSS_LEAP
	ldh [hObjState], a
	call RemoveObjectFromList
	ld a, $00
	ldh [hObjVelZ], a
	ld a, $04
	ldh [hObjVelZHi], a
	ldh a, [hPlayerAngle]
	add a, $10
	and a, $1f
	ldh [hObjAngle], a
	ld bc, BossLeapVectors
	ld l, a
	ld h, $00
	add hl, hl
	add hl, hl
	add hl, bc
	load_fields hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BossLeapFrames]
	ldh [hObjFrame], a
	xor a, a
	ld [wBossLeapParried], a
	ld b, $4a
	jp SetBossActionSprites

; Check the player attack or inflict damage and knockback. Rejoin list zero on landing.
UpdateBossLeap:
	call MoveObjectXY
	call UpdateObjectZ
	ld hl, -100 ; constant, vertical acceleration
	add hl, bc
	ld a, l
	ldh [hObjVelZ], a
	ld a, h
	ldh [hObjVelZHi], a
	ld hl, $00b0 ; constant, animation rate
	ld de, BossLeapFrames
	call AdvanceAnimFrame
	ld hl, wPlayerX
	ld b, $08
	call CheckObjInBox
	jr nc, .checkLanding
	ld a, [wAttackActive]
	or a, a
	jr z, .checkHit
	ld a, $01
	ld [wBossLeapParried], a
	jr .checkLanding
.checkHit:
	ld a, [wPlayerState]
	cp a, PLAYER_KNOCKBACK_START
	jr nc, .checkLanding
	ld a, [wBossLeapParried]
	or a, a
	jr nz, .checkLanding
	push bc
	push hl
	call QueuePlayerDamage2
	ld a, PLAYER_KNOCKBACK_START
	ld [wPlayerState], a
	ld a, $0f
	ld [wKnockbackTimer], a
	ldh a, [hObjAngle]
	add a, LOW(SineTable)
	ld l, a
	ld h, HIGH(SineTable)
	jr nc, .pushX
	inc h
.pushX:
	ld b, [hl]
	xor a, a
	REPT 4
		sra b
		rra
	ENDR
	ld [wPlayerVelX], a
	ld a, b
	ld [wPlayerVelXHi], a
	ld a, l
	add a, $08
	and a, $1f
	add a, LOW(SineTable)
	ld l, a
	ld b, [hl]
	xor a, a
	REPT 4
		sra b
		rra
	ENDR
	ld [wPlayerVelY], a
	ld a, b
	ld [wPlayerVelYHi], a
	pop hl
	pop bc
.checkLanding:
	ldh a, [hObjZ]
	dec a
	rla
	ret nc
	ld a, [wObjectLists]
	ld e, a
	ld a, [wObjectLists + 1]
	ld d, a
	ldh a, [hBossNode]
	ld [wObjectLists], a
	ld l, a
	ldh a, [hBossNodeHi]
	ld h, a
	ld [wObjectLists + 1], a
	xor a, a
	ldh [hObjPrev], a
	ldh [hObjPrevHi], a
	ld a, e
	ldh [hObjNext], a
	ld a, d
	ldh [hObjNextHi], a
	or a, a
	jr z, .checkParry
	ld a, e
	add a, $0c
	ld e, a
	ld a, l
	ld [de], a
	inc e
	ld a, h
	ld [de], a
.checkParry:
	ld a, [wBossLeapParried]
	or a, a
	jp z, ApproachBossWaypoint.beginCircle

; A Force push dazes the boss for up to sixty ticks. Only now can he be hurt.
StartBossDaze:
	ld a, BOSS_DAZE
	ldh [hObjState], a
	ld a, $3c
	ldh [hObjZFrac], a
	ld b, $4c
	call SetDirectionAnim8
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BossDazeFrames]
	ldh [hObjFrame], a
	ret

; Check bolts and melee contact. The relative angle determines whether the boss counters.
UpdateBossDaze:
	ld hl, $0080 ; constant, animation rate
	ld de, BossDazeFrames
	call AdvanceAnimFrame
	call ApplyDragBothQuarter
	call MoveObjectWithPlayerPush
	ld b, $03
	call CheckBoltListHit
	jr nc, .melee
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	jr .contact
.melee:
	ld b, $04
	call CheckPlayerAttackHit
	jr c, .tick
.contact:
	ld a, $46
	rst RstPlaySound
	ldh a, [hObjAngle]
	ld b, a
	ldh a, [hPlayerAngle]
	sub a, b
	add a, $08
	and a, $1f
	cp a, $10
	jp nc, ApproachForStrike.startCombo
	jr DamageBoss
.tick:
	ldh a, [hObjZFrac]
	dec a
	ldh [hObjZFrac], a
	ret nz
	jp ApproachBossWaypoint.beginCircle

; Subtract two or three health points, clamping at zero.
DamageBoss:
	ld a, BOSS_HURT
	ldh [hObjState], a
	ld b, $46
	call SetBossActionSprites
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BossHurtFrames]
	ldh [hObjFrame], a
	ld b, $03
	ld a, [wDifficulty]
	or a, a
	jr z, .subtract
	dec b
.subtract:
	ldh a, [hObjVar3]
	sub a, b
	jr nc, .storeHealth
	xor a, a
.storeHealth:
	ldh [hObjVar3], a
	jr z, StartBossDefeat
	ret

; Slow the boss during the hit animation, then resume circling.
UpdateBossHurt:
	call ApplyDragBothQuarter
	call MoveObjectWithPlayerPush
	ld hl, $0040 ; constant, animation rate
	ld de, BossHurtFrames
	call AdvanceAnimFrame
	ret c
	jp ApproachBossWaypoint.beginCircle

; Select the defeat sprite and reset the frame sequence.
StartBossDefeat:
	ld b, $48
	call SetBossActionSprites
	ld a, BOSS_DEFEAT
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [BossDefeatFrames]
	ldh [hObjFrame], a
	ret

; Finish on frame six and start the transition to GAME_ENDING_TEXT.
UpdateBossDefeat:
	ld hl, $0080 ; constant, animation rate
	ld de, BossDefeatFrames
	call AdvanceAnimFrame
	ret c
	ld a, $06
	ldh [hObjFrame], a
	ld a, GAME_ENDING_TEXT
	ld [wGameState], a
	ld a, BOSS_DEFEATED
	ldh [hObjState], a
	ld a, $02
	ld [wExitFadePending], a
	ld a, $ff
	ld [wPaletteFadeApplied], a
	ld a, $80
	ld [wPaletteFadeStepFrac], a
	ld a, $00
	ld [wPaletteFadeStep], a
	ld a, $40
	ld [wPaletteFadeTarget], a
	ret

; Leave the last frame in place.
HoldDefeatedBoss:
	ret

; Reset the frame before steering away from the player.
StartBossRetreat:
	xor a, a
	ldh [hObjFrame], a
	ldh [hObjAnimPos], a
	ld a, BOSS_RETREAT
	ldh [hObjState], a

; Back away until there is room to circle or resume following waypoints.
RetreatFromPlayer:
	call AllowBossMovement
	ret nc
	ldh a, [hPlayerDist]
	cp a, $64
	jp nc, InitDuelingBoss.walk
	cp a, $32
	jp nc, ApproachBossWaypoint.beginCircle
	ldh a, [hPlayerAngle]
	jp CircleBossTarget.steer

; Signed X and Y increments for each of 32 directions.
BossAccelerationVectors:
	dw    0,  160
	dw   31,  156
	dw   61,  147
	dw   88,  133
	dw  113,  113
	dw  133,   88
	dw  147,   61
	dw  156,   31
	dw  160,    0
	dw  156,  -31
	dw  147,  -61
	dw  133,  -88
	dw  113, -113
	dw   88, -133
	dw   61, -147
	dw   31, -156
	dw    0, -160
	dw  -31, -156
	dw  -61, -147
	dw  -88, -133
	dw -113, -113
	dw -133,  -88
	dw -147,  -61
	dw -156,  -31
	dw -160,    0
	dw -156,   31
	dw -147,   61
	dw -133,   88
	dw -113,  113
	dw  -88,  133
	dw  -61,  147
	dw  -31,  156

; Signed X and Y launch velocities for each of 32 directions.
BossLeapVectors:
	dw    0,  768
	dw  149,  753
	dw  293,  709
	dw  426,  638
	dw  543,  543
	dw  638,  426
	dw  709,  293
	dw  753,  149
	dw  768,    0
	dw  753, -149
	dw  709, -293
	dw  638, -426
	dw  543, -543
	dw  426, -638
	dw  293, -709
	dw  149, -753
	dw    0, -768
	dw -149, -753
	dw -293, -709
	dw -426, -638
	dw -543, -543
	dw -638, -426
	dw -709, -293
	dw -753, -149
	dw -768,    0
	dw -753,  149
	dw -709,  293
	dw -638,  426
	dw -543,  543
	dw -426,  638
	dw -293,  709
	dw -149,  753

; Select directional walking sprites and compute the secondary sprite pointer using C.
SetBossWalkSprites:
	call SetDirectionAnim8
	ld a, c
	add a, a
	add a, c
	add a, $48
	add a, l
	jr nc, .save
	inc h
.save:
	ld [wBossSaberAnimPtr], a
	ld a, h
	ld [wBossSaberAnimPtrHi], a
	ret

; Select an action sprite and save its companion pointer 48 bytes later.
SetBossActionSprites:
	call SetDirectionAnim8
	ld a, l
	add a, $30
	ld [wBossSaberAnimPtr], a
	ld a, h
	adc a, $00
	ld [wBossSaberAnimPtrHi], a
	ret

; Always return carry set. Callers skip movement on clear carry.
AllowBossMovement:
	scf
	ret
