; 28 pointers to tile-stamp shape records in MapStampShapes.
MapStampTable:
	dw MapStampShapes.shape00
	dw MapStampShapes.shape01
	dw MapStampShapes.shape02
	dw MapStampShapes.shape03
	dw MapStampShapes.shape04
	dw MapStampShapes.shape05
	dw MapStampShapes.shape06
	dw MapStampShapes.shape07
	dw MapStampShapes.shape08
	dw MapStampShapes.shape09
	dw MapStampShapes.shape0a
	dw MapStampShapes.shape0b
	dw MapStampShapes.shape0c
	dw MapStampShapes.shape0d
	dw MapStampShapes.shape0e
	dw MapStampShapes.shape0f
	dw MapStampShapes.shape10
	dw MapStampShapes.shape11
	dw MapStampShapes.shape12
	dw MapStampShapes.shape13
	dw MapStampShapes.shape14
	dw MapStampShapes.shape0f ; shared with shape 15
	dw MapStampShapes.shape16
	dw MapStampShapes.shape17
	dw MapStampShapes.shape18
	dw MapStampShapes.shape19
	dw MapStampShapes.shape1a
	dw MapStampShapes.shape1b

; Step counts for each of the 28 map-stamp shapes, read by SpawnSwitchMapStamp.
MapStampFrames:
	db 2, 2, 1, 1, 1, 32, 1, 1, 1, 1, 1, 48, 2, 2, 1, 1
	db 1, 2, 3, 1, 2, 7, 2, 1, 1, 1, 2, 1

; Column records for each map-stamp shape: pairs of (count, yOffset) per X column,
; terminated by a 0 byte. Used by StepMapStamp, RevertMapStampHalfRate and ShiftMetatileShape.
MapStampShapes:
	from_rom 00:2c3a
.shape00: db ?*7
.shape01: db ?*7
.shape02: db ?*5
.shape03: db ?*5
.shape04: db ?*5
.shape05: db ?*9
.shape06: db ?*5
.shape07: db ?
.shape08: db ?*25
.shape09: db ?*3
.shape0a: db ?*3
.shape0b: db ?*21
.shape0c: db ?*7
.shape0d: db ?*3
.shape0e: db ?*5
.shape0f: db ?*7
.shape10: db ?*3
.shape11: db ?*5
.shape12: db ?*3
.shape13: db ?*9
.shape14: db ?*9
.shape16: db ?*13
.shape17: db ?*3
.shape18: db ?*3
.shape19: db ?*5
.shape1a: db ?*3
.shape1b: db ?*5

; Read the next byte from the level parameter stream (wParamStreamBank:wParamStreamPtr) into both
; hObjAnimPos and B, advancing the stream pointer.
ReadParamByte:
	ldh a, [hRomBank]
	push af
	ld a, [wParamStreamBank]
	set_rom_bank
	ld a, [wParamStreamPtr]
	ld e, a
	ld a, [wParamStreamPtrHi]
	ld d, a
	ld a, [de]
	inc de
	ldh [hObjAnimPos], a
	ld b, a
	ld a, e
	ld [wParamStreamPtr], a
	ld a, d
	ld [wParamStreamPtrHi], a
	pop af
	set_rom_bank
	ret

; Used by SwitchMapStampStates. Call StepMapStamp every second call via hObjAnimFrac accumulator.
StepMapStampHalfRate:
	ldh a, [hObjAnimFrac]
	add a, $80
	ldh [hObjAnimFrac], a
	ret nc

; Decrement the map-stamp timer hObjFrame (hObjState = SWITCH_STAMP_ON when 0) and apply +1 tile
; delta across shape hObjAnimPos (MapStampTable) starting at cell (hObjCellX, hObjCellY). Special
; cases: shape $0b is the explosion that ends a level, it finishes at CheckPlayerGroundTiles.exitLevel;
; shape $05 stamps $05 at frame $1f and $04 offset (+1,+1) at frame 0.
StepMapStamp:
	ldh a, [hObjFrame]
	dec a
	ldh [hObjFrame], a
	ld b, a
	jr nz, .notDone
	ld a, SWITCH_STAMP_ON
	ldh [hObjState], a
.notDone:
	ldh a, [hObjCellX]
	ld h, a
	ldh a, [hObjCellY]
	ld l, a
	ldh a, [hObjAnimPos]
	cp a, $0b
	jr nz, .notEndExplosion
	ld a, b
	or a, a
	jr nz, .exploding
	jp CheckPlayerGroundTiles.exitLevel

.exploding:
	sub a, $10
	ret c
	ld a, $0b
	jr z, .stamp
	ld a, b
	and a, $03
	ret nz
	ld a, b
	sub a, $10
	; The first nonzero timer offset is four bytes.
	add a, LOW(MapStampExplosionPositions - 4)
	ld l, a
	ld h, HIGH(MapStampExplosionPositions - 4)
	load_fields hObjX, hObjXHi, hObjY, hObjYHi
	ld a, $0c
	ldh [hObjZ], a
	call Random
	and a, $03
	add a, $08
	rst RstPlaySound
	jp SpawnExplosion

.notEndExplosion:
	cp a, $05
	jr nz, .stamp
	ld a, b
	cp a, $1f
	ld a, $05
	jr z, .stamp
	ld a, b
	or a, a
	ret nz
	inc h
	inc l
	ld a, $04
.stamp:
	push hl
	add a, a
	add a, LOW(MapStampTable)
	ld l, a
	ld h, HIGH(MapStampTable)
	jr nc, .havePtr
	inc h
.havePtr:
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	pop hl
	ld a, BANK(wMapCells)
	ldh [rWBK], a
	ldh a, [hTilesetBank]
	set_rom_bank
.nextColumn:
	ld a, [de]
	or a, a
	jr z, .done
	push hl
	inc de
	ld b, a
	ld a, [de]
	add a, l
	ld l, a
	inc de
	push de
.nextCell:
	push hl
	push bc
	ld b, $01
	call ApplyMapTileDelta
	pop bc
	pop hl
	inc l
	dec b
	jr nz, .nextCell
	pop de
	pop hl
	inc h
	jr .nextColumn

.done:
	ld a, BANK(UpdatePlayer)
	set_rom_bank
	ret

; Add signed byte B to the 16-bit metatile index at cell (H, L) in WRAM bank 2
; ($d000 row pointers). If the cell is visible within the 11x10 screen window
; relative to (hNegCamCellX, hNegCamCellY), writes the updated 2x2 metatile and attributes from
; ROM bank hTilesetBank (base high byte hTilesetBaseHi) directly to BG VRAM with draw_metatile, in a horizontal blank.
ApplyMapTileDelta:
	ldh a, [hNegCamCellY]
	add a, l
	cp a, $0a
	jr nc, .offscreen
	ldh a, [hNegCamCellX]
	add a, h
	cp a, $0b
	jr nc, .offscreen
	ld c, h
	ld a, h
	and a, $0f
	ld e, a
	ld d, $26 ; becomes $98..$9b after two left shifts into DE
	ld a, l
	and a, $0f
	swap a
	rla
	rl d
	or a, e
	rla
	rl d
	ld e, a
	rl l
	ld h, HIGH(wMapRowPointers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, b
	ld b, $00
	add hl, bc
	add hl, bc
	bit 7, a
	jr z, .addPositive
	add a, [hl]
	ld [hl+], a
	jr c, .haveTile
	dec [hl]
	jr .haveTile

.addPositive:
	add a, [hl]
	ld [hl+], a
	jr nc, .haveTile
	inc [hl]
.haveTile:
	ld b, a
	ld a, [hl]
	and a, $01
	ld h, a
	ld l, b
	draw_metatile
	ret

.offscreen:
	ld e, h
	rl l
	ld h, HIGH(wMapRowPointers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld d, $00
	add hl, de
	add hl, de
	ld a, [hl]
	add a, b
	ld [hl+], a
	bit 7, b
	jr z, .offscreenPos
	ret c
	dec [hl]
	ret

.offscreenPos:
	ret nc
	inc [hl]
	ret

; Used by SwitchMapStampStates. Reverse of StepMapStampHalfRate: applies -1 tile delta across
; shape hObjAnimPos every second call while wExitFadePending == 0, setting hObjState = SWITCH_STAMP_OFF when hObjFrame hits 0.
RevertMapStampHalfRate:
	ld a, [wExitFadePending]
	or a, a
	ret nz
	ldh a, [hObjAnimFrac]
	add a, $80
	ldh [hObjAnimFrac], a
	ret nc
	ldh a, [hObjFrame]
	dec a
	ldh [hObjFrame], a
	jr nz, .notDone
	ld a, SWITCH_STAMP_OFF
	ldh [hObjState], a
.notDone:
	ld a, BANK(wMapCells)
	ldh [rWBK], a
	ldh a, [hObjAnimPos]
	add a, a
	add a, LOW(MapStampTable)
	ld l, a
	ld h, HIGH(MapStampTable)
	jr nc, .havePtr
	inc h
.havePtr:
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	ldh a, [hObjCellX]
	ld h, a
	ldh a, [hObjCellY]
	ld l, a
	ldh a, [hTilesetBank]
	set_rom_bank
.nextColumn:
	ld a, [de]
	or a, a
	jr z, .done
	push hl
	inc de
	ld b, a
	ld a, [de]
	add a, l
	ld l, a
	inc de
	push de
.nextCell:
	push hl
	push bc
	ld b, $ff
	call ApplyMapTileDelta
	pop bc
	pop hl
	inc l
	dec b
	jr nz, .nextCell
	pop de
	pop hl
	inc h
	jr .nextColumn

.done:
	ld a, BANK(UpdatePlayer)
	set_rom_bank
	ret

; Spawn an animated map-tile object (TYPE_MAP_ANIM, UpdateMapAnim) using bank-3
; script MapAnimScriptLoop3 at speed $80, initial step $ff.
SpawnMapAnimLoop3:
	ld bc, MapAnimScriptLoop3
	ld de, $80ff ; constant, D = speed $80, E = initial step $ff
	jr SpawnMapAnimLoop3Sfx.spawn

; Spawn an animated map-tile object (TYPE_MAP_ANIM) using bank-3 script MapAnimScriptWaitLoopSfx at speed $80.
SpawnMapAnimWaitLoopSfx:
	ld bc, MapAnimScriptWaitLoopSfx
	ld de, $80ff ; constant, D = speed $80, E = initial step $ff
	jr SpawnMapAnimLoop3Sfx.spawn

; Spawn an animated map-tile object (TYPE_MAP_ANIM) using bank-3 script MapAnimScriptLoop4 at speed $40.
SpawnMapAnimLoop4:
	ld bc, MapAnimScriptLoop4
	ld de, $40ff ; constant, D = speed $40, E = initial step $ff
	jr SpawnMapAnimLoop3Sfx.spawn

; Spawn an animated map-tile object (TYPE_MAP_ANIM) using bank-3 script MapAnimScriptLoop6 at speed $40.
SpawnMapAnimLoop6:
	ld bc, MapAnimScriptLoop6
	ld de, $40ff ; constant, D = speed $40, E = initial step $ff
	jr SpawnMapAnimLoop3Sfx.spawn

; Spawn an animated map-tile object (TYPE_MAP_ANIM) using bank-3 script MapAnimScriptBlink at speed $20.
SpawnMapAnimBlink:
	ld bc, MapAnimScriptBlink
	ld de, $20ff ; constant, D = speed $20, E = initial step $ff
	jr SpawnMapAnimLoop3Sfx.spawn

; Spawn an animated map-tile object (TYPE_MAP_ANIM) using bank-3 script MapAnimScriptLoop4Sfx at speed $80.
SpawnMapAnimLoop4Sfx:
	ld bc, MapAnimScriptLoop4Sfx
	ld de, $80ff ; constant, D = speed $80, E = initial step $ff
	jr SpawnMapAnimLoop3Sfx.spawn

; Spawn an animated map-tile object (TYPE_MAP_ANIM) using bank-3 script MapAnimScriptPingPongSfx at a
; random speed in $40..$7f (retries when random high byte mod 4 is 0).
SpawnMapAnimRandom:
	call Random
	ld a, h
	and a, $03
	jr z, SpawnMapAnimRandom
	xor a, a
	dec a
	ld e, a
	ld a, l
	or a, $80
	rra
	ld d, a
	ld bc, MapAnimScriptPingPongSfx
	jr SpawnMapAnimLoop3Sfx.spawn

; Spawn an animated map-tile object (TYPE_MAP_ANIM, update list 2, UpdateMapAnim) at cell
; (hSpawnCellX, hSpawnCellY), reading its stamp index from wParamStreamBank:wParamStreamPtr. Uses bank-3 script
; MapAnimScriptLoop3Sfx at speed $ff, initial step $ff.
SpawnMapAnimLoop3Sfx:
	ld bc, MapAnimScriptLoop3Sfx
	ld de, $ffff ; constant, D = speed $ff, E = initial step $ff
.spawn:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_MAP_ANIM
	inc l
	ld [hl+], a
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnCellX]
	ld [hl+], a
	ldh a, [hSpawnCellY]
	ld [hl+], a
	ldh a, [hRomBank]
	push af
	ld a, [wParamStreamBank]
	set_rom_bank
	push de
	ld a, [wParamStreamPtr]
	ld e, a
	ld a, [wParamStreamPtrHi]
	ld d, a
	ld a, [de]
	inc de
	ld [hl+], a
	ld a, e
	ld [wParamStreamPtr], a
	ld a, d
	ld [wParamStreamPtrHi], a
	pop de
	pop af
	set_rom_bank
	ld a, c
	ld [hl+], a
	ld a, b
	ld [hl+], a
	ld a, d
	ld [hl+], a
	ld [hl], e
	ret

; Add signed B to each metatile index in a shape of several columns anchored at
; map coordinates (hObjCellX, hObjCellY). hObjAnimPos selects a pointer in MapStampTable;
; each column record is (count, y_offset) advancing X by 1, ended by 0.
; Maps WRAM bank 2 and ROM bank hTilesetBank, redraws visible cells via ApplyMapTileDelta,
; and restores the ROM bank.
ShiftMetatileShape:
	ldh a, [hObjCellX]
	ld h, a
	ldh a, [hObjCellY]
	ld l, a
	ldh a, [hObjAnimPos]
	push hl
	add a, a
	add a, LOW(MapStampTable)
	ld l, a
	ld h, HIGH(MapStampTable)
	jr nc, .noCarry
	inc h
.noCarry:
	ld a, [hl+]
	ld d, [hl]
	ld e, a
	pop hl
	ld a, BANK(wMapCells)
	ldh [rWBK], a
	ldh a, [hRomBank]
	push af
	ldh a, [hTilesetBank]
	set_rom_bank
.nextColumn:
	ld a, [de]
	or a, a
	jr z, .done
	push hl
	inc de
	ld c, a
	ld a, [de]
	add a, l
	ld l, a
	inc de
	push de
.nextCell:
	push hl
	push bc
	call ApplyMapTileDelta
	pop bc
	pop hl
	inc l
	dec c
	jr nz, .nextCell
	pop de
	pop hl
	inc h
	jr .nextColumn

.done:
	pop af
	set_rom_bank
	ret

; Write VRAM bank and VRAM address of two tiles of metatile HL to the pointer that the caller pushed (consumed
; via pop hl): first the lower left tile (byte 7 of the 8-byte entry at hTilesetBank:hTilesetBaseHi), then the
; upper left one (byte 0). Tiles $00 to $7f lie at $9000, the others at $8800. Quirk: the banks are bit 3 of the
; attribute bytes 3 and 4, which belong to the other tile of the two.
; Leaves ROM bank hTilesetBank mapped.
GetMetatileTileAddresses:
	ldh a, [hTilesetBank]
	set_rom_bank
	add hl, hl
	add hl, hl
	add hl, hl
	ldh a, [hTilesetBaseHi]
	add a, h
	ld h, a
	ld bc, $0000
	ld d, [hl]
	ld a, l
	add a, $03
	ld l, a
	bit 3, [hl]
	jr z, .noFlag3
	inc b
.noFlag3:
	inc l
	bit 3, [hl]
	jr z, .noFlag4
	inc c
.noFlag4:
	ld a, l
	add a, $03
	ld l, a
	ld a, [hl+]
	pop hl
	ld [hl], b
	ld b, a
	swap a
	and a, $0f
	add a, $80
	cp a, $88
	jr nc, .hi7Ready
	add a, $10
.hi7Ready:
	ld e, a
	ld a, b
	and a, $0f
	swap a
	inc l
	ld [hl+], a
	ld a, e
	ld [hl+], a
	ld a, c
	ld [hl+], a
	ld a, d
	swap a
	and a, $0f
	add a, $80
	cp a, $88
	jr nc, .hi0Ready
	add a, $10
.hi0Ready:
	ld c, a
	ld a, d
	and a, $0f
	swap a
	ld [hl+], a
	ld a, c
	ld [hl+], a
	ret

; Decrement the map metatile index at (hObjCellX, hObjCellY) by 1 and redraw if visible.
DecMetatileAtCursor:
	ld b, $ff
	jr AddMetatileAtCursor

; Increment the map metatile index at (hObjCellX, hObjCellY) by 1 and redraw if visible.
IncMetatileAtCursor:
	ld b, $01

; Add signed B to the map metatile index at (hObjCellX, hObjCellY), redrawing if visible.
; Preserves the mapped ROM bank; selects WRAM bank 2.
AddMetatileAtCursor:
	ldh a, [hRomBank]
	push af
	ldh a, [hTilesetBank]
	set_rom_bank
	ld a, BANK(wMapCells)
	ldh [rWBK], a
	ldh a, [hObjCellX]
	ld h, a
	ldh a, [hObjCellY]
	ld l, a
	push hl
	call ApplyMapTileDelta
	pop hl
	pop af
	set_rom_bank
	ret

; Spawn an object of type TYPE_RANDOM_TILES (UpdateRandomTiles, update list 2) for the map cell (hSpawnCellX, hSpawnCellY). It gets VRAM bank and
; address of the upper left tile of the next metatile, computed as in GetMetatileTileAddresses.
SpawnRandomTiles:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_RANDOM_TILES
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	xor a, a
	ld [hl+], a
	ld a, BANK(wMapRowPointers)
	ldh [rWBK], a
	push hl
	ldh a, [hSpawnCellX]
	ld h, a
	ldh a, [hSpawnCellY]
	ld l, a
	ld e, h
	rl l
	ld h, HIGH(wMapRowPointers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld d, $00
	add hl, de
	add hl, de
	ld a, [hl+]
	ld e, a
	ld a, [hl]
	and a, $01
	ld h, a
	ld l, e
	inc hl
	ldh a, [hTilesetBank]
	set_rom_bank
	add hl, hl
	add hl, hl
	add hl, hl
	ldh a, [hTilesetBaseHi]
	add a, h
	ld h, a
	ld bc, $0000
	ld d, [hl]
	ld a, l
	add a, $03
	ld l, a
	bit 3, [hl]
	jr z, .noFlag3
	inc b
.noFlag3:
	pop hl
	ld [hl], b
	ld a, d
	swap a
	and a, $0f
	add a, $80
	cp a, $88
	jr nc, .hi0Ready
	add a, $10
.hi0Ready:
	ld e, a
	ld a, d
	and a, $0f
	swap a
	inc l
	ld [hl+], a
	ld a, e
	ld [hl+], a
	ret

; Advance animated map metatiles by one frame. Reads a pointer table at
; wMetatileFrameTableBank:wMetatileFrameTablePtr with frame count wMetatileFrameCount, wraps hObjFrame, and applies each (H, L, C, B)
; entry in the selected frame list via ReplaceMapMetatile. Restores the ROM bank.
UpdateAnimatedMetatiles:
	ldh a, [hRomBank]
	push af
	ld a, [wMetatileFrameTableBank]
	set_rom_bank
	ld a, [wMetatileFrameTablePtr]
	ld l, a
	ld a, [wMetatileFrameTablePtrHi]
	ld h, a
	ld a, [wMetatileFrameCount]
	ld b, a
	ldh a, [hObjFrame]
	inc a
	ldh [hObjFrame], a
	cp a, b
	jr c, .inRange
	xor a, a
	ldh [hObjFrame], a
.inRange:
	add a, a
	add a, l
	ld l, a
	jr nc, .noCarry
	inc h
.noCarry:
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld a, [de]
	or a, a
	jr z, .done
	inc de
.nextTile:
	push af
	ld a, [de]
	ld h, a
	inc de
	ld a, [de]
	ld l, a
	inc de
	ld a, [de]
	ld c, a
	inc de
	ld a, [de]
	ld b, a
	inc de
	push bc
	push de
	push hl
	call ReplaceMapMetatile
	pop hl
	pop de
	pop bc
	pop af
	dec a
	jr nz, .nextTile
.done:
	pop af
	set_rom_bank
	ret

; Mark the four entries of wArenaCells as unused ($ff).
; .markGroundTileAndInc is a routine of its own for objects that land on a switch: if the type of the cell under the
; object (wCellTypes) is $3e, it sets the room counter (high byte of the cell >> 1) - 2 to 1. In any case it sets
; hObjState to LIFTED_OBJECT_WAIT and increments the metatile.
ClearRoomTransitionCells:
	ld a, $ff
	ld [wArenaCells], a
	ld [wArenaCells + 2], a
	ld [wArenaCells + 4], a
	ld [wArenaCells + 6], a
	ret
.markGroundTileAndInc:
	call GetMapCellPtr
	jr c, .setState
	ld a, [hl+]
	ld c, a
	ld a, [hl]
	ld d, a
	and a, $01
	add a, HIGH(wCellTypes)
	ld b, a
	ld a, [bc]
	cp a, $3e
	jr nz, .setState
	ld a, d
	srl a
	dec a
	dec a
	add a, LOW(wRoomCounters)
	ld l, a
	ld h, HIGH(wRoomCounters)
	ld [hl], $01
.setState:
	ld a, LIFTED_OBJECT_WAIT
	ldh [hObjState], a
	ld b, $01
	jr DecMetatileAtObjectPos.apply

; Decrement the map metatile at the current object's 12.4 position
; (hObjXHi:hObjX, hObjYHi:hObjY) by 1 and redraw if visible. Preserves the ROM bank.
DecMetatileAtObjectPos:
	ld b, $ff
.apply:
	ldh a, [hRomBank]
	push af
	ldh a, [hTilesetBank]
	set_rom_bank
	ld a, BANK(wMapCells)
	ldh [rWBK], a
	ldh a, [hObjX]
	swap a
	and a, $0f
	ld c, a
	ldh a, [hObjXHi]
	swap a
	and a, $f0
	or a, c
	ld h, a
	ldh a, [hObjY]
	swap a
	and a, $0f
	ld c, a
	ldh a, [hObjYHi]
	swap a
	and a, $f0
	or a, c
	ld l, a
	call ApplyMapTileDelta
	pop af
	set_rom_bank
	ret
