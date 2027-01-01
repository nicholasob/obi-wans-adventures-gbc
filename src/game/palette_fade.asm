; Page-aligned GBC BGR555 fade lookup tables, indexed by channel (0..31) + fade (0..64).
; Fade $21 is normal brightness, $01 is black, and $40 is white (entries $00..$21 are 0,
; entries $22..$3f ramp 1..30, and entries $40..$5f clamp to 31).
; Red channel values for the low color byte (bits 4..0).
PaletteFadeRedTable:
	ds $21, 0
FOR _v, 0, 32
	db _v
ENDR
	ds 31, $1f
	ds $4e00 - @, 0

; Blue channel values pre-shifted for the high color byte (bits 6..2).
PaletteFadeBlueTable:
	ds $21, 0
FOR _v, 0, 32
	db _v << 2
ENDR
	ds 31, $1f << 2
	ds $4f00 - @, 0

; Green channel low three bits pre-shifted for the low color byte (bits 7..5).
PaletteFadeGreenLowTable:
	ds $21, 0
FOR _v, 0, 32
	db LOW(_v << 5)
ENDR
	ds 31, LOW($1f << 5)
	ds $5000 - @, 0

; Green channel high two bits pre-shifted for the high color byte (bits 1..0).
; Must sit on the page directly after PaletteFadeGreenLowTable (UpdatePaletteFade uses inc h).
PaletteFadeGreenHighTable:
	ds $21, 0
FOR _v, 0, 32
	db _v >> 3
ENDR
	ds 31, $1f >> 3

; Step the fixed-point palette fade level wPaletteFade:wPaletteFadeFrac toward target wPaletteFadeTarget by wPaletteFadeStep:wPaletteFadeStepFrac,
; clamping at wPaletteFadeTarget and clearing wPaletteFadeFrac. Also updates wRasterPaletteHandler.loadPage + 1 (the ld h, n operand inside
; wStatHandler installed from RasterPaletteHandlerTemplate) to a raster brightness page in $38..$3f.
StepPaletteFade:
	ld a, [wPaletteFade]
	ld b, a
	ld a, [wPaletteFadeTarget]
	ld c, a
	sub a, b
	ret z
	jr nc, .fadeUp
	ld a, [wPaletteFadeStepFrac]
	ld e, a
	ld a, [wPaletteFadeStep]
	ld d, a
	ld a, [wPaletteFadeFrac]
	sub a, e
	ld [wPaletteFadeFrac], a
	ld a, b
	sbc a, d
	jr c, .clampDown
	cp a, c
	jr nc, .setFadeDown
.clampDown:
	xor a, a
	ld [wPaletteFadeFrac], a
	ld a, c
.setFadeDown:
	ld [wPaletteFade], a
	sub a, $21
	rra
	rra
	cpl
	and a, $07
	add a, HIGH(PlayerRasterColors) / 2
	ld [wRasterPaletteHandler.loadPage + 1], a
	ret

.fadeUp:
	ld a, [wPaletteFadeStepFrac]
	ld e, a
	ld a, [wPaletteFadeStep]
	ld d, a
	ld a, [wPaletteFadeFrac]
	add a, e
	ld [wPaletteFadeFrac], a
	ld a, b
	adc a, d
	jr c, .clampUp
	cp a, c
	jr c, .setFadeUp
.clampUp:
	xor a, a
	ld [wPaletteFadeFrac], a
	ld a, c
.setFadeUp:
	ld [wPaletteFade], a
	sub a, $21
	rra
	rra
	cpl
	and a, $07
	add a, HIGH(PlayerRasterColors) / 2
	ld [wRasterPaletteHandler.loadPage + 1], a
	ret

; Advance the palette fade and, if wPaletteFade changed since wPaletteFadeApplied, rebuild all 69 BGR555 colors
; at wPalettes from WRAM bank 3 R,B,G triples at wExpandedRoomColors. Leaves rWBK = 3.
UpdatePaletteFade:
	ld a, BANK(wExpandedRoomColors)
	ldh [rWBK], a
	call StepPaletteFade
	ld a, [wPaletteFadeApplied]
	ld c, a
	ld a, [wPaletteFade]
	cp a, c
	ret z
	ldh [hFadeLevel], a
	ld [wPaletteFadeApplied], a
	ld b, HIGH(PaletteFadeBlueTable)
	ld d, HIGH(PaletteFadeRedTable)
	ld h, HIGH(PaletteFadeGreenLowTable)
	ASSERT HIGH(PaletteFadeGreenHighTable) == HIGH(PaletteFadeGreenLowTable) + 1
DEF _pal = 0
REPT 68
	ldh a, [hFadeLevel]
	ld c, a
	ld a, [wExpandedRoomColors + _pal * 3]
	add a, c
	ld e, a
	ld a, [wExpandedRoomColors + _pal * 3 + 2]
	add a, c
	ld l, a
	ld a, [wExpandedRoomColors + _pal * 3 + 1]
	add a, c
	ld c, a
	ld a, [de]
	or a, [hl]
	ld [wPalettes + _pal * 2], a
	inc h
	ld a, [bc]
	or a, [hl]
	ld [wPalettes + _pal * 2 + 1], a
	dec h
DEF _pal += 1
ENDR
	; Color 68 swaps the +1 (G) and +2 (B) offsets relative to colors 0..67; preserved verbatim.
	ldh a, [hFadeLevel]
	ld c, a
	ld a, [wExpandedRoomColors + 68 * 3]
	add a, c
	ld e, a
	ld a, [wExpandedRoomColors + 68 * 3 + 1]
	add a, c
	ld l, a
	ld a, [wExpandedRoomColors + 68 * 3 + 2]
	add a, c
	ld c, a
	ld a, [de]
	or a, [hl]
	ld [wPalettes + 68 * 2], a
	inc h
	ld a, [bc]
	or a, [hl]
	ld [wPalettes + 68 * 2 + 1], a
	ret
