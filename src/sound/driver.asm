; Stop the music and any sample, free the four channels and start their release.
StopAllChannels:
	xor a, a
	ld [wMusicFlags], a
.freeChannels:
	xor a, a
	ld [wSampleMode], a
.nextChannel:
	push af
	ld [wScriptChannel], a
	ld c, a
	ld b, $00
	xor a, a
	ld hl, wChannelPriorities
	add hl, bc
	ld [hl], a
	sla c
	ld hl, wScriptPointers
	add hl, bc
	ld [hl+], a
	ld [hl], a
	call ReleaseChannel
	call ScriptNoteOff
	pop af
	inc a
	cp a, $04
	jr nz, .nextChannel
	ret

; Mark the driver uninitialized, stop everything and switch the sound hardware off.
DisableAudioDriver:
	xor a, a
	ld [wAudioReady], a
	call StopAllChannels
	xor a, a
	ldh [rAUDENA], a
	ret

; Play a 4-bit sample through the volume registers, blocking, with interrupts off. A = bank, HL = address, BC = blocks of 16 bytes,
; E = mask of buttons that abort. With CGB double speed on, it switches to single speed meanwhile. Unreferenced.
PlayPcmSample:
	di
	push af
	push hl
	ld a, [wAudioOptions]
	cp a, $81
	jr nz, .normalSpeed
	ld hl, rSPD
	bit 7, [hl]
	jr z, .normalSpeed
	call SwitchCpuSpeed
	pop hl
	pop af
	call PlayPcmSampleAtCurrentSpeed
	call SwitchCpuSpeed
	ret
.normalSpeed:
	pop hl
	pop af

; The same without the speed switch: sets channels 1 and 2 to a constant tone and calls PlayPcmLoop.
PlayPcmSampleAtCurrentSpeed:
	di
	ld [wSampleBank], a
	ld a, l
	ld [wSamplePointer], a
	ld a, h
	ld [wSamplePointer + 1], a
	ld a, e
	ld [wPcmAbortButtons], a
	push bc
	call StopAllChannels.freeChannels
	xor a, a
	ldh [rAUDENA], a
	ld a, $80
	ldh [rAUDENA], a
	ld a, $77
	ldh [rAUDVOL], a
	ld a, $33
	ldh [rAUDTERM], a
	ld a, $c0
	ldh [rAUD1LEN], a
	ldh [rAUD2LEN], a
	ld a, $f0
	ldh [rAUD1ENV], a
	ldh [rAUD2ENV], a
	ld a, $ff
	ldh [rAUD1LOW], a
	ldh [rAUD2LOW], a
	ld a, $87
	ldh [rAUD1HIGH], a
	ldh [rAUD2HIGH], a
	pop bc
	call PlayPcmLoop
	xor a, a
	ldh [rAUDENA], a
	ld a, $80
	ldh [rAUDENA], a
	ld a, $77
	ldh [rAUDVOL], a
	ei
	ret

; Toggle between single and double CPU speed, keeping rIE.
SwitchCpuSpeed:
	ld hl, rSPD
	set 0, [hl]
	ldh a, [rIE]
	ld l, a
	xor a, a
	ldh [rIE], a
	ldh [rIF], a
	ld a, $30
	ldh [rJOYP], a
	stop
	nop
	ld a, l
	ldh [rIE], a
	ret

; Play a wave sample that the timer interrupt streams, on channel 3 with top priority.
; A = bank, HL = address, BC = 16-byte blocks, DE = routine to call after the last block or 0 (kept in wPulseWidth).
; Unreferenced.
StartStreamedSample:
	push hl
	push af
	push bc
	push de
	xor a, a
	ld [wChannelPriorities + 2], a
	ld b, $ff
	ld c, $02
	ld hl, $0000
	inc a
	ld [wSoundTemp + 5], a
	call StartInstrument.claim
	pop de
	ld hl, wPulseWidth
	ld a, e
	ld [hl+], a
	ld [hl], d
	pop bc
	pop af
	pop hl
	ld [wSampleBank], a
	call SoundLoadWaveBlock
	bit 7, h
	jr z, .bankSet
	ld h, $40 ; constant, the sample continues at the start of the next ROM bank
	ld a, [wSampleBank]
	inc a
	ld [wSampleBank], a
.bankSet:
	push hl
	call StartTimerStream
	ld a, $50
	ld [wSampleMode], a
	ld hl, wSampleBlocks
	ld a, c
	ld [hl+], a
	ld a, b
	ld [hl+], a
	ld [hl], $00
	ld hl, wSamplePointer
	pop bc
	ld a, c
	ld [hl+], a
	ld [hl], b
	ld a, $ff
	ld c, $02
	call TriggerChannel
	ld a, $0f
	ld [wChannelVolumes + 2], a
	ld hl, wEnvelopeFlags + 2
	set 5, [hl]
	ret

; Stop the timer stream if one is running. Unreferenced.
StopStreamedSample:
	ld hl, wSampleMode
	bit 4, [hl]
	ret z
	jp StopWaveStream

; Meant to write A (0 to 7) to both sides of rAUDVOL. Quirk: the limit is the wrong way round, so values below 7 become 7
; and larger ones keep their low three bits. Returns the old right volume in A. Unreferenced.
SetHardwareVolume:
	push hl
	push bc
	cp a, $07
	jr nc, .clamped
	ld a, $07
.clamped:
	and a, $07
	ld b, a
	swap b
	or a, b
	ld hl, rAUDVOL
	ld c, [hl]
	ld [hl], a
	ld a, c
	and a, $07
	pop bc
	pop hl
	ret

; Set the music volume to A (0 to 15). Returns the previous one in A.
SetMusicMasterVolume:
	push bc
	cp a, $0f
	jr c, .clamped
	ld a, $0f
.clamped:
	and a, $0f
	ld b, a
	ld a, [wMasterVolumes]
	ld c, a
	and a, $f0
	or a, b
	ld [wMasterVolumes], a
	ld a, c
	and a, $0f
	pop bc
	ret

; Set the sound effect volume to A (0 to 15). Returns the previous one in A. Unreferenced.
SetEffectMasterVolume:
	push bc
	cp a, $0f
	jr c, .clamped
	ld a, $0f
.clamped:
	and a, $0f
	swap a
	ld b, a
	ld a, [wMasterVolumes]
	ld c, a
	and a, $0f
	or a, b
	ld [wMasterVolumes], a
	ld a, c
	swap a
	and a, $0f
	pop bc
	ret

; Run the sound driver for one frame: sample stream, instrument scripts, pitch effects, envelopes,
; then write changed pitches and volumes to the hardware and advance the music sequencer.
UpdateAudioDriver:
	ld a, [wAudioReady]
	cp a, $f5
	ret nz
	ld hl, wChannelPitchEffect
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl], a
	ld a, [wSampleMode]
	bit 7, a
	call nz, UpdateStreamedSample
	call RunChannelScripts
	call UpdatePitchEffects
	call UpdateEnvelopes
	ld a, [wSampleMode]
	bit 0, a
	call nz, UpdatePulseSweep
	ld bc, $0003
	jr .checkVolume
.nextChannel:
	ld hl, wChannelFlags
	add hl, bc
	bit 5, [hl]
	jr z, .checkVolume
	res 5, [hl]
	set 6, [hl]
	push bc
	sla c
	ld d, $00
	ld e, c
	ld hl, wChannelPitch
	add hl, de
	ld a, [hl+]
	ld b, [hl]
	ld c, a
	ld hl, wChannelPitchEffect
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	add hl, bc
	ld c, l
	ld b, h
	ld hl, wChannelPitchOffset
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	add hl, bc
	pop bc
	call SetChannelPitch
.checkVolume:
	ld hl, wEnvelopeFlags
	add hl, bc
	bit 5, [hl]
	jr z, .channelDone
	res 5, [hl]
	ld hl, wChannelVolumes
	add hl, bc
	ld a, [hl]
	ld hl, wEnvelopeVolumes
	add hl, bc
	ld e, [hl]
	call ScaleVolume
	push bc
	call SetChannelVolume
	pop bc
.channelDone:
	dec c
	bit 7, c
	jr z, .nextChannel
	ld a, [wAudioOptions]
	bit 0, a
	call nz, RefreshLengthCounters
	call UpdateSequencer
	ret

; Move the pulse width of the wave channel between its limits and rebuild wave RAM when it or the volume changed.
; The half-written rows at .fill are entered at a computed address, which sets the length of the pulse.
UpdatePulseSweep:
	ld hl, wSamplePointer
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	ld hl, wPulseWidth
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	add hl, de
	ld b, h
	ld c, l
	bit 7, d
	jr nz, .falling
	ld a, [wPulseWidthMax]
	ld h, a
	ld l, $00
	call SoundCompareHlBc
	jr nc, .store
.bounce:
	ld a, c
	cpl
	add a, $01
	ld c, a
	ld a, b
	cpl
	adc a, $00
	ld b, a
	sla h
	add hl, bc
	ld b, h
	ld c, l
	ld a, e
	cpl
	add a, $01
	ld e, a
	ld a, d
	cpl
	adc a, $00
	ld d, a
	ld hl, wSamplePointer
	ld a, e
	ld [hl+], a
	ld [hl], d
.store:
	ld hl, wPulseWidth
	ld a, c
	ld [hl+], a
	ld [hl], b
	jr .compare
.falling:
	ld a, [wSampleBlocks]
	ld l, a
	bit 7, b
	jr nz, .hitLower
	ld a, b
	cp a, l
	jr nc, .aboveLower
.hitLower:
	ld h, l
	ld l, $00
	jr .bounce
.aboveLower:
	ld hl, wPulseWidth
	ld a, c
	ld [hl+], a
	ld [hl], b
.compare:
	ld a, [wSampleBank]
	cp a, b
	jr nz, .rebuild
	ld a, [wWaveFill]
	ld c, a
	ld a, [wChannelOutputVolume + 2]
	cp a, c
	ret z
.rebuild:
	ld a, b
	ld [wSampleBank], a
	ld c, a
	ld d, $00
	srl a
	ld e, a
	ld a, $07
	sub a, e
	ld e, a
	ld hl, UpdatePulseSweep.fillRun
	add hl, de
	push hl
	xor a, a
	ldh [rAUD3ENA], a
	ld a, [wChannelOutputVolume + 2]
	ld [wWaveFill], a
	ld hl, rAUD3WAVE_0
	ld [hl+], a
	ld b, a
	swap a
	or a, b
	ret
.fillRun:
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	bit 0, c
	jr z, .tail
	and a, $f0
	ld [hl+], a
.tail:
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl], a
	ld a, $80
	ldh [rAUD3ENA], a
	xor a, a
	ldh [rAUD3LEN], a
	ld a, $20
	ldh [rAUD3LEVEL], a
	ld a, [wChannelPeriodHigh + 2]
	or a, $80
	ldh [rAUD3HIGH], a
	and a, $7f
	ldh [rAUD3HIGH], a
	ret

; Set the sound registers to silence, clear wave RAM and set both master volumes to 7.
ResetSoundRegisters:
	xor a, a
	ld hl, rAUDVOL
	ld [hl+], a
	ld [hl+], a
	ld [hl], a
	ld a, $80
	ld [hl], a
	ld c, $10
	ld a, $08
	ldh [c], a
	ld a, $80
	inc c
	ldh [c], a
	xor a, a
	inc c
	ldh [c], a
	inc c
	ldh [c], a
	ld a, $80
	inc c
	ldh [c], a
	ld c, $16
	ld a, $80
	ldh [c], a
	xor a, a
	inc c
	ldh [c], a
	inc c
	ldh [c], a
	ld a, $80
	inc c
	ldh [c], a
	ld c, $1a
	xor a, a
	ldh [c], a
	inc c
	ldh [c], a
	inc c
	ldh [c], a
	inc c
	ldh [c], a
	ld a, $80
	inc c
	ldh [c], a
	xor a, a
	ld hl, rAUD3WAVE_0
	ld b, $10
.clearWave:
	ld [hl+], a
	dec b
	jr nz, .clearWave
	ld c, $20
	ldh [c], a
	inc c
	ldh [c], a
	inc c
	ldh [c], a
	ld a, $80
	inc c
	ldh [c], a
	ld a, $77
	ldh [rAUDVOL], a
	ret

; Clear the driver's WRAM, reset the hardware and mark the driver ready.
; A = option flags for wAudioOptions, C = low byte of the HRAM address that shadows the ROM bank.
InitAudioDriver:
	push af
	ld hl, wAudioBank
	ld de, $00ff
.clear:
	ld a, d
	or a, e
	jr z, .cleared
	xor a, a
	ld [hl+], a
	dec de
	jr .clear
.cleared:
	ld a, c
	ld [wAudioBankShadow], a
	call ResetSoundRegisters
	ld a, $ff
	ld [wChannelPanning], a
	pop af
	ld [wAudioOptions], a
	ld a, BANK(InitAudioDriver)
	ld [wAudioBank], a
	ld a, $de
	ld [wAudioRandom], a
	ld a, $ff
	ld [wMasterVolumes], a
	ld a, $f5
	ld [wAudioReady], a
	ret

; Rewrite the length register of a tone or wave channel about once a second while its pitch keeps changing.
; The timers are three bytes that end at wLengthRefreshTimerWave: channel 2 first, then 1 and 0 below it.
RefreshLengthCounters:
	ld de, $0002
	ld hl, wLengthRefreshTimerWave
.nextChannel:
	ld a, [hl]
	and a, a
	jr z, .expired
	dec [hl]
.skip:
	dec hl
	dec e
	bit 7, e
	jr z, .nextChannel
	ret
.expired:
	push hl
	ld hl, wChannelFlags
	add hl, de
	bit 6, [hl]
	jr nz, .rewrite
	pop hl
	jr .skip
.rewrite:
	res 6, [hl]
	ld hl, LengthRegisters
	add hl, de
	ld c, [hl]
	ld b, $c0
	ld a, e
	cp a, $02
	jr nz, .keepNothing
	ld b, $00
.keepNothing:
	ldh a, [c]
	and a, b
	ldh [c], a
	pop hl
	ld [hl], $3c
	jr .skip

; Low bytes of the length registers of channels 1 to 3.
LengthRegisters:
	db LOW(rAUD1LEN), LOW(rAUD2LEN), LOW(rAUD3LEN)
