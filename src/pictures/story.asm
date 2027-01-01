; Story cutscene raster pictures for Levels 1-9 (24 pictures, referenced by CMD_PIC in bank 3c).
; Each picture has a raster palette stream (*Colors) and a header + packed attr/tiles block (*Image).
; === Level 1 title card: Trade Federation ships in space (20x10 tiles; Level1IntroScript) ===
SECTION "PicTradeFedBattleshipColors", ROMX[$48bb], BANK[$1f]
; Raster palette stream (2364 bytes: 64-byte initial palette + 79 scanline update groups).
PicTradeFedBattleshipColors:
	INCBIN "assets/pictures/l1_trade_fed_battleship_colors.bin"

SECTION "PicTradeFedBattleshipImage", ROMX[$51f7], BANK[$1f]
; Raster image: 12-byte header, packed BG attributes (170 bytes; unpacked 200 bytes), and packed 2bpp tiles (3103 bytes; unpacked 3200 bytes).
PicTradeFedBattleshipImage:
	raster_header 20, 10, $0820
	INCBIN "gen/pictures/l1_trade_fed_battleship_attr.bin.lz"
	INCBIN "gen/pictures/l1_trade_fed_battleship_tiles.2bpp.lz"

; === Level 1 intro: Obi-Wan standing by the Trade Federation conference room window (20x10 tiles; Level1IntroScript) ===
SECTION "PicConferenceRoomWindowColors", ROMX[$5ecc], BANK[$1f]
; Raster palette stream (2892 bytes: 64-byte initial palette + 79 scanline update groups).
PicConferenceRoomWindowColors:
	INCBIN "assets/pictures/l1_conference_window_colors.bin"

SECTION "PicConferenceRoomWindowImage", ROMX[$6a18], BANK[$1f]
; Raster image: 12-byte header, packed BG attributes (142 bytes; unpacked 200 bytes), and packed 2bpp tiles (2735 bytes; unpacked 3200 bytes).
PicConferenceRoomWindowImage:
	raster_header 20, 10, $18e5
	INCBIN "gen/pictures/l1_conference_window_attr.bin.lz"
	INCBIN "gen/pictures/l1_conference_window_tiles.2bpp.lz"

; === Level 1 intro: Qui-Gon and Obi-Wan igniting lightsabers in the gas-filled room (20x10 tiles; Level1IntroScript) ===
SECTION "PicConferenceRoomAmbushColors", ROMX[$4000], BANK[$20]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicConferenceRoomAmbushColors:
	INCBIN "assets/pictures/l1_conference_ambush_colors.bin"

SECTION "PicConferenceRoomAmbushImage", ROMX[$4b5c], BANK[$20]
; Raster image: 12-byte header, packed BG attributes (115 bytes; unpacked 200 bytes), and packed 2bpp tiles (2691 bytes; unpacked 3200 bytes).
PicConferenceRoomAmbushImage:
	raster_header 20, 10, $b211
	INCBIN "gen/pictures/l1_conference_ambush_attr.bin.lz"
	INCBIN "gen/pictures/l1_conference_ambush_tiles.2bpp.lz"

; === Level 1 intro: Battle Droids waiting outside the smoke-filled conference doorway (20x10 tiles; Level1IntroScript) ===
SECTION "PicDroidsAtDoorwayColors", ROMX[$565e], BANK[$20]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicDroidsAtDoorwayColors:
	INCBIN "assets/pictures/l1_droids_at_doorway_colors.bin"

SECTION "PicDroidsAtDoorwayImage", ROMX[$61ba], BANK[$20]
; Raster image: 12-byte header, packed BG attributes (120 bytes; unpacked 200 bytes), and packed 2bpp tiles (3067 bytes; unpacked 3200 bytes).
PicDroidsAtDoorwayImage:
	raster_header 20, 10, $32b6
	INCBIN "gen/pictures/l1_droids_at_doorway_attr.bin.lz"
	INCBIN "gen/pictures/l1_droids_at_doorway_tiles.2bpp.lz"

; === Level 1 intro: Qui-Gon and Obi-Wan stepping out with lightsabers drawn (20x10 tiles; Level1IntroScript) ===
SECTION "PicJediReadyToFightColors", ROMX[$6e39], BANK[$20]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicJediReadyToFightColors:
	INCBIN "assets/pictures/l1_jedi_ready_colors.bin"

SECTION "PicJediReadyToFightImage", ROMX[$4000], BANK[$21]
; Raster image: 12-byte header, packed BG attributes (113 bytes; unpacked 200 bytes), and packed 2bpp tiles (2774 bytes; unpacked 3200 bytes).
PicJediReadyToFightImage:
	raster_header 20, 10, $a96a
	INCBIN "gen/pictures/l1_jedi_ready_attr.bin.lz"
	INCBIN "gen/pictures/l1_jedi_ready_tiles.2bpp.lz"

; === Level 2 intro: Trade Federation Landing Craft flying through blue sky (20x10 tiles; Level2IntroScript) ===
SECTION "PicLandingCraftInFlightColors", ROMX[$4b53], BANK[$21]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicLandingCraftInFlightColors:
	INCBIN "assets/pictures/l2_landing_craft_flight_colors.bin"

SECTION "PicLandingCraftInFlightImage", ROMX[$56af], BANK[$21]
; Raster image: 12-byte header, packed BG attributes (110 bytes; unpacked 200 bytes), and packed 2bpp tiles (2793 bytes; unpacked 3200 bytes).
PicLandingCraftInFlightImage:
	raster_header 20, 10, $ca4f
	INCBIN "gen/pictures/l2_landing_craft_flight_attr.bin.lz"
	INCBIN "gen/pictures/l2_landing_craft_flight_tiles.2bpp.lz"

; === Level 2 outro: Trade Federation Landing Craft descending over the Naboo forest (20x10 tiles; Level2OutroScript) ===
SECTION "PicLandingCraftDescendingColors", ROMX[$6212], BANK[$21]
; Raster palette stream (2900 bytes: 64-byte initial palette + 79 scanline update groups).
PicLandingCraftDescendingColors:
	INCBIN "assets/pictures/l2_landing_craft_descent_colors.bin"

SECTION "PicLandingCraftDescendingImage", ROMX[$6d66], BANK[$21]
; Raster image: 12-byte header, packed BG attributes (110 bytes; unpacked 200 bytes), and packed 2bpp tiles (3176 bytes; unpacked 3200 bytes).
PicLandingCraftDescendingImage:
	raster_header 20, 10, $ae73
	INCBIN "gen/pictures/l2_landing_craft_descent_attr.bin.lz"
	INCBIN "gen/pictures/l2_landing_craft_descent_tiles.2bpp.lz"

; === Level 2 outro: Trade Federation Landing Craft landed among Naboo trees (20x10 tiles; Level2OutroScript) ===
SECTION "PicLandingCraftLandedColors", ROMX[$4000], BANK[$22]
; Raster palette stream (2804 bytes: 64-byte initial palette + 79 scanline update groups).
PicLandingCraftLandedColors:
	INCBIN "assets/pictures/l2_landing_craft_landed_colors.bin"

SECTION "PicLandingCraftLandedImage", ROMX[$4af4], BANK[$22]
; Raster image: 12-byte header, packed BG attributes (119 bytes; unpacked 200 bytes), and packed 2bpp tiles (3042 bytes; unpacked 3200 bytes).
PicLandingCraftLandedImage:
	raster_header 20, 10, $0927
	INCBIN "gen/pictures/l2_landing_craft_landed_attr.bin.lz"
	INCBIN "gen/pictures/l2_landing_craft_landed_tiles.2bpp.lz"

; === Level 3 title card: Gungan sacred place stone statues in the Naboo swamp (20x10 tiles; Level3IntroScript) ===
SECTION "PicGunganSacredPlaceColors", ROMX[$5759], BANK[$22]
; Raster palette stream (2868 bytes: 64-byte initial palette + 79 scanline update groups).
PicGunganSacredPlaceColors:
	INCBIN "assets/pictures/l3_gungan_sacred_place_colors.bin"

SECTION "PicGunganSacredPlaceImage", ROMX[$628d], BANK[$22]
; Raster image: 12-byte header, packed BG attributes (121 bytes; unpacked 200 bytes), and packed 2bpp tiles (3070 bytes; unpacked 3200 bytes).
PicGunganSacredPlaceImage:
	raster_header 20, 10, $10ce
	INCBIN "gen/pictures/l3_gungan_sacred_place_attr.bin.lz"
	INCBIN "gen/pictures/l3_gungan_sacred_place_tiles.2bpp.lz"

; === Level 3 intro: Qui-Gon and Jar Jar fleeing Trade Federation transports in the swamp (20x10 tiles; Level3IntroScript) ===
SECTION "PicSwampInvasionColors", ROMX[$6f10], BANK[$22]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicSwampInvasionColors:
	INCBIN "assets/pictures/l3_swamp_invasion_colors.bin"

SECTION "PicSwampInvasionImage", ROMX[$4000], BANK[$23]
; Raster image: 12-byte header, packed BG attributes (118 bytes; unpacked 200 bytes), and packed 2bpp tiles (3109 bytes; unpacked 3200 bytes).
PicSwampInvasionImage:
	raster_header 20, 10, $8485
	INCBIN "gen/pictures/l3_swamp_invasion_attr.bin.lz"
	INCBIN "gen/pictures/l3_swamp_invasion_tiles.2bpp.lz"

; === Level 4 title card: misty Naboo swamp trees and water (20x10 tiles; Level4IntroScript) ===
SECTION "PicNabooSwampMistColors", ROMX[$4ca7], BANK[$23]
; Raster palette stream (2868 bytes: 64-byte initial palette + 79 scanline update groups).
PicNabooSwampMistColors:
	INCBIN "assets/pictures/l4_naboo_swamp_mist_colors.bin"

SECTION "PicNabooSwampMistImage", ROMX[$57db], BANK[$23]
; Raster image: 12-byte header, packed BG attributes (111 bytes; unpacked 200 bytes), and packed 2bpp tiles (3199 bytes; unpacked 3200 bytes).
PicNabooSwampMistImage:
	raster_header 20, 10, $b5ee
	INCBIN "gen/pictures/l4_naboo_swamp_mist_attr.bin.lz"
	INCBIN "gen/pictures/l4_naboo_swamp_mist_tiles.2bpp.lz"

; === Level 4 intro: Jar Jar, Qui-Gon, and Obi-Wan inside the Gungan bongo sub (20x10 tiles; Level4IntroScript) ===
SECTION "PicGunganBongoCrewColors", ROMX[$64d5], BANK[$23]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicGunganBongoCrewColors:
	INCBIN "assets/pictures/l4_gungan_bongo_crew_colors.bin"

SECTION "PicGunganBongoCrewImage", ROMX[$7031], BANK[$23]
; Raster image: 12-byte header, packed BG attributes (110 bytes; unpacked 200 bytes), and packed 2bpp tiles (2745 bytes; unpacked 3200 bytes).
PicGunganBongoCrewImage:
	raster_header 20, 10, $8841
	INCBIN "gen/pictures/l4_gungan_bongo_crew_attr.bin.lz"
	INCBIN "gen/pictures/l4_gungan_bongo_crew_tiles.2bpp.lz"

; === Level 4 outro: a ship approaching Coruscant from orbit (20x10 tiles; Level4OutroScript) ===
SECTION "PicApproachingCoruscantColors", ROMX[$4000], BANK[$24]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicApproachingCoruscantColors:
	INCBIN "assets/pictures/l4_approaching_coruscant_colors.bin"

SECTION "PicApproachingCoruscantImage", ROMX[$4b5c], BANK[$24]
; Raster image: 12-byte header, packed BG attributes (76 bytes; unpacked 200 bytes), and packed 2bpp tiles (3057 bytes; unpacked 3200 bytes).
PicApproachingCoruscantImage:
	raster_header 20, 10, $1cc4
	INCBIN "gen/pictures/l4_approaching_coruscant_attr.bin.lz"
	INCBIN "gen/pictures/l4_approaching_coruscant_tiles.2bpp.lz"

; === Level 5 title card: Qui-Gon and Obi-Wan silhouetted on a Coruscant balcony at sunset (20x10 tiles; Level5IntroScript) ===
SECTION "PicCoruscantSunsetColors", ROMX[$7561], BANK[$1f]
; Raster palette stream (2500 bytes: 64-byte initial palette + 79 scanline update groups).
PicCoruscantSunsetColors:
	INCBIN "assets/pictures/l5_coruscant_sunset_colors.bin"

SECTION "PicCoruscantSunsetImage", ROMX[$57a5], BANK[$24]
; Raster image: 12-byte header, packed BG attributes (110 bytes; unpacked 200 bytes), and packed 2bpp tiles (2504 bytes; unpacked 3200 bytes).
PicCoruscantSunsetImage:
	raster_header 20, 10, $94e7
	INCBIN "gen/pictures/l5_coruscant_sunset_attr.bin.lz"
	INCBIN "gen/pictures/l5_coruscant_sunset_tiles.2bpp.lz"

; === Level 5 intro: Qui-Gon and Obi-Wan talking on a Coruscant balcony at night (20x10 tiles; Level5IntroScript) ===
SECTION "PicCoruscantBalconyColors", ROMX[$61e7], BANK[$24]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicCoruscantBalconyColors:
	INCBIN "assets/pictures/l5_coruscant_balcony_colors.bin"

SECTION "PicCoruscantBalconyImage", ROMX[$6d43], BANK[$24]
; Raster image: 12-byte header, packed BG attributes (154 bytes; unpacked 200 bytes), and packed 2bpp tiles (2788 bytes; unpacked 3200 bytes).
PicCoruscantBalconyImage:
	raster_header 20, 10, $a54a
	INCBIN "gen/pictures/l5_coruscant_balcony_attr.bin.lz"
	INCBIN "gen/pictures/l5_coruscant_balcony_tiles.2bpp.lz"

; === Level 5 outro: the Jedi Council chamber on Coruscant (20x10 tiles; Level5OutroScript) ===
SECTION "PicJediCouncilChamberColors", ROMX[$4000], BANK[$25]
; Raster palette stream (2900 bytes: 64-byte initial palette + 79 scanline update groups).
PicJediCouncilChamberColors:
	INCBIN "assets/pictures/l5_jedi_council_colors.bin"

SECTION "PicJediCouncilChamberImage", ROMX[$4b54], BANK[$25]
; Raster image: 12-byte header, packed BG attributes (118 bytes; unpacked 200 bytes), and packed 2bpp tiles (3050 bytes; unpacked 3200 bytes).
PicJediCouncilChamberImage:
	raster_header 20, 10, $88ca
	INCBIN "gen/pictures/l5_jedi_council_attr.bin.lz"
	INCBIN "gen/pictures/l5_jedi_council_tiles.2bpp.lz"

; === Level 5 outro: Master Yoda seated in the Jedi Council chamber (20x10 tiles; Level5OutroScript) ===
SECTION "PicYodaInCouncilColors", ROMX[$57c0], BANK[$25]
; Raster palette stream (2900 bytes: 64-byte initial palette + 79 scanline update groups).
PicYodaInCouncilColors:
	INCBIN "assets/pictures/l5_yoda_council_colors.bin"

SECTION "PicYodaInCouncilImage", ROMX[$6314], BANK[$25]
; Raster image: 12-byte header, packed BG attributes (112 bytes; unpacked 200 bytes), and packed 2bpp tiles (2682 bytes; unpacked 3200 bytes).
PicYodaInCouncilImage:
	raster_header 20, 10, $0089
	INCBIN "gen/pictures/l5_yoda_council_attr.bin.lz"
	INCBIN "gen/pictures/l5_yoda_council_tiles.2bpp.lz"

; === Level 6 title card: Theed city and waterfalls along the Naboo cliffs (20x10 tiles; Level6IntroScript) ===
SECTION "PicTheedCliffsColors", ROMX[$6e0a], BANK[$25]
; Raster palette stream (2900 bytes: 64-byte initial palette + 79 scanline update groups).
PicTheedCliffsColors:
	INCBIN "assets/pictures/l6_theed_cliffs_colors.bin"

SECTION "PicTheedCliffsImage", ROMX[$4000], BANK[$26]
; Raster image: 12-byte header, packed BG attributes (127 bytes; unpacked 200 bytes), and packed 2bpp tiles (3041 bytes; unpacked 3200 bytes).
PicTheedCliffsImage:
	raster_header 20, 10, $a54f
	INCBIN "gen/pictures/l6_theed_cliffs_attr.bin.lz"
	INCBIN "gen/pictures/l6_theed_cliffs_tiles.2bpp.lz"

; === Level 6 intro: Qui-Gon, Obi-Wan, Jar Jar, and Queen Amidala planning the infiltration (20x10 tiles; Level6IntroScript) ===
SECTION "PicJediAndQueenAmidalaColors", ROMX[$4c6c], BANK[$26]
; Raster palette stream (2900 bytes: 64-byte initial palette + 79 scanline update groups).
PicJediAndQueenAmidalaColors:
	INCBIN "assets/pictures/l6_jedi_queen_amidala_colors.bin"

SECTION "PicJediAndQueenAmidalaImage", ROMX[$57c0], BANK[$26]
; Raster image: 12-byte header, packed BG attributes (132 bytes; unpacked 200 bytes), and packed 2bpp tiles (2799 bytes; unpacked 3200 bytes).
PicJediAndQueenAmidalaImage:
	raster_header 20, 10, $1086
	INCBIN "gen/pictures/l6_jedi_queen_amidala_attr.bin.lz"
	INCBIN "gen/pictures/l6_jedi_queen_amidala_tiles.2bpp.lz"

; === Level 7 title card: aerial view of the streets and domes of Theed (20x10 tiles; Level7IntroScript) ===
SECTION "PicTheedCityStreetsColors", ROMX[$633f], BANK[$26]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicTheedCityStreetsColors:
	INCBIN "assets/pictures/l7_theed_streets_colors.bin"

SECTION "PicTheedCityStreetsImage", ROMX[$6e9b], BANK[$26]
; Raster image: 12-byte header, packed BG attributes (135 bytes; unpacked 200 bytes), and packed 2bpp tiles (3092 bytes; unpacked 3200 bytes).
PicTheedCityStreetsImage:
	raster_header 20, 10, $db18
	INCBIN "gen/pictures/l7_theed_streets_attr.bin.lz"
	INCBIN "gen/pictures/l7_theed_streets_tiles.2bpp.lz"

; === Level 7 intro: Battle Droids marching Queen Amidala and Naboo captives through Theed (20x10 tiles; Level7IntroScript) ===
SECTION "PicQueenCapturedByDroidsColors", ROMX[$4000], BANK[$27]
; Raster palette stream (2884 bytes: 64-byte initial palette + 79 scanline update groups).
PicQueenCapturedByDroidsColors:
	INCBIN "assets/pictures/l7_queen_captured_colors.bin"

SECTION "PicQueenCapturedByDroidsImage", ROMX[$4b44], BANK[$27]
; Raster image: 12-byte header, packed BG attributes (131 bytes; unpacked 200 bytes), and packed 2bpp tiles (3082 bytes; unpacked 3200 bytes).
PicQueenCapturedByDroidsImage:
	raster_header 20, 10, $d252
	INCBIN "gen/pictures/l7_queen_captured_attr.bin.lz"
	INCBIN "gen/pictures/l7_queen_captured_tiles.2bpp.lz"

; === Level 8 title card: front steps and statues of Queen Amidala's Royal Palace (20x10 tiles; Level8IntroScript) ===
SECTION "PicTheedRoyalPalaceColors", ROMX[$57dd], BANK[$27]
; Raster palette stream (2908 bytes: 64-byte initial palette + 79 scanline update groups).
PicTheedRoyalPalaceColors:
	INCBIN "assets/pictures/l8_royal_palace_colors.bin"

SECTION "PicTheedRoyalPalaceImage", ROMX[$6339], BANK[$27]
; Raster image: 12-byte header, packed BG attributes (108 bytes; unpacked 200 bytes), and packed 2bpp tiles (2979 bytes; unpacked 3200 bytes).
PicTheedRoyalPalaceImage:
	raster_header 20, 10, $21b3
	INCBIN "gen/pictures/l8_royal_palace_attr.bin.lz"
	INCBIN "gen/pictures/l8_royal_palace_tiles.2bpp.lz"

; === Level 8 outro: Darth Maul standing in the doorway of the Theed hangar (20x10 tiles; Level8OutroScript) ===
SECTION "PicDarthMaulInDoorwayColors", ROMX[$6f54], BANK[$27]
; Raster palette stream (2884 bytes: 64-byte initial palette + 79 scanline update groups).
PicDarthMaulInDoorwayColors:
	INCBIN "assets/pictures/l8_maul_doorway_colors.bin"

SECTION "PicDarthMaulInDoorwayImage", ROMX[$4000], BANK[$28]
; Raster image: 12-byte header, packed BG attributes (98 bytes; unpacked 200 bytes), and packed 2bpp tiles (2825 bytes; unpacked 3200 bytes).
PicDarthMaulInDoorwayImage:
	raster_header 20, 10, $39ee
	INCBIN "gen/pictures/l8_maul_doorway_attr.bin.lz"
	INCBIN "gen/pictures/l8_maul_doorway_tiles.2bpp.lz"

; === Level 9 title card: close-up of Darth Maul's face beside the glowing barrier (20x10 tiles; Level9IntroScript) ===
SECTION "PicDarthMaulCloseUpColors", ROMX[$4b77], BANK[$28]
; Raster palette stream (2900 bytes: 64-byte initial palette + 79 scanline update groups).
PicDarthMaulCloseUpColors:
	INCBIN "assets/pictures/l9_maul_closeup_colors.bin"

SECTION "PicDarthMaulCloseUpImage", ROMX[$56cb], BANK[$28]
; Raster image: 12-byte header, packed BG attributes (83 bytes; unpacked 200 bytes), and packed 2bpp tiles (2386 bytes; unpacked 3200 bytes).
PicDarthMaulCloseUpImage:
	raster_header 20, 10, $7b18
	INCBIN "gen/pictures/l9_maul_closeup_attr.bin.lz"
	INCBIN "gen/pictures/l9_maul_closeup_tiles.2bpp.lz"

