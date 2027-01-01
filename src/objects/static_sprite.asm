; Spawn TYPE_STATIC_SPRITE, a person in a red robe in the throne room, at current XY. guess: Queen Amidala.
SpawnStaticSprite:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_STATIC_SPRITE
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	call AddObjectToList7
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	ld hl, StaticSpritePalette
	ld de, wCivilianPalette
	jp AllocSpritePalette

; Three colors, each red, blue, green.
StaticSpritePalette:
	db $0a, $00, $00
	db $19, $13, $17
	db $11, $00, $00

; Queue frame zero at ground height for the object in DE.
DrawStaticSprite:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi
	xor a, a
	ldh [hObjXFrac], a
	ldh [hObjYFrac], a
	ldh [hObjFrame], a
	ldh [hObjZ], a
	ld de, SpriteAnimList39 + 14 * 3
	ld a, [wCivilianPalette]
	call QueueCurrentFrameWithDescriptor
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	ret
	ds 57, 0
