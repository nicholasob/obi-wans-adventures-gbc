; Level 1 descriptor: 32 six-byte room entry records (copied to wLevelRoomEntries),
; room count (10), and 10 thirty-byte room records read by LoadRoomMap.
Level1Descriptor:
	from_rom 3f:5246
	from_rom room_entry, 19
	ds 13 * 6, $ff ; unused entries
	db ? ; room count
	room_desc ?, Level1Room00Cells, Level1Room00CellTypes, ?, Level1Room00Tiles, Level1Room00Spawns, Level1Room00Waypoints, ?, Level1Room00Params, ?, Level1Room00Anim, Level1Room00Map
	room_desc ?, Level1Room01Cells, Level1Room01CellTypes, ?, Level1Room01Tiles, Level1Room01Spawns, Level1Room01Waypoints, ?, Level1Room01Params, ?, Level1Room01Anim, Level1Room01Map
	room_desc ?, Level1Room02Cells, Level1Room02CellTypes, ?, Level1Room02Tiles, Level1Room02Spawns, Level1Room02Waypoints, ?, Level1Room02Params, ?, Level1Room02Anim, Level1Room02Map
	room_desc ?, Level1Room03Cells, Level1Room03CellTypes, ?, Level1Room03Tiles, Level1Room03Spawns, Level1Room03Waypoints, ?, Level1Room03Params, ?, Level1Room03Anim, Level1Room03Map
	room_desc ?, Level1Room04Cells, Level1Room04CellTypes, ?, Level1Room04Tiles, Level1Room04Spawns, Level1Room04Waypoints, ?, Level1Room04Params, ?, Level1Room04Anim, Level1Room04Map
	room_desc ?, Level1Room05Cells, Level1Room05CellTypes, ?, Level1Room05Tiles, Level1Room05Spawns, Level1Room05Waypoints, ?, Level1Room05Waypoints, ?, Level1Room05Anim, Level1Room05Map
	room_desc ?, Level1Room06Cells, Level1Room06CellTypes, ?, Level1Room06Tiles, Level1Room06Spawns, Level1Room06Waypoints, ?, Level1Room06Params, ?, Level1Room06Anim, Level1Room06Map
	room_desc ?, Level1Room07Cells, Level1Room07CellTypes, ?, Level1Room07Tiles, Level1Room07Spawns, Level1Room07Waypoints, ?, Level1Room07Params, ?, Level1Room07Anim, Level1Room07Map
	room_desc ?, Level1Room08Cells, Level1Room08CellTypes, ?, Level1Room08Tiles, Level1Room08Spawns, Level1Room08Waypoints, ?, Level1Room08Params, ?, Level1Room08Anim, Level1Room08Map
	room_desc ?, Level1Room09Cells, Level1Room09CellTypes, ?, Level1Room09Tiles, Level1Room09Spawns, Level1Room09Waypoints, ?, Level1Room09Params, ?, Level1Room09Anim, Level1Room09Map

; Level 2 descriptor: 32 six-byte room entry records (copied to wLevelRoomEntries),
; room count (11), and 11 thirty-byte room records read by LoadRoomMap.
Level2Descriptor:
	from_rom 3f:5433
	from_rom room_entry, 11
	ds 1 * 6, $ff ; unused entries
	from_rom room_entry, 5
	ds 1 * 6, $ff ; unused entries
	from_rom room_entry, 1
	ds 1 * 6, $ff ; unused entries
	from_rom room_entry, 3
	ds 7 * 6, $ff ; unused entries
	from_rom room_entry, 1
	ds 1 * 6, $ff ; unused entries
	db ? ; room count
	room_desc ?, Level2Room00Cells, Level2Room00CellTypes, ?, Level2Room00Tiles, Level2Room00Spawns, Level2Room00Waypoints, ?, Level2Room00Waypoints, ?, Level2Room00Anim, Level2Room00Map
	room_desc ?, Level2Room01Cells, Level2Room01CellTypes, ?, Level2Room01Tiles, Level2Room01Spawns, Level2Room01Waypoints, ?, Level2Room01Params, ?, Level2Room01Anim, Level2Room01Map
	room_desc ?, Level2Room02Cells, Level2Room02CellTypes, ?, Level2Room02Tiles, Level2Room02Spawns, Level2Room02Waypoints, ?, Level2Room02Params, ?, Level2Room02Anim, Level2Room02Map
	room_desc ?, Level2Room03Cells, Level2Room03CellTypes, ?, Level2Room03Tiles, Level2Room03Spawns, Level2Room03Waypoints, ?, Level2Room03Params, ?, Level2Room03Anim, Level2Room03Map
	room_desc ?, Level2Room04Cells, Level2Room04CellTypes, ?, Level2Room04Tiles, Level2Room04Spawns, Level2Room04Waypoints, ?, Level2Room04Params, ?, Level2Room04Anim, Level2Room04Map
	room_desc ?, Level2Room05Cells, Level2Room05CellTypes, ?, Level2Room05Tiles, Level2Room05Spawns, Level2Room05Waypoints, ?, Level2Room05Params, ?, Level2Room05Anim, Level2Room05Map
	room_desc ?, Level2Room06Cells, Level2Room06CellTypes, ?, Level2Room06Tiles, Level2Room06Spawns, Level2Room06Waypoints, ?, Level2Room06Params, ?, Level2Room06Anim, Level2Room06Map
	room_desc ?, Level2Room07Cells, Level2Room07CellTypes, ?, Level2Room07Tiles, Level2Room07Spawns, Level2Room07Waypoints, ?, Level2Room07Params, ?, Level2Room07Anim, Level2Room07Map
	room_desc ?, Level2Room08Cells, Level2Room08CellTypes, ?, Level2Room08Tiles, Level2Room08Spawns, Level2Room08Waypoints, ?, Level2Room08Params, ?, Level2Room08Anim, Level2Room08Map
	room_desc ?, Level2Room09Cells, Level2Room09CellTypes, ?, Level2Room09Tiles, Level2Room09Spawns, Level2Room09Waypoints, ?, Level2Room09Params, ?, Level2Room09Anim, Level2Room09Map
	room_desc ?, Level2Room10Cells, Level2Room10CellTypes, ?, Level2Room10Tiles, Level2Room10Spawns, Level2Room10Waypoints, ?, Level2Room10Params, ?, Level2Room10Anim, Level2Room10Map

; Level 3 descriptor: 32 six-byte room entry records (copied to wLevelRoomEntries),
; room count (5), and 5 thirty-byte room records read by LoadRoomMap.
Level3Descriptor:
	from_rom 3f:563e
	from_rom room_entry, 9
	ds 23 * 6, $ff ; unused entries
	db ? ; room count
	room_desc ?, Level3Room00Cells, Level3Room00CellTypes, ?, Level3Room00Tiles, Level3Room00Spawns, Level3Room00Waypoints, ?, Level3Room00Waypoints, ?, Level3Room00Anim, Level3Room00Map
	room_desc ?, Level3Room01Cells, Level3Room01CellTypes, ?, Level3Room01Tiles, Level3Room01Spawns, Level3Room01Waypoints, ?, Level3Room01Waypoints, ?, Level3Room01Anim, Level3Room01Map
	room_desc ?, Level3Room02Cells, Level3Room02CellTypes, ?, Level3Room02Tiles, Level3Room02Spawns, Level3Room02Waypoints, ?, Level3Room02Waypoints, ?, Level3Room02Anim, Level3Room02Map
	room_desc ?, Level3Room03Cells, Level3Room03CellTypes, ?, Level3Room03Tiles, Level3Room03Spawns, Level3Room03Waypoints, ?, Level3Room03Waypoints, ?, Level3Room03Anim, Level3Room03Map
	room_desc ?, Level3Room04Cells, Level3Room04CellTypes, ?, Level3Room04Tiles, Level3Room04Spawns, Level3Room04Waypoints, ?, Level3Room04Waypoints, ?, Level3Room04Anim, Level3Room04Map

; Level 4 descriptor: 32 six-byte room entry records (copied to wLevelRoomEntries),
; room count (7), and 7 thirty-byte room records read by LoadRoomMap.
Level4Descriptor:
	from_rom 3f:5795
	from_rom room_entry, 13
	ds 19 * 6, $ff ; unused entries
	db ? ; room count
	room_desc ?, Level4Room00Cells, Level4Room00CellTypes, ?, Level4Room00Tiles, Level4Room00Spawns, Level4Room00Waypoints, ?, Level4Room00Waypoints, ?, Level4Room00Anim, Level4Room00Map
	room_desc ?, Level4Room01Cells, Level4Room01CellTypes, ?, Level4Room01Tiles, Level4Room01Spawns, Level4Room01Waypoints, ?, Level4Room01Params, ?, Level4Room01Anim, Level4Room01Map
	room_desc ?, Level4Room02Cells, Level4Room02CellTypes, ?, Level4Room02Tiles, Level4Room02Spawns, Level4Room02Waypoints, ?, Level4Room02Params, ?, Level4Room02Anim, Level4Room02Map
	room_desc ?, Level4Room03Cells, Level4Room03CellTypes, ?, Level4Room03Tiles, Level4Room03Spawns, Level4Room03Waypoints, ?, Level4Room03Params, ?, Level4Room03Anim, Level4Room03Map
	room_desc ?, Level4Room04Cells, Level4Room04CellTypes, ?, Level4Room04Tiles, Level4Room04Spawns, Level4Room04Waypoints, ?, Level4Room04Waypoints, ?, Level4Room04Anim, Level4Room04Map
	room_desc ?, Level4Room05Cells, Level4Room05CellTypes, ?, Level4Room05Tiles, Level4Room05Spawns, Level4Room05Waypoints, ?, Level4Room05Waypoints, ?, Level4Room05Anim, Level4Room05Map
	room_desc ?, Level4Room06Cells, Level4Room06CellTypes, ?, Level4Room06Tiles, Level4Room06Spawns, Level4Room06Waypoints, ?, Level4Room06Params, ?, Level4Room06Anim, Level4Room06Map

; Level 5 descriptor: 32 six-byte room entry records (copied to wLevelRoomEntries),
; room count (9), and 9 thirty-byte room records read by LoadRoomMap.
Level5Descriptor:
	from_rom 3f:5928
	from_rom room_entry, 14
	ds 18 * 6, $ff ; unused entries
	db ? ; room count
	room_desc ?, Level5Room00Cells, Level5Room00CellTypes, ?, Level5Room00Tiles, Level5Room00Spawns, Level5Room00Waypoints, ?, Level5Room00Waypoints, ?, Level5Room00Anim, Level5Room00Map
	room_desc ?, Level5Room01Cells, Level5Room01CellTypes, ?, Level5Room01Tiles, Level5Room01Spawns, Level5Room01Waypoints, ?, Level5Room01Waypoints, ?, Level5Room01Anim, Level5Room01Map
	room_desc ?, Level5Room02Cells, Level5Room02CellTypes, ?, Level5Room02Tiles, Level5Room02Spawns, Level5Room02Waypoints, ?, Level5Room02Params, ?, Level5Room02Anim, Level5Room02Map
	room_desc ?, Level5Room03Cells, Level5Room03CellTypes, ?, Level5Room03Tiles, Level5Room03Spawns, Level5Room03Waypoints, ?, Level5Room03Waypoints, ?, Level5Room03Anim, Level5Room03Map
	room_desc ?, Level5Room04Cells, Level5Room04CellTypes, ?, Level5Room04Tiles, Level5Room04Spawns, Level5Room04Waypoints, ?, Level5Room04Waypoints, ?, Level5Room04Anim, Level5Room04Map
	room_desc ?, Level5Room05Cells, Level5Room05CellTypes, ?, Level5Room05Tiles, Level5Room05Spawns, Level5Room05Waypoints, ?, Level5Room05Params, ?, Level5Room05Anim, Level5Room05Map
	room_desc ?, Level5Room06Cells, Level5Room06CellTypes, ?, Level5Room06Tiles, Level5Room06Spawns, Level5Room06Waypoints, ?, Level5Room06Params, ?, Level5Room06Anim, Level5Room06Map
	room_desc ?, Level5Room07Cells, Level5Room07CellTypes, ?, Level5Room07Tiles, Level5Room07Spawns, Level5Room07Waypoints, ?, Level5Room07Params, ?, Level5Room07Anim, Level5Room07Map
	room_desc ?, Level5Room08Cells, Level5Room08CellTypes, ?, Level5Room08Tiles, Level5Room08Spawns, Level5Room08Waypoints, ?, Level5Room08Waypoints, ?, Level5Room08Anim, Level5Room08Map

; Level 6 descriptor: 32 six-byte room entry records (copied to wLevelRoomEntries),
; room count (12), and 12 thirty-byte room records read by LoadRoomMap.
Level6Descriptor:
	from_rom 3f:5af7
	from_rom room_entry, 24
	ds 8 * 6, $ff ; unused entries
	db ? ; room count
	room_desc ?, Level6Room00Cells, Level6Room00CellTypes, ?, Level6Room00Tiles, Level6Room00Spawns, Level6Room00Waypoints, ?, Level6Room00Waypoints, ?, Level6Room00Anim, Level6Room00Map
	room_desc ?, Level6Room01Cells, Level6Room01CellTypes, ?, Level6Room01Tiles, Level6Room01Spawns, Level6Room01Waypoints, ?, Level6Room01Params, ?, Level6Room01Anim, Level6Room01Map
	room_desc ?, Level6Room02Cells, Level6Room02CellTypes, ?, Level6Room02Tiles, Level6Room02Spawns, Level6Room02Waypoints, ?, Level6Room02Waypoints, ?, Level6Room02Anim, Level6Room02Map
	room_desc ?, Level6Room03Cells, Level6Room03CellTypes, ?, Level6Room03Tiles, Level6Room03Spawns, Level6Room03Waypoints, ?, Level6Room03Params, ?, Level6Room03Anim, Level6Room03Map
	room_desc ?, Level6Room04Cells, Level6Room04CellTypes, ?, Level6Room04Tiles, Level6Room04Spawns, Level6Room04Waypoints, ?, Level6Room04Params, ?, Level6Room04Anim, Level6Room04Map
	room_desc ?, Level6Room05Cells, Level6Room05CellTypes, ?, Level6Room05Tiles, Level6Room05Spawns, Level6Room05Waypoints, ?, Level6Room05Params, ?, Level6Room05Anim, Level6Room05Map
	room_desc ?, Level6Room06Cells, Level6Room06CellTypes, ?, Level6Room06Tiles, Level6Room06Spawns, Level6Room06Waypoints, ?, Level6Room06Waypoints, ?, Level6Room06Anim, Level6Room06Map
	room_desc ?, Level6Room07Cells, Level6Room07CellTypes, ?, Level6Room07Tiles, Level6Room07Spawns, Level6Room07Waypoints, ?, Level6Room07Params, ?, Level6Room07Anim, Level6Room07Map
	room_desc ?, Level6Room08Cells, Level6Room08CellTypes, ?, Level6Room08Tiles, Level6Room08Spawns, Level6Room08Waypoints, ?, Level6Room08Waypoints, ?, Level6Room08Anim, Level6Room08Map
	room_desc ?, Level6Room09Cells, Level6Room09CellTypes, ?, Level6Room09Tiles, Level6Room09Spawns, Level6Room09Waypoints, ?, Level6Room09Params, ?, Level6Room09Anim, Level6Room09Map
	room_desc ?, Level6Room10Cells, Level6Room10CellTypes, ?, Level6Room10Tiles, Level6Room10Spawns, Level6Room10Waypoints, ?, Level6Room10Params, ?, Level6Room10Anim, Level6Room10Map
	room_desc ?, Level6Room11Cells, Level6Room11CellTypes, ?, Level6Room11Tiles, Level6Room11Spawns, Level6Room11Waypoints, ?, Level6Room11Params, ?, Level6Room11Anim, Level6Room11Map

; Level 7 descriptor: 32 six-byte room entry records (copied to wLevelRoomEntries),
; room count (10), and 10 thirty-byte room records read by LoadRoomMap.
Level7Descriptor:
	from_rom 3f:5d20
	from_rom room_entry, 22
	ds 3 * 6, $ff ; unused entries
	from_rom room_entry, 1
	ds 5 * 6, $ff ; unused entries
	from_rom room_entry, 1
	db ? ; room count
	room_desc ?, Level7Room00Cells, Level7Room00CellTypes, ?, Level7Room00Tiles, Level7Room00Spawns, Level7Room00Waypoints, ?, Level7Room00Waypoints, ?, Level7Room00Anim, Level7Room00Map
	room_desc ?, Level7Room01Cells, Level7Room01CellTypes, ?, Level7Room01Tiles, Level7Room01Spawns, Level7Room01Waypoints, ?, Level7Room01Waypoints, ?, Level7Room01Anim, Level7Room01Map
	room_desc ?, Level7Room02Cells, Level7Room02CellTypes, ?, Level7Room02Tiles, Level7Room02Spawns, Level7Room02Waypoints, ?, Level7Room02Waypoints, ?, Level7Room02Anim, Level7Room02Map
	room_desc ?, Level7Room03Cells, Level7Room03CellTypes, ?, Level7Room03Tiles, Level7Room03Spawns, Level7Room03Waypoints, ?, Level7Room03Waypoints, ?, Level7Room03Anim, Level7Room03Map
	room_desc ?, Level7Room04Cells, Level7Room04CellTypes, ?, Level7Room04Tiles, Level7Room04Spawns, Level7Room04Waypoints, ?, Level7Room04Waypoints, ?, Level7Room04Anim, Level7Room04Map
	room_desc ?, Level7Room05Cells, Level7Room05CellTypes, ?, Level7Room05Tiles, Level7Room05Spawns, Level7Room05Waypoints, ?, Level7Room05Waypoints, ?, Level7Room05Anim, Level7Room05Map
	room_desc ?, Level7Room06Cells, Level7Room06CellTypes, ?, Level7Room06Tiles, Level7Room06Spawns, Level7Room06Waypoints, ?, Level7Room06Waypoints, ?, Level7Room06Anim, Level7Room06Map
	room_desc ?, Level7Room07Cells, Level7Room07CellTypes, ?, Level7Room07Tiles, Level7Room07Spawns, Level7Room07Waypoints, ?, Level7Room07Waypoints, ?, Level7Room07Anim, Level7Room07Map
	room_desc ?, Level7Room08Cells, Level7Room08CellTypes, ?, Level7Room08Tiles, Level7Room08Spawns, Level7Room08Waypoints, ?, Level7Room08Params, ?, Level7Room08Anim, Level7Room08Map
	room_desc ?, Level7Room09Cells, Level7Room09CellTypes, ?, Level7Room09Tiles, Level7Room09Spawns, Level7Room09Waypoints, ?, Level7Room09Waypoints, ?, Level7Room09Anim, Level7Room09Map

; Level 8 descriptor: 32 six-byte room entry records (copied to wLevelRoomEntries),
; room count (11), and 11 thirty-byte room records read by LoadRoomMap.
Level8Descriptor:
	from_rom 3f:5f0d
	from_rom room_entry, 20
	ds 12 * 6, $ff ; unused entries
	db ? ; room count
	room_desc ?, Level8Room00Cells, Level8Room00CellTypes, ?, Level8Room00Tiles, Level8Room00Spawns, Level8Room00Waypoints, ?, Level8Room00Waypoints, ?, Level8Room00Anim, Level8Room00Map
	room_desc ?, Level8Room01Cells, Level8Room01CellTypes, ?, Level8Room01Tiles, Level8Room01Spawns, Level8Room01Waypoints, ?, Level8Room01Waypoints, ?, Level8Room01Anim, Level8Room01Map
	room_desc ?, Level8Room02Cells, Level8Room02CellTypes, ?, Level8Room02Tiles, Level8Room02Spawns, Level8Room02Waypoints, ?, Level8Room02Waypoints, ?, Level8Room02Anim, Level8Room02Map
	room_desc ?, Level8Room03Cells, Level8Room03CellTypes, ?, Level8Room03Tiles, Level8Room03Spawns, Level8Room03Waypoints, ?, Level8Room03Waypoints, ?, Level8Room03Anim, Level8Room03Map
	room_desc ?, Level8Room04Cells, Level8Room04CellTypes, ?, Level8Room04Tiles, Level8Room04Spawns, Level8Room04Waypoints, ?, Level8Room04Waypoints, ?, Level8Room04Anim, Level8Room04Map
	room_desc ?, Level8Room05Cells, Level8Room05CellTypes, ?, Level8Room05Tiles, Level8Room05Spawns, Level8Room05Waypoints, ?, Level8Room05Waypoints, ?, Level8Room05Anim, Level8Room05Map
	room_desc ?, Level8Room06Cells, Level8Room06CellTypes, ?, Level8Room06Tiles, Level8Room06Spawns, Level8Room06Waypoints, ?, Level8Room06Params, ?, Level8Room06Anim, Level8Room06Map
	room_desc ?, Level8Room07Cells, Level8Room07CellTypes, ?, Level8Room07Tiles, Level8Room07Spawns, Level8Room07Waypoints, ?, Level8Room07Params, ?, Level8Room07Anim, Level8Room07Map
	room_desc ?, Level8Room08Cells, Level8Room08CellTypes, ?, Level8Room08Tiles, Level8Room08Spawns, Level8Room08Waypoints, ?, Level8Room08Waypoints, ?, Level8Room08Anim, Level8Room08Map
	room_desc ?, Level8Room09Cells, Level8Room09CellTypes, ?, Level8Room09Tiles, Level8Room09Spawns, Level8Room09Waypoints, ?, Level8Room09Params, ?, Level8Room09Anim, Level8Room09Map
	room_desc ?, Level8Room10Cells, Level8Room10CellTypes, ?, Level8Room10Tiles, Level8Room10Spawns, Level8Room10Waypoints, ?, Level8Room10Waypoints, ?, Level8Room10Anim, Level8Room10Map

; Level 9 descriptor: 32 six-byte room entry records (copied to wLevelRoomEntries),
; room count (2), and 2 thirty-byte room records read by LoadRoomMap.
Level9Descriptor:
	from_rom 3f:6118
	from_rom room_entry, 2
	ds 30 * 6, $ff ; unused entries
	db ? ; room count
	room_desc ?, Level9Room00Cells, Level9Room00CellTypes, ?, Level9Room00Tiles, Level9Room00Spawns, Level9Room00Waypoints, ?, Level9Room00Params, ?, Level9Room00Anim, Level9Room00Map
	room_desc ?, Level9Room01Cells, Level9Room01CellTypes, ?, Level9Room01Tiles, Level9Room01Spawns, Level9Room01Waypoints, ?, Level9Room01Params, ?, Level9Room01Anim, Level9Room01Map
