; Unreferenced. Queue 3 points of damage to the player.
QueuePlayerDamage3:
	ld b, $03
	jr QueuePlayerDamage1.apply

; Queue 2 points of damage to the player.
QueuePlayerDamage2:
	ld b, $02
	jr QueuePlayerDamage1.apply

; Queue 1 point of damage to the player (wPendingDamage) unless already in hitstun
; (wPlayerState >= PLAYER_KNOCKBACK_START), invulnerable (wPlayerInvulnTimer != 0), or leaving the room or dying (wExitFadePending != 0).
QueuePlayerDamage1:
	ld b, $01
.apply:
	ld a, [wPlayerState]
	cp a, PLAYER_KNOCKBACK_START
	ret nc
	ld a, [wExitFadePending]
	or a, a
	ret nz
	cp a, PLAYER_HURT_START ; quirk: compares 0 from wExitFadePending instead of wPlayerState
	jr nc, .addDamage
	ld a, [wPlayerInvulnTimer]
	or a, a
	ret nz
	ld a, [wLevel]
	cp a, LEVEL_VEHICLE
	ld a, PLAYER_HURT_START
	jr nz, .setState
	ld a, PLAYER_VEHICLE_HURT
.setState:
	ld [wPlayerState], a
.addDamage:
	ld a, [wPendingDamage]
	add a, b
	ld [wPendingDamage], a
	ret

; Check if the player's active attack (wAttackActive) hits the current object within
; radius B (hPlayerDist < B + 8) and within a +/-5 angle cone of wPlayerAngle. Keeps the direction
; closest to wPlayerAngle in wAttackHitAngle and its difference in wAttackHitAngleDiff for the swing to turn to. If hit, clears wAttackActive and returns A =
; attack ID with carry clear; otherwise returns carry set.
CheckPlayerAttackHit:
	ld a, [wAttackActive]
	or a, a
	scf
	ret z
	ld a, [hPlayerDist]
	sub a, $08
	jr c, .checkAngle
	cp a, b
	ccf
	ret c
.checkAngle:
	ldh a, [hPlayerAngle]
	ld b, a
	ld a, [wAttackHitAngleDiff]
	ld c, a
	ld a, [wPlayerAngle]
	sub a, b
	jr nc, .absDiff
	cpl
	inc a
.absDiff:
	cp a, c
	jr nc, .checkCone
	ld [wAttackHitAngleDiff], a
	ld a, b
	ld [wAttackHitAngle], a
.checkCone:
	ld a, [wPlayerAngle]
	add a, $05
	sub a, b
	and a, $1f
	cp a, $0b
	ccf
	ret c
	ld a, [wAttackActive]
	ld c, a
	xor a, a
	ld [wAttackActive], a
	ld a, c
	ret

; If the current object is on-screen and closer than wAimTargetDist (and < $c8), record
; it as the player's closest aim target (wAimTargetDist = dist, wAimTargetAngle = angle,
; wAimTargetObj:wAimTargetObjHi = object pointer HL).
UpdateAimTarget:
	ld a, [hPlayerDist]
	cp a, $c8
	ret nc
	ld c, a
	call IsObjOnScreen
	ret nc
	ld a, [wAimTargetDist]
	cp a, c
	ret c
	ld a, c
	ld [wAimTargetDist], a
	ldh a, [hPlayerAngle]
	ld [wAimTargetAngle], a
	ld a, l
	ld [wAimTargetObj], a
	ld a, h
	ld [wAimTargetObjHi], a
	ret

; Return carry set if the current object (hObjX:hObjXHi, hObjY:hObjYHi) lies within the
; 160x128 visible camera viewport starting at (hCameraX:hCameraXHi, hCameraY:hCameraYHi).
IsObjOnScreen:
	ldh a, [hCameraX]
	ld e, a
	ldh a, [hCameraXHi]
	ld d, a
	ldh a, [hObjX]
	sub a, e
	ld b, a
	ldh a, [hObjXHi]
	sbc a, d
	or a, a
	ret nz
	ld a, b
	cp a, $a0
	ret nc
	ldh a, [hCameraY]
	ld e, a
	ldh a, [hCameraYHi]
	ld d, a
	ldh a, [hObjY]
	sub a, e
	ld b, a
	ldh a, [hObjYHi]
	sbc a, d
	or a, a
	ret nz
	ld a, b
	cp a, $80
	ret

; Compute distance/vector/angle from the player (wPlayerX) to the current object
; (DE = object pointer), saving hPlayerDx to hPlayerAngle and hPlayerDist. If within range $80, updates
; closest-enemy tracking (wClosestObjDist/wClosestObjAngle when wAttackActive != 0) and auto-aim/deflect
; target (wBlasterAimDist/wBlasterAimObj:wBlasterAimObjHi) using the angle-tolerance table BlasterAimTolerance.
UpdatePlayerTarget:
	push de
	ld b, $80
	call CheckPlayerInRange
	ld [hPlayerDist], a
	jr c, .done
	ld a, l
	ldh [hPlayerDx], a
	ld a, h
	ldh [hPlayerDxHi], a
	ld a, e
	ldh [hPlayerDy], a
	ld a, d
	ldh [hPlayerDyHi], a
	ld a, b
	ldh [hPlayerQuad], a
	push bc
	call DirectionFromQuadrantVector
	ldh [hPlayerAngle], a
	pop bc
	ld b, a
	ld a, [wAttackActive]
	or a, a
	jr z, .checkDeflect
	ld a, [wClosestObjDist]
	cp a, c
	jr c, .checkDeflect
	ld a, c
	cp a, $06
	jr c, .checkDeflect
	ld [wClosestObjDist], a
	ld a, b
	ld [wClosestObjAngle], a
.checkDeflect:
	ld a, [wBlasterAimDist]
	cp a, c
	jr c, .done
	ldh a, [hRomBank]
	push af
	ld a, BANK(UpdatePlayer)
	set_rom_bank
	ld a, c
	add a, LOW(BlasterAimTolerance)
	ld l, a
	ld h, HIGH(BlasterAimTolerance)
	ld a, [hl]
	ld e, a
	add a, a
	inc a
	ld d, a
	pop af
	set_rom_bank
	ld a, [wPlayerAngle]
	sub a, b
	add a, e
	cp a, d
	jr nc, .done
	ld a, c
	ld [wBlasterAimDist], a
	pop de
	ld a, e
	ld [wBlasterAimObj], a
	ld a, d
	ld [wBlasterAimObjHi], a
	ret

.done:
	pop de
	ret
