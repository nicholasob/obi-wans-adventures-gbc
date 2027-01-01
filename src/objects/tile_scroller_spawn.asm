; Scroll the tiles of this cell up.
SpawnTileScrollerUp:
	ld b, TILE_SCROLLER_UP
	jr SpawnTileScrollerRight.spawnWithState

; Scroll the tiles of this cell down.
SpawnTileScrollerDown:
	ld b, TILE_SCROLLER_DOWN
	jr SpawnTileScrollerRight.spawnWithState

; Scroll the tiles of this cell left.
SpawnTileScrollerLeft:
	ld b, TILE_SCROLLER_LEFT
	jr SpawnTileScrollerRight.spawnWithState

; Scroll the tiles of this cell right. Allocates a TYPE_TILE_SCROLLER object and reads the tiles from the metatile of the cell.
SpawnTileScrollerRight:
	ld b, TILE_SCROLLER_RIGHT
.spawnWithState:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_TILE_SCROLLER
	inc l
	ld [hl], b
	inc l
	ld [hl], LOW(wObjectUpdateList1)
	inc l
	ld a, BANK(wMapRowPointers)
	ldh [rWBK], a
	ld a, c
	and a, $03
	add a, LOW(TileScrollerFrameMasks)
	ld e, a
	ld d, HIGH(TileScrollerFrameMasks)
	ld a, [de]
	ld [hl+], a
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
	jp GetMetatileTileAddresses
	db $00 ; Padding before the four entry masks.

; Frame counter masks selected by the cell type modulo four. A tile moves every 1, 2, 4 or 8 frames.
TileScrollerFrameMasks:
	db $00, $01, $03, $07

; Unreferenced. Four additional mask bytes after the initial mask table.
TileScrollerUnusedMasks:
	db $ff, $80, $40, $20
