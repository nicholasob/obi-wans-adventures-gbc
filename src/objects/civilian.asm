; Spawn a captive civilian in list seven. Its captors are the objects of list hSpawnParam3. It leaves by waypoint hSpawnParam1 at speed hSpawnParam2.
SpawnCivilian:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_CIVILIAN
	inc l
	ld [hl], CIVILIAN_INIT
	inc l
	ld [hl], LOW(wObjectUpdateList2)
	inc l
	call AddObjectToList7
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	ld a, l
	add a, $12
	ld l, a
	ldh a, [hSpawnParam1]
	ld [hl+], a
	ldh a, [hSpawnParam2]
	ld [hl+], a
	xor a, a
	ld [hl+], a
	ldh a, [hSpawnParam3]
	ld [hl+], a
	ld hl, CivilianPalette
	ld de, wCivilianPalette
	jp AllocSpritePalette

; Three red, blue, green triples for the civilian's robe.
CivilianPalette:
	db 1, 4, 2
	db 9, 22, 11
	db 5, 13, 6

; State offsets in steps of two select a handler returning to the frame queue.
CivilianStates:
	dw InitCivilian
	dw CivilianWait
	dw CivilianWalk
	dw DamageCivilian
	dw CivilianRecoil
	dw CivilianDeath
	ASSERT @ - CivilianStates == CIVILIAN_DIE + 2

; Walking animation, terminated by $ff.
CivilianWalkFrames:
	db 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, $ff

; Waiting animation, terminated by $ff.
CivilianIdleFrames:
	db 0, $ff

; Hit animation, terminated by $ff.
CivilianHitFrames:
	db 0, 1, 2, 3, $ff

; Death animation, terminated by $ff.
CivilianDeathFrames:
	db 0, 1, 2, 3, 4, 5, 6, 7, $ff

; Dispatch the civilian at DE, queue its frame and write back the object fields.
UpdateCivilian:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	load_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	load_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	load_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	load_fields hObjSpeed, hObjSteerTimer, hObjZFrac, hObjVar1, hObjVar2, hObjVar3
	ld a, [wCivilianPalette]
	ldh [hObjAttr], a
	call CheckPlayerInRange
	ldh [hPlayerDist], a
	call DirectionFromQuadrantVector
	ldh [hPlayerAngle], a
	ld hl, .draw
	push hl
	ldh a, [hObjState]
	add a, LOW(CivilianStates)
	ld l, a
	ld h, HIGH(CivilianStates)
	ld a, [hl+]
	ld h, [hl]
	ld l, a
	jp hl
.draw:
	call QueueCurrentFrame
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hObjZ
	save_fields hObjXFrac, hObjYFrac, hObjVelX, hObjVelXHi, hObjVelY, hObjVelYHi
	save_fields hObjPushRadius, hObjPrev, hObjPrevHi, hObjNext, hObjNextHi
	save_fields hObjFrame, hObjAnim, hObjAnimHi, hObjAnimFrac, hObjAnimPos, hObjAngle, hObjWaypoint
	save_fields hObjSpeed, hObjSteerTimer, hObjZFrac, hObjVar1, hObjVar2, hObjVar3
	ret

; Clear motion, set six health and begin waiting.
InitCivilian:
	xor a, a
	ldh [hObjVar2], a
	ldh [hObjVar1], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ldh [hObjAngle], a
	ld a, $03
	ldh [hObjPushRadius], a
	ld a, $06
	ldh [hObjVar3], a ; health
.wait:
	ld a, CIVILIAN_WAIT
	ldh [hObjState], a
	ld a, LOW(SpriteAnimList42)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList42)
	ldh [hObjAnimHi], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [CivilianIdleFrames]
	ldh [hObjFrame], a
	ret

; Wait until all captors are gone, then count the civilian as freed and walk away. From six on the count goes to room counter zero.
CivilianWait:
	call CheckCivilianHit
	ret nc
	ld hl, $0080 ; constant, half frame
	ld de, CivilianIdleFrames
	call AdvanceAnimFrame
	; This object uses the height fraction field for the list number.
	ldh a, [hObjZFrac]
	add a, a
	add a, LOW(wObjectLists + 1)
	ld l, a
	ld h, HIGH(wObjectLists)
	ld a, [hl]
	or a, a
	ret nz
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [CivilianWalkFrames]
	ldh [hObjFrame], a
	call RecordMapObjectRemoval
	ld hl, wCiviliansFreed
	inc [hl]
	ld a, [hl]
	cp a, $06
	jr c, .startWalking
	ld [wRoomCounters], a
.startWalking:
	ld a, CIVILIAN_WALK
	ldh [hObjState], a
	ld b, $4e
	jp SetDirectionAnim8

; Follow the path, scaling animation by speed. Unlink at the final waypoint.
CivilianWalk:
	call FollowWaypoint
	ldh a, [hObjWaypoint]
	inc a
	jr nz, .move
	call RemoveObjectFromList
	xor a, a
	ldh [hObjList], a
	ret
.move:
	call MoveObjectXYNoCollide
	call GetObjectSpeed
	cp a, $02
	jr nc, .animate
	xor a, a
	ldh [hObjFrame], a
	ret
.animate:
	add a, a
	add a, a
	add a, a
	ld l, a
	ld h, $00
	push hl
	call UpdateObjectAngle
	ld b, $4e
	call SetDirectionAnim8
	pop hl
	ld de, CivilianWalkFrames
	jp AdvanceAnimFrame

; Return carry if unharmed. Otherwise consume the hit and start recoil or death.
CheckCivilianHit:
	ld b, $03
	call CheckBoltListHit
	jr c, .boltHit
	ld b, $05
	call CheckPlayerAttackHit
	ret c
	call DamageCivilian
	or a, a
	ret
.boltHit:
	dec l
	dec l
	ld [hl], BOLT_REMOVE
	call DamageCivilian
	or a, a
	ret

; Start recoil, emit a spark and unlink on the sixth hit.
DamageCivilian:
	ld a, CIVILIAN_RECOIL
	ldh [hObjState], a
	ld b, $52
	call SetDirectionAnim8
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [CivilianHitFrames]
	ldh [hObjFrame], a
	ld b, $0a
	call SpawnHitSparkOffset
	ldh a, [hObjVar3]
	dec a
	ldh [hObjVar3], a
	jr z, BeginCivilianDeath
	ret

; Allow further hits while recoiling, then resume waiting.
CivilianRecoil:
	call CheckCivilianHit
	ret nc
	ld hl, $0040 ; constant, quarter frame
	ld de, CivilianHitFrames
	call AdvanceAnimFrame
	ret c
	jp InitCivilian.wait

; Unlink the civilian and start its final animation with fixed attributes.
BeginCivilianDeath:
	ld a, CIVILIAN_DIE
	ldh [hObjState], a
	call RemoveObjectFromList
	call RecordMapObjectRemoval
	ld a, LOW(SpriteAnimList22 + 8 * 3)
	ldh [hObjAnim], a
	ld a, HIGH(SpriteAnimList22 + 8 * 3)
	ldh [hObjAnimHi], a
	ld a, $0d
	ldh [hObjAttr], a
	xor a, a
	ldh [hObjAnimPos], a
	ldh [hObjAnimFrac], a
	ld a, [CivilianDeathFrames]
	ldh [hObjFrame], a
	ret

; Retire after the last frame. The third civilian killed starts a fade to CiviliansKilledState, game state GAME_CIVILIANS_KILLED.
CivilianDeath:
	ld a, $0d
	ldh [hObjAttr], a
	ld hl, $0080 ; constant, half frame
	ld de, CivilianDeathFrames
	call AdvanceAnimFrame
	ret c
	xor a, a
	ldh [hObjList], a
	ld hl, wCiviliansKilled
	inc [hl]
	ld a, [hl]
	cp a, $03
	ret c
	ld a, GAME_CIVILIANS_KILLED
	ld [wGameState], a
	ld a, $02
	ld [wExitFadePending], a
	ld a, $ff
	ld [wPaletteFadeApplied], a
	ld a, $00
	ld [wPaletteFadeStepFrac], a
	ld a, $04
	ld [wPaletteFadeStep], a
	ld a, $40
	ld [wPaletteFadeTarget], a
	ret
