; Slide tone channel A (bit 7: BC is relative) to pitch BC within DE frames.
StartPitchSlide:
	sla a
	push af
	bit 1, a
	jr z, .notChannel1
	ld hl, wChannelFlags + 1
	jr .clearEffects
.notChannel1:
	bit 2, a
	jr z, .channel0
	ld hl, wChannelFlags + 2
	jr .clearEffects
.channel0:
	ld hl, wChannelFlags
.clearEffects:
	res 0, [hl]
	res 2, [hl]
	res 3, [hl]
	res 4, [hl]
	ld hl, wPitchEffectTimers
	add a, l
	ld l, a
	ld a, h
	adc a, $00
	ld h, a
	ld a, e
	ld [hl+], a
	ld [hl], d
	pop af
	ld d, $00
	ld e, a
	jr nc, .absolute
	push bc
	ld hl, wChannelPitch
	add hl, de
	ld a, c
	add a, [hl]
	ld c, a
	ld a, b
	inc hl
	adc a, [hl]
	ld hl, wPitchEffectValues + 1
	add hl, de
	ld [hl-], a
	ld [hl], c
	pop bc
	jr .divide
.absolute:
	ld hl, wPitchEffectValues
	add hl, de
	ld a, c
	ld [hl+], a
	ld [hl], b
	ld hl, wChannelPitch
	add hl, de
	ld a, c
	sub a, [hl]
	ld c, a
	ld a, b
	inc hl
	sbc a, [hl]
	ld b, a
.divide:
	ld hl, wPitchEffectTimers
	add hl, de
	bit 7, b
	jr nz, .negative
	ld a, [hl+]
	push bc
	ld b, [hl]
	ld c, a
	pop hl
	call DivideHlByBcKeepDe
	jr .store
.negative:
	ld a, c
	cpl
	add a, $01
	ld c, a
	ld a, b
	cpl
	adc a, $00
	ld b, a
	ld a, [hl+]
	push bc
	ld b, [hl]
	ld c, a
	pop hl
	call DivideHlByBcKeepDe
	ld a, l
	cpl
	add a, $01
	ld l, a
	ld a, h
	cpl
	adc a, $00
	ld h, a
.store:
	ld a, l
	ld b, h
	ld hl, wPitchEffectSteps
	add hl, de
	ld [hl+], a
	ld [hl], b
	srl e
	ld hl, wChannelFlags
	add hl, de
	set 2, [hl]
	ret

; Start a triangle vibrato on tone channel C: DE = step per frame, B = frames between two
; reversals (half the period). The first one comes after B / 2.
StartVibrato:
	ld a, b
	ld b, $00
	sla c
	ld hl, wPitchEffectLimits
	add hl, bc
	ld [hl], a
	ld hl, wPitchEffectTimers
	add hl, bc
	srl a
	jr nz, .halfSet
	inc a
.halfSet:
	ld [hl], a
	ld hl, wPitchEffectSteps
	add hl, bc
	ld a, e
	ld [hl+], a
	ld [hl], d
	ld hl, wPitchEffectValues
	add hl, bc
	xor a, a
	ld [hl+], a
	ld [hl], a
	srl c
	ld hl, wChannelFlags
	add hl, bc
	ld a, [hl]
	and a, $e2
	or a, $01
	ld [hl], a
	ret

; Start a sawtooth pitch effect on channel A (bit 7: the second one): BC = step, DE = limit.
StartSawtooth:
	bit 7, a
	res 7, a
	push af
	push de
	ld hl, wChannelFlags
	ld d, $00
	ld e, a
	add hl, de
	ld a, [hl]
	jr nz, .second
	and a, $f2
	ld [hl], a
	jr .store
.second:
	and a, $ea
	ld [hl], a
	ld a, e
	add a, $03
	ld e, a
.store:
	sla e
	ld hl, wPitchEffectSteps
	add hl, de
	ld a, c
	ld [hl+], a
	ld [hl], b
	pop bc
	ld hl, wPitchEffectLimits
	add hl, de
	ld a, c
	ld [hl+], a
	ld [hl], b
	ld hl, wSawtoothValues
	add hl, de
	xor a, a
	ld [hl+], a
	ld [hl], a
	pop af
	ld e, a
	ld hl, wChannelFlags
	add hl, de
	jr nz, .secondFlag
	set 3, [hl]
	ret
.secondFlag:
	set 4, [hl]
	ret

; Advance slides, vibratos and sawtooth effects of the three tone channels.
UpdatePitchEffects:
	ld bc, $0003
	ld hl, wChannelFlags + 2
.nextChannel:
	bit 2, [hl]
	jr nz, .slide
	bit 0, [hl]
	jr nz, .vibrato
	bit 3, [hl]
	jp nz, .sawtooth
.sawtooth2:
	bit 4, [hl]
	jp nz, .secondSawtooth
.next:
	dec hl
	dec c
	jr nz, .nextChannel
	ret
.slide:
	push bc
	push hl
	dec c
	sla c
	set 5, [hl]
	ld hl, wPitchEffectTimers + 1
	add hl, bc
	ld a, [hl-]
	or a, [hl]
	jr nz, .slideStep
	ld hl, wPitchEffectValues
	add hl, bc
	ld a, [hl+]
	ld d, [hl]
	ld hl, wChannelPitch
	add hl, bc
	ld [hl+], a
	ld [hl], d
	pop hl
	pop bc
	res 2, [hl]
	jr .next
.slideStep:
	dec [hl]
	ld a, [hl+]
	cp a, $ff
	jr nz, .addStep
	dec [hl]
.addStep:
	ld hl, wPitchEffectSteps
	add hl, bc
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	ld hl, wChannelPitch
	add hl, bc
	ld a, [hl]
	add a, e
	ld [hl+], a
	ld a, [hl]
	adc a, d
	ld [hl], a
	pop hl
	pop bc
	jr .next
.vibrato:
	push bc
	push hl
	set 5, [hl]
	dec c
	sla c
	ld hl, wPitchEffectSteps
	add hl, bc
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	ld hl, wPitchEffectValues
	add hl, bc
	ld a, [hl]
	add a, e
	ld [hl+], a
	ld a, [hl]
	adc a, d
	ld [hl-], a
	ld d, a
	ld a, [hl]
	ld hl, wChannelPitchEffect
	add hl, bc
	add a, [hl]
	ld [hl+], a
	ld a, [hl]
	adc a, d
	ld [hl], a
	ld hl, wPitchEffectTimers
	add hl, bc
	dec [hl]
	jr nz, .vibratoDone
	ld e, l
	ld d, h
	ld hl, wPitchEffectLimits
	add hl, bc
	ld a, [hl]
	ld [de], a
	ld hl, wPitchEffectSteps
	add hl, bc
	ld a, [hl]
	cpl
	add a, $01
	ld [hl+], a
	ld a, [hl]
	cpl
	adc a, $00
	ld [hl], a
.vibratoDone:
	pop hl
	pop bc
	jp .next
.sawtooth:
	push bc
	push hl
	dec c
	sla c
	call StepSawtooth
	ld hl, wChannelPitchEffect
	add hl, bc
	ld a, [hl]
	add a, e
	ld [hl+], a
	ld a, [hl]
	adc a, d
	ld [hl], a
	pop hl
	pop bc
	set 5, [hl]
	jp .sawtooth2
.secondSawtooth:
	push bc
	push hl
	ld a, c
	add a, $03
	sla a
	ld c, a
	call StepSawtooth
	ld a, c
	sub a, $06
	ld c, a
	ld hl, wChannelPitchEffect
	add hl, bc
	ld a, [hl]
	add a, e
	ld [hl+], a
	ld a, [hl]
	adc a, d
	ld [hl], a
	pop hl
	pop bc
	set 5, [hl]
	jp .next

; Add the step to sawtooth BC, wrap it at its limit and return the value in DE.
StepSawtooth:
	ld hl, wPitchEffectSteps
	add hl, bc
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	ld hl, wSawtoothValues
	add hl, bc
	ld a, [hl]
	add a, e
	ld [hl+], a
	ld e, a
	ld a, [hl]
	adc a, d
	ld [hl], a
	ld d, a
	ld hl, wPitchEffectLimits
	add hl, bc
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	bit 7, h
	jr nz, .falling
	call SoundCompareHlDe
	ret nc
.wrap:
	ld a, e
	sub a, l
	ld e, a
	ld a, d
	sbc a, h
	ld hl, wSawtoothValues + 1
	add hl, bc
	ld [hl-], a
	ld [hl], e
	ret
.falling:
	dec hl
	call SoundCompareHlDe
	ret c
	inc hl
	jr .wrap

; Start envelope HL on channel C. A record is: attack rate, decay rate (words), sustain level (byte),
; release rate (word). Rates are signed 8.8 per frame.
; Quirk: it clears the level of channel 0 in wEnvelopeLevels, whatever C is.
StartEnvelope:
	ld a, [hl+]
	ld e, a
	ld a, [hl+]
	ld d, a
	push de
	ld e, l
	ld d, h
	ld b, $00
	sla c
	ld hl, wEnvelopePointers
	add hl, bc
	ld a, e
	ld [hl+], a
	ld [hl], d
	pop de
	ld hl, wEnvelopeRates
	add hl, bc
	ld a, e
	ld [hl+], a
	ld [hl], d
	ld hl, wEnvelopeLevels
	xor a, a
	ld [hl+], a
	ld [hl], a
	srl c
	ld hl, wEnvelopeVolumes
	add hl, bc
	ld [hl], a
	ld hl, wEnvelopeFlags
	add hl, bc
	ld a, [hl]
	and a, $f0
	or a, $21
	ld [hl], a
	ret

; Advance the envelopes of the four channels.
UpdateEnvelopes:
	ld de, $0004
	ld hl, wEnvelopeFlags + 3
.nextChannel:
	ld a, [hl]
	and a, $0b
	jr nz, .active
.skip:
	dec hl
	dec e
	jr nz, .nextChannel
	ret
.active:
	push hl
	push de
	dec e
	sla e
	bit 1, a
	jr nz, .decay
	bit 3, a
	jp nz, .release
	ld hl, wEnvelopeLevels + 1
	add hl, de
	ld a, [hl]
	cp a, $0f
	jr nc, .peak
.step:
	ld hl, wEnvelopeRates
	add hl, de
	ld a, [hl+]
	ld b, [hl]
	ld hl, wEnvelopeLevels
	add hl, de
	add a, [hl]
	ld [hl+], a
	ld a, [hl]
	adc a, b
	ld [hl], a
	srl e
	ld hl, wEnvelopeVolumes
	add hl, de
	ld c, [hl]
	ld [hl], a
	cp a, c
	jr z, .unchanged
	pop de
	pop hl
	set 5, [hl]
	jr .skip
.unchanged:
	pop de
	pop hl
	jr .skip
.peak:
	; Attack done. Hold full volume if bit 4 is set, else load the decay rate.
	ld a, $0f
	ld [hl-], a
	ld [hl], $00
	srl e
	ld hl, wEnvelopeVolumes
	add hl, de
	ld a, [hl]
	ld [hl], $0f
	ld hl, wEnvelopeFlags
	add hl, de
	cp a, $0f
	jr z, .checkHold
	set 5, [hl]
.checkHold:
	ld a, [hl]
	and a, $f0
	bit 4, a
	jr z, .startDecay
	res 4, a
	ld [hl], a
	pop de
	pop hl
	jr .skip
.startDecay:
	or a, $02
	ld [hl], a
	sla e
	ld hl, wEnvelopePointers
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, [hl+]
	ld b, [hl]
	ld hl, wEnvelopeRates
	add hl, de
	ld [hl+], a
	ld [hl], b
	ld hl, wEnvelopePointers
	add hl, de
	ld a, [hl]
	add a, $02
	ld [hl+], a
	ld a, [hl]
	adc a, $00
	ld [hl], a
.decay:
	ld hl, wEnvelopePointers
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, [hl]
	ld hl, wEnvelopeLevels + 1
	add hl, de
	ld b, [hl]
	bit 7, b
	jr nz, .sustain
	cp a, b
	jr c, .step
.sustain:
	; Decay done. Stay at its level and load the release rate for later.
	ld [hl-], a
	ld [hl], $00
	ld c, a
	ld hl, wEnvelopePointers
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hl+]
	ld b, [hl]
	ld hl, wEnvelopeRates
	add hl, de
	ld [hl+], a
	ld [hl], b
	srl e
	ld hl, wEnvelopeVolumes
	add hl, de
	ld a, [hl]
	ld [hl], c
	ld hl, wEnvelopeFlags
	add hl, de
	cp a, c
	jr z, .setPhase
	set 5, [hl]
.setPhase:
	ld a, [hl]
	and a, $f0
	or a, $04
	ld [hl], a
.popNext:
	pop de
	pop hl
	jp .skip
.release:
	; Release: fade out, then clear the phase.
	ld hl, wEnvelopeRates
	add hl, de
	ld a, [hl+]
	ld b, [hl]
	ld c, a
	ld hl, wEnvelopeLevels
	add hl, de
	ld a, [hl]
	add a, c
	ld [hl+], a
	ld c, a
	ld a, [hl]
	adc a, b
	ld [hl], a
	ld b, a
	srl e
	ld hl, wEnvelopeVolumes
	add hl, de
	bit 7, a
	jr nz, .silent
	or a, c
	jr z, .silent
	ld a, [hl]
	ld [hl], b
	cp a, b
	jr z, .popNext
	pop de
	pop hl
	set 5, [hl]
	jp .skip
.silent:
	ld c, [hl]
	ld [hl], $00
	pop de
	pop hl
	ld a, [hl]
	and a, $f0
	ld [hl], a
	ld a, c
	and a, a
	jp z, .skip
	set 5, [hl]
	jp .skip

; Return in A about A * E / 15, both 0 to 15, from VolumeProducts.
ScaleVolume:
	swap a
	or a, e
	srl a
	ld e, a
	ld d, $00
	ld hl, VolumeProducts
	jr c, .lowNibble
	add hl, de
	ld a, [hl]
	swap a
	and a, $0f
	ret
.lowNibble:
	add hl, de
	ld a, [hl]
	and a, $0f
	ret

; 16 by 16 table of nibbles: row and column are volumes, the entry is their product over 15. High nibble is the even column.
VolumeProducts:
	db $00, $00, $00, $00, $00, $00, $00, $00
	db $00, $00, $00, $00, $01, $11, $11, $11
	db $00, $00, $01, $11, $11, $11, $22, $22
	db $00, $01, $11, $11, $22, $22, $33, $33
	db $00, $01, $11, $22, $22, $33, $33, $44
	db $00, $11, $12, $22, $33, $34, $44, $55
	db $00, $11, $22, $23, $34, $44, $55, $66
	db $00, $11, $22, $33, $44, $55, $66, $77
	db $01, $12, $23, $34, $45, $56, $77, $78
	db $01, $12, $23, $44, $55, $67, $78, $89
	db $01, $12, $33, $45, $56, $77, $89, $9a
	db $01, $22, $34, $45, $67, $78, $9a, $ab
	db $01, $22, $34, $56, $67, $89, $aa, $bc
	db $01, $23, $34, $56, $78, $9a, $ab, $cd
	db $01, $23, $45, $67, $78, $9a, $bc, $de
	db $01, $23, $45, $67, $89, $ab, $cd, $ef

; Load the next block of a sample that is streamed once per frame, and stop the channel after the last one.
UpdateStreamedSample:
	ld hl, wSampleBlocks
	ld a, [hl]
	sub a, $01
	ld [hl+], a
	ld c, a
	ld a, [hl]
	sbc a, $00
	ld [hl], a
	or a, c
	jr z, .finished
	ld hl, wSamplePointer
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	call SoundLoadWaveSampleAndRetrigger
	bit 7, h
	jr z, .advance
	ld h, $40 ; constant, the sample continues at the start of the next ROM bank
	ld a, [wSampleBank]
	inc a
	ld [wSampleBank], a
.advance:
	ld a, l
	ld b, h
	ld hl, wSamplePointer
	ld [hl+], a
	ld [hl], b
	ret
.finished:
	ld hl, wSampleMode
	res 7, [hl]
	ld c, $02
	jp SilenceChannel
