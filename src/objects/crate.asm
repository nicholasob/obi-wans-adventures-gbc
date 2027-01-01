; Spawn TYPE_CRATE (crate) on update list 2 at (hObjX, hObjY) and allocate its sprite palette
; at wCratePalette. Entry $0b of ExtraSpawnTable.
SpawnCrate:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_CRATE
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
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld [hl+], a
	ld a, $08
	ld [hl+], a
	xor a, a
	inc l
	inc l
	inc l
	inc l
	ld [hl+], a
	ld a, LOW(SpriteAnimList32Mid + 3)
	ld [hl+], a
	ld a, HIGH(SpriteAnimList32Mid + 3)
	ld [hl+], a
	ld hl, CratePalette
	ld de, wCratePalette
	jp AllocSpritePalette

; Sprite colors 1 to 3 of the crate for AllocSpritePalette: red, blue and green of each.
CratePalette:
	db $00, $05, $04, $15, $15, $14, $0f, $0f, $0c

; Update routine for TYPE_CRATE (crate). Copies 25 bytes to HRAM,
; checks projectile hits (radius 8), draws sprite using hObjAnim:hObjAnimHi, and
; registers as an aim target when on screen. Nonzero state runs defeat animation.
UpdateCrate:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ld b, $08
	call CheckBoltListHit
	jr nc, .noHit
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	ld b, $0a
	call SpawnHitSparkOffset
.noHit:
	ld a, [wCratePalette]
	ldh [hObjAttr], a
	ldh a, [hObjState]
	or a, a
	jp nz, UpdateCrateDestruction
	call QueueCurrentFrame
	call IsObjOnScreen
	jr nc, .writeBack
	ld b, $c8
	call CheckPlayerInRange
	ldh [hPlayerDist], a
	call DirectionFromQuadrantVector
	ldh [hPlayerAngle], a
	pop hl
	push hl
	call UpdateAimTarget
.writeBack:
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ret

; Frame-by-frame Z height offsets for UpdateCrateDestruction, terminated by $ff.
CrateBounceHeights:
	db $00, $00, $01, $01, $02, $02, $03, $03, $04, $04, $05, $05, $06, $06, $07, $07
	db $08, $08, $09, $09, $09, $0a, $0a, $0a, $0a, $09, $09, $09, $08, $08, $07, $07
	db $07, $06, $06, $06, $06, $07, $07, $07, $08, $08, $09, $09, $09, $0a, $0a, $0a
	db $0a, $09, $09, $09, $08, $08, $07, $07, $07, $08, $08, $09, $09, $08, $08, $07
	db $07, $08, $09, $08, $ff

; A Force push sets bit 7 of the state of the locked target, here the crate. It rises and bursts. Bolts only make sparks. Steps hObjZ through CrateBounceHeights
; while drawing its shadow (frame 4 of the first descriptor of SpriteAnimList32Mid) and the crate (the second one). At $ff, sets
; wPlayerState = PLAYER_WALK, removes the object, records map removal, and plays explosion SFX.
UpdateCrateDestruction:
	dec a
	jr z, .animate
	ld a, $ff
	ldh [hObjAnimPos], a
	ld a, $01
	ldh [hObjState], a
.animate:
	ld de, SpriteAnimList32Mid
	xor a, a
	ldh [hObjZ], a
	ld a, $04
	call QueueWorldFrame
	ld de, SpriteAnimList32Mid + 3
	ldh a, [hObjAnimPos]
	inc a
	ldh [hObjAnimPos], a
	add a, LOW(CrateBounceHeights)
	ld l, a
	ld h, HIGH(CrateBounceHeights)
	ld a, [hl]
	cp a, $ff
	jr nz, .drawBody
	ld a, PLAYER_WALK
	ld [wPlayerState], a
	call RemoveObjectFromList
	call RecordMapObjectRemoval
	jp SpawnExplosionSfx

.drawBody:
	ldh [hObjZ], a
	xor a, a
	call QueueWorldFrame
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle
	ret
