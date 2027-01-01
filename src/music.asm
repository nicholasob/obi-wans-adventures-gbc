INCLUDE "common.inc"
INCLUDE "music/macros.inc"

; The first nine music tracks. The other seven are in front of the level descriptors in bank 3f.
; TrackDirectory in bank 3d lists all of them. The last 16 bytes of this bank are empty.
SECTION "bank3e", ROMX[$4000], BANK[$3e]
INCLUDE "music/level2.asm"
INCLUDE "music/level1.asm"
INCLUDE "music/level9.asm"
INCLUDE "music/level8.asm"
INCLUDE "music/locked_view.asm"
INCLUDE "music/level7.asm"
INCLUDE "music/intro.asm"
INCLUDE "music/level5.asm"
INCLUDE "music/level4.asm"
