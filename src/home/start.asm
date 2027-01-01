; Start here after power-on and after the soft reset. The boot ROM leaves $11 in A on a Game Boy Color.
EntryPoint:
	di
	cp a, $11
	jp nz, .oldGameBoy
.softReset:
	di
	ld a, $01
	ldh [hIsColor], a
	ldh [rVBK], a
.waitLine145:
	ldh a, [rLY]
	cp a, $91
	jr nz, .waitLine145
	xor a, a
	ldh [rLCDC], a
	ldh [rRP], a
	ldh [rIE], a
	; Clear both VRAM banks with the stack.
	ld l, a
	ld h, a
	ld b, $02
.clearVramBank:
	ld sp, $a000 ; constant, end of VRAM
.clearVram:
REPT 16
	push hl
ENDR
	dec a
	jr nz, .clearVram
	ldh [rVBK], a
	dec b
	jr nz, .clearVramBank
	; Clear the switchable WRAM banks 7 to 1. The first pass clears all of $c000-$dfff.
	ldh [rWBK], a
	ld b, $08
.clearWramBank:
	ld sp, $e000 ; constant, end of WRAM
.clearWram:
REPT 16
	push hl
ENDR
	dec a
	jr nz, .clearWram
	dec b
	ld a, b
	ldh [rWBK], a
	ld a, $80
	jr nz, .clearWramBank
	ld sp, wStackTop
	; Fill the background and the first object palettes with white.
	ld b, $38
	ld hl, wPalettes
	ld de, $7fff ; constant, white
.whitePalette:
	ld a, e
	ld [hl+], a
	ld a, d
	ld [hl+], a
	dec b
	jr nz, .whitePalette
	; Switch to double speed.
	ld c, LOW(rSPD)
	ldh a, [c]
	bit 7, a
	jr nz, .initialize
	ld a, $01
	ldh [c], a
	ld a, $30
	ldh [rJOYP], a
	stop
.waitDoubleSpeed:
	ldh a, [c]
	bit 7, a
	jr z, .waitDoubleSpeed
	jr .initialize

.oldGameBoy:
	ldh a, [rLY]
	cp a, $91
	jr nz, .oldGameBoy
	xor a, a
	ldh [rLCDC], a
	ldh [hIsColor], a
	ld sp, wStackTop
.initialize:
	ld a, BANK(InitializeSystem)
	set_rom_bank
	jp InitializeSystem

; Halt until the next VBlank interrupt.
WaitVBlank:
	xor a, a
	ldh [hFrameDone], a
.wait:
	halt
	nop
	ldh a, [hFrameDone]
	and a, a
	jr z, .wait
	ret

; Read the joypad. Bits 7-4 are down, up, left and right, bits 3-0 are Start, Select, B and A.
; Holding Start, Select, B and A without a direction resets the game.
ReadJoypad:
	ld a, [wJoypadMask]
	ld l, a
	ld a, [wJoypadForced]
	ld h, a
	ld a, [wJoypadHeld]
	ld e, a
	ld a, $20
	ldh [rJOYP], a
REPT 2
	ldh a, [rJOYP]
ENDR
	cpl
	and a, $0f
	swap a
	ld c, a
	ld a, $10
	ldh [rJOYP], a
REPT 6
	ldh a, [rJOYP]
ENDR
	cpl
	and a, $0f
	or a, c
	and a, l
	or a, h
	cp a, PAD_BUTTONS
	jp z, EntryPoint.softReset
	ld [wJoypadHeld], a
	ld b, a
	ld a, $30
	ldh [rJOYP], a
	ld a, b
	xor a, e
	and a, b
	ld [wJoypadPressed], a
	ld a, b
	xor a, e
	and a, e
	ld [wJoypadReleased], a
	ret
