; Apply conveyor-adjusted X velocity and test the leading edge at two Y offsets.
MovePlayerXWithWallChecks:
	call ApplyConveyorVelocity
	or a, c
	ret z
	ld a, b
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjXFrac]
	add a, c
	ldh [hObjXFrac], a
	ldh a, [hObjX]
	adc a, b
	ldh [hObjX], a
	ldh a, [hObjXHi]
	adc a, d
	ldh [hObjXHi], a
	bit 7, d
	jr nz, .checkLeftEdge
	ldh a, [hObjX]
	add a, $08
	ldh [hObjX], a
	ldh a, [hObjXHi]
	adc a, $00
	ldh [hObjXHi], a
	ldh a, [hObjY]
	sub a, $06
	ldh [hObjY], a
	ldh a, [hObjYHi]
	sbc a, $00
	ldh [hObjYHi], a
	call ResolveWallRight
	ldh a, [hObjY]
	add a, $0c
	ldh [hObjY], a
	ldh a, [hObjYHi]
	adc a, $00
	ldh [hObjYHi], a
	call ResolveWallRight
	ldh a, [hObjY]
	sub a, $06
	ldh [hObjY], a
	ldh a, [hObjYHi]
	sbc a, $00
	ldh [hObjYHi], a
	ldh a, [hObjX]
	sub a, $08
	ldh [hObjX], a
	ldh a, [hObjXHi]
	sbc a, $00
	ldh [hObjXHi], a
	ret

.checkLeftEdge:
	ldh a, [hObjX]
	sub a, $08
	ldh [hObjX], a
	ldh a, [hObjXHi]
	sbc a, $00
	ldh [hObjXHi], a
	ldh a, [hObjY]
	sub a, $06
	ldh [hObjY], a
	ldh a, [hObjYHi]
	sbc a, $00
	ldh [hObjYHi], a
	call ResolveWallLeft
	ldh a, [hObjY]
	add a, $0c
	ldh [hObjY], a
	ldh a, [hObjYHi]
	adc a, $00
	ldh [hObjYHi], a
	call ResolveWallLeft
	ldh a, [hObjY]
	sub a, $06
	ldh [hObjY], a
	ldh a, [hObjYHi]
	sbc a, $00
	ldh [hObjYHi], a
	ldh a, [hObjX]
	add a, $08
	ldh [hObjX], a
	ldh a, [hObjXHi]
	adc a, $00
	ldh [hObjXHi], a
	ret

; Apply half the Y velocity and test the leading edge at two X offsets.
MovePlayerYWithWallChecks:
	ldh a, [hObjVelY]
	ld c, a
	ldh a, [hObjVelYHi]
	sra a
	rr c
	ld b, a
	or a, c
	ret z
	ld a, b
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjYFrac]
	add a, c
	ldh [hObjYFrac], a
	ldh a, [hObjY]
	adc a, b
	ldh [hObjY], a
	ldh a, [hObjYHi]
	adc a, d
	ldh [hObjYHi], a
	bit 7, d
	jr nz, .checkTopEdge
	ldh a, [hObjY]
	add a, $06
	ldh [hObjY], a
	ldh a, [hObjYHi]
	adc a, $00
	ldh [hObjYHi], a
	ldh a, [hObjX]
	sub a, $08
	ldh [hObjX], a
	ldh a, [hObjXHi]
	sbc a, $00
	ldh [hObjXHi], a
	call ResolveFloor
	ldh a, [hObjX]
	add a, $10
	ldh [hObjX], a
	ldh a, [hObjXHi]
	adc a, $00
	ldh [hObjXHi], a
	call ResolveFloor
	ldh a, [hObjX]
	sub a, $08
	ldh [hObjX], a
	ldh a, [hObjXHi]
	sbc a, $00
	ldh [hObjXHi], a
	ldh a, [hObjY]
	sub a, $06
	ldh [hObjY], a
	ldh a, [hObjYHi]
	sbc a, $00
	ldh [hObjYHi], a
	ret

.checkTopEdge:
	ldh a, [hObjY]
	sub a, $06
	ldh [hObjY], a
	ldh a, [hObjYHi]
	sbc a, $00
	ldh [hObjYHi], a
	ldh a, [hObjX]
	sub a, $08
	ldh [hObjX], a
	ldh a, [hObjXHi]
	sbc a, $00
	ldh [hObjXHi], a
	call ResolveCeiling
	ldh a, [hObjX]
	add a, $10
	ldh [hObjX], a
	ldh a, [hObjXHi]
	adc a, $00
	ldh [hObjXHi], a
	call ResolveCeiling
	ldh a, [hObjX]
	sub a, $08
	ldh [hObjX], a
	ldh a, [hObjXHi]
	sbc a, $00
	ldh [hObjXHi], a
	ldh a, [hObjY]
	add a, $06
	ldh [hObjY], a
	ldh a, [hObjYHi]
	adc a, $00
	ldh [hObjYHi], a
	ret

; Move on both axes with wall checks. Clamp to the view while the camera is locked.
MovePlayerWithViewClamp:
	xor a, a
	ldh [hLastCollisionTile], a
	ld [wConveyorNudgeX], a
	call MovePlayerXWithWallChecks
	ld a, [wCameraMode]
	or a, a
	call nz, CheckObjectInViewX
	jr nc, .moveY
	ld a, c
	ldh [hObjX], a
	ld a, b
	ldh [hObjXHi], a
	xor a, a
	ldh [hObjXFrac], a
.moveY:
	call MovePlayerYWithWallChecks
	ld a, [wCameraMode]
	or a, a
	call nz, CheckObjectInViewY
	ret nc
	ld a, c
	ldh [hObjY], a
	ld a, b
	ldh [hObjYHi], a
	xor a, a
	ldh [hObjYFrac], a
	ret

; Decrement the life counter once for the current death and update the HUD.
LosePlayerLife:
	ld a, [wDeathCounted]
	or a, a
	ret nz
	inc a
	ld [wDeathCounted], a
	ld hl, wPlayerLives
	ld a, [hl]
	dec [hl]
	or a, a
	jp nz, UpdateHudLives
	ret
