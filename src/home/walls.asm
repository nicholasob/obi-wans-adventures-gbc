; Test the object's sub-tile position against a diagonal tile edge selected by
; slope bits B (bit 0 = X flip, bit 1 = Y flip). Returns carry set if inside
; the solid half and the clamped horizontal sub-tile position in D:E.
ClipHorizontalSlope:
	ldh a, [hObjYFrac]
	ld e, a
	ldh a, [hObjY]
	bit 1, b
	jr nz, .noYFlip
	ld d, a
	ld a, e
	cpl
	ld e, a
	ld a, d
	cpl
.noYFlip:
	and a, $07
	sla e
	rla
	bit 0, b
	jr z, .noXFlip
	cpl
	add a, $10
	ld d, a
	ld a, e
	cpl
	ld e, a
	ldh a, [hObjX]
	and a, $0f
	ld c, a
	ldh a, [hObjXFrac]
	and a, $fe
	sub a, e
	ld l, a
	ld a, c
	sbc a, d
	ld h, a
	add a, a
	ccf
	ret

.noXFlip:
	ld d, a
	ldh a, [hObjX]
	and a, $0f
	ld c, a
	ldh a, [hObjXFrac]
	and a, $fe
	sub a, e
	ld l, a
	ld a, c
	sbc a, d
	ld h, a
	rla
	ret

; Same diagonal tile-edge test as ClipHorizontalSlope along the vertical axis
; (hObjY & $07 : hObjYFrac). Returns carry set if inside the solid half and snap Y in D:E.
ClipVerticalSlope:
	ldh a, [hObjXFrac]
	and a, $fe
	ld e, a
	ldh a, [hObjX]
	bit 0, b
	jr z, .noXFlip
	ld d, a
	ld a, e
	cpl
	ld e, a
	ld a, d
	cpl
.noXFlip:
	and a, $0f
	rra
	rr e
	bit 1, b
	jr nz, .noYFlip
	cpl
	add a, $08
	ld d, a
	ld a, e
	cpl
	ld e, a
	ldh a, [hObjY]
	and a, $07
	ld c, a
	ldh a, [hObjYFrac]
	sub a, e
	ld l, a
	ld a, c
	sbc a, d
	ld h, a
	rla
	ret

.noYFlip:
	ld d, a
	ldh a, [hObjY]
	and a, $07
	ld c, a
	ldh a, [hObjYFrac]
	sub a, e
	ld l, a
	ld a, c
	sbc a, d
	ld h, a
	add a, a
	ccf
	ret

; Resolve collision against solid and diagonal tiles while moving left.
; Records hit tile in hLastCollisionTile, snaps hObjXHi:hObjX:hObjXFrac out of solid tiles, and writes
; a quarter of the X velocity to wSlopeSlideVelY as the slide along a slope, which the caller adds to the Y velocity.
ResolveWallLeft:
	call GetGroundTileType
	or a, a
	ret z
	dec a
	jr nz, .notSolid
.snapRight:
	ldh a, [hGroundTile]
	dec a
	cp a, $0a
	ldh [hLastCollisionTile], a
	ret c
	xor a, a
	ldh [hObjXFrac], a
	ldh a, [hObjX]
	or a, $0f
	inc a
	ldh [hObjX], a
	jr nz, ResolveWallLeft
	ld hl, hObjXHi
	inc [hl]
	jr ResolveWallLeft

.notSolid:
	dec a
	cp a, $04
	jr c, .slope
	ldh [hLastCollisionTile], a
	ret

.slope:
	ld b, a
	call ClipHorizontalSlope
	ret nc
	bit 0, b
	jr nz, .snapRight
	ldh a, [hGroundTile]
	dec a
	cp a, $09
	ldh [hLastCollisionTile], a
	ret c
	ldh a, [hObjVelXHi]
	sra a
	ld h, a
	ldh a, [hObjVelX]
	rra
	ld l, a
	sra h
	rr l
	bit 1, b
	jr nz, .keepSign
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
.keepSign:
	ld a, l
	ld [wSlopeSlideVelY], a
	ld a, h
	ld [wSlopeSlideVelYHi], a
	ld a, e
	ldh [hObjXFrac], a
	ldh a, [hObjX]
	and a, $f0
	add a, d
	ldh [hObjX], a
	ret

; Resolve collision against solid and diagonal tiles while moving right.
; Mirror of ResolveWallLeft.
ResolveWallRight:
	call GetGroundTileType
	or a, a
	ret z
	dec a
	jr nz, .notSolid
.snapLeft:
	ldh a, [hGroundTile]
	dec a
	cp a, $0a
	ldh [hLastCollisionTile], a
	ret c
	ld a, $ff
	ldh [hObjXFrac], a
	ldh a, [hObjX]
	and a, $f0
	dec a
	ldh [hObjX], a
	inc a
	jr nz, ResolveWallRight
	ld hl, hObjXHi
	dec [hl]
	jr ResolveWallRight

.notSolid:
	dec a
	cp a, $04
	jr c, .slope
	ldh [hLastCollisionTile], a
	ret

.slope:
	ld b, a
	call ClipHorizontalSlope
	ret nc
	ldh a, [hGroundTile]
	dec a
	cp a, $09
	ldh [hLastCollisionTile], a
	ret c
	bit 0, b
	jr z, .snapLeft
	ldh a, [hObjVelXHi]
	sra a
	ld h, a
	ldh a, [hObjVelX]
	rra
	ld l, a
	sra h
	rr l
	bit 1, b
	jr z, .keepSign
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
.keepSign:
	ld a, l
	ld [wSlopeSlideVelY], a
	ld a, h
	ld [wSlopeSlideVelYHi], a
	ld a, e
	ldh [hObjXFrac], a
	ldh a, [hObjX]
	and a, $f0
	add a, d
	ldh [hObjX], a
	ret

; Resolve collision against solid and diagonal tiles while moving up.
; Records hit tile in hLastCollisionTile, snaps hObjYHi:hObjY:hObjYFrac out of solid tiles, and writes
; a quarter of the Y velocity to wSlopeSlideVelX as the slide along a slope, which the caller adds to the X velocity.
ResolveCeiling:
	call GetGroundTileType
	or a, a
	ret z
	dec a
	jr nz, .notSolid
.snapDown:
	ldh a, [hGroundTile]
	dec a
	cp a, $0a
	ldh [hLastCollisionTile], a
	ret c
	xor a, a
	ldh [hObjYFrac], a
	ldh a, [hObjY]
	or a, $07
	inc a
	ldh [hObjY], a
	jr nz, ResolveCeiling
	ld hl, hObjYHi
	inc [hl]
	jr ResolveCeiling

.notSolid:
	dec a
	cp a, $04
	jr c, .slope
	ldh [hLastCollisionTile], a
	ret

.slope:
	ld b, a
	call ClipVerticalSlope
	ret nc
	ldh a, [hGroundTile]
	dec a
	cp a, $09
	ldh [hLastCollisionTile], a
	ret c
	bit 1, b
	jr nz, .snapDown
	ldh a, [hObjVelYHi]
	sra a
	ld h, a
	ldh a, [hObjVelY]
	rra
	ld l, a
	sra h
	rr l
	bit 0, b
	jr nz, .keepSign
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
.keepSign:
	ld a, l
	ld [wSlopeSlideVelX], a
	ld a, h
	ld [wSlopeSlideVelXHi], a
	ld a, e
	ldh [hObjYFrac], a
	ldh a, [hObjY]
	and a, $f8
	add a, d
	ldh [hObjY], a
	ret

; Resolve collision against solid and diagonal tiles while moving down.
; Like ResolveCeiling downwards, but it treats eight shapes as slopes instead of four and halves the high byte of the
; slide once more.
ResolveFloor:
	call GetGroundTileType
	or a, a
	ret z
	dec a
	jr nz, .notSolid
.snapUp:
	ldh a, [hGroundTile]
	dec a
	cp a, $0a
	ldh [hLastCollisionTile], a
	ret c
	ld a, $ff
	ldh [hObjYFrac], a
	ldh a, [hObjY]
	and a, $f8
	dec a
	ldh [hObjY], a
	inc a
	jr nz, ResolveFloor
	ld hl, hObjYHi
	dec [hl]
	jr ResolveFloor

.notSolid:
	dec a
	cp a, $08
	jr c, .slope
	ldh [hLastCollisionTile], a
	ret

.slope:
	ld b, a
	call ClipVerticalSlope
	ret nc
	ldh a, [hGroundTile]
	dec a
	cp a, $09
	ldh [hLastCollisionTile], a
	ret c
	bit 1, b
	jr z, .snapUp
	ldh a, [hObjVelYHi]
	sra a
	ld h, a
	ldh a, [hObjVelY]
	rra
	sra h
	ld l, a
	sra h
	rr l
	bit 0, b
	jr z, .keepSign
	xor a, a
	sub a, l
	ld l, a
	ld a, $00
	sbc a, h
	ld h, a
.keepSign:
	ld a, l
	ld [wSlopeSlideVelX], a
	ld a, h
	ld [wSlopeSlideVelXHi], a
	ld a, e
	ldh [hObjYFrac], a
	ldh a, [hObjY]
	and a, $f8
	add a, d
	ldh [hObjY], a
	ret

; Look up the map tile at the object's position (hObjXHi:hObjX, hObjYHi:hObjY) via
; GetMapCellPtr, look its type up in wCellTypes (storing
; the high byte of the cell in hGroundCell and its special type in hGroundTile), and return its collision
; shape in A (0 = empty, 1 = solid, 2..5 = diagonal slopes).
GetGroundTileType:
	xor a, a
	ldh [hGroundTile], a
	call GetMapCellPtr
	jr c, .solid
	ld a, [hl+]
	ld c, a
	ld a, [hl]
	ldh [hGroundCell], a
	and a, $01
	add a, HIGH(wCellTypes)
	ld b, a
	ld a, [bc]
	cp a, $02
	ret c
	cp a, $0a
	jr c, .slopeOrHalf
	sub a, $08
	ldh [hGroundTile], a
	dec a
	cp a, $01
	ret z
	cp a, $0a
	jr c, .slopeOrHalf
	sub a, $09
	cp a, $01
	ret z
	cp a, $0a
	jr c, .slopeOrHalf
	cp a, $21
	jr nc, .checkHigh
	cp a, $1f
	jr nc, .solid
	cp a, $13
	jr z, .solid
.empty:
	xor a, a
	ret

.checkHigh:
	sub a, $21
	cp a, $0a
	jr nc, .empty
.slopeOrHalf:
	ld hl, hObjY
	bit 3, [hl]
	jr nz, .oddRow
	cp a, $06
	jr nc, .evenHalf
	cp a, $02
	jr z, .solid
	cp a, $04
	jr nz, .evenSlope
.solid:
	ld a, $01
	ret

.evenSlope:
	inc a
	rrca
	ret

.evenHalf:
	jr z, .evenHalfHit
	cp a, $08
	jr z, .evenHalfHit
	xor a, a
	ret

.evenHalfHit:
	rrca
	inc a
	ret

.oddRow:
	cp a, $06
	jr nc, .oddHalf
	cp a, $03
	jr z, .oddEmpty
	cp a, $05
	jr nz, .oddSlope
.oddEmpty:
	xor a, a
	ret

.oddSlope:
	rrca
	inc a
	ret

.oddHalf:
	jr z, .oddSolid
	cp a, $08
	jr nz, .oddHalfRet
.oddSolid:
	ld a, $01
	ret

.oddHalfRet:
	inc a
	rrca
	ret

; Convert the object's world position (hObjX:hObjXHi, hObjY:hObjYHi) to a cell pointer in
; WRAM bank 2 ($d000 row pointers into wMapCells). Returns HL = cell address with
; carry clear, or carry set if out of map bounds (hMapWidth x hMapHeight).
GetMapCellPtr:
	ld a, BANK(wMapRowPointers)
	ldh [rWBK], a
	ldh a, [hObjYHi]
	ld h, a
	ldh a, [hObjY]
	rr h
	rra
	rr h
	rra
	rr h
	rra
	and a, $fe
	ld l, a
	ldh a, [hMapHeight]
	dec a
	add a, a
	cp a, l
	ret c
	ld h, HIGH(wMapRowPointers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ldh a, [hObjX]
	swap a
	and a, $0f
	ld c, a
	ldh a, [hObjXHi]
	and a, $0f
	swap a
	or a, c
	add a, a
	ld c, a
	ldh a, [hMapWidth]
	dec a
	add a, a
	cp a, c
	ret c
	ld b, $00
	add hl, bc
	or a, a
	ret
