; Byte code of the instrument scripts and sound effects, run by RunScript in bank 3d. The opcode is an index into
; ScriptOpcodes, whose handlers explain the operands in detail. Words are big-endian.
IF !DEF(MUSIC_SCRIPTS_INC)
DEF MUSIC_SCRIPTS_INC EQU 1

INCLUDE "music/macros.inc"

; Free the channel and end the script. Opcode $23 is the same, \1 = ALTERNATE selects it.
DEF ALTERNATE EQU $23
MACRO inst_end
	IF _NARG
		db \1
	ELSE
		db $00
	ENDC
ENDM

; Vibrato: pitch step \1 (8.8 semitones) for each frame, turning round every \2 frames.
MACRO inst_vibrato
	db $01, HIGH(\1), LOW(\1), \2
ENDM

; Sawtooth: pitch step \1 up to limit \2, flags \3.
MACRO inst_sawtooth
	db $03, HIGH(\1), LOW(\1), HIGH(\2), LOW(\2), \3
ENDM

; Wait \1 frames, 0 for ever. With \2 = UNTIL_RELEASE the release of the note ends the wait.
DEF UNTIL_RELEASE EQU 1
MACRO inst_wait
	IF _NARG == 2
		db $04, \2, 0, HIGH(\1), LOW(\1)
	ELSE
		db $04, 0, 0, HIGH(\1), LOW(\1)
	ENDC
ENDM

; Wait a random time bounded by \1 frames.
MACRO inst_wait_random
	db $04, 0, 1, HIGH(\1), LOW(\1)
ENDM

; Go back to label \2 until this has happened \1 times, 0 for ever. @ is the address of each byte, the offset counts from the next opcode.
MACRO inst_loop
	db $05, \1, HIGH(\2 - @ - 2), LOW(\2 - @ - 1)
ENDM

; Set the pitch to note \1 and fraction \2.
MACRO inst_pitch
	db $07, \1, \2
ENDM

; Add note \2 and fraction \3. Mode \1 = 0 replaces the pitch offset, else the pitch itself moves.
MACRO inst_add_pitch
	db $08, \1, \2, \3
ENDM

; Volume 0 to 15. The second form takes effect at once.
MACRO inst_volume
	db $09, \1
ENDM
MACRO inst_volume_now
	db $28, \1
ENDM

; Random pitch. \1 is the kind, see ScriptRandomPitch.
MACRO inst_random_pitch
	db $0b, \#
ENDM

; Start the note with duty \1 or wave sample \1, $ff takes the duty from the volume.
MACRO inst_note_on
	db $0c, \1
ENDM
MACRO inst_note_off
	db $0d
ENDM

; The channel this instrument wants, read by StartInstrument.
MACRO inst_channel
	db $0e, \1
ENDM

; Value of the noise register rAUD4POLY.
MACRO inst_noise
	db $10, \1
ENDM

; Fade with rate \1.
MACRO inst_fade_out
	db $11, HIGH(\1), LOW(\1)
ENDM
MACRO inst_fade_in
	db $27, HIGH(\1), LOW(\1)
ENDM

; Envelope bits of the volume register of the channel.
MACRO inst_envelope
	db $13, \1
ENDM

; Jump to \2 if the note is \1 or higher.
MACRO inst_jump_if_note
	db $15, \1, HIGH(\2 - InstrumentDirectory), LOW(\2 - InstrumentDirectory)
ENDM

; Play a pulse wave on channel 3 whose width moves between \1 and \2 in steps of \3 (8.8). The second form changes a running one.
MACRO inst_pulse_sweep
	db $1d, \1, \2, HIGH(\3), LOW(\3)
ENDM
MACRO inst_change_pulse_sweep
	db $1e, \1, \2, HIGH(\3), LOW(\3)
ENDM

; Play a pulse wave of fixed width \1 on channel 3.
MACRO inst_pulse_width
	db $24, \1
ENDM
ENDC
