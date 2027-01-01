; Spawn a breakable object at current XY. hSpawnParam1 is the mask of allowed drops.
SpawnBreakablePickup:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_BREAKABLE_PICKUP
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	call AddObjectToList7
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	xor a, a
	ld [hl+], a
	ld [hl+], a
	ld a, LOW(SpriteAnimList39 + 8 * 3)
	ld [hl+], a
	ld a, HIGH(SpriteAnimList39 + 8 * 3)
	ld [hl+], a
	ldh a, [hSpawnParam1]
	ld [hl+], a
	inc l
	inc l
	ld a, $04
	ld [hl+], a
	ret

; One mask bit per random drop index.
PickupDropBits:
	db $01, $02, $04, $08, $10, $20, $40, $80

; Health, Force, ammo or no pickup for the selected mask bit.
PickupDropHandlers:
	dw DropContainerHealth
	dw DropContainerForce
	dw DropContainerAmmo
	dw BreakPickupContainer
	dw BreakPickupContainer
	dw BreakPickupContainer
	dw BreakPickupContainer
	dw BreakPickupContainer

; Check object DE for bolt and melee hits. On destruction sample until a permitted drop is found.
UpdateBreakablePickup:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hDropMask
	load_fields hObjXFrac, hObjYFrac, hObjPushRadius
	load_fields hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	call UpdatePlayerTarget
	ld b, $06
	call CheckBoltListHit
	jr nc, .checkMelee
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	jr .break

.checkMelee:
	ld b, $06
	call CheckPlayerAttackHit
	jr c, .draw
.break:
	call RemoveObjectFromList
	ldh a, [hDropMask]
	or a, a
	jr z, BreakPickupContainer
	ld a, $50
	ldh [hSpawnParam2], a
.chooseDrop:
	call Random
	and a, $07
	ld b, a
	add a, LOW(PickupDropBits)
	ld l, a
	ld h, HIGH(PickupDropBits)
	ldh a, [hDropMask]
	and a, [hl]
	jr z, .chooseDrop
	ld a, b
	add a, a
	add a, LOW(PickupDropHandlers)
	ld l, a
	ld h, HIGH(PickupDropHandlers)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl

.draw:
	ld a, $0d
	call QueueCurrentFrameWithAttributes
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hDropMask
	save_fields hObjXFrac, hObjYFrac, hObjPushRadius
	save_fields hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	ret

; Record removal, spawn two pieces of debris and play the smoke effect.
BreakPickupContainer:
	call RecordMapObjectRemoval
	call SpawnContainerDebris
	call SpawnContainerDebris
	jp SpawnSmokeSfx

; Spawn health before destroying the container.
DropContainerHealth:
	call SpawnPickupHealth
	jr BreakPickupContainer

; Spawn Force before destroying the container.
DropContainerForce:
	call SpawnPickupForce
	jr BreakPickupContainer

; Spawn ammo before destroying the container.
DropContainerAmmo:
	call SpawnPickupAmmo
	jr BreakPickupContainer

; Use the custom spark entry with variant 1, random B from 0 to 3 and the container height.
SpawnContainerDebris:
	ldh a, [hObjZ]
	ldh [hSpawnZ], a
	call Random
	and a, $03
	ld b, a
	ld c, $01
	ld de, SpriteAnimList39 + 9 * 3
	jp SpawnHitSparkOffset.spawnWithDescriptor
