; Signed sine, 32 steps per turn, amplitude 127. Read with an angle plus offsets.
SineTable:
	db 0, 24, 48, 71, 90, 106, 118, 125, 127, 125, 118, 106, 90, 71, 48, 24
	db 0, -24, -48, -71, -90, -106, -118, -125, -127, -125, -118, -106, -90, -71, -48, -24

; Angle of a vector in 1/64 turns, 0 to 15, indexed by dy * 16 + dx. Read by DirectionFromQuadrantVector.
ArcTangentTable:
	db $00, $0f, $0f, $0f, $0f, $0f, $0f, $0f, $0f, $0f, $0f, $0f, $0f, $0f, $0f, $0f
	db $00, $08, $0b, $0c, $0d, $0d, $0e, $0e, $0e, $0e, $0e, $0f, $0f, $0f, $0f, $0f
	db $00, $04, $08, $0a, $0b, $0c, $0c, $0d, $0d, $0d, $0d, $0e, $0e, $0e, $0e, $0e
	db $00, $03, $05, $08, $09, $0a, $0b, $0b, $0c, $0c, $0d, $0d, $0d, $0d, $0d, $0d
	db $00, $02, $04, $06, $08, $09, $0a, $0a, $0b, $0b, $0c, $0c, $0c, $0c, $0d, $0d
	db $00, $02, $03, $05, $06, $08, $08, $09, $0a, $0a, $0b, $0b, $0b, $0c, $0c, $0c
	db $00, $01, $03, $04, $05, $07, $08, $08, $09, $0a, $0a, $0a, $0b, $0b, $0b, $0c
	db $00, $01, $02, $04, $05, $06, $07, $08, $08, $09, $09, $0a, $0a, $0a, $0b, $0b
	db $00, $01, $02, $03, $04, $05, $06, $07, $08, $08, $09, $09, $0a, $0a, $0a, $0a
	db $00, $01, $02, $03, $04, $05, $05, $06, $07, $08, $08, $09, $09, $09, $0a, $0a
	db $00, $01, $02, $02, $03, $04, $05, $06, $06, $07, $08, $08, $08, $09, $09, $0a
	db $00, $00, $01, $02, $03, $04, $05, $05, $06, $06, $07, $08, $08, $08, $09, $09
	db $00, $00, $01, $02, $03, $04, $04, $05, $05, $06, $07, $07, $08, $08, $08, $09
	db $00, $00, $01, $02, $03, $03, $04, $05, $05, $06, $06, $07, $07, $08, $08, $08
	db $00, $00, $01, $02, $02, $03, $04, $04, $05, $05, $06, $06, $07, $07, $08, $08
	db $00, $00, $01, $02, $02, $03, $03, $04, $04, $05, $05, $06, $06, $07, $07, $08

; Per object type: the routine that updates it. Read by DispatchObjectUpdate. The type byte of an object is the offset
; of its entry, three bytes each: the TYPE_ constants of src/states.inc, in the same order.
ObjectUpdateRoutines:
	farptr UpdatePlayer                 ; TYPE_PLAYER
	farptr UpdateTargetMarker           ; TYPE_TARGET_MARKER
	farptr UpdateBolt                   ; TYPE_BOLT
	farptr UpdateBattleDroid            ; TYPE_BATTLE_DROID
	farptr UpdateMeleeEnemy             ; TYPE_MELEE_ENEMY
	farptr UpdateHoverEnemy             ; TYPE_HOVER_ENEMY
	farptr UpdateStapDroid              ; TYPE_STAP_DROID
	farptr UpdateDroideka               ; TYPE_DROIDEKA
	farptr UpdateHitSpark               ; TYPE_HIT_SPARK
	farptr UpdateSwitchMapStamp         ; TYPE_SWITCH_STAMP
	farptr UpdateSwitch                 ; TYPE_SWITCH
	farptr UpdateMapAnim                ; TYPE_MAP_ANIM
	farptr UpdateSequenceSwitch         ; TYPE_SEQUENCE_SWITCH
	farptr UpdateFixedTurret            ; TYPE_FIXED_TURRET
	farptr UpdateTrackingTurret         ; TYPE_TRACKING_TURRET
	farptr LoopingSpriteUpdate          ; TYPE_LOOPING_SPRITE
	farptr UpdateTileScroller           ; TYPE_TILE_SCROLLER
	farptr UpdateRandomTiles            ; TYPE_RANDOM_TILES
	farptr UpdatePickup                 ; TYPE_PICKUP
	farptr UpdateFallingHazardEmitter   ; TYPE_HAZARD_EMITTER
	farptr UpdateBouncingFragment       ; TYPE_FALLING_FRAGMENT
	farptr UpdateFallingHazard          ; TYPE_FALLING_HAZARD
	farptr UpdateCrate                  ; TYPE_CRATE
	farptr UpdateRollingHazard          ; TYPE_ROLLING_HAZARD
	farptr UpdatePaletteCycle           ; TYPE_PALETTE_CYCLE
	farptr UpdateDestructibleTarget     ; TYPE_DESTRUCTIBLE_TARGET
	farptr UpdateFadeObject             ; TYPE_FADE
	farptr UpdateScanningTurret         ; TYPE_SCANNING_TURRET
	farptr UpdateCounterThreshold       ; TYPE_COUNTER_THRESHOLD
	farptr UpdateCounterGate            ; TYPE_COUNTER_GATE
	farptr UpdateEffect8Frame           ; TYPE_EFFECT_8_FRAMES
	farptr UpdateLiftedObject           ; TYPE_LIFTED_OBJECT
	farptr UpdateDuelist                ; TYPE_DUELIST
	farptr UpdateCivilian               ; TYPE_CIVILIAN
	farptr UpdateDuelingBoss            ; TYPE_BOSS
	farptr UpdateMine                   ; TYPE_MINE
	farptr UpdateBreakablePickup        ; TYPE_BREAKABLE_PICKUP
	farptr UpdateOrbitObject            ; TYPE_ORBIT_OBJECT
	farptr UpdateEffect5Frame           ; TYPE_EFFECT_5_FRAMES
	farptr UpdateAmbientSound           ; TYPE_AMBIENT_SOUND
	farptr UpdateMenuObject             ; TYPE_MENU
	farptr UpdateCounterSum             ; TYPE_COUNTER_SUM
	farptr UpdateLanguageMenu           ; TYPE_LANGUAGE_MENU
	farptr UpdateSinkingPlatform        ; TYPE_SINKING_PLATFORM
	farptr UpdateCollapsingFloor        ; TYPE_COLLAPSING_FLOOR
	farptr DrawStaticSprite             ; TYPE_STATIC_SPRITE
	ASSERT @ - ObjectUpdateRoutines == TYPE_STATIC_SPRITE + 3

; Address of each 32-byte object slot, then zeros up to the end of the bank.
ObjectSlotAddresses:
	FOR N, 54
		dw wObjects + N * $20
	ENDR
	ds 10
