; Opening logos, title logo, and main menu raster pictures (5 pictures).
; Each picture has a raster palette stream (*Colors) and a header + packed attr/tiles block (*Image).
; === LucasArts logo on white background (20x18 tiles; OpeningPictureSequence[0]) ===
SECTION "PicLogoLucasArtsColors", ROMX[$5db2], BANK[$1e]
; Raster palette stream (4036 bytes: 64-byte initial palette + 143 scanline update groups).
PicLogoLucasArtsColors:
	INCBIN "assets/pictures/logo_lucasarts_colors.bin"

SECTION "PicLogoLucasArtsImage", ROMX[$76a5], BANK[$1c]
; Raster image: 12-byte header, packed BG attributes (163 bytes; unpacked 360 bytes), and packed 2bpp tiles (1425 bytes; unpacked 5760 bytes).
PicLogoLucasArtsImage:
	raster_header 20, 18, $ca76
	INCBIN "gen/pictures/logo_lucasarts_attr.bin.lz"
	INCBIN "gen/pictures/logo_lucasarts_tiles.2bpp.lz"

; === THQ logo on black background (18x4 tiles; OpeningPictureSequence[1]) ===
SECTION "PicLogoThqColors", ROMX[$7bd1], BANK[$1a]
; Raster palette stream (844 bytes: 64-byte initial palette + 31 scanline update groups).
PicLogoThqColors:
	INCBIN "assets/pictures/logo_thq_colors.bin"

SECTION "PicLogoThqImage", ROMX[$7aac], BANK[$1b]
; Raster image: 12-byte header, packed BG attributes (47 bytes; unpacked 72 bytes), and packed 2bpp tiles (550 bytes; unpacked 1152 bytes).
PicLogoThqImage:
	raster_header 18, 4, $cccc
	INCBIN "gen/pictures/logo_thq_attr.bin.lz"
	INCBIN "gen/pictures/logo_thq_tiles.2bpp.lz"

; === HotGen Studios logo on white background (20x18 tiles; OpeningPictureSequence[2]) ===
SECTION "PicLogoHotGenColors", ROMX[$6d76], BANK[$1e]
; Raster palette stream (3820 bytes: 64-byte initial palette + 143 scanline update groups).
PicLogoHotGenColors:
	INCBIN "assets/pictures/logo_hotgen_colors.bin"

SECTION "PicLogoHotGenImage", ROMX[$4000], BANK[$1f]
; Raster image: 12-byte header, packed BG attributes (192 bytes; unpacked 360 bytes), and packed 2bpp tiles (2031 bytes; unpacked 5760 bytes).
PicLogoHotGenImage:
	raster_header 20, 18, $bdfc
	INCBIN "gen/pictures/logo_hotgen_attr.bin.lz"
	INCBIN "gen/pictures/logo_hotgen_tiles.2bpp.lz"

; === Star Wars Episode I: Obi-Wan's Adventures title logo (20x7 tiles; TitleScreenScript) ===
SECTION "PicTitleLogoColors", ROMX[$754d], BANK[$28]
; Raster palette stream (2004 bytes: 64-byte initial palette + 55 scanline update groups).
PicTitleLogoColors:
	INCBIN "assets/pictures/title_logo_colors.bin"

SECTION "PicTitleLogoImage", ROMX[$4cac], BANK[$2a]
; Raster image: 12-byte header, packed BG attributes (115 bytes; unpacked 140 bytes), and packed 2bpp tiles (1873 bytes; unpacked 2240 bytes).
PicTitleLogoImage:
	raster_header 20, 7, $0426
	INCBIN "gen/pictures/title_logo_attr.bin.lz"
	INCBIN "gen/pictures/title_logo_tiles.2bpp.lz"

; === Main menu background with title logo, Obi-Wan portrait, and menu box (20x18 tiles; MainMenuPicture, via MainMenuBgHeader) ===
SECTION "PicMainMenuColors", ROMX[$4000], BANK[$1a]
; Raster palette stream (3260 bytes: 64-byte initial palette + 143 scanline update groups).
PicMainMenuColors:
	INCBIN "assets/pictures/main_menu_colors.bin"

SECTION "PicMainMenuImage", ROMX[$4cbc], BANK[$1a]
; Raster image: 12-byte header, packed BG attributes (182 bytes; unpacked 360 bytes), and packed 2bpp tiles (3030 bytes; unpacked 5760 bytes).
PicMainMenuImage:
	raster_header 20, 18, $cccc
	INCBIN "gen/pictures/main_menu_attr.bin.lz"
	INCBIN "gen/pictures/main_menu_tiles.2bpp.lz"

