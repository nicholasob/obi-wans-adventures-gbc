; Map-tile animation scripts run by UpdateMapAnim (spawned in src/home/map_stamps.asm).
; Signed bytes are frame deltas passed to ShiftMetatileShape; $7f,<sfx> plays a sound
; if the cell is on screen; $80 restarts the script from index 0.
MapAnimScriptLoop3:
	db $01, $01, $01, $fd, $80

; Map-tile animation script: advance 3 steps, rewind 3, play sfx $27, loop.
MapAnimScriptLoop3Sfx:
	db $01, $01, $01, $fd, $7f, $27, $80

; Map-tile animation script: advance 4 steps, rewind 4, play sfx $27, loop.
MapAnimScriptLoop4Sfx:
	db $01, $01, $01, $01, $fc, $7f, $27, $80

; Map-tile animation script: advance 8, sfx $26, rewind 8, sfx $25, loop.
MapAnimScriptPingPongSfx:
	db $01, $01, $01, $01, $01, $01, $01, $01, $7f, $26
	db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $7f, $25, $80

; Map-tile animation script: advance 6 steps, rewind 6, loop.
MapAnimScriptLoop6:
	db $01, $01, $01, $01, $01, $01, $fa, $80

; Map-tile animation script: alternate +1 / -1, loop.
MapAnimScriptBlink:
	db $01, $ff, $80

; Map-tile animation script: advance 4 steps, rewind 4, loop.
MapAnimScriptLoop4:
	db $01, $01, $01, $01, $fc, $80

; Map-tile animation script: wait 7 ticks, sfx $28, advance 7, rewind 7, loop.
MapAnimScriptWaitLoopSfx:
	db $00, $00, $00, $00, $00, $00, $00, $7f, $28
	db $01, $01, $01, $01, $01, $01, $01, $f9, $80

; Update animated map-tile object DE (TYPE_MAP_ANIM). Adds speed hObjRate to hObjAnimFrac;
; on carry, advances script index hObjFrame in hObjAnimHi:hObjAnim. Command $7f
; plays the following SFX byte if on screen (IsObjOnScreen), $80 loops to 0, and
; any other nonzero byte updates the map tile via ShiftMetatileShape.
UpdateMapAnim:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY, hObjAnimPos, hObjAnim, hObjAnimHi
	load_fields hObjRate, hObjFrame, hObjAnimFrac
	ldh a, [hObjRate]
	ld b, a
	ldh a, [hObjAnimFrac]
	add a, b
	ldh [hObjAnimFrac], a
	jr nc, .writeBack
	ldh a, [hObjFrame]
	inc a
.storeStep:
	ldh [hObjFrame], a
	ld b, a
.readCmd:
	ldh a, [hObjAnim]
	add a, b
	ld l, a
	ldh a, [hObjAnimHi]
	adc a, $00
	ld h, a
	ld a, [hl+]
	cp a, $7f
	jr nz, .notSfx
	ld c, $0f
	ldh a, [hObjCellX]
	ld d, a
	and a, c
	swap a
	ldh [hObjX], a
	ld a, d
	swap a
	and a, c
	ldh [hObjXHi], a
	ldh a, [hObjCellY]
	ld d, a
	and a, c
	swap a
	ldh [hObjY], a
	ld a, d
	swap a
	and a, c
	ldh [hObjYHi], a
	call IsObjOnScreen
	jr nc, .skipSfx
	ld a, [hl]
	rst RstPlaySound
.skipSfx:
	ldh a, [hObjFrame]
	inc a
	inc a
	jr .storeStep

.notSfx:
	cp a, $80
	jr nz, .applyDelta
	xor a, a
	ldh [hObjFrame], a
	ld b, a
	jr .readCmd

.applyDelta:
	ld b, a
	or a, a
	call nz, ShiftMetatileShape
.writeBack:
	pop hl
	save_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY, hObjAnimPos, hObjAnim, hObjAnimHi
	save_fields hObjRate, hObjFrame, hObjAnimFrac
	ret
