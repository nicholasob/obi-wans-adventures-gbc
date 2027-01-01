; State GAME_LANGUAGE_SELECT: the language selection. Initializes display mode 1, clears object/sprite state,
; initializes the sound driver, spawns TYPE_LANGUAGE_MENU (UpdateLanguageMenu, update list 1), and runs frames.
LanguageSelectState:
	ld a, $01
	ld [wDisplayInterruptMode], a
	call InstallDisplayInterrupts
	call ResetObjects
	call ResetSpriteDrawList
	call SetPalettesBlack
	call InitializeSoundDriver
	call AllocateObjectSlot
	jr c, .run
	ld [hl], TYPE_LANGUAGE_MENU
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList1)
.run:
	jp RunFrames

; State GAME_LEGAL_NOTICE (initial boot state set by RunGame). Displays the
; legal notice and switches to GAME_LANGUAGE_SELECT.
LegalNoticeState:
	ld a, $01
	ld [wDisplayInterruptMode], a
	call InstallDisplayInterrupts
	ld a, $01
	ld [wSoundInMainLoop], a
	call ClearOamAndUpload
	call SetPalettesWhite
	ld de, LegalScreenScript
	call ShowTextScreen
	xor a, a
	ld [wStateRunning], a
	ld a, GAME_LANGUAGE_SELECT
	ld [wGameState], a
	jp ResetSpriteDrawList

; State GAME_INTRO. Shows OpeningPictureSequence, starts music track $0f, shows
; IntroPictureSequence, and jumps to FinishIntroState.
InitIntroState:
	ld a, $01
	ld [wDisplayInterruptMode], a
	call InstallDisplayInterrupts
	ld a, $01
	ld [wSoundInMainLoop], a
	call ClearOamAndUpload
	ld hl, OpeningPictureSequence
	ld a, $03
	call ShowImageSequence
	call InitializeSoundDriver
	ld a, $0f
	rst RstPlayMusic
	ld hl, IntroPictureSequence
	ld a, $02
	call ShowImageSequence
	xor a, a
	ld [wSoundInMainLoop], a
	jr FinishIntroState
	; Unreachable dead code left before FinishIntroState.
	pop hl
	call WaitVBlank
	call DisableStatInterrupt
	xor a, a
	ld [wSoundInMainLoop], a
	call ClearScreenAndPalettes

; Enable Timer interrupt (IE_TIMER, bit 2 of rIE), clear WRAM banks 1..7, set
; LCDC_BLOCK01 (bit 4 of wLcdc), and switch to GAME_PRESS_START.
FinishIntroState:
	di
	ld hl, rIE
	set 2, [hl]
	xor a, a
	ldh [rIF], a
	ei
	call ClearWramBanks
	ld hl, wLcdc
	set 4, [hl]
	ld a, GAME_PRESS_START
	ld [wGameState], a
	ret

; Clear $d000..$deff ($0f00 bytes) in each WRAM bank 1 through 7.
ClearWramBanks:
	ld bc, $0701 ; constant, B = 7 banks, C = starting WRAM bank 1
.nextBank:
	push bc
	ld a, c
	ldh [rWBK], a
	ld hl, wBankedRamStart
	ld bc, $0f00 ; constant, bytes to clear per bank ($d000..$deff)
	xor a, a
	call FillBytesHl
	pop bc
	inc c
	dec b
	jr nz, .nextBank
	ret

; Unreferenced. Copy ASCII text from HL (offset by -$20, stopping at any byte < $20)
; to tilemap DE (VRAM bank 0) with attribute B (VRAM bank 1).
CopyAsciiTextToVram:
	xor a, a
	ldh [rVBK], a
.waitTile:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitTile
	ld a, [hl+]
	sub a, $20
	ret c
	ld [de], a
	ld a, $01
	ldh [rVBK], a
.waitAttr:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitAttr
	ld a, b
	ld [de], a
	inc e
	jr CopyAsciiTextToVram

; Unreferenced. Wait for B VBlank interrupts.
WaitVBlanks:
	call WaitVBlank
	dec b
	jr nz, WaitVBlanks
	ret

; Zero the 160-byte OAM shadow buffer at wShadowOam, wait for VBlank, and run OAM DMA.
ClearOamAndUpload:
	ld hl, wShadowOam
	ld b, $a0
	xor a, a
.clear:
	ld [hl+], a
	dec b
	jr nz, .clear
	call WaitVBlank
	jp hOamDma
