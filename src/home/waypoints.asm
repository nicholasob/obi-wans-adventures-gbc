; Steer the current object toward its active waypoint (hObjWaypoint, $ff = none) in the
; level waypoint table (wWaypointBank:wWaypointPtr, 6-byte entries: [param, x16, y16, next]).
; Advances to the next waypoint when within a 9x9 box, or refreshes velocity
; every 10 frames via hObjSteerTimer.
FollowWaypoint:
	ldh a, [hObjWaypoint]
	inc a
	ret z
	ld a, $01
	ldh [hWaypointAhead], a
	ldh a, [hRomBank]
	push af
	ld a, [wWaypointBank]
	set_rom_bank
	call GetCurWaypointPtr
	ld a, [hl+]
	ldh [hWaypointParam], a
	ldh a, [hObjX]
	sub a, $04
	ld c, a
	ldh a, [hObjXHi]
	sbc a, $00
	ld b, a
	push hl
	ld a, [hl+]
	sub a, c
	ld c, a
	ld a, [hl+]
	sbc a, b
	jr nz, .notReached
	ld a, c
	cp a, $09
	jr nc, .notReached
	ldh a, [hObjY]
	sub a, $04
	ld e, a
	ldh a, [hObjYHi]
	sbc a, $00
	ld d, a
	ld a, [hl+]
	sub a, e
	ld e, a
	ld a, [hl+]
	sbc a, d
	jr nz, .notReached
	ld a, e
	cp a, $09
	jr nc, .notReached
	pop de
	jr AdvanceWaypoint

.notReached:
	ldh a, [hObjSteerTimer]
	or a, a
	jr z, .resteer
	dec a
	ldh [hObjSteerTimer], a
	pop hl
	pop af
	set_rom_bank
	ret

.resteer:
	pop hl
	jr AdvanceWaypoint.computeVel

; Unreferenced. Immediately advance the current object to its waypoint's next link.
ForceNextWaypoint:
	ldh a, [hRomBank]
	push af
	ld a, [wWaypointBank]
	set_rom_bank
	call GetCurWaypointPtr
	ld de, $0005
	add hl, de

; Switch hObjWaypoint to the waypoint ID at [HL] (stopping if $ff), record 2 * hWaypointParam,
; the parameter of the waypoint just reached, in wWaypointParam, and compute scaled velocity (hObjVelX:hObjVelXHi, hObjVelY:hObjVelYHi) toward the new node.
; Expects the caller's saved hRomBank on the stack.
AdvanceWaypoint:
	xor a, a
	ldh [hWaypointAhead], a
	ld a, [hl]
	ldh [hObjWaypoint], a
	cp a, $ff
	jr z, .done
	call GetWaypointPtr
	ldh a, [hWaypointParam]
	add a, a
	ld [wWaypointParam], a
	inc hl
.computeVel:
	call CalcVectorToPoint
	call CalcUnitVector
	ldh a, [hObjSpeed]
	cp a, $80
	jr c, .storeVel
	add hl, hl
	sla e
	rl d
	cp a, $c0
	jr c, .storeVel
	add hl, hl
	sla e
	rl d
.storeVel:
	ld a, l
	ldh [hObjVelY], a
	ld a, h
	ldh [hObjVelYHi], a
	ld a, e
	ldh [hObjVelX], a
	ld a, d
	ldh [hObjVelXHi], a
	ld a, $0a
	ldh [hObjSteerTimer], a
.done:
	pop af
	set_rom_bank
	ret

; Set the current object's velocity (hObjVelX:hObjVelXHi, hObjVelY:hObjVelYHi) toward the player using
; the cached vector (hPlayerDx to hPlayerQuad, hPlayerDist) and speed tier hObjSpeed (<$80 1x, <$c0 2x, 4x).
SteerTowardPlayer:
	ld a, [hPlayerDx]
	ld l, a
	ld a, [hPlayerDxHi]
	ld h, a
	ld a, [hPlayerDy]
	ld e, a
	ld a, [hPlayerDyHi]
	ld d, a
	ld a, [hPlayerQuad]
	ld b, a
	ld a, [hPlayerDist]
	call CalcUnitVector
	ldh a, [hObjSpeed]
	cp a, $80
	jr c, .storeVel
	add hl, hl
	sla e
	rl d
	cp a, $c0
	jr c, .storeVel
	add hl, hl
	sla e
	rl d
.storeVel:
	ld a, l
	ldh [hObjVelY], a
	ld a, h
	ldh [hObjVelYHi], a
	ld a, e
	ldh [hObjVelX], a
	ld a, d
	ldh [hObjVelXHi], a
	ret

; Return HL pointing to the current object's waypoint entry (hObjWaypoint).
GetCurWaypointPtr:
	ldh a, [hObjWaypoint]

; Return HL = [wWaypointPtr:wWaypointPtrHi] + A * 6 in the mapped waypoint ROM bank.
GetWaypointPtr:
	add a, a
	ld d, a
	add a, a
	add a, d
	ld d, a
	ld a, [wWaypointPtr]
	add a, d
	ld l, a
	ld a, [wWaypointPtrHi]
	adc a, $00
	ld h, a
	ret
