; Copy B x C tile indices from HL to BG tilemap at DE during VRAM-accessible STAT mode.
CopyTileMapRows:
	push bc
	push de
.waitAccess:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitAccess
.waitHBlank:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitHBlank
	ld a, [hl+]
	ld [de], a
	dec b
	jr z, .nextRow
	inc e
	ld a, [hl+]
	ld [de], a
	dec b
	jr z, .nextRow
	inc e
	ld a, [hl+]
	ld [de], a
	dec b
	jr z, .nextRow
	inc e
	ld a, [hl+]
	ld [de], a
	dec b
	jr z, .nextRow
	inc e
	jr .waitAccess

.nextRow:
	pop de
	ld a, e
	add a, $20
	ld e, a
	ld a, d
	adc a, $00
	ld d, a
	pop bc
	dec c
	jr nz, CopyTileMapRows
	ret
	ds 5, 0 ; alignment padding to 3c:6b10

; Proportional 2bpp font glyphs, 16 bytes per character starting at ASCII $20 (space).
; Codes $20..$99 are present; the trailing 2 slots ($9a-$9b) are zero padding.
TextFontTiles:
	INCBIN "gen/tiles/font.2bpp"

; Pixel advance width for each glyph in TextFontTiles (codes $20..$99, 122 bytes).
TextCharWidths:
	from_rom 3c:72d0
	db ?*16 ;  !"#$%&'()*+,-./
	db ?*16 ; 0123456789:;<=>?
	db ?*16 ; @ABCDEFGHIJKLMNO
	db ?*16 ; PQRSTUVWXYZ[\]^_
	db ?*16 ; `abcdefghijklmno
	db ?*16 ; pqrstuvwxyz{|}~.
	db ?*16 ; ................
	db ?*10 ; ..........

; Text script renderer, cutscene script interpreter, and level intro/outro tables for bank 3c.
