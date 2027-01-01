; Seven animation pointers paired with palette color indices, selected by hSpawnParam1.
PaletteCycleTable:
	dw WhiteOrangeColors
	db $1b
	dw HeldWhiteYellowColors
	db $03
	dw RedOrangeColors
	db $17
	dw WhiteYellowColors
	db $13
	dw DarkRedOrangeColors
	db $0e
	dw RedYellowColors
	db $0f
	dw RainbowColors
	db $06

; Double the color index to get the byte offset for the selected cycle.
SpawnPaletteCycle:
	ldh a, [hSpawnParam1]
	ld b, a
	add a, a
	add a, b
	add a, LOW(PaletteCycleTable)
	ld l, a
	ld h, HIGH(PaletteCycleTable)
	ld a, [hl+]
	ld e, a
	ld a, [hl+]
	ld d, a
	ld a, [hl]
	add a, a
	ld b, a
	jr SpawnRainbowCycle.allocate

; Start the rainbow cycle at byte offset six. The table entry uses offset twelve.
SpawnRainbowCycle:
	ld b, $06
	ld de, RainbowColors
.allocate:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_PALETTE_CYCLE
	inc l
	inc l
	ld [hl], LOW(wObjectUpdateList3)
	inc l
	ld [hl], b
	inc l
	ld [hl], e
	inc l
	ld [hl], d
	inc l
	ld [hl], $00
	ret

; TYPE_PALETTE_CYCLE. Write one color every other tick while wExitFadePending is zero. Restart at frame zero on $ffff.
UpdatePaletteCycle:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hCycleColor, hCycleColors, hCycleColorsHi
	load_fields hObjFrame, hObjAnimFrac
	ld a, [wExitFadePending]
	or a, a
	jr nz, .save
	ldh a, [hObjAnimFrac]
	add a, $80
	ldh [hObjAnimFrac], a
	jr nc, .save
	ldh a, [hObjFrame]
	inc a
.readColor:
	ldh [hObjFrame], a
	add a, a
	ld e, a
	ld d, $00
	ldh a, [hCycleColors]
	ld l, a
	ldh a, [hCycleColorsHi]
	ld h, a
	add hl, de
	ld a, [hl+]
	and a, [hl]
	inc a
	jr z, .readColor
	ldh a, [hCycleColor]
	add a, LOW(wPalettes + 1)
	ld e, a
	ld d, HIGH(wPalettes + 1)
	ld a, [hl-]
	ld [de], a
	dec e
	ld a, [hl]
	ld [de], a
.save:
	pop hl
	save_fields hObjType, hObjState, hObjList, hCycleColor, hCycleColors, hCycleColorsHi
	save_fields hObjFrame, hObjAnimFrac
	ret

; Green through blue and red back toward green. All cycles end in $ffff.
RainbowColors:
	from_rom 03:5a89
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?

; White to orange and back, in packed 15-bit color.
WhiteOrangeColors:
	from_rom 03:5aeb
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?

; Hold white before fading to yellow and back.
HeldWhiteYellowColors:
	from_rom 03:5b2d
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?

; Red to orange and back with a repeated first color.
RedOrangeColors:
	from_rom 03:5b7f
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?

; White to yellow and back without the initial hold.
WhiteYellowColors:
	from_rom 03:5bc1
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?

; Raise red and green together, then reverse.
DarkRedOrangeColors:
	from_rom 03:5c03
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?

; Red to yellow and back.
RedYellowColors:
	from_rom 03:5c45
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?*8 ; constant, packed BGR555 colors
	dw ?
