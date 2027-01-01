; Clear WRAM bank 4 draw-list buckets, assign 40 sequential sprite tile indices ($58..$7f)
; with VRAM bank 1 attribute ($08) in wShadowOam, and clear used OAM Y positions.
ResetSpriteDrawList:
	ld a, BANK(wDrawListBuckets)
	ldh [rWBK], a
	ld hl, wDrawListBuckets
	xor a, a
	ld b, a
.clearBuckets:
	ld [hl+], a
	dec b
	jr nz, .clearBuckets
	ld bc, $5808 ; constant, first tile $58 and attribute $08 (VRAM bank 1)
	ld d, $28
	ld hl, wShadowOam
.initOamTiles:
	inc l
	inc l
	ld a, b
	ld [hl+], a
	ld a, c
	ld [hl+], a
	inc b
	dec d
	jr nz, .initOamTiles
	jp ClearOamYsAndDrawList

; Unreferenced. Assign 40 sequential 8x16 sprite tile indices ($30, $32..$7e) in wShadowOam.
InitOamTiles8x16:
	ld a, $30
	ld [wShadowOam + 2], a
DEF _slot = 1
REPT 39
	inc a
	inc a
	ld [wShadowOam + 2 + _slot * 4], a
DEF _slot += 1
ENDR

; Zero the Y coordinate of the first hOamUsed / 4 entries in wShadowOam
; and reset wDrawListNext to 1. Selects WRAM bank 4 meanwhile, though both lie in the fixed bank. Preserves rWBK.
ClearOamYsAndDrawList:
	ldh a, [rWBK]
	ld c, a
	ld a, $04 ; not needed, all writes here go to fixed WRAM
	ldh [rWBK], a
	ldh a, [hOamUsed]
	rrca
	ld b, a
	rrca
	add a, b
	cpl
	add a, LOW(.clearEnd) + 1
	ld l, a
	ld h, HIGH(.clearEnd)
	jr c, .jump
	dec h
.jump:
	xor a, a
	jp hl
DEF _slot = 39
REPT 40
	ld [wShadowOam + _slot * 4], a
DEF _slot -= 1
ENDR
.clearEnd:
	inc a
	ld [wDrawListNext], a
	ld a, c
	ldh [rWBK], a
	ret

; Fill all 128 16-bit row pointers in wMapRowPointers (WRAM bank 2) pointing into
; wMapCells with stride hMapWidth * 2.
BuildMapRowPointers:
	ld a, BANK(wMapCells)
	ldh [rWBK], a
	ld hl, wMapCells
	ld de, wMapRowPointers
	ldh a, [hMapWidth]
	add a, a
	ld c, a
	ld a, $00
	adc a, a
	ld b, a
.nextRow:
	ld a, l
	ld [de], a
	inc e
	ld a, h
	ld [de], a
	add hl, bc
	inc e
	jr nz, .nextRow
	ret

; Draw the initial 11 visible metatile columns across the screen by setting
; hCameraCellY/hCameraCellX (offset by +$b0) and calling UpdateMapScroll 11 times.
DrawInitialMapScreen:
	ldh a, [hCameraYHi]
	swap a
	and a, $f0
	ld l, a
	ldh a, [hCameraY]
	swap a
	and a, $0f
	or a, l
	ldh [hCameraCellY], a
	ldh a, [hCameraX]
	add a, $b0
	ldh [hCameraX], a
	ld h, a
	ldh a, [hCameraXHi]
	adc a, $00
	ldh [hCameraXHi], a
	swap a
	and a, $f0
	ld l, a
	ld a, h
	swap a
	and a, $0f
	or a, l
	ldh [hCameraCellX], a
	ld a, $0b
.drawCol:
	push af
	ldh a, [hCameraX]
	sub a, $10
	ldh [hCameraX], a
	ldh a, [hCameraXHi]
	sbc a, $00
	ldh [hCameraXHi], a
	call UpdateMapScroll
	pop af
	dec a
	jr nz, .drawCol
	ret

; Snap hCameraX/hCameraY (with fractional parts) to center the target dead-zone window
; (wCameraTargetX..wCameraFollowHeight), clamped to [0, mapWidthPixels - $a0] and [0, mapHeightPixels - $80].
SnapCameraToTarget:
	ld a, [wCameraTargetXFrac]
	ld b, a
	ld a, [wCameraFollowWidth]
	srl a
	ld c, a
	ld a, [wCameraFollowLeft]
	add a, c
	ld c, a
	ld a, [wCameraTargetX]
	sub a, c
	ld l, a
	ld a, [wCameraTargetXHi]
	sbc a, $00
	ld h, a
	bit 7, h
	jr z, .clampMaxX
	xor a, a
	ld l, a
	ld h, a
	ld b, a
	jr .storeX

.clampMaxX:
	ldh a, [hMapWidthPixelsLo]
	sub a, $a0
	ld e, a
	ldh a, [hMapWidthPixelsHi]
	sbc a, $00
	ld d, a
	ld a, l
	sub a, e
	ld a, h
	sbc a, d
	jr c, .storeX
	ld l, e
	ld h, d
	ld b, $00
.storeX:
	ld a, l
	ldh [hCameraX], a
	ld a, h
	ldh [hCameraXHi], a
	ld a, b
	ldh [hCameraXFrac], a
	ld a, [wCameraTargetYFrac]
	ld b, a
	ld a, [wCameraFollowHeight]
	srl a
	ld c, a
	ld a, [wCameraFollowTop]
	add a, c
	ld c, a
	ld a, [wCameraTargetY]
	sub a, c
	ld l, a
	ld a, [wCameraTargetYHi]
	sbc a, $00
	ld h, a
	bit 7, h
	jr z, .clampMaxY
	xor a, a
	ld l, a
	ld h, a
	ld b, a
	jr .storeY

.clampMaxY:
	ldh a, [hMapHeightPixelsLo]
	sub a, $80
	ld e, a
	ldh a, [hMapHeightPixelsHi]
	sbc a, $00
	ld d, a
	ld a, l
	sub a, e
	ld a, h
	sbc a, d
	jr c, .storeY
	ld l, e
	ld h, d
	ld b, $00
.storeY:
	ld a, l
	ldh [hCameraY], a
	ld a, h
	ldh [hCameraYHi], a
	ld a, b
	ldh [hCameraYFrac], a
	ret

; Smoothly scroll hCameraX/hCameraY toward the target dead-zone window (wCameraTargetX..wCameraFollowHeight),
; clamping to map bounds and capping per-frame motion at 8 pixels (leftward at E, see the quirk below), then call UpdateMapScroll.
TrackCameraWithinRoom:
	ld a, [wCameraFollowLeft]
	ld e, a
	ldh a, [hCameraX]
	ld c, a
	add a, e
	ld l, a
	ldh a, [hCameraXHi]
	ld b, a
	adc a, $00
	ld h, a
	ldh a, [hCameraXFrac]
	ld d, a
	ld a, [wCameraTargetXFrac]
	sub a, d
	ldh [hCameraStepFrac], a
	ld a, [wCameraTargetX]
	sbc a, l
	ld l, a
	ld a, [wCameraTargetXHi]
	sbc a, h
	ld h, a
	bit 7, h
	jr nz, .targetLeft
	ld a, [wCameraFollowWidth]
	ld e, a
	ld a, l
	sub a, e
	ld l, a
	ld a, h
	sbc a, $00
	ld h, a
	jr nc, .targetRight
	ld l, c
	ld h, b
	xor a, a
	ldh [hCameraStepFrac], a
	jr .clampX

.targetRight:
	ld a, c
	add a, l
	ld l, a
	ld a, b
	adc a, h
	ld h, a
	ldh a, [hMapWidthPixelsLo]
	sub a, $a0
	ld e, a
	ldh a, [hMapWidthPixelsHi]
	sbc a, $00
	ld d, a
	ld a, l
	sub a, e
	ld a, h
	sbc a, d
	jr c, .clampX
	ld l, e
	ld h, d
	xor a, a
	ldh [hCameraStepFrac], a
	jr .clampX

.targetLeft:
	ld a, c
	add a, l
	ld l, a
	ld a, b
	adc a, h
	ld h, a
	jr c, .clampX
	xor a, a
	ld l, a
	ld h, a
	ldh [hCameraStepFrac], a
.clampX:
	ldh a, [hCameraStepFrac]
	ld d, a
	ld a, l
	sub a, c
	ld l, a
	ld a, h
	sbc a, b
	ld h, a
	jr c, .stepLeft
	ld a, l
	sub a, $08
	ld a, h
	sbc a, $00
	jr c, .applyFracX
	ld hl, $0008 ; constant, max +8 px/frame camera step
	jr .storeCamX

.stepLeft:
	ld a, l
	add a, e ; quirk: E is what the code above left there (wCameraFollowLeft after .targetLeft), not 8
	ld a, h
	adc a, $00
	jr c, .applyFracX
	ld hl, $fff8 ; constant, max -8 px/frame camera step
	jr .storeCamX

.applyFracX:
	ldh a, [hCameraXFrac]
	add a, d
	ldh [hCameraXFrac], a
.storeCamX:
	ld a, c
	adc a, l
	ldh [hCameraX], a
	ld a, b
	adc a, h
	ldh [hCameraXHi], a
	ld a, [wCameraFollowTop]
	ld e, a
	ldh a, [hCameraY]
	ld c, a
	add a, e
	ld l, a
	ldh a, [hCameraYHi]
	ld b, a
	adc a, $00
	ld h, a
	ldh a, [hCameraYFrac]
	ld d, a
	ld a, [wCameraTargetYFrac]
	sub a, d
	ldh [hCameraStepFrac], a
	ld a, [wCameraTargetY]
	sub a, l
	ld l, a
	ld a, [wCameraTargetYHi]
	sbc a, h
	ld h, a
	bit 7, h
	jr nz, .targetUp
	ld a, [wCameraFollowHeight]
	ld e, a
	ld a, l
	sub a, e
	ld l, a
	ld a, h
	sbc a, $00
	ld h, a
	jr nc, .targetDown
	ld l, c
	ld h, b
	xor a, a
	ldh [hCameraStepFrac], a
	jr .clampY

.targetDown:
	add hl, bc
	ldh a, [hMapHeightPixelsLo]
	sub a, $80
	ld e, a
	ldh a, [hMapHeightPixelsHi]
	sbc a, $00
	ld d, a
	ld a, l
	sub a, e
	ld a, h
	sbc a, d
	jr c, .clampY
	ld l, e
	ld h, d
	xor a, a
	ldh [hCameraStepFrac], a
	jr .clampY

.targetUp:
	ld a, c
	add a, l
	ld l, a
	ld a, b
	adc a, h
	ld h, a
	jr c, .clampY
	xor a, a
	ld l, a
	ld h, a
	ldh [hCameraStepFrac], a
.clampY:
	ldh a, [hCameraStepFrac]
	ld d, a
	ld a, l
	sub a, c
	ld l, a
	ld a, h
	sbc a, b
	ld h, a
	jr c, .stepUp
	ld a, l
	sub a, $08
	ld a, h
	sbc a, $00
	jr c, .applyFracY
	ld hl, $0008 ; constant, max +8 px/frame camera step
	jr .storeCamY

.stepUp:
	ld a, l
	add a, $08
	ld a, h
	adc a, $00
	jr c, .applyFracY
	ld hl, $fff8 ; constant, max -8 px/frame camera step
	jr .storeCamY

.applyFracY:
	ldh a, [hCameraYFrac]
	add a, d
	ldh [hCameraYFrac], a
.storeCamY:
	ld a, c
	add a, l
	ldh [hCameraY], a
	ld a, b
	adc a, h
	ldh [hCameraYHi], a
	jp UpdateMapScroll
