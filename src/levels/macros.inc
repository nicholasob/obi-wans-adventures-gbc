IF !DEF(LEVEL_MACROS_INC)
DEF LEVEL_MACROS_INC EQU 1

; 30-byte room descriptor in bank 3f, read by LoadRoomMap:
;   \1 = unpacked size of the cell types (wRoomPropertySize)
;   \2 = page-aligned metatile cell table label (low byte is always 0)
;   \3 = packed cell types label
;   \4 = tile reference count
;   \5 = tile reference list label
;   \6 = extra spawn list label
;   \7 = waypoint list label
;   \8 = param stream byte count (skipped by LoadRoomMap)
;   \9 = param stream label
;   \<10> = tile-animation frame count (wMetatileFrameCount, always 4)
;   \<11> = tile-animation pointer table label
;   \<12> = map header/cells/palette label
MACRO room_desc
	dw \1
	db BANK(\2), 0, HIGH(\2)
	farptr \3
	dw \4
	farptr \5
	farptr \6
	farptr \7
	db \8
	farptr \9
	db \<10>
	farptr \<11>
	farptr \<12>
ENDM

; 6-byte place where the player can enter a room, read by LoadAndStartRoom. wRoomEntryIndex picks one of the 32 of a level.
;   room, X (word), Y (word), number of the waypoint the player starts from (hObjWaypoint).
MACRO room_entry
	db \1
	dw \2, \3
	db \4
ENDM

; References to tiles of the background tile pool, which starts at BgTilePool and fills seven banks.
; TransferTilesByGdma reads the high byte of the address, then the low byte combined with the bank.
MACRO tiles
	REPT _NARG
		db HIGH($4000 + (\1) % 1024 * 16), LOW((\1) * 16) | (BANK(BgTilePool) + (\1) / 1024)
		SHIFT
	ENDR
ENDM

; 8-byte extra-spawn list entry read by SpawnExtraObjects. The list ends with $ff:
;   type, X (word), Y (word), three handler parameters.
MACRO spawn_entry
	db \1
	dw \2, \3
	db \4, \5, \6
ENDM

; 6-byte waypoint list entry read by FollowWaypoint. Nothing marks the end of the list:
;   param, X (word), Y (word), next waypoint index ($ff stops).
MACRO waypoint
	db \1
	dw \2, \3
	db \4
ENDM

; 4-byte room tile-animation replacement read by UpdateAnimatedMetatiles. Each frame is a count and that many of them:
;   map cell column, map cell row, replacement metatile index (word).
MACRO anim_entry
	db \1, \2
	dw \3
ENDM

ENDC
