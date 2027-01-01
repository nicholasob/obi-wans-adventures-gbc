; Intro sequence raster pictures (8 pictures, referenced by IntroPictureSequence in bank 00).
; Each picture has a raster palette stream (*Colors) and a header + packed attr/tiles block (*Image).
; === Intro frame 1: close-up of Obi-Wan Kenobi in the Theed generator room (20x10 tiles; IntroPictureSequence[0]) ===
SECTION "PicIntroObiWanCloseUpColors", ROMX[$5954], BANK[$1a]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicIntroObiWanCloseUpColors:
	INCBIN "assets/pictures/intro_obiwan_closeup_colors.bin"

SECTION "PicIntroObiWanCloseUpImage", ROMX[$64b0], BANK[$1a]
; Raster image: 12-byte header, packed BG attributes (112 bytes; unpacked 200 bytes), and packed 2bpp tiles (2969 bytes; unpacked 3200 bytes).
PicIntroObiWanCloseUpImage:
	raster_header 20, 10, $98a7
	INCBIN "gen/pictures/intro_obiwan_closeup_attr.bin.lz"
	INCBIN "gen/pictures/intro_obiwan_closeup_tiles.2bpp.lz"

; === Intro frame 2: Qui-Gon Jinn and Obi-Wan Kenobi in hooded cloaks (20x10 tiles; IntroPictureSequence[1]) ===
SECTION "PicIntroJediCloakedColors", ROMX[$70c5], BANK[$1a]
; Raster palette stream (2828 bytes: 64-byte initial palette + 79 scanline update groups).
PicIntroJediCloakedColors:
	INCBIN "assets/pictures/intro_jedi_cloaked_colors.bin"

SECTION "PicIntroJediCloakedImage", ROMX[$4000], BANK[$1b]
; Raster image: 12-byte header, packed BG attributes (145 bytes; unpacked 200 bytes), and packed 2bpp tiles (2583 bytes; unpacked 3200 bytes).
PicIntroJediCloakedImage:
	raster_header 20, 10, $8421
	INCBIN "gen/pictures/intro_jedi_cloaked_attr.bin.lz"
	INCBIN "gen/pictures/intro_jedi_cloaked_tiles.2bpp.lz"

; === Intro frame 3: Jar Jar Binks gesturing with Obi-Wan behind him (20x10 tiles; IntroPictureSequence[2]) ===
SECTION "PicIntroJarJarAndObiWanColors", ROMX[$4ab4], BANK[$1b]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicIntroJarJarAndObiWanColors:
	INCBIN "assets/pictures/intro_jarjar_obiwan_colors.bin"

SECTION "PicIntroJarJarAndObiWanImage", ROMX[$5610], BANK[$1b]
; Raster image: 12-byte header, packed BG attributes (142 bytes; unpacked 200 bytes), and packed 2bpp tiles (3055 bytes; unpacked 3200 bytes).
PicIntroJarJarAndObiWanImage:
	raster_header 20, 10, $994a
	INCBIN "gen/pictures/intro_jarjar_obiwan_attr.bin.lz"
	INCBIN "gen/pictures/intro_jarjar_obiwan_tiles.2bpp.lz"

; === Intro frame 4: Droidekas facing the Jedi in a Trade Federation corridor (20x10 tiles; IntroPictureSequence[3]) ===
SECTION "PicIntroDroidekasColors", ROMX[$6299], BANK[$1b]
; Raster palette stream (2900 bytes: 64-byte initial palette + 79 scanline update groups).
PicIntroDroidekasColors:
	INCBIN "assets/pictures/intro_droidekas_colors.bin"

SECTION "PicIntroDroidekasImage", ROMX[$6ded], BANK[$1b]
; Raster image: 12-byte header, packed BG attributes (118 bytes; unpacked 200 bytes), and packed 2bpp tiles (3133 bytes; unpacked 3200 bytes).
PicIntroDroidekasImage:
	raster_header 20, 10, $d2b1
	INCBIN "gen/pictures/intro_droidekas_attr.bin.lz"
	INCBIN "gen/pictures/intro_droidekas_tiles.2bpp.lz"

; === Intro frame 5: Obi-Wan fighting Battle Droids with his lightsaber (20x10 tiles; IntroPictureSequence[4]) ===
SECTION "PicIntroBattleDroidsColors", ROMX[$4000], BANK[$1c]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicIntroBattleDroidsColors:
	INCBIN "assets/pictures/intro_battle_droids_colors.bin"

SECTION "PicIntroBattleDroidsImage", ROMX[$4b5c], BANK[$1c]
; Raster image: 12-byte header, packed BG attributes (133 bytes; unpacked 200 bytes), and packed 2bpp tiles (3015 bytes; unpacked 3200 bytes).
PicIntroBattleDroidsImage:
	raster_header 20, 10, $c2b5
	INCBIN "gen/pictures/intro_battle_droids_attr.bin.lz"
	INCBIN "gen/pictures/intro_battle_droids_tiles.2bpp.lz"

; === Intro frame 6: Qui-Gon and Obi-Wan facing Darth Maul across the generator doorway (20x10 tiles; IntroPictureSequence[5]) ===
SECTION "PicIntroMaulStandoffColors", ROMX[$57b4], BANK[$1c]
; Raster palette stream (2604 bytes: 64-byte initial palette + 79 scanline update groups).
PicIntroMaulStandoffColors:
	INCBIN "assets/pictures/intro_maul_standoff_colors.bin"

SECTION "PicIntroMaulStandoffImage", ROMX[$61e0], BANK[$1c]
; Raster image: 12-byte header, packed BG attributes (111 bytes; unpacked 200 bytes), and packed 2bpp tiles (2286 bytes; unpacked 3200 bytes).
PicIntroMaulStandoffImage:
	raster_header 20, 10, $9908
	INCBIN "gen/pictures/intro_maul_standoff_attr.bin.lz"
	INCBIN "gen/pictures/intro_maul_standoff_tiles.2bpp.lz"

; === Intro frame 7: Obi-Wan clinging to a nozzle inside the Theed reactor shaft (20x10 tiles; IntroPictureSequence[6]) ===
SECTION "PicIntroReactorShaftColors", ROMX[$6b49], BANK[$1c]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicIntroReactorShaftColors:
	INCBIN "assets/pictures/intro_reactor_shaft_colors.bin"

SECTION "PicIntroReactorShaftImage", ROMX[$4000], BANK[$1d]
; Raster image: 12-byte header, packed BG attributes (113 bytes; unpacked 200 bytes), and packed 2bpp tiles (3161 bytes; unpacked 3200 bytes).
PicIntroReactorShaftImage:
	raster_header 20, 10, $b5f0
	INCBIN "gen/pictures/intro_reactor_shaft_attr.bin.lz"
	INCBIN "gen/pictures/intro_reactor_shaft_tiles.2bpp.lz"

; === Intro frame 8: Obi-Wan dueling Darth Maul with lightsabers locked (20x10 tiles; IntroPictureSequence[7]) ===
SECTION "PicIntroMaulDuelColors", ROMX[$4cd6], BANK[$1d]
; Raster palette stream (2900 bytes: 64-byte initial palette + 79 scanline update groups).
PicIntroMaulDuelColors:
	INCBIN "assets/pictures/intro_maul_duel_colors.bin"

SECTION "PicIntroMaulDuelImage", ROMX[$582a], BANK[$1d]
; Raster image: 12-byte header, packed BG attributes (121 bytes; unpacked 200 bytes), and packed 2bpp tiles (2952 bytes; unpacked 3200 bytes).
PicIntroMaulDuelImage:
	raster_header 20, 10, $4233
	INCBIN "gen/pictures/intro_maul_duel_attr.bin.lz"
	INCBIN "gen/pictures/intro_maul_duel_tiles.2bpp.lz"

