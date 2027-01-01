; Status, game over, level complete, and ending credits raster pictures (8 pictures).
; Each picture has a raster palette stream (*Colors) and a header + packed attr/tiles block (*Image).
; === Fall death screen: Obi-Wan falling into a dark blue abyss (20x16 tiles; FallDeathPicture, via FallDeathState) ===
SECTION "PicObiWanFallingColors", ROMX[$6437], BANK[$1d]
; Raster palette stream (3836 bytes: 64-byte initial palette + 127 scanline update groups).
PicObiWanFallingColors:
	INCBIN "assets/pictures/obiwan_falling_colors.bin"

SECTION "PicObiWanFallingImage", ROMX[$4000], BANK[$1e]
; Raster image: 12-byte header, packed BG attributes (195 bytes; unpacked 320 bytes), and packed 2bpp tiles (4151 bytes; unpacked 5120 bytes).
PicObiWanFallingImage:
	raster_header 20, 16, $8400
	INCBIN "gen/pictures/obiwan_falling_attr.bin.lz"
	INCBIN "gen/pictures/obiwan_falling_tiles.2bpp.lz"

; === Unreferenced byte-identical duplicate of PicEndingNabooParade (Naboo victory parade) (20x10 tiles; UnusedCreditsPicture) ===
SECTION "PicUnusedNabooParadeColors", ROMX[$7333], BANK[$1d]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicUnusedNabooParadeColors:
	INCBIN "assets/pictures/unused_naboo_parade_colors.bin"

SECTION "PicUnusedNabooParadeImage", ROMX[$5106], BANK[$1e]
; Raster image: 12-byte header, packed BG attributes (114 bytes; unpacked 200 bytes), and packed 2bpp tiles (3118 bytes; unpacked 3200 bytes).
PicUnusedNabooParadeImage:
	raster_header 20, 10, $25b0
	INCBIN "gen/pictures/unused_naboo_parade_attr.bin.lz"
	INCBIN "gen/pictures/unused_naboo_parade_tiles.2bpp.lz"

; === English mission failed banner: red MISSION FAILED text (16x4 tiles; CiviliansKilledEnScript) ===
SECTION "PicMissionFailedBannerColors", ROMX[$7c62], BANK[$1e]
; Raster palette stream (900 bytes: 64-byte initial palette + 31 scanline update groups).
PicMissionFailedBannerColors:
	INCBIN "assets/pictures/mission_failed_banner_colors.bin"

SECTION "PicMissionFailedBannerImage", ROMX[$7995], BANK[$20]
; Raster image: 12-byte header, packed BG attributes (61 bytes; unpacked 64 bytes), and packed 2bpp tiles (754 bytes; unpacked 1024 bytes).
PicMissionFailedBannerImage:
	raster_header 16, 4, $8002
	INCBIN "gen/pictures/mission_failed_banner_attr.bin.lz"
	INCBIN "gen/pictures/mission_failed_banner_tiles.2bpp.lz"

; === Game over screen (English/Italian): Darth Maul in shadow with GAME OVER text (20x16 tiles; GameOverEnItScript) ===
SECTION "PicGameOverWithTextColors", ROMX[$607c], BANK[$28]
; Raster palette stream (3196 bytes: 64-byte initial palette + 127 scanline update groups).
PicGameOverWithTextColors:
	INCBIN "assets/pictures/game_over_en_it_colors.bin"

SECTION "PicGameOverWithTextImage", ROMX[$6cf8], BANK[$28]
; Raster image: 12-byte header, packed BG attributes (221 bytes; unpacked 320 bytes), and packed 2bpp tiles (1900 bytes; unpacked 5120 bytes).
PicGameOverWithTextImage:
	raster_header 20, 16, $8002
	INCBIN "gen/pictures/game_over_en_it_attr.bin.lz"
	INCBIN "gen/pictures/game_over_en_it_tiles.2bpp.lz"

; === Game over screen (Spanish/German/French): Darth Maul in shadow without text (20x13 tiles; GameOverOtherLangScript) ===
SECTION "PicGameOverBlankColors", ROMX[$7a48], BANK[$21]
; Raster palette stream (1452 bytes: 64-byte initial palette + 103 scanline update groups).
PicGameOverBlankColors:
	INCBIN "assets/pictures/game_over_blank_colors.bin"

SECTION "PicGameOverBlankImage", ROMX[$7a6c], BANK[$22]
; Raster image: 12-byte header, packed BG attributes (176 bytes; unpacked 260 bytes), and packed 2bpp tiles (1165 bytes; unpacked 4160 bytes).
PicGameOverBlankImage:
	raster_header 20, 13, $cccc
	INCBIN "gen/pictures/game_over_blank_attr.bin.lz"
	INCBIN "gen/pictures/game_over_blank_tiles.2bpp.lz"

; === Level complete screen (English): Obi-Wan with lightsaber and LEVEL COMPLETE text (20x14 tiles; LevelCompleteEnScript) ===
SECTION "PicLevelCompleteWithTextColors", ROMX[$4000], BANK[$29]
; Raster palette stream (3404 bytes: 64-byte initial palette + 111 scanline update groups).
PicLevelCompleteWithTextColors:
	INCBIN "assets/pictures/level_complete_en_colors.bin"

SECTION "PicLevelCompleteWithTextImage", ROMX[$4d4c], BANK[$29]
; Raster image: 12-byte header, packed BG attributes (140 bytes; unpacked 280 bytes), and packed 2bpp tiles (3235 bytes; unpacked 4480 bytes).
PicLevelCompleteWithTextImage:
	raster_header 20, 14, $0000
	INCBIN "gen/pictures/level_complete_en_attr.bin.lz"
	INCBIN "gen/pictures/level_complete_en_tiles.2bpp.lz"

; === Level complete screen (other languages): Obi-Wan with lightsaber without text (20x15 tiles; LevelCompleteOtherLangScript) ===
SECTION "PicLevelCompleteBlankColors", ROMX[$5a87], BANK[$29]
; Raster palette stream (2788 bytes: 64-byte initial palette + 119 scanline update groups).
PicLevelCompleteBlankColors:
	INCBIN "assets/pictures/level_complete_blank_colors.bin"

SECTION "PicLevelCompleteBlankImage", ROMX[$656b], BANK[$29]
; Raster image: 12-byte header, packed BG attributes (149 bytes; unpacked 300 bytes), and packed 2bpp tiles (3487 bytes; unpacked 4800 bytes).
PicLevelCompleteBlankImage:
	raster_header 20, 15, $0421
	INCBIN "gen/pictures/level_complete_blank_attr.bin.lz"
	INCBIN "gen/pictures/level_complete_blank_tiles.2bpp.lz"

; === Ending credits picture: Naboo victory parade in Theed (20x10 tiles; CreditsScript) ===
SECTION "PicEndingNabooParadeColors", ROMX[$73ab], BANK[$29]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicEndingNabooParadeColors:
	INCBIN "assets/pictures/ending_naboo_parade_colors.bin"

SECTION "PicEndingNabooParadeImage", ROMX[$4000], BANK[$2a]
; Raster image: 12-byte header, packed BG attributes (114 bytes; unpacked 200 bytes), and packed 2bpp tiles (3118 bytes; unpacked 3200 bytes).
PicEndingNabooParadeImage:
	raster_header 20, 10, $25b0
	INCBIN "gen/pictures/ending_naboo_parade_attr.bin.lz"
	INCBIN "gen/pictures/ending_naboo_parade_tiles.2bpp.lz"

