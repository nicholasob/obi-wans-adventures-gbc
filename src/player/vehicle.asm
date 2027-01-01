DEF TankSprites EQUS "SpriteAnimList11 + 16 * 3"

; Enter the vehicle intro state (PLAYER_VEHICLE_WAYPOINT) of level 4, zeroing frame and velocity.
PlayerEnterVehicleIntro:
	ld a, PLAYER_VEHICLE_WAYPOINT
	ldh [hObjState], a
	xor a, a
	ldh [hObjFrame], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a

; State PLAYER_VEHICLE_WAYPOINT: autopilot vehicle along waypoint; enter playable state PLAYER_VEHICLE on arrival.
PlayerStateVehicleWaypoint:
	call MoveObjectXYNoCollide
	call FollowWaypoint
	ldh a, [hWaypointAhead]
	or a, a
	jr z, .arrived
	call UpdateObjectAngle
	ld b, $16 ; constant, vehicle sprite set ID
	jp SetDirectionAnim16

.arrived:
	ld a, PLAYER_VEHICLE
	ldh [hObjState], a
	xor a, a
	ldh [hObjFrame], a
	ld [wVehicleFireCooldown], a

; State PLAYER_VEHICLE: playable vehicle (level 4). Left/Right steer angle using hObjZFrac as
; sub-angle accumulator; Up accelerates; A fires twin blasters or Force push; Select
; toggles wPlayerWeapon between WEAPON_BLASTER and WEAPON_FORCE. Modulates looping engine SFX ($32, handle in wVehicleSfxHandle).
PlayerStateVehicle:
	ld a, [wVehicleFireCooldown]
	or a, a
	jr z, .physics
	dec a
	ld [wVehicleFireCooldown], a
.physics:
	call ApplyDragBothEighth
	call MovePlayerWithViewClamp
	call CheckPlayerGroundTiles
	ld a, [wJoypadPressed]
	bit B_PAD_A, a
	jr z, .checkSelect
	ld a, [wPlayerWeapon]
	or a, a
	jr nz, .useForce
	call FireVehicleBolts
	jr .checkSelect

.useForce:
	ldh a, [hObjAngle]
	push af
	call StartForcePush
	pop af
	ldh [hObjAngle], a
	ld a, PLAYER_VEHICLE
	ldh [hObjState], a
	xor a, a
	ldh [hObjFrame], a
.checkSelect:
	ld a, [wJoypadPressed]
	bit B_PAD_SELECT, a
	jr z, .checkTurn
	ld a, [wPlayerWeapon]
	inc a
	cp a, WEAPON_COUNT
	jr nz, .noWrap
	xor a, a
.noWrap:
	cp a, WEAPON_SABER ; not in the vehicle
	jr nz, .storeWeapon
	inc a
.storeWeapon:
	ld [wPlayerWeapon], a
	call UpdateHudWeaponIcon
.checkTurn:
	ld a, [wJoypadHeld]
	ld b, a
	bit B_PAD_LEFT, b
	jr z, .checkRight
	ldh a, [hObjZFrac]
	add a, $80
	ldh [hObjZFrac], a
	ldh a, [hObjAngle]
	adc a, $00
	and a, $1f
	ldh [hObjAngle], a
.checkRight:
	bit B_PAD_RIGHT, b
	jr z, .checkThrust
	ldh a, [hObjZFrac]
	sub a, $80
	ldh [hObjZFrac], a
	ldh a, [hObjAngle]
	sbc a, $00
	and a, $1f
	ldh [hObjAngle], a
.checkThrust:
	ld a, b
	and a, PAD_UP
	jr z, .updateSound
	; One signed 8.8 X,Y acceleration of length one half per angle.
	ldh a, [hObjAngle]
	add a, a
	add a, a
	add a, LOW(PlayerAttackAcceleration)
	ld l, a
	ld h, HIGH(PlayerAttackAcceleration)
	jr nc, .noCarry
	inc h
.noCarry:
	ldh a, [hObjVelX]
	add a, [hl]
	inc l
	ldh [hObjVelX], a
	ldh a, [hObjVelXHi]
	adc a, [hl]
	inc l
	ldh [hObjVelXHi], a
	ldh a, [hObjVelY]
	add a, [hl]
	inc l
	ldh [hObjVelY], a
	ldh a, [hObjVelYHi]
	adc a, [hl]
	ldh [hObjVelYHi], a
.updateSound:
	call GetObjectSpeed
	ld c, a
	ld a, [wVehicleSfxHandle]
	or a, a
	jr z, .startSound
	ld b, a
	push bc
	call FindActiveSoundEffect
	pop bc
	jr z, .startSound
	ld a, c
	srl a
	add a, $24
	cp a, $3c
	jr c, .setPitch
	ld a, $3c
.setPitch:
	ld d, a
	ld e, $00
	call SetSoundEffectPitch
	jr SelectVehicleFrame

.startSound:
	ld a, $32
	rst RstPlaySound
	ld a, b
	ld [wVehicleSfxHandle], a
	jr SelectVehicleFrame

.stopSound: ; Unreferenced cleanup stub; falls through to SelectVehicleFrame.
	ld a, [wVehicleSfxHandle]
	or a, a
	jr z, SelectVehicleFrame
	call ReleaseSoundEffect
	xor a, a
	ld [wVehicleSfxHandle], a

; Select the vehicle sprite from group $16 and the current object angle.
SelectVehicleFrame:
	ld b, $16
	jp SetDirectionAnim16

; Level 7 ends in the stolen tank: room entry 31 behind exit $f6 starts here. Reset velocity, select the tank sprite, start the
; engine sound and go on with the waypoint update.
StartTankRoute:
	ld a, LOW(TankSprites)
	ldh [hObjAnim], a
	ld a, HIGH(TankSprites)
	ldh [hObjAnimHi], a
	ld a, PLAYER_TANK_ROUTE
	ldh [hObjState], a
	xor a, a
	ldh [hObjFrame], a
	ldh [hObjVelX], a
	ldh [hObjVelXHi], a
	ldh [hObjVelY], a
	ldh [hObjVelYHi], a
	ld [wPlayerWeapon], a
	ld a, BANK(VehicleRasterColors0)
	ld [wRasterPaletteHandler.loadColorBank + 1], a
	ld a, $2e
	rst RstPlaySound
	ld a, b
	ld [wVehicleSfxHandle], a

; Move without wall collision and follow the current waypoint. Ground marker $f4 ends the level.
UpdateTankRoute:
	call MoveObjectXYNoCollide
	call FollowWaypoint
	call GetGroundTileType
	ldh a, [hGroundCell]
	cp a, $f4
	ret nz
	jp CheckPlayerGroundTiles.exitLevel

; Queue two damage and set player knockback from the current object's angle unless the player is already in state PLAYER_KNOCKBACK_START or later.
DamagePlayerWithKnockback:
	ld a, [wPlayerState]
	cp a, PLAYER_KNOCKBACK_START
	ret nc
	push bc
	push hl
	call QueuePlayerDamage2
	ld a, PLAYER_KNOCKBACK_START
	ld [wPlayerState], a
	ld a, $0f
	ld [wKnockbackTimer], a
	ldh a, [hObjAngle]
	add a, LOW(SineTable)
	ld l, a
	ld h, HIGH(SineTable)
	jr nc, .readXComponent
	inc h
.readXComponent:
	ld b, [hl]
	xor a, a
	REPT 3
		sra b
		rra
	ENDR
	ld [wPlayerVelX], a
	ld a, b
	ld [wPlayerVelXHi], a
	ld a, l
	add a, $08
	and a, $1f
	add a, LOW(SineTable)
	ld l, a
	ld b, [hl]
	xor a, a
	REPT 3
		sra b
		rra
	ENDR
	ld [wPlayerVelY], a
	ld a, b
	ld [wPlayerVelYHi], a
	pop hl
	pop bc
	ret

; Return to the vehicle state and apply pending damage when vulnerable. Explode if health reaches zero.
ApplyVehicleDamage:
	ld a, PLAYER_VEHICLE
	ldh [hObjState], a
	ld a, [wPlayerInvulnTimer]
	or a, a
	ret nz
	ld b, $00
	call SpawnHitSparkOffset
	ld a, $19
	ld [wPlayerInvulnTimer], a
	ld a, [wPendingDamage]
	ld b, a
	xor a, a
	ld [wPendingDamage], a
	ld a, [wPlayerHealth]
	sub a, b
	jr z, .healthDepleted
	jr nc, .storeHealth
	xor a, a
.healthDepleted:
	ld [wPlayerHealth], a
	call UpdateHudHealthBar
	jp StartVehicleExplosion

.storeHealth:
	ld [wPlayerHealth], a
	jp UpdateHudHealthBar
