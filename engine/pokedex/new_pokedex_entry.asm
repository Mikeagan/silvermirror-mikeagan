NewPokedexEntry:
	ldh a, [hMapAnims]
	push af
	xor a
	ldh [hMapAnims], a
	call LowVolume
	call ClearBGPalettes
	call ClearTilemap
	call UpdateSprites
	call ClearSprites
	ld a, [wPokedexStatus]
	push af
	ldh a, [hSCX]
	add POKEDEX_SCX
	ldh [hSCX], a
	xor a
	ld [wPokedexStatus], a
	ld [wPokedexEntryType], a    ; DEXENTRY_LORE (0)
	ld [wPokedexEntryPageNum], a ; Page 1 (0)
	farcall _NewPokedexEntry
	call WaitPressAorB_BlinkCursor

	; --- Display Page 2 ---
	ld a, [wCurPartySpecies]
	ld [wTempSpecies], a
	ld a, 1
	ld [wPokedexEntryPageNum], a ; Page 2 (1)
	farcall DisplayDexEntry
	call WaitBGMap
	call WaitPressAorB_BlinkCursor

	pop af
	ld [wPokedexStatus], a
	call MaxVolume
;	call RotateThreePalettesRight
	farcall Pokedex_BlackOutBG
	ldh a, [hSCX]
	add -POKEDEX_SCX
	ldh [hSCX], a
	call .ReturnFromDexRegistration
	pop af
	ldh [hMapAnims], a
	ret



.ReturnFromDexRegistration:
	call ClearTilemap
	call LoadFontsExtra
	call LoadStandardFont
	farcall Pokedex_PlaceFrontpicTopLeftCorner
	call WaitBGMap2
	farcall GetEnemyMonDVs
	ld a, [hli]
	ld [wTempMonDVs], a
	ld a, [hl]
	ld [wTempMonDVs + 1], a
	ld b, SCGB_TRAINER_OR_MON_FRONTPIC_PALS
	call GetSGBLayout
	call SetPalettes
	ret
