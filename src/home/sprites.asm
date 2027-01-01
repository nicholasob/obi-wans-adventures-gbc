; Queue frame B from the animation descriptor at DE with OAM attributes A.
QueueWorldFrameWithAttributes:
	ldh [hObjAttr], a
	ld a, b
	jr QueueWorldFrame

; Queue the current frame index from hObjFrame with descriptor DE and OAM attributes A.
QueueCurrentFrameWithDescriptor:
	ldh [hObjAttr], a
	jr QueueCurrentFrame.useCurrentIndex

; Set the OAM attributes to A and queue the current object frame.
QueueCurrentFrameWithAttributes:
	ldh [hObjAttr], a

; Queue the object frame and descriptor from hObjFrame through hObjAnimHi using the current OAM attributes.
QueueCurrentFrame:
	ld a, [hObjAnim]
	ld e, a
	ld a, [hObjAnimHi]
	ld d, a
.useCurrentIndex:
	ld a, [hObjFrame]

; Queue frame A from the animation descriptor at DE at the current object position.
; Applies camera and height offsets and buckets the record by ground Y.
QueueWorldFrame:
	ldh [hDrawFrame], a
	ld a, [wDrawListNext]
	; Seven-byte records start at offset 1 because zero ends each chain.
	cp a, $f5
	ret nc
	ld c, a
	ld hl, hObjX
	ld a, [hObjXFrac]
	rla
	jr nc, .roundY
	inc [hl]
	jr nz, .roundY
	inc l
	inc [hl]
.roundY:
	ld l, LOW(hObjY)
	ld a, [hObjYFrac]
	rla
	jr nc, .selectDrawBank
	inc [hl]
	jr nz, .selectDrawBank
	inc l
	inc [hl]
.selectDrawBank:
	ld l, c
	ldh a, [rWBK]
	ldh [hSavedBank], a
	ld a, BANK(wDrawListBuckets)
	ldh [rWBK], a
	ld h, HIGH(wDrawListLastBucket + 1)
	; Record order is X, display Y, attributes, frame, descriptor word, previous head.
	ldh a, [hDrawOriginX]
	ld c, a
	ld a, [hObjX]
	add a, c
	ld [hl+], a
	ld a, [hObjXHi]
	ld c, a
	ldh a, [hDrawOriginXHi]
	adc a, c
	jp nz, .restoreDrawBank
	; Height raises the visible Y. The ground Y still chooses the bucket.
	ld a, [hObjZ]
	ld c, a
	rla
	sbc a, a
	ld b, a
	ld a, [hObjY]
	sub a, c
	ld c, a
	ld a, [hObjYHi]
	sbc a, b
	ld b, a
	ldh a, [hDrawOriginY]
	add a, c
	ld [hl+], a
	ldh a, [hDrawOriginYHi]
	adc a, b
	jp nz, .restoreDrawBank
	ld a, [hObjY]
	ld c, a
	ldh a, [hDrawOriginY]
	add a, c
	ld c, a
	ld b, HIGH(wDrawListBuckets)
	ldh a, [hObjAttr]
	ld [hl+], a
	ldh a, [hDrawFrame]
	ld [hl+], a
	ld a, e
	ld [hl+], a
	ld a, d
	ld [hl+], a
	ld a, [bc]
	ld [hl+], a
	ld a, l
	ld [wDrawListNext], a
	sub a, $07
	ld [bc], a
.restoreDrawBank:
	ldh a, [hSavedBank]
	ldh [rWBK], a
	ld hl, hObjX
	ld a, [hObjXFrac]
	rla
	jr nc, .unroundY
	ld a, [hl]
	dec [hl]
	or a, a
	jr nz, .unroundY
	inc l
	dec [hl]
.unroundY:
	ld a, [hObjYFrac]
	rla
	ret nc
	ld l, LOW(hObjY)
	ld a, [hl]
	dec [hl]
	or a, a
	ret nz
	inc l
	dec [hl]
	ret

; Queue the current frame at screen-relative coordinates, ahead of the map buckets.
QueueScreenFrame:
	ld a, [wDrawListNext]
	cp a, $f5
	ret nc
	ld l, a
	ldh a, [rWBK]
	ldh [hSavedBank], a
	ld a, BANK(wDrawListBuckets)
	ldh [rWBK], a
	ld h, HIGH(wDrawListLastBucket + 1)
	ld a, [hObjX]
	add a, $34
	ld [hl+], a
	ld a, [hObjY]
	add a, $40
	ld [hl+], a
	ldh a, [hObjAttr]
	ld [hl+], a
	ld a, [hObjFrame]
	ld [hl+], a
	ld a, [hObjAnim]
	ld [hl+], a
	ld a, [hObjAnimHi]
	ld [hl+], a
	ld a, [wDrawListLastBucket]
	ld [hl+], a
	ld a, l
	ld [wDrawListNext], a
	sub a, $07
	ld [wDrawListLastBucket], a
	ldh a, [hSavedBank]
	ldh [rWBK], a
	ret

; Visit draw-list buckets from high to low, clearing their heads and expanding each record.
; Builds shadow OAM and the tile source words for RunFrames. Restores both banks.
BuildSpriteOam:
	ldh a, [hRomBank]
	ld e, a
	ldh a, [rWBK]
	ld d, a
	push de
	ld a, BANK(wDrawListBuckets)
	ldh [rWBK], a
	xor a, a
	ldh [hOamUsed], a
	ld hl, wDrawListLastBucket
.nextBucket:
	ld b, [hl]
	xor a, a
	ld [hl-], a
	or a, b
	jr z, .advanceBucket
	push hl
	ld h, HIGH(wDrawListLastBucket + 1)
.nextRecord:
	ld l, a
	push af
	call ExpandDrawRecord
	pop af
	add a, $06 ; Link byte within the record.
	ld h, HIGH(wDrawListLastBucket + 1)
	ld l, a
	ld a, [hl]
	or a, a
	jr nz, .nextRecord
	pop hl
.advanceBucket:
	ld a, l
	inc a
	jr nz, .nextBucket
	pop de
	ld a, e
	set_rom_bank
	ld a, d
	ldh [rWBK], a
	ret

; Expand the seven-byte draw record at HL into OAM entries and tile source words.
; Stops at 40 entries. Offscreen parts do not consume an entry.
ExpandDrawRecord:
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ldh [hDrawAttributes], a
	jp .resolveFrame

.resolveFrame:
	ld a, [hl+]
	add a, a
	ld e, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, BANK("bank03")
	set_rom_bank
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, d
	set_rom_bank
	ld d, $00
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, [hl]
	or a, a
	ret z
	ldh a, [hOamUsed]
	ld e, a
	ld d, HIGH(wShadowOam)
	rrca
	rrca
	add a, [hl]
	cp a, $29
	ld a, [hl+]
	jr c, .savePartCount
	ld a, $a0
	sub a, e
	ret z
	rrca
	rrca
.savePartCount:
	ldh [hPartsLeft], a
.nextPart:
	ld a, [hl+]
	add a, b
	cp a, $a0
	jr nc, .skipX
	ld [de], a
	ld a, [hl+]
	add a, c
	cp a, $a8
	jr nc, .skipPart
	inc e
	ld [de], a
	inc d
	srl e
	ld a, [hl+]
	ld [de], a
	inc e
	ld a, [hl+]
	ld [de], a
	sla e
	inc e
	dec d
	ldh a, [hDrawAttributes]
	ld [de], a
	inc e
	ldh a, [hPartsLeft]
	dec a
	jr nz, .savePartCount
	ld a, e
	ldh [hOamUsed], a
	ret

.skipX:
	inc hl
.skipPart:
	xor a, a
	ld [de], a
	inc hl
	inc hl
	ldh a, [hPartsLeft]
	dec a
	ldh [hPartsLeft], a
	jr nz, .nextPart
	ld a, e
	ldh [hOamUsed], a
	ret
