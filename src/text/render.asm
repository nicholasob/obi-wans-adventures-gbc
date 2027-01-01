; Four-color BGR555 palette loaded into BG palette 7 (slot $1c, 4 colors) for text overlays.
; Color 0 black, color 1 mid-gray, color 2 white, color 3 black.
TextBoxPalette:
	from_rom 3c:734a
	dw ?*4 ; constant, BGR555 colors

; Measure the pixel width of one text line starting at HL (in bank wTextScriptBank).
; Stops at any byte < $20 (e.g. $00 newline/end). Returns width in C.
; Characters >= $c0 (dynamic password slots) are counted as 6 pixels wide.
MeasureTextLineWidth:
	ld c, $00
.loop:
	call ReadTextScriptByte
	inc hl
	sub a, $20
	ret c
	cp a, $a0
	jr c, .lookupWidth
	ld a, c
	add a, $06
	ld c, a
	jr .loop

.lookupWidth:
	add a, LOW(TextCharWidths)
	ld e, a
	ld d, HIGH(TextCharWidths)
	jr nc, .noCarry
	inc d
.noCarry:
	ld a, [de]
	add a, c
	ld c, a
	jr .loop

; Render a null-terminated text script at HL (in bank wTextScriptBank) into 2bpp VRAM tiles
; starting at DE (initially VRAM bank 1, wrapping from $9000 to $8000 in VRAM bank 0).
; B is the starting pixel bit-offset (0..7) within the first tile.
; Control bytes:
;   $00       end of line; a second $00 ends the script
;   $ff       5-language pointer table (EN, ES, IT, DE, FR) indexed by wLanguage, in bank wLanguageBank
;   $40 ('@') center the rest of the line within wTextBoxWidthPx pixels
;   $7b ('{') right-align the rest of the line within wTextBoxWidthPx pixels
;   $7c ('|') advance cursor by 2 pixels
;   $23 ('#') advance cursor by 3 pixels
;   $c0..$c4  substitute byte from password buffer wPasswordChars
;   $20 (' ') word-wrap to the next line if the following word reaches pixel $9a
RenderTextScript:
	call ReadTextScriptByte
	or a, a
	jp z, EndTextScript
	cp a, $ff
	jr nz, .renderLine
	inc hl
	push bc
	push hl
	ld a, [wTextScriptBank]
	push af
	ld a, [wLanguage]
	add a, a
	add a, l
	ld l, a
	jr nc, .langNoCarry
	inc h
.langNoCarry:
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, [wLanguageBank]
	ld [wTextScriptBank], a
	call RenderTextScript
	pop af
	ld [wTextScriptBank], a
	pop hl
	ld bc, $000a
	add hl, bc
	pop bc
	jr RenderTextScript

.renderLine:
	push de
	push bc
	ld a, b
	ld [hObjX], a ; tracks line X position in pixels during rendering
	call ReadTextScriptByte
	inc hl
.nextChar:
	cp a, '\{'
	jr nz, .checkCenter
	push hl
	push de
	call MeasureTextLineWidth
	ld a, [wTextBoxWidthPx]
	sub a, b
	dec a
	sub a, c
	jr .applyAlign

.checkCenter:
	cp a, '@'
	jr nz, .drawChar
	push hl
	push de
	call MeasureTextLineWidth
	ld a, [wTextBoxWidthPx]
	sub a, b
	sub a, b
	sub a, c
	rra ; divide remaining space by 2 (keeps original carry behavior)
.applyAlign:
	ld c, a
	and a, $07
	add a, b
	ld b, a
	pop de
	pop hl
	cp a, $08
	jr c, .alignSkipTiles
	and a, $07
	ld b, a
	ld a, e
	add a, $10
	ld e, a
	jr nc, .alignSkipTiles
	inc d
	bit 4, d
	jr z, .alignSkipTiles
	res 4, d
	xor a, a
	ldh [rVBK], a
.alignSkipTiles:
	ld a, c
	and a, $f8
	add a, a
	add a, e
	ld e, a
	jr nc, .alignReadNext
	inc d
	bit 4, d
	jr z, .alignReadNext
	xor a, a
	ldh [rVBK], a
	res 4, d
.alignReadNext:
	call ReadTextScriptByte
	inc hl
.drawChar:
	push hl
	cp a, '|'
	jr nz, .checkAdvance3
	ld a, b
	add a, $02
	jr .applySmallAdvance

.checkAdvance3:
	cp a, '#'
	jr nz, .checkDynamicChar
	ld a, b
	add a, $03
.applySmallAdvance:
	and a, $07
	ld b, a
	cp a, $03
	jr nc, .charDone
	ld a, e
	add a, $10
	ld e, a
	jr nc, .charDone
	inc d
	bit 4, d
	jr z, .charDone
	xor a, a
	ldh [rVBK], a
	res 4, d
.charDone:
	jp .continueLine

.checkDynamicChar:
	cp a, $c0
	jr c, .checkSpace
	; $c0 + $ff wraps to $bf = LOW(wPasswordChars), indexing the 5-byte password buffer.
	add a, $ff
	ld l, a
	ld h, HIGH(wPasswordChars)
	ld a, [hl]
.checkSpace:
	sub a, $20
	jr nz, .blitGlyph
	; Look ahead to the next space or control char; wrap the line if the word exceeds $9a px.
	push hl
	push de
	ld a, [hObjX]
	ld c, a
.scanWord:
	call ReadTextScriptByte
	inc hl
	sub a, $20
	jr c, .wordFits
	jr z, .wordFits
	cp a, $60
	jr c, .wordCharWidth
	ld a, $06
	jr .addWordWidth

.wordCharWidth:
	add a, LOW(TextCharWidths)
	ld e, a
	ld d, HIGH(TextCharWidths)
	jr nc, .wordWidthNoCarry
	inc d
.wordWidthNoCarry:
	ld a, [de]
.addWordWidth:
	add a, c
	ld c, a
	cp a, $9a
	jr c, .scanWord
	pop de
	pop hl
	pop hl
	jp .nextLine

.wordFits:
	pop de
	pop hl
	xor a, a
.blitGlyph:
	push af
	swap a
	ld c, a
	and a, $f0
	ld l, a
	ld a, c
	and a, $0f
	add a, HIGH(TextFontTiles)
	ld h, a
	ld a, l
	add a, LOW(TextFontTiles)
	ld l, a
	jr nc, .glyphPtrReady
	inc h
.glyphPtrReady:
	ld c, $10
.blitRow:
	ld a, [hl+]
	push hl
	ld l, a
	xor a, a
	cp a, b
	jr z, .shifted
	ld h, b
.shiftRight:
	srl l
	rra
	dec h
	jr nz, .shiftRight
.shifted:
	ld h, a
.waitStatLeft:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitStatLeft
	ld a, [de]
	xor a, l
	ld [de], a
	push de
	ld a, e
	add a, $10
	ld e, a
	jr nc, .writeRightNoWrap
	inc d
	bit 4, d
	jr z, .writeRightNoWrap
	xor a, a
	ldh [rVBK], a
	res 4, d
.waitStatRightWrap:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitStatRightWrap
	ld a, [de]
	xor a, h
	ld [de], a
	ld a, $01
	ldh [rVBK], a
	jr .rowDone

.writeRightNoWrap:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .writeRightNoWrap
	ld a, [de]
	xor a, h
	ld [de], a
.rowDone:
	pop de
	pop hl
	inc de
	dec c
	jr nz, .blitRow
	bit 4, d
	jr z, .advanceCursor
	xor a, a
	ldh [rVBK], a
	res 4, d
.advanceCursor:
	pop af
	add a, LOW(TextCharWidths)
	ld l, a
	ld h, HIGH(TextCharWidths)
	jr nc, .widthPtrReady
	inc h
.widthPtrReady:
	ld a, [hObjX]
	add a, [hl]
	ld [hObjX], a
	ld a, b
	add a, [hl]
	and a, $07
	ld b, a
	cp a, [hl]
	jr c, .continueLine
	ld a, e
	sub a, $10
	ld e, a
	jr nc, .continueLine
	dec d
	bit 7, d
	jr nz, .continueLine
	ld d, $8f ; constant, VRAM bank 0 high byte ($8fxx) when backtracking below $8000
	xor a, a
	ldh [rVBK], a
.continueLine:
	pop hl
	call ReadTextScriptByte
	inc hl
	or a, a
	jp nz, .nextChar
.nextLine:
	pop bc
	pop de
	ld a, [wTextRowStride]
	add a, e
	ld e, a
	ld a, [wTextRowStrideHi]
	adc a, d
	ld d, a
	cp a, $90
	jp c, RenderTextScript
	xor a, a
	ldh [rVBK], a
	res 4, d
	jp RenderTextScript

; Advance HL past the terminating $00 of a text script and return.
EndTextScript:
	inc hl
	ret
