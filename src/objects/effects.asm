; 16-frame animation sequence (0..15, $ff loops) used by SpawnLoopingSprite.
AnimSeq16:
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $0c, $0d, $0e, $0f, $ff

; Spawn a looping sprite object (TYPE_LOOPING_SPRITE, LoopingSpriteUpdate) at cell
; (hSpawnCellX, hSpawnCellY) using SpriteAnimList22.last and AnimSeq16, registering
; LoopingSpritePal in wLoopingSpritePalette.
SpawnLoopingSprite:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_LOOPING_SPRITE
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnCellX]
	ld b, a
	and a, $0f
	swap a
	add a, $06
	ld [hl+], a
	ld a, b
	swap a
	and a, $0f
	ld [hl+], a
	ldh a, [hSpawnCellY]
	ld b, a
	and a, $0f
	swap a
	add a, $0c
	ld [hl+], a
	ld a, b
	swap a
	and a, $0f
	ld [hl+], a
	ld a, $08
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld a, LOW(SpriteAnimList22.last)
	ld [hl+], a
	ld a, HIGH(SpriteAnimList22.last)
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld a, $40
	ld [hl+], a
	ld a, LOW(AnimSeq16)
	ld [hl+], a
	ld a, HIGH(AnimSeq16)
	ld [hl+], a
	push hl
	ld de, wLoopingSpritePalette
	ld hl, LoopingSpritePal
	call AllocSpritePalette
	pop hl
	ld a, [wLoopingSpritePalette]
	ld [hl], a
	ret

; Three red, blue, green triples of the looping sprite, for AllocSpritePalette.
LoopingSpritePal:
	db $03, $01, $07
	db $0b, $03, $15
	db $06, $01, $0d

; Spawn an 8-frame one-shot sprite effect (TYPE_EFFECT_8_FRAMES, UpdateEffect8Frame) using
; sprite far pointer HL and AnimSeq8, playing a random sfx in $08..$0b.
SpawnEffect8Frame:
	ld a, TYPE_EFFECT_8_FRAMES
	ldh [hObjType], a
	ld a, LOW(wObjectUpdateList3)
	ldh [hObjList], a
	ld a, l
	ldh [hObjAnim], a
	ld a, h
	ldh [hObjAnimHi], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [AnimSeq8]
	ldh [hObjFrame], a
	call Random
	and a, $03
	add a, $08
	rst RstPlaySound
	jr UpdateEffect8Frame.writeBack

; Animation frame sequence (0..7, $ff loops) for UpdateEffect8Frame.
AnimSeq8:
	db $00, $01, $02, $03, $04, $05, $06, $07, $ff

; Update 8-frame one-shot sprite effect DE (TYPE_EFFECT_8_FRAMES). Advances AnimSeq8 at
; $0080, queues the sprite with attr $0d, and clears hObjList when it ends.
UpdateEffect8Frame:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjAnimRate
	load_fields hObjFrameTable, hObjFrameTableHi, hObjAttr
	xor a, a
	ldh [hObjXFrac], a
	ldh [hObjYFrac], a
	ld a, $0d
	ldh [hObjAttr], a
	call QueueCurrentFrame
	ld hl, $0080 ; constant, 8.8 animation speed
	ld de, AnimSeq8
	call AdvanceAnimFrame
	jr c, .writeBack
	xor a, a
	ldh [hObjList], a
.writeBack:
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjAnimRate
	save_fields hObjFrameTable, hObjFrameTableHi, hObjAttr
	ret

; Update looping sprite object DE (TYPE_LOOPING_SPRITE). Advances the animation sequence at
; hObjFrameTableHi:hObjFrameTable by speed hObjAnimRate * 2 and queues the sprite via QueueCurrentFrame.
LoopingSpriteUpdate:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjAnimRate
	load_fields hObjFrameTable, hObjFrameTableHi, hObjAttr
	ldh a, [hObjAnimRate]
	ld l, a
	ld h, $00
	add hl, hl
	ldh a, [hObjFrameTable]
	ld e, a
	ldh a, [hObjFrameTableHi]
	ld d, a
	call AdvanceAnimFrame
	xor a, a
	ldh [hObjXFrac], a
	ldh [hObjYFrac], a
	call QueueCurrentFrame
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjAnimRate
	save_fields hObjFrameTable, hObjFrameTableHi, hObjAttr
	ret

; Unreferenced. Pop object pointer HL and clear its list byte (+2) to free it.
LoopingSpriteCleanup:
	pop hl
	inc l
	inc l
	ld [hl], $00
	ret

; Spawn a 5-frame one-shot sprite effect (TYPE_EFFECT_5_FRAMES, UpdateEffect5Frame) using
; sprite far pointer HL and AnimSeq5, playing sfx $47.
SpawnEffect5Frame:
	ld a, TYPE_EFFECT_5_FRAMES
	ldh [hObjType], a
	ld a, LOW(wObjectUpdateList3)
	ldh [hObjList], a
	ld a, l
	ldh [hObjAnim], a
	ld a, h
	ldh [hObjAnimHi], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [AnimSeq5]
	ldh [hObjFrame], a
	ld a, $47
	rst RstPlaySound
	jr UpdateEffect5Frame.writeBack

; Animation frame sequence (0..4, $ff loops) for UpdateEffect5Frame.
AnimSeq5:
	db $00, $01, $02, $03, $04, $ff

; Update 5-frame one-shot sprite effect DE (TYPE_EFFECT_5_FRAMES). Advances AnimSeq5 at
; $0080, queues the sprite with attr $0d, and clears hObjList when it ends.
UpdateEffect5Frame:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjAnimRate
	load_fields hObjFrameTable, hObjFrameTableHi, hObjAttr
	ld a, $0d
	ldh [hObjAttr], a
	call QueueCurrentFrame
	ld hl, $0080 ; constant, 8.8 animation speed
	ld de, AnimSeq5
	call AdvanceAnimFrame
	jr c, .writeBack
	xor a, a
	ldh [hObjList], a
.writeBack:
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjAnimRate
	save_fields hObjFrameTable, hObjFrameTableHi, hObjAttr
	ret
