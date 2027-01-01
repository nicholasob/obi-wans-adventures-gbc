; Spanish text scripts. The records after $ff in bank 3c point at them. Format: RenderTextScript.

INCLUDE "text.inc"

PUSHC
SETCHARMAP game_text

; Spanish. Main menu items (Start Game, Options, Password).
TextEs_MainMenu:
	from_rom 3d:6719
	from_rom text

; Spanish. Password label with 5 dynamic character slots ($c0-$c4).
TextEs_PasswordPrompt:
	from_rom 3d:6743
	from_rom text

; Spanish. Options menu items (Music, Difficulty, Back).
TextEs_OptionsMenu:
	from_rom 3d:6757
	from_rom text

; Spanish. Right-aligned Music: Off setting.
TextEs_MusicOff:
	from_rom 3d:6774
	from_rom text

; Spanish. Right-aligned Music: Low setting.
TextEs_MusicLow:
	from_rom 3d:6779
	from_rom text

; Spanish. Right-aligned Music: High setting.
TextEs_MusicHigh:
	from_rom 3d:6780
	from_rom text

; Spanish. Right-aligned Difficulty: Easy setting.
TextEs_DiffEasy:
	from_rom 3d:6787
	from_rom text

; Spanish. Right-aligned Difficulty: Hard setting.
TextEs_DiffHard:
	from_rom 3d:678f
	from_rom text

; Spanish. Level 1 title card.
TextEs_Level1:
	from_rom 3d:6799
	from_rom text

; Spanish. Level 2 title card.
TextEs_Level2:
	from_rom 3d:67c7
	from_rom text

; Spanish. Level 3 title card.
TextEs_Level3:
	from_rom 3d:6803
	from_rom text

; Spanish. Level 4 title card.
TextEs_Level4:
	from_rom 3d:681f
	from_rom text

; Spanish. Level 5 title card (Coruscant line is inline in the script).
TextEs_Level5:
	from_rom 3d:683d
	from_rom text

; Spanish. Level 6 title card.
TextEs_Level6:
	from_rom 3d:6847
	from_rom text

; Spanish. Level 7 title card.
TextEs_Level7:
	from_rom 3d:6866
	from_rom text

; Spanish. Level 8 title card.
TextEs_Level8:
	from_rom 3d:6881
	from_rom text

; Spanish. Level 9 title card.
TextEs_Level9:
	from_rom 3d:68a8
	from_rom text

; Spanish. Level 1 intro dialogue, line 1.
TextEs_Intro1a:
	from_rom 3d:68c4
	from_rom text

; Spanish. Level 1 intro dialogue, line 2.
TextEs_Intro1b:
	from_rom 3d:68fe
	from_rom text

; Spanish. Level 2 intro dialogue, line 1.
TextEs_Intro2a:
	from_rom 3d:6976
	from_rom text

; Spanish. Level 2 intro dialogue, line 2.
TextEs_Intro2b:
	from_rom 3d:6a06
	from_rom text

; Spanish. Level 2 outro dialogue, line 1.
TextEs_Outro2a:
	from_rom 3d:6a77
	from_rom text

; Spanish. Level 2 outro dialogue, line 2.
TextEs_Outro2b:
	from_rom 3d:6aa9
	from_rom text

; Spanish. Level 3 intro dialogue.
TextEs_Intro3:
	from_rom 3d:6ad9
	from_rom text

; Spanish. Level 4 intro dialogue, line 1.
TextEs_Intro4a:
	from_rom 3d:6b71
	from_rom text

; Spanish. Level 4 intro dialogue, line 2.
TextEs_Intro4b:
	from_rom 3d:6bd2
	from_rom text

; Spanish. Level 4 outro dialogue.
TextEs_Outro4:
	from_rom 3d:6c45
	from_rom text

; Spanish. Level 5 intro dialogue.
TextEs_Intro5:
	from_rom 3d:6c75
	from_rom text

; Spanish. Level 5 outro dialogue, line 1.
TextEs_Outro5a:
	from_rom 3d:6cfe
	from_rom text

; Spanish. Level 5 outro dialogue, line 2.
TextEs_Outro5b:
	from_rom 3d:6d68
	from_rom text

; Spanish. Level 6 intro dialogue, line 1.
TextEs_Intro6a:
	from_rom 3d:6dcb
	from_rom text

; Spanish. Level 6 intro dialogue, line 2.
TextEs_Intro6b:
	from_rom 3d:6e3e
	from_rom text

; Spanish. Level 7 intro dialogue, line 1.
TextEs_Intro7a:
	from_rom 3d:6ece
	from_rom text

; Spanish. Level 7 intro dialogue, line 2.
TextEs_Intro7b:
	from_rom 3d:6f41
	from_rom text

; Spanish. Level 7 intro dialogue, line 3.
TextEs_Intro7c:
	from_rom 3d:6fdf
	from_rom text

; Spanish. Level 7 intro dialogue, line 4.
TextEs_Intro7d:
	from_rom 3d:706e
	from_rom text

; Spanish. Level 8 outro dialogue, line 1.
TextEs_Outro8a:
	from_rom 3d:7116
	from_rom text

; Spanish. Level 8 outro dialogue, line 2.
TextEs_Outro8b:
	from_rom 3d:7196
	from_rom text

; Spanish. Failure message for killing too many civilians.
TextEs_CiviliansKilled:
	from_rom 3d:71fa
	from_rom text

; Unreferenced. Spanish. Failure message for failing to find a safe path for the Queen.
TextEs_UnusedQueenFailed:
	from_rom 3d:725c
	from_rom text

; Spanish. Ending congratulations text.
TextEs_Ending:
	from_rom 3d:72b1
	from_rom text

; Spanish. Credits role header for Gordon Hall.
TextEs_CreditsTeamLead:
	from_rom 3d:72d8
	from_rom text

; Spanish. Credits Special Thanks header.
TextEs_CreditsSpecialThanks:
	from_rom 3d:72f3
	from_rom text

; Spanish. Credits closing message.
TextEs_CreditsThanksPlaying:
	from_rom 3d:7310
	from_rom text

; Spanish. Incorrect password message.
TextEs_IncorrectPassword:
	from_rom 3d:7326
	from_rom text

; Spanish. Game over message.
TextEs_GameOver:
	from_rom 3d:7341
	from_rom text

; Spanish. Level complete message.
TextEs_LevelComplete:
	from_rom 3d:7355
	from_rom text

; Spanish. Title screen Press Start prompt.
TextEs_PressStart:
	from_rom 3d:7368
	from_rom text

POPC
