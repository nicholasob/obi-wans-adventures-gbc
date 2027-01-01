; Spawn a raised platform at cell hSpawnCellX and hSpawnCellY with zero animation progress.
SpawnSinkingPlatform:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_SINKING_PLATFORM
	inc l
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnCellX]
	ld [hl+], a
	ldh a, [hSpawnCellY]
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ret

; Player ground heights indexed by platform frame from raised to depressed.
PlatformHeights:
	db $08, $07, $06, $05, $04, $03, $02, $01, $00

; Sink one step per four ticks under the player in the lower half of this cell. Rise twice as fast when released.
UpdateSinkingPlatform:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY
	load_fields hObjFrame, hObjAnimFrac, hObjVar2
	ld a, [wPlayerCellX]
	ld b, a
	ldh a, [hObjCellX]
	cp a, b
	jr nz, .rise
	ld a, [wPlayerCellY]
	ld c, a
	ldh a, [hObjCellY]
	cp a, c
	jr nz, .rise
	ld a, [wPlayerY]
	bit 3, a
	jr z, .rise
	ldh a, [hObjFrame]
	add a, LOW(PlatformHeights)
	ld l, a
	ld h, HIGH(PlatformHeights)
	ld a, [hl]
	ld [wPlayerGroundZ], a
	ld a, [wPlayerZ]
	cp a, [hl]
	jr z, .land
	jr nc, .rise
.land:
	ld a, [hl]
	ld [wPlayerZ], a
	xor a, a
	ld [wPlayerZFrac], a
	ld a, [wPlayerVelZHi]
	rla
	jr nc, .sink
	ld a, $9c
	ld [wPlayerVelZ], a
	ld a, $ff
	ld [wPlayerVelZHi], a
	ld a, [wPlayerState]
	cp a, PLAYER_JUMP
	jr nz, .sink
	ld a, PLAYER_WALK
	ld [wPlayerState], a
.sink:
	ldh a, [hObjAnimFrac]
	add a, $40
	ldh [hObjAnimFrac], a
	jr nc, .save
	ldh a, [hObjFrame]
	cp a, $08
	jr z, .save
	inc a
	ldh [hObjFrame], a
	add a, LOW(PlatformHeights)
	ld l, a
	ld h, HIGH(PlatformHeights)
	ld a, [hl]
	ld [wPlayerZ], a
	ld b, $01
	jr .updateCell

.rise:
	ldh a, [hObjAnimFrac]
	sub a, $80
	ldh [hObjAnimFrac], a
	jr nc, .save
	ldh a, [hObjFrame]
	or a, a
	jr z, .save
	dec a
	ldh [hObjFrame], a
	ld b, $ff
.updateCell:
	call AddMetatileAtCursor
.save:
	pop hl
	save_fields hObjType, hObjState, hObjList, hObjCellX, hObjCellY
	save_fields hObjFrame, hObjAnimFrac, hObjVar2
	ret
