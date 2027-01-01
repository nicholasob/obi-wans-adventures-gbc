; Object palette 5 colors 1..3 (BGR555: dark gray, cream, bright red).
; Expanded into wObjPal5Colors (WRAM bank 3) at level start.
ObjPalette5Colors:
	from_rom 01:4000
	dw ?*3 ; constant, BGR555 colors

; Default object palette 6 colors 1..3 (BGR555: red, pink-red, white).
; Expanded into wObjPal6Colors when LevelObjPalette6Select[wLevel] is 0.
ObjPalette6DefaultColors:
	from_rom 01:4006
	dw ?*3 ; constant, BGR555 colors

; Alternate object palette 6 colors 1..3 (BGR555: green, light green, white).
; Expanded into wObjPal6Colors when LevelObjPalette6Select[wLevel] is nonzero.
ObjPalette6AltColors:
	from_rom 01:400c
	dw ?*3 ; constant, BGR555 colors

; Object palette 7 colors 1..3 (BGR555: blue, cyan-blue, white; lightsaber/player bolts).
; Expanded into wObjPal7Colors (WRAM bank 3) at level start.
ObjPalette7Colors:
	from_rom 01:4012
	dw ?*3 ; constant, BGR555 colors

; Per-level selector (wLevel 0..8): 0 uses ObjPalette6DefaultColors, 1 uses ObjPalette6AltColors.
LevelObjPalette6Select:
	db 0, 0, 0, 0, 0, 1, 1, 0, 0

; State GAME_START_LEVEL: initialize a level fresh (password, level intro text, room counters,
; enemy health, lives=3) and fall through into RespawnLevel and LoadAndStartRoom.
StartLevel:
	call ResetDisplayForScreen
	call GenerateLevelPassword
	call InitializeSoundDriver
	ld a, $01
	ld [wSoundInMainLoop], a
	ld a, [wLevel]
	ld [wLevelAtIntro], a
	ld a, $0e
	rst RstPlayMusic
	call ShowLevelIntroScreen
	xor a, a
	ld [wLevelStartZero], a
	ld [wLevelIntroScratch], a
	call UnpackAsciiFontToVram0
	call ShowWhitePalettes
	xor a, a
	ld [wMapScrollDisabled], a
	ld [wScrollYOffset], a
	ld b, $40
	ld hl, wRoomCounters
	xor a, a
.clearCounters:
	ld [hl+], a
	dec b
	jr nz, .clearCounters
	call StopMusic
	xor a, a
	ld [wCiviliansFreed], a
	ld [wCiviliansKilled], a
	ld [wSpecialExitFlag], a
	ld a, [wDifficulty]
	or a, a
	ld a, [wLevel]
	jr z, .baseEnemyHealth
	add a, $04
.baseEnemyHealth:
	add a, $02
	ld [wEnemyBaseHealth], a
	xor a, a
	ld [wRoomEntryIndex], a
	ld a, $03
	ld [wPlayerLives], a
	xor a, a
	ld [wLevelStateInitialized], a

; State GAME_RESPAWN (also reached by fall-through from StartLevel): reload level graphics,
; object palettes 5..7, HUD, and room entry table without resetting lives or room state.
; Tail-calls rst RstPlayMusic, which returns straight into LoadAndStartRoom below.
RespawnLevel:
	ld a, [wPlayerForce]
	cp a, $05
	jr nc, .forceOk
	ld a, $05
	ld [wPlayerForce], a
.forceOk:
	xor a, a
	ld [wDeathCounted], a
	ld [wDisplayInterruptMode], a
	call InstallDisplayInterrupts
	call CopyLevelEntryTable
	ld a, $83
	ld [wLcdc], a
	ld a, BANK(wObjPal5Colors)
	ldh [rWBK], a
	ld de, ObjPalette5Colors
	ld hl, wObjPal5Colors
	ld a, $03
	call ExpandBgr555Colors
	ld a, [wLevel]
	add a, LOW(LevelObjPalette6Select)
	ld l, a
	ld h, HIGH(LevelObjPalette6Select)
	ld a, [hl]
	or a, a
	ld de, ObjPalette6DefaultColors
	jr z, .expandPal6
	ld de, ObjPalette6AltColors
.expandPal6:
	ld hl, wObjPal6Colors
	ld a, $03
	call ExpandBgr555Colors
	ld de, ObjPalette7Colors
	ld hl, wObjPal7Colors
	ld a, $03
	call ExpandBgr555Colors
	ld a, WEAPON_SABER
	ld [wPlayerWeapon], a
	call LoadHudGraphics
	ld a, BANK(wLevelRoomEntries)
	ldh [rWBK], a
	ld hl, wLevelRoomEntries
	ld de, $0005 ; constant, remaining bytes per 6-byte room entry
	ld bc, $0020 ; constant, B = max room index (0), C = 32 entries
.findMaxRoom:
	ld a, [hl+]
	cp a, $ff
	jr z, .skipEntry
	cp a, b
	jr c, .skipEntry
	ld b, a
.skipEntry:
	add hl, de
	dec c
	jr nz, .findMaxRoom
	ld a, b
	ld [wMaxRoomIndex], a
	ld a, [wLevelStateInitialized]
	or a, a
	jr nz, .roomsReady
	inc a
	ld [wLevelStateInitialized], a
	ld a, b
	inc a
	ld [wObjStateCursor], a
	ld hl, wRoomObjStates
	xor a, a
	ld c, a
.clearObjStates:
	ld [hl+], a
	dec c
	jr nz, .clearObjStates
	xor a, a
	ld hl, wRoomVisited
.clearVisited:
	ld [hl+], a
	dec b
	jr nz, .clearVisited
.roomsReady:
	ld a, PLAYER_INIT
	ld [wPlayerState], a
	ld a, [wLevel]
	ld l, a
	ld h, HIGH(LevelMusicTracks)
	ld a, [hl]
	; Returns directly into LoadAndStartRoom.
	rst RstPlayMusic

; State GAME_LOAD_ROOM (also entered after RespawnLevel's rst RstPlayMusic): load the room selected by
; wRoomEntryIndex from wLevelRoomEntries, restore or save checkpoint state, load map and objects,
; fade in from white to normal ($21), and jump into RunFrames.
LoadAndStartRoom:
	ld a, BANK(wLevelRoomEntries)
	ldh [rWBK], a
	ld a, [wRoomEntryIndex]
	ld b, a
	add a, a
	add a, b
	add a, a
	ld l, a
	ld h, HIGH(wLevelRoomEntries)
	ld a, [hl+]
	ld [wRoomIndex], a
	ld [wRoomAtEntry], a
	ld a, [hl+]
	ld [wPlayerStartX], a
	ld a, [hl+]
	ld [wPlayerStartXHi], a
	ld a, [hl+]
	ld [wPlayerStartY], a
	ld a, [hl+]
	ld [wPlayerStartYHi], a
	ld a, [hl+]
	ld [wPlayerStartWaypoint], a
	ld a, TYPE_PLAYER
	ld [wPlayerObject], a
	ld a, LOW(wObjectUpdateList1)
	ld [wPlayerList], a
	ld a, [wGameState]
	cp a, GAME_RESPAWN
	jr nz, .saveCheckpoint
	ld hl, wRoomObjStates
	ld de, wCheckpointObjStates
.restoreObjStates:
	ld a, [de]
	ld [hl+], a
	inc e
	jr nz, .restoreObjStates
	ld hl, wRoomCounters
	ld de, wCheckpointRoomCounters
	ld b, $40
.restoreCounters:
	ld a, [de]
	ld [hl+], a
	inc de
	dec b
	jr nz, .restoreCounters
	ld a, [wCheckpointForce]
	ld [wPlayerForce], a
	ld a, [wCheckpointAmmo]
	ld [wPlayerAmmo], a
	call UpdateHudForceBar
	call UpdateHudAmmo
	jr .loadRoom

.saveCheckpoint:
	ld a, [wRoomIndex]
	add a, LOW(wRoomVisited)
	ld l, a
	ld h, HIGH(wRoomVisited)
	ld a, [hl]
	or a, a
	jr nz, .loadRoom
	inc [hl]
	ld hl, wRoomObjStates
	ld de, wCheckpointObjStates
.saveObjStates:
	ld a, [hl+]
	ld [de], a
	inc e
	jr nz, .saveObjStates
	ld hl, wRoomCounters
	ld de, wCheckpointRoomCounters
	ld b, $40
.saveCounters:
	ld a, [hl+]
	ld [de], a
	inc de
	dec b
	jr nz, .saveCounters
	ld a, [wPlayerForce]
	ld [wCheckpointForce], a
	ld a, [wPlayerAmmo]
	ld [wCheckpointAmmo], a
.loadRoom:
	xor a, a
	ld [wExitFadePending], a
	call ShowWhitePalettes
	ld hl, vTileMap0
	call ClearVramTilesBothBanks
	call ClearObjectLists
	call LoadRoomMap
	call BuildMapRowPointers
	call ResetSpriteDrawList
	call ResetObjects
	call SpawnRoomObjects
	call ClearBoltList
	call ReadJoypad
	call InstallRasterPaletteHandler
	call UpdateObjects
	call PrimeRasterPaletteHandler
	ld a, $ff
	ld [wPaletteFadeApplied], a
	ld a, $40
	ld [wPaletteFadeTarget], a
	ld [wPaletteFade], a
	ld a, $ff
	ld [wPaletteFadeApplied], a
	ld a, $00
	ld [wPaletteFadeStepFrac], a
	ld a, $04
	ld [wPaletteFadeStep], a
	ld a, $21
	ld [wPaletteFadeTarget], a
	jp RunFrames

; State GAME_NEW_GAME: reset player stats for a new game and switch to GAME_START_LEVEL.
StartNewGameState:
	ld a, GAME_START_LEVEL
	ld [wGameState], a
	ld [wStateRunning], a ; 0 ends RunFrames, so GAME_START_LEVEL must stay 0
	ld a, $03
	ld [wPlayerLives], a
	ld a, $15
	ld [wPlayerAmmo], a
	ld a, $05
	ld [wPlayerForce], a
	ld a, $0a
	ld [wPlayerHealth], a
	ld a, $a4
	ld [wRoomIndex], a
	call ResetObjects
	jp ResetSpriteDrawList

; State GAME_OVER: display game over text screen (GameOverEnItScript for English and Italian, else GameOverOtherLangScript),
; play music $0d then $0f, and switch to GAME_INIT_MENU.
GameOverState:
	call ResetDisplayForScreen
	call FillSolidBgScreen
	call StopAllAudio
	ld a, $01
	ld [wSoundInMainLoop], a
	ld a, $0d
	rst RstPlayMusic
	ld a, $01
	ld [wSoundInMainLoop], a
	ld a, [wLanguage]
	or a, a
	ld de, GameOverEnItScript
	jr z, .showText
	cp a, $02
	jr z, .showText
	ld de, GameOverOtherLangScript
.showText:
	call ShowTextScreen
	call ResetSpriteDrawList
	call ResetObjects
	ld a, GAME_INIT_MENU
	ld [wGameState], a
	ld a, $0f
	rst RstPlayMusic
	ret

; State GAME_FALL_DEATH: fall death screen. Play SFX $24, display FallDeathPicture,
; and transition to RespawnLevel (state GAME_RESPAWN).
FallDeathState:
	ld a, $01
	ld [wDisplayInterruptMode], a
	call InstallDisplayInterrupts
	call ClearOamAndUpload
	call StopAllAudio
	ld a, $01
	ld [wSoundInMainLoop], a
	ld a, $24
	rst RstPlaySound
	ld hl, FallDeathPicture
	xor a, a
	call ShowTimedRasterScreen
	ld a, GAME_RESPAWN
	ld [wGameState], a
	xor a, a
	ld [wStateRunning], a
	ret

; State GAME_LEVEL_COMPLETE: level complete screen. Display LevelCompleteEnScript or
; LevelCompleteOtherLangScript, show the level outro, advance wLevel (wrapping 9 -> 0), reset
; wRoomIndex, and switch to GAME_START_LEVEL.
LevelCompleteState:
	call ResetDisplayForScreen
	call FillSolidBgScreen
	call StopAllAudio
	ld a, $01
	ld [wSoundInMainLoop], a
	ld a, $01
	rst RstPlayMusic
	ld a, [wLanguage]
	or a, a
	ld de, LevelCompleteEnScript
	jr z, .showText
	ld de, LevelCompleteOtherLangScript
.showText:
	call ShowTextScreen
	call ShowLevelOutroScreen
	ld a, [wLevel]
	inc a
	cp a, LEVEL_COUNT
	jr c, .storeLevel
	xor a, a
.storeLevel:
	ld [wLevel], a
	xor a, a
	ld [wRoomIndex], a
	call ResetSpriteDrawList
	call ResetObjects
	xor a, a ; GAME_START_LEVEL
	ld [wGameState], a
	xor a, a
	ld [wStateRunning], a
	ret

; State GAME_CIVILIANS_KILLED, set by CivilianDeath when the third civilian dies: show the civilians killed text, decrement wPlayerLives, and switch to GAME_START_LEVEL, or to GAME_OVER if there were none left.
CiviliansKilledState:
	call ResetDisplayForScreen
	call FillSolidBgScreen
	ld hl, wLcdc
	set 4, [hl]
	call StopAllAudio
	ld a, $01
	ld [wSoundInMainLoop], a
	ld a, [wLanguage]
	or a, a
	ld de, CiviliansKilledEnScript
	jr z, .showText
	ld de, CiviliansKilledOtherLangScript
.showText:
	call ShowTextScreen
	call ResetSpriteDrawList
	call ResetObjects
	xor a, a ; GAME_START_LEVEL, and 0 ends RunFrames
	ld [wGameState], a
	ld [wStateRunning], a
	ld a, [wPlayerLives]
	dec a
	ld [wPlayerLives], a
	inc a
	ret nz
	ld a, GAME_OVER
	ld [wGameState], a
	ret

; State GAME_ENDING_TEXT: ending and credits text (CreditsScript) with music track 0, disables audio, switches to GAME_INTRO.
EndingTextState:
	call ResetDisplayForScreen
	call StopAllAudio
	ld a, $01
	ld [wSoundInMainLoop], a
	ld a, $00
	rst RstPlayMusic
	call FillSolidBgScreen
	ld hl, wLcdc
	set 4, [hl]
	ld de, CreditsScript
	call ShowTextScreen
	call DisableAudio
	xor a, a
	ld [wStateRunning], a
	ld a, GAME_INTRO
	ld [wGameState], a
	ret

; Load and display raster image descriptor HL onto vTileMap0 with fade-in/out.
; Waits up to 150 frames (longer while A != 0, wMusicVolume != 0, and sound flags
; wMusicFlags & $0f or wLaneActive are nonzero), skipping early on A, B, Select or Start.
ShowTimedRasterScreen:
	ld bc, vTileMap0
	ldh [hWaitForMusic], a
	push bc
	push hl
	call ClearOamAndUpload
	call FillSolidBgScreen
	xor a, a
	ld [hShownScrollX], a
	ld [hShownScrollY], a
	ldh [rSCX], a
	ldh [rSCY], a
	ld [wScrollY], a
	ld [wScrollX], a
	ld hl, wLcdc
	set 4, [hl]
	call InitRasterStatHandler
	ld a, $c4
	call BuildFadeTable
	pop hl
	pop bc
	call LoadRasterImage
	call BuildFadedRasterPalettes
	call ReadJoypad
	ld a, $01
	call FadeInRasterImage
	ld b, $96
.wait:
	call WaitVBlank
	push bc
	call ReadJoypad
	pop bc
	ld a, [wJoypadPressed]
	and a, PAD_BUTTONS
	jr nz, .fadeOut
	dec b
	jr nz, .wait
	ldh a, [hWaitForMusic]
	or a, a
	jr z, .fadeOut
	ld a, [wMusicVolume]
	or a, a
	jr z, .fadeOut
	inc b
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, [wMusicFlags]
	and a, $0f
	jr nz, .wait
	ld a, [wLaneActive]
	or a, a
	jr nz, .wait
.fadeOut:
	ld a, $01
	call FadeOutRasterImage
	call StopAllAudio
	call WaitVBlank
	call DisableStatInterrupt
	xor a, a
	ld [wSoundInMainLoop], a
	jp ClearScreenAndPalettes

; Switch to display interrupt mode 1, zero scroll registers, and clear shadow OAM.
ResetDisplayForScreen:
	ld a, $01
	ld [wDisplayInterruptMode], a
	call InstallDisplayInterrupts
	xor a, a
	ld [hShownScrollX], a
	ld [hShownScrollY], a
	ld [wScrollY], a
	ldh [rSCX], a
	ldh [rSCY], a
	jp ClearOamAndUpload
