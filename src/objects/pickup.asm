; Spawn a pickup of kind 0 (+1 wPlayerForce) at hObjX..hObjYHi.
SpawnPickupForce:
	xor a, a
	jr SpawnPickupHealth.withKind

; Spawn a pickup of kind 1 (+3 wPlayerHealth) at hObjX..hObjYHi.
SpawnPickupHealth:
	ld a, $01
.withKind:
	ldh [hSpawnParam1], a
	jr SpawnPickup

; Spawn a pickup of kind 2 (+$10 BCD wPlayerAmmo) at hObjX..hObjYHi.
SpawnPickupAmmo:
	ld a, $02
	jr SpawnPickupHealth.withKind

; Entry 24 of ExtraSpawnTable. Spawn a pickup of kind 3 (fill wPlayerForce to $0a) at hObjX..hObjYHi.
.full:
	ld a, $03
	jr SpawnPickupHealth.withKind

; Unreferenced. Spawn a pickup at map cell (hSpawnCellX, hSpawnCellY) with kind C - $57.
.atCell:
	ld a, c
	sub a, $57
	ldh [hSpawnParam1], a
	ldh a, [hSpawnCellX]
	swap a
	ld b, a
	and a, $f0
	add a, $08
	ldh [hObjX], a
	ld a, b
	and a, $0f
	ldh [hObjXHi], a
	ldh a, [hSpawnCellY]
	swap a
	ld b, a
	and a, $f0
	add a, $08
	ldh [hObjY], a
	ld a, b
	and a, $0f
	ldh [hObjYHi], a

; Allocate and initialize a pickup object (TYPE_PICKUP, update list 3, UpdatePickup) at
; hObjX..hObjYHi with kind hSpawnParam1 and lifetime/timer hSpawnParam2.
SpawnPickup:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_PICKUP
	inc l
	ld [hl], PICKUP_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList3)
	inc l
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	xor a, a
	ld [hl+], a
	ld a, l
	add a, $0c
	ld l, a
	ldh a, [hSpawnParam1]
	ld [hl+], a
	ldh a, [hSpawnParam2]
	ld [hl], a
	ret

; Unreferenced. Three colors, each red, blue, green, the same bytes as BattleDroidPalette.
PickupUnusedPalette:
	db $0a, $09, $08
	db $1e, $1e, $1c
	db $16, $15, $13

; State jump table for UpdatePickup, indexed by even hObjState ($00, $02).
PickupStates:
	dw InitPickup
	dw CheckPickup
	ASSERT @ - PickupStates == PICKUP_WAIT + 2

; Animation frame sequence for pickups (frames 0..15, $ff loops).
PickupFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07
	db $08, $09, $0a, $0b, $0c, $0d, $0e, $0f, $ff

; Update pickup object DE (TYPE_PICKUP). Copies 23 bytes into HRAM, dispatches
; PickupStates[hObjState], counts down lifetime hObjCountdown (deactivating at 0 and
; blinking when < $20), queues the sprite with attr $0d, and writes fields back.
UpdatePickup:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hPickupKind
	load_fields hObjCountdown, hObjPushRadius
	ld hl, .afterState
	push hl
	ldh a, [hObjState]
	add a, LOW(PickupStates)
	ld l, a
	ld h, HIGH(PickupStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.afterState:
	ldh a, [hObjCountdown]
	or a, a
	jr z, .draw
	dec a
	ldh [hObjCountdown], a
	jr nz, .checkBlink
	ldh [hObjList], a
	jr .writeBack

.checkBlink:
	cp a, $20
	jr nc, .draw
	and a, $07
	cp a, $04
	jr c, .writeBack
.draw:
	ld a, $0d
	call QueueCurrentFrameWithAttributes
.writeBack:
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hPickupKind
	save_fields hObjCountdown, hObjPushRadius
	ret

; TYPE_PICKUP. Choose the animation by pickup kind in hPickupKind and stagger its start.
InitPickup:
	xor a, a
	ldh [hObjVar2], a
	ldh [hObjVar1], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjAngle], a
	ld a, $08
	ldh [hObjPushRadius], a
	ld a, PICKUP_WAIT
	ldh [hObjState], a
	ldh a, [hPickupKind]
	or a, a
	jr z, .force
	dec a
	jr z, .health
	dec a
	jr z, .ammo
	ld a, LOW(SpriteAnimList31 + 9)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList31 + 9)
	ldh [hObjAnimHi], a
	jr .start
.ammo:
	ld a, LOW(SpriteAnimList31 + 6)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList31 + 6)
	ldh [hObjAnimHi], a
	jr .start
.health:
	ld a, LOW(SpriteAnimList31)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList31)
	ldh [hObjAnimHi], a
	jr .start
.force:
	ld a, LOW(SpriteAnimList31 + 3)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList31 + 3)
	ldh [hObjAnimHi], a
.start:
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [PickupFrames]
	ldh [hObjFrame], a
	call Random
	and a, $0f
	ldh [hObjAnimPos], a
	ret

; Animate at half speed. On contact restore Force or health, or add ten ammo in BCD.
; It cannot be collected while its countdown is $41 or more.
CheckPickup:
	ld hl, $0080 ; constant, animation rate
	ld de, PickupFrames
	call AdvanceAnimFrame
	ldh a, [hObjCountdown]
	cp a, $41
	ret nc
	ld b, $08
	call CheckObjHitPlayer
	ret nc
	ldh a, [hPickupKind]
	or a, a
	jr z, .force
	dec a
	jr z, .health
	dec a
	jr z, .ammo
	ld a, $14
	rst RstPlaySound
	ld a, $0a
	jr .limitForce
.ammo:
	ld a, [wPlayerAmmo]
	cp a, $99
	ret z
	add a, $0a
	daa
	jr nc, .storeAmmo
	ld a, $99
.storeAmmo:
	ld [wPlayerAmmo], a
	ld a, $4f
	rst RstPlaySound
	call UpdateHudAmmo
	jr .collected
.health:
	ld a, [wPlayerHealth]
	cp a, $0a
	ret z
	add a, $03
	cp a, $0a
	jr c, .storeHealth
	ld a, $0a
.storeHealth:
	ld [wPlayerHealth], a
	ld a, $11
	rst RstPlaySound
	call UpdateHudHealthBar
	jr .collected
.force:
	ld a, [wPlayerForce]
	cp a, $0a
	ret z
	ld a, $13
	rst RstPlaySound
	ld a, [wPlayerForce]
	inc a
.limitForce:
	cp a, $0a
	jr c, .storeForce
	ld a, $0a
.storeForce:
	ld [wPlayerForce], a
	call UpdateHudForceBar
.collected:
	ld a, [wExitFadePending]
	and a, a
	jr nz, .remove
	ld a, [wPaletteFade]
	cp a, $31
	jr nc, .remove
	ld a, $ff
	ld [wPaletteFadeApplied], a
	ld a, $31
	ld [wPaletteFadeTarget], a
	ld [wPaletteFade], a
	ld a, $ff
	ld [wPaletteFadeApplied], a
	ld a, $00
	ld [wPaletteFadeStepFrac], a
	ld a, $02
	ld [wPaletteFadeStep], a
	ld a, $21
	ld [wPaletteFadeTarget], a
.remove:
	xor a, a
	ldh [hObjList], a
	ldh a, [hObjCountdown]
	or a, a
	call z, RecordMapObjectRemoval
	ret
