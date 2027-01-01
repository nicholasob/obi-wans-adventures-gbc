; German text scripts. The records after $ff in bank 3c point at them. Format: RenderTextScript.

INCLUDE "text.inc"

PUSHC
SETCHARMAP game_text

; German. Level 1 title card.
TextDe_Level1:
	from_rom 3d:7376
	from_rom text

; German. Level 2 title card.
TextDe_Level2:
	from_rom 3d:739d
	from_rom text

; German. Level 3 title card.
TextDe_Level3:
	from_rom 3d:73cb
	from_rom text

; German. Level 4 title card.
TextDe_Level4:
	from_rom 3d:73e6
	from_rom text

; German. Level 5 title card (Coruscant line is inline in the script).
TextDe_Level5:
	from_rom 3d:7413
	from_rom text

; German. Level 6 title card.
TextDe_Level6:
	from_rom 3d:741d
	from_rom text

; German. Level 7 title card.
TextDe_Level7:
	from_rom 3d:743d
	from_rom text

; German. Level 8 title card.
TextDe_Level8:
	from_rom 3d:745a
	from_rom text

; German. Level 9 title card.
TextDe_Level9:
	from_rom 3d:747d
	from_rom text

; German. Level 1 intro dialogue, line 1.
TextDe_Intro1a:
	from_rom 3d:749c
	from_rom text

; German. Level 1 intro dialogue, line 2.
TextDe_Intro1b:
	from_rom 3d:74d8
	from_rom text

; German. Level 2 intro dialogue, line 1.
TextDe_Intro2a:
	from_rom 3d:7557
	from_rom text

; German. Level 2 intro dialogue, line 2.
TextDe_Intro2b:
	from_rom 3d:75df
	from_rom text

; German. Level 2 outro dialogue, line 1.
TextDe_Outro2a:
	from_rom 3d:7669
	from_rom text

; German. Level 2 outro dialogue, line 2.
TextDe_Outro2b:
	from_rom 3d:7697
	from_rom text

; German. Level 3 intro dialogue.
TextDe_Intro3:
	from_rom 3d:76bc
	from_rom text

; German. Level 4 intro dialogue, line 1.
TextDe_Intro4a:
	from_rom 3d:7743
	from_rom text

; German. Level 4 intro dialogue, line 2.
TextDe_Intro4b:
	from_rom 3d:77af
	from_rom text

; German. Level 4 outro dialogue.
TextDe_Outro4:
	from_rom 3d:782b
	from_rom text

; German. Level 5 intro dialogue.
TextDe_Intro5:
	from_rom 3d:785d
	from_rom text

; German. Level 5 outro dialogue, line 1.
TextDe_Outro5a:
	from_rom 3d:78ef
	from_rom text

; German. Level 5 outro dialogue, line 2.
TextDe_Outro5b:
	from_rom 3d:794f
	from_rom text

; German. Level 6 intro dialogue, line 1.
TextDe_Intro6a:
	from_rom 3d:79ad
	from_rom text

; German. Level 6 intro dialogue, line 2.
TextDe_Intro6b:
	from_rom 3d:7a2d
	from_rom text

; German. Level 7 intro dialogue, line 1.
TextDe_Intro7a:
	from_rom 3d:7ace
	from_rom text

; German. Level 7 intro dialogue, line 2.
TextDe_Intro7b:
	from_rom 3d:7b35
	from_rom text

; German. Level 7 intro dialogue, line 3.
TextDe_Intro7c:
	from_rom 3d:7bd2
	from_rom text

; German. Level 7 intro dialogue, line 4.
TextDe_Intro7d:
	from_rom 3d:7c6b
	from_rom text

; German. Level 8 outro dialogue, line 1.
TextDe_Outro8a:
	from_rom 3d:7d1f
	from_rom text

; German. Level 8 outro dialogue, line 2.
TextDe_Outro8b:
	from_rom 3d:7d99
	from_rom text

; German. Failure message for killing too many civilians.
TextDe_CiviliansKilled:
	from_rom 3d:7e01
	from_rom text

; Unreferenced. German. Failure message for failing to find a safe path for the Queen.
TextDe_UnusedQueenFailed:
	from_rom 3d:7e62
	from_rom text

; German. Ending congratulations text.
TextDe_Ending:
	from_rom 3d:7ebe
	from_rom text

; German. Credits role header for Gordon Hall.
TextDe_CreditsTeamLead:
	from_rom 3d:7ee6
	from_rom text

; German. Credits Special Thanks header.
TextDe_CreditsSpecialThanks:
	from_rom 3d:7f01
	from_rom text

; German. Credits closing message.
TextDe_CreditsThanksPlaying:
	from_rom 3d:7f14
	from_rom text

; German. Main menu items (Start Game, Options, Password).
TextDe_MainMenu:
	from_rom 3d:7f40
	from_rom text

; German. Options menu items (Music, Difficulty, Back).
TextDe_OptionsMenu:
	from_rom 3d:7f62
	from_rom text

; German. Right-aligned Music: Off setting.
TextDe_MusicOff:
	from_rom 3d:7f82
	from_rom text

; German. Right-aligned Music: Low setting.
TextDe_MusicLow:
	from_rom 3d:7f88
	from_rom text

; German. Right-aligned Music: High setting.
TextDe_MusicHigh:
	from_rom 3d:7f90
	from_rom text

; German. Right-aligned Difficulty: Easy setting.
TextDe_DiffEasy:
	from_rom 3d:7f97
	from_rom text

; German. Right-aligned Difficulty: Hard setting.
TextDe_DiffHard:
	from_rom 3d:7fa2
	from_rom text

; German. Incorrect password message.
TextDe_IncorrectPassword:
	from_rom 3d:7fad
	from_rom text

; German. Game over message.
TextDe_GameOver:
	from_rom 3d:7fc1
	from_rom text

; German. Level complete message.
TextDe_LevelComplete:
	from_rom 3d:7fcd
	from_rom text

; German. Title screen Press Start prompt.
TextDe_PressStart:
	from_rom 3d:7fdd
	from_rom text

; German. Password label with 5 dynamic character slots ($c0-$c4).
TextDe_PasswordPrompt:
	from_rom 3d:7fec
	from_rom text
	ds $8000 - @, 0

POPC
