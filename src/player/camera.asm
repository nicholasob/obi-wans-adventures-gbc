; Follow the player's position in CAMERA_FOLLOW and CAMERA_RETURN. In CAMERA_LOCKING ease toward the fixed target and switch to CAMERA_LOCKED on arrival.
UpdatePlayerCamera:
	ld a, [wCameraMode]
	cp a, CAMERA_LOCKING
	jr nc, .checkFixedTarget
	or a, a
	jr z, .followPlayer
	; CAMERA_RETURN: move the follow window back by a quarter of the rest, rounded down, until nothing changes.
	ld a, [wCameraFollowWidth]
	ld b, a
	ld a, $10
	sub a, b
	rra
	sra a
	ld c, a
	add a, b
	ld [wCameraFollowWidth], a
	ld a, [wCameraFollowHeight]
	ld b, a
	ld a, $18
	sub a, b
	rra
	sra a
	ld d, a
	add a, b
	ld [wCameraFollowHeight], a
	ld a, c
	or a, d
	ld c, a
	ld a, [wCameraFollowLeft]
	ld b, a
	ld a, $48
	sub a, b
	rra
	sra a
	ld d, a
	add a, b
	ld [wCameraFollowLeft], a
	ld a, c
	or a, d
	ld c, a
	ld a, [wCameraFollowTop]
	ld b, a
	ld a, $48
	sub a, b
	rra
	sra a
	ld d, a
	add a, b
	ld [wCameraFollowTop], a
	ld a, c
	or a, d
	jr nz, .followPlayer
	ld [wCameraMode], a
.followPlayer:
	ld b, $00
	ldh a, [hObjXFrac]
	adc a, a
	ldh a, [hObjX]
	adc a, b
	ld [wCameraTargetX], a
	ldh a, [hObjXHi]
	adc a, b
	ld [wCameraTargetXHi], a
	ldh a, [hObjYFrac]
	add a, a
	ldh a, [hObjY]
	adc a, b
	ld [wCameraTargetY], a
	ldh a, [hObjYHi]
	adc a, b
	ld [wCameraTargetYHi], a
	call TrackCameraWithinRoom
	jp .done

.checkFixedTarget:
	cp a, CAMERA_LOCKED
	jp nc, .done
	; CAMERA_LOCKING: move a quarter of the distance, all of it for the last pixels, at most 4 across and 8 down or up.
	ld a, [wCameraTargetX]
	ld l, a
	ld a, [wCameraTargetXHi]
	ld h, a
	ldh a, [hCameraXFrac]
	ld b, a
	ld c, a
	ldh a, [hCameraX]
	ld e, a
	sub a, l
	ld l, a
	ldh a, [hCameraXHi]
	ld d, a
	sbc a, h
	ld h, a
	jr nz, .checkNearNegativeX
	ld a, l
	cp a, $04
	jr nc, .scaleX
	jr .clampX

.checkNearNegativeX:
	inc a
	jr nz, .scaleX
	ld a, l
	add a, $04
	jr c, .clampX
.scaleX:
	sra h
	rr l
	rr c
	sra h
	rr l
	rr c
.clampX:
	ld a, h
	bit 7, h
	jr nz, .checkNegativeX
	or a, a
	jr nz, .capPositiveX
	ld a, l
	cp a, $04
	jr c, .applyX
.capPositiveX:
	ld hl, $0004
	ld c, $00
	jr .applyX

.checkNegativeX:
	inc a
	jr nz, .capNegativeX
	ld a, l
	add a, $04
	jr c, .applyX
.capNegativeX:
	ld hl, -4 ; constant, negative X camera step cap
	ld c, $00
.applyX:
	ld a, b
	sub a, c
	ldh [hCameraXFrac], a
	ld a, e
	sbc a, l
	ldh [hCameraX], a
	ld a, d
	sbc a, h
	ldh [hCameraXHi], a
	ld a, h
	or a, l
	or a, c
	push af
	ld a, [wCameraTargetY]
	ld l, a
	ld a, [wCameraTargetYHi]
	ld h, a
	ldh a, [hCameraYFrac]
	ld b, a
	ld c, a
	ldh a, [hCameraY]
	ld e, a
	sub a, l
	ld l, a
	ldh a, [hCameraYHi]
	ld d, a
	sbc a, h
	ld h, a
	jr nz, .checkNearNegativeY
	ld a, l
	cp a, $04
	jr nc, .scaleY
	jr .clampY

.checkNearNegativeY:
	inc a
	jr nz, .scaleY
	ld a, l
	add a, $04
	jr c, .clampY
.scaleY:
	sra h
	rr l
	rr c
	sra h
	rr l
	rr c
.clampY:
	ld a, h
	bit 7, h
	jr nz, .checkNegativeY
	or a, a
	jr nz, .capPositiveY
	ld a, l
	cp a, $08
	jr c, .applyY
.capPositiveY:
	ld hl, $0008
	ld c, $00
	jr .applyY

.checkNegativeY:
	inc a
	jr nz, .capNegativeY
	ld a, l
	add a, $08
	jr c, .applyY
.capNegativeY:
	ld hl, -8 ; constant, negative Y camera step cap
	ld c, $00
.applyY:
	ld a, b
	sub a, c
	ldh [hCameraYFrac], a
	ld a, e
	sbc a, l
	ldh [hCameraY], a
	ld a, d
	sbc a, h
	ldh [hCameraYHi], a
	pop af
	or a, h
	or a, l
	or a, c
	push af
	call UpdateMapScroll
	pop af
	jp nz, .done
	; Arrived, nothing moved in this frame.
	call DrawScreenBorderFrame
	ld a, CAMERA_LOCKED
	ld [wCameraMode], a
.done:
	ret

; Store the cell of arena marker C, cell types $95 to $98, unless one is known. Clear its map entry except for bit eight.
RegisterArenaCell:
	ld a, c
	sub a, $53
	add a, a
	add a, LOW(wArenaCells)
	ld l, a
	ld h, HIGH(wArenaCells)
	ld a, [hl]
	inc a
	ret nz
	ldh a, [hSpawnCellX]
	ld d, a
	ld [hl+], a
	ldh a, [hSpawnCellY]
	ld [hl+], a
	ld l, a
	ld h, d
	ld e, h
	rl l
	ld h, HIGH(wMapRowPointers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld d, $00
	add hl, de
	add hl, de
	inc l
	ld a, [hl]
	and a, $01
	ld [hl], a
	ret
