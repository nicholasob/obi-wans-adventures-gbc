INCLUDE "common.inc"

SECTION "bank3c", ROMX[$4000], BANK[$3c]
; Text strings (English and French), cutscene/menu scripts, DMG error screen,
; proportional 2bpp font tiles, and character width table for bank 3c.
INCLUDE "text.inc"
INCLUDE "text/en.asm"
INCLUDE "text/fr.asm"
INCLUDE "text/scripts.asm"
INCLUDE "menu/color_only.asm"
INCLUDE "text/font.asm"
INCLUDE "text/render.asm"
INCLUDE "text/cutscenes.asm"
