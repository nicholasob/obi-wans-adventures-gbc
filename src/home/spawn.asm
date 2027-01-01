; Far pointers to spawn routines, indexed by (high byte of the map cell - $42) / 2 in SpawnObjectsFromMap, which hands
; this index over in C. Bit 0 of the high byte belongs to the metatile number. Home-bank entries use bank byte 1.
CellSpawnTable:
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitchMapStamp
	db $01
	dw NullSpawner
	db $01
	dw SpawnMapAnimLoop3
	db $01
	dw SpawnMapAnimWaitLoopSfx
	farptr SpawnWestLowTurret
	farptr SpawnCollapsingFloor
	farptr SpawnSinkingPlatform
	farptr SpawnSwitchMapStamp
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnSwitch
	farptr SpawnRollingHazard
	farptr SpawnRollingHazard
	farptr SpawnRollingHazard
	farptr SpawnRollingHazard
	db $01
	dw NullSpawner
	farptr SpawnDestructibleTarget
	farptr SpawnDestructibleTarget
	farptr SpawnDestructibleTarget
	farptr SpawnCellThreshold
	farptr SpawnCellThreshold
	farptr SpawnCellThreshold
	farptr SpawnCellThreshold
	farptr SpawnCounterGate
	farptr SpawnLiftedObject
	db $01
	dw NullSpawner
	db $01
	dw SpawnRandomTiles
	farptr SpawnTileScrollerRight
	farptr SpawnTileScrollerRight
	farptr SpawnTileScrollerRight
	farptr SpawnTileScrollerRight
	farptr SpawnTileScrollerLeft
	farptr SpawnTileScrollerLeft
	farptr SpawnTileScrollerLeft
	farptr SpawnTileScrollerLeft
	db $01
	dw SpawnMapAnimLoop3Sfx
	db $01
	dw SpawnMapAnimBlink
	farptr SpawnRainbowCycle
	db $01
	dw SpawnMapAnimRandom
	db $01
	dw SpawnMapAnimLoop6
	db $01
	dw SpawnMapAnimLoop4Sfx
	db $01
	dw SpawnMapAnimLoop4
	farptr SpawnEastLowTurret
	farptr SpawnSequenceSwitch
	farptr SpawnSequenceSwitch
	farptr SpawnSequenceSwitch
	farptr RegisterArenaCell
	farptr RegisterArenaCell
	farptr RegisterArenaCell
	farptr RegisterArenaCell
	farptr SpawnTileScrollerUp
	farptr SpawnTileScrollerDown
	db $01
	dw NullSpawner
	db $01
	dw NullSpawner
	farptr SpawnLoopingSprite
	farptr SpawnDualTurret
	farptr SpawnDualTurret
	farptr SpawnMine
	db $01
	dw NullSpawner

; No-op spawn routine for cells that spawn nothing: $f4 ends the level, $f6 leads to the tank of level 7, $aa and unused entries.
NullSpawner:
	ret

; Spawn all objects of the room: first from the extra spawn list (wSpawnListBank:wSpawnListPtr),
; then from the map cell grid via SpawnObjectsFromMap.
SpawnRoomObjects:
	call SpawnExtraObjects
	call SpawnObjectsFromMap
	ret

; Forget the sprite palettes of the last room (18 bytes from wBattleDroidPalette, wNextSpritePalette = 9,
; wNextSpritePaletteOffset = $60), then iterate 8-byte entries ([type, x16, y16, hSpawnParam1, hSpawnParam2, hSpawnParam3])
; from the room's spawn list (wSpawnListBank:wSpawnListPtr, ended by $ff) and call the matching
; handler in ExtraSpawnTable. Entries whose state in wRoomObjStates (WRAM bank 1) is not 0 are
; skipped, they are gone for good.
SpawnExtraObjects:
	ldh a, [hRomBank]
	push af
	ld hl, wBattleDroidPalette
	xor a, a
	REPT 18
	ld [hl+], a
	ENDR
	ld a, $09
	ld [wNextSpritePalette], a
	ld a, $60
	ld [wNextSpritePaletteOffset], a
	ld a, [wSpawnListBank]
	set_rom_bank
	ld a, [wSpawnListPtr]
	ld l, a
	ld a, [wSpawnListPtrHi]
	ld h, a
	ld a, BANK(wRoomObjStates)
	ldh [rWBK], a
	ld a, [wRoomIndex]
	ld e, a
	ld d, HIGH(wRoomObjStates)
	ld a, [de]
	or a, a
	push af
	jr nz, .haveBase
	ld a, [wObjStateCursor]
	ld [de], a
.haveBase:
	ld e, a
.loop:
	ld a, $02 ; not needed, the list is in ROM
	ldh [rWBK], a
	ld a, [hl+]
	cp a, $ff
	jr z, .done
	add a, a
	add a, a
	add a, LOW(ExtraSpawnTable)
	ld c, a
	ld b, HIGH(ExtraSpawnTable)
	jr nc, .haveEntry
	inc b
.haveEntry:
	push hl
	ld a, BANK(wRoomObjStates)
	ldh [rWBK], a
	ld a, [de]
	or a, a
	jr z, .spawn
	ld a, [bc]
	ld b, a
	add a, e
	ld e, a
	ld a, [wFreeObjCount]
	sub a, b
	jr nc, .storeFree
	xor a, a
.storeFree:
	ld [wFreeObjCount], a
	jr .next

.spawn:
	ld a, [bc]
	add a, e
	ld e, a
	push de
	ld a, $02 ; not needed by the spawn routines
	ldh [rWBK], a
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hSpawnParam1, hSpawnParam2, hSpawnParam3
	ld h, b
	ld l, c
	inc hl
	ldh a, [hRomBank]
	push af
	ld a, [hl+]
	set_rom_bank
	ld bc, .afterSpawn
	push bc
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.afterSpawn:
	pop af
	set_rom_bank
	pop de
.next:
	pop hl
	ld bc, $0007
	add hl, bc
	jr .loop

.done:
	pop af
	jr nz, .finish
	ld a, e
	ld [wObjStateCursor], a
.finish:
	pop af
	set_rom_bank
	ret

; Unless [DE] already holds one, give it the next sprite palette (wNextSpritePalette, an OAM attribute with tile bank 1) and
; copy its colors 1 to 3 from HL (9 components: red, blue, green) to wExpandedRoomColors in WRAM bank 3.
AllocSpritePalette:
	ld a, [de]
	or a, a
	ret nz
	ld a, [wNextSpritePalette]
	ld [de], a
	inc a
	ld [wNextSpritePalette], a
	ld a, BANK(wExpandedRoomColors)
	ldh [rWBK], a
	ld d, HIGH(wExpandedRoomColors)
	ld a, [wNextSpritePaletteOffset]
	ld e, a
	REPT 9
	ld a, [hl+]
	ld [de], a
	inc e
	ENDR
	ld a, e
	ld [wNextSpritePaletteOffset], a
.done:
	ret

; 30 spawn entries for SpawnExtraObjects, 4 bytes each:
;   db slotCount, bank, LOW(handler), HIGH(handler)
; Entries without a handler, which seven rooms still list, select bank 1 but return via ROM0, so BANK(AllocSpritePalette.done) would emit the wrong byte.
ExtraSpawnTable:
	db 1
	farptr SpawnBattleDroid
	db 1
	farptr SpawnDroideka
	db 1
	farptr SpawnMeleeEnemy
	db 1
	farptr SpawnHoverEnemy
	db 1
	farptr SpawnStapDroid
	db 1
	farptr SpawnFallingHazardEmitter
	db 1
	farptr SpawnScanningTurret
	db 1
	farptr SpawnPickupForce
	db 1
	farptr SpawnPickupHealth
REPT 2
	db 0, BANK("bank01")
	dw AllocSpritePalette.done
ENDR
	db 1
	farptr SpawnCrate
	db 1
	farptr SpawnStaticSprite
REPT 3
	db 0, BANK("bank01")
	dw AllocSpritePalette.done
ENDR
	db 1
	farptr SpawnCivilian
	db 0, BANK("bank01")
	dw AllocSpritePalette.done
	db 1
	farptr SpawnDuelist
	db 1
	farptr SpawnPickupAmmo
	db 0, BANK("bank01")
	dw AllocSpritePalette.done
	db 1
	farptr SpawnDuelingBoss
REPT 2
	db 0, BANK("bank01")
	dw AllocSpritePalette.done
ENDR
	db 1
	farptr SpawnPickupAmmo.full
	db 1
	farptr SpawnBreakablePickup
	db 3
	farptr SpawnOrbitTrio
	db 1
	farptr SpawnPaletteCycle
	db 1
	farptr SpawnAmbientSound
	db 1
	farptr SpawnCounterSum
