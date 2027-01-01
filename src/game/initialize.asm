; Initialize HRAM (writing the OAM DMA routine at hOamDma and clearing hRomBank..hHoverPhaseTicks + 1,
; keeping hIsColor), LCD/timer/sound registers, window position, joypad masks,
; interrupt handlers, audio volume, and RNG seed, then branch to RunGame on GBC
; or ShowColorOnlyMessage on DMG.
InitializeSystem:
	ld hl, hOamDma
	; Write 10-byte OAM DMA routine: ld a, $c6 / ldh [rDMA], a / ld a, $28 / dec a / jr nz, -3 / ret
	ld [hl], $3e
	inc l
	ld [hl], $c6
	inc l
	ld [hl], $e0
	inc l
	ld [hl], $46
	inc l
	ld [hl], $3e
	inc l
	ld [hl], $28
	inc l
	ld [hl], $3d
	inc l
	ld [hl], $20
	inc l
	ld [hl], $fd
	inc l
	ld [hl], $c9
	inc l
	inc l ; skip hIsColor at $ff8a
	ld b, $75
	xor a, a
.clearHram:
	ld [hl+], a
	dec b
	jr nz, .clearHram
	ldh [rTIMA], a
	ldh [rTMA], a
	ldh [rTAC], a
	ld [wScrollX], a
	ldh [rSCX], a
	ld [wScrollY], a
	ldh [rSCY], a
	ldh [hFrameCounter], a
	ldh [hFrameCounter + 1], a
	ldh [rAUDENA], a
	ld a, $44
	ldh [rSTAT], a
	ld a, $a0
	ld [wWinX], a
	ldh [rWX], a
	ld a, $90
	ld [wWinY], a
	ldh [rWY], a
	ld a, $83
	ld [wLcdc], a
	call hOamDma
	ld a, $ff
	ld [wJoypadMask], a
	xor a, a
	ld [wJoypadForced], a
	call ResetInterruptHandlers
	ld a, $02
	ld [wMusicVolume], a
	dec a
	ld [wSoundEnabled], a
	ld a, [wLcdc]
	ldh [rLCDC], a
	ei
	ld a, $4d
	ldh [hRandom], a
	ld a, $4a
	ldh [hRandom + 1], a
	ldh a, [hIsColor]
	and a, a
	jp z, ShowColorOnlyMessage
	jp RunGame
	ds 123, 0 ; pad to page-aligned SpriteAnimTable
