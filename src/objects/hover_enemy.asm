; 32-direction signed 8.8 velocity vector table (dx, dy pairs; magnitude $00c0).
; Indexed by 5-bit angle (0..31) by the hover enemy.
VelocityTable32:
	dw $0000, $00c0 ; constant, angle  0 (dx, dy)
	dw $0025, $00bc ; constant, angle  1 (dx, dy)
	dw $0049, $00b1 ; constant, angle  2 (dx, dy)
	dw $006a, $009f ; constant, angle  3 (dx, dy)
	dw $0087, $0087 ; constant, angle  4 (dx, dy)
	dw $009f, $006a ; constant, angle  5 (dx, dy)
	dw $00b1, $0049 ; constant, angle  6 (dx, dy)
	dw $00bc, $0025 ; constant, angle  7 (dx, dy)
	dw $00c0, $0000 ; constant, angle  8 (dx, dy)
	dw $00bc, $ffdb ; constant, angle  9 (dx, dy)
	dw $00b1, $ffb7 ; constant, angle 10 (dx, dy)
	dw $009f, $ff96 ; constant, angle 11 (dx, dy)
	dw $0087, $ff79 ; constant, angle 12 (dx, dy)
	dw $006a, $ff61 ; constant, angle 13 (dx, dy)
	dw $0049, $ff4f ; constant, angle 14 (dx, dy)
	dw $0025, $ff44 ; constant, angle 15 (dx, dy)
	dw $0000, $ff40 ; constant, angle 16 (dx, dy)
	dw $ffdb, $ff44 ; constant, angle 17 (dx, dy)
	dw $ffb7, $ff4f ; constant, angle 18 (dx, dy)
	dw $ff96, $ff61 ; constant, angle 19 (dx, dy)
	dw $ff79, $ff79 ; constant, angle 20 (dx, dy)
	dw $ff61, $ff96 ; constant, angle 21 (dx, dy)
	dw $ff4f, $ffb7 ; constant, angle 22 (dx, dy)
	dw $ff44, $ffdb ; constant, angle 23 (dx, dy)
	dw $ff40, $0000 ; constant, angle 24 (dx, dy)
	dw $ff44, $0025 ; constant, angle 25 (dx, dy)
	dw $ff4f, $0049 ; constant, angle 26 (dx, dy)
	dw $ff61, $006a ; constant, angle 27 (dx, dy)
	dw $ff79, $0087 ; constant, angle 28 (dx, dy)
	dw $ff96, $009f ; constant, angle 29 (dx, dy)
	dw $ffb7, $00b1 ; constant, angle 30 (dx, dy)
	dw $ffdb, $00bc ; constant, angle 31 (dx, dy)

; Spawn a hovering enemy object (TYPE_HOVER_ENEMY, UpdateHoverEnemy) at the current
; object's position (hObjX..hObjYHi) and register HoverEnemyPalette in wHoverEnemyPalette.
SpawnHoverEnemy:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_HOVER_ENEMY
	inc l
	ld [hl], HOVER_ENEMY_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	ld hl, HoverEnemyPalette
	ld de, wHoverEnemyPalette
	jp AllocSpritePalette

; Three colors for HoverEnemy, a pink winged creature, each red, blue, green.
HoverEnemyPalette:
	db $10, $08, $04
	db $1f, $14, $0e
	db $1f, $18, $0c

; State jump table for UpdateHoverEnemy, indexed by even hObjState ($00..$0e).
HoverEnemyStates:
	dw HoverEnemyInit
	dw HoverEnemyIdle
	dw HoverEnemyChase
	dw HoverEnemyDescend
	dw HoverEnemyAttack
	dw HoverEnemyCruise
	dw HoverEnemyStunned
	dw HoverEnemyDie
	ASSERT @ - HoverEnemyStates == HOVER_ENEMY_DIE + 2

; Animation frame sequence for HoverEnemy (frames 0..8, $ff loops).
HoverEnemyFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $ff

; Update hovering enemy object DE (TYPE_HOVER_ENEMY). Copies 24 bytes into HRAM,
; dispatches HoverEnemyStates[hObjState], queues its sprite (plus a shadow sprite
; at z=0 when airborne), and writes the fields back.
UpdateHoverEnemy:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjVar2
	load_fields hObjVar3, hObjVar1, hHoverPhaseTicks
	call UpdatePlayerTarget
	ld hl, .afterState
	push hl
	ldh a, [hObjState]
	add a, LOW(HoverEnemyStates)
	ld l, a
	ld h, HIGH(HoverEnemyStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.afterState:
	ld b, 28 * 2 ; constant, SpriteAnimTable offset for list 28
	call SetDirectionAnim8
	ld a, [wHoverEnemyPalette]
	call QueueCurrentFrameWithAttributes
	ldh a, [hObjZ]
	or a, a
	jr z, .writeBack
	xor a, a
	ldh [hObjZ], a
	ldh [hObjFrame], a
	ld b, 29 * 2 ; constant, SpriteAnimTable offset for list 29 (shadow)
	call SetDirectionAnim8
	ld a, $0d
	call QueueCurrentFrameWithAttributes
.writeBack:
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjVar2
	save_fields hObjVar3, hObjVar1, hHoverPhaseTicks
	ret

; State HOVER_ENEMY_INIT: initialize HoverEnemy velocities, height, timer, and health (hObjVar3 = 2),
; then switch to idle state (HOVER_ENEMY_IDLE).
HoverEnemyInit:
	xor a, a
	ldh [hObjVar2], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjAngle], a
	ldh [hObjVar1], a
	ld a, $02
	ldh [hObjVar3], a
.enterIdle:
	ld a, HOVER_ENEMY_IDLE
	ldh [hObjState], a

; State HOVER_ENEMY_IDLE: wait until hit or player comes within distance $40, then start chase.
HoverEnemyIdle:
	call HoverEnemyCheckHit
	ld b, $5a
	call HoverEnemyCheckRange
	ret nc
.enterChase:
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [HoverEnemyFrames]
	ldh [hObjFrame], a
	ld a, HOVER_ENEMY_CHASE
	ldh [hObjState], a
	ldh a, [hObjAngle]
	ldh [hObjVar2], a
	xor a, a
	ldh [hHoverPhaseTicks], a

; State HOVER_ENEMY_CHASE: orbit/chase player at angle (hPlayerAngle + $17) & $1f, rising up to
; z = $14 (hObjVar1 = $28). After 5 ticks with the heading equal to the saved hObjVar2, switch to HOVER_ENEMY_ATTACK;
; when out of range, switch to HOVER_ENEMY_DESCEND.
HoverEnemyChase:
	call ApplyDragBothQuarter
	ld b, $c8
	call HoverEnemyCheckRange
	jr nc, .enterDescend
	ldh a, [hPlayerDist]
	cp a, $80
	jr nc, .moveAndAnimate
	ldh a, [hPlayerAngle]
	add a, $17
	and a, $1f
	ldh [hObjAngle], a
	ld b, a
	ldh a, [hObjVar2]
	cp a, b
	jr nz, .accelerate
	ldh a, [hHoverPhaseTicks]
	inc a
	ldh [hHoverPhaseTicks], a
	cp a, $05
	jr z, HoverEnemyDescend.enterAttack
.accelerate:
	ld a, b
	ld bc, VelocityTable32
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
.moveAndAnimate:
	call MoveObjectXY
	ld hl, $00ff ; constant, 8.8 animation speed
	ld de, HoverEnemyFrames
	call AdvanceAnimFrame
	jr nc, .skipSfx
	call Random
	and a, $03
	jr nz, .skipSfx
	ld a, $23
	rst RstPlaySound
.skipSfx:
	ldh a, [hObjVar1]
	cp a, $28
	jr nc, .updateZ
	inc a
	ldh [hObjVar1], a
.updateZ:
	ldh a, [hObjVar1]
	srl a
	ldh [hObjZ], a
	call HoverEnemyCheckHit
	ret

.enterDescend:
	ld a, HOVER_ENEMY_DESCEND
	ldh [hObjState], a

; State HOVER_ENEMY_DESCEND: descend until hObjVar1 reaches 0, then return to idle state (HOVER_ENEMY_IDLE).
HoverEnemyDescend:
	ldh a, [hObjVar1]
	dec a
	ldh [hObjVar1], a
	srl a
	ldh [hObjZ], a
	call MoveObjectXY
	ld hl, $00ff ; constant, 8.8 animation speed
	ld de, HoverEnemyFrames
	call AdvanceAnimFrame
	call HoverEnemyCheckHit
	ldh a, [hObjVar1]
	or a, a
	ret nz
	jp HoverEnemyInit.enterIdle

.enterAttack:
	ld a, HOVER_ENEMY_ATTACK
	ldh [hObjState], a
	ldh a, [hPlayerAngle]
	add a, $10
	and a, $1f
	ldh [hObjVar2], a
	xor a, a
	ldh [hHoverPhaseTicks], a

; State HOVER_ENEMY_ATTACK: fly at the player. Within distance $0a count ticks, damage by contact in
; ticks 8 to 15 via QueuePlayerDamage1 and return to HOVER_ENEMY_CHASE at tick $10.
HoverEnemyAttack:
	call ApplyDragBothQuarter
	ldh a, [hPlayerDist]
	cp a, $80
	jr nc, HoverEnemyChase.moveAndAnimate
	cp a, $0a
	jr nc, .steerToPlayer
	ldh a, [hHoverPhaseTicks]
	inc a
	ldh [hHoverPhaseTicks], a
	cp a, $10
	jp z, HoverEnemyIdle.enterChase
	and a, $08
	jr z, .steerToPlayer
	ld a, [wPlayerState]
	cp a, PLAYER_HURT_START
	jr nc, .steerToPlayer
	call QueuePlayerDamage1
.steerToPlayer:
	ldh a, [hPlayerAngle]
	add a, $10
	and a, $1f
	ldh [hObjAngle], a
	ld bc, VelocityTable32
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
	call MoveObjectXY
	ld hl, $00ff ; constant, 8.8 animation speed
	ld de, HoverEnemyFrames
	call AdvanceAnimFrame
	ld a, $14
	ldh [hObjZ], a
	call HoverEnemyCheckHit
	ret

; Unreferenced fall-through stub setting state HOVER_ENEMY_CRUISE.
.enterCruise:
	ld a, HOVER_ENEMY_CRUISE
	ldh [hObjState], a

; State HOVER_ENEMY_CRUISE: fly along saved angle hObjVar2 while player distance < $40, else descend.
HoverEnemyCruise:
	call ApplyDragBothQuarter
	ldh a, [hPlayerDist]
	cp a, $40
	jp nc, HoverEnemyChase.enterDescend
	ldh a, [hObjVar2]
	ld bc, VelocityTable32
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
	call MoveObjectXY
	ld hl, $00ff ; constant, 8.8 animation speed
	ld de, HoverEnemyFrames
	call AdvanceAnimFrame
	ld a, $14
	ldh [hObjZ], a
	ret

; Apply a hit to HoverEnemy: enter stunned state (HOVER_ENEMY_STUNNED), switch to sprite anim
; list 30, spawn impact spark via SpawnHitSparkOffset, decrement health hObjVar3, and enter die
; state (HOVER_ENEMY_DIE) when it reaches 0.
HoverEnemyTakeHit:
	ld a, HOVER_ENEMY_STUNNED
	ldh [hObjState], a
	ld b, 30 * 2 ; constant, SpriteAnimTable offset for list 30
	call SetDirectionAnim8
	xor a, a
	ldh [hObjFrame], a
	ld b, $0a
	call SpawnHitSparkOffset
	ldh a, [hObjVar3]
	sub a, $01
	jr nc, .storeHp
	xor a, a
.storeHp:
	ldh [hObjVar3], a
	jr z, HoverEnemyStunned.enterDie
	ret

; State HOVER_ENEMY_STUNNED: spin and descend by 2 sub-height units per frame until grounded,
; then return to idle state (HOVER_ENEMY_IDLE).
HoverEnemyStunned:
	call ApplyDragBothEighth
	ldh a, [hObjAngle]
	add a, $01
	and a, $1f
	ldh [hObjAngle], a
	call MoveObjectXY
	ld hl, $00ff ; constant, 8.8 animation speed
	ld de, HoverEnemyFrames
	call AdvanceAnimFrame
	ldh a, [hObjVar1]
	dec a
	dec a
	ldh [hObjVar1], a
	ldh a, [hObjVar1]
	srl a
	ldh [hObjZ], a
	or a, a
	ret nz
	jp HoverEnemyInit.enterIdle

.enterDie:
	ld a, HOVER_ENEMY_DIE
	ldh [hObjState], a
	ret

; State HOVER_ENEMY_DIE: free HoverEnemy and record that it stays dead via RecordMapObjectRemoval.
HoverEnemyDie:
	xor a, a
	ldh [hObjList], a
	jp RecordMapObjectRemoval

; Set carry if hPlayerDist < $40 (register B passed by callers is unused).
HoverEnemyCheckRange:
	ldh a, [hPlayerDist]
	cp a, $40
	ret

; Check player lightsaber (CheckPlayerAttackHit) and projectile (CheckBoltListHit) hits on
; HoverEnemy. Calls HoverEnemyTakeHit and returns carry clear on a hit, carry set if unharmed.
HoverEnemyCheckHit:
	ld b, $02
	call CheckPlayerAttackHit
	jr nc, .hit
	ld b, $00
	call CheckBoltListHit
	ccf
	ret c
	dec l
	dec l
	ld [hl], BOLT_REMOVE
.hit:
	call HoverEnemyTakeHit
	or a, a
	ret
