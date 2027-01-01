; Restart vectors, interrupt vectors, the unpacker that shares their space, and the cartridge header.

; Not a restart target here: the reset vector at $0000 only matters if something jumps to address 0.
RestartGame:
	jp EntryPoint
	ds $10 - @, 0

; rst $10: wait for the HDMA transfer in progress to end.
WaitHdma:
	ldh a, [rVDMA_LEN]
	rla
	jr nc, WaitHdma
	ret
	ds $20 - @, 0

; rst $20: start music track A.
RstPlayMusic:
	jp PlayMusic
	ds $28 - @, 0

; rst $28: play sound effect A at volume B (0 to 15).
RstPlaySoundAtVolume:
	jp PlaySound.atVolume
	ds $30 - @, 0

; rst $30: call the routine at HL.
CallHl:
	jp hl
	ds $38 - @, 0

; rst $38: play sound effect A.
RstPlaySound:
	jp PlaySound
	ds $40 - @, 0

; Interrupt vectors. The LCD status handler is code that the current screen writes to wStatHandler.
VBlankVector:
	jr VBlankInterrupt
	ds $48 - @, 0

; LCD status interrupt.
StatVector:
	jp wStatHandler
	ds $50 - @, 0

; Timer interrupt, unused.
TimerVector:
	reti
	ds $58 - @, 0

; Serial interrupt, unused.
SerialVector:
	reti
	ds $60 - @, 0

; Joypad interrupt, unused.
JoypadVector:
	reti

; Count the frame and run the calls installed in wVBlankCalls.
VBlankInterrupt:
	push af
	ld a, $ff
	ldh [hFrameDone], a
	ldh a, [hVBlankCount]
	inc a
	ldh [hVBlankCount], a
	call wVBlankCalls
	pop af
	reti

; Literal run of UnpackToVram: copy A bytes, or end if A is 0.
UnpackVramLiterals:
	or a, a
	ret z
	ld b, a
.copy:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .copy
	ld a, [hl+]
	ld [de], a
	inc de
	dec b
	jr nz, .copy

; Unpack from HL to DE while the screen is on. Each token starts with one byte:
;   bit 0 clear  copy the next token >> 1 bytes, or end if that is 0
;   bit 0 set    copy (token >> 3) + 3 bytes from DE + offset. Bits 2-1 and the next byte
;                are the low ten bits of the offset, which lies between -1024 and -1.
UnpackToVram:
	ld a, [hl+]
	rrca
	jr nc, UnpackVramLiterals
	ldh [hUnpackToken], a
	or a, $fc
	ld b, a
	ld a, [hl+]
	ld c, a
	ldh a, [hUnpackToken]
	and a, $7c
	rrca
	rrca
	push hl
	ld h, d
	ld l, e
	add hl, bc
	ld b, a
.waitFirstTwo:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitFirstTwo
	ld a, [hl+]
	ld [de], a
	inc de
	ld a, [hl+]
	ld [de], a
	inc de
	inc b
.copyRest:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .copyRest
	ld a, [hl+]
	ld [de], a
	inc de
	dec b
	jr nz, .copyRest
	pop hl
	jr UnpackToVram

; Literal run of Unpack: copy A bytes, or end if A is 0.
UnpackLiterals:
	or a, a
	ret z
	ld b, a
.copy:
	ld a, [hl+]
	ld [de], a
	inc de
	dec b
	jr nz, .copy

; Unpack from HL to work RAM at DE. Same format as UnpackToVram. Returns HL and DE behind the data.
Unpack:
	ld a, [hl+]
	rrca
	jr nc, UnpackLiterals
	ldh [hUnpackToken], a
	or a, $fc
	ld b, a
	ld a, [hl+]
	ld c, a
	ldh a, [hUnpackToken]
	and a, $7c
	rrca
	rrca
	push hl
	ld h, d
	ld l, e
	add hl, bc
	ld b, a
	ld a, [hl+]
	ld [de], a
	inc de
	ld a, [hl+]
	ld [de], a
	inc de
	inc b
.copyRest:
	ld a, [hl+]
	ld [de], a
	inc de
	dec b
	jr nz, .copyRest
	pop hl
	jr Unpack
	ds $100 - @, 0

; Entry point of the cartridge and the header, which rgbfix fills in.
CartridgeEntry:
	nop
	jp EntryPoint
	ds $150 - @, 0
