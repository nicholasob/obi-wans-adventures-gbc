; Switch ROM bank to A and record it in the HRAM shadow address stored in
; wAudioBankShadow (LOW(hRomBank)). The unreferenced .waveTimerIsr streams wave
; samples. guess: meant for the timer interrupt, whose vector only returns.
SoundSetRomBank:
	push af
	ld a, [wAudioBankShadow]
	ld c, a
	pop af
	ldh [c], a
	ld [rROMB0 + $100], a
	ret
.decSilenceCount:
	dec a
	ld [wWaveFill], a
	ret
.waveTimerIsr:
	ld a, [wSampleMode]
	bit 6, a
	ret z
	ld a, [wStreamTimerReload]
	ldh [rTIMA], a
	ldh [rTMA], a
	ld a, [wWaveFill]
	and a, a
	jr nz, .decSilenceCount
	ld hl, wSampleBlocks
	ld a, [hl]
	sub a, $01
	ld [hl+], a
	ld c, a
	ld a, [hl]
	sbc a, $00
	ld [hl], a
	or a, c
	jr z, .sampleFinished
	ld a, [wSampleBank]
	call SoundSetRomBank
	ld hl, wSamplePointer
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld c, LOW(rAUD3WAVE_0)
	xor a, a
	ldh [rAUD3ENA], a
	ld a, [hl+]
	ld b, a
	and a, $f0
	cp a, $70
	jr z, .silenceChunk
	ld a, b
	ldh [c], a
	inc c
	REPT 14
		ld a, [hl+]
		ldh [c], a
		inc c
	ENDR
	ld a, [hl+]
	ldh [c], a
.enableAndRetrigger:
	ld a, $80
	ldh [rAUD3ENA], a
	ld a, [wChannelPeriodHigh + 2]
	or a, $80
	ldh [rAUD3HIGH], a
	and a, $7f
	ldh [rAUD3HIGH], a
	ld a, l
	ld b, h
	ld hl, wSamplePointer
	ld [hl+], a
	ld [hl], b
	bit 7, b
	jr z, .noBankWrap
	ld [hl], $40
	ld hl, wSampleBank
	inc [hl]
.noBankWrap:
	ret
.sampleFinished:
	call StopWaveStream
	ld a, [wPulseWidth]
	ld l, a
	ld a, [wPulseWidth + 1]
	ld h, a
	or a, l
	ret z
	jp hl
.silenceChunk:
	ld a, [hl+]
	ld [wWaveFill], a
	ld bc, $000e
	add hl, bc
	ld c, l
	ld b, h
	ld hl, rAUD3WAVE_0
	ld a, $88
	REPT 15
		ld [hl+], a
	ENDR
	ld [hl], a
	ld l, c
	ld h, b
	jr .enableAndRetrigger

; Stop the wave sample stream: clear its flag, switch the timer interrupt off and silence channel 3.
StopWaveStream:
	ld hl, wSampleMode
	res 6, [hl]
	xor a, a
	ld [wChannelPriorities + 2], a
	ldh a, [rIE]
	and a, $1b
	ldh [rIE], a
	ldh a, [rIF]
	and a, $1b
	ldh [rIF], a
	xor a, a
	ldh [rAUD3ENA], a
	ldh [rTAC], a
	ld a, $80
	ldh [rAUD3ENA], a
	ldh a, [rAUDTERM]
	and a, $bb
	ldh [rAUDTERM], a
	ret

; Map sound sample bank wSampleBank, copy 16 bytes from HL to channel 3 wave RAM
; via LoadWaveRam, and restore ROM bank wAudioBank. Unreferenced.
SoundLoadWaveSample:
	push bc
	ld a, [wSampleBank]
	call SoundSetRomBank
	call LoadWaveRam
	ld a, [wAudioBank]
	call SoundSetRomBank
	pop bc
	ret

; The same, but a block that begins with $7x is silence: its second byte is the repeat count for wWaveFill.
SoundLoadWaveBlock:
	push bc
	ld a, [wSampleBank]
	call SoundSetRomBank
	ld a, [hl]
	and a, $f0
	cp a, $70
	jr nz, .notSilence
	inc hl
	ld a, [hl+]
	ld [wWaveFill], a
	xor a, a
	ldh [rAUD3ENA], a
	ld a, $88
	ld c, $10
	push hl
	ld hl, rAUD3WAVE_0
.fillSilence:
	ld [hl+], a
	dec c
	jr nz, .fillSilence
	ld a, $80
	ldh [rAUD3ENA], a
	ld bc, $000e
	pop hl
	add hl, bc
	jr .restoreBank
.notSilence:
	xor a, a
	ld [wWaveFill], a
	call LoadWaveRam
.restoreBank:
	ld a, [wAudioBank]
	call SoundSetRomBank
	pop bc
	ret

; Same as SoundLoadWaveBlock, except non-silence chunks keep
; wWaveFill unchanged, and channel 3 is retriggered from wChannelPeriodHigh + 2 afterward.
SoundLoadWaveSampleAndRetrigger:
	push bc
	ld a, [wSampleBank]
	call SoundSetRomBank
	ld a, [hl]
	and a, $f0
	cp a, $70
	jr nz, .normalSample
	inc hl
	ld a, [hl+]
	ld [wWaveFill], a
	xor a, a
	ldh [rAUD3ENA], a
	ld a, $88
	ld c, $10
	push hl
	ld hl, rAUD3WAVE_0
.fillSilence:
	ld [hl+], a
	dec c
	jr nz, .fillSilence
	ld a, $80
	ldh [rAUD3ENA], a
	ld bc, $000e
	pop hl
	add hl, bc
	jr .retrigger

.normalSample:
	call LoadWaveRam
.retrigger:
	ld a, [wChannelPeriodHigh + 2]
	or a, $80
	ldh [rAUD3HIGH], a
	and a, $7f
	ldh [rAUD3HIGH], a
	ld a, [wAudioBank]
	call SoundSetRomBank
	pop bc
	ret

; Disable channel 3, copy 16 bytes from HL into rAUD3WAVE_0..rAUD3WAVE_F, and
; re-enable channel 3.
LoadWaveRam:
	ld c, LOW(rAUD3WAVE_0)
	xor a, a
	ldh [rAUD3ENA], a
	REPT 15
		ld a, [hl+]
		ldh [c], a
		inc c
	ENDR
	ld a, [hl+]
	ldh [c], a
	ld a, $80
	ldh [rAUD3ENA], a
	ret

; Play BC blocks of a 4-bit sample through the envelopes of channels 1 and 2. Nothing else runs until it ends
; or a button of wPcmAbortButtons is pressed.
PlayPcmLoop:
	call .streamSample
	ld a, [wAudioBank]
	ld [rROMB0 + $100], a
	ret
.streamSample:
	ld a, [wSampleBank]
	ld [rROMB0 + $100], a
	ld e, $00
	ld hl, wSamplePointer
	ld a, [hl+]
	ld h, [hl]
	ld l, a
.nextChunk:
	ld a, [hl]
	ld d, a
	and a, $f0
	cp a, $70
	ld a, d
	jr z, .silenceChunk
	ld d, $20
.nextNibble:
	bit 0, d
	jr nz, .highNibble
	nop
	nop
	jr .outputNibble
.highNibble:
	inc hl
	swap a
.outputNibble:
	and a, $f0
	cp a, e
	ld e, a
	jr z, .skipWrite
	ldh [rAUD1ENV], a
	ldh [rAUD2ENV], a
	ld a, $87
	ldh [rAUD1HIGH], a
	ldh [rAUD2HIGH], a
	jr .delay
.skipWrite:
	REPT 12
		nop
	ENDR
.delay:
	ld a, $14
.delayLoop:
	dec a
	jr nz, .delayLoop
	dec d
	ld a, [hl]
	jr nz, .nextNibble
.advanceBank:
	bit 7, h
	jr z, .checkAbort
	ld h, $40 ; constant, ROMX bank start high byte ($4000)
	ld a, [wSampleBank]
	inc a
	ld [wSampleBank], a
	ld [rROMB0 + $100], a
.checkAbort:
	push bc
	call .readJoypadRaw
	ld a, [wPcmAbortButtons]
	and a, b
	pop bc
	ret nz
	dec bc
	ld a, b
	or a, c
	jr nz, .nextChunk
	ret
.silenceChunk:
	inc hl
	ld a, [hl+]
	ld [wWaveFill], a
	push bc
	ld bc, $000e
	add hl, bc
	pop bc
.silenceRepeat:
	ld a, $77
	ld d, $20
.silenceNibble:
	bit 0, d
	jr nz, .silenceSwap
	jr .silenceMask
.silenceSwap:
	swap a
.silenceMask:
	and a, $f0
	cp a, e
	ld e, a
	jr z, .silenceSkip
	ldh [rAUD1ENV], a
	ldh [rAUD2ENV], a
	ld a, $87
	ldh [rAUD1HIGH], a
	ldh [rAUD2HIGH], a
	jr .silenceDelay
.silenceSkip:
	REPT 12
		nop
	ENDR
.silenceDelay:
	ld a, $14
.silenceDelayLoop:
	dec a
	jr nz, .silenceDelayLoop
	dec d
	ld a, $77
	jr nz, .silenceNibble
	ld a, [wWaveFill]
	dec a
	ld [wWaveFill], a
	jr nz, .silenceRepeat
	jr .advanceBank
.readJoypadRaw:
	ld c, LOW(rP1)
	ld a, $10
	ldh [c], a
	REPT 5
		nop
	ENDR
	REPT 14
		ldh a, [c]
	ENDR
	and a, $0f
	cpl
	ld b, a
	ld a, $30
	ldh [c], a
	ret
