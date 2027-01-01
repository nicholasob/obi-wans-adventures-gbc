; Advance the audio driver once, restoring the caller's ROM and WRAM banks.
TickSoundDriver:
	ldh a, [hRomBank]
	ld e, a
	ldh a, [rWBK]
	ld d, a
	push de
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, BANK(UpdateAudioDriver)
	set_rom_bank
	call UpdateAudioDriver
	pop de
	ld a, e
	set_rom_bank
	ld a, d
	ldh [rWBK], a
	ret

; Initialize the audio driver and apply the configured music volume.
InitializeSoundDriver:
	ldh a, [hRomBank]
	ld e, a
	ldh a, [rWBK]
	ld d, a
	push de
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, BANK(InitAudioDriver)
	set_rom_bank
	ld a, $81
	ld c, LOW(hRomBank)
	call InitAudioDriver
	ld a, [wMusicVolume]
	dec a
	ld a, $0f
	jr nz, .setVolume
	ld a, $04
.setVolume:
	call SetMusicMasterVolume
	pop de
	ld a, e
	set_rom_bank
	ld a, d
	ldh [rWBK], a
	ret

; Play sound effect A unless sound is off. Returns its handle in B, 0 if no channel was free.
PlaySound:
	ld b, $ff
; The same at volume B (0 to 15). $ff takes the default volume of the effect.
.atVolume:
	ld c, a
	ld a, [wSoundEnabled]
	or a, a
	ret z
	ldh a, [hRomBank]
	ld e, a
	ldh a, [rWBK]
	ld d, a
	push de
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, BANK(StartSoundEffect)
	set_rom_bank
	ld a, c
	ld c, $01
	call StartSoundEffect
	ld b, a
	pop de
	ld a, e
	set_rom_bank
	ld a, d
	ldh [rWBK], a
	ret

; Release the sound effect identified by A if it is active.
ReleaseSoundEffect:
	ld hl, ReleaseEffect
	ld b, a
	jr PlayMusic.callDriver

; Set the volume of active sound effect A. Unreferenced. Quirk: PlayMusic.callDriver replaces the volume in E by the
; caller's ROM bank.
SetSoundEffectVolume:
	ld hl, SetEffectVolume
	ld b, a
	jr PlayMusic.callDriver

; Set the music volume to A (0 to 15) unless music is switched off.
SetMusicVolume:
	ld hl, SetMusicMasterVolume
	jr PlayMusic.callIfMusicOn

; Look up active sound effect B. Returns Z if the driver finds no match.
FindActiveSoundEffect:
	ld hl, FindEffectChannel
	jr PlayMusic.callDriver

; Start music track A if music volume is enabled.
PlayMusic:
	ld hl, StartMusic
.callIfMusicOn:
	ld b, a
	ld a, [wMusicVolume]
	or a, a
	ret z
.callDriver:
	ldh a, [hRomBank]
	ld e, a
	ldh a, [rWBK]
	ld d, a
	push de
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, BANK(StartMusic)
	set_rom_bank
	ld a, b
	rst CallHl
	pop de
	ld a, e
	set_rom_bank
	ld a, d
	ldh [rWBK], a
	ret

; Set the pitch of the active sound effect with handle B to DE (D = note, E = fraction).
; Leaves WRAM bank 7 selected.
SetSoundEffectPitch:
	ldh a, [hRomBank]
	push af
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, BANK(SetEffectPitch)
	set_rom_bank
	ld a, b
	call SetEffectPitch
	pop af
	set_rom_bank
	ret

; Stop music and release hardware channels that have no active effect.
StopMusic:
	ld hl, StopMusicTrack
	jr ResumeMusic.callDriver

; Clear music and sound effect state and release all four audio channels.
StopAllAudio:
	ld hl, StopAllChannels
	jr ResumeMusic.callDriver

; Stop all audio and disable the hardware audio unit.
DisableAudio:
	ld hl, DisableAudioDriver
	jr ResumeMusic.callDriver

; Pause the current music track and release channels available to music.
PauseMusic:
	ld hl, PauseMusicTrack
	jr ResumeMusic.callDriver

; Resume music if paused.
ResumeMusic:
	ld hl, ResumeMusicTrack
.callDriver:
	ldh a, [hRomBank]
	ld e, a
	ldh a, [rWBK]
	ld d, a
	push de
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, BANK(ResumeMusicTrack)
	set_rom_bank
	rst CallHl
	pop de
	ld a, e
	set_rom_bank
	ld a, d
	ldh [rWBK], a
	ret

; Save the driver's 82-byte music state in the work buffer at the start of WRAM bank 7.
SaveMusicState:
	ld hl, SaveMusicPlayback
	jr RestoreMusicState.copyState

; Restore the driver's 82-byte music state from the work buffer.
RestoreMusicState:
	ld hl, RestoreMusicPlayback
.copyState:
	ldh a, [hRomBank]
	ld e, a
	ldh a, [rWBK]
	ld d, a
	push de
	ld a, BANK(wMusicFlags)
	ldh [rWBK], a
	ld a, BANK(SaveMusicPlayback)
	set_rom_bank
	ld c, $52
	call CallWithSoundWorkBuffer
	pop de
	ld a, e
	set_rom_bank
	ld a, d
	ldh [rWBK], a
	ret

; Call HL with HL replaced by the base of the sound work buffer.
CallWithSoundWorkBuffer:
	push hl
	ld hl, wMusicStateBuffer
	ret
