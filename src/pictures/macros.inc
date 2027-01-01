IF !DEF(PICTURE_MACROS_INC)
DEF PICTURE_MACROS_INC EQU 1

; 12-byte HiColor raster image header read by ReadRasterImageHeader
; and LoadRasterImage:
;   +0      width in 8x8 tiles (wMapRowWidthTiles)
;   +1      height in 8x8 tiles (wRasterHeightTiles; * 8 -> wRasterHeightPixels)
;   +2..3   primary palette command slot count = (height * 8 - 1) * 4 (wRasterCommandCount)
;   +4..5   secondary palette command slot count (wRasterSecondaryCount; always 0 in all 45 pictures)
;   +6..7   secondary palette stream offset (wRasterSecondaryOffset; unused when count is 0)
;   +8      secondary palette switch scanline (wRasterStreamSwitchLine; always $ff, disabled)
;   +9..10  tile count = width * height (wRasterTileCount; sequential unique tiles, < 384, VRAM bank 0)
;   +11     relative scanline to clear LCDC bit 4 ($8000 -> $8800 tile data mode, wRasterStatHandler.checkTileLine):
;           (height - 12) * 8 + 1 when tile count >= 256, else $ff
;
; Immediately after the header sit two LZSS streams unpacked by LoadRasterImage:
;   1. BG map palette attributes (width * height bytes, values 0..7) -> VRAM bank 1
;   2. 2bpp tiles (width * height * 16 bytes, row-major) -> VRAM bank 0 ending at $9800
;
; Each picture is paired with a raw HiColor raster palette stream (*_colors.bin),
; read by RasterStatHandlerTemplate, FinishRasterFade.scanlineUpdate,
; and BuildFadedRasterFrame:
;   - Initial 64 bytes: 32 little-endian BGR555 words (8 BG palettes for scanline 0)
;   - (height * 8 - 1) scanline update groups of 4 slots (scanlines 1..height*8-1):
;       slot 1: control byte = rBGPI ($80 | pal*8) or 0 to end scanline
;       slot 2: control byte = rBGPI or 0 to end scanline
;       slot 3: control byte = slot2_bgpi XOR rBGPI (equal to slot2_bgpi to end)
;       slot 4: control byte = slot3_bgpi XOR rBGPI (equal to slot3_bgpi to end)
;     Each active slot is followed by 4 little-endian BGR555 words (8 bytes).
;     Unused trailing slots in a group are padded with control bytes (0 after a 0).
;
; Arguments:
;   \1 = width in tiles
;   \2 = height in tiles
;   \3 = unused secondary palette offset word preserved from the original header
MACRO raster_header
	db \1, \2
	dw ((\2) * 8 - 1) * 4
	dw 0, \3
	db $ff
	dw (\1) * (\2)
IF (\1) * (\2) >= 256
	db ((\2) - 12) * 8 + 1
ELSE
	db $ff
ENDC
ENDM

ENDC
