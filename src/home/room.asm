; Locate the current level descriptor and copy its first 192 bytes to WRAM bank 1. The caller treats them as 32 six-byte room entries.
CopyLevelEntryTable:
	ldh a, [hRomBank]
	push af
	ld a, $00
	ldh [rWBK], a
	ld a, [wLevel]
	ld c, a
	add a, a
	add a, c
	ld c, a
	ld b, $00
	ld hl, LevelDescriptors
	add hl, bc
	ld a, [hl+]
	ld [wLevelDescriptorBank], a
	set_rom_bank
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld b, $40 ; two three-byte copies per room entry
	ld a, BANK(wLevelRoomEntries)
	ldh [rWBK], a
	ld de, wLevelRoomEntries
.copyEntryBytes:
	REPT 3
		ld a, [hl+]
		ld [de], a
		inc de
	ENDR
	dec b
	jr nz, .copyEntryBytes
	pop af
	set_rom_bank
	ret

; Read the current room descriptor, unpack its data and map, optionally transfer its tiles with the LCD off, and expand its colors into WRAM bank 3.
LoadRoomMap:
	call ClearRoomTransitionCells
	ldh a, [hRomBank]
	push af
	ld a, BANK(wMapCells)
	ldh [rWBK], a
	; HL = descriptor of the room.
	ld a, [wLevel]
	ld c, a
	add a, a
	add a, c
	ld c, a
	ld b, $00
	ld hl, LevelDescriptors
	add hl, bc
	ld a, [hl+]
	set_rom_bank
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld bc, $00c1 ; constant, offset of the first 30-byte room descriptor
	add hl, bc
	; The room index is multiplied by 32 - 2 for the descriptor offset.
	ld a, [wRoomIndex]
	add a, a
	ld c, a
	add a, a
	add a, a
	ld b, $00
	add a, a
	rl b
	add a, a
	rl b
	sub a, c
	ld c, a
	jr nc, .readRoom
	dec b
.readRoom:
	add hl, bc
	ld a, [hl+]
	ld [wRoomPropertySize], a
	ld a, [hl+]
	ld [wRoomPropertySizeHi], a
	ld a, [hl+]
	ldh [hTilesetBank], a
	inc hl
	ld a, [hl+]
	ldh [hTilesetBaseHi], a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	push hl
	ld h, [hl]
	ld l, a
	ld a, b
	set_rom_bank
	ld de, wCellTypes
	call Unpack
	ld a, [wLevelDescriptorBank]
	set_rom_bank
	pop hl
	inc hl
	ld a, [hl+]
	ld c, a
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld e, a
	ld a, [hl+]
	push hl
	ld h, [hl]
	ld l, a
	ld a, c
	or a, b
	jr z, .readRoomSettings
	; BC = number of tiles to load, with the screen off. If B is not 0, 256 go to VRAM bank 0 first
	; and C more to bank 1. C = 0 counts as 256.
	ld a, [wLcdc]
	res 7, a
	ld [wLcdc], a
	call WaitVBlank
	xor a, a
	ldh [rVBK], a
	ld a, b
	or a, a
	jr z, .copyLastVramBank
	ld a, HIGH(vSignedTileDataLow)
	ldh [rVDMA_DEST_HIGH], a
	xor a, a
	ldh [rVDMA_DEST_LOW], a
	ld d, $0f
	ld b, c
	ld c, $00
	call TransferTilesByGdma
	ld c, b
	ld a, $01
	ldh [rVBK], a
.copyLastVramBank:
	ld a, HIGH(vSignedTileDataLow)
	ldh [rVDMA_DEST_HIGH], a
	xor a, a
	ldh [rVDMA_DEST_LOW], a
	ld d, $0f
	call TransferTilesByGdma
	ld hl, wLcdc
	set 7, [hl]
	ld hl, rLCDC
	set 7, [hl]
.readRoomSettings:
	ld a, [wLevelDescriptorBank]
	set_rom_bank
	pop hl
	inc hl
	ld a, [hl+]
	ld [wSpawnListBank], a
	ld a, [hl+]
	ld [wSpawnListPtr], a
	ld a, [hl+]
	ld [wSpawnListPtrHi], a
	ld a, [hl+]
	ld [wWaypointBank], a
	ld a, [hl+]
	ld [wWaypointPtr], a
	ld a, [hl+]
	ld [wWaypointPtrHi], a
	ld a, [hl+]
	ld a, [hl+]
	ld [wParamStreamBank], a
	ld a, [hl+]
	ld [wParamStreamPtr], a
	ld a, [hl+]
	ld [wParamStreamPtrHi], a
	ld a, [hl+]
	ld [wMetatileFrameCount], a
	ld a, [hl+]
	ld [wMetatileFrameTableBank], a
	ld a, [hl+]
	ld [wMetatileFrameTablePtr], a
	ld a, [hl+]
	ld [wMetatileFrameTablePtrHi], a
	; The last three bytes point to width, height, packed cells and BGR555 colors.
	ld a, [hl+]
	ld b, a
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	ld a, b
	set_rom_bank
	ld a, [hl+]
	ldh [hMapWidth], a
	ld e, a
	swap a
	ld b, a
	and a, $f0
	ldh [hMapWidthPixelsLo], a
	ld a, b
	and a, $0f
	ldh [hMapWidthPixelsHi], a
	ld a, [hl+]
	push hl
	ldh [hMapHeight], a
	ld h, a
	swap a
	ld b, a
	and a, $f0
	ldh [hMapHeightPixelsLo], a
	ld a, b
	and a, $0f
	ldh [hMapHeightPixelsHi], a
	call MultiplyHByE
	add hl, hl
	ld c, l
	ld b, h
	pop hl
	ld de, wMapCells
	call Unpack
	ld d, h
	ld e, l
	ld a, BANK(wExpandedRoomColors)
	ldh [rWBK], a
	ld hl, wExpandedRoomColors
	ld a, $20
.expandColor:
	push af
	; Split a BGR555 color into red, blue and green bytes.
	ld a, [de]
	inc de
	ld c, a
	and a, $1f
	ld [hl+], a
	ld a, [de]
	inc de
	ld b, a
	rra
	rra
	and a, $1f
	ld [hl+], a
	ld a, b
	sla c
	rla
	sla c
	rla
	sla c
	rla
	and a, $1f
	ld [hl+], a
	pop af
	dec a
	jr nz, .expandColor
	pop af
	set_rom_bank
	ret

; Transfer C tiles. Read the source-address pairs at HL in ROM bank E and take the tile bank from each pair's low byte masked by D.
TransferTilesByGdma:
	di
.transferTile:
	ld a, e
	ld [rROMB0 + $100], a
	ld a, [hl+]
	ldh [rVDMA_SRC_HIGH], a
	ld a, [hl+]
	ldh [rVDMA_SRC_LOW], a
	and a, d
	ld [rROMB0 + $100], a
	xor a, a
	ldh [rVDMA_LEN], a
	dec c
	jr nz, .transferTile
	ei
	ret

; Walk the map cells in WRAM bank 2. A cell high byte of $42 or above selects a far spawn routine in the dispatch table.
SpawnObjectsFromMap:
	ld a, BANK(wMapCells)
	ldh [rWBK], a
	ldh a, [hRomBank]
	push af
	ld de, wMapCells
	xor a, a
	ldh [hSpawnCellY], a
	ldh a, [hMapHeight]
	ld b, a
.startRow:
	xor a, a
	ldh [hSpawnCellX], a
	ldh a, [hMapWidth]
	ld c, a
.scanCell:
	inc de
	ld a, [de]
	sub a, $42
	jr c, .nextCell
	push bc
	push de
	ld c, a
	and a, $fe
	srl c
	ld l, a
	ld h, $00
	ld b, h
	add hl, bc
	ld de, CellSpawnTable
	add hl, de
	ld a, [hl+]
	set_rom_bank
	; Spawn handlers return here and may change the selected WRAM bank.
	ld de, .afterSpawn
	push de
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.afterSpawn:
	ld a, BANK(wMapCells)
	ldh [rWBK], a
	pop de
	pop bc
.nextCell:
	inc de
	ld hl, hSpawnCellX
	inc [hl]
	dec c
	jr nz, .scanCell
	inc l
	inc [hl]
	dec b
	jr nz, .startRow
	pop af
	set_rom_bank
	ret

; Clear hObjList and fall through to record removal of the current map object.
RecordMapObjectRemovalAndClearState:
	xor a, a
	ldh [hObjList], a

; Increment the WRAM bank 1 placement counter selected by the room and current object slot.
RecordMapObjectRemoval:
	ld a, [wCurrentObjectSlotOffset]
	srl a
	ld b, a
	ldh a, [rWBK]
	ld d, a
	ld a, BANK(wRoomObjStates)
	ldh [rWBK], a
	ld a, [wRoomIndex]
	ld l, a
	ld h, HIGH(wRoomObjStates)
	ld a, [hl]
	add a, $35
	sub a, b
	ld l, a
	inc [hl]
	ld a, d
	ldh [rWBK], a
	ret
