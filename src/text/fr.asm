PUSHC
SETCHARMAP game_text

; French main menu items.
TextFr_MainMenu:
	from_rom 3c:4b7c
	from_rom text

; French options menu items.
TextFr_OptionsMenu:
	from_rom 3c:4b9f
	from_rom text

; French right-aligned Music: Off setting.
TextFr_MusicOff:
	from_rom 3c:4bbe
	from_rom text

; French right-aligned Music: Low setting.
TextFr_MusicLow:
	from_rom 3c:4bc4
	from_rom text

; French right-aligned Music: High setting.
TextFr_MusicHigh:
	from_rom 3c:4bcd
	from_rom text

; French right-aligned Difficulty: Easy setting.
TextFr_DiffEasy:
	from_rom 3c:4bd4
	from_rom text

; French right-aligned Difficulty: Hard setting.
TextFr_DiffHard:
	from_rom 3c:4bdd
	from_rom text

; French password label with 5 dynamic character slots ($c0-$c4).
TextFr_PasswordPrompt:
	from_rom 3c:4be5
	from_rom text

; French incorrect password message.
TextFr_IncorrectPassword:
	from_rom 3c:4bfb
	from_rom text

; French level 1 title card.
TextFr_Level1:
	from_rom 3c:4c17
	from_rom text

; French level 2 title card.
TextFr_Level2:
	from_rom 3c:4c4a
	from_rom text

; French level 3 title card.
TextFr_Level3:
	from_rom 3c:4c6c
	from_rom text

; French level 4 title card.
TextFr_Level4:
	from_rom 3c:4c85
	from_rom text

; French level 5 title card (Coruscant line is inline in the script).
TextFr_Level5:
	from_rom 3c:4c9e
	from_rom text

; French level 6 title card.
TextFr_Level6:
	from_rom 3c:4ca9
	from_rom text

; French level 7 title card.
TextFr_Level7:
	from_rom 3c:4cc9
	from_rom text

; French level 8 title card.
TextFr_Level8:
	from_rom 3c:4ce3
	from_rom text

; French level 9 title card.
TextFr_Level9:
	from_rom 3c:4d0a
	from_rom text

; French level 1 intro dialogue, line 1.
TextFr_Intro1a:
	from_rom 3c:4d26
	from_rom text

; French level 1 intro dialogue, line 2.
TextFr_Intro1b:
	from_rom 3c:4d66
	from_rom text

; French level 2 intro dialogue, line 1 (preserves original missing space in lesgénérateurs).
TextFr_Intro2a:
	from_rom 3c:4dfe
	from_rom text

; French level 2 intro dialogue, line 2.
TextFr_Intro2b:
	from_rom 3c:4e96
	from_rom text

; French level 2 outro dialogue, line 1.
TextFr_Outro2a:
	from_rom 3c:4f16
	from_rom text

; French level 2 outro dialogue, line 2.
TextFr_Outro2b:
	from_rom 3c:4f57
	from_rom text

; French level 3 intro dialogue.
TextFr_Intro3:
	from_rom 3c:4f84
	from_rom text

; French level 4 intro dialogue, line 1.
TextFr_Intro4a:
	from_rom 3c:500a
	from_rom text

; French level 4 intro dialogue, line 2.
TextFr_Intro4b:
	from_rom 3c:5075
	from_rom text

; French level 4 outro dialogue.
TextFr_Outro4:
	from_rom 3c:50f1
	from_rom text

; French level 5 intro dialogue.
TextFr_Intro5:
	from_rom 3c:5121
	from_rom text

; French level 5 outro dialogue, line 1.
TextFr_Outro5a:
	from_rom 3c:51bd
	from_rom text

; French level 5 outro dialogue, line 2.
TextFr_Outro5b:
	from_rom 3c:5228
	from_rom text

; French level 6 intro dialogue, line 1.
TextFr_Intro6a:
	from_rom 3c:528b
	from_rom text

; French level 6 intro dialogue, line 2.
TextFr_Intro6b:
	from_rom 3c:5313
	from_rom text

; French level 7 intro dialogue, line 1.
TextFr_Intro7a:
	from_rom 3c:53b5
	from_rom text

; French level 7 intro dialogue, line 2.
TextFr_Intro7b:
	from_rom 3c:5430
	from_rom text

; French level 7 intro dialogue, line 3.
TextFr_Intro7c:
	from_rom 3c:54cc
	from_rom text

; French level 7 intro dialogue, line 4.
TextFr_Intro7d:
	from_rom 3c:555a
	from_rom text

; French level 8 outro dialogue, line 1.
TextFr_Outro8a:
	from_rom 3c:560d
	from_rom text

; French level 8 outro dialogue, line 2.
TextFr_Outro8b:
	from_rom 3c:5680
	from_rom text

; French failure message for killing too many civilians.
TextFr_CiviliansKilled:
	from_rom 3c:56f4
	from_rom text

; Unreferenced. French failure message for failing to find a safe path for the Queen.
TextFr_UnusedQueenFailed:
	from_rom 3c:5738
	from_rom text

; French ending congratulations text.
TextFr_Ending:
	from_rom 3c:579c
	from_rom text

; French credits role header for Gordon Hall.
TextFr_CreditsTeamLead:
	from_rom 3c:57bf
	from_rom text

; French credits Special Thanks header.
TextFr_CreditsSpecialThanks:
	from_rom 3c:57de
	from_rom text

; French credits closing message.
TextFr_CreditsThanksPlaying:
	from_rom 3c:57ee
	from_rom text

; French game over message.
TextFr_GameOver:
	from_rom 3c:5805
	from_rom text

; French level complete message.
TextFr_LevelComplete:
	from_rom 3c:5815
	from_rom text

; French title screen Press Start prompt.
TextFr_PressStart:
	from_rom 3c:5826
	from_rom text

POPC
