; Increment wOnScreenObjectCount if the current object is inside the active view rectangle.
CountOnScreenObject:
	call CheckObjectInViewX
	ret c
	call CheckObjectInViewY
	ret c
	ld hl, wOnScreenObjectCount
	inc [hl]
	ret

; Return object X velocity in BC (hObjVelXHi:hObjVelX). When hObjZ is 0 and the ground tile
; from GetGroundTileType sets hGroundTile in $15..$1c (guess: conveyor belt), nudge B by
; +1 or -1 and set wConveyorNudgeX when (hFrameCounter + 1) matches the mask in bank 01
; at TileScrollerFrameMasks + ((hGroundTile - $15) & 3).
ApplyConveyorVelocity:
	ldh a, [hObjZ]
	or a, a
	jr nz, .plain
	call GetGroundTileType
	ldh a, [hGroundTile]
	sub a, $15
	jr c, .plain
	cp a, $04
	jr nc, .checkLeft
	and a, $03
	add a, LOW(TileScrollerFrameMasks + 4)
	ld l, a
	ld h, HIGH(TileScrollerFrameMasks + 4)
	ld a, l
	sub a, $04
	ld l, a
	ldh a, [hFrameCounter]
	inc a
	and a, [hl]
	jr nz, .plain
	ld a, $01
	ld [wConveyorNudgeX], a
	ldh a, [hObjVelX]
	ld c, a
	ldh a, [hObjVelXHi]
	inc a
	ld b, a
	ret

.checkLeft:
	cp a, $08
	jr nc, .plain
	and a, $03
	add a, LOW(TileScrollerFrameMasks + 4)
	ld l, a
	ld h, HIGH(TileScrollerFrameMasks + 4)
	ld a, l
	sub a, $04
	ld l, a
	ldh a, [hFrameCounter]
	inc a
	and a, [hl]
	jr nz, .plain
	ld a, $ff
	ld [wConveyorNudgeX], a
	ldh a, [hObjVelX]
	ld c, a
	ldh a, [hObjVelXHi]
	dec a
	ld b, a
	ret

.plain:
	ldh a, [hObjVelX]
	ld c, a
	ldh a, [hObjVelXHi]
	ld b, a
	ret

; Compute conveyor-adjusted X velocity and move the object horizontally with collision.
MoveObjectXWithConveyor:
	call ApplyConveyorVelocity

; Add signed 16-bit velocity BC to 24-bit X position hObjXHi:hObjX:hObjXFrac and resolve
; horizontal tile collision.
MoveObjectX:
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
	jp nz, ResolveWallLeft
	jp ResolveWallRight

; Add signed 16-bit Z velocity hObjVelZHi:hObjVelZ to 16-bit Z position hObjZ:hObjZFrac.
; Carry is set on return when bit 7 of hObjZ is set.
UpdateObjectZ:
	ldh a, [hObjVelZ]
	ld c, a
	ldh a, [hObjVelZHi]
	ld b, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjZFrac]
	add a, c
	ldh [hObjZFrac], a
	ldh a, [hObjZ]
	adc a, b
	ldh [hObjZ], a
	add a, a
	ret

; Move the object in X and Y with conveyor velocity, checking push overlap
; against the player (CollidePlayerRadius16 if hObjPushRadius >= 8, else CollidePlayerRadius8) before
; applying wall, ceiling, and floor collision resolution.
MoveObjectWithPlayerPush:
	xor a, a
	ld [hLastCollisionTile], a
	ld [wConveyorNudgeX], a
	call ApplyConveyorVelocity
	ldh a, [hObjVelY]
	ld l, a
	ldh a, [hObjVelYHi]
	sra a
	rr l
	ld h, a
	or a, l
	or a, b
	or a, c
	ret z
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
	ld a, [hObjPushRadius]
	cp a, $08
	jr c, .smallPush
	call CollidePlayerRadius16
	jr .checkPush

.smallPush:
	call CollidePlayerRadius8
.checkPush:
	jr c, .applyPush
	ld bc, $0000
	ld d, b
	ld e, c
.applyPush:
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
	jr c, .movedLeft
	call ResolveWallRight
	cp a, a
.movedLeft:
	call nz, ResolveWallLeft
	pop bc
	ld a, b
	rla
	sbc a, a
	ld h, a
	ldh a, [hSpawnYFrac]
	add a, c
	ldh [hObjYFrac], a
	ldh a, [hSpawnY]
	adc a, b
	ldh [hObjY], a
	ldh a, [hSpawnYHi]
	adc a, h
	ldh [hObjYHi], a
	ldh a, [hObjVelY]
	add a, c
	ldh a, [hObjVelYHi]
	adc a, b
	rla
	jp c, ResolveCeiling
	jp ResolveFloor

; Update Z, then X and Y positions with conveyor velocity and tile collision.
MoveObjectXYZ:
	call UpdateObjectZ

; Update X and Y positions with conveyor velocity and tile collision.
MoveObjectXY:
	xor a, a
	ld [hLastCollisionTile], a
	ld [wConveyorNudgeX], a
	call MoveObjectXWithConveyor
	ldh a, [hObjVelY]
	ld c, a
	ldh a, [hObjVelYHi]
	ld b, a

; Add half of signed 16-bit Y velocity BC to 24-bit Y position hObjYHi:hObjY:hObjYFrac and
; resolve vertical tile collision.
MoveObjectY:
	sra b
	rr c
	ld a, b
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
	bit 7, b
	jp nz, ResolveCeiling
	jp ResolveFloor

; Unreferenced. Add Z velocity hObjVelZHi:hObjVelZ to hObjZ:hObjZFrac, then fall through to
; MoveObjectXYNoCollide.
MoveObjectXYZNoCollide:
	ldh a, [hObjVelZ]
	ld c, a
	ldh a, [hObjVelZHi]
	ld b, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjZFrac]
	add a, c
	ldh [hObjZFrac], a
	ldh a, [hObjZ]
	adc a, b
	ldh [hObjZ], a

; Add X velocity (hObjVelXHi:hObjVelX) and half of Y velocity (hObjVelYHi:hObjVelY) to the object's
; 24-bit position without collision checks.
MoveObjectXYNoCollide:
	ldh a, [hObjVelX]
	ld c, a
	ldh a, [hObjVelXHi]
	ld b, a
	or a, c
	jr z, .moveY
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
.moveY:
	ldh a, [hObjVelY]
	ld c, a
	ldh a, [hObjVelYHi]
	sra a
	rr c
	ld b, a
	or a, c
	jr z, .done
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
.done:
	ret

; Damp both X (hObjVelXHi:hObjVelX) and Y (hObjVelYHi:hObjVelY) velocities by 1/8 toward 0.
ApplyDragBothEighth:
	call ApplyDragYEighth
	ldh a, [hObjVelXHi]
	ld b, a
	ldh a, [hObjVelX]
	ld c, a
	call ApplyDragEighth
	ld a, c
	ldh [hObjVelX], a
	ld a, b
	ldh [hObjVelXHi], a
	ret

; Damp Y velocity (hObjVelYHi:hObjVelY) by 1/8 toward 0.
ApplyDragYEighth:
	ldh a, [hObjVelYHi]
	ld b, a
	ldh a, [hObjVelY]
	ld c, a
	call ApplyDragEighth
	ld a, c
	ldh [hObjVelY], a
	ld a, b
	ldh [hObjVelYHi], a
	ret

; Damp both X (hObjVelXHi:hObjVelX) and Y (hObjVelYHi:hObjVelY) velocities by 1/4 toward 0.
ApplyDragBothQuarter:
	call ApplyDragYQuarter
	ldh a, [hObjVelXHi]
	ld b, a
	ldh a, [hObjVelX]
	ld c, a
	ld d, b
	call ApplyDragQuarter
	ld a, c
	ldh [hObjVelX], a
	ld a, b
	ldh [hObjVelXHi], a
	ret

; Damp Y velocity (hObjVelYHi:hObjVelY) by 1/4 toward 0.
ApplyDragYQuarter:
	ldh a, [hObjVelYHi]
	ld b, a
	ldh a, [hObjVelY]
	ld c, a
	ld d, b
	call ApplyDragQuarter
	ld a, c
	ldh [hObjVelY], a
	ld a, b
	ldh [hObjVelYHi], a
	ret

; Damp signed 16-bit velocity BC by 1/4 toward 0; results from -16 to 15 become 0.
ApplyDragQuarter:
	ld d, b
	jr ApplyDragEighth.shift2

; Unreferenced. Damp both X (hObjVelXHi:hObjVelX) and Y (hObjVelYHi:hObjVelY) velocities by 1/2 toward 0.
ApplyDragBothHalf:
	call ApplyDragYHalf
	ldh a, [hObjVelXHi]
	ld b, a
	ldh a, [hObjVelX]
	ld c, a
	ld d, b
	call ApplyDragHalf
	ld a, c
	ldh [hObjVelX], a
	ld a, b
	ldh [hObjVelXHi], a
	ret

; Unreferenced. Damp Y velocity (hObjVelYHi:hObjVelY) by 1/2 toward 0.
ApplyDragYHalf:
	ldh a, [hObjVelYHi]
	ld b, a
	ldh a, [hObjVelY]
	ld c, a
	ld d, b
	call ApplyDragHalf
	ld a, c
	ldh [hObjVelY], a
	ld a, b
	ldh [hObjVelYHi], a
	ret

; Unreferenced. Damp signed 16-bit velocity BC by 1/2 toward 0; results from -16 to 15 become 0.
ApplyDragHalf:
	ld d, b
	jr ApplyDragEighth.shift1

; Damp signed 16-bit velocity BC by 1/8 toward 0; results from -16 to 15 become 0.
; Expects A = C on entry (all callers load hObjVelX/hObjVelY into A then C).
ApplyDragEighth:
	ld d, b
	sra d
	rra
.shift2:
	sra d
	rra
.shift1:
	sra d
	rra
	ld e, a
	bit 7, b
	jr nz, .neg
	inc de
.neg:
	ld a, c
	sub a, e
	ld c, a
	ld a, b
	sbc a, d
	ld b, a
	jr nz, .checkNeg
	ld a, c
	cp a, $10
	ret nc
	ld bc, $0000
	ret

.checkNeg:
	inc a
	ret nz
	ld a, c
	cp a, $f0
	ret c
	ld bc, $0000
	ret

; Compute approximate speed sqrt(vx^2 + vy^2) of (hObjVelXHi:hObjVelX, hObjVelYHi:hObjVelY) in A,
; in 1/16 pixel per frame.
GetObjectSpeed:
	ldh a, [hObjVelX]
	ld c, a
	ldh a, [hObjVelXHi]
	ld b, a
	call MultiplyMagnitudeByOddMagnitude
	ld l, h
	ld h, a
	push hl
	ldh a, [hObjVelY]
	ld c, a
	ldh a, [hObjVelYHi]
	ld b, a
	call MultiplyMagnitudeByOddMagnitude
	pop de
	ld l, h
	ld h, a
	add hl, de
	ld b, h
	ld c, l
	jp SquareRootHl

; Compute 5-bit facing angle (0..31) from velocity (hObjVelXHi:hObjVelX, hObjVelYHi:hObjVelY) and store in hObjAngle.
UpdateObjectAngle:
	ldh a, [hObjVelX]
	ld l, a
	ldh a, [hObjVelXHi]
	ld h, a
	ldh a, [hObjVelY]
	ld e, a
	ldh a, [hObjVelYHi]
	ld d, a
	call DirectionFromSignedVector
	ld [hObjAngle], a
	ret
