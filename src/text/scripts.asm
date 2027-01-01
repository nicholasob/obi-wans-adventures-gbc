PUSHC
SETCHARMAP game_text

; Cutscene script opcodes interpreted by CutsceneCmdTable in src/text/cutscenes.asm.
DEF CMD_PIC EQU $00 ; x, y, farptr colors, farptr image
DEF CMD_BOX EQU $02 ; x, y, width, height
DEF CMD_TXT EQU $04 ; x, y, width, height, inline text script
DEF CMD_WAIT_BTN EQU $06 ; wait for A/B/Select/Start press
DEF CMD_WAIT EQU $08 ; wait N * 4 VBlanks
DEF CMD_WAIT_OR_BTN EQU $0a ; wait up to N * 4 VBlanks or button press
DEF CMD_CLEAR EQU $0c ; clear screen and reset text/picture state
DEF CMD_END EQU $0e ; fade out, restore screen, and return
DEF CMD_RET EQU $10 ; return immediately

; Legal/copyright notice screen displayed at startup (shown by LegalNoticeState).
LegalScreenScript:
	from_rom 3c:5839
	db CMD_BOX, 0, 0, 20, 2
	db CMD_BOX, 0, 3, 20, 11
	db CMD_BOX, 0, 14, 20, 2
	db CMD_TXT, 0, 17, 20, 1
	from_rom text, 6
	db 0
	db CMD_WAIT, 37
	db CMD_END

; Level 1 intro cutscene script.
Level1IntroScript:
	db CMD_PIC, 0, 3
	farptr PicTradeFedBattleshipColors
	farptr PicTradeFedBattleshipImage
	db CMD_TXT, 0, 14, 20, 3
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Level1, TextEs_Level1, TextIt_Level1, TextDe_Level1, TextFr_Level1
	db 0
	db CMD_WAIT_OR_BTN, 30
	db CMD_CLEAR
	db CMD_PIC, 0, 0
	farptr PicConferenceRoomWindowColors
	farptr PicConferenceRoomWindowImage
	db CMD_TXT, 0, 11, 20, 6
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro1a, TextEs_Intro1a, TextIt_Intro1a, TextDe_Intro1a, TextFr_Intro1a
	db 0
	db CMD_WAIT_OR_BTN, 40
	db CMD_PIC, 0, 0
	farptr PicConferenceRoomAmbushColors
	farptr PicConferenceRoomAmbushImage
	db CMD_WAIT_OR_BTN, 100
	db CMD_CLEAR
	db CMD_PIC, 0, 0
	farptr PicDroidsAtDoorwayColors
	farptr PicDroidsAtDoorwayImage
	db CMD_TXT, 0, 11, 20, 6
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro1b, TextEs_Intro1b, TextIt_Intro1b, TextDe_Intro1b, TextFr_Intro1b
	db 0
	db CMD_WAIT_OR_BTN, 40
	db CMD_PIC, 0, 0
	farptr PicJediReadyToFightColors
	farptr PicJediReadyToFightImage
	db CMD_WAIT_OR_BTN, 100
	db CMD_END

; Level 2 intro cutscene script.
Level2IntroScript:
	db CMD_PIC, 0, 0
	farptr PicLandingCraftInFlightColors
	farptr PicLandingCraftInFlightImage
	db CMD_TXT, 0, 12, 20, 6
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Level2, TextEs_Level2, TextIt_Level2, TextDe_Level2, TextFr_Level2
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_PasswordPrompt, TextEs_PasswordPrompt, TextIt_PasswordPrompt, TextDe_PasswordPrompt, TextFr_PasswordPrompt
	db 0
	db CMD_WAIT_OR_BTN, 200
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro2a, TextEs_Intro2a, TextIt_Intro2a, TextDe_Intro2a, TextFr_Intro2a
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro2b, TextEs_Intro2b, TextIt_Intro2b, TextDe_Intro2b, TextFr_Intro2b
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level 2 outro cutscene script.
Level2OutroScript:
	db CMD_PIC, 0, 2
	farptr PicLandingCraftDescendingColors
	farptr PicLandingCraftDescendingImage
	db CMD_TXT, 0, 14, 20, 2
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Outro2a, TextEs_Outro2a, TextIt_Outro2a, TextDe_Outro2a, TextFr_Outro2a
	db 0
	db CMD_WAIT_OR_BTN, 200
	db CMD_PIC, 0, 2
	farptr PicLandingCraftLandedColors
	farptr PicLandingCraftLandedImage
	db CMD_TXT, 0, 14, 20, 2
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Outro2b, TextEs_Outro2b, TextIt_Outro2b, TextDe_Outro2b, TextFr_Outro2b
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level 3 intro cutscene script.
Level3IntroScript:
	db CMD_PIC, 0, 2
	farptr PicGunganSacredPlaceColors
	farptr PicGunganSacredPlaceImage
	db CMD_TXT, 0, 13, 20, 6
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Level3, TextEs_Level3, TextIt_Level3, TextDe_Level3, TextFr_Level3
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_PasswordPrompt, TextEs_PasswordPrompt, TextIt_PasswordPrompt, TextDe_PasswordPrompt, TextFr_PasswordPrompt
	db 0
	db CMD_WAIT_OR_BTN, 200
	db CMD_CLEAR
	db CMD_PIC, 0, 0
	farptr PicSwampInvasionColors
	farptr PicSwampInvasionImage
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro3, TextEs_Intro3, TextIt_Intro3, TextDe_Intro3, TextFr_Intro3
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level 4 intro cutscene script.
Level4IntroScript:
	db CMD_PIC, 0, 2
	farptr PicNabooSwampMistColors
	farptr PicNabooSwampMistImage
	db CMD_TXT, 0, 13, 20, 6
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Level4, TextEs_Level4, TextIt_Level4, TextDe_Level4, TextFr_Level4
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_PasswordPrompt, TextEs_PasswordPrompt, TextIt_PasswordPrompt, TextDe_PasswordPrompt, TextFr_PasswordPrompt
	db 0
	db CMD_WAIT_OR_BTN, 200
	db CMD_CLEAR
	db CMD_PIC, 0, 0
	farptr PicGunganBongoCrewColors
	farptr PicGunganBongoCrewImage
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro4a, TextEs_Intro4a, TextIt_Intro4a, TextDe_Intro4a, TextFr_Intro4a
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro4b, TextEs_Intro4b, TextIt_Intro4b, TextDe_Intro4b, TextFr_Intro4b
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level 4 outro cutscene script.
Level4OutroScript:
	db CMD_PIC, 0, 2
	farptr PicApproachingCoruscantColors
	farptr PicApproachingCoruscantImage
	db CMD_TXT, 0, 13, 20, 3
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Outro4, TextEs_Outro4, TextIt_Outro4, TextDe_Outro4, TextFr_Outro4
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level 5 intro cutscene script.
Level5IntroScript:
	from_rom 3c:5b7c
	db CMD_PIC, 0, 2
	farptr PicCoruscantSunsetColors
	farptr PicCoruscantSunsetImage
	db CMD_TXT, 0, 13, 20, 5
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Level5, TextEs_Level5, TextIt_Level5, TextDe_Level5, TextFr_Level5
	from_rom text, 1
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_PasswordPrompt, TextEs_PasswordPrompt, TextIt_PasswordPrompt, TextDe_PasswordPrompt, TextFr_PasswordPrompt
	db 0
	db CMD_WAIT_OR_BTN, 200
	db CMD_CLEAR
	db CMD_PIC, 0, 0
	farptr PicCoruscantBalconyColors
	farptr PicCoruscantBalconyImage
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro5, TextEs_Intro5, TextIt_Intro5, TextDe_Intro5, TextFr_Intro5
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level 5 outro cutscene script.
Level5OutroScript:
	db CMD_PIC, 0, 0
	farptr PicJediCouncilChamberColors
	farptr PicJediCouncilChamberImage
	db CMD_TXT, 0, 12, 20, 4
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Outro5a, TextEs_Outro5a, TextIt_Outro5a, TextDe_Outro5a, TextFr_Outro5a
	db 0
	db CMD_WAIT_OR_BTN, 200
	db CMD_CLEAR
	db CMD_PIC, 0, 0
	farptr PicYodaInCouncilColors
	farptr PicYodaInCouncilImage
	db CMD_TXT, 0, 12, 20, 4
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Outro5b, TextEs_Outro5b, TextIt_Outro5b, TextDe_Outro5b, TextFr_Outro5b
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level 6 intro cutscene script.
Level6IntroScript:
	db CMD_PIC, 0, 2
	farptr PicTheedCliffsColors
	farptr PicTheedCliffsImage
	db CMD_TXT, 0, 13, 20, 6
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Level6, TextEs_Level6, TextIt_Level6, TextDe_Level6, TextFr_Level6
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_PasswordPrompt, TextEs_PasswordPrompt, TextIt_PasswordPrompt, TextDe_PasswordPrompt, TextFr_PasswordPrompt
	db 0
	db CMD_WAIT_OR_BTN, 200
	db CMD_CLEAR
	db CMD_PIC, 0, 0
	farptr PicJediAndQueenAmidalaColors
	farptr PicJediAndQueenAmidalaImage
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro6a, TextEs_Intro6a, TextIt_Intro6a, TextDe_Intro6a, TextFr_Intro6a
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro6b, TextEs_Intro6b, TextIt_Intro6b, TextDe_Intro6b, TextFr_Intro6b
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level 7 intro cutscene script.
Level7IntroScript:
	db CMD_PIC, 0, 2
	farptr PicTheedCityStreetsColors
	farptr PicTheedCityStreetsImage
	db CMD_TXT, 0, 13, 20, 6
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Level7, TextEs_Level7, TextIt_Level7, TextDe_Level7, TextFr_Level7
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_PasswordPrompt, TextEs_PasswordPrompt, TextIt_PasswordPrompt, TextDe_PasswordPrompt, TextFr_PasswordPrompt
	db 0
	db CMD_WAIT_OR_BTN, 200
	db CMD_CLEAR
	db CMD_PIC, 0, 0
	farptr PicQueenCapturedByDroidsColors
	farptr PicQueenCapturedByDroidsImage
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro7a, TextEs_Intro7a, TextIt_Intro7a, TextDe_Intro7a, TextFr_Intro7a
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro7b, TextEs_Intro7b, TextIt_Intro7b, TextDe_Intro7b, TextFr_Intro7b
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro7c, TextEs_Intro7c, TextIt_Intro7c, TextDe_Intro7c, TextFr_Intro7c
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_TXT, 0, 11, 20, 7
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Intro7d, TextEs_Intro7d, TextIt_Intro7d, TextDe_Intro7d, TextFr_Intro7d
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level 8 intro cutscene script.
Level8IntroScript:
	db CMD_PIC, 0, 2
	farptr PicTheedRoyalPalaceColors
	farptr PicTheedRoyalPalaceImage
	db CMD_TXT, 0, 13, 20, 6
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Level8, TextEs_Level8, TextIt_Level8, TextDe_Level8, TextFr_Level8
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_PasswordPrompt, TextEs_PasswordPrompt, TextIt_PasswordPrompt, TextDe_PasswordPrompt, TextFr_PasswordPrompt
	db 0
	db CMD_WAIT_OR_BTN, 200
	db CMD_END

; Level 8 outro cutscene script.
Level8OutroScript:
	db CMD_PIC, 0, 0
	farptr PicDarthMaulInDoorwayColors
	farptr PicDarthMaulInDoorwayImage
	db CMD_TXT, 0, 11, 20, 5
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Outro8a, TextEs_Outro8a, TextIt_Outro8a, TextDe_Outro8a, TextFr_Outro8a
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_TXT, 0, 11, 20, 5
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Outro8b, TextEs_Outro8b, TextIt_Outro8b, TextDe_Outro8b, TextFr_Outro8b
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level 9 intro cutscene script.
Level9IntroScript:
	db CMD_PIC, 0, 2
	farptr PicDarthMaulCloseUpColors
	farptr PicDarthMaulCloseUpImage
	db CMD_TXT, 0, 13, 20, 6
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Level9, TextEs_Level9, TextIt_Level9, TextDe_Level9, TextFr_Level9
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_PasswordPrompt, TextEs_PasswordPrompt, TextIt_PasswordPrompt, TextDe_PasswordPrompt, TextFr_PasswordPrompt
	db 0
	db CMD_WAIT_OR_BTN, 200
	db CMD_END

; English failure screen for killing too many civilians.
CiviliansKilledEnScript:
	from_rom 3c:5d66
	db CMD_PIC, 2, 4
	farptr PicMissionFailedBannerColors
	farptr PicMissionFailedBannerImage
	db CMD_TXT, 0, 10, 20, 4
	from_rom text, 3
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Non-English failure screen for killing too many civilians.
CiviliansKilledOtherLangScript:
	db CMD_TXT, 0, 6, 20, 6
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw $0000, TextEs_CiviliansKilled, TextIt_CiviliansKilled, TextDe_CiviliansKilled, TextFr_CiviliansKilled
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Game over picture screen for English and Italian.
GameOverEnItScript:
	db CMD_PIC, 0, 0
	farptr PicGameOverWithTextColors
	farptr PicGameOverWithTextImage
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Game over screen for Spanish, German, and French.
GameOverOtherLangScript:
	db CMD_PIC, 0, 0
	farptr PicGameOverBlankColors
	farptr PicGameOverBlankImage
	db CMD_TXT, 0, 16, 20, 1
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw $0000, TextEs_GameOver, $0000, TextDe_GameOver, TextFr_GameOver
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level complete picture screen for English.
LevelCompleteEnScript:
	db CMD_PIC, 0, 0
	farptr PicLevelCompleteWithTextColors
	farptr PicLevelCompleteWithTextImage
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Level complete screen for Spanish, Italian, German, and French.
LevelCompleteOtherLangScript:
	db CMD_PIC, 0, 0
	farptr PicLevelCompleteBlankColors
	farptr PicLevelCompleteBlankImage
	db CMD_TXT, 0, 15, 20, 3
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw $0000, TextEs_LevelComplete, TextIt_LevelComplete, TextDe_LevelComplete, TextFr_LevelComplete
	db 0
	db CMD_WAIT_OR_BTN, 150
	db CMD_END

; Ending credits cutscene script.
CreditsScript:
	from_rom 3c:5e24
	db CMD_PIC, 0, 1
	farptr PicEndingNabooParadeColors
	farptr PicEndingNabooParadeImage
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_Ending, TextEs_Ending, TextIt_Ending, TextDe_Ending, TextFr_Ending
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_CreditsTeamLead, TextEs_CreditsTeamLead, TextIt_CreditsTeamLead, TextDe_CreditsTeamLead, TextFr_CreditsTeamLead
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	from_rom text, 1
	db " ", 0
	from_rom text, 3
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 2
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 2
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_CreditsSpecialThanks, TextEs_CreditsSpecialThanks, TextIt_CreditsSpecialThanks, TextDe_CreditsSpecialThanks, TextFr_CreditsSpecialThanks
	db " ", 0
	from_rom text, 1
	db " ", 0
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	db " ", 0
	from_rom text, 2
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 2
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 2
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	from_rom text, 2
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	from_rom text, 1
	db " ", 0
	from_rom text, 3
	db 0
	db CMD_WAIT, 50
	db CMD_TXT, 0, 12, 20, 5
	db " ", 0
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_CreditsThanksPlaying, TextEs_CreditsThanksPlaying, TextIt_CreditsThanksPlaying, TextDe_CreditsThanksPlaying, TextFr_CreditsThanksPlaying
	db 0
	db CMD_WAIT, 200
	db CMD_END

; Main menu text script (Start Game, Options, Password).
MenuText_MainMenu:
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_MainMenu, TextEs_MainMenu, TextIt_MainMenu, TextDe_MainMenu, TextFr_MainMenu
	db 0

; Options menu text script (Music, Difficulty, Back).
MenuText_Options:
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_OptionsMenu, TextEs_OptionsMenu, TextIt_OptionsMenu, TextDe_OptionsMenu, TextFr_OptionsMenu
	db 0
	db 0 ; trailing terminator

; Options menu Difficulty: Easy text script.
MenuText_DiffEasy:
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_DiffEasy, TextEs_DiffEasy, TextIt_DiffEasy, TextDe_DiffEasy, TextFr_DiffEasy
	db 0

; Options menu Difficulty: Hard text script.
MenuText_DiffHard:
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_DiffHard, TextEs_DiffHard, TextIt_DiffHard, TextDe_DiffHard, TextFr_DiffHard
	db 0

; Options menu Music: Off text script.
MenuText_MusicOff:
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_MusicOff, TextEs_MusicOff, TextIt_MusicOff, TextDe_MusicOff, TextFr_MusicOff
	db 0

; Options menu Music: Low text script.
MenuText_MusicLow:
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_MusicLow, TextEs_MusicLow, TextIt_MusicLow, TextDe_MusicLow, TextFr_MusicLow
	db 0

; Options menu Music: High text script.
MenuText_MusicHigh:
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_MusicHigh, TextEs_MusicHigh, TextIt_MusicHigh, TextDe_MusicHigh, TextFr_MusicHigh
	db 0

; Password entry keyboard characters (consonants, OK icon, backspace '<').
MenuText_PasswordKeyboard:
	from_rom 3c:6404
	db " ", 0
	from_rom text, 1
	db " ", 0
	from_rom text, 1
	db 0

; Password entry cursor glyph drawn under the active character slot.
MenuText_PasswordCursor:
	db GLYPH_CURSOR, 0
	db 0

; Incorrect password feedback text script.
MenuText_IncorrectPassword:
	db " ", 0
	db " ", 0
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_IncorrectPassword, TextEs_IncorrectPassword, TextIt_IncorrectPassword, TextDe_IncorrectPassword, TextFr_IncorrectPassword
	db 0

; Title screen script showing the logo and Press Start prompt (shown by PressStartScreenState).
TitleScreenScript:
	db CMD_PIC, 0, 3
	farptr PicTitleLogoColors
	farptr PicTitleLogoImage
	db CMD_TXT, 0, 14, 20, 1
	db $ff ; language pointer table: EN (3c), ES (3d), IT (02), DE (3d), FR (3c)
	dw TextEn_PressStart, TextEs_PressStart, TextIt_PressStart, TextDe_PressStart, TextFr_PressStart
	db 0
	db CMD_RET

POPC
