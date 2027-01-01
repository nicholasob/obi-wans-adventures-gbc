; Start track A from TrackDirectory. Out of range numbers are ignored.
; A track is: 4 first instruments, a 128-byte instrument map, then the sequence header.
StartMusic:
	ld hl, TrackCount
	cp a, [hl]
	ret nc
	ld d, $00
	ld e, a
	ld h, $00
	ld l, a
	sla l
	rl h
	add hl, de
	ld e, l
	ld d, h
	ld hl, TrackDirectoryOffset
	ld a, [hl+]
	ld b, [hl]
	ld c, a
	ld hl, AudioHeader
	add hl, bc
	add hl, de
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, [wAudioBank]
	add a, b
	ld bc, $0084
	add hl, bc
	ld [wTrackBank], a
	ld a, h
	ld [wTrackAddress + 1], a
	ld a, l
	ld [wTrackAddress], a
	xor a, a
	ld [wMusicFlags], a
	ld hl, wLaneOrderPointers
	ld bc, $0045
.clear:
	xor a, a
	ld [hl+], a
	dec bc
	ld a, c
	or a, b
	jr nz, .clear
	call SetTrackTempo
	call SetUpTrackLanes
	ld a, $e4
	ld [wLaneChannels], a
	ld hl, wMusicFlags
	set 7, [hl]
	ret

; Return A = 1 if any lane has an order list or a pattern, else 0. Unreferenced.
IsMusicPlaying:
	ld a, [wMusicFlags]
	and a, $0f
	jr nz, .yes
	ld a, [wLaneActive]
	and a, a
	jr nz, .yes
	xor a, a
	ret
.yes:
	ld a, $01
	ret

; Multiply the tempo by BC (8.8), or restore the track's own if BC = 0. Unreferenced.
ScaleMusicTempo:
	ld a, c
	or a, b
	jr z, SetTrackTempo
	ld hl, wTrackTempo
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	call MultiplyHlByBc
	ld a, h
	ld hl, wTrackTempo
	ld [hl+], a
	ld [hl], c
	ret

; Set wTrackTempo from the track's beats per minute: ticks per frame = BPM * 102 / 60.
SetTrackTempo:
	call ReadTrackTempo
	ld c, l
	ld b, h
	ld a, $66
	call MultiplyAByBc
	ld bc, $003c
	call DivideHlByBcKeepDe
	ld a, l
	ld [wTrackTempo], a
	ld a, h
	ld [wTrackTempo + 1], a
	ret

; Pause a playing track and release its channels.
PauseMusicTrack:
	ld hl, wMusicFlags
	bit 7, [hl]
	ret z
	set 4, [hl]

; Stop the sequencer and release the channels that no sound effect holds.
StopMusicTrack:
	ld hl, wMusicFlags
	res 7, [hl]
	ld hl, wChannelFlags
	xor a, a
.nextChannel:
	bit 1, [hl]
	inc hl
	call z, ReleaseMusicChannel
	inc a
	cp a, $04
	jr nz, .nextChannel
	ret

; Stop the script of channel A, release it and silence it. Keeps AF and HL.
ReleaseMusicChannel:
	push af
	push hl
	ld [wScriptChannel], a
	ld c, a
	ld b, $00
	sla c
	ld hl, wScriptPointers
	add hl, bc
	xor a, a
	ld [hl+], a
	ld [hl], a
	call ReleaseChannel
	call ScriptNoteOff
	pop hl
	pop af
	ret

; Continue a paused track. Returns A = 1 if there was one, else 0.
ResumeMusicTrack:
	xor a, a
	ld hl, wMusicFlags
	bit 4, [hl]
	ret z
	res 4, [hl]
	set 7, [hl]
	ld a, $01
	ret

; Return A = 82, the size of the playback state. Unreferenced.
GetMusicStateSize:
	ld a, $52
	ret

; Copy the playback state to HL. C must be 82.
SaveMusicPlayback:
	ld a, $52
	cp a, c
	ret nz
	ld de, wMusicFlags
.copy:
	ld a, [de]
	inc de
	ld [hl+], a
	dec c
	jr nz, .copy
	ret

; Copy the playback state back from HL. C must be 82.
RestoreMusicPlayback:
	ld a, $52
	cp a, c
	ret nz
	ld de, wMusicFlags
.copy:
	ld a, [hl+]
	ld [de], a
	inc de
	dec c
	jr nz, .copy
	ret

; Advance the music by one frame: release held notes, read due pattern events, then follow the order lists.
; An order record is: wait (2 bytes, high first), pattern. $fe is followed by a jump offset and a wait, $ff ends the lane.
UpdateSequencer:
	ld a, [wMusicFlags]
	bit 7, a
	ret z
	ld a, [wTrackTempo]
	ld c, a
	ld a, [wTrackTempo + 1]
	ld b, a
	call UpdateNoteGates
	call UpdatePatterns
	ld hl, wLaneOrderTimers
	xor a, a
.nextLane:
	ld [wSoundTemp], a
	ld de, LaneBits
	add a, e
	ld e, a
	ld a, d
	adc a, $00
	ld d, a
	ld a, [de]
	ld e, a
	ld a, [wMusicFlags]
	and a, e
	jr z, .inactive
	ld a, [hl]
	sub a, c
	ld [hl+], a
	ld d, a
	ld a, [hl]
	sbc a, b
	ld [hl+], a
	ld e, a
	ld a, [hl]
	sbc a, $00
	ld [hl+], a
	bit 7, a
	jr nz, .record
	or a, d
	or a, e
	jr nz, .nextLane2
.record:
	push hl
	push bc
	ld hl, wLanePatterns
	ld a, [wSoundTemp]
	ld c, a
	ld b, $00
	add hl, bc
	ld a, [hl]
	cp a, $fe
	jr z, .jump
	cp a, $ff
	jr z, .stop
	ld c, a
	ld a, [wSoundTemp]
	call StartPattern
	ld a, [wSoundTemp]
	call AdvanceLaneOrder
	jr .checkAgain
.jump:
	ld a, [wSoundTemp]
	call JumpLaneOrder
.checkAgain:
	pop bc
	pop hl
	ld d, h
	ld e, l
	dec de
	ld a, [de]
	bit 7, a
	jr nz, .record
	and a, a
	jr nz, .nextLane2
	dec de
	ld a, [de]
	and a, a
	jr nz, .nextLane2
	dec de
	ld a, [de]
	and a, a
	jr nz, .nextLane2
	jr .record
.stop:
	ld a, [wSoundTemp]
	ld c, a
	ld b, $00
	ld hl, LaneBits
	add hl, bc
	ld a, [hl]
	cpl
	ld b, a
	ld a, [wMusicFlags]
	and a, b
	ld [wMusicFlags], a
	jr .stopped
.stopped:
	pop bc
	pop hl
	jr .nextLane2
.inactive:
	ld de, $0003
	add hl, de
.nextLane2:
	ld a, [wSoundTemp]
	inc a
	cp a, $04
	jp nz, .nextLane
	ret

; Per lane: its pattern bit in wLaneActive, which is also its order list bit in wMusicFlags.
LaneBits:
	db $01, $02, $04, $08

; Per lane: its held note bit in wLaneActive.
NoteGateBits:
	db $10, $20, $40, $80

; Count down held notes by BC ticks and release the channel of each that ends, unless an effect took it.
UpdateNoteGates:
	xor a, a
.nextLane:
	ld [wSoundTemp], a
	ld e, a
	ld d, $00
	ld hl, NoteGateBits
	add hl, de
	ld a, [wLaneActive]
	and a, [hl]
	jr z, .next
	push bc
	ld a, e
	sla e
	add a, e
	ld e, a
	ld hl, wNoteGateTimers
	add hl, de
	ld a, [hl]
	sub a, c
	ld [hl+], a
	ld d, a
	ld a, [hl]
	sbc a, b
	ld [hl+], a
	ld e, a
	ld a, [hl]
	sbc a, $00
	ld [hl+], a
	bit 7, a
	jr nz, .release
	or a, d
	or a, e
	jr nz, .popNext
.release:
	ld a, [wSoundTemp]
	ld e, a
	ld d, $00
	ld hl, NoteGateBits
	add hl, de
	ld a, [hl]
	cpl
	ld c, a
	ld a, [wLaneActive]
	and a, c
	ld [wLaneActive], a
	ld a, [wLaneChannels]
	bit 1, e
	jr z, .lane2
	swap a
.lane2:
	bit 0, e
	jr z, .lane1
	srl a
	srl a
.lane1:
	and a, $03
	ld c, a
	ld b, $00
	ld hl, wChannelFlags
	add hl, bc
	bit 1, [hl]
	jr nz, .popNext
	ld a, c
	ld [wScriptChannel], a
	call ReleaseChannel
.popNext:
	pop bc
.next:
	ld a, [wSoundTemp]
	inc a
	cp a, $04
	jr nz, .nextLane
	ret

; Count down each lane's event timer by BC ticks and play the events that are due.
UpdatePatterns:
	xor a, a
.nextLane:
	ld [wSoundTemp], a
	ld e, a
	ld d, $00
	ld hl, LaneBits
	add hl, de
	ld a, [wLaneActive]
	and a, [hl]
	jr z, .next
	push bc
	ld a, e
	sla e
	add a, e
	ld e, a
	ld hl, wLaneEventTimers
	add hl, de
	ld a, [hl]
	sub a, c
	ld [hl+], a
	ld d, a
	ld a, [hl]
	sbc a, b
	ld [hl+], a
	ld e, a
	ld a, [hl]
	sbc a, $00
	ld [hl+], a
	bit 7, a
	jr nz, .event
	or a, d
	or a, e
	jr nz, .popNext
.event:
	ld a, [wSoundTemp]
	call UpdateLane
	jr nz, .popNext
	ld a, [wSoundTemp]
	call AddEventDelay
	jr .event
.popNext:
	pop bc
.next:
	ld a, [wSoundTemp]
	inc a
	cp a, $04
	jr nz, .nextLane
	ret

; Start pattern C on lane A and play its events that have no delay.
StartPattern:
	ld [wSoundTemp + 2], a
	ld hl, LaneBits
	ld e, a
	ld d, $00
	add hl, de
	ld a, [wLaneActive]
	or a, [hl]
	ld [wLaneActive], a
	ld a, e
	sla e
	add a, e
	ld e, a
	ld hl, wLaneEventTimers
	add hl, de
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ld [hl], a
	ld a, [wSoundTemp + 2]
	call SetLanePattern
.event:
	ld a, [wSoundTemp + 2]
	call AddEventDelay
	ld a, [wSoundTemp + 2]
	call UpdateLane
	jr z, .event
	ret

; If lane A's next event is due, play it. Returns Z if it did, so that the caller reads the next delay,
; and NZ if none is due or the pattern has ended.
UpdateLane:
	ld c, a
	ld e, a
	sla e
	add a, e
	ld e, a
	ld d, $00
	ld hl, wLaneEventTimers + 2
	add hl, de
	ld a, [hl-]
	bit 7, a
	jr nz, .due
	ld b, a
	ld a, [hl-]
	or a, b
	ld b, a
	ld a, [hl]
	or a, b
	ret nz
.due:
	ld b, $00
	push bc
	ld a, c
	call ReadPatternEvent
	bit 7, d
	jr z, .note
	bit 7, a
	jr nz, .noNote
	pop bc
	ld hl, LaneBits
	add hl, bc
	ld a, [hl]
	cpl
	ld e, a
	ld a, [wLaneActive]
	and a, e
	ld [wLaneActive], a
	rlca
	ret
.noNote:
	and a, $7f
	cp a, $02
	jr nc, .instrumentOnly
	ld hl, wMusicFlags
	res 6, [hl]
.instrumentOnly:
	call MapTrackInstrument
	ld hl, wLaneInstruments
	pop bc
	add hl, bc
	ld [hl], a
	xor a, a
	ret
.note:
	bit 7, a
	jr z, .start
	and a, $7f
	cp a, $02
	jr nc, .noteInstrument
	ld hl, wMusicFlags
	res 6, [hl]
.noteInstrument:
	call MapTrackInstrument
	pop hl
	push hl
	push bc
	ld bc, wLaneInstruments
	add hl, bc
	ld [hl], a
	pop bc
.start:
	pop hl
	push bc
	ld c, l
	ld b, h
	ld a, e
	ld [wSoundTemp + 4], a
	ld hl, wCurrentNotes
	add hl, bc
	ld a, [hl]
	ld [hl], d
	ld hl, wPreviousNotes
	add hl, bc
	ld [hl], a
	ld hl, wNoteGateTimers
	pop de
	push bc
	ld a, c
	sla c
	add a, c
	ld c, a
	add hl, bc
	xor a, a
	ld [hl+], a
	ld a, e
	ld [hl+], a
	ld [hl], d
	pop bc
	ld hl, NoteGateBits
	add hl, bc
	ld a, [wLaneActive]
	or a, [hl]
	ld [wLaneActive], a
	ld a, [wMasterVolumes]
	and a, $0f
	ld e, a
	ld a, [wSoundTemp + 4]
	call ScaleVolume
	ld e, a
	ld hl, wCurrentNotes
	add hl, bc
	ld d, [hl]
	ld hl, wLaneInstruments
	add hl, bc
	ld a, c
	ld [wSoundTemp + 4], a
	ld a, [hl]
	call PlayNote
	ld a, [wSoundTemp + 4]
	ld e, a
	ld d, $00
	ld hl, LaneChannelMasks
	add hl, de
	ld a, [wLaneChannels]
	and a, [hl]
	bit 1, e
	jr z, .shiftLow
	swap c
.shiftLow:
	bit 0, e
	jr z, .merge
	sla c
	sla c
.merge:
	or a, c
	ld [wLaneChannels], a
	xor a, a
	ret

; Per lane: the bits of wLaneChannels that belong to the other lanes.
LaneChannelMasks:
	db $fc, $f3, $cf, $3f
