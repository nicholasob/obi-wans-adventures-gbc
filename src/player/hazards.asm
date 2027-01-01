DEF PlayerSinkSprites EQUS "SpriteAnimList06 + 8 * 3"

; State PLAYER_SHORT_FAILURE_START: enter state PLAYER_SHORT_FAILURE. Unreferenced as far as known: no code stores it in wPlayerState or hObjState.
StartPlayerShortFailure:
	ld a, PLAYER_SHORT_FAILURE
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [PlayerStillFrame]
	ldh [hObjFrame], a
	ret

; State PLAYER_SHORT_FAILURE: lose a life and select game state GAME_FALL_DEATH while AdvanceAnimFrame returns carry.
UpdatePlayerShortFailure:
	ld hl, $0080
	ld de, PlayerStillFrame
	call AdvanceAnimFrame
	ret nc
	ld a, GAME_FALL_DEATH
	ld [wGameState], a
	call LosePlayerLife
	jp StartPlayerRespawnFade

; Enter state PLAYER_DROWN_START at the next update. The player stands in water.
QueuePlayerDrown:
	ld a, PLAYER_DROWN_START
	ldh [hObjState], a
	ret

; State PLAYER_DROWN_START: put the weapon away, stop and begin to drown.
StartPlayerDrown:
	ld a, PLAYER_DROWN
	ldh [hObjState], a
	ld a, [wPlayerWeapon]
	ld [wSavedWeapon], a
	xor a, a
	ld [wPlayerWeapon], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ld a, LOW(PlayerSinkSprites)
	ldh [hObjAnim], a
	ld a, HIGH(PlayerSinkSprites)
	ldh [hObjAnimHi], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [PlayerDrownFrames]
	ldh [hObjFrame], a
	ret

; State PLAYER_DROWN: lose health at selected frames. Climb out on reaching ground, lose a life at the end of the frames.
UpdatePlayerDrown:
	ld hl, $0080
	ld de, PlayerDrownFrames
	call AdvanceAnimFrame
	jr nc, .finishSequence
	ldh a, [hObjAnimPos]
	cp a, $0a
	ret nc
	dec a
	and a, $07
	jr nz, .checkGround
	ld a, [wPlayerHealth]
	or a, a
	ret z
	dec a
	ld [wPlayerHealth], a
	call UpdateHudHealthBar
.checkGround:
	call ApplyDragBothEighth
	call MovePlayerWithCollision
	ldh a, [hGroundTile]
	or a, a
	jp nz, ApplyDpadAccelSmall
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [PlayerClimbOutFrames]
	ldh [hObjFrame], a
	call UpdateObjectAngle
	ld b, $14
	ldh a, [hObjAngle]
	rra
	rra
	inc a
	rra
	and a, $03
	call GetDirectionAnimPtr
	ldh [hObjAnim], a
	ld a, h
	ldh [hObjAnimHi], a
	ld a, PLAYER_CLIMB_OUT
	ldh [hObjState], a
	ret

.finishSequence:
	dec hl
	ld a, [hl]
	ldh [hObjFrame], a
	ld a, GAME_RESPAWN
	ld [wGameState], a
	call LosePlayerLife
	jp StartPlayerRespawnFade

; State PLAYER_CLIMB_OUT: climb out of the water, keeping height nine while in the air, then take the saved weapon again.
UpdatePlayerClimbOut:
	ldh a, [hObjZ]
	or a, a
	jr z, .advanceRecovery
	ld a, $09
	ldh [hObjZ], a
.advanceRecovery:
	ld hl, $00c0
	ld de, PlayerClimbOutFrames
	call AdvanceAnimFrame
	ret c
	ld a, [wSavedWeapon]
	ld [wPlayerWeapon], a
	jp PlayerEnterCutsceneWalk.enterWalk

; State PLAYER_FLOOR_FALL_START: put the weapon away and fall through a collapsed floor.
StartPlayerFloorFall:
	ld a, PLAYER_FLOOR_FALL
	ldh [hObjState], a
	xor a, a
	ld [wPlayerWeapon], a
	ld a, LOW(PlayerSinkSprites)
	ldh [hObjAnim], a
	ld a, HIGH(PlayerSinkSprites)
	ldh [hObjAnimHi], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [PlayerFloorFallFrames]
	ldh [hObjFrame], a
	ret

; State PLAYER_FLOOR_FALL: play the fall, keep its final frame, lose a life and select game state GAME_FALL_DEATH.
UpdatePlayerFloorFall:
	ld hl, $0080
	ld de, PlayerFloorFallFrames
	call AdvanceAnimFrame
	ret c
	dec hl
	ld a, [hl]
	ldh [hObjFrame], a
	ld a, GAME_FALL_DEATH
	ld [wGameState], a
	call LosePlayerLife
	jp StartPlayerRespawnFade
