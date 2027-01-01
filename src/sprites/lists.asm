; Page-aligned table of 43 pointers to far-pointer sprite animation lists.
; GetDirectionAnimPtr reads SpriteAnimTable[B/2] and adds A*3.
; Each far pointer targets a word table of frames in banks $33..$3b (plus one unreferenced $1b:$4000 stub);
; each frame starts with a sprite count, then (y, x, 2-byte tile source) per sprite
; (player animations also store a per-scanline OBJ0 raster palette span immediately before each frame).
SpriteAnimTable:
	dw SpriteAnimList00
	dw SpriteAnimList01
	dw SpriteAnimList02
	dw SpriteAnimList03
	dw SpriteAnimList04
	dw SpriteAnimList05
	dw SpriteAnimList06
	dw SpriteAnimList07
	dw SpriteAnimList08
	dw SpriteAnimList09
	dw SpriteAnimList10
	dw SpriteAnimList11
	dw SpriteAnimList12
	dw SpriteAnimList13
	dw SpriteAnimList14
	dw SpriteAnimList15
	dw SpriteAnimList16
	dw SpriteAnimList17
	dw SpriteAnimList18
	dw SpriteAnimList19
	dw SpriteAnimList20
	dw SpriteAnimList21
	dw SpriteAnimList22
	dw SpriteAnimList23
	dw SpriteAnimList24
	dw SpriteAnimList25
	dw SpriteAnimList26
	dw SpriteAnimList27
	dw SpriteAnimList28
	dw SpriteAnimList29
	dw SpriteAnimList30
	dw SpriteAnimList31
	dw SpriteAnimList32
	dw SpriteAnimList33
	dw SpriteAnimList34
	dw SpriteAnimList35
	dw SpriteAnimList36
	dw SpriteAnimList37
	dw SpriteAnimList38
	dw SpriteAnimList39
	dw SpriteAnimList40
	dw SpriteAnimList41
	dw SpriteAnimList42

; Sprite animation list 00 (table offset $00, 8 entries): unreferenced standing player idle (raster).
SpriteAnimList00:
	farptr PlayerStandIdleDir0
	farptr PlayerStandIdleDir1
	farptr PlayerStandIdleDir2
	farptr PlayerStandIdleDir3
	farptr PlayerStandIdleDir4
	farptr PlayerStandIdleDir5
	farptr PlayerStandIdleDir6
	farptr PlayerStandIdleDir7

; Sprite animation list 01 (table offset $02, 32 entries): player walk (0..15, raster) and saber overlay (16..31).
SpriteAnimList01:
	farptr PlayerWalkDir0
	farptr PlayerWalkDir1
	farptr PlayerWalkDir2
	farptr PlayerWalkDir3
	farptr PlayerWalkDir4
	farptr PlayerWalkDir5
	farptr PlayerWalkDir6
	farptr PlayerWalkDir7
	farptr PlayerWalkDir8
	farptr PlayerWalkDir9
	farptr PlayerWalkDir10
	farptr PlayerWalkDir11
	farptr PlayerWalkDir12
	farptr PlayerWalkDir13
	farptr PlayerWalkDir14
	farptr PlayerWalkDir15
	farptr PlayerWalkSaberDir0
	farptr PlayerWalkSaberDir1
	farptr PlayerWalkSaberDir2
	farptr PlayerWalkSaberDir3
	farptr PlayerWalkSaberDir4
	farptr PlayerWalkSaberDir5
	farptr PlayerWalkSaberDir6
	farptr PlayerWalkSaberDir7
	farptr PlayerWalkSaberDir8
	farptr PlayerWalkSaberDir9
	farptr PlayerWalkSaberDir10
	farptr PlayerWalkSaberDir11
	farptr PlayerWalkSaberDir12
	farptr PlayerWalkSaberDir13
	farptr PlayerWalkSaberDir14
	farptr PlayerWalkSaberDir15

; Sprite animation list 33 (table offset $42, 8 entries): dueling boss (Darth Maul) walk.
SpriteAnimList33:
	farptr DuelingBossWalkDir0
	farptr DuelingBossWalkDir1
	farptr DuelingBossWalkDir2
	farptr DuelingBossWalkDir3
	farptr DuelingBossWalkDir4
	farptr DuelingBossWalkDir5
	farptr DuelingBossWalkDir6
	farptr DuelingBossWalkDir7

; Sprite animation list 02 (table offset $04, 32 entries): player run (0..15, raster) and saber overlay (16..31; also boss walk companion).
SpriteAnimList02:
	farptr PlayerRunDir0
	farptr PlayerRunDir1
	farptr PlayerRunDir2
	farptr PlayerRunDir3
	farptr PlayerRunDir4
	farptr PlayerRunDir5
	farptr PlayerRunDir6
	farptr PlayerRunDir7
	farptr PlayerRunDir8
	farptr PlayerRunDir9
	farptr PlayerRunDir10
	farptr PlayerRunDir11
	farptr PlayerRunDir12
	farptr PlayerRunDir13
	farptr PlayerRunDir14
	farptr PlayerRunDir15
	farptr PlayerRunSaberDir0
	farptr PlayerRunSaberDir1
	farptr PlayerRunSaberDir2
	farptr PlayerRunSaberDir3
	farptr PlayerRunSaberDir4
	farptr PlayerRunSaberDir5
	farptr PlayerRunSaberDir6
	farptr PlayerRunSaberDir7
	farptr PlayerRunSaberDir8
	farptr PlayerRunSaberDir9
	farptr PlayerRunSaberDir10
	farptr PlayerRunSaberDir11
	farptr PlayerRunSaberDir12
	farptr PlayerRunSaberDir13
	farptr PlayerRunSaberDir14
	farptr PlayerRunSaberDir15

; Sprite animation list 34 (table offset $44, 8 entries): dueling boss (Darth Maul) strike.
SpriteAnimList34:
	farptr DuelingBossAttackDir0
	farptr DuelingBossAttackDir1
	farptr DuelingBossAttackDir2
	farptr DuelingBossAttackDir3
	farptr DuelingBossAttackDir4
	farptr DuelingBossAttackDir5
	farptr DuelingBossAttackDir6
	farptr DuelingBossAttackDir7

; Sprite animation list 03 (table offset $06, 16 entries): player saber attack (0..7, raster) and blade overlay (8..15; also boss attack companion).
SpriteAnimList03:
	farptr PlayerSaberAttackDir0
	farptr PlayerSaberAttackDir1
	farptr PlayerSaberAttackDir2
	farptr PlayerSaberAttackDir3
	farptr PlayerSaberAttackDir4
	farptr PlayerSaberAttackDir5
	farptr PlayerSaberAttackDir6
	farptr PlayerSaberAttackDir7
	farptr PlayerSaberAttackOverlayDir0
	farptr PlayerSaberAttackOverlayDir1
	farptr PlayerSaberAttackOverlayDir2
	farptr PlayerSaberAttackOverlayDir3
	farptr PlayerSaberAttackOverlayDir4
	farptr PlayerSaberAttackOverlayDir5
	farptr PlayerSaberAttackOverlayDir6
	farptr PlayerSaberAttackOverlayDir7

; Sprite animation list 35 (table offset $46, 8 entries): dueling boss (Darth Maul) hurt.
SpriteAnimList35:
	farptr DuelingBossHurtDir0
	farptr DuelingBossHurtDir1
	farptr DuelingBossHurtDir2
	farptr DuelingBossHurtDir3
	farptr DuelingBossHurtDir4
	farptr DuelingBossHurtDir5
	farptr DuelingBossHurtDir6
	farptr DuelingBossHurtDir7

; Sprite animation list 04 (table offset $08, 16 entries): player hurt/knockback (0..7, raster) and saber overlay (8..15; also boss hurt companion).
SpriteAnimList04:
	farptr PlayerHurtDir0
	farptr PlayerHurtDir1
	farptr PlayerHurtDir2
	farptr PlayerHurtDir3
	farptr PlayerHurtDir4
	farptr PlayerHurtDir5
	farptr PlayerHurtDir6
	farptr PlayerHurtDir7
	farptr PlayerHurtSaberDir0
	farptr PlayerHurtSaberDir1
	farptr PlayerHurtSaberDir2
	farptr PlayerHurtSaberDir3
	farptr PlayerHurtSaberDir4
	farptr PlayerHurtSaberDir5
	farptr PlayerHurtSaberDir6
	farptr PlayerHurtSaberDir7

; Sprite animation list 07 (table offset $0e, 32 entries): player jump/launched (0..15, raster) and saber overlay (16..31).
SpriteAnimList07:
	farptr PlayerJumpDir0
	farptr PlayerJumpDir1
	farptr PlayerJumpDir2
	farptr PlayerJumpDir3
	farptr PlayerJumpDir4
	farptr PlayerJumpDir5
	farptr PlayerJumpDir6
	farptr PlayerJumpDir7
	farptr PlayerJumpDir8
	farptr PlayerJumpDir9
	farptr PlayerJumpDir10
	farptr PlayerJumpDir11
	farptr PlayerJumpDir12
	farptr PlayerJumpDir13
	farptr PlayerJumpDir14
	farptr PlayerJumpDir15
	farptr PlayerJumpSaberDir0
	farptr PlayerJumpSaberDir1
	farptr PlayerJumpSaberDir2
	farptr PlayerJumpSaberDir3
	farptr PlayerJumpSaberDir4
	farptr PlayerJumpSaberDir5
	farptr PlayerJumpSaberDir6
	farptr PlayerJumpSaberDir7
	farptr PlayerJumpSaberDir8
	farptr PlayerJumpSaberDir9
	farptr PlayerJumpSaberDir10
	farptr PlayerJumpSaberDir11
	farptr PlayerJumpSaberDir12
	farptr PlayerJumpSaberDir13
	farptr PlayerJumpSaberDir14
	farptr PlayerJumpSaberDir15

; Sprite animation list 37 (table offset $4a, 8 entries): dueling boss (Darth Maul) leap.
SpriteAnimList37:
	farptr DuelingBossLeapDir0
	farptr DuelingBossLeapDir1
	farptr DuelingBossLeapDir2
	farptr DuelingBossLeapDir3
	farptr DuelingBossLeapDir4
	farptr DuelingBossLeapDir5
	farptr DuelingBossLeapDir6
	farptr DuelingBossLeapDir7

; Sprite animation list 08 (table offset $10, 16 entries): player launch/leap (0..7, raster) and saber overlay (8..15; also boss leap companion).
SpriteAnimList08:
	farptr PlayerLaunchDir0
	farptr PlayerLaunchDir1
	farptr PlayerLaunchDir2
	farptr PlayerLaunchDir3
	farptr PlayerLaunchDir4
	farptr PlayerLaunchDir5
	farptr PlayerLaunchDir6
	farptr PlayerLaunchDir7
	farptr PlayerLaunchSaberDir0
	farptr PlayerLaunchSaberDir1
	farptr PlayerLaunchSaberDir2
	farptr PlayerLaunchSaberDir3
	farptr PlayerLaunchSaberDir4
	farptr PlayerLaunchSaberDir5
	farptr PlayerLaunchSaberDir6
	farptr PlayerLaunchSaberDir7

; Sprite animation list 09 (table offset $12, 8 entries): player Force push (0..7, raster).
SpriteAnimList09:
	farptr PlayerForcePushDir0
	farptr PlayerForcePushDir1
	farptr PlayerForcePushDir2
	farptr PlayerForcePushDir3
	farptr PlayerForcePushDir4
	farptr PlayerForcePushDir5
	farptr PlayerForcePushDir6
	farptr PlayerForcePushDir7

; Sprite animation list 10 (table offset $14, 4 entries): player climbing out of the water (0..3, raster).
SpriteAnimList10:
	farptr PlayerClimbOutDir0
	farptr PlayerClimbOutDir1
	farptr PlayerClimbOutDir2
	farptr PlayerClimbOutDir3

; Sprite animation list 36 (table offset $48, 8 entries): dueling boss (Darth Maul) defeat.
SpriteAnimList36:
	farptr DuelingBossDefeatDir0
	farptr DuelingBossDefeatDir1
	farptr DuelingBossDefeatDir2
	farptr DuelingBossDefeatDir3
	farptr DuelingBossDefeatDir4
	farptr DuelingBossDefeatDir5
	farptr DuelingBossDefeatDir6
	farptr DuelingBossDefeatDir7

; Sprite animation list 06 (table offset $0c, 10 entries): player death (0..7, raster), PlayerSinkSprites (8, raster: drowning, falling through a floor), and unreferenced 1b:4000 stub (9).
SpriteAnimList06:
	farptr PlayerDeathDir0
	farptr PlayerDeathDir1
	farptr PlayerDeathDir2
	farptr PlayerDeathDir3
	farptr PlayerDeathDir4
	farptr PlayerDeathDir5
	farptr PlayerDeathDir6
	farptr PlayerDeathDir7
	farptr PlayerSinkAnim ; PlayerSinkSprites
	dbw $1b, $4000 ; constant, unreferenced stub pointing to bank 1b start (raster picture, not a sprite animation)

; Sprite animation list 05 (table offset $0a, 16 entries): player blaster idle/fire (0..15, raster).
SpriteAnimList05:
	farptr PlayerBlasterDir0
	farptr PlayerBlasterDir1
	farptr PlayerBlasterDir2
	farptr PlayerBlasterDir3
	farptr PlayerBlasterDir4
	farptr PlayerBlasterDir5
	farptr PlayerBlasterDir6
	farptr PlayerBlasterDir7
	farptr PlayerBlasterDir8
	farptr PlayerBlasterDir9
	farptr PlayerBlasterDir10
	farptr PlayerBlasterDir11
	farptr PlayerBlasterDir12
	farptr PlayerBlasterDir13
	farptr PlayerBlasterDir14
	farptr PlayerBlasterDir15

; Sprite animation list 38 (table offset $4c, 8 entries): dueling boss (Darth Maul) dazed by a Force push.
SpriteAnimList38:
	farptr DuelingBossDazedDir0
	farptr DuelingBossDazedDir1
	farptr DuelingBossDazedDir2
	farptr DuelingBossDazedDir3
	farptr DuelingBossDazedDir4
	farptr DuelingBossDazedDir5
	farptr DuelingBossDazedDir6
	farptr DuelingBossDazedDir7

; Sprite animation list 11 (table offset $16, 17 entries): vehicle of level 4 (0..15, raster) and TankSprites, the tank of level 7 (16, raster).
SpriteAnimList11:
	farptr PlayerVehicleDir0
	farptr PlayerVehicleDir1
	farptr PlayerVehicleDir2
	farptr PlayerVehicleDir3
	farptr PlayerVehicleDir4
	farptr PlayerVehicleDir5
	farptr PlayerVehicleDir6
	farptr PlayerVehicleDir7
	farptr PlayerVehicleDir8
	farptr PlayerVehicleDir9
	farptr PlayerVehicleDir10
	farptr PlayerVehicleDir11
	farptr PlayerVehicleDir12
	farptr PlayerVehicleDir13
	farptr PlayerVehicleDir14
	farptr PlayerVehicleDir15
	farptr TankAnim ; TankSprites

; Sprite animation list 12 (table offset $18, 8 entries): battle droid walk.
SpriteAnimList12:
	farptr BattleDroidWalkDir0
	farptr BattleDroidWalkDir1
	farptr BattleDroidWalkDir2
	farptr BattleDroidWalkDir3
	farptr BattleDroidWalkDir4
	farptr BattleDroidWalkDir5
	farptr BattleDroidWalkDir6
	farptr BattleDroidWalkDir7

; Sprite animation list 13 (table offset $1a, 8 entries): battle droid aim/fire.
SpriteAnimList13:
	farptr BattleDroidAimDir0
	farptr BattleDroidAimDir1
	farptr BattleDroidAimDir2
	farptr BattleDroidAimDir3
	farptr BattleDroidAimDir4
	farptr BattleDroidAimDir5
	farptr BattleDroidAimDir6
	farptr BattleDroidAimDir7

; Sprite animation list 14 (table offset $1c, 8 entries): battle droid hit recoil.
SpriteAnimList14:
	farptr BattleDroidHitDir0
	farptr BattleDroidHitDir1
	farptr BattleDroidHitDir2
	farptr BattleDroidHitDir3
	farptr BattleDroidHitDir4
	farptr BattleDroidHitDir5
	farptr BattleDroidHitDir6
	farptr BattleDroidHitDir7

; Sprite animation list 15 (table offset $1e, 8 entries): battle droid launch/knockdown.
SpriteAnimList15:
	farptr BattleDroidKnockdownDir0
	farptr BattleDroidKnockdownDir1
	farptr BattleDroidKnockdownDir2
	farptr BattleDroidKnockdownDir3
	farptr BattleDroidKnockdownDir4
	farptr BattleDroidKnockdownDir5
	farptr BattleDroidKnockdownDir6
	farptr BattleDroidKnockdownDir7

; Sprite animation list 23 (table offset $2e, 8 entries): melee enemy / duelist walk.
SpriteAnimList23:
	farptr MeleeEnemyWalkDir0
	farptr MeleeEnemyWalkDir1
	farptr MeleeEnemyWalkDir2
	farptr MeleeEnemyWalkDir3
	farptr MeleeEnemyWalkDir4
	farptr MeleeEnemyWalkDir5
	farptr MeleeEnemyWalkDir6
	farptr MeleeEnemyWalkDir7

; Sprite animation list 24 (table offset $30, 8 entries): melee enemy / duelist turn, attack and block.
SpriteAnimList24:
	farptr MeleeEnemyAttackDir0
	farptr MeleeEnemyAttackDir1
	farptr MeleeEnemyAttackDir2
	farptr MeleeEnemyAttackDir3
	farptr MeleeEnemyAttackDir4
	farptr MeleeEnemyAttackDir5
	farptr MeleeEnemyAttackDir6
	farptr MeleeEnemyAttackDir7

; Sprite animation list 25 (table offset $32, 8 entries): melee enemy / duelist hit recoil, push and death fall.
SpriteAnimList25:
	farptr MeleeEnemyHitDir0
	farptr MeleeEnemyHitDir1
	farptr MeleeEnemyHitDir2
	farptr MeleeEnemyHitDir3
	farptr MeleeEnemyHitDir4
	farptr MeleeEnemyHitDir5
	farptr MeleeEnemyHitDir6
	farptr MeleeEnemyHitDir7

; Sprite animation list 26 (table offset $34, 8 entries): melee enemy / duelist body disappearing.
SpriteAnimList26:
	farptr MeleeEnemyDisappearDir0
	farptr MeleeEnemyDisappearDir1
	farptr MeleeEnemyDisappearDir2
	farptr MeleeEnemyDisappearDir3
	farptr MeleeEnemyDisappearDir4
	farptr MeleeEnemyDisappearDir5
	farptr MeleeEnemyDisappearDir6
	farptr MeleeEnemyDisappearDir7

; Sprite animation list 27 (table offset $36, 16 entries): STAP base (0..7) and battle droid rider overlay (8..15).
SpriteAnimList27:
	farptr StapDir0
	farptr StapDir1
	farptr StapDir2
	farptr StapDir3
	farptr StapDir4
	farptr StapDir5
	farptr StapDir6
	farptr StapDir7
	farptr StapRiderDir0
	farptr StapRiderDir1
	farptr StapRiderDir2
	farptr StapRiderDir3
	farptr StapRiderDir4
	farptr StapRiderDir5
	farptr StapRiderDir6
	farptr StapRiderDir7

; Sprite animation list 28 (table offset $38, 8 entries): hover enemy movement.
SpriteAnimList28:
	farptr HoverEnemyDir0
	farptr HoverEnemyDir1
	farptr HoverEnemyDir2
	farptr HoverEnemyDir3
	farptr HoverEnemyDir4
	farptr HoverEnemyDir5
	farptr HoverEnemyDir6
	farptr HoverEnemyDir7

; Sprite animation list 29 (table offset $3a, 8 entries): hover enemy ground shadow.
SpriteAnimList29:
	farptr HoverEnemyShadowDir0
	farptr HoverEnemyShadowDir1
	farptr HoverEnemyShadowDir2
	farptr HoverEnemyShadowDir3
	farptr HoverEnemyShadowDir4
	farptr HoverEnemyShadowDir5
	farptr HoverEnemyShadowDir6
	farptr HoverEnemyShadowDir7

; Sprite animation list 30 (table offset $3c, 8 entries): hover enemy hit recoil.
SpriteAnimList30:
	farptr HoverEnemyHitDir0
	farptr HoverEnemyHitDir1
	farptr HoverEnemyHitDir2
	farptr HoverEnemyHitDir3
	farptr HoverEnemyHitDir4
	farptr HoverEnemyHitDir5
	farptr HoverEnemyHitDir6
	farptr HoverEnemyHitDir7

; Sprite animation list 31 (table offset $3e, 4 entries): spinning pickups (health, Force, blaster ammo, full Force).
SpriteAnimList31:
	farptr PickupHealth
	farptr PickupForce
	farptr PickupAmmo
	farptr PickupFullForce

; Sprite animation list 16 (table offset $20, 8 entries): rolling droideka movement.
SpriteAnimList16:
	farptr DroidekaRollDir0 ; DroidekaRollSprites
	farptr DroidekaRollDir1
	farptr DroidekaRollDir2
	farptr DroidekaRollDir3
	farptr DroidekaRollDir4
	farptr DroidekaRollDir5
	farptr DroidekaRollDir6
	farptr DroidekaRollDir7

; Sprite animation list 17 (table offset $22, 8 entries): rolling droideka deploy/collapse.
SpriteAnimList17:
	farptr DroidekaDeployDir0
	farptr DroidekaDeployDir1
	farptr DroidekaDeployDir2
	farptr DroidekaDeployDir3
	farptr DroidekaDeployDir4
	farptr DroidekaDeployDir5
	farptr DroidekaDeployDir6
	farptr DroidekaDeployDir7

; Sprite animation list 18 (table offset $24, 8 entries): unreferenced deployed droideka standing idle.
SpriteAnimList18:
	farptr DroidekaIdleDir0
	farptr DroidekaIdleDir1
	farptr DroidekaIdleDir2
	farptr DroidekaIdleDir3
	farptr DroidekaIdleDir4
	farptr DroidekaIdleDir5
	farptr DroidekaIdleDir6
	farptr DroidekaIdleDir7

; Sprite animation list 19 (table offset $26, 8 entries): deployed droideka aim/fire.
SpriteAnimList19:
	farptr DroidekaFireDir0
	farptr DroidekaFireDir1
	farptr DroidekaFireDir2
	farptr DroidekaFireDir3
	farptr DroidekaFireDir4
	farptr DroidekaFireDir5
	farptr DroidekaFireDir6
	farptr DroidekaFireDir7

; Sprite animation list 20 (table offset $28, 9 entries): droideka hit recoil (0..7) and energy shield overlay (8, DroidekaShieldSprites).
SpriteAnimList20:
	farptr DroidekaHitDir0
	farptr DroidekaHitDir1
	farptr DroidekaHitDir2
	farptr DroidekaHitDir3
	farptr DroidekaHitDir4
	farptr DroidekaHitDir5
	farptr DroidekaHitDir6
	farptr DroidekaHitDir7
	farptr DroidekaShieldAnim ; DroidekaShieldSprites

; Sprite animation list 21 (table offset $2a, 33 entries): blaster bolt in 32 angles (0..31) plus unreferenced extra bolt (32).
SpriteAnimList21:
	farptr BoltDir0
	farptr BoltDir1
	farptr BoltDir2
	farptr BoltDir3
	farptr BoltDir4
	farptr BoltDir5
	farptr BoltDir6
	farptr BoltDir7
	farptr BoltDir8
	farptr BoltDir9
	farptr BoltDir10
	farptr BoltDir11
	farptr BoltDir12
	farptr BoltDir13
	farptr BoltDir14
	farptr BoltDir15
	farptr BoltDir16
	farptr BoltDir17
	farptr BoltDir18
	farptr BoltDir19
	farptr BoltDir20
	farptr BoltDir21
	farptr BoltDir22
	farptr BoltDir23
	farptr BoltDir24
	farptr BoltDir25
	farptr BoltDir26
	farptr BoltDir27
	farptr BoltDir28
	farptr BoltDir29
	farptr BoltDir30
	farptr BoltDir31
	farptr BoltExtra

; Sprite animation list 22 (table offset $2c, 12 entries): unreferenced spark/beam (0..7), small explosion (8), explosion (9), hit spark (10), looping orb (11).
SpriteAnimList22:
	farptr EffectSparkBeamDir0
	farptr EffectSparkBeamDir1
	farptr EffectSparkBeamDir2
	farptr EffectSparkBeamDir3
	farptr EffectSparkBeamDir4
	farptr EffectSparkBeamDir5
	farptr EffectSparkBeamDir6
	farptr EffectSparkBeamDir7
.smallExplosion:
	farptr EffectSmallExplosion
	farptr EffectExplosion ; explosion
	farptr EffectHitSpark ; hit spark
.last:
	farptr EffectLoopingOrb

; Sprite animation list 32 (table offset $40, 25 entries): turret (0..15), falling hazard (16), impact fragment (17), and misc sprites from SpriteAnimList32Mid (18..24).
SpriteAnimList32:
	farptr TurretDir0
	farptr TurretDir1
	farptr TurretDir2
	farptr TurretDir3
	farptr TurretDir4
	farptr TurretDir5
	farptr TurretDir6
	farptr TurretDir7
	farptr TurretDir8
	farptr TurretDir9
	farptr TurretDir10
	farptr TurretDir11
	farptr TurretDir12
	farptr TurretDir13
	farptr TurretDir14
	farptr TurretDir15
	farptr FallingHazardAnim
	farptr ImpactFragmentAnim
; Entry 18 of SpriteAnimList32, also referenced directly by src/objects/mine.asm.
SpriteAnimList32Mid:
	farptr SpriteShadowAnim
	farptr CrateAnim ; crate
	farptr TargetMarkerAnim
	farptr ForceMoveCursor
	farptr SwitchMarkerSprite
	farptr RollingHazardAnim
	farptr ExplosiveMineAnim

; Sprite animation list 40 (table offset $50, 8 entries): unreferenced civilian fall/defeat.
SpriteAnimList40:
	farptr CivilianFallDir0
	farptr CivilianFallDir1
	farptr CivilianFallDir2
	farptr CivilianFallDir3
	farptr CivilianFallDir4
	farptr CivilianFallDir5
	farptr CivilianFallDir6
	farptr CivilianFallDir7

; Sprite animation list 42 (table offset $54, 8 entries): civilian waiting/idle.
SpriteAnimList42:
	farptr CivilianIdleDir0
	farptr CivilianIdleDir1
	farptr CivilianIdleDir2
	farptr CivilianIdleDir3
	farptr CivilianIdleDir4
	farptr CivilianIdleDir5
	farptr CivilianIdleDir6
	farptr CivilianIdleDir7

; Sprite animation list 41 (table offset $52, 8 entries): civilian hit recoil.
SpriteAnimList41:
	farptr CivilianHitDir0
	farptr CivilianHitDir1
	farptr CivilianHitDir2
	farptr CivilianHitDir3
	farptr CivilianHitDir4
	farptr CivilianHitDir5
	farptr CivilianHitDir6
	farptr CivilianHitDir7

; Sprite animation list 39 (table offset $4e, 16 entries): civilian walk (0..7) and misc sprites (breakable pickup, debris, smoke, cursors, person in the throne room, boss meter).
SpriteAnimList39:
	farptr CivilianWalkDir0
	farptr CivilianWalkDir1
	farptr CivilianWalkDir2
	farptr CivilianWalkDir3
	farptr CivilianWalkDir4
	farptr CivilianWalkDir5
	farptr CivilianWalkDir6
	farptr CivilianWalkDir7
	farptr BreakablePickupSprite
	farptr ContainerDebrisAnim
	farptr EffectSmokeAnim ; smoke puff
	farptr MenuCursorAnim ; menu cursor
	farptr LanguageMenuCursor
	farptr PasswordCursorAnim ; password cursor
	farptr StaticSpriteAnim
	farptr DuelingBossMeterAnim
