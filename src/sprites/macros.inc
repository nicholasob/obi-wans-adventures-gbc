IF !DEF(SPRITE_MACROS_INC)
DEF SPRITE_MACROS_INC EQU 1

; Start a sprite frame with \1 8x8 OAM pieces (0..40). Read by ExpandDrawRecord.
MACRO sprite_frame
	db \1
ENDM

; One 8x8 OAM piece: signed Y and X pixel offsets from the object's screen anchor
; (stored biased by -$30 in Y and -$2c in X because the draw list adds +$40/+$34
; while hardware OAM subtracts $10/$08), and tile index into SpriteTilePool (0c:4000..19:7c7f).
; RunFrames decodes ROM bank = (low byte & $0f) + BANK(SpriteTilePool) and GDMA source address.
MACRO sprite_piece
	db ((\1) - $30) & $ff, ((\2) - $2c) & $ff
	db LOW($4000 + ((\3) % 1024) * 16) | ((\3) / 1024)
	db HIGH($4000 + ((\3) % 1024) * 16)
ENDM

; Per-scanline OBJ0 raster palette span placed immediately before a frame label.
; Arguments: signed scanline Y offset, followed by one palette-table index byte per scanline
; (indexes bank 03 table at $7000..$7e00). Emits the index bytes, then count and Y offset;
; read backwards from the frame pointer by PrepareRasterPaletteSpan.
MACRO raster_span
	REDEF _raster_yoff EQU \1
	SHIFT
	REDEF _raster_count EQU _NARG
	REPT _raster_count
		db \1
		SHIFT
	ENDR
	db _raster_count, (_raster_yoff) & $ff
ENDM

ENDC
