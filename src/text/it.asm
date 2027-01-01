; Italian text scripts. The records after $ff in bank 3c point at them. Format: RenderTextScript.

INCLUDE "text.inc"

PUSHC
SETCHARMAP game_text

; Italian. Password label with 5 dynamic character slots ($c0-$c4).
TextIt_PasswordPrompt:
	from_rom 02:4005
	from_rom text

; Italian. Incorrect password message.
TextIt_IncorrectPassword:
	from_rom 02:401f
	from_rom text

; Italian. Main menu items (Start Game, Options, Password).
TextIt_MainMenu:
	from_rom 02:403c
	from_rom text

; Italian. Options menu items (Music, Difficulty, Back).
TextIt_OptionsMenu:
	from_rom 02:4069
	from_rom text

; Italian. Right-aligned Music: Off setting.
TextIt_MusicOff:
	from_rom 02:4089
	from_rom text

; Italian. Right-aligned Music: Low setting.
TextIt_MusicLow:
	from_rom 02:408e
	from_rom text

; Italian. Right-aligned Music: High setting.
TextIt_MusicHigh:
	from_rom 02:4096
	from_rom text

; Italian. Right-aligned Difficulty: Easy setting.
TextIt_DiffEasy:
	from_rom 02:409d
	from_rom text

; Italian. Right-aligned Difficulty: Hard setting.
TextIt_DiffHard:
	from_rom 02:40a6
	from_rom text

; Italian. Level 1 title card.
TextIt_Level1:
	from_rom 02:40ad
	from_rom text

; Italian. Level 2 title card.
TextIt_Level2:
	from_rom 02:40da
	from_rom text

; Italian. Level 3 title card.
TextIt_Level3:
	from_rom 02:4115
	from_rom text

; Italian. Level 4 title card.
TextIt_Level4:
	from_rom 02:4135
	from_rom text

; Italian. Level 5 title card (Coruscant line is inline in the script).
TextIt_Level5:
	from_rom 02:4155
	from_rom text

; Italian. Level 6 title card.
TextIt_Level6:
	from_rom 02:4161
	from_rom text

; Italian. Level 7 title card.
TextIt_Level7:
	from_rom 02:4184
	from_rom text

; Italian. Level 8 title card.
TextIt_Level8:
	from_rom 02:41a4
	from_rom text

; Italian. Level 9 title card.
TextIt_Level9:
	from_rom 02:41ce
	from_rom text

; Italian. Level 1 intro dialogue, line 1.
TextIt_Intro1a:
	from_rom 02:41ef
	from_rom text

; Italian. Level 1 intro dialogue, line 2.
TextIt_Intro1b:
	from_rom 02:422d
	from_rom text

; Italian. Level 2 intro dialogue, line 1.
TextIt_Intro2a:
	from_rom 02:42ad
	from_rom text

; Italian. Level 2 intro dialogue, line 2.
TextIt_Intro2b:
	from_rom 02:4348
	from_rom text

; Italian. Level 2 outro dialogue, line 1.
TextIt_Outro2a:
	from_rom 02:43cb
	from_rom text

; Italian. Level 2 outro dialogue, line 2.
TextIt_Outro2b:
	from_rom 02:440c
	from_rom text

; Italian. Level 3 intro dialogue.
TextIt_Intro3:
	from_rom 02:4438
	from_rom text

; Italian. Level 4 intro dialogue, line 1.
TextIt_Intro4a:
	from_rom 02:44c9
	from_rom text

; Italian. Level 4 intro dialogue, line 2.
TextIt_Intro4b:
	from_rom 02:452e
	from_rom text

; Italian. Level 4 outro dialogue.
TextIt_Outro4:
	from_rom 02:459e
	from_rom text

; Italian. Level 5 intro dialogue.
TextIt_Intro5:
	from_rom 02:45d2
	from_rom text

; Italian. Level 5 outro dialogue, line 1.
TextIt_Outro5a:
	from_rom 02:4668
	from_rom text

; Italian. Level 5 outro dialogue, line 2.
TextIt_Outro5b:
	from_rom 02:46d0
	from_rom text

; Italian. Level 6 intro dialogue, line 1.
TextIt_Intro6a:
	from_rom 02:4736
	from_rom text

; Italian. Level 6 intro dialogue, line 2.
TextIt_Intro6b:
	from_rom 02:47ab
	from_rom text

; Italian. Level 7 intro dialogue, line 1.
TextIt_Intro7a:
	from_rom 02:483f
	from_rom text

; Italian. Level 7 intro dialogue, line 2.
TextIt_Intro7b:
	from_rom 02:48ae
	from_rom text

; Italian. Level 7 intro dialogue, line 3.
TextIt_Intro7c:
	from_rom 02:494f
	from_rom text

; Italian. Level 7 intro dialogue, line 4.
TextIt_Intro7d:
	from_rom 02:49dd
	from_rom text

; Italian. Level 8 outro dialogue, line 1.
TextIt_Outro8a:
	from_rom 02:4a82
	from_rom text

; Italian. Level 8 outro dialogue, line 2.
TextIt_Outro8b:
	from_rom 02:4afc
	from_rom text

; Italian. Failure message for killing too many civilians.
TextIt_CiviliansKilled:
	from_rom 02:4b68
	from_rom text

; Unreferenced. Italian. Failure message for failing to find a safe path for the Queen.
TextIt_UnusedQueenFailed:
	from_rom 02:4bc5
	from_rom text

; Italian. Ending congratulations text.
TextIt_Ending:
	from_rom 02:4c24
	from_rom text

; Italian. Credits role header for Gordon Hall.
TextIt_CreditsTeamLead:
	from_rom 02:4c4b
	from_rom text

; Italian. Credits Special Thanks header.
TextIt_CreditsSpecialThanks:
	from_rom 02:4c69
	from_rom text

; Italian. Credits closing message.
TextIt_CreditsThanksPlaying:
	from_rom 02:4c7a
	from_rom text

; Italian. Level complete message.
TextIt_LevelComplete:
	from_rom 02:4ca0
	from_rom text

; Italian. Title screen Press Start prompt.
TextIt_PressStart:
	from_rom 02:4cb5
	from_rom text

POPC
