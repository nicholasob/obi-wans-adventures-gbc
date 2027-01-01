INCLUDE "common.inc"

SECTION "vram", VRAM[$8000]

; Start of unsigned tile graphics in either VRAM bank, used for images, text and HUD tiles.
vUnsignedTileData:
	ds 688
; Tile graphics unpacked by LoadHudOverlayBank3f.
vHudOverlayTiles:
	ds $8580 - @

; Tiles of the sprites on screen, 16 bytes each, refilled every frame. VRAM bank 1.
vSpriteTiles:
	ds 40 * 16
; Start of the signed-index tile graphics area for tile indices $80 through $ff.
vSignedTileDataLow:
	ds 16
; VRAM bank 1 tiles for the main menu and submenu text.
vMenuTextTiles:
	ds 192
; VRAM bank 1 tiles for the current music volume label.
vMusicVolumeTiles:
	ds 384
; VRAM bank 1 tiles for the current difficulty label.
vDifficultyTiles:
	ds 432
; Password entry characters and blinking cursor in VRAM bank 1, one tile per column.
vPasswordEntryTiles:
	ds 1024
; Start of the signed-index tile graphics area for tile indices $00 through $7f.
vSignedTileDataZero:
	ds 2000
; Final HUD graphics loaded just below the first tilemap in VRAM bank 1.
vHudEndTiles:
	ds 48
; Start of the first background tilemap in VRAM.
vTileMap0:
	ds 1024
; Window tilemap base ($9c00) used by dialog window and HUD widgets
vWinMap:
	ds 5
; Window cell of the 2 by 2 icon for wPlayerWeapon
vHudWeaponIcon:
	ds 3
; Window cell where the ten tiles for wPlayerHealth start
vHudHealthBar:
	ds 12
; Window cell where the two digits of wPlayerAmmo start
vHudAmmo:
	ds 3
; Window cell of the 2 by 2 icon for wInteractionAvailable
vHudInteractionIcon:
	ds 17
; Window cell where the ten tiles for wPlayerForce start
vHudForceBar:
	ds 12
; Window cell where the two digits of wPlayerLives start
vHudLives:
	ds 17
; Window map origin for the rectangle copied by LoadHudOverlayBank3f.
vHudOverlayMap:
	ds 187
; Tiles and attributes saved in the two VRAM banks while the screen border is drawn.
vBorderBackup:
	ds 768

SECTION UNION "wram0", WRAM0[$c000]

; Code of the LCD status interrupt, ends with reti
wStatHandler:
	ds 64
; Shadow of the colors, two bytes each. While a picture is shown, the longer wRasterStatHandler covers the start.
wPalettes:
	ds 8
; Background palette 1, the first of five palettes used by the language selector.
wBgPalette1:
	ds 8
; Background palette 2, the first of four initially dimmed language choices.
wBgPalette2:
	ds 50
; Sprite palette 0 color 1, the first color copied for the language cursor.
wSpritePalette0Color1:
	ds 78
; 8 doubly-linked object list heads (2 bytes each)
wObjectLists:
	ds 14
; head pointer of doubly-linked object list 7
wObjectList7:
	ds 2
; Calls the VBlank interrupt makes, three bytes each, ended by a ret
wVBlankCalls:
	ds 10
; Shadow of rLCDC
wLcdc:
	ds 1
; Background scroll for the next frame
wScrollX:
	ds 1
wScrollY:
	ds 1
; Signed pixel offset added to camera Y for the displayed scroll and sprites.
wScrollYOffset:
	ds 1
; Initial line compare value written to rLYC during raster setup, $ff to disable the match.
wRasterLyc:
	ds 1
; Cleared after the level text screen. No direct read found.
wLevelStartZero:
	ds 1
; Buttons ReadJoypad lets through
wJoypadMask:
	ds 1
; Buttons ReadJoypad reports as held in any case
wJoypadForced:
	ds 1
; Buttons held, see ReadJoypad for the bits
wJoypadHeld:
	ds 1
; Buttons that went down since the last reading
wJoypadPressed:
	ds 1
; Buttons that went up since the last reading
wJoypadReleased:
	ds 5
; window X position written to rWX by SetWindowPositionOffset
wWinX:
	ds 1
; window Y position written to rWY (+3) by SetWindowPositionOffset
wWinY:
	ds 1
; OAM attribute with the palette of battle droids, droids on a STAP and the boss meter
wBattleDroidPalette:
	ds 1
; OAM attribute with the palette of droidekas
wDroidekaPalette:
	ds 1
; OAM attribute with the palette of the droideka shield
wDroidekaShieldPalette:
	ds 1
; OAM attribute with the palette of each looping sprite (TYPE_LOOPING_SPRITE).
wLoopingSpritePalette:
	ds 2
; OAM attribute with the palette of tracking and scanning turrets
wTurretPalette:
	ds 1
; OAM attribute with the palette of melee enemies
wMeleeEnemyPalette:
	ds 1
; OAM attribute with the palette of the STAP, drawn below its battle droid
wStapPalette:
	ds 1
; OAM attribute with the palette of hovering enemies (TYPE_HOVER_ENEMY).
wHoverEnemyPalette:
	ds 1
; OAM attribute with the palette of falling hazards, fragments and lifted objects
wFallingHazardPalette:
	ds 1
; OAM attribute with the palette of crates
wCratePalette:
	ds 1
; OAM attribute with the palette of rolling hazards
wRollingHazardPalette:
	ds 2
; OAM attribute with the palette of the dueling boss
wBossPalette:
	ds 1
; OAM attribute with the palette of mines, also used by orbiting objects
wMinePalette:
	ds 2
; OAM attribute with the palette of civilians, also used by the static sprite
wCivilianPalette:
	ds 1
; OAM attribute with the palette of duelists
wDuelistPalette:
	ds 1
; OAM attribute for the next allocated sprite palette, starting at 9: tile bank 1 and palette 1
wNextSpritePalette:
	ds 1
; Doubled first byte of the waypoint entry. Nothing reads it.
wWaypointParam:
	ds 1
; Low byte of the next free palette in the color buffer at $d000 of WRAM bank 3, starting at $60
wNextSpritePaletteOffset:
	ds 1
; Number of frames before the room metatile animation wraps.
wMetatileFrameCount:
	ds 1
; ROM bank of the room metatile animation frame pointer table.
wMetatileFrameTableBank:
	ds 1
; Low byte of the room metatile animation frame table address.
wMetatileFrameTablePtr:
	ds 1
; High byte of the room metatile animation frame table address.
wMetatileFrameTablePtrHi:
	ds 2
; Current level, 0 to 8
wLevel:
	ds 1
; Copy of the level index made before showing the level text.
wLevelAtIntro:
	ds 1
; Current room descriptor index.
wRoomIndex:
	ds 1
; Highest room index among the 32 level entries, ignoring $ff.
wMaxRoomIndex:
	ds 1
; Copy of the room index from the selected level entry.
wRoomAtEntry:
	ds 1
; Low byte of the unpacked size of the room tile properties at $c400.
wRoomPropertySize:
	ds 1
; High byte of the unpacked room tile property size.
wRoomPropertySizeHi:
	ds 1
; Integer X coordinate of the camera target low byte
wCameraTargetX:
	ds 1
; Integer X coordinate of the camera target high byte
wCameraTargetXHi:
	ds 1
; Fraction of the camera target X coordinate
wCameraTargetXFrac:
	ds 1
; Left threshold offset used by the horizontal camera follow calculation
wCameraFollowLeft:
	ds 1
; Width between the horizontal camera follow thresholds
wCameraFollowWidth:
	ds 1
; Integer Y coordinate of the camera target low byte
wCameraTargetY:
	ds 1
; Integer Y coordinate of the camera target high byte
wCameraTargetYHi:
	ds 1
; Fraction of the camera target Y coordinate
wCameraTargetYFrac:
	ds 1
; Top threshold offset used by the vertical camera follow calculation
wCameraFollowTop:
	ds 1
; Height between the vertical camera follow thresholds
wCameraFollowHeight:
	ds 3
; 0 ends the current state at the end of the frame
wStateRunning:
	ds 1
; Index into GameStates
wGameState:
	ds 1
; Index of the display interrupt callback configuration.
wDisplayInterruptMode:
	ds 2
; Set to 2 on room exit, level end or death until the fade allows the state to end.
wExitFadePending:
	ds 2
; Three-byte packed BCD accumulator in big-endian byte order.
wPackedBcdValue:
	ds 3
; Set to one after the packed BCD accumulator is updated.
wPackedBcdUpdated:
	ds 1
; Start of 64 room counters and flags saved together and indexed by switches and threshold objects
wRoomCounters:
	ds 16
; First of three room counters checked against twenty by UpdateCounterGate
wGateCounterA:
	ds 1
; Second of three room counters checked against twenty by UpdateCounterGate
wGateCounterB:
	ds 1
; Third gate counter copied to the result once all three reach twenty
wGateCounterC:
	ds 1
; Value copied from the third gate counter once all three reach twenty
wGateCounterResult:
	ds 45
; Cleared after the level text screen. No direct read found.
wLevelIntroScratch:
	ds 2
; 0 silences PlaySound
wSoundEnabled:
	ds 1
; 0 turns the music off, 1 low (driver volume 4), 2 high (15)
wMusicVolume:
	ds 1
; 0 = easy, nonzero ($ff) = hard; toggled in Options menu and scales enemy behavior
wDifficulty:
	ds 1
; Nonzero bypasses the map scroll and draw-origin update.
wMapScrollDisabled:
	ds 1
; Cleared before each game state dispatch. No direct read found.
wGameStateScratch:
	ds 1
; Head pointer low byte of doubly-linked active projectile list
wBoltListHead:
	ds 1
; Head pointer high byte of doubly-linked active projectile list
wBoltListHeadHi:
	ds 1
; Distance to candidate for the HUD interaction prompt or $ff
wInteractionDistance:
	ds 1
; Angle checked against player facing before enabling the interaction prompt
wInteractionAngle:
	ds 1
; Switch index or expected sequence step for the current interaction
wInteractionIndex:
	ds 1
; Zero for a toggle and nonzero for an ordered sequence
wInteractionKind:
	ds 7
; Low byte of the next free draw record in WRAM bank 4, initialized to one.
wDrawListNext:
	ds 1
; ROM bank of the room's stream of object parameter bytes
wParamStreamBank:
	ds 1
; Pointer low byte into the room's stream of object parameter bytes
wParamStreamPtr:
	ds 1
; Pointer high byte into the room's stream of object parameter bytes
wParamStreamPtrHi:
	ds 1
; Selects player follow or fixed camera movement and enables view constraints
wCameraMode:
	ds 1
; view rectangle left X bound (2 bytes) for CheckObjectInViewX
wViewLeftX:
	ds 1
; High byte of view rectangle left X bound
wViewLeftXHi:
	ds 1
; view rectangle top Y bound (2 bytes) for CheckObjectInViewY
wViewTopY:
	ds 1
; High byte of view rectangle top Y bound
wViewTopYHi:
	ds 1
; top-left map cell row for screen border frame and arena lock view
wBorderCellY:
	ds 1
; top-left map cell column for screen border frame and arena lock view
wBorderCellX:
	ds 1
; Four X,Y cell pairs, the top left corners of the arenas where the camera locks. X is $ff if unused or done
wArenaCells:
	ds 8
; count of on-screen objects incremented by CountOnScreenObject
wOnScreenObjectCount:
	ds 1
; ROM bank of the room's waypoint table
wWaypointBank:
	ds 1
; Pointer low byte to the room's waypoint table (6-byte entries)
wWaypointPtr:
	ds 1
; Pointer high byte to the room's waypoint table
wWaypointPtrHi:
	ds 1
; ROM bank of the room's spawn list
wSpawnListBank:
	ds 1
; Pointer low byte to the room's spawn list (8-byte entries)
wSpawnListPtr:
	ds 1
; Pointer high byte to the room's spawn list
wSpawnListPtrHi:
	ds 1
; Player start X low byte copied from level data
wPlayerStartX:
	ds 1
; Player start X high byte
wPlayerStartXHi:
	ds 1
; Player start Y low byte copied from level data
wPlayerStartY:
	ds 1
; Player start Y high byte
wPlayerStartYHi:
	ds 1
; Initial player waypoint from the last byte of the selected level entry.
wPlayerStartWaypoint:
	ds 1
; Index of the six-byte level entry selected by an exit, initially zero.
wRoomEntryIndex:
	ds 3
; Player lives count, drawn at vHudLives ($ff triggers Game Over)
wPlayerLives:
	ds 1
; Angle to closest tracked object at distance >= 6
wClosestObjAngle:
	ds 2
; Distance to closest tracked object at distance >= 6
wClosestObjDist:
	ds 1
; Next free index in wRoomObjStates for the spawn list of a room
wObjStateCursor:
	ds 1
; Twice the current object slot index for use in the object pointer table.
wCurrentObjectSlotOffset:
	ds 1
; Jump/launch pad direction (0 = +Y, 1 = +X, 2 = -Y, 3 = -X)
wLaunchDir:
	ds 1
; Jump/launch pad speed parameter (hGroundCell >> 1)
wLaunchSpeed:
	ds 1
; Fixed-point palette fade step fractional byte (paired with wPaletteFadeStep)
wPaletteFadeStepFrac:
	ds 1
; Fixed-point palette fade step integer byte (paired with wPaletteFadeStepFrac)
wPaletteFadeStep:
	ds 1
; Current palette fade level fractional byte (paired with wPaletteFade)
wPaletteFadeFrac:
	ds 1
; Current palette fade level ($01 black, $21 normal, $40 white)
wPaletteFade:
	ds 1
; Target palette fade level that StepPaletteFade moves wPaletteFade toward
wPaletteFadeTarget:
	ds 1
; Last palette fade level written to wPalettes ($ff forces rebuild)
wPaletteFadeApplied:
	ds 1
; Number of civilians freed in this level. From six on it is copied to room counter zero
wCiviliansFreed:
	ds 1
; Number of civilians killed in this level. The third ends the level with the civilians killed text
wCiviliansKilled:
	ds 1
; 1 while the main loop updates the sound instead of the VBlank interrupt
wSoundInMainLoop:
	ds 1
; Nonzero skips the sound driver call at the end of the raster interrupt.
wSkipRasterSoundTick:
	ds 1
; First byte of saved player X and Y before state dispatch, fraction first
wPlayerPrevXFrac:
	ds 6
; 5-byte password character buffer substituted for text codes $c0-$c4
wPasswordChars:
	ds 6
; Set to 1 by exit tile $f6, which only level 7 has. The next room then starts with StartTankRoute
wSpecialExitFlag:
	ds 1
; Player world X divided by 16
wPlayerCellX:
	ds 1
; Player world Y divided by 16
wPlayerCellY:
	ds 1
; Reference ground height for the player shadow
wPlayerGroundZ:
	ds 1
; Initial enemy health derived from the level and difficulty before type-specific adjustments
wEnemyBaseHealth:
	ds 1
; Set when the marker completes its initial contraction
wTargetReady:
	ds 1
; Set during object updates to keep the player sound effect running
wPlayerSoundRequested:
	ds 1
; Sound handle for effect $2d controlled by the post-update pass
wPlayerSoundHandle:
	ds 1
; Looping engine SFX handle of the vehicle in level 4 (wLevel 3)
wVehicleSfxHandle:
	ds 2
; Low byte of the X velocity added by a slope that blocks Y movement
wSlopeSlideVelX:
	ds 1
; High byte of the X velocity added by a slope that blocks Y movement
wSlopeSlideVelXHi:
	ds 1
; Low byte of the Y velocity added by a slope that blocks X movement
wSlopeSlideVelY:
	ds 1
; High byte of the Y velocity added by a slope that blocks X movement
wSlopeSlideVelYHi:
	ds 1
; Backup of the 64 room counters in wRoomCounters, saved at the first visit of a room and restored by RespawnLevel
wCheckpointRoomCounters:
	ds 64
; One byte per room index. First entry sets it and saves the room restart state.
wRoomVisited:
	ds 32
; Force of the player saved with wCheckpointObjStates and restored on respawn
wCheckpointForce:
	ds 1
; Ammo of the player saved with wCheckpointObjStates and restored on respawn
wCheckpointAmmo:
	ds 1
; Nonzero once the level has initialized its object state table and room visit flags.
wLevelStateInitialized:
	ds 1
; Angle to nearest on-screen targetable enemy within $c8
wAimTargetAngle:
	ds 1
; Angle saved at target acquisition for the targeted action
wLockedTargetAngle:
	ds 1
; ROM bank of the active text script read by ReadTextScriptByte
wTextScriptBank:
	ds 1
; VRAM byte stride per text row low byte (box width * 16)
wTextRowStride:
	ds 1
; VRAM byte stride per text row high byte
wTextRowStrideHi:
	ds 1
; Text box width in pixels (box width * 8)
wTextBoxWidthPx:
	ds 1
; Cooldown timer between vehicle blaster shots
wVehicleFireCooldown:
	ds 1
; Weapon put away while the player is in the water
wSavedWeapon:
	ds 1
; ROM bank of the current level descriptor.
wLevelDescriptorBank:
	ds 1
; Low byte of the prepared scanline palette stream pointer.
wRasterSpanSourceLo:
	ds 1
; High byte of the prepared scanline palette stream pointer.
wRasterSpanSourceHi:
	ds 1
; Prepared ROM bank for the scanline palette stream.
wRasterSpanSourceBank:
	ds 1
; Prepared first scanline of the palette span.
wRasterSpanStartLine:
	ds 1
; Prepared number of scanlines in the palette span.
wRasterSpanLineCount:
	ds 1
; saved SP during StatHandlerMid and StatHandlerLower
wStatSavedSp:
	ds 2
; pointer to mid-screen LCD status handler (StatHandlerMid)
wStatMidPtr:
	ds 1
; High byte of the mid-screen STAT handler pointer
wStatMidPtrHi:
	ds 1
; pointer to lower-screen LCD status handler chained when hStatNextLyc is nonzero
wStatNextPtr:
	ds 1
; High byte of the next STAT handler address installed by StatHandlerMid.
wStatNextPtrHi:
	ds 1
; Maximum number of fade steps taken by one call to the fade advance routine.
wFadeStepsPerUpdate:
	ds 1
; palette fade step counter; UploadFadedPalettes unregisters at 0
wPaletteFadeSteps:
	ds 1
; nonzero while a palette fade upload is active
wPaletteFadeActive:
	ds 1
; Initial color index written by the fade upload callback.
wFadeColorStart:
	ds 1
; Low I/O address of the palette index port used for the fade upload.
wFadePaletteIndexPort:
	ds 1
; Number of packed colors processed in each fade step and upload.
wFadeColorCount:
	ds 1
; Low byte of the pointer to the buffered colors modified and uploaded by the fade.
wFadeColorBufferLo:
	ds 1
; High byte of the pointer to the buffered colors modified and uploaded by the fade.
wFadeColorBufferHi:
	ds 4
; conveyor belt X velocity nudge (-1, 0, or +1) from ApplyConveyorVelocity
wConveyorNudgeX:
	ds 1
; Low byte of the lightsaber animation drawn over the dueling boss
wBossSaberAnimPtr:
	ds 1
; High byte of the lightsaber animation drawn over the dueling boss
wBossSaberAnimPtrHi:
	ds 1
; Strike sequence index from one to three
wBossStrikeChoice:
	ds 1
; Set when an active player attack meets the leap
wBossLeapParried:
	ds 1
; Strike damage window in bit zero and contact recorded in bit one
wBossStrikeFlags:
	ds 1
; Alternates leap and strike approaches
wBossAttackToggle:
	ds 1
; Active language index 0..4 (En, Es, It, De, Fr); indexes LanguageTextBanks
wLanguage:
	ds 1
; ROM bank of the active language text script, read from LanguageTextBanks
wLanguageBank:
	ds 1
; Image height in tile rows from the raster header.
wRasterHeightTiles:
	ds 1
; First image scanline after subtracting the vertical scroll.
wRasterTopLine:
	ds 1
; Line compare two scanlines before the image, or $98 on underflow.
wRasterStartLyc:
	ds 1
; Image height in pixels before clipping to the screen.
wRasterHeightPixels:
	ds 1
; Last visible image scanline minus the top scanline.
wRasterLastLineOffset:
	ds 1
; LY at which the fading raster handler switches to the secondary palette stream.
wRasterStreamSwitchLine:
	ds 1
; Low byte of the primary command count after the 32 initial colors.
wRasterCommandCount:
	ds 1
; High byte of the primary raster command count.
wRasterCommandCountHi:
	ds 1
; Low byte of the primary faded palette address shared by WRAM banks 1 through 7.
wRasterFadeBuffer:
	ds 1
; High byte of the primary faded palette address.
wRasterFadeBufferHi:
	ds 1
; Seven little-endian secondary command pointers for fade levels 1 through 7.
wRasterSecondaryPointers:
	ds 14
; Low byte of the original palette stream address restored when the raster fade ends.
wRasterPaletteSource:
	ds 1
; High byte of the original palette stream address.
wRasterPaletteSourceHi:
	ds 1
; Low byte of the secondary command count. A zero word omits the stream.
wRasterSecondaryCount:
	ds 1
; High byte of the secondary raster command count.
wRasterSecondaryCountHi:
	ds 1
; Low byte of the secondary stream offset from the primary palette address.
wRasterSecondaryOffset:
	ds 1
; High byte of the secondary stream offset.
wRasterSecondaryOffsetHi:
	ds 1
; Raster brightness step, +1 for fade in, -1 for fade out, 0 when idle.
wRasterFadeDirection:
	ds 1
; Frames remaining until the next raster brightness step.
wRasterFadeTimer:
	ds 1
; Frames between raster brightness steps.
wRasterFadeInterval:
	ds 1
; High byte of the eight-row color component lookup table.
wRasterFadeTablePage:
	ds 1
; 64 packed palette colors, background first and objects second, used by the palette fade routines.
wFadePaletteBuffer:
	ds 2
; Low byte of the single-bank image tile destination, also color 1 in the fade buffer.
wRasterTileDest:
	ds 1
; High byte of the single-bank image tile destination, also part of fade color 1.
wRasterTileDestHi:
	ds 1
; Low byte of the image tile count, also part of fade color 2.
wRasterTileCount:
	ds 1
; High byte of the image tile count, also part of fade color 2.
wRasterTileCountHi:
	ds 1
; Raster image or text box width in tiles, sharing the low byte of fade color 3.
wMapRowWidthTiles:
	ds 52
; Pair of packed colors toggled between black and gray plus white while waiting for Start
wTextBlinkColors:
	ds 70
; Signed deltas and fractional accumulators for red, green and blue components in the active palette fade.
wFadeComponentSteps:
	ds 256

SECTION UNION "wram0 cells", WRAM0[$c400]

; Collision type of each metatile of the room, two pages read by GetGroundTileType
wCellTypes:
	ds 512
; Beginning of the 40-entry shadow OAM buffer transferred by hOamDma.
wShadowOam:
	ds 256
; The stack grows down from here
wStackTop:
; For each sprite the ROM address of its tile, see RunFrames.copyTiles
wSpriteTileSources:
	ds 256
; Number of free object slots remaining in pool
wFreeObjCount:
	ds 55
; Head byte of the first active object update list, followed by its pointer-table offsets.
wObjectUpdateList1:
	ds 55
; Head byte of the second active object update list, followed by its pointer-table offsets.
wObjectUpdateList2:
	ds 55
; Head byte of the third active object update list, followed by its pointer-table offsets.
wObjectUpdateList3:
	ds 91
; Start of 54 object slots of 32 bytes each, with type, state and update list in the first three bytes.
wObjects:
	ds 1728
; Player slot starting with its object type, also used for the menu state machine.
wPlayerObject:
	ds 1
; Player object state byte (offset +1 of player object at $cfc0)
wPlayerState:
	ds 1
; Update list ID for the player or menu object, zero when inactive.
wPlayerList:
	ds 1
; Player object world X low byte (start of position/hitbox struct)
wPlayerX:
	ds 1
; Player object world X high byte (offset +4 of player object at $cfc0)
wPlayerXHi:
	ds 1
; Player object world Y low byte (offset +5 of player object at $cfc0)
wPlayerY:
	ds 1
; Player object world Y high byte (offset +6 of player object at $cfc0)
wPlayerYHi:
	ds 1
; Player height above ground or password cursor column.
wPlayerZ:
	ds 1
; Player object X subpixel fraction (offset +8 of player object at $cfc0)
wPlayerXFrac:
	ds 1
; Player object Y subpixel fraction (offset +9 of player object at $cfc0)
wPlayerYFrac:
	ds 1
; Player velocity X, low byte of signed 8.8
wPlayerVelX:
	ds 1
; Player velocity X, high byte
wPlayerVelXHi:
	ds 1
; Player velocity Y, low byte of signed 8.8
wPlayerVelY:
	ds 1
; Player velocity Y, high byte
wPlayerVelYHi:
	ds 1
; Player collision radius class copied to hObjPushRadius and initialized to 4.
wPlayerPushRadius:
	ds 1
; Fractional byte of player height, cleared on landing on a platform.
wPlayerZFrac:
	ds 1
; Low byte of the signed 8.8 vertical velocity of the player.
wPlayerVelZ:
	ds 1
; High byte of the signed 8.8 vertical velocity of the player.
wPlayerVelZHi:
	ds 1
; Current player sprite frame copied to hObjFrame.
wPlayerFrame:
	ds 1
; Low byte of the player animation pointer.
wPlayerAnim:
	ds 1
; High byte of the player animation pointer.
wPlayerAnimHi:
	ds 1
; Fractional part of the player animation position.
wPlayerAnimFrac:
	ds 1
; Player animation position at object offset 22 used to bias bolt reflection
wPlayerAnimPos:
	ds 1
; Player facing angle 0..31 (offset +$17 of player object)
wPlayerAngle:
	ds 1
; Player waypoint index copied to hObjWaypoint.
wPlayerWaypoint:
	ds 1
; Player speed tier copied to hObjSpeed for waypoint movement.
wPlayerWaypointSpeed:
	ds 1
; Player steering countdown copied to hObjSteerTimer.
wPlayerSteerTimer:
	ds 1
; Presses accumulated by the player update and consumed by actions
wPlayerBufferedButtons:
	ds 1
; Invulnerability cooldown preventing player damage
wPlayerInvulnTimer:
	ds 1
; Last isometric displacement speed computed by CalcPlayerMoveSpeed
wPlayerMoveSpeed:
	ds 1
; Companion lightsaber overlay animation pointer low byte
wSaberAnimPtr:
	ds 1
; Companion lightsaber overlay animation pointer high byte
wSaberAnimPtrHi:
	ds 1
; Active lightsaber combo step (1..3, or 0 when idle)
wSaberComboStep:
	ds 1
; Frames left to continue the lightsaber combo chain
wSaberComboTimer:
	ds 1
; Active lightsaber or attack hitbox ID (cleared on hit)
wAttackActive:
	ds 3
; Set when the player is near enough and facing an interaction
wInteractionAvailable:
	ds 1
; Distance of the closest object the next blaster bolt can aim at
wBlasterAimDist:
	ds 1
; Low byte of the object the next blaster bolt aims at
wBlasterAimObj:
	ds 1
; High byte of the object the next blaster bolt aims at
wBlasterAimObjHi:
	ds 1
; Player blaster ammo in BCD, drawn at vHudAmmo
wPlayerAmmo:
	ds 1
; Player Force power (0..10), drawn on HUD bar at vHudForceBar
wPlayerForce:
	ds 1
; Distance of closest on-screen targetable enemy
wAimTargetDist:
	ds 1
; Pointer low byte to closest on-screen targetable enemy
wAimTargetObj:
	ds 1
; Pointer high byte to closest on-screen targetable enemy
wAimTargetObjHi:
	ds 1
; Low byte of the object address followed by the marker
wLockedTarget:
	ds 1
; High byte of the marked object address or zero without a lock
wLockedTargetHi:
	ds 1
; Serial number invalidating markers on target change or use
wTargetSerial:
	ds 1
; Equipped weapon: WEAPON_BLASTER, WEAPON_SABER or WEAPON_FORCE
wPlayerWeapon:
	ds 1
; Player health initialized to ten and reduced by pending damage
wPlayerHealth:
	ds 1
; Nonzero after decrementing lives for the current death
wDeathCounted:
	ds 1
; Damage queued to subtract from player health this frame
wPendingDamage:
	ds 1
; Accumulated X displacement applied after object updates low byte
wPlayerPushX:
	ds 1
; Accumulated X displacement high byte
wPlayerPushXHi:
	ds 1
; Accumulated Y displacement applied after object updates low byte
wPlayerPushY:
	ds 1
; Accumulated Y displacement high byte
wPlayerPushYHi:
	ds 1
; Knockback/stun countdown timer ($80 sentinel skips invuln)
wKnockbackTimer:
	ds 1
; Smallest difference between wPlayerAngle and the direction of an object in reach of the swing, $ff if none
wAttackHitAngleDiff:
	ds 1
; Direction of the object or bolt closest to the swing. PlayerStateSaberAttack turns the player to it
wAttackHitAngle:
	ds 5

SECTION "wram1", WRAMX[$d000], BANK[1]

; Six-byte room-entry records copied from the front of the current level descriptor in WRAM bank 1.
wLevelRoomEntries:
	ds 3584
; Room extra-spawn base indices and persistent object removal counters
wRoomObjStates:
	ds 256
; Checkpoint backup of wRoomObjStates restored on respawn
wCheckpointObjStates:
	ds 256

SECTION "wram2", WRAMX[$d000], BANK[2]

; 128 packed row pointers to the decompressed map in WRAM bank 2.
wMapRowPointers:
	ds 256
; Decompressed two-byte metatile cells in WRAM bank 2.
wMapCells:
	ds 3840

SECTION "wram3", WRAMX[$d000], BANK[3]

; Unpacked RGB component bytes at the start of WRAM bank 3.
wExpandedRoomColors:
	ds 132
; Expanded R,B,G triples for object palette 5 colors 1..3 (3 colors, 9 bytes)
wObjPal5Colors:
	ds 9
; Expanded R,B,G triples for object palette 6 colors 1..3 (3 colors, 9 bytes)
wObjPal6Colors:
	ds 9
; Expanded R,B,G triples for object palette 7 colors 1..3 (3 colors, 9 bytes)
wObjPal7Colors:
	ds 9
; Sixteen HUD colors expanded by InitHudWindow to three bytes each in WRAM bank 3.
wHudPaletteComponents:
	ds 3937

SECTION "wram4", WRAMX[$d000], BANK[4]

	ds 3584
; Page of draw-record chain heads indexed by the ground Y coordinate.
wDrawListBuckets:
	ds 255
; Last draw-list bucket and the first one processed, also used by screen-relative sprites.
wDrawListLastBucket:
	ds 1
; Page of seven-byte draw-list records, with offset zero reserved as the end of a chain.
wDrawListRecords:
	ds 256

SECTION "wram7", WRAMX[$d000], BANK[7]

; Buffer for SaveMusicState: 82 bytes of playback state, wMusicFlags onwards
wMusicStateBuffer:
	ds 3840
; ROM bank of the audio driver, restored after reading music or sample data
wAudioBank:
	ds 1
; Low byte of the HRAM address that shadows the ROM bank, used by SoundSetRomBank
wAudioBankShadow:
	ds 1
; $f5 while the audio driver is initialized
wAudioReady:
	ds 1
; State of the audio driver's random number generator
wAudioRandom:
	ds 1
; Init flags: bit 0 refresh length counters, $81 handle CGB double speed
wAudioOptions:
	ds 1
; Frames until the next length counter rewrite, channels 0 and 1. RefreshLengthCounters reaches them by counting down from wLengthRefreshTimerWave
wLengthRefreshTimersTone:
	ds 2
; Frames until the next length counter rewrite of channel 2. The timers of channels 1 and 0 are the two bytes below it
wLengthRefreshTimerWave:
	ds 1
; Start value of the timer (rTIMA and rTMA) while it streams a wave sample: $80 in double speed, else 0
wStreamTimerReload:
	ds 1
; Per channel: bit 0 vibrato, 1 sound effect, 2 pitch slide, 3 and 4 sawtooth, 5 new pitch, 6 pitch written, 7 sounding
wChannelFlags:
	ds 4
; Per channel: bit 0 attack, 1 decay, 2 sustain, 3 release, 4 hold after attack, 5 new volume, 7 released
wEnvelopeFlags:
	ds 4
; Left and right output bits of all channels as written to rAUDTERM
wChannelPanning:
	ds 1
; Per channel: last value for the frequency high register
wChannelPeriodHigh:
	ds 3
; Per tone channel, 2 bytes: fraction, then note
wChannelPitch:
	ds 8
; Per tone channel, 2 bytes: pitch change of this frame from vibrato and sawtooth
wChannelPitchEffect:
	ds 6
; Per tone channel, 2 bytes: offset added to wChannelPitch
wChannelPitchOffset:
	ds 6
; Per tone channel, 2 bytes: pitch of the previous note, for slides
wChannelLastPitch:
	ds 6
; Per channel: volume last written to the hardware, byte 2 is the wave channel
wChannelOutputVolume:
	ds 4
; Flags that instrument scripts set with opcode $1a
wScriptFlags:
	ds 1
; Six words: slide or vibrato step per tone channel, then the second sawtooth
wPitchEffectSteps:
	ds 6
; Per tone channel, 2 bytes: frames left of a slide, or of a vibrato half period
wPitchEffectTimers:
	ds 6
; Six words: vibrato half period or sawtooth limit
wPitchEffectLimits:
	ds 6
; Per tone channel, 2 bytes: vibrato offset or slide target
wPitchEffectValues:
	ds 6
; Six words: accumulators of the sawtooth pitch effects
wSawtoothValues:
	ds 12
; Per channel, 2 bytes: next field of the envelope record
wEnvelopePointers:
	ds 8
; Per channel, 2 bytes: envelope level in 8.8, high byte is the volume
wEnvelopeLevels:
	ds 8
; Per channel, 2 bytes: signed change of the envelope level per frame
wEnvelopeRates:
	ds 8
; Per channel: envelope volume 0 to 15
wEnvelopeVolumes:
	ds 4
; Wave channel: bit 0 pulse sweep, bit 4 one-shot stream, bit 6 timer stream, bit 7 frame stream
wSampleMode:
	ds 1
; ROM bank of the wave sample, also the current pulse width during a sweep
wSampleBank:
	ds 1
; Wave sample read address, also the signed pulse width step during a sweep
wSamplePointer:
	ds 2
; 16-byte blocks left in the sample, also the lower pulse width limit
wSampleBlocks:
	ds 2
; Upper limit of the pulse width sweep
wPulseWidthMax:
	ds 1
; Pulse width of the sweep in 8.8. During a timer stream the address of the routine called after the last block, or 0
wPulseWidth:
	ds 2
; Wave RAM fill byte the pulse was built with, also a sample's silent repeat count
wWaveFill:
	ds 1
; Per channel, 2 bytes: next instrument script byte, 0 if none
wScriptPointers:
	ds 8
; Per channel, 2 bytes: script to run on release, 0 if none
wReleaseScripts:
	ds 8
; Per channel: passes done by the script's loop opcode
wScriptLoopCounters:
	ds 4
; Per channel, 2 bytes: frames left of the script's wait opcode
wScriptWaits:
	ds 8
; Script read pointer while a channel's script runs
wScriptCursor:
	ds 2
; Channel 0 to 3 that the driver is working on
wScriptChannel:
	ds 1
; Per channel: priority of the sound that holds it
wChannelPriorities:
	ds 4
; Per channel: handle of the sound effect on it, 0 if none
wEffectHandles:
	ds 4
; Handle given to the latest sound effect
wLastEffectHandle:
	ds 1
; Bits 0-3 lane has an order list, 4 paused, 5 and 6 channel alternation, 7 playing. Start of the saved music state
wMusicFlags:
	ds 1
; Address of the playing track's sequence header
wTrackAddress:
	ds 2
; ROM bank of the playing track
wTrackBank:
	ds 1
; Sequencer ticks per frame in 8.8, made from the track's beats per minute
wTrackTempo:
	ds 2
; Two bits per sequencer lane: the channel its last note got
wLaneChannels:
	ds 1
; Per lane: instrument number
wLaneInstruments:
	ds 4
; Address of the track's table from song instrument to driver instrument
wTrackInstrumentMap:
	ds 2
; Per lane, 2 bytes: current record of the order list
wLaneOrderPointers:
	ds 8
; Per lane: pattern number of the next order record, $fe jump, $ff stop
wLanePatterns:
	ds 4
; Per lane, 3 bytes: time until the next order record, fraction first
wLaneOrderTimers:
	ds 12
; Per lane, 2 bytes: read pointer into the pattern
wLanePatternPointers:
	ds 8
; Bits 0-3 lane is reading a pattern, bits 4-7 its note is held
wLaneActive:
	ds 1
; Per lane, 3 bytes: time until the next pattern event, fraction first
wLaneEventTimers:
	ds 12
; Per lane: note before the current one
wPreviousNotes:
	ds 4
; Per lane: note of the latest pattern event
wCurrentNotes:
	ds 4
; Per lane, 3 bytes: time until the note is released, fraction first
wNoteGateTimers:
	ds 12
; Per channel: volume of the note or effect, 0 to 15
wChannelVolumes:
	ds 4
; Low nibble music volume, high nibble sound effect volume
wMasterVolumes:
	ds 1
; Six bytes of scratch space: lane index, multiply and divide operands
wSoundTemp:
	ds 5
; Buttons that end PlayPcmLoop
wPcmAbortButtons:
	ds 2

SECTION "hram", HRAM[$ff80]

; Routine that copies the sprite list to OAM, written by InitializeSystem
hOamDma:
	ds 10
; 1 on a Game Boy Color
hIsColor:
	ds 1
; Shadow of the mapped ROM bank
hRomBank:
	ds 1
; Set by the VBlank interrupt
hFrameDone:
	ds 1
; Frames shown by RunFrames
hFrameCounter:
	ds 2
; See Random
hRandom:
	ds 2
; Eight scratch bytes. Each has one name per use, the routines that share a byte never need it at the same time.
hSpawnCellX:         ; column of the map cell being looked at, passed to its spawn routine
hSavedBank:          ; ROM or WRAM bank to map again
hCameraStepFrac:     ; fraction of the wanted camera step on one axis, unused if the step is capped
hFadeLevel:          ; fade amount, added to each color value to index its fade table
hCellsLeft:          ; map cells still to draw in the loop, one more follows it
hPartsLeft:          ; sprite parts still to expand
hControlBits:        ; control byte of slot 2, then XORed with those of slots 3 and 4
hUnpackToken:        ; first byte of a copy token, rotated right by one bit
hWaypointAhead:      ; set by FollowWaypoint: 1 if the waypoint is still ahead, 0 if just reached, unchanged without one
hDialogLines:        ; index of the last dialog line, at least 4
hMenuIndent:         ; left margin of the menu text
hHazardTick:         ; ticks until the falling hazard timers count
hCycleColor:         ; byte offset of the cycling color in wPalettes
hTileBank:           ; VRAM bank of the tile to change
	ds 1
hSpawnCellY:         ; row of that cell
hNewCameraCellY:     ; row of the camera after this update, with wScrollYOffset
hDrawFrame:          ; frame index to queue
hDrawAttributes:     ; attributes of the sprite being expanded
hCycleColors:        ; address of the colors to cycle through
hTileAddress:        ; address of the tile to change
	ds 1
hCycleColorsHi:      ; high byte
hTileAddressHi:      ; high byte
hDropMask:           ; pickups that a container may drop
hBossNode:           ; address of the list node of the boss
hOrbitFrac:          ; fraction of the orbit phase in hObjAngle
	ds 1
hBossNodeHi:         ; high byte
hTile2Bank:          ; VRAM bank of the second tile to scroll
hTextBankWrapped:    ; 1 once hNextTextTile has wrapped around, from VRAM bank 1 to bank 0
	ds 1
hTile2Address:       ; address of the second tile to scroll
hRangeLimit:         ; limit of the range test
hCounterThreshold:   ; counter value that triggers the cell
hDuelistUnused:      ; cleared at the start and never read. The range test leaves hRangeLimit here
hSparkIgnoresWalls:  ; nonzero if the spark flies through walls
hPickupKind:         ; 0 one Force, 1 health, 2 ammunition, 3 and above full Force
hTurretTurn:         ; signed turn per step of a turret that is off. The range test of the scan state overwrites it
hMarkerTarget:       ; wTargetSerial the marker belongs to
hNextTextTile:       ; next free tile for cutscene text
	ds 1
hTile2AddressHi:     ; high byte
hSpawnParam1:        ; first parameter of an extra spawn, often its waypoint
hWaypointParam:      ; first byte of the waypoint that FollowWaypoint checks
hTurretTurnTimer:    ; ticks until the turret turns another way
hPictureShown:       ; nonzero while a cutscene picture is open
	ds 1
hSpawnParam2:        ; second parameter of an extra spawn, often its speed
hGroundCell:         ; high byte of the map cell under the object, bit 0 belongs to the metatile. Unchanged outside the map
hDialogScroll:       ; first visible line of the dialog
hTurretSparkTimer:   ; ticks until the next spark
hTextShown:          ; nonzero while cutscene text is open
	ds 1
hSpawnParam3:        ; third parameter of an extra spawn, often its object list
hGroundTile:         ; special type of the ground: value in wCellTypes - 8 if that is $0a or more, else 0
hSequenceFlags:      ; bit 0: no button skips, bit 1: no wait for the sound
hAmbientSoundId:     ; sound of the source
hHazardIdleTimer:    ; counts down and restarts with 4 to 11. Its only effect is the call of Random
hWaitForMusic:       ; nonzero if a timed screen stays longer while music plays. A button still ends it
	ds 1
; Bytes used in the sprite list
hOamUsed:
	ds 1
; ROM bank of current level metatile graphics
hTilesetBank:
	ds 1
; High byte of current level metatile table base in hTilesetBank
hTilesetBaseHi:
	ds 1
; Current map width in cells
hMapWidth:
	ds 1
; Current map height in cells
hMapHeight:
	ds 1
; Low byte of map width in pixels.
hMapWidthPixelsLo:
	ds 1
; High byte of map width in pixels.
hMapWidthPixelsHi:
	ds 1
; Low byte of map height in pixels.
hMapHeightPixelsLo:
	ds 1
; High byte of map height in pixels.
hMapHeightPixelsHi:
	ds 1
; Camera world X low byte
hCameraX:
	ds 1
; Camera world X high byte
hCameraXHi:
	ds 1
; Camera world Y low byte
hCameraY:
	ds 1
; Camera world Y high byte
hCameraYHi:
	ds 1
; Camera world X subpixel fraction
hCameraXFrac:
	ds 1
; Camera world Y subpixel fraction
hCameraYFrac:
	ds 1
; Low byte of 52 minus camera world X, added to world X when queuing a sprite.
hDrawOriginX:
	ds 1
; High byte of 52 minus camera world X.
hDrawOriginXHi:
	ds 1
; Low byte of 64 minus camera world Y and the signed vertical scroll offset.
hDrawOriginY:
	ds 1
; High byte of 64 minus camera world Y and the signed vertical scroll offset.
hDrawOriginYHi:
	ds 1
; Low eight bits of the camera X coordinate in 16-pixel metatile columns, cached across scroll updates.
hCameraCellX:
	ds 1
; Low eight bits of the displayed camera Y coordinate in 16-pixel metatile rows, cached across scroll updates.
hCameraCellY:
	ds 1
; Negated camera origin X in cells, used for screen bounds check
hNegCamCellX:
	ds 1
; Negated camera origin Y in cells, used for screen bounds check
hNegCamCellY:
	ds 1
; VBlanks since the last frame of the main loop
hVBlankCount:
	ds 1
; Low byte of the next five-register LCD update row pointer.
hLcdRegisterRowLo:
	ds 1
; High byte of the next five-register LCD update row pointer.
hLcdRegisterRowHi:
	ds 1
; Current object type: byte offset into ObjectUpdateRoutines, three times the entry number
hObjType:
	ds 1
; Current object state, even jump-table index (bit 7 often a flag)
hObjState:
	ds 1
; Low byte of the wObjectUpdateList that the current object is on, 0 when free
hObjList:
	ds 1
; Saved or parent object world X low byte
hSpawnX:
	ds 1
; Saved or parent object world X high byte
hSpawnXHi:
	ds 1
; Saved or parent object world Y low byte
hSpawnY:
	ds 1
; Saved or parent object world Y high byte
hSpawnYHi:
	ds 1
; Saved or parent object height Z above ground
hSpawnZ:
	ds 1
; Saved or parent object X subpixel fraction
hSpawnXFrac:
	ds 1
; Saved or parent object Y subpixel fraction
hSpawnYFrac:
	ds 1
; Saved or parent firing angle (0..31)
hSpawnAngle:
	ds 1
; Current object sprite OAM attributes and palette byte
hObjAttr:
	ds 1
; Scroll position on screen
hShownScrollX:
	ds 1
hShownScrollY:
	ds 1
; Saved low byte of the palette source address reloaded into the STAT handler.
hRasterSpanSource:
	ds 1
; Saved high byte of the palette source address reloaded into the STAT handler.
hRasterSpanSourceHi:
	ds 1
; LYC scanline that starts the raster palette handler.
hRasterSpanStartLine:
	ds 1
; Initial scanline count copied to hRasterLinesRemaining at the start of the span.
hRasterSpanLineCount:
	ds 1
; Countdown decremented each time the RAM HBlank handler uploads a palette entry.
hRasterLinesRemaining:
	ds 1
; LYC scanline for the handler at wStatMidPtr after palette updates, moved with the dialog window.
hStatMidLyc:
	ds 1
; LYC line where StatHandlerMid chains to wStatNextPtr (0 ends frame)
hStatNextLyc:
	ds 1
; rSCY value written by StatHandlerMid
hStatMidScy:
	ds 1
; rSCY value written by StatHandlerLower
hStatLowerScy:
	ds 1
; Current object world X low byte
hObjX:
	ds 1
; Current object world X high byte
hObjXHi:
	ds 1
; Current object world Y low byte
hObjY:
	ds 1
; Current object world Y high byte
hObjYHi:
	ds 1
; Current object height Z above ground
hObjZ:
	ds 1
; Current object X subpixel fraction
hObjXFrac:
	ds 1
; Current object Y subpixel fraction
hObjYFrac:
	ds 1
; Current object X velocity low byte (signed 8.8)
hObjVelX:
	ds 1
; Current object X velocity high byte (signed 8.8)
hObjVelXHi:
	ds 1
; Current object Y velocity low byte (signed 8.8)
hObjVelY:
	ds 1
; Current object Y velocity high byte (signed 8.8)
hObjVelYHi:
	ds 1
; Current object height fraction added to the low byte of Z velocity by UpdateObjectZ
hObjZFrac:
	ds 1
; Current object signed 8.8 vertical velocity low byte
hObjVelZ:
	ds 1
; Current object signed 8.8 vertical velocity high byte
hObjVelZHi:
	ds 5
; Current object animation frame or map-script step index
hObjFrame:
	ds 1
; Current object animation or script pointer low byte (in bank 3)
hObjAnim:
	ds 1
; Current object animation or script pointer high byte (in bank 3)
hObjAnimHi:
	ds 1
; Current object animation or script timer fractional byte
hObjAnimFrac:
	ds 1
; Current object animation timer integer byte or map-stamp index
hObjAnimPos:
	ds 1
; Current object facing angle (0..31)
hObjAngle:
	ds 1
; Map tile recorded by collision resolution for later player ground handling
hLastCollisionTile:
	ds 1
; Map animation increment, rotation increment or falling hazard repeat interval.
hObjRate:
	ds 1
; Collision pushbox radius class (0 disabled, <8 radius-8, >=8 radius-16)
hObjPushRadius:
	ds 1
; Current object waypoint index ($ff = none)
hObjWaypoint:
	ds 1
; Current object speed tier (<$80 1x, <$c0 2x, >=$c0 4x)
hObjSpeed:
	ds 1
; Frames until object recomputes steering velocity toward waypoint
hObjSteerTimer:
	ds 1
; Prev node pointer low byte in active projectile linked list
hObjPrev:
	ds 1
; Prev node pointer high byte in active projectile list ($ff = unlinked)
hObjPrevHi:
	ds 1
; Next node pointer low byte in active projectile linked list
hObjNext:
	ds 1
; Next node pointer high byte in active projectile linked list
hObjNextHi:
	ds 1
; Object-specific countdown or removal condition, remaining flight ticks for bolts
hObjCountdown:
	ds 1
; Low byte of the frame table address passed to AdvanceAnimFrame for looping sprites.
hObjFrameTable:
	ds 1
; High byte of the sprite frame table address, reused by bolts as the already deflected flag.
hObjFrameTableHi:
	ds 1
; Distance in X between the object and the player, without sign
hPlayerDx:
	ds 1
; High byte of the distance in X, 0
hPlayerDxHi:
	ds 1
; Twice the distance in Y between the object and the player, without sign
hPlayerDy:
	ds 1
; High byte of the doubled distance in Y, 0
hPlayerDyHi:
	ds 1
; Signs of the vector from the player to the object, written by CheckPlayerInRange
hPlayerQuad:
	ds 1
; Direction from the player to the object, 0 to 31. Enemies flip it with xor $10 to face the player
hPlayerAngle:
	ds 1
; Sprite animation speed doubled for AdvanceAnimFrame or frame counter mask for periodic updates.
hObjAnimRate:
	ds 1
; Hover height in half pixels, bounce velocity low byte or object countdown.
hObjVar1:
	ds 1
; Fire delay, emitter timer, hover heading, menu animation tick, rotation fraction or bounce velocity high byte.
hObjVar2:
	ds 1
; Remaining enemy or boss hits, reused as the fractional height during a bounce.
hObjVar3:
	ds 1
; Distance from current object to player ($ff = out of range)
hPlayerDist:
	ds 1
; Step in DroidekaShieldFrames, 0 without a shield
hDroidekaShieldFrame:
	ds 1
; Map-object grid cell X coordinate
hObjCellX:
	ds 1
; Map-object grid cell Y coordinate
hObjCellY:
	ds 1
; Room counter index for switches and targets or the step of a sequence switch.
hObjCounterIndex:
	ds 1
; Matching heading ticks during pursuit or close range ticks during attack.
hHoverPhaseTicks:
	ds 1
