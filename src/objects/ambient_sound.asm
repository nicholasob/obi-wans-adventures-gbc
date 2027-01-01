; Sound IDs indexed by hSpawnParam1. Only one entry precedes the spawner.
AmbientSoundIds:
	db $38

; Place a TYPE_AMBIENT_SOUND sound source at current XY with a ten-tick initial delay.
SpawnAmbientSound:
	call AllocateObjectSlot
	ret c
	ld [hl], TYPE_AMBIENT_SOUND
	inc l
	ld [hl], $00
	inc l
	ld [hl], LOW(wObjectUpdateList3)
	inc l
	save_fields hObjX, hObjXHi, hObjY, hObjYHi
	ldh a, [hSpawnParam1]
	add a, LOW(AmbientSoundIds)
	ld e, a
	ld d, HIGH(AmbientSoundIds)
	ld a, [de]
	ld [hl+], a
	ld [hl], $0a
	ret

; Play the sound at DE with distance attenuation when in range, then delay 32 to 63 ticks.
UpdateAmbientSound:
	push de
	ld h, d
	ld l, e
	load_fields hObjType, hObjState, hObjList
	load_fields hObjX, hObjXHi, hObjY, hObjYHi, hAmbientSoundId, hObjVar2
	ldh a, [hObjVar2]
	dec a
	jr nz, .save
	ld b, $3f
	call CheckPlayerInRange
	; Out of range, save the distance result as the next delay.
	jr c, .save
	srl a
	srl a
	cpl
	add a, $10
	ld b, a
	ldh a, [hAmbientSoundId]
	rst RstPlaySoundAtVolume
	call Random
	and a, $1f
	add a, $20
.save:
	ldh [hObjVar2], a
	pop hl
	save_fields hObjType, hObjState, hObjList
	save_fields hObjX, hObjXHi, hObjY, hObjYHi, hAmbientSoundId, hObjVar2
	ret
