PUSHC
SETCHARMAP game_text

; Password label with 5 dynamic character slots ($c0-$c4).
TextEn_PasswordPrompt:
	from_rom 3c:4000
	from_rom text

; Level 1 title card.
TextEn_Level1:
	from_rom 3c:4012
	from_rom text

; Level 2 title card.
TextEn_Level2:
	from_rom 3c:4037
	from_rom text

; Level 3 title card.
TextEn_Level3:
	from_rom 3c:4066
	from_rom text

; Level 4 title card.
TextEn_Level4:
	from_rom 3c:4081
	from_rom text

; Level 5 title card (Coruscant line is inline in the script).
TextEn_Level5:
	from_rom 3c:40a7
	from_rom text

; Level 6 title card.
TextEn_Level6:
	from_rom 3c:40b1
	from_rom text

; Level 7 title card.
TextEn_Level7:
	from_rom 3c:40d3
	from_rom text

; Level 8 title card.
TextEn_Level8:
	from_rom 3c:40f3
	from_rom text

; Level 9 title card.
TextEn_Level9:
	from_rom 3c:4115
	from_rom text

; Level 1 intro dialogue, line 1.
TextEn_Intro1a:
	from_rom 3c:4131
	from_rom text

; Level 1 intro dialogue, line 2.
TextEn_Intro1b:
	from_rom 3c:4179
	from_rom text

; Level 2 intro dialogue, line 1.
TextEn_Intro2a:
	from_rom 3c:41f4
	from_rom text

; Level 2 intro dialogue, line 2.
TextEn_Intro2b:
	from_rom 3c:4287
	from_rom text

; Level 2 outro dialogue, line 1.
TextEn_Outro2a:
	from_rom 3c:430e
	from_rom text

; Level 2 outro dialogue, line 2.
TextEn_Outro2b:
	from_rom 3c:4341
	from_rom text

; Level 3 intro dialogue.
TextEn_Intro3:
	from_rom 3c:4369
	from_rom text

; Level 4 intro dialogue, line 1.
TextEn_Intro4a:
	from_rom 3c:43fb
	from_rom text

; Level 4 intro dialogue, line 2.
TextEn_Intro4b:
	from_rom 3c:445e
	from_rom text

; Level 4 outro dialogue.
TextEn_Outro4:
	from_rom 3c:44d0
	from_rom text

; Level 5 intro dialogue.
TextEn_Intro5:
	from_rom 3c:44ff
	from_rom text

; Level 5 outro dialogue, line 1.
TextEn_Outro5a:
	from_rom 3c:4593
	from_rom text

; Level 5 outro dialogue, line 2.
TextEn_Outro5b:
	from_rom 3c:45f5
	from_rom text

; Level 6 intro dialogue, line 1.
TextEn_Intro6a:
	from_rom 3c:4651
	from_rom text

; Level 6 intro dialogue, line 2.
TextEn_Intro6b:
	from_rom 3c:46d0
	from_rom text

; Level 7 intro dialogue, line 1.
TextEn_Intro7a:
	from_rom 3c:4766
	from_rom text

; Level 7 intro dialogue, line 2.
TextEn_Intro7b:
	from_rom 3c:47d3
	from_rom text

; Level 7 intro dialogue, line 3.
TextEn_Intro7c:
	from_rom 3c:486d
	from_rom text

; Level 7 intro dialogue, line 4.
TextEn_Intro7d:
	from_rom 3c:48fb
	from_rom text

; Level 8 outro dialogue, line 1.
TextEn_Outro8a:
	from_rom 3c:499a
	from_rom text

; Level 8 outro dialogue, line 2.
TextEn_Outro8b:
	from_rom 3c:4a13
	from_rom text

; Ending congratulations text.
TextEn_Ending:
	from_rom 3c:4a79
	from_rom text

; Credits role header for Gordon Hall.
TextEn_CreditsTeamLead:
	from_rom 3c:4a9e
	from_rom text

; Credits Special Thanks header.
TextEn_CreditsSpecialThanks:
	from_rom 3c:4ace
	from_rom text

; Credits closing message.
TextEn_CreditsThanksPlaying:
	from_rom 3c:4adf
	from_rom text

; Main menu items (Start Game, Options, Password).
TextEn_MainMenu:
	from_rom 3c:4af8
	from_rom text

; Options menu items (Music, Difficulty, Back).
TextEn_OptionsMenu:
	from_rom 3c:4b19
	from_rom text

; Right-aligned Music: Off setting.
TextEn_MusicOff:
	from_rom 3c:4b34
	from_rom text

; Right-aligned Music: Low setting.
TextEn_MusicLow:
	from_rom 3c:4b3a
	from_rom text

; Right-aligned Music: High setting.
TextEn_MusicHigh:
	from_rom 3c:4b40
	from_rom text

; Right-aligned Difficulty: Easy setting.
TextEn_DiffEasy:
	from_rom 3c:4b47
	from_rom text

; Right-aligned Difficulty: Hard setting.
TextEn_DiffHard:
	from_rom 3c:4b4e
	from_rom text

; Incorrect password message.
TextEn_IncorrectPassword:
	from_rom 3c:4b55
	from_rom text

; Title screen Press Start prompt.
TextEn_PressStart:
	from_rom 3c:4b6e
	from_rom text

POPC
