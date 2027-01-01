; Start of the audio data. All offsets in this header count from here. This word is the offset of the envelope table,
; which has no entries: it equals the next one.
AudioHeader:
	dw EffectDirectory - AudioHeader

; Offset of EffectDirectory from AudioHeader.
EffectDirectoryOffset:
	dw EffectDirectory - AudioHeader

; Number of sound effects.
EffectCount:
	db (TrackDirectory - EffectDirectory) / 4

; Offset of the wave sample records. The table is empty: it shares the address of TrackDirectory.
WaveSampleTableOffset:
	dw TrackDirectory - AudioHeader

; Size of the note to sample table, 0 here. guess: one byte and one unused byte.
NoteSampleCount:
	db 0, 0

; Offset of the note to sample table, absent here.
NoteSampleTableOffset:
	dw 0

; Note from which ScriptPlaySampleForNote uses the note itself, 0 here.
NoteSampleSplit:
	db 0

; Offset of TrackDirectory from AudioHeader.
TrackDirectoryOffset:
	dw TrackDirectory - AudioHeader

; Number of music tracks.
TrackCount:
	db (TrackDirectory.end - TrackDirectory) / 3

; Per instrument, the offset of its script from here.
InstrumentDirectory:
	dw InstrumentScripts.s00 - InstrumentDirectory ; 0
	dw InstrumentScripts.s01 - InstrumentDirectory ; 1
	dw InstrumentScripts.s02 - InstrumentDirectory ; 2
	dw InstrumentScripts.s03 - InstrumentDirectory ; 3
	dw InstrumentScripts.s04 - InstrumentDirectory ; 4
	dw InstrumentScripts.s05 - InstrumentDirectory ; 5
	dw InstrumentScripts.s06 - InstrumentDirectory ; 6
	dw InstrumentScripts.s07 - InstrumentDirectory ; 7
	dw InstrumentScripts.s08 - InstrumentDirectory ; 8
	dw InstrumentScripts.s09 - InstrumentDirectory ; 9
	dw InstrumentScripts.s10 - InstrumentDirectory ; 10
	dw InstrumentScripts.s11 - InstrumentDirectory ; 11
	dw InstrumentScripts.s12 - InstrumentDirectory ; 12
	dw InstrumentScripts.s13 - InstrumentDirectory ; 13
	dw InstrumentScripts.s14 - InstrumentDirectory ; 14
	dw InstrumentScripts.s15 - InstrumentDirectory ; 15
	dw InstrumentScripts.s16 - InstrumentDirectory ; 16
	dw InstrumentScripts.s17 - InstrumentDirectory ; 17
	dw InstrumentScripts.s18 - InstrumentDirectory ; 18
	dw InstrumentScripts.s19 - InstrumentDirectory ; 19
	dw InstrumentScripts.s20 - InstrumentDirectory ; 20
	dw InstrumentScripts.s21 - InstrumentDirectory ; 21
	dw InstrumentScripts.s22 - InstrumentDirectory ; 22
	dw InstrumentScripts.s23 - InstrumentDirectory ; 23
	dw InstrumentScripts.s24 - InstrumentDirectory ; 24
	dw InstrumentScripts.s25 - InstrumentDirectory ; 25
	dw InstrumentScripts.s26 - InstrumentDirectory ; 26
	dw InstrumentScripts.s27 - InstrumentDirectory ; 27
	dw InstrumentScripts.s28 - InstrumentDirectory ; 28
	dw InstrumentScripts.s29 - InstrumentDirectory ; 29
	dw InstrumentScripts.s30 - InstrumentDirectory ; 30
	dw InstrumentScripts.s31 - InstrumentDirectory ; 31
	dw InstrumentScripts.s32 - InstrumentDirectory ; 32
	dw InstrumentScripts.s33 - InstrumentDirectory ; 33
	dw InstrumentScripts.s34 - InstrumentDirectory ; 34
	dw InstrumentScripts.s35 - InstrumentDirectory ; 35
	dw InstrumentScripts.s36 - InstrumentDirectory ; 36
	dw InstrumentScripts.s37 - InstrumentDirectory ; 37
	dw InstrumentScripts.s38 - InstrumentDirectory ; 38
	dw InstrumentScripts.s39 - InstrumentDirectory ; 39
	dw InstrumentScripts.s40 - InstrumentDirectory ; 40
	dw InstrumentScripts.s41 - InstrumentDirectory ; 41
	dw InstrumentScripts.s42 - InstrumentDirectory ; 42
	dw InstrumentScripts.s43 - InstrumentDirectory ; 43
	dw InstrumentScripts.s44 - InstrumentDirectory ; 44
	dw InstrumentScripts.s45 - InstrumentDirectory ; 45
	dw InstrumentScripts.s46 - InstrumentDirectory ; 46
	dw InstrumentScripts.s47 - InstrumentDirectory ; 47
	dw InstrumentScripts.s48 - InstrumentDirectory ; 48
	dw InstrumentScripts.s49 - InstrumentDirectory ; 49
	dw InstrumentScripts.s50 - InstrumentDirectory ; 50
	dw InstrumentScripts.s51 - InstrumentDirectory ; 51
	dw InstrumentScripts.s52 - InstrumentDirectory ; 52
	dw InstrumentScripts.s53 - InstrumentDirectory ; 53
	dw InstrumentScripts.s54 - InstrumentDirectory ; 54
	dw InstrumentScripts.s55 - InstrumentDirectory ; 55
	dw InstrumentScripts.s56 - InstrumentDirectory ; 56
	dw InstrumentScripts.s57 - InstrumentDirectory ; 57
	dw InstrumentScripts.s58 - InstrumentDirectory ; 58
	dw InstrumentScripts.s59 - InstrumentDirectory ; 59
	dw InstrumentScripts.s60 - InstrumentDirectory ; 60
	dw InstrumentScripts.s61 - InstrumentDirectory ; 61
	dw InstrumentScripts.s62 - InstrumentDirectory ; 62
	dw InstrumentScripts.s63 - InstrumentDirectory ; 63
	dw InstrumentScripts.s64 - InstrumentDirectory ; 64
	dw InstrumentScripts.s65 - InstrumentDirectory ; 65
	dw InstrumentScripts.s66 - InstrumentDirectory ; 66
	dw InstrumentScripts.s67 - InstrumentDirectory ; 67
	dw InstrumentScripts.s68 - InstrumentDirectory ; 68
	dw InstrumentScripts.s69 - InstrumentDirectory ; 69
	dw InstrumentScripts.s70 - InstrumentDirectory ; 70
	dw InstrumentScripts.s71 - InstrumentDirectory ; 71
	dw InstrumentScripts.s72 - InstrumentDirectory ; 72
	dw InstrumentScripts.s73 - InstrumentDirectory ; 73
	dw InstrumentScripts.s74 - InstrumentDirectory ; 74
	dw InstrumentScripts.s75 - InstrumentDirectory ; 75
	dw InstrumentScripts.s76 - InstrumentDirectory ; 76
	dw InstrumentScripts.s77 - InstrumentDirectory ; 77
	dw InstrumentScripts.s78 - InstrumentDirectory ; 78
	dw InstrumentScripts.s79 - InstrumentDirectory ; 79
	dw InstrumentScripts.s80 - InstrumentDirectory ; 80
	dw InstrumentScripts.s81 - InstrumentDirectory ; 81
	dw InstrumentScripts.s82 - InstrumentDirectory ; 82
	dw InstrumentScripts.s83 - InstrumentDirectory ; 83
	dw InstrumentScripts.s84 - InstrumentDirectory ; 84
	dw InstrumentScripts.s85 - InstrumentDirectory ; 85
	dw InstrumentScripts.s86 - InstrumentDirectory ; 86
	dw InstrumentScripts.s87 - InstrumentDirectory ; 87
	dw InstrumentScripts.s88 - InstrumentDirectory ; 88
	dw InstrumentScripts.s89 - InstrumentDirectory ; 89
	dw InstrumentScripts.s90 - InstrumentDirectory ; 90
	dw InstrumentScripts.s91 - InstrumentDirectory ; 91

; Byte code run by RunScript, one label per script. The macros are in src/music/scripts.inc.
InstrumentScripts:
	from_rom 3d:5b40
.s00:
	inst_channel ?
	inst_note_on ?
	inst_vibrato ?, ?
	inst_wait ?, UNTIL_RELEASE
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s01:
	inst_channel ?
	inst_note_on ?
	inst_vibrato ?, ?
	inst_wait ?, UNTIL_RELEASE
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s02:
	inst_jump_if_note DRUM_BURST + 1, .s02
	inst_jump_if_note DRUM_BURST, .drumBurst
	inst_jump_if_note DRUM_TAP, .drumTap
	inst_jump_if_note DRUM_FADE, .drumFade
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_wait ?
	inst_noise ?
	inst_wait ?, UNTIL_RELEASE
	inst_volume ?
	inst_noise ?
	inst_wait ?, UNTIL_RELEASE
	inst_note_off
	inst_end ALTERNATE
.drumFade:
	inst_noise ?
	inst_note_on ?
	inst_fade_out ?
	inst_wait ?
	inst_note_off
	inst_end ALTERNATE
.drumTap:
	inst_noise ?
	inst_note_on ?
	inst_wait ?
	inst_noise ?
	inst_fade_out ?
	inst_wait ?
	inst_note_off
	inst_end ALTERNATE
.drumBurst:
	inst_noise ?
	inst_note_on ?
	inst_wait ?
	inst_note_off
	inst_end ALTERNATE
	inst_end
.s03:
	inst_channel ?
	inst_note_on ?
	inst_vibrato ?, ?
	inst_wait ?, UNTIL_RELEASE
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s04:
	inst_channel ?
	inst_vibrato ?, ?
	inst_note_on ?
	inst_wait ?, UNTIL_RELEASE
	inst_note_off
	inst_end
.s05:
	inst_channel ?
	inst_note_on ?
	inst_vibrato ?, ?
	inst_wait ?, UNTIL_RELEASE
	inst_note_off
	inst_end
.s06:
	inst_channel ?
	inst_note_on ?
	inst_wait ?
	inst_vibrato ?, ?
	inst_wait ?, UNTIL_RELEASE
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s07:
	inst_channel ?
	inst_note_on ?
	inst_wait ?
	inst_vibrato ?, ?
	inst_wait ?, UNTIL_RELEASE
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s08:
	inst_channel ?
	inst_note_on ?
	inst_wait ?
	inst_vibrato ?, ?
	inst_wait ?, UNTIL_RELEASE
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s09:
	inst_channel ?
	inst_note_on ?
	inst_fade_in ?
	inst_wait ?
	inst_add_pitch ?, ?, ?
	inst_wait ?
	inst_vibrato ?, ?
	inst_wait ?, UNTIL_RELEASE
	inst_envelope ?
	inst_end
.s10:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_wait ?
	inst_volume ?
	inst_vibrato ?, ?
	inst_wait ?, UNTIL_RELEASE
	inst_fade_out ?
	inst_wait ?
	inst_note_off
	inst_end
.s11:
	inst_channel ?
	inst_note_on ?
	inst_add_pitch ?, ?, ?
	inst_wait ?
	inst_vibrato ?, ?
	inst_fade_out ?
	inst_wait ?, UNTIL_RELEASE
	inst_envelope ?
	inst_end
.s12:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_pitch ?, ?
	inst_wait ?
	inst_volume ?
	inst_add_pitch ?, ?, ?
	inst_wait ?
	inst_volume ?
	inst_add_pitch ?, ?, ?
	inst_wait ?
	inst_volume ?
	inst_add_pitch ?, ?, ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_note_off
	inst_end
.s13:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s14:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_volume ?
	inst_fade_out ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s15:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s16:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s17:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_noise ?
	inst_wait ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s18:
	inst_channel ?
	inst_volume ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_wait ?
	inst_volume ?
	inst_add_pitch ?, ?, ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s19:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_noise ?
	inst_wait ?
	inst_volume ?
	inst_note_on ?
	inst_noise ?
	inst_wait ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s20:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_noise ?
	inst_wait ?
	inst_volume ?
	inst_note_on ?
	inst_noise ?
	inst_wait ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s21:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_wait ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s22:
	inst_channel ?
	inst_pitch ?, ?
	inst_volume ?
	inst_note_on ?
	inst_vibrato ?, ?
	inst_wait ?
	inst_volume ?
	inst_envelope ?
	inst_end
.s23:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_volume ?
	inst_pulse_sweep ?, ?, ?
	inst_wait ?
	inst_pitch ?, ?
	inst_change_pulse_sweep ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s24:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s25:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s26:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_volume ?
	inst_envelope ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s27:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s28:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_volume ?
	inst_envelope ?
	inst_random_pitch ?, ?, ?, ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s29:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_volume ?
	inst_envelope ?
	inst_random_pitch ?, ?, ?, ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s30:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_volume ?
	inst_envelope ?
	inst_random_pitch ?, ?, ?, ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s31:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_fade_in ?
	inst_pitch ?, ?
	inst_wait ?
	inst_volume ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_wait_random ?
	inst_volume_now ?
	inst_pitch ?, ?
	inst_wait_random ?
	inst_note_off
	inst_end
.s32:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_random_pitch ?, ?, ?, ?
	inst_wait ?
	inst_volume ?
	inst_note_on ?
	inst_random_pitch ?, ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s33:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_random_pitch ?, ?, ?, ?
	inst_wait ?
	inst_volume ?
	inst_note_on ?
	inst_random_pitch ?, ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s34:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_fade_in ?
	inst_random_pitch ?, ?, ?, ?
	inst_wait_random ?
	inst_note_off
	inst_end
.s35:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s36:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_envelope ?
	inst_random_pitch ?, ?, ?, ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s37:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_envelope ?
	inst_random_pitch ?, ?, ?, ?
	inst_sawtooth ?, ?, ?
	inst_wait_random ?
	inst_note_off
	inst_end
.s38:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_fade_in ?
	inst_wait ?
	inst_volume_now ?
	inst_noise ?
	inst_note_on ?
	inst_wait ?, UNTIL_RELEASE
	inst_note_off
	inst_end
.s39:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_fade_out ?
	inst_wait ?
	inst_note_off
	inst_end
.s40:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s41:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?, UNTIL_RELEASE
	inst_note_off
	inst_end
.s42:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_fade_in ?
	inst_noise ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_wait ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s43:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_fade_in ?
	inst_noise ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s44:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?, UNTIL_RELEASE
	inst_note_off
	inst_end
.s45:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?, UNTIL_RELEASE
	inst_note_off
	inst_end
.s46:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?, UNTIL_RELEASE
	inst_note_off
	inst_end
.s47:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_noise ?
	inst_wait_random ?
	inst_note_off
	inst_end
.s48:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_noise ?
	inst_wait ?
	inst_note_off
	inst_end
.s49:
	inst_channel ?
.repeat:
	inst_volume ?
	inst_note_on ?
	inst_noise ?
	inst_wait_random ?
	inst_volume ?
	inst_noise ?
	inst_wait_random ?
	inst_loop ?, .repeat
	inst_note_off
	inst_end
.s50:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s51:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s52:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s53:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s54:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_noise ?
	inst_envelope ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s55:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_wait ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_volume ?
	inst_pitch ?, ?
	inst_wait ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s56:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_envelope ?
	inst_random_pitch ?, ?, ?, ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s57:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s58:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?, UNTIL_RELEASE
	inst_note_off
	inst_end
.s59:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_volume ?
	inst_envelope ?
	inst_vibrato ?, ?
	inst_wait ?, UNTIL_RELEASE
	inst_note_off
	inst_end
.s60:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s61:
	inst_channel ?
	inst_noise ?
	inst_volume ?
	inst_envelope ?
	inst_note_on ?
	inst_wait ?
	inst_envelope ?
	inst_volume ?
	inst_noise ?
	inst_fade_in ?
	inst_wait ?
	inst_envelope ?
	inst_note_off
	inst_end
.s62:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s63:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s64:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_fade_in ?
	inst_pulse_width ?
	inst_pitch ?, ?
	inst_wait ?
	inst_envelope ?
	inst_note_off
	inst_end
.s65:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_pulse_width ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s66:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_pulse_width ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s67:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s68:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s69:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s70:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s71:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s72:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s73:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_pulse_width ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_pulse_width ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_pulse_width ?
	inst_volume ?
	inst_fade_in ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s74:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_pulse_width ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s75:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_pitch ?, ?
	inst_envelope ?
	inst_wait ?
	inst_volume ?
	inst_pitch ?, ?
	inst_envelope ?
	inst_wait ?
	inst_volume ?
	inst_pitch ?, ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s76:
	inst_channel ?
	inst_note_on ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_pitch ?, ?
	inst_wait ?
	inst_volume ?
	inst_pitch ?, ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s77:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_pitch ?, ?
	inst_wait ?
	inst_volume ?
	inst_pitch ?, ?
	inst_wait ?
	inst_volume ?
	inst_pitch ?, ?
	inst_wait ?
	inst_volume ?
	inst_pitch ?, ?
	inst_wait ?
	inst_volume ?
	inst_pitch ?, ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s78:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_pitch ?, ?
	inst_wait ?
	inst_volume ?
	inst_pitch ?, ?
	inst_wait ?
	inst_volume ?
	inst_pitch ?, ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s79:
	inst_channel ?
	inst_pitch ?, ?
	inst_volume ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_volume ?
	inst_pitch ?, ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s80:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s81:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_wait ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s82:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_note_on ?
	inst_wait ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s83:
	inst_channel ?
	inst_note_on ?
	inst_volume ?
	inst_noise ?
	inst_wait ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s84:
	inst_channel ?
	inst_volume ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_wait ?
	inst_volume ?
	inst_add_pitch ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s85:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s86:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_envelope ?
	inst_wait ?
	inst_volume ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end
.s87:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s88:
	inst_channel ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_pulse_sweep ?, ?, ?
	inst_volume ?
	inst_fade_in ?
	inst_wait ?
	inst_note_off
	inst_end
.s89:
	inst_channel ?
	inst_volume ?
	inst_noise ?
	inst_fade_in ?
	inst_note_on ?
	inst_wait ?
	inst_note_off
	inst_end
.s90:
	inst_channel ?
	inst_volume ?
	inst_pitch ?, ?
	inst_fade_in ?
	inst_note_on ?
	inst_pulse_sweep ?, ?, ?
	inst_wait ?
	inst_note_off
	inst_end
.s91:
	inst_channel ?
	inst_volume ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_sawtooth ?, ?, ?
	inst_wait ?
	inst_envelope ?
	inst_wait ?
	inst_volume ?
	inst_note_on ?
	inst_pitch ?, ?
	inst_envelope ?
	inst_wait ?
	inst_note_off
	inst_end

; Per sound effect: instrument, priority, note, default volume.
EffectDirectory:
	from_rom 3d:65a9
	db ?*4 ; 0
	db ?*4 ; 1
	db ?*4 ; 2
	db ?*4 ; 3
	db ?*4 ; 4
	db ?*4 ; 5
	db ?*4 ; 6
	db ?*4 ; 7
	db ?*4 ; 8
	db ?*4 ; 9
	db ?*4 ; 10
	db ?*4 ; 11
	db ?*4 ; 12
	db ?*4 ; 13
	db ?*4 ; 14
	db ?*4 ; 15
	db ?*4 ; 16
	db ?*4 ; 17
	db ?*4 ; 18
	db ?*4 ; 19
	db ?*4 ; 20
	db ?*4 ; 21
	db ?*4 ; 22
	db ?*4 ; 23
	db ?*4 ; 24
	db ?*4 ; 25
	db ?*4 ; 26
	db ?*4 ; 27
	db ?*4 ; 28
	db ?*4 ; 29
	db ?*4 ; 30
	db ?*4 ; 31
	db ?*4 ; 32
	db ?*4 ; 33
	db ?*4 ; 34
	db ?*4 ; 35
	db ?*4 ; 36
	db ?*4 ; 37
	db ?*4 ; 38
	db ?*4 ; 39
	db ?*4 ; 40
	db ?*4 ; 41
	db ?*4 ; 42
	db ?*4 ; 43
	db ?*4 ; 44
	db ?*4 ; 45
	db ?*4 ; 46
	db ?*4 ; 47
	db ?*4 ; 48
	db ?*4 ; 49
	db ?*4 ; 50
	db ?*4 ; 51
	db ?*4 ; 52
	db ?*4 ; 53
	db ?*4 ; 54
	db ?*4 ; 55
	db ?*4 ; 56
	db ?*4 ; 57
	db ?*4 ; 58
	db ?*4 ; 59
	db ?*4 ; 60
	db ?*4 ; 61
	db ?*4 ; 62
	db ?*4 ; 63
	db ?*4 ; 64
	db ?*4 ; 65
	db ?*4 ; 66
	db ?*4 ; 67
	db ?*4 ; 68
	db ?*4 ; 69
	db ?*4 ; 70
	db ?*4 ; 71
	db ?*4 ; 72
	db ?*4 ; 73
	db ?*4 ; 74
	db ?*4 ; 75
	db ?*4 ; 76
	db ?*4 ; 77
	db ?*4 ; 78
	db ?*4 ; 79

; Per track: bank offset from the audio bank, address in that bank. The row is the track number for PlayMusic.
TrackDirectory:
	db BANK(MusicCredits) - BANK(AudioHeader)
	dw MusicCredits
	db BANK(MusicLevelComplete) - BANK(AudioHeader)
	dw MusicLevelComplete
	db BANK(MusicLockedView) - BANK(AudioHeader)
	dw MusicLockedView
	db BANK(MusicDuelingBoss) - BANK(AudioHeader)
	dw MusicDuelingBoss
	db BANK(MusicLevel9) - BANK(AudioHeader)
	dw MusicLevel9
	db BANK(MusicLevel8) - BANK(AudioHeader)
	dw MusicLevel8
	db BANK(MusicLevel7) - BANK(AudioHeader)
	dw MusicLevel7
	db BANK(MusicLevel6) - BANK(AudioHeader)
	dw MusicLevel6
	db BANK(MusicLevel3) - BANK(AudioHeader)
	dw MusicLevel3
	db BANK(MusicLevel4) - BANK(AudioHeader)
	dw MusicLevel4
	db BANK(MusicLevel5) - BANK(AudioHeader)
	dw MusicLevel5
	db BANK(MusicLevel2) - BANK(AudioHeader)
	dw MusicLevel2
	db BANK(MusicLevel1) - BANK(AudioHeader)
	dw MusicLevel1
	db BANK(MusicGameOver) - BANK(AudioHeader)
	dw MusicGameOver
	db BANK(MusicLevelIntro) - BANK(AudioHeader)
	dw MusicLevelIntro
	db BANK(MusicIntro) - BANK(AudioHeader)
	dw MusicIntro

; Not sound: the Spanish and German texts, languages 1 and 3 of LanguageTextBanks.
.end:
