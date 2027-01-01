; The format of the music, read by the sequencer in bank 3d and by the routines from ReadTrackTempo on in bank 0.
;
; A track is: the instrument of each of its four lanes, a 128-byte instrument map, then its header. Words are big-endian
; and offsets count from the header. Lanes 0 and 1 are melodies on the pulse channels, lane 3 plays drums on the noise
; channel. Lane 2 belongs to the wave channel and no track uses it. The lane number is only the default: an instrument
; script that begins with opcode $0e picks the channel itself. Instrument 6 (level 6) takes the pulse channels in turn.
; Each lane has an order list: which pattern starts when. A pattern is a list of events for one lane.
;
; Time is counted in ticks. The tempo is in beats per minute and a beat has 24 ticks: 12 is an eighth, 6 a sixteenth.
; In the ROM an event or order record begins with the delay since the one before it. The macros take the time until the
; next one instead and keep it in MUSIC_DELAY, so a line says everything about its note.
;
; What the sequencer knows but no track uses: an event can change the instrument. A note with bit 7 set is followed by an
; instrument number. At level 0 there is no note, and the low seven bits are the instrument. The instrument map turns
; these numbers into the driver's. The four instruments at the start of a track are the driver's own numbers.
IF !DEF(MUSIC_MACROS_INC)
DEF MUSIC_MACROS_INC EQU 1

; Pitches C_2 to B_8, with # for sharps: C_4 is middle C. The number is the MIDI note number.
FOR OCTAVE, 2, 9
	DEF C_{d:OCTAVE} EQU OCTAVE * 12 + 12
	DEF C#{d:OCTAVE} EQU OCTAVE * 12 + 13
	DEF D_{d:OCTAVE} EQU OCTAVE * 12 + 14
	DEF D#{d:OCTAVE} EQU OCTAVE * 12 + 15
	DEF E_{d:OCTAVE} EQU OCTAVE * 12 + 16
	DEF F_{d:OCTAVE} EQU OCTAVE * 12 + 17
	DEF F#{d:OCTAVE} EQU OCTAVE * 12 + 18
	DEF G_{d:OCTAVE} EQU OCTAVE * 12 + 19
	DEF G#{d:OCTAVE} EQU OCTAVE * 12 + 20
	DEF A_{d:OCTAVE} EQU OCTAVE * 12 + 21
	DEF A#{d:OCTAVE} EQU OCTAVE * 12 + 22
	DEF B_{d:OCTAVE} EQU OCTAVE * 12 + 23
ENDR

; Instrument 2 is the drum kit of every lane 3. Its script picks the sound by the note. Lower notes play a fourth sound
; that no track uses. Higher ones must not be used: the script would jump to its own start for ever.
; guess: the descriptions follow from the noise settings in the script, nobody has listened to them.
DEF DRUM_KIT EQU 2
DEF DRUM_FADE EQU $3d  ; bright noise that fades out
DEF DRUM_TAP EQU $3e   ; short, low noise
DEF DRUM_BURST EQU $3f ; noise of constant volume, pitched between the other two

; Ticks until the next event or order record.
DEF MUSIC_DELAY = 0

; Big-endian words.
MACRO bigdw
	REPT _NARG
		db HIGH(\1), LOW(\1)
		SHIFT
	ENDR
ENDM

; The driver instruments that the song instruments 0, 1, ... stand for. The unused rest of the 128 entries is 0.
MACRO instrument_map
	db \#
	ds 128 - _NARG, 0
ENDM

; Wait \1 ticks. Needed only before the first event or order record.
MACRO rest
	DEF MUSIC_DELAY += \1
ENDM

; Order list: start pattern \1, its index in .patterns. The next record follows \2 ticks later.
MACRO play
	bigdw MUSIC_DELAY
	db \1
	DEF MUSIC_DELAY = \2
ENDM

; End of an order list: go back to the play record at \1 and start its pattern after \3 ticks. \2 is the start of the list.
MACRO loop
	bigdw MUSIC_DELAY
	db $fe
	bigdw (\1) - (\2), \3
	DEF MUSIC_DELAY = 0
ENDM

; End of an order list: the lane stops. The four bytes in the place of the operands of a loop are not read.
MACRO lane_stop
	bigdw MUSIC_DELAY
	db $ff
	ds 4, 0
	DEF MUSIC_DELAY = 0
ENDM

; The level (0 to 15) and 12-bit delay that begin every event.
MACRO event_start
	ASSERT (\1) < 16 && MUSIC_DELAY < $1000
	db (\1) << 4 | HIGH(MUSIC_DELAY), LOW(MUSIC_DELAY)
ENDM

; Play note \1, release it after \2 ticks, at volume \3 (0 to 15). The next event follows \4 ticks after the start.
MACRO note
	ASSERT (\1) < $80 && (\2) < $8000
	event_start \3
	db \1
	IF (\2) < $80
		db \2
	ELSE
		db $80 | HIGH(\2), LOW(\2)
	ENDC
	DEF MUSIC_DELAY = \4
ENDM

; End of a pattern.
MACRO pattern_end
	event_start 15
	db $ff
	DEF MUSIC_DELAY = 0
ENDM

ENDC
