; State PLAYER_KNOCKBACK_START: apply pending damage and initialize knockback recoil (state PLAYER_KNOCKBACK),
; or start death if health (wPlayerHealth) reaches 0.
PlayerStateKnockbackStart:
	ld a, PLAYER_KNOCKBACK
	ldh [hObjState], a
	ld a, [wPendingDamage]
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
	call UpdateObjectAngle
	xor a, $10
	ldh [hObjAngle], a
	ld b, $08 ; constant, hurt sprite set ID
	call SetPlayerSpriteDiv4
	xor a, a
	ldh [hObjFrame], a

; State PLAYER_KNOCKBACK: slide back while counting down wKnockbackTimer. Hitting $80 (set by door/object
; bump) ends knockback without invulnerability; hitting 0 grants $19 invulnerability frames.
PlayerStateKnockback:
	call UpdatePlayerPhysics
	ld a, [wKnockbackTimer]
	dec a
	ld [wKnockbackTimer], a
	cp a, $80
	jr z, .stop
	or a, a
	ret nz
	ld a, $19
	ld [wPlayerInvulnTimer], a
.stop:
	xor a, a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	jp PlayerEnterCutsceneWalk.enterWalk

; Apply 1/4 XY drag, then run movement collision, Z gravity, and ground tile checks.
UpdatePlayerPhysics:
	call ApplyDragBothQuarter

; Run XY collision move, update Z with gravity (-100), clamp to Z >= 0, and check ground tiles.
UpdatePlayerPhysicsNoDrag:
	call MovePlayerWithCollision
	call UpdateObjectZ
	jr nc, .applyGravity
	xor a, a
	ldh [hObjZ], a
	ld b, a
	ld c, a
.applyGravity:
	ld hl, $ff9c ; constant, gravity acceleration (-100)
	add hl, bc
	ld a, l
	ldh [hObjVelZ], a
	ld a, h
	ldh [hObjVelZHi], a

; Handle special ground tiles under the player (launch pads $25..$28, hazards $14/$38,
; water $37, one-shot arena triggers $74..$77 that lock the camera) and room/level exits
; detected via hLastCollisionTile and hGroundCell. Sub-entry .exitLevel is jumped to directly from endings.
CheckPlayerGroundTiles:
	call GetGroundTileType
	or a, a
	jp nz, .checkExits
	ldh a, [hGroundTile]
	sub a, $25
	jr c, .checkCameraTrigger
	cp a, $04
	jr nc, .checkSpecialHazard
	ld b, a
	ld a, [wPlayerY]
	sub a, $04
	and a, $0f
	cp a, $08
	ret nc
	ld a, b
	jp PlayerStartLaunch

.checkSpecialHazard:
	cp a, $13 ; hGroundTile == $38
	jp z, TryDamagePlayer
	ld b, a
	ldh a, [hObjZ]
	or a, a
	jp nz, .checkExits
	ld a, b
	cp a, $12 ; hGroundTile == $37
	jp z, QueuePlayerDrown
	jp .checkExits

.checkCameraTrigger:
	ldh a, [hGroundCell]
	srl a
	sub a, $74
	jr c, .checkGroundHazard
	cp a, $04
	jr nc, .checkGroundHazard
	; Index 4-entry pair table at wArenaCells (an entry is $ff once triggered).
	add a, a
	add a, LOW(wArenaCells)
	ld l, a
	ld h, HIGH(wArenaCells)
	ld a, [hl]
	cp a, $ff
	jr z, .checkGroundHazard
	ld [hl], $ff
	inc hl
	ld [wBorderCellX], a
	ld b, a
	swap a
	and a, $f0
	add a, $04
	ld c, a
	ld a, b
	swap a
	and a, $0f
	ld b, a
	ld a, [hl]
	ld [wBorderCellY], a
	swap a
	and a, $f0
	add a, $04
	ld e, a
	ld a, [hl+]
	swap a
	and a, $0f
	ld d, a
	ld hl, $0008 ; constant, camera view X offset
	add hl, bc
	ld a, l
	ld [wViewLeftX], a
	ld a, h
	ld [wViewLeftXHi], a
	ld hl, $0018 ; constant, camera view Y offset
	add hl, de
	ld a, l
	ld [wViewTopY], a
	ld a, h
	ld [wViewTopYHi], a
	ld a, CAMERA_LOCK_REQUEST
	ld [wCameraMode], a
.checkGroundHazard:
	ldh a, [hGroundTile]
	cp a, $14
	jr nz, .checkExits
	ldh a, [hObjZ]
	or a, a
	jr nz, .checkExits
	ldh a, [hObjState]
	and a, $7f
	cp a, PLAYER_HURT_START
	jr nc, .checkExits
	call TryDamagePlayer
	jr nc, .checkExits
	ld a, $2a
	rst RstPlaySound
.checkExits:
	ld a, [wExitFadePending]
	or a, a
	ret nz
	ldh a, [hLastCollisionTile]
	or a, a
	ret z
	dec a
	cp a, $09
	ret nc
	ldh a, [hGroundCell]
	and a, $fe
	ret z
	cp a, $f4
	jr nz, .checkRoomExit
.exitLevel: ; trigger level exit (wGameState = GAME_LEVEL_COMPLETE)
	ld a, [wExitFadePending]
	or a, a
	ret nz
	ld a, GAME_LEVEL_COMPLETE
	ld [wGameState], a
	ld a, $02
	ld [wExitFadePending], a
	ld a, $ff
	ld [wPaletteFadeApplied], a
	ld a, $00
	ld [wPaletteFadeStepFrac], a
	ld a, $04
	ld [wPaletteFadeStep], a
	ld a, $40
	ld [wPaletteFadeTarget], a
	ret

.checkRoomExit:
	cp a, $42
	jr c, .enterRoom
	cp a, $f6
	ret nz
	ld a, $01
	ld [wSpecialExitFlag], a
	ld a, $40
.enterRoom:
	rrca
	dec a
	ld [wRoomEntryIndex], a
	ld a, $02
	ld [wExitFadePending], a
	ld a, GAME_LOAD_ROOM
	ld [wGameState], a
	ld a, $ff
	ld [wPaletteFadeApplied], a
	ld a, $00
	ld [wPaletteFadeStepFrac], a
	ld a, $04
	ld [wPaletteFadeStep], a
	ld a, $40
	ld [wPaletteFadeTarget], a
	ret

; State PLAYER_DEATH_START: unequip lightsaber if held, decrement lives, and start death anim (PLAYER_DEATH).
PlayerStateDeathStart:
	call UnequipLightsaber
	ld a, PLAYER_DEATH
	ldh [hObjState], a
	ld b, $0c ; constant, death sprite set ID
	call SetDirectionAnim8
	call LosePlayerLife
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [PlayerDeathFrames]
	ldh [hObjFrame], a
	ret

; State PLAYER_DEATH: play death animation, then set room-respawn game state (GAME_RESPAWN) and fade.
PlayerStateDeathAnim:
	ld hl, $0080 ; constant, animation speed (8.8 fixed-point)
	ld de, PlayerDeathFrames
	call AdvanceAnimFrame
	ret c
	ld a, $06
	ldh [hObjFrame], a
	ld a, GAME_RESPAWN
	ld [wGameState], a

; Refill health, freeze player (state PLAYER_FROZEN), switch to Game Over (wGameState = GAME_OVER) if
; lives (wPlayerLives) wrapped to $ff, and start a slow fade to white.
StartPlayerRespawnFade:
	ld a, $0a
	ld [wPlayerHealth], a
	ld a, PLAYER_FROZEN
	ldh [hObjState], a
	ld a, $02
	ld [wExitFadePending], a
	ld a, [wPlayerLives]
	inc a
	jr nz, .startFade
	ld a, GAME_OVER
	ld [wGameState], a
.startFade:
	ld a, $ff
	ld [wPaletteFadeApplied], a
	ld a, $00
	ld [wPaletteFadeStepFrac], a
	ld a, $01
	ld [wPaletteFadeStep], a
	ld a, $40
	ld [wPaletteFadeTarget], a
	ret

; Probe ~8 pixels ahead of the player along wPlayerAngle (using the 32-byte sine table).
; If a hittable tile/switch (hGroundTile in $0a..$0f) is found, increments its
; counter in wRoomCounters[(hGroundCell >> 1) - 2], saturating at $ff. Restores player XY afterwards.
ProbeSaberTileHit:
	ldh a, [hObjX]
	ld c, a
	ldh a, [hObjXHi]
	ld b, a
	push bc
	ld a, [wPlayerAngle]
	inc a
	and a, $1e
	add a, LOW(SineTable)
	ld l, a
	ld h, HIGH(SineTable)
	jr nc, .noCarry
	inc h
.noCarry:
	ld a, [hl]
	rla
	sbc a, a
	ld d, a
	ld a, [hl]
	rra
	sra a
	sra a
	sra a
	add a, c
	ldh [hObjX], a
	ld a, d
	adc a, b
	ldh [hObjXHi], a
	ldh a, [hObjY]
	ld c, a
	ldh a, [hObjYHi]
	ld b, a
	push bc
	ld a, l
	add a, $08
	and a, $1f
	add a, LOW(SineTable)
	ld l, a
	ld a, [hl]
	rla
	sbc a, a
	ld d, a
	ld a, [hl]
	rra
	sra a
	sra a
	sra a
	add a, c
	ldh [hObjY], a
	ld a, d
	adc a, b
	ldh [hObjYHi], a
	call GetGroundTileType
	or a, a
	jr z, .restore
	ld b, a
	ldh a, [hGroundTile]
	cp a, $0a
	jr c, .restore
	cp a, $10
	jr nc, .restore
	dec b
	jr z, .recordHit
	dec b
	ld a, b
	cp a, $04
	jr nc, .restore
	call ClipHorizontalSlope
	jr nc, .restore
.recordHit:
	ldh a, [hGroundCell]
	and a, $fe
	jr z, .restore
	rra
	dec a
	dec a
	add a, LOW(wRoomCounters)
	ld l, a
	ld h, HIGH(wRoomCounters)
	inc [hl]
	jr nz, .restore
	dec [hl]
.restore:
	pop de
	pop bc
	ld a, c
	ldh [hObjX], a
	ld a, b
	ldh [hObjXHi], a
	ld a, e
	ldh [hObjY], a
	ld a, d
	ldh [hObjYHi], a
	ret

; State PLAYER_FROZEN: frozen no-op (used during death fade-out).
PlayerStateFrozen:
	ret

; Largest angle error for aiming a blaster bolt, indexed by target distance (0..127).
; Read by UpdatePlayerTarget in bank 00. Values shrink from 7 to 0 as distance grows.
BlasterAimTolerance:
	db $00, $07, $07, $07, $06, $06, $06, $05, $05, $05, $05, $04, $04, $04, $04, $04
	db $04, $03, $03, $03, $03, $03, $03, $03, $02, $02, $02, $02, $02, $02, $02, $02
	db $02, $02, $02, $02, $02, $02, $02, $01, $01, $01, $01, $01, $01, $01, $01, $01
	db $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01
	db $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01
	db $01, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	ds 32, 0

; Check tentative player position (hSpawnX/hSpawnY) against all 8 object lists in
; wObjectLists. Calls CollideBoxRadius16 (radius >= 8) or CollideBoxRadius8 (radius < 8)
; using object field +$0b. Returns carry set with push-out BC/DE on first hit.
CheckPlayerObjectCollision:
	ld hl, wObjectLists
	ld c, $08
.nextList:
	ld a, [hl+]
	push hl
	ld h, [hl]
	ld l, a
	or a, h
	jp z, .advanceList
.nextObj:
	push bc
	push hl
	ld c, l
	ld a, l
	add a, $0b ; constant, object collision radius field
	ld l, a
	ld a, [hl]
	or a, a
	jr z, .noHit
	ld l, c
	cp a, $08
	jr c, .smallRadius
	call CollideBoxRadius16
	jr .noHit

.smallRadius:
	call CollideBoxRadius8
.noHit:
	pop hl
	jr c, .hit
	pop bc
	ld a, l
	add a, $0e ; constant, object list next pointer
	ld l, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	xor a, a
	or a, h
	jr nz, .nextObj
.advanceList:
	pop hl
	inc hl
	dec c
	jr nz, .nextList
	ret

.hit:
	pop hl
	pop hl
	ret

; Move the player by X/Y velocity (plus conveyor nudge), resolving object push-outs,
; wall/floor/ceiling collisions, and optional view-bounds clamping (when wCameraMode is not CAMERA_FOLLOW).
; Updates hObjVelX/hObjVelY to the actual displacement plus any slope slide nudges.
MovePlayerWithCollision:
	xor a, a
	ldh [hLastCollisionTile], a
	ld [wConveyorNudgeX], a
	ld [wSlopeSlideVelX], a
	ld [wSlopeSlideVelXHi], a
	ld [wSlopeSlideVelY], a
	ld [wSlopeSlideVelYHi], a
	call ApplyConveyorVelocity
	; Wanted position in hSpawnX to hSpawnYFrac, from the X velocity with conveyor and half the Y velocity.
	ldh a, [hObjVelY]
	ld l, a
	ldh a, [hObjVelYHi]
	sra a
	rr l
	ld h, a
	ld d, b
	ld e, c
	ld a, d
	rla
	sbc a, a
	ld b, a
	ldh a, [hObjXFrac]
	add a, e
	ldh [hSpawnXFrac], a
	ldh a, [hObjX]
	adc a, d
	ldh [hSpawnX], a
	ldh a, [hObjXHi]
	adc a, b
	ldh [hSpawnXHi], a
	ld a, h
	rla
	sbc a, a
	ld b, a
	ldh a, [hObjYFrac]
	add a, l
	ldh [hSpawnYFrac], a
	ldh a, [hObjY]
	adc a, h
	ldh [hSpawnY], a
	ldh a, [hObjYHi]
	adc a, b
	ldh [hSpawnYHi], a
	; BC and DE become the push out of an object in the way.
	call CheckPlayerObjectCollision
	jr c, .applyX
	ld bc, $0000 ; constant, zero push-out
	ld d, b
	ld e, c
.applyX:
	push de
	ld a, b
	rla
	sbc a, a
	ld h, a
	ldh a, [hObjX]
	ld e, a
	ldh a, [hObjXHi]
	ld d, a
	ldh a, [hObjXFrac]
	ld l, a
	ldh a, [hSpawnXFrac]
	add a, c
	ldh [hObjXFrac], a
	ld c, a
	ldh a, [hSpawnX]
	adc a, b
	ldh [hObjX], a
	ld b, a
	ldh a, [hSpawnXHi]
	adc a, h
	ldh [hObjXHi], a
	ld h, a
	ld a, c
	sub a, l
	ld a, b
	sbc a, e
	ld a, h
	sbc a, d
	rlca
	jr c, .moveLeft
	call ResolveWallRight
	or a, a
.moveLeft:
	call c, ResolveWallLeft
	ld a, [wCameraMode]
	or a, a
	call nz, CheckObjectInViewX
	jr nc, .applyY
	ld a, c
	ldh [hObjX], a
	ld a, b
	ldh [hObjXHi], a
	xor a, a
	ldh [hObjXFrac], a
.applyY:
	ldh a, [hObjY]
	ld e, a
	ldh a, [hObjYHi]
	ld d, a
	ldh a, [hObjYFrac]
	ld l, a
	pop bc
	ld a, b
	rla
	sbc a, a
	ld h, a
	ldh a, [hSpawnYFrac]
	add a, c
	ldh [hObjYFrac], a
	ld c, a
	ldh a, [hSpawnY]
	adc a, b
	ldh [hObjY], a
	ld b, a
	ldh a, [hSpawnYHi]
	adc a, h
	ldh [hObjYHi], a
	ld h, a
	ld a, c
	sub a, l
	ld a, b
	sbc a, e
	ld a, h
	sbc a, d
	rlca
	jr c, .moveUp
	call ResolveFloor
	or a, a
.moveUp:
	call c, ResolveCeiling
	ld a, [wCameraMode]
	or a, a
	call nz, CheckObjectInViewY
	jr nc, .updateVel
	ld a, c
	ldh [hObjY], a
	ld a, b
	ldh [hObjYHi], a
	xor a, a
	ldh [hObjYFrac], a
.updateVel:
	; New velocity: the X distance covered without the conveyor and twice the Y distance, plus the slide along a slope.
	ld a, [wPlayerXFrac]
	ld l, a
	ld a, [wPlayerX]
	ld h, a
	ld a, [wConveyorNudgeX]
	ld d, a
	ldh a, [hObjXFrac]
	sub a, l
	ld l, a
	ldh a, [hObjX]
	sbc a, h
	sub a, d
	ld h, a
	ld a, [wSlopeSlideVelX]
	add a, l
	ldh [hObjVelX], a
	ld a, [wSlopeSlideVelXHi]
	adc a, h
	ldh [hObjVelXHi], a
	ld a, [wPlayerYFrac]
	ld l, a
	ld a, [wPlayerY]
	ld h, a
	ldh a, [hObjYFrac]
	sub a, l
	ld c, a
	ldh a, [hObjY]
	sbc a, h
	sla c
	rla
	ld l, a
	ld a, [wSlopeSlideVelY]
	add a, c
	ldh [hObjVelY], a
	ld a, [wSlopeSlideVelYHi]
	adc a, l
	ldh [hObjVelYHi], a
	ret

; If the lightsaber (WEAPON_SABER) is equipped, switch back to WEAPON_BLASTER and update HUD.
UnequipLightsaber:
	ld a, [wPlayerWeapon]
	dec a
	ret nz
	ld [wPlayerWeapon], a
	jp UpdateHudWeaponIcon

; Cycle equipped weapon wPlayerWeapon: WEAPON_BLASTER -> WEAPON_SABER -> WEAPON_FORCE -> WEAPON_BLASTER.
; Plays equip/sheathe SFX ($01 saber off, $02 saber on, $0f Force off) and refreshes HUD/anim.
CyclePlayerWeapon:
	ld a, [wPlayerWeapon]
	cp a, WEAPON_SABER
	jr nz, .notSaber
	ld a, $01
	rst RstPlaySound
	ld a, WEAPON_SABER
.notSaber:
	inc a
	cp a, WEAPON_COUNT
	jr nz, .wrapDone
	ld a, $0f
	rst RstPlaySound
	xor a, a
.wrapDone:
	ld [wPlayerWeapon], a
	dec a
	jr nz, .refresh
	ld a, $02
	rst RstPlaySound
.refresh:
	call UpdatePlayerMoveAnim
	jp UpdateHudWeaponIcon

; State PLAYER_FORCE_PUSH: play Force push animation (PlayerForcePushFrames). On completion, return
; to walk (PLAYER_WALK) if bit 7 of hObjState is set, else wait in state PLAYER_FORCE_PUSH_WAIT.
PlayerStateForcePush:
	ld hl, $0080 ; constant, animation speed (8.8 fixed-point)
	ld de, PlayerForcePushFrames
	call AdvanceAnimFrame
	ret c
	ldh a, [hObjState]
	add a, a ; carry = bit 7
	jp c, PlayerEnterCutsceneWalk.enterWalk
	ld a, PLAYER_FORCE_PUSH_WAIT
	ldh [hObjState], a
	ret

; State PLAYER_FORCE_PUSH_WAIT: wait until bit 7 of hObjState is set, then return to walk (PLAYER_WALK).
PlayerStateForcePushWait:
	ldh a, [hObjState]
	add a, a ; carry = bit 7
	ret nc
	jp PlayerEnterCutsceneWalk.enterWalk

; State PLAYER_IDLE: idle no-op.
PlayerStateIdleNoop:
	ret
