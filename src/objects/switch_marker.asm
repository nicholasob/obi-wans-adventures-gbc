; Twelve successive heights for the marker drawn over an object.
BobbingMarkerHeights:
	db $12, $14, $15, $17, $18, $19, $19, $19, $18, $17, $16, $14

; Advance the height cycle and draw the marker above the switch.
DrawBobbingSwitchMarker:
	ldh a, [hObjAnimPos]
	inc a
	cp a, $0c
	jr c, .setHeight
	xor a, a
.setHeight:
	ldh [hObjAnimPos], a
	add a, LOW(BobbingMarkerHeights)
	ld l, a
	ld h, HIGH(BobbingMarkerHeights)
	ld a, [hl]
	ldh [hObjZ], a
	ld a, $0d
	ldh [hObjAttr], a
	xor a, a
	ldh [hObjFrame], a
	ld a, LOW(SpriteAnimList32Mid + 4 * 3)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList32Mid + 4 * 3)
	ldh [hObjAnimHi], a
	xor a, a
	ldh [hObjXFrac], a
	ldh [hObjYFrac], a
	jp QueueCurrentFrame
