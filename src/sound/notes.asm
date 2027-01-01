; Claim a channel for an instrument. A = instrument, C = channel (bit 7: only claim it), B = priority,
; D = nonzero to leave wChannelLastPitch alone. The pitch and its offset are cleared either way.
; A first script byte $0e is followed by a channel hint. Returns NZ with BC = channel, or Z if refused.
StartInstrument:
	ld e, a
	ld a, d
	ld [wSoundTemp + 5], a
	ld d, $00
	sla e
	rl d
	ld hl, InstrumentDirectory
	add hl, de
	ld a, [hl+]
	ld e, a
	ld a, [hl-]
	ld d, a
	ld hl, InstrumentDirectory
	add hl, de
	ld a, [hl]
	cp a, $0e
	jr nz, .claim
	inc hl
	ld a, [hl+]
	bit 4, a
	jr z, .noAlternate
	and a, $80
	ld e, a
	ld a, [wMusicFlags]
	bit 6, a
	jr nz, .toggle
	set 6, a
	ld d, a
	ld a, c
	and a, $01
	sla a
	swap a
	or a, d
	ld [wMusicFlags], a
.toggle:
	ld d, a
	swap a
	srl a
	and a, $01
	or a, e
	ld c, a
	ld a, d
	xor a, $20
	ld [wMusicFlags], a
	jr .claim
.noAlternate:
	cp a, $ff
	jr nz, .setHint
	ld a, $80
	or a, c
.setHint:
	ld c, a
.claim:
	bit 7, c
	jp nz, ClaimChannel
	ld a, c
	cp a, $02
	jr nz, .other
	ld a, [wChannelPriorities + 2]
	ld e, a
	ld a, b
	cp a, e
	jr c, .other
	ld a, [wSampleMode]
	bit 6, a
	jr z, .waveFree
	xor a, a
	ldh [rTAC], a
	ldh a, [rIE]
	and a, $1b
	ldh [rIE], a
	ldh a, [rIF]
	and a, $1b
	ldh [rIF], a
.waveFree:
	xor a, a
	ld [wSampleMode], a
.other:
	call ClaimChannel
	ret z
	ld hl, wEnvelopeVolumes
	add hl, bc
	ld [hl], $0f
	ld hl, wChannelFlags
	add hl, bc
	ld [hl], a
	ld hl, wEnvelopeFlags
	add hl, bc
	ld [hl], a
	sla c
	ld a, c
	cp a, $06
	jr z, .clearPitch
	ld a, [wSoundTemp + 5]
	and a, a
	jr nz, .clearEffects
	ld hl, wChannelPitch
	add hl, bc
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	ld hl, wChannelPitchOffset
	add hl, bc
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	add hl, de
	ld e, l
	ld d, h
	ld hl, wChannelLastPitch
	add hl, bc
	ld a, e
	ld [hl+], a
	ld [hl], d
.clearEffects:
	xor a, a
	ld hl, wChannelPitchEffect
	add hl, bc
	ld [hl+], a
	ld [hl], a
	ld hl, wChannelPitchOffset
	add hl, bc
	ld [hl+], a
	ld [hl], a
.clearPitch:
	xor a, a
	ld hl, wChannelPitch
	add hl, bc
	ld [hl+], a
	ld [hl], a
	srl c
	ld hl, PanBothMasks
	add hl, bc
	ld a, [wChannelPanning]
	or a, [hl]
	ld [wChannelPanning], a
	push bc
	call SilenceChannel
	pop bc
	rlca
	ret

; Per channel: both rAUDTERM bits.
PanBothMasks:
	db $11, $22, $44, $88

; Take channel C (bit 7 ignored) for priority B and point its script at HL. Returns Z if a higher priority holds it.
ClaimChannel:
	push hl
	ld a, b
	res 7, c
	ld b, $00
	ld hl, wChannelPriorities
	add hl, bc
	cp a, [hl]
	jr nc, .take
	pop hl
	xor a, a
	ret
.take:
	ld [hl], a
	pop hl
	ld a, l
	ld d, h
	sla c
	ld hl, wScriptPointers
	add hl, bc
	ld [hl+], a
	ld [hl], d
	xor a, a
	ld hl, wReleaseScripts
	add hl, bc
	ld [hl+], a
	ld [hl], a
	ld hl, wScriptWaits
	add hl, bc
	ld [hl+], a
	ld [hl], a
	srl c
	ld hl, wScriptLoopCounters
	add hl, bc
	ld [hl], a
	ld hl, wEffectHandles
	add hl, bc
	ld [hl], a
	rlca
	ret

; PlayNote at priority B that leaves wChannelLastPitch alone.
PlayEffectNote:
	push de
	ld d, $01
	jr PlayNote.claim

; Start a music note: A = instrument, C = channel, D = note, E = volume.
PlayNote:
	push de
	ld b, $00
	ld d, b
.claim:
	call StartInstrument
	pop de
	ret z
	ld hl, wChannelFlags
	add hl, bc
	res 1, [hl]
	set 5, [hl]
	ld hl, wEnvelopeFlags
	add hl, bc
	set 5, [hl]
	ld hl, wChannelVolumes
	add hl, bc
	ld [hl], e
	ld hl, wChannelPitch + 1
	sla c
	add hl, bc
	ld a, d
	ld [hl-], a
	ld [hl], $00
	srl c
	rlca
	ret

; Start sound effect A with volume B ($ff for the effect's own) and panning C ($ff to leave it).
; Returns a nonzero handle in A, or 0 if no channel took it.
StartSoundEffect:
	ld hl, EffectCount
	cp a, [hl]
	jp nc, .failed
	ld e, a
	ld d, $00
	sla e
	rl d
	sla e
	rl d
	ld hl, EffectDirectoryOffset
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	add hl, de
	ld de, AudioHeader
	add hl, de
	push bc
	ld a, [hl+]
	ld b, [hl]
	inc hl
	ld c, $00
	ld d, $01
	push hl
	call StartInstrument
	pop hl
	jr z, .popFailed
	ld a, [hl+]
	ld d, a
	ld e, [hl]
	ld hl, wChannelFlags
	add hl, bc
	set 1, [hl]
	set 5, [hl]
	ld hl, wEnvelopeFlags
	add hl, bc
	set 5, [hl]
	ld hl, wChannelPitch + 1
	sla c
	add hl, bc
	ld a, d
	ld [hl-], a
	ld [hl], $00
	srl c
	ld a, e
	pop de
	bit 7, d
	jr nz, .ownVolume
	ld a, d
.ownVolume:
	and a, $0f
	push de
	ld e, a
	ld a, [wMasterVolumes]
	swap a
	and a, $0f
	call ScaleVolume
	pop de
	ld hl, wChannelVolumes
	add hl, bc
	ld [hl], a
	push bc
	ld a, c
	ld [wScriptChannel], a
	ld a, e
	cp a, $ff
	call nz, SetChannelPanning
	ld a, [wLastEffectHandle]
.newHandle:
	inc a
	jr z, .newHandle
	ld hl, wEffectHandles
	cp a, [hl]
	jr z, .newHandle
	inc hl
	cp a, [hl]
	jr z, .newHandle
	inc hl
	cp a, [hl]
	jr z, .newHandle
	inc hl
	cp a, [hl]
	jr z, .newHandle
	ld [wLastEffectHandle], a
	ld hl, wEffectHandles
	pop bc
	add hl, bc
	ld [hl], a
	ret
.popFailed:
	pop bc
.failed:
	xor a, a
	ret

; Find the channel playing handle A. Returns NZ with wScriptChannel set, else Z.
FindEffectChannel:
	and a, a
	ret z
	ld hl, wEffectHandles
	ld c, $00
	ld b, a
.search:
	ld a, [hl+]
	cp a, b
	jr z, .found
	inc c
	bit 2, c
	jr z, .search
	xor a, a
	ret
.found:
	ld a, c
	ld [wScriptChannel], a
	rlca
	ret

; Release the sound effect with handle A, if it still plays.
ReleaseEffect:
	call FindEffectChannel
	jp nz, ReleaseChannel
	ret

; Set the pitch of the effect with handle A to DE.
SetEffectPitch:
	call FindEffectChannel
	jp nz, ScriptSetPitch.apply
	ret

; Set the volume of the effect with handle A to E. Only an unreferenced wrapper in the home bank loads its address.
SetEffectVolume:
	call FindEffectChannel
	jp nz, ScriptSetVolume.apply
	ret

; Run the instrument script of each channel that has one.
RunChannelScripts:
	ld de, $0000
.nextChannel:
	ld hl, wScriptPointers
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	or a, h
	jr z, .skip
	push de
	ld a, e
	srl a
	ld [wScriptChannel], a
	call RunScript
	pop de
	ld hl, wScriptPointers
	add hl, de
	ld a, [wScriptCursor]
	ld [hl+], a
	ld a, [wScriptCursor + 1]
	ld [hl], a
.skip:
	ld a, e
	cp a, $06
	ret z
	inc e
	inc e
	jr .nextChannel

; Run opcodes from HL until a wait (opcode $04) or until a handler zeroes wScriptCursor.
RunScript:
	ld a, [hl+]
	cp a, $04
	push af
	ld c, l
	ld b, h
	ld hl, wScriptCursor
	ld [hl], c
	inc hl
	ld [hl], b
	ld hl, ScriptOpcodes
	sla a
	add a, l
	ld l, a
	ld a, h
	adc a, $00
	ld h, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	call CallScriptHandler
	pop af
	ret z
	ld hl, wScriptCursor
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	or a, h
	jr nz, RunScript
	ret

; Jump to the opcode handler in HL.
CallScriptHandler:
	jp hl

; Turn channel C off: remove it from rAUDTERM and set its volume to 0. Falls into SetChannelVolume.
SilenceChannel:
	ld b, $00
	ld hl, wChannelFlags
	add hl, bc
	res 7, [hl]
	ld hl, ChannelMuteMasks
	add hl, bc
	ldh a, [rAUDTERM]
	and a, [hl]
	ldh [rAUDTERM], a
	xor a, a
	ld b, $01

; Write volume A of channel C and retrigger it. B bit 0 clear keeps the envelope bits of the register.
; The wave channel only has four levels, taken from bits 2 and 3.
SetChannelVolume:
	ld e, a
	ld a, c
	cp a, $02
	ld a, e
	jr z, .wave
	ld d, $00
	ld e, c
	ld hl, wChannelOutputVolume
	add hl, de
	ld [hl], a
	ld c, a
	ld hl, VolumeRegisters
	add hl, de
	bit 0, b
	ld b, c
	ld c, [hl]
	jr nz, .direct
	ldh a, [c]
	and a, $0f
	swap b
	or a, b
	ldh [c], a
	jr .retrigger
.direct:
	ld a, b
	swap a
	ldh [c], a
.retrigger:
	ld hl, TriggerRegisters
	add hl, de
	ld c, [hl]
	ld hl, wChannelPeriodHigh
	add hl, de
	ld a, e
	cp a, $03
	jr z, .noise
	ld a, $80
	or a, [hl]
	ldh [c], a
	ret
.noise:
	ld a, $80
	ldh [c], a
	ret
.wave:
	and a, $0c
	ld d, a
	ld a, [wChannelOutputVolume + 2]
	and a, $0c
	cp a, d
	ld a, e
	ld [wChannelOutputVolume + 2], a
	ret z
	ld e, c
	ld c, a
	ld d, $00
	ld a, [wSampleMode]
	bit 0, a
	ret nz
	ld b, $00
	srl c
	srl c
	ld hl, WaveOutputLevels
	add hl, bc
	ld b, [hl]
	ldh a, [rAUD3LEVEL]
	and a, $9f
	or a, b
	ldh [rAUD3LEVEL], a
	jr .retrigger

; Low bytes of the volume registers of channels 1 to 4.
VolumeRegisters:
	db LOW(rAUD1ENV), LOW(rAUD2ENV), LOW(rAUD3LEVEL), LOW(rAUD4ENV)

; Low bytes of the trigger registers of channels 1 to 4.
TriggerRegisters:
	db LOW(rAUD1HIGH), LOW(rAUD2HIGH), LOW(rAUD3HIGH), LOW(rAUD4GO)

; rAUD3LEVEL values for silent, quarter, half and full.
WaveOutputLevels:
	db $00, $60, $40, $20

; Start the note on channel C. A = duty 0 to 3 (pulse channels) or wave sample, $ff keeps the wave.
; Restores the channel's panning.
TriggerChannel:
	ld e, a
	ld b, $00
	ld a, c
	cp a, $03
	jp z, .restorePanning
	cp a, $02
	jr z, .wave
	ld a, e
	cp a, $04
	jr nc, .restart
	ld hl, DutyRegisters
	add hl, bc
	ld l, [hl]
	ld h, $ff
	rrc e
	rrc e
	ld [hl], e
.restart:
	ld hl, wChannelPeriodHigh
	add hl, bc
	ld a, [hl]
	ld hl, RestartRegisters
	add hl, bc
	ld l, [hl]
	or a, $80
	ld h, $ff
	ld [hl], a
	jr .restorePanning
.wave:
	ld a, e
	cp a, $ff
	jr z, .retriggerWave
	push bc
	call GetWaveSample
	ld [wSampleBank], a
	call SoundLoadWaveSample
	pop bc
.retriggerWave:
	ld d, c
	ld hl, wChannelPeriodHigh
	add hl, bc
	ld a, [hl]
	ld hl, RestartRegisters
	add hl, bc
	ld c, [hl]
	or a, $80
	ldh [c], a
	and a, $7f
	ldh [c], a
	ld c, d
.restorePanning:
	ld hl, wChannelFlags
	add hl, bc
	set 7, [hl]
	ld hl, ChannelMuteMasks
	add hl, bc
	ld b, [hl]
	ldh a, [rAUDTERM]
	and a, b
	ld c, a
	ld a, b
	cpl
	ld b, a
	ld a, [wChannelPanning]
	and a, b
	or a, c
	ldh [rAUDTERM], a
	ret

; Low bytes of the duty registers of the two pulse channels.
DutyRegisters:
	db LOW(rAUD1LEN), LOW(rAUD2LEN)

; Low bytes of the trigger registers of channels 1 to 3.
RestartRegisters:
	db LOW(rAUD1HIGH), LOW(rAUD2HIGH), LOW(rAUD3HIGH)

; Per channel: rAUDTERM without that channel.
ChannelMuteMasks:
	db $ee, $dd, $bb, $77

; Look up wave sample A. Returns HL = address, BC = blocks, E = flags, A = bank.
; A record is 6 bytes: address, blocks, flags, bank offset.
GetWaveSample:
	ld hl, WaveSampleTableOffset
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld hl, AudioHeader
	add hl, de
	ld d, $00
	ld e, a
	sla e
	rl d
	ld c, e
	ld b, d
	sla e
	rl d
	add hl, de
	add hl, bc
	ld a, [hl+]
	ld e, a
	ld a, [hl+]
	ld d, a
	push de
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld e, a
	ld a, [wAudioBank]
	add a, [hl]
	pop hl
	ret

; Write pitch HL (H = note, wrapped into 0 to 83, L = fraction) to tone channel C.
SetChannelPitch:
	push bc
	ld a, h
.wrapUp:
	bit 7, a
	jr z, .wrapDown
	add a, $54
	jr .wrapUp
.wrapDown:
	cp a, $54
	jr c, .wrapped
	sub a, $54
	jr .wrapDown
.wrapped:
	ld d, $00
	ld e, a
	ld a, l
	and a, a
	jr nz, .fraction
	sla e
	ld hl, NotePeriods
	add hl, de
	ld e, c
	ld a, [hl+]
	ld b, [hl]
.write:
	ld hl, wChannelPeriodHigh
	add hl, de
	ld [hl], b
	ld hl, FrequencyRegisters
	add hl, de
	ld c, [hl]
	ldh [c], a
	inc c
	ld a, b
	ldh [c], a
	pop bc
	ret
.fraction:
	ld hl, NotePeriodSteps
	add hl, de
	ld d, c
	ld c, [hl]
	call MultiplyAByC
	ld c, h
	ld a, d
	ld b, $00
	ld d, b
	sla e
	ld hl, NotePeriods
	add hl, de
	ld e, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	add hl, bc
	ld a, l
	ld b, h
	jr .write

; Low bytes of the frequency registers of channels 1 to 3, then two unused bytes.
FrequencyRegisters:
	db LOW(rAUD1LOW), LOW(rAUD2LOW), LOW(rAUD3LOW)
	db $82, $07 ; unused

; Frequency register value of each note. Note 0 is in the middle of the range: notes $24 and up are the low octaves.
; The 85th word is not reached.
NotePeriods:
	dw $0782, $0789, $0790, $0796, $079c, $07a2, $07a7, $07ac
	dw $07b1, $07b5, $07b9, $07bd, $07c1, $07c4, $07c8, $07cb
	dw $07ce, $07d1, $07d3, $07d6, $07d8, $07da, $07dc, $07de
	dw $07e0, $07e2, $07e4, $07e5, $07e7, $07e8, $07e9, $07eb
	dw $07ec, $07ed, $07ee, $07ef, $002c, $009c, $0106, $016a
	dw $01c9, $0222, $0276, $02c6, $0311, $0358, $039b, $03da
	dw $0416, $044e, $0483, $04b5, $04e4, $0511, $053b, $0563
	dw $0588, $05ac, $05cd, $05ed, $060b, $0627, $0641, $065a
	dw $0672, $0688, $069d, $06b1, $06c4, $06d6, $06e6, $06f6
	dw $0705, $0713, $0720, $072d, $0739, $0744, $074e, $0758
	dw $0762, $076b, $0773, $077b, $077b

; Per note the period difference to the next one, for fractional pitches.
NotePeriodSteps:
	db $07, $07, $06, $06, $06, $05, $05, $05, $04, $04, $04, $04
	db $03, $04, $03, $03, $03, $02, $03, $02, $02, $02, $02, $02
	db $02, $02, $01, $02, $01, $01, $02, $01, $01, $01, $01, $01
	db $70, $6a, $64, $5f, $59, $54, $50, $4b, $47, $43, $3f, $3c
	db $38, $35, $32, $2f, $2d, $2a, $28, $25, $24, $21, $20, $1e
	db $1c, $1a, $19, $18, $16, $15, $14, $13, $12, $10, $10, $0f
	db $0e, $0d, $0d, $0c, $0b, $0a, $0a, $0a, $09, $08, $08, $07
