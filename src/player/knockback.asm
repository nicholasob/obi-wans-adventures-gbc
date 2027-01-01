; Knock the player back along the attacker's facing angle (hObjAngle) and queue
; 2 damage if the player is not invulnerable. Ignored if wPlayerState >= PLAYER_KNOCKBACK_START.
KnockbackPlayer:
	ld a, [wPlayerState]
	cp a, PLAYER_KNOCKBACK_START
	ret nc
	push bc
	push hl
	ld a, [wPlayerInvulnTimer]
	or a, a
	call z, QueuePlayerDamage2
	ld a, PLAYER_KNOCKBACK_START
	ld [wPlayerState], a
	ld a, $0f
	ld [wKnockbackTimer], a
	; Look up sin/cos in SineTable and scale by 1/8.
	ldh a, [hObjAngle]
	add a, LOW(SineTable)
	ld l, a
	ld h, HIGH(SineTable)
	jr nc, .gotSinPtr
	inc h
.gotSinPtr:
	ld b, [hl]
	xor a, a
	sra b
	rra
	sra b
	rra
	sra b
	rra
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
	sra b
	rra
	sra b
	rra
	sra b
	rra
	ld [wPlayerVelY], a
	ld a, b
	ld [wPlayerVelYHi], a
	pop hl
	pop bc
	ret
