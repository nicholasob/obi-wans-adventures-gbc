; Unreferenced. Spawn TYPE_TRACKING_TURRET at the current XY in list hSpawnParam3 and allocate its palette.
SpawnTrackingTurret:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_TRACKING_TURRET
	inc l
	ld [hl], TRACKING_TURRET_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	ldh a, [hSpawnParam3]
	call AddObjectToList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	ld hl, TrackingTurretPalette
	ld de, wTurretPalette
	jp AllocSpritePalette

; Three colors for the tracking turret, each red, blue, green.
TrackingTurretPalette:
	db $09, $09, $09
	db $12, $11, $0f
	db $16, $16, $15

; Seven handler pointers indexed by even state, including the damage entry.
TrackingTurretStates:
	dw InitTrackingTurret
	dw TrackTurretTarget
	dw CheckTurretShot
	dw FireTrackingTurret
	dw DamageTrackingTurret
	dw RecoverTrackingTurret
	dw FinishTrackingTurret
	ASSERT @ - TrackingTurretStates == TRACKING_TURRET_FINISH + 2

; Firing frames terminated by $ff. The pair of bolts leaves at position 3.
TrackingTurretShotFrames:
	db $00, $00, $00, $01, $00, $ff

; Eight destruction frames followed by $ff.
TrackingTurretDeathFrames:
	db $00, $01, $02, $03, $04, $05, $06, $07, $ff

; Single frame held during hit recovery, then $ff.
TrackingTurretHitFrames:
	db $00, $ff

; Load the turret at DE, dispatch its state and save it after queuing the sprite.
UpdateTrackingTurret:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjVar1
	load_fields hObjVar2, hObjVar3
	ld hl, .draw
	push hl
	ldh a, [hObjState]
	add a, LOW(TrackingTurretStates)
	ld l, a
	ld h, HIGH(TrackingTurretStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.draw:
	ld a, [wTurretPalette]
	ldh [hObjAttr], a
	call QueueCurrentFrame
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjVar1
	save_fields hObjVar2, hObjVar3
	ret

; Start with six hits remaining and enter tracking mode.
InitTrackingTurret:
	ld a, $06
	ldh [hObjVar3], a
	ld a, $08
	ldh [hObjPushRadius], a

; Select the directional sprite and resume tracking.
ResetTurretAim:
	ld b, $40
	call SetDirectionAnim16
	ld a, $01
	ldh [hObjFrame], a
	ld a, TRACKING_TURRET_TRACK
	ldh [hObjState], a

; Check hits and range, then turn one step along the shorter arc toward the player.
TrackTurretTarget:
	call CheckTurretDamage
	ret nc
	call TickTurretDelay
	ret nz
	call CheckTurretRange
	ret c
	call CheckTurretAlignment
	jp nc, DelayTurretShot
	ld c, a
	sub a, b
	and a, $1f
	cp a, $10
	jr c, .decrement
	inc c
	inc c
.decrement:
	dec c
	ld a, c
	and a, $1f
	ldh [hObjAngle], a
	ld b, $40
	call SetDirectionAnim16
	ld a, $01
	ldh [hObjVar2], a
	ret

; Compute desired direction B and return carry if it differs from current direction A.
CheckTurretAlignment:
	call DirectionFromQuadrantVector
	xor a, $10
	ld b, a
	ldh a, [hObjAngle]
	cp a, b
	ret z
	scf
	ret

; Test the player against range $80 and prepare the direction vector.
CheckTurretRange:
	ld b, $80
	jp CheckPlayerInRange

; Wait ten ticks before checking the line of fire.
DelayTurretShot:
	ld a, TRACKING_TURRET_CHECK_SHOT
	ldh [hObjState], a
	ld a, $0a
	ldh [hObjVar2], a
	ret

; Two signed (X,Y) muzzle offsets for each of 16 directions.
TrackingTurretMuzzles:
	db $fd, $0c, $03, $0c
	db $03, $0c, $09, $0a
	db $09, $0b, $0c, $08
	db $0e, $03, $0c, $07
	db $0d, $00, $0d, $03
	db $0b, $fd, $0d, $00
	db $08, $fb, $0b, $fd
	db $04, $f9, $08, $fa
	db $fe, $f9, $03, $f9
	db $fa, $fa, $fe, $f9
	db $f6, $fc, $f9, $fa
	db $f4, $00, $f6, $fd
	db $f4, $00, $f4, $03
	db $f3, $03, $f5, $07
	db $f5, $08, $f8, $0b
	db $fe, $0c, $f8, $0b

; Recheck alignment and that no ally stands in the line of fire after the delay before starting the firing animation.
CheckTurretShot:
	call CheckTurretDamage
	ret nc
	call TickTurretDelay
	ret nz
	call CheckTurretRange
	jp c, ResetTurretAim
	call CheckTurretAlignment
	jp c, ResetTurretAim
	call FindVisibleLinkedObject
	ret c
	ld a, TRACKING_TURRET_FIRE
	ldh [hObjState], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [TrackingTurretShotFrames]
	ldh [hObjFrame], a
	ret

; Advance the firing animation and spawn two bolts at height Z + 3.
FireTrackingTurret:
	call CheckTurretDamage
	ret nc
	ld hl, $0100 ; constant, one frame per tick
	ld de, TrackingTurretShotFrames
	call AdvanceAnimFrame
	jp nc, ResetTurretAim
	ldh a, [hObjAnimPos]
	cp a, $03
	ret nz
	ldh a, [hObjAngle]
	inc a
	rra
	and a, $0f
	add a, a
	add a, a
	add a, LOW(TrackingTurretMuzzles)
	ld h, HIGH(TrackingTurretMuzzles)
	jr nc, .offsets
	inc h
.offsets:
	ld l, a
	call ReadMuzzleOffset
	push hl
	ldh a, [hObjZ]
	add a, $03
	ldh [hSpawnZ], a
	ldh a, [hObjAngle]
	ldh [hSpawnAngle], a
	ld c, $0e
	call SpawnAngledBolt
	pop hl
	call ReadMuzzleOffset
	ld c, $0e
	call SpawnAngledBolt
	ld a, $05
	rst RstPlaySound
	ret

; Add the signed X,Y pair at HL to the current object position in hSpawnX/Y. Advance HL twice.
ReadMuzzleOffset:
	ld a, [hl+]
	ld e, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjX]
	add a, e
	ldh [hSpawnX], a
	ldh a, [hObjXHi]
	adc a, d
	ldh [hSpawnXHi], a
	ld a, [hl+]
	ld e, a
	rla
	sbc a, a
	ld d, a
	ldh a, [hObjY]
	add a, e
	ldh [hSpawnY], a
	ldh a, [hObjYHi]
	adc a, d
	ldh [hSpawnYHi], a
	ret

; Count down hObjVar2 without wrapping. Return Z when ready.
TickTurretDelay:
	ldh a, [hObjVar2]
	or a, a
	ret z
	dec a
	ldh [hObjVar2], a
	ret

; Return carry if untouched. Mark a colliding bolt spent and handle bolt or melee damage.
CheckTurretDamage:
	ld b, $08
	call CheckBoltListHit
	jr c, .bolt
	ld b, $0a
	call CheckPlayerAttackHit
	ret c
	call DamageTrackingTurret
	or a, a
	ret
.bolt:
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	call DamageTrackingTurret
	or a, a
	ret

; Spark on impact and take one hit, switching to destruction on the sixth.
DamageTrackingTurret:
	ld a, TRACKING_TURRET_RECOVER
	ldh [hObjState], a
	ld b, $02
	call SpawnHitSparkOffset
	ldh a, [hObjVar3]
	dec a
	ldh [hObjVar3], a
	jr z, DestroyTrackingTurret
	ret

; Wait out the hit frame unless struck again.
RecoverTrackingTurret:
	call CheckTurretDamage
	ret nc
	ld hl, $0040 ; constant, quarter frame per tick
	ld de, TrackingTurretHitFrames
	call AdvanceAnimFrame
	ret c
	jp ResetTurretAim

; Unlink the turret and select its destruction sequence.
DestroyTrackingTurret:
	ld a, TRACKING_TURRET_FINISH
	ldh [hObjState], a
	call RemoveObjectFromList
	ld hl, SpriteAnimList22 + 8 * 3
	ld a, l
	ldh [hObjAnim], a
	ld a, h
	ldh [hObjAnimHi], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [TrackingTurretDeathFrames]
	ldh [hObjFrame], a
	ret

; Clear the update list when the destruction animation ends.
FinishTrackingTurret:
	ld hl, $0080 ; constant, half frame per tick
	ld de, TrackingTurretDeathFrames
	call AdvanceAnimFrame
	push af
	pop af
	ret c
	xor a, a
	ldh [hObjList], a
	ret
