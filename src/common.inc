; Shared definitions. Every source file includes this first.
IF !DEF(COMMON_INC)
DEF COMMON_INC EQU 1

INCLUDE "hardware.inc"
INCLUDE "states.inc"

; Map the ROM bank in A and remember it in the shadow register.
MACRO set_rom_bank
	ldh [hRomBank], a
	ld [rROMB0 + $100], a
ENDM

; Bank byte followed by the address, as the far tables store it.
MACRO farptr
	db BANK(\1)
	dw \1
ENDM

; Bank byte and address as numbers, for targets in banks that are still extracted whole.
MACRO dbw
	db \1
	dw \2
ENDM

; Draw metatile HL (0 to 511) at the tile map address DE while the screen is on: two by two cells, each a tile
; and its attributes. DE is the upper left cell, in an even row. Needs the ROM bank of the metatiles and VRAM bank 0.
; HL ends behind the metatile, DE in the lower left cell, B as TILEMAP_WIDTH. A and C are overwritten.
MACRO draw_metatile
	REPT 3
		add hl, hl
	ENDR
	ldh a, [hTilesetBaseHi]
	add a, h
	ld h, a
	ld bc, (TILEMAP_WIDTH << 8) | LOW(rVBK)
	; Wait for the start of a horizontal blank, so that all eight bytes fit into it.
.waitBusy\@:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr z, .waitBusy\@
.waitReady\@:
	ldh a, [rSTAT]
	and a, STAT_BUSY
	jr nz, .waitReady\@
	; Upper tiles, upper attributes, lower attributes, lower tiles.
	ld a, [hl+]
	ld [de], a
	inc e
	ld a, [hl+]
	ld [de], a
	ld a, c
	ldh [c], a
	ld a, [hl+]
	ld [de], a
	dec e
	ld a, [hl+]
	ld [de], a
	ld a, e
	add a, b
	ld e, a
	ld a, [hl+]
	ld [de], a
	inc e
	ld a, [hl+]
	ld [de], a
	xor a, a
	ldh [c], a
	ld a, [hl+]
	ld [de], a
	dec e
	ld a, [hl+]
	ld [de], a
ENDM

; First address of the switchable WRAM bank, whichever is mapped.
DEF wBankedRamStart EQU $d000

; wPlayerWeapon. The code also sets and tests these through zero, inc a and dec a, so the numbers must stay.
DEF WEAPON_BLASTER EQU 0
DEF WEAPON_SABER EQU 1
DEF WEAPON_FORCE EQU 2
DEF WEAPON_COUNT EQU 3

; wCameraMode. Locking moves the view to an arena and keeps it there while enemies are in it.
; The code tests CAMERA_FOLLOW as zero and compares the others by size, so the numbers must stay.
DEF CAMERA_FOLLOW EQU 0
DEF CAMERA_RETURN EQU 1 ; follows while the window around the player shrinks back
DEF CAMERA_LOCKING EQU 2 ; on the way to the arena
DEF CAMERA_LOCKED EQU 3
DEF CAMERA_LOCK_REQUEST EQU 10 ; the player is over an arena trigger that is still unused

; wLevel counts from zero.
DEF LEVEL_VEHICLE EQU 3 ; the fourth level, played in a vehicle
DEF LEVEL_COUNT EQU 9

; Copies bytes from HL to the HRAM variables given, in that order.
; HL ends behind the last byte, A is overwritten.
MACRO load_fields
	REPT _NARG
		ld a, [hl+]
		ldh [\1], a
		SHIFT
	ENDR
ENDM

; Copies the HRAM variables given to HL, in that order.
; HL ends behind the last byte, A is overwritten.
MACRO save_fields
	REPT _NARG
		ldh a, [\1]
		ld [hl+], a
		SHIFT
	ENDR
ENDM

ENDC
