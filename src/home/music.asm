; Return in HL the beats per minute from the sequence header of the playing track. Header words are big-endian.
ReadTrackTempo:
	ld a, [wTrackBank]
	call SoundSetRomBank
	ld a, [wTrackAddress]
	ld l, a
	ld a, [wTrackAddress + 1]
	ld h, a
	ld bc, $0004
	add hl, bc
	ld a, [hl+]
	ld l, [hl]
	ld h, a
	ld a, [wAudioBank]
	jp SoundSetRomBank

; Read the track's four first instruments and instrument map address, then the order list of each of the four lanes.
; The header starts with the offsets of the order list table and the pattern table; a lane offset of 0 is unused.
SetUpTrackLanes:
	ld a, [wTrackBank]
	call SoundSetRomBank
	ld a, [wTrackAddress]
	ld l, a
	ld a, [wTrackAddress + 1]
	ld h, a
	push hl
	ld bc, -$84 ; constant, back to the start of the track
	add hl, bc
	ld a, [hl+]
	ld [wLaneInstruments], a
	ld a, [hl+]
	ld [wLaneInstruments + 1], a
	ld a, [hl+]
	ld [wLaneInstruments + 2], a
	ld a, [hl+]
	ld [wLaneInstruments + 3], a
	ld a, l
	ld [wTrackInstrumentMap], a
	ld a, h
	ld [wTrackInstrumentMap + 1], a
	pop hl
	ld a, [hl+]
	ld b, a
	ld a, [hl-]
	ld c, a
	ld e, l
	ld d, h
	add hl, bc
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	or a, b
	jr z, .lane1
	push hl
	ld l, e
	ld h, d
	add hl, bc
	ld a, l
	ld [wLaneOrderPointers], a
	ld a, h
	ld [wLaneOrderPointers + 1], a
	ld hl, wMusicFlags
	set 0, [hl]
	pop hl
.lane1:
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	or a, b
	jr z, .lane2
	push hl
	ld l, e
	ld h, d
	add hl, bc
	ld a, l
	ld [wLaneOrderPointers + 2], a
	ld a, h
	ld [wLaneOrderPointers + 3], a
	ld hl, wMusicFlags
	set 1, [hl]
	pop hl
.lane2:
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	or a, b
	jr z, .lane3
	push hl
	ld l, e
	ld h, d
	add hl, bc
	ld a, l
	ld [wLaneOrderPointers + 4], a
	ld a, h
	ld [wLaneOrderPointers + 5], a
	ld hl, wMusicFlags
	set 2, [hl]
	pop hl
.lane3:
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	or a, b
	jr z, .readFirst
	push hl
	ld l, e
	ld h, d
	add hl, bc
	ld a, l
	ld [wLaneOrderPointers + 6], a
	ld a, h
	ld [wLaneOrderPointers + 7], a
	pop hl
	ld hl, wMusicFlags
	set 3, [hl]
.readFirst:
	ld hl, wLaneOrderPointers
	ld de, wLaneOrderTimers + 2
	xor a, a
.nextLane:
	ld [wSoundTemp], a
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	or a, c
	jr z, .skip
	ld a, [bc]
	inc bc
	ld [de], a
	dec de
	ld a, [bc]
	ld [de], a
	inc de
	inc bc
	ld a, [bc]
	ld [wSoundTemp + 1], a
	ld bc, wLanePatterns
	ld a, [wSoundTemp]
	add a, c
	ld c, a
	ld a, b
	adc a, $00
	ld b, a
	ld a, [wSoundTemp + 1]
	ld [bc], a
.skip:
	inc de
	inc de
	inc de
	ld a, [wSoundTemp]
	inc a
	cp a, $04
	jr nz, .nextLane
	ld a, [wAudioBank]
	jp SoundSetRomBank

; Move lane A to its next order record and add that record's wait.
AdvanceLaneOrder:
	sla a
	ld e, a
	ld d, $00
	ld a, [wTrackBank]
	call SoundSetRomBank
	ld hl, wLaneOrderPointers
	add hl, de
	push hl
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld bc, $0003
	add hl, bc
	pop bc
	ld a, l
	ld [bc], a
	inc bc
	ld a, h
	ld [bc], a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	ld a, [hl]
	ld hl, wLanePatterns
	srl e
	add hl, de
	ld [hl], a
	ld a, e
	sla e
	add a, e
	ld e, a
	ld hl, wLaneOrderTimers + 1
	add hl, de
	ld a, [hl]
	add a, c
	ld [hl+], a
	ld a, [hl]
	adc a, b
	ld [hl], a
	ld a, [wAudioBank]
	jp SoundSetRomBank

; Follow the jump record of lane A: signed by 16-bit wrap, relative to the start of its list.
JumpLaneOrder:
	sla a
	ld e, a
	ld d, $00
	ld a, [wTrackBank]
	call SoundSetRomBank
	ld hl, wLaneOrderPointers
	add hl, de
	push hl
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld bc, $0003
	add hl, bc
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	push bc
	ld a, [hl+]
	ld b, a
	ld c, [hl]
	push de
	ld a, e
	srl a
	add a, e
	ld e, a
	ld hl, wLaneOrderTimers + 1
	add hl, de
	ld a, [hl]
	add a, c
	ld [hl+], a
	ld a, [hl]
	adc a, b
	ld [hl], a
	pop de
	ld a, [wTrackAddress]
	ld l, a
	ld a, [wTrackAddress + 1]
	ld h, a
	ld a, [hl+]
	ld b, a
	ld a, [hl-]
	ld c, a
	push hl
	add hl, bc
	add hl, de
	ld a, [hl+]
	ld b, a
	ld c, [hl]
	pop hl
	add hl, bc
	pop bc
	add hl, bc
	pop bc
	ld a, l
	ld [bc], a
	inc bc
	ld a, h
	ld [bc], a
	inc hl
	inc hl
	ld a, [hl]
	ld hl, wLanePatterns
	srl e
	add hl, de
	ld [hl], a
	ld a, [wAudioBank]
	jp SoundSetRomBank

; Point lane A at pattern C.
SetLanePattern:
	sla a
	ld e, a
	ld d, $00
	push de
	ld b, $00
	sla c
	ld a, [wTrackBank]
	push bc
	call SoundSetRomBank
	pop bc
	ld a, [wTrackAddress]
	ld l, a
	ld a, [wTrackAddress + 1]
	ld h, a
	inc hl
	inc hl
	ld a, [hl+]
	ld d, a
	ld a, [hl-]
	ld e, a
	dec hl
	dec hl
	push hl
	add hl, de
	add hl, bc
	ld a, [hl+]
	ld l, [hl]
	ld h, a
	pop bc
	add hl, bc
	ld c, l
	ld b, h
	pop de
	ld hl, wLanePatternPointers
	add hl, de
	ld a, c
	ld [hl+], a
	ld [hl], b
	ld a, [wAudioBank]
	jp SoundSetRomBank

; Read the event of lane A. Returns D = note (bit 7: none), E = level, A = instrument with bit 7 set or 0,
; BC = how long the note is held. An event is: level and delay (word), note, then optional instrument and duration.
ReadPatternEvent:
	sla a
	ld e, a
	ld d, $00
	ld a, [wTrackBank]
	call SoundSetRomBank
	xor a, a
	ld [wSoundTemp + 1], a
	ld hl, wLanePatternPointers
	add hl, de
	push hl
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, [hl+]
	inc hl
	swap a
	and a, $0f
	ld e, a
	ld a, [hl+]
	ld d, a
	bit 7, a
	jr z, .duration
	cp a, $ff
	jr z, .checkEnd
.note:
	and a, $7f
	ld d, a
	ld a, e
	and a, a
	jr z, .instrumentOnly
	ld a, [hl+]
	or a, $80
	ld [wSoundTemp + 1], a
	jr .duration
.checkEnd:
	ld d, a
	ld a, e
	cp a, $0f
	ld a, d
	jr nz, .note
	jr .done
.instrumentOnly:
	ld a, d
	or a, $80
	ld d, a
	ld [wSoundTemp + 1], a
	jr .done
.duration:
	ld a, [hl+]
	bit 7, a
	jr z, .shortDuration
	and a, $7f
	ld b, a
	ld a, [hl+]
	ld c, a
	jr .done
.shortDuration:
	ld c, a
	ld b, $00
.done:
	ld a, h
	ld [wSoundTemp + 3], a
	ld a, l
	pop hl
	ld [hl+], a
	ld a, [wSoundTemp + 3]
	ld [hl], a
	ld a, [wAudioBank]
	push bc
	call SoundSetRomBank
	pop bc
	ld a, [wSoundTemp + 1]
	ret

; Add the 12-bit delay of lane A's next event to its timer.
AddEventDelay:
	sla a
	ld e, a
	ld d, $00
	ld a, [wTrackBank]
	call SoundSetRomBank
	ld hl, wLanePatternPointers
	add hl, de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld c, a
	ld hl, wLaneEventTimers + 1
	push de
	ld a, e
	srl a
	add a, e
	ld e, a
	add hl, de
	pop de
	ld a, [hl]
	add a, c
	ld [hl+], a
	push af
	ld a, b
	and a, $0f
	ld c, a
	pop af
	ld a, [hl]
	adc a, c
	ld [hl], a
	ld a, [wAudioBank]
	jp SoundSetRomBank

; Translate song instrument A into a driver instrument with the track's map.
MapTrackInstrument:
	push de
	push hl
	push bc
	ld e, a
	ld d, $00
	ld hl, wTrackInstrumentMap
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	add hl, de
	ld a, [wTrackBank]
	call SoundSetRomBank
	ld e, [hl]
	ld a, [wAudioBank]
	call SoundSetRomBank
	ld a, e
	pop bc
	pop hl
	pop de
	ret
	nop
