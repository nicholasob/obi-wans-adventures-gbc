; Instrument script opcodes $00 and $23: free the channel and end the script. Opcode handlers get BC = operands.
ScriptEnd:
	ld a, [wScriptChannel]
	ld e, a
	ld d, $00
	ld hl, wChannelPriorities
	add hl, de
	xor a, a
	ld [hl], a
	ld hl, wEffectHandles
	add hl, de
	ld [hl], a
	ld hl, wScriptCursor
	ld [hl+], a
	ld [hl], a
	ret

; Opcode $0e: skip the channel hint that StartInstrument reads.
ScriptSkipByte:
	inc bc
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
	ret

; Opcode $04, which ends the script for this frame. Operands: end on release, random, frames (2 bytes, high first).
; With random set, the last two bytes bound a random count. A count of 0 waits for ever.
ScriptWait:
	ld a, [wScriptChannel]
	ld d, $00
	ld e, a
	sla e
	ld hl, wScriptWaits
	add hl, de
	ld a, [hl+]
	or a, [hl]
	jr nz, .counting
	push bc
	inc bc
	ld a, [bc]
	inc bc
	and a, a
	jr z, .fixedCount
	push hl
	ld a, [bc]
	ld h, a
	inc bc
	ld a, [bc]
	ld l, a
	call SoundRandomBelowHl
	inc hl
	ld b, l
	ld a, h
	pop hl
	ld [hl-], a
	ld [hl], b
	pop bc
	jr .counting
.fixedCount:
	ld a, [bc]
	ld [hl-], a
	inc bc
	ld a, [bc]
	ld [hl], a
	pop bc
.counting:
	ld a, [bc]
	and a, a
	jr z, .countDown
	ld hl, wEnvelopeFlags
	srl e
	add hl, de
	sla e
	bit 7, [hl]
	jr z, .countDown
	ld hl, wScriptWaits + 1
	add hl, de
	xor a, a
	ld [hl-], a
	ld [hl], a
.advance:
	ld hl, wScriptCursor
	ld a, [hl]
	add a, $04
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
	ret
.countDown:
	ld hl, wScriptWaits
	add hl, de
	ld a, [hl+]
	ld e, a
	ld d, [hl]
	dec de
	ld a, d
	ld [hl-], a
	ld [hl], e
	or a, e
	jr nz, .stay
	ld hl, $0003
	add hl, bc
	ld a, [hl-]
	or a, [hl]
	jr nz, .advance
.stay:
	dec bc
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
	ret

; Opcode $05. Operands: count (0 for ever), offset (2 bytes, high first) from the next opcode.
ScriptLoop:
	ld a, [wScriptChannel]
	ld e, a
	ld d, $00
	ld hl, wScriptLoopCounters
	add hl, de
	ld a, [bc]
	and a, a
	jr z, .again
	cp a, [hl]
	jr nz, .again
	ld [hl], $00
	ld hl, wScriptCursor
	inc bc
	inc bc
	inc bc
	ld a, c
	ld [hl+], a
	ld [hl], b
	ret
.again:
	inc [hl]
	inc bc
	ld l, c
	ld h, b
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	ld e, a
	add hl, de
	ld a, l
	ld d, h
	ld hl, wScriptCursor
	ld [hl+], a
	ld [hl], d
	ret

; Opcode $06. Operands: offset from InstrumentDirectory, high byte first.
ScriptJump:
	ld l, c
	ld h, b
	ld a, [hl+]
	ld e, [hl]
	ld d, a
	ld hl, InstrumentDirectory
	add hl, de
	ld a, l
	ld d, h
	ld hl, wScriptCursor
	ld [hl+], a
	ld [hl], d
	ret

; Opcode $0f. Operand: envelope number in the table that AudioHeader points to. The table is empty here.
ScriptSetEnvelope:
	ld hl, AudioHeader
	ld e, l
	ld d, h
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	add hl, de
	push hl
	ld a, [bc]
	ld e, a
	ld d, $00
	sla e
	rl d
	add hl, de
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	pop hl
	add hl, de
	ld a, [wScriptChannel]
	ld c, a
	call StartEnvelope
	ld hl, wScriptCursor
	inc [hl]
	ret nz
	inc hl
	inc [hl]
	ret

; Opcode $09. Operand: volume 0 to 15, scaled by the master volume of music or effects.
; .apply takes E = volume and is also used for sound effects.
ScriptSetVolume:
	ld a, [bc]
	ld e, a
	inc bc
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
.apply:
	ld a, [wScriptChannel]
	ld c, a
	ld b, $00
	ld hl, wChannelFlags
	add hl, bc
	bit 1, [hl]
	ld a, [wMasterVolumes]
	jr z, .master
	swap a
.master:
	and a, $0f
	call ScaleVolume
	ld hl, wChannelVolumes
	add hl, bc
	ld [hl], a
	ld hl, wEnvelopeFlags
	add hl, bc
	set 5, [hl]
	ret

; Opcode $28: set the volume and also update wChannelOutputVolume from the envelope.
ScriptSetVolumeNow:
	call ScriptSetVolume
	ld hl, wEnvelopeVolumes
	add hl, bc
	ld a, [hl]
	call ScaleVolume
	ld hl, wChannelOutputVolume
	add hl, bc
	ld [hl], a
	ret

; Pan channel wScriptChannel: A = 0 one side, 1 both, 2 other side. Keeps AF.
SetChannelPanning:
	push af
	ld hl, sp+$01
	ld c, l
	ld b, h
	call ScriptSetPanning
	pop af
	ret

; Opcode $0a. Operand: 0, 1 or 2, which picks the bits from PanBits. Sets rAUDTERM if the channel sounds.
ScriptSetPanning:
	ld a, [wScriptChannel]
	ld e, a
	ld d, $00
	ld hl, PanKeepMasks
	add hl, de
	ld a, [hl]
	ld d, a
	ld hl, wChannelPanning
	ld a, [hl]
	and a, d
	ld [hl], a
	push hl
	ld a, [bc]
	ld c, a
	ld b, d
	ld a, e
	add a, a
	add a, e
	add a, c
	ld e, a
	ld d, $00
	ld hl, PanBits
	add hl, de
	ld a, [hl]
	ld c, a
	pop hl
	or a, [hl]
	ld [hl], a
	ld a, [wScriptChannel]
	ld e, a
	ld hl, wChannelFlags
	add hl, de
	bit 7, [hl]
	jr z, .advance
	ldh a, [rAUDTERM]
	and a, b
	or a, c
	ldh [rAUDTERM], a
.advance:
	ld hl, wScriptCursor
	inc [hl]
	ret nz
	inc hl
	inc [hl]
	ret

; Per channel: the rAUDTERM bits of the other channels.
PanKeepMasks:
	db $ee, $dd, $bb, $77

; Per channel three rAUDTERM values: left, both, right.
PanBits:
	db $10, $11, $01
	db $20, $22, $02
	db $40, $44, $04
	db $80, $88, $08

; Opcode $0c. Operand: duty 0 to 3 for the pulse channels ($ff derives it from the volume) or the wave sample.
ScriptNoteOn:
	ld a, [bc]
	ld e, a
	inc bc
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
	ld a, [wScriptChannel]
	cp a, $02
	ld c, a
	ld a, e
	jp nc, TriggerChannel
	cp a, $ff
	jp nz, TriggerChannel
	ld b, $00
	ld hl, wChannelVolumes
	add hl, bc
	ld a, [hl]
	srl a
	srl a
	jp TriggerChannel

; Opcode $0d: silence the channel.
ScriptNoteOff:
	ld a, [wScriptChannel]
	ld c, a
	jp SilenceChannel

; Opcode $0b. Four operands, the first selects the kind: 0 a note between two limits with a given fraction,
; 1 to $7f an offset around the note, $80 a 16-bit offset, $81 up a range around the current pitch.
ScriptRandomPitch:
	ld a, [wScriptChannel]
	cp a, $03
	jp z, .advance
	ld e, a
	ld d, $00
	ld hl, wChannelFlags
	set 5, [hl]
	sla e
	ld l, c
	ld h, b
	ld a, [hl+]
	bit 7, a
	jr nz, .wide
	and a, a
	jr nz, .offsetRange
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	sub a, c
	ld b, a
	call SoundRandomBelowB
	add a, c
	ld c, [hl]
	ld hl, wChannelPitch + 1
	add hl, de
	ld [hl-], a
	ld [hl], c
	jp .advance
.offsetRange:
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	push hl
	ld hl, wChannelPitch + 1
	add hl, de
	ld a, [hl]
	add a, c
	bit 7, a
	jr z, .clampLow
	xor a, a
.clampLow:
	ld c, a
	ld a, b
	add a, [hl]
	sub a, c
	ld b, a
	call SoundRandomBelowB
	sub a, [hl]
	pop hl
	ld c, [hl]
	ld hl, wChannelPitchOffset + 1
	add hl, de
	ld [hl-], a
	ld [hl], c
	jr .advance
.wide:
	and a, $7f
	jr nz, .aroundPitch
	ld a, [hl+]
	cpl
	inc a
	ld b, a
	ld c, $00
	ld a, [hl+]
	ld l, [hl]
	ld h, a
	add hl, bc
	call SoundRandomBelowHl
	ld a, b
	cpl
	inc a
	ld b, a
	add hl, bc
	ld a, l
	ld b, h
	ld hl, wChannelPitch
	add hl, de
	ld [hl+], a
	ld [hl], b
	jr .advance
.aroundPitch:
	ld a, [hl+]
	ld b, a
	ld c, $00
	push hl
	ld hl, wChannelPitch
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	add hl, bc
	ld c, l
	ld b, h
	pop hl
	push bc
	ld a, [hl+]
	ld c, [hl]
	ld b, a
	ld hl, wChannelPitch
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	add hl, bc
	pop de
	ld c, e
	ld b, d
	ld a, e
	cpl
	add a, $01
	ld e, a
	ld a, d
	cpl
	adc a, $00
	ld d, a
	add hl, de
	call SoundRandomBelowHl
	add hl, bc
	ld c, l
	ld b, h
	ld a, [wScriptChannel]
	sla a
	ld e, a
	ld d, $00
	ld hl, wChannelPitch
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, l
	cpl
	add a, $01
	ld l, a
	ld a, h
	cpl
	adc a, $00
	ld h, a
	add hl, bc
	ld a, l
	ld b, h
	ld hl, wChannelPitchOffset
	add hl, de
	ld [hl+], a
	ld [hl], b
.advance:
	ld hl, wScriptCursor
	ld a, [hl]
	add a, $04
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
	ret

; Opcode $08. Operands: mode, note, fraction. Mode 0 replaces the pitch offset, else the base pitch is moved and wrapped.
ScriptAddPitch:
	ld a, [wScriptChannel]
	cp a, $03
	jr z, .advance
	ld e, a
	ld d, $00
	ld hl, wChannelFlags
	add hl, de
	set 5, [hl]
	ld l, c
	ld h, b
	ld a, [hl+]
	and a, a
	ld a, [hl+]
	ld c, [hl]
	ld b, a
	jr nz, .move
	sla e
	ld hl, wChannelPitchOffset
	add hl, de
	ld a, c
	ld [hl+], a
	ld [hl], b
	jr .advance
.move:
	sla e
	ld hl, wChannelPitchOffset
	add hl, de
	xor a, a
	ld [hl+], a
	ld [hl], a
	ld hl, wChannelPitch
	add hl, de
	ld a, [hl]
	add a, c
	ld [hl+], a
	ld a, [hl]
	adc a, b
	ld [hl], a
	bit 7, a
	jr z, .checkHigh
	add a, $54
	ld [hl], a
	jr .advance
.checkHigh:
	cp a, $54
	jr c, .advance
	sub a, $54
	ld [hl], a
.advance:
	ld hl, wScriptCursor
	ld a, [hl]
	add a, $03
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
	ret

; Opcode $07. Operands: note, fraction. .apply takes DE = pitch and is also used for sound effects.
ScriptSetPitch:
	ld a, [bc]
	inc bc
	ld d, a
	ld a, [bc]
	inc bc
	ld e, a
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
.apply:
	ld a, [wScriptChannel]
	cp a, $03
	ret z
	ld c, a
	ld b, $00
	ld hl, wChannelFlags
	add hl, bc
	set 5, [hl]
	sla c
	ld hl, wChannelPitch
	add hl, bc
	ld a, e
	sub a, [hl]
	inc hl
	ld e, a
	ld a, d
	sbc a, [hl]
	ld hl, wChannelPitchOffset + 1
	add hl, bc
	ld [hl-], a
	ld [hl], e
	ret

; Opcode $02. Operands: target (2), duration (2), flags (bit 7: target relative to the current pitch).
ScriptPitchSlide:
	ld l, c
	ld h, b
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	ld e, a
	ld a, [wScriptChannel]
	cp a, $03
	jr nc, .advance
	or a, [hl]
	call StartPitchSlide
.advance:
	ld hl, wScriptCursor
	ld a, [hl]
	add a, $05
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
	ret

; Opcode $01. Operands: step (2), frames between two reversals (half the period).
ScriptVibrato:
	ld l, c
	ld h, b
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	ld e, a
	ld a, [hl+]
	ld b, a
	ld a, l
	ld [wScriptCursor], a
	ld a, h
	ld [wScriptCursor + 1], a
	ld a, [wScriptChannel]
	ld c, a
	cp a, $03
	jp c, StartVibrato
	ret

; Opcode $03. Operands: step (2), limit (2), flags (bit 7 selects the second sawtooth).
ScriptSawtooth:
	ld l, c
	ld h, b
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	ld e, a
	ld a, [wScriptChannel]
	cp a, $03
	jr nc, .advance
	or a, [hl]
	call StartSawtooth
.advance:
	ld hl, wScriptCursor
	ld a, [hl]
	add a, $05
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
	ret

; Opcode $10. Operand: value for rAUD4POLY.
ScriptSetNoise:
	ld a, [bc]
	inc bc
	ld e, a
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
	ld a, e
	ldh [rAUD4POLY], a
	ret

; Opcode $12. Operand: channel, $ff for this one. Falls into ReleaseChannel.
ScriptReleaseChannel:
	ld a, [bc]
	inc bc
	ld hl, wScriptCursor
	ld [hl], c
	inc hl
	ld [hl], b
	cp a, $ff
	jr nz, ReleaseChannel.thisChannel

; Release channel wScriptChannel: run its release script if it has one and move the envelope to its release phase.
ReleaseChannel:
	ld a, [wScriptChannel]
.thisChannel:
	sla a
	ld e, a
	ld d, $00
	ld hl, wReleaseScripts
	add hl, de
	ld a, [hl+]
	ld c, a
	or a, [hl]
	jr z, .envelope
	ld a, [hl]
	ld hl, wScriptCursor + 1
	ld [hl-], a
	ld [hl], c
	ld hl, wScriptPointers + 1
	add hl, de
	ld [hl-], a
	ld [hl], c
	ld hl, wScriptWaits
	xor a, a
	ld [hl+], a
	ld [hl], a
.envelope:
	srl e
	ld hl, wEnvelopeFlags
	add hl, de
	ld a, [hl]
	or a, $80
	ld [hl], a
	ld c, a
	and a, $17
	ret z
	bit 4, a
	ret nz
	bit 2, a
	jr z, .notSustain
	ld a, b
	and a, $f0
	or a, $08
	ld [hl], a
	ret
.notSustain:
	ld a, c
	and a, $f0
	or a, $08
	ld [hl], a
	bit 0, c
	ld bc, $0001
	jr z, .readRate
	ld bc, $0003
.readRate:
	ld hl, wEnvelopePointers
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	add hl, bc
	ld a, [hl+]
	ld b, [hl]
	ld hl, wEnvelopeRates
	add hl, de
	ld [hl+], a
	ld [hl], b
	ret

; Opcode $11. Operand: rate (2 bytes, high first). Starts at volume 15 in the release phase.
ScriptFadeOut:
	ld a, [wScriptChannel]
	ld e, a
	ld d, $00
	ld hl, wEnvelopeFlags
	add hl, de
	ld a, [hl]
	and a, $f0
	or a, $28
	ld [hl], a
	ld hl, wEnvelopeVolumes
	add hl, de
	ld [hl], $0f
	sla e
	ld hl, wEnvelopeLevels
	add hl, de
	xor a, a
	ld [hl+], a
	ld [hl], $0f
	ld l, c
	ld h, b
	ld a, [hl+]
	ld c, [hl]
	ld hl, wEnvelopeRates + 1
	add hl, de
	ld [hl-], a
	ld [hl], c
	ld hl, wScriptCursor
	ld a, [hl]
	add a, $02
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
	ret

; Opcode $13. Operand: envelope bits written straight to the channel's volume register.
ScriptSetHardwareEnvelope:
	ld a, [bc]
	ld e, a
	inc bc
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
	ld a, [wScriptChannel]
	cp a, $02
	ret z
	ld c, e
	ld e, a
	ld d, $00
	ld hl, wEnvelopeFlags
	add hl, de
	ld a, [hl]
	and a, $f0
	or a, $20
	ld [hl], a
	ld hl, wChannelOutputVolume
	add hl, de
	ld a, [hl]
	swap a
	or a, c
	bit 3, a
	jr z, .write
	ld hl, wChannelVolumes
	add hl, de
	ld [hl], $00
.write:
	ld hl, EnvelopeRegisters
	add hl, de
	ld c, [hl]
	ldh [c], a
	ret

; Low bytes of the volume registers of channels 1 to 4. The wave channel has none.
EnvelopeRegisters:
	db LOW(rAUD1ENV), LOW(rAUD2ENV), 0, LOW(rAUD4ENV)

; Opcode $1d. Operands: lower width, upper width, step (2 bytes, high first). Plays a pulse wave on channel 3.
ScriptStartPulseSweep:
	ld l, c
	ld h, b
	ld a, [hl+]
	ld [wSampleBlocks], a
	ld [wPulseWidth + 1], a
	xor a, a
	ld [wPulseWidth], a
	ld a, [hl+]
	ld [wPulseWidthMax], a
	ld a, [hl+]
	ld [wSamplePointer + 1], a
	ld a, [hl+]
	ld [wSamplePointer], a
	ld a, l
	ld [wScriptCursor], a
	ld a, h
	ld [wScriptCursor + 1], a
	ld a, $ff ; constant, no sample
	ld [wSampleBank], a
	ld [wWaveFill], a
	call ClearPulseWaveTail
	ld a, $01
	ld [wSampleMode], a
	call UpdatePulseSweep
	ld a, $ff
	ld c, $02
	jp TriggerChannel

; Clear the last seven bytes of wave RAM and switch channel 3 on.
ClearPulseWaveTail:
	xor a, a
	ldh [rAUD3ENA], a
	ld hl, rAUD3WAVE_9
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl], a
	ld a, $80
	ldh [rAUD3ENA], a
	ret

; Opcode $1e: new limits and step for a running sweep. Same operands as opcode $1d.
ScriptSetPulseSweep:
	ld a, [wSampleMode]
	bit 0, a
	jr z, .skip
	ld l, c
	ld h, b
	ld a, [hl+]
	ld [wSampleBlocks], a
	ld a, [hl+]
	ld [wPulseWidthMax], a
	ld a, [hl+]
	ld [wSamplePointer + 1], a
	ld a, [hl+]
	ld [wSamplePointer], a
	ld a, l
	ld [wScriptCursor], a
	ld a, h
	ld [wScriptCursor + 1], a
	jp UpdatePulseSweep
.skip:
	ld hl, wScriptCursor
	ld a, [hl]
	add a, $04
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
	ret

; Opcode $24. Operand: width. Plays a pulse wave of fixed width on channel 3.
ScriptStartPulseWidth:
	ld a, [bc]
	inc bc
	ld hl, wScriptCursor
	ld [hl], c
	inc hl
	ld [hl], b
.setWidth:
	ld [wPulseWidth + 1], a
	xor a, a
	ld [wPulseWidth], a
	ld [wSampleBlocks], a
	ld [wSamplePointer + 1], a
	ld [wSamplePointer], a
	ld a, $0f
	ld [wPulseWidthMax], a
	ld a, $ff ; constant, no sample
	ld [wSampleBank], a
	ld [wWaveFill], a
	call ClearPulseWaveTail
	ld a, $01
	ld [wSampleMode], a
	call UpdatePulseSweep
	ld a, $ff
	ld c, $02
	jp TriggerChannel

; Opcode $25: like $24 with the volume of channel 3 as width.
ScriptStartPulseWidthFromVolume:
	ld a, [wChannelVolumes + 2]
	jr ScriptStartPulseWidth.setWidth

; Opcode $18. Operand: offset from InstrumentDirectory, high byte first.
ScriptSetReleaseScript:
	ld l, c
	ld h, b
	ld a, [hl+]
	ld e, [hl]
	ld d, a
	ld hl, InstrumentDirectory
	add hl, de
	ld c, l
	ld b, h
	ld a, [wScriptChannel]
	sla a
	ld e, a
	ld d, $00
	ld hl, wReleaseScripts
	add hl, de
	ld a, c
	ld [hl+], a
	ld [hl], b
	ld hl, wScriptCursor
	ld a, [hl]
	add a, $02
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
	ret

; Opcode $19.
ScriptClearReleaseScript:
	ld a, [wScriptChannel]
	sla a
	ld e, a
	ld d, $00
	ld hl, wReleaseScripts
	add hl, de
	xor a, a
	ld [hl+], a
	ld [hl], a
	ret

; Opcode $1f: stop the pulse sweep, slide, vibrato and sawtooth of the channel.
ScriptStopPitchEffects:
	ld a, [wScriptChannel]
	ld e, a
	ld d, $00
	cp a, $02
	jr nz, .clearFlags
	ld a, [wSampleMode]
	and a, $fe
	ld [wSampleMode], a
.clearFlags:
	ld hl, wChannelFlags
	add hl, de
	ld a, [hl]
	and a, $e2
	or a, $20
	ld [hl], a
	ret

; Opcode $20: stop the effects and clear this frame's pitch change.
ScriptResetPitchEffects:
	call ScriptStopPitchEffects
	ld a, e
	cp a, $03
	ret z
	sla e
	xor a, a
	ld hl, wChannelPitchEffect
	add hl, de
	ld [hl+], a
	ld [hl], a
	ret

; Opcode $1a. Operand: bit number 0 to 7. Sets that bit of the script flag byte wScriptFlags.
ScriptSetFlag:
	ld a, [bc]
	inc bc
	ld e, a
	ld d, $00
	ld hl, FlagMasks
	add hl, de
	ld a, [wScriptFlags]
	or a, [hl]
	ld [wScriptFlags], a
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
	ret

; Bit masks for flag numbers 0 to 7.
FlagMasks:
	db $01, $02, $04, $08, $10, $20, $40, $80

; If script flag A is set, clear it and return NZ with A = 1. Unreferenced.
TestAndClearScriptFlag:
	and a, $07
	ld e, a
	ld d, $00
	ld hl, FlagMasks
	add hl, de
	ld a, [wScriptFlags]
	ld e, a
	and a, [hl]
	ret z
	ld a, [hl]
	cpl
	ld d, a
	ld a, e
	and a, d
	ld [wScriptFlags], a
	ld a, $01
	and a, a
	ret

; Opcode $15. Operands: note, offset (2). Jumps like $06 if the current note is that high or higher.
ScriptJumpIfNoteAtLeast:
	ld a, [wScriptChannel]
	sla a
	ld e, a
	ld d, $00
	ld hl, wChannelPitch + 1
	add hl, de
.compare:
	ld a, [bc]
	inc bc
	ld e, a
	ld a, [hl]
	cp a, e
	jp nc, ScriptJump
	inc bc
	inc bc
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
	ret

; Opcode $17: the same test on the channel volume.
ScriptJumpIfVolumeAtLeast:
	ld a, [wScriptChannel]
	ld e, a
	ld d, $00
	ld hl, wChannelVolumes
	add hl, de
	jr ScriptJumpIfNoteAtLeast.compare

; Opcode $16: the same test on a random number.
ScriptJumpIfRandomAtLeast:
	ld a, [bc]
	ld e, a
	inc bc
	call SoundRandom
	cp a, e
	jp nc, ScriptJump
	inc bc
	inc bc
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
	ret

; Opcode $21. Operand: wave sample number. Channel 3 only. Flag bit 0 selects timer streaming over one block per frame.
ScriptPlaySample:
	ld a, [wScriptChannel]
	cp a, $02
	jr nz, .advance
	xor a, a
	ld [wSampleMode], a
	ld a, [bc]
	call GetWaveSample
	bit 0, e
	jr nz, .timer
	call StartSampleStream
	call SetFrameStreamPitch
	ld hl, wSampleMode
	set 7, [hl]
.advance:
	ld hl, wScriptCursor
	ld a, [hl]
	add a, $01
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
	ret
.timer:
	call StartSampleStream
	xor a, a
	ld [wPulseWidth], a
	ld [wPulseWidth + 1], a
	call StartTimerStream
	ld hl, wSampleMode
	set 6, [hl]
	jr .advance

; Point the wave channel at a sample: A = bank, HL = address, BC = blocks. Loads the first block.
StartSampleStream:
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
	jp TriggerChannel

; Set the pitch of channel 3 for a sample that gets one block per frame.
SetFrameStreamPitch:
	ld hl, wChannelFlags + 2
	set 5, [hl]
	ld hl, wChannelPitch + 4
	ld a, [wAudioOptions]
	cp a, $81
	jr nz, .normalSpeed
	ldh a, [rSPD]
	bit 7, a
	jr z, .normalSpeed
	ld de, $2a7b ; constant, pitch of the sample rate (note, fraction)
	jr .subtract
.normalSpeed:
	ld de, $2a88 ; constant, pitch of the sample rate (note, fraction)
.subtract:
	ld a, e
	sub a, [hl]
	inc hl
	ld e, a
	ld a, d
	sbc a, [hl]
	ld hl, wChannelPitchOffset + 5
	ld [hl-], a
	ld [hl], e
	ret

; Set the pitch of channel 3 and start the timer interrupt that feeds wave RAM.
StartTimerStream:
	ld hl, wChannelFlags + 2
	set 5, [hl]
	ld hl, wChannelPitch + 4
	ld de, $47b4 ; constant, pitch of the timer stream (note, fraction)
	ld a, e
	sub a, [hl]
	inc hl
	ld e, a
	ld a, d
	sbc a, [hl]
	ld hl, wChannelPitchOffset + 5
	ld [hl-], a
	ld [hl], e
	ld a, [wAudioOptions]
	cp a, $81
	jr nz, .normalSpeed
	ldh a, [rSPD]
	bit 7, a
	jr z, .normalSpeed
	ld a, $07
	ldh [rTAC], a
	ld a, $80
	jr .startTimer
.normalSpeed:
	ld a, $06
	ldh [rTAC], a
	ld a, $00
.startTimer:
	ld [wStreamTimerReload], a
	ldh [rTIMA], a
	ldh [rTMA], a
	ldh a, [rIF]
	and a, $1b
	ldh [rIF], a
	ldh a, [rIE]
	or a, $04
	ldh [rIE], a
	ret

; Opcode $22: pick a wave sample by the note of channel 3. Both tables it reads are empty here.
ScriptPlaySampleForNote:
	ld a, [wScriptChannel]
	cp a, $02
	ret nz
	xor a, a
	ld [wSampleMode], a
	ld a, [NoteSampleSplit]
	and a, a
	jr z, .direct
	ld b, a
	ld a, [wChannelPitch + 5]
	cp a, b
	ret nc
	ld c, a
	ld hl, NoteSampleTableOffset
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld de, AudioHeader
	add hl, de
	ld b, $00
	add hl, bc
	ld a, [NoteSampleCount]
	and a, a
	ret z
	ld b, a
	ld a, [hl]
	cp a, b
	jr c, .play
	ret
.direct:
	ld a, [NoteSampleCount]
	and a, a
	ret z
	ld b, a
	ld a, [wChannelPitch + 5]
	cp a, b
	ret nc
.play:
	call GetWaveSample
	bit 0, e
	jr nz, .timer
	call StartSampleStream
	ld hl, wSampleMode
	set 7, [hl]
	call SetFrameStreamPitch
	jr .trigger
.timer:
	call StartSampleStream
	xor a, a
	ld [wPulseWidth], a
	ld [wPulseWidth + 1], a
	call StartTimerStream
	ld hl, wSampleMode
	set 6, [hl]
.trigger:
	ld a, $ff
	ld c, $02
	jp TriggerChannel

; Opcode $14. Operands: note, fraction. Sets the pitch offset to reach the previous note plus them.
ScriptPitchFromPreviousNote:
	ld a, [bc]
	inc bc
	ld d, a
	ld a, [bc]
	inc bc
	ld e, a
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
	ld a, [wScriptChannel]
	cp a, $03
	ret z
	ld c, a
	ld b, $00
	ld hl, wChannelFlags
	add hl, bc
	set 5, [hl]
	ld hl, wPreviousNotes
	add hl, bc
	ld a, d
	add a, [hl]
	ld d, a
	sla c
	ld hl, wChannelPitch
	add hl, bc
	ld a, e
	sub a, [hl]
	inc hl
	ld e, a
	ld a, d
	sbc a, [hl]
	ld hl, wChannelPitchOffset + 1
	add hl, bc
	ld [hl-], a
	ld [hl], e
	ret

; Opcode $26. Operands: channel selection, instrument. Starts it at this lane's note, volume and priority.
ScriptPlayInstrument:
	ld a, [bc]
	ld e, a
	inc bc
	ld a, [bc]
	ld d, a
	inc bc
	ld hl, wScriptCursor
	ld a, c
	ld [hl+], a
	ld [hl], b
	ld a, [wScriptChannel]
	ld c, a
	ld b, $00
	ld hl, wCurrentNotes
	add hl, bc
	ld a, d
	ld d, [hl]
	ld hl, wChannelFlags
	add hl, bc
	bit 1, [hl]
	push af
	ld hl, wChannelPriorities
	add hl, bc
	ld a, [hl]
	ld hl, wChannelVolumes
	add hl, bc
	ld c, e
	ld b, a
	pop af
	ld e, [hl]
	jr z, .music
	call PlayEffectNote
	ret z
	ld hl, wChannelFlags
	add hl, bc
	set 1, [hl]
	jr .started
.music:
	call PlayNote
	ret z
.started:
	ld a, [wScriptChannel]
	cp a, c
	ret nz
	sla c
	ld hl, wScriptPointers
	add hl, bc
	ld a, [hl+]
	ld e, [hl]
	ld hl, wScriptCursor
	ld [hl+], a
	ld [hl], e
	ret

; Opcode $1b. Operands: offset (2), duration (2). Slides from the last note's pitch to the current pitch plus the offset.
ScriptSlideFromLastPitch:
	ld l, c
	ld h, b
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld d, a
	ld a, [hl+]
	ld e, a
	ld a, l
	ld [wScriptCursor], a
	ld a, h
	ld [wScriptCursor + 1], a
	ld a, [wScriptChannel]
	cp a, $03
	ret nc
	push de
	push bc
	ld e, a
	sla e
	ld d, $00
	ld hl, wChannelPitch
	add hl, de
	ld a, [hl+]
	ld b, [hl]
	ld c, a
	pop hl
	add hl, bc
	ld c, l
	ld b, h
	push bc
	ld hl, wChannelLastPitch
	add hl, de
	ld a, [hl+]
	ld b, [hl]
	ld hl, wChannelPitch
	add hl, de
	ld [hl+], a
	ld [hl], b
	pop bc
	pop de
	ld a, [wScriptChannel]
	jp StartPitchSlide

; Opcode $27. Operand: rate (2 bytes, high first). Starts at volume 0 and holds at full volume.
ScriptFadeIn:
	ld a, [wScriptChannel]
	ld e, a
	ld d, $00
	ld hl, wEnvelopeFlags
	add hl, de
	ld a, [hl]
	and a, $f0
	or a, $31
	ld [hl], a
	xor a, a
	ld hl, wEnvelopeVolumes
	add hl, de
	ld [hl], $00
	sla e
	ld hl, wEnvelopeLevels
	add hl, de
	ld [hl+], a
	ld [hl], a
	ld l, c
	ld h, b
	ld a, [hl+]
	ld c, [hl]
	ld hl, wEnvelopeRates + 1
	add hl, de
	ld [hl-], a
	ld [hl], c
	ld hl, wScriptCursor
	ld a, [hl]
	add a, $02
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
	ret

; Opcodes $1c and $29. Operands: mode (nonzero sets), value (added with saturation, signed).
ScriptChangePriority:
	ld a, [wScriptChannel]
	ld e, a
	ld d, $00
	ld hl, wChannelPriorities
	add hl, de
	ld a, [bc]
	inc bc
	and a, a
	ld a, [bc]
	jr nz, .store
	ld e, a
	ld a, [hl]
	bit 7, e
	jr nz, .subtract
	add a, e
	jr nc, .store
	ld a, $ff
	jr .store
.subtract:
	sub a, e
	jr nc, .store
	xor a, a
.store:
	ld [hl], a
	ld hl, wScriptCursor
	ld a, [hl]
	add a, $02
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
	ret

; Handlers of the instrument script opcodes, indexed by opcode.
ScriptOpcodes:
	dw ScriptEnd                        ; $00
	dw ScriptVibrato                    ; $01
	dw ScriptPitchSlide                 ; $02
	dw ScriptSawtooth                   ; $03
	dw ScriptWait                       ; $04
	dw ScriptLoop                       ; $05
	dw ScriptJump                       ; $06
	dw ScriptSetPitch                   ; $07
	dw ScriptAddPitch                   ; $08
	dw ScriptSetVolume                  ; $09
	dw ScriptSetPanning                 ; $0a
	dw ScriptRandomPitch                ; $0b
	dw ScriptNoteOn                     ; $0c
	dw ScriptNoteOff                    ; $0d
	dw ScriptSkipByte                   ; $0e
	dw ScriptSetEnvelope                ; $0f
	dw ScriptSetNoise                   ; $10
	dw ScriptFadeOut                    ; $11
	dw ScriptReleaseChannel             ; $12
	dw ScriptSetHardwareEnvelope        ; $13
	dw ScriptPitchFromPreviousNote      ; $14
	dw ScriptJumpIfNoteAtLeast          ; $15
	dw ScriptJumpIfRandomAtLeast        ; $16
	dw ScriptJumpIfVolumeAtLeast        ; $17
	dw ScriptSetReleaseScript           ; $18
	dw ScriptClearReleaseScript         ; $19
	dw ScriptSetFlag                    ; $1a
	dw ScriptSlideFromLastPitch         ; $1b
	dw ScriptChangePriority             ; $1c
	dw ScriptStartPulseSweep            ; $1d
	dw ScriptSetPulseSweep              ; $1e
	dw ScriptStopPitchEffects           ; $1f
	dw ScriptResetPitchEffects          ; $20
	dw ScriptPlaySample                 ; $21
	dw ScriptPlaySampleForNote          ; $22
	dw ScriptEnd                        ; $23
	dw ScriptStartPulseWidth            ; $24
	dw ScriptStartPulseWidthFromVolume      ; $25
	dw ScriptPlayInstrument             ; $26
	dw ScriptFadeIn                     ; $27
	dw ScriptSetVolumeNow               ; $28
	dw ScriptChangePriority             ; $29
