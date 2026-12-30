HealParty:
	xor a
	ld [wCurPartyMon], a
	ld hl, wPartySpecies
.loop
	ld a, [hli]
	cp -1
	jr z, .done
	cp EGG
	jr z, .next

	push hl
	call HealPartyMon
	pop hl

.next
	ld a, [wCurPartyMon]
	inc a
	ld [wCurPartyMon], a
	jr .loop

.done
	ret

HealPartyMon::
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld d, h
	ld e, l

	ld hl, MON_STATUS
	add hl, de
	xor a
	ld [hli], a
	ld [hl], a

	ld hl, MON_MAXHP
	add hl, de

	; bc = MON_HP
	ld b, h
	ld c, l
	dec bc
	dec bc

	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	ld [bc], a

	farcall RestoreAllPP
	ret

ComputeHPBarPixels:
; e = bc * HP_BAR_LENGTH_PX / de
	ld a, b
	or c
	jr z, .zero
	push hl
	xor a
	ldh [hMultiplicand + 0], a
	ld a, b
	ldh [hMultiplicand + 1], a
	ld a, c
	ldh [hMultiplicand + 2], a
	ld a, HP_BAR_LENGTH_PX
	ldh [hMultiplier], a
	call Multiply
	; We need de to be under 256 because hDivisor is only 1 byte.
	ld a, d
	and a
	jr z, .divide
	; divide de and hProduct by 4
	srl d
	rr e
	srl d
	rr e
	ldh a, [hProduct + 2]
	ld b, a
	ldh a, [hProduct + 3]
	srl b
	rr a
	srl b
	rr a
	ldh [hDividend + 3], a
	ld a, b
	ldh [hDividend + 2], a
.divide
	ld a, e
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 3]
	ld e, a
	pop hl
	and a
	ret nz
	ld e, 1
	ret

.zero
	ld e, 0
	ret

AnimateHPBar:
	call WaitBGMap
	call _AnimateHPBar
	call WaitBGMap
	ret
	
DropWildMonHeldItem::
	; Only trigger in wild battles (wBattleMode == 1)
	ld a, [wBattleMode]
	dec a
	ret nz

	; Require player to own ITEM_DROPPER
	ld a, ITEM_DROPPER
	ld [wCurItem], a
	ld hl, wNumItems
	call CheckItem
	ret nc


	; Require ITEM_DROPPER to be toggled ON (EVENT_ITEM_DROPPER_OFF == 0)
	ld de, EVENT_ITEM_DROPPER_OFF
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	ret nz

	; Check if the wild Pokémon is holding an item
	ld a, [wEnemyMonItem]
	and a
	ret z

	; Load item ID and quantity (1) into wCurItem / wItemQuantityChange
	ld [wCurItem], a
	ld [wNamedObjectIndex], a
	ld a, 1
	ld [wItemQuantityChange], a

	; Try to place the item into the player's bag
	ld hl, wNumItems
	call ReceiveItem
	jr nc, .bag_full

	; Clear wEnemyMonItem so it can't be dropped again
	xor a
	ld [wEnemyMonItem], a

	; Load item name into wStringBuffer1 and print message
	call GetItemName
	call CopyName1
	ld de, SFX_ITEM
	call PlaySFX
	call WaitSFX
	ld hl, WildMonDroppedItemText
	jp BattleTextbox

.bag_full
	; Clear wEnemyMonItem so it isn't re-checked
	xor a
	ld [wEnemyMonItem], a

	; Load item name into wStringBuffer1 and print Bag is full message
	call GetItemName
	call CopyName1
	ld hl, WildMonDroppedItemBagFullText
	jp BattleTextbox

WildMonDroppedItemText:
	text "<PLAYER> found"
	line "@"
	text_ram wStringBuffer1
	text "!"
	prompt
	done

WildMonDroppedItemBagFullText:
	text "The wild #MON"
	line "dropped @"
	text_ram wStringBuffer1
	text ","
	para "but the BAG is"
	line "full…"
	prompt
	done

CheckNuggetPokerusOnBattleStart::
	ld a, [wPartyCount]
	and a
	ret z

	ld b, a ; loop counter
	ld c, 0 ; party index
.loop
	push bc

	; Skip Eggs
	ld d, 0
	ld e, c
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	cp EGG
	jr z, .next

	; Check held item
	ld a, c
	ld hl, wPartyMon1Item
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld a, [hl]
	cp NUGGET
	jr nz, .next

	; Check Pokérus byte (skip if currently infected or cured)
	ld bc, MON_POKERUS - MON_ITEM
	add hl, bc
	ld a, [hl]
	and a
	jr nz, .next

	; 10% chance (change to 1 percent or 5 percent if desired)
	call Random
	cp 10 percent
	jr nc, .next

	; Infect with Strain 1, 3 days duration
	ld [hl], $13

.next
	pop bc
	inc c
	dec b
	jr nz, .loop
	ret

RollWildItem::
; Rolls a wild Pokémon's held item and writes it directly to [wEnemyMonItem]
; (also returned in `a` and `b`, since ReturnFarCall restores `a` from before farcall):
; - Forces wBaseItem1 when wBattleType == BATTLETYPE_FORCEITEM
; - Forces wBaseItem1/2 (100%) when wBaseItem1 == wBaseItem2 and non-zero
; - Otherwise: 50% chance of no normal held item (falls back to 5% Berry if itemless),
;   45% chance of wBaseItem1, 5% chance of wBaseItem2
; - 5% chance of a random Berry if both wBaseItem1 and wBaseItem2 are NO_ITEM

	; Save current WRAM bank and switch to the bank holding wBaseItem1/wBaseItem2
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBaseItem1)
	ldh [rSVBK], a

	; Force Item1 when BATTLETYPE_FORCEITEM is set
	ld a, [wBattleType]
	cp BATTLETYPE_FORCEITEM
	ld a, [wBaseItem1]
	jr z, .got_item

	; Force item 100% when wBaseItem1 == wBaseItem2 (and not NO_ITEM)
	and a
	jr z, .roll_random
	ld b, a
	ld a, [wBaseItem2]
	cp b
	jr z, .got_item

.roll_random
	; 50% chance to skip normal held items (checks Berry fallback if itemless)
	call BattleRandom
	cp 50 percent
	jr c, .check_fallback_berry

	; Remaining 50%: 10% chance (5% overall) for wBaseItem2, 90% (45% overall) for wBaseItem1
	call BattleRandom
	cp 10 percent + 1 ; 10% of 50% = 5% Item2
	ld a, [wBaseItem1]
	jr nc, .check_item1
	ld a, [wBaseItem2]
	jr .got_item

.check_item1
	; If wBaseItem1 is non-zero, use it; if NO_ITEM (0), check Berry fallback
	and a
	jr nz, .got_item

.check_fallback_berry
	; Only roll a fallback Berry if both wBaseItem1 and wBaseItem2 are NO_ITEM (0)
	ld hl, wBaseItem1
	ld a, [hli]
	or [hl]
	jr nz, .no_item

	; 5% chance to hold a random Berry from the 8-Berry table below
	call BattleRandom
	cp 5 percent
	jr nc, .no_item

	; Pick a random index from 0..7 (%000..%111) in .WildFallbackBerries
	call BattleRandom
	and %111
	ld c, a
	ld b, 0
	ld hl, .WildFallbackBerries
	add hl, bc
	ld a, [hl]
	jr .got_item

.no_item
	xor a ; NO_ITEM (0)

.got_item
	; Preserve rolled item in `b` while restoring the previous WRAM bank
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	; Write directly to wEnemyMonItem so ReturnFarCall cannot overwrite `a`
	ld [wEnemyMonItem], a
	ret

.WildFallbackBerries:
	db ORAN_BERRY
	db PECHA_BERRY
	db CHERI_BERRY
	db ASPEAR_BERRY
	db RAWST_BERRY
	db PERSIM_BERRY
	db CHESTO_BERRY
	db LEPPA_BERRY


LoadGhostPicIfUnidentified::
	ld b, 0
	ld a, [wBattleType]
	cp BATTLETYPE_GHOST
	ret nz
	ld hl, PokemonGhostPic
	ld de, vTiles2
	lb bc, BANK(PokemonGhostPic), 7 * 7
	predef DecompressGet2bpp
	xor a
	ldh [hGraphicStartTile], a
	hlcoord 12, 0
	lb bc, 7, 7
	predef PlaceGraphic
	ld b, 1
	ret

SetupGhostEnemyName::
	ld hl, .GhostName
	ld de, wEnemyMonNickname
	ld bc, 6
	jp CopyBytes

.GhostName:
	db "GHOST@"

MarkEnemyMonSeenAndCheckReveal::
	; Check if already seen before marking it seen
	ld a, [wTempEnemyMonSpecies]
	dec a
	ld c, a
	ld b, CHECK_FLAG
	ld hl, wPokedexSeen
	predef SmallFarFlagAction
	push bc ; save previous seen state in c (0 = unseen)

	; Now mark species as seen in wPokedexSeen
	ld a, [wTempEnemyMonSpecies]
	dec a
	ld c, a
	ld b, SET_FLAG
	ld hl, wPokedexSeen
	predef SmallFarFlagAction

	pop bc
	ld a, c
	and a
	ret nz ; already seen before

	; Queue reveal message only in wild battles with SILPH_SCOPE for Ghost species
	ld a, [wBattleMode]
	dec a
	ret nz
	ld a, [wBattleType]
	cp BATTLETYPE_GHOST
	ret z

	ld a, [wTempEnemyMonSpecies]
	cp GASTLY
	jr z, .is_ghost
	cp HAUNTER
	jr z, .is_ghost
	cp GENGAR
	jr z, .is_ghost
	cp MISDREAVUS
	jr z, .is_ghost
	cp MISMAGIUS
	ret nz

.is_ghost
	ld a, SILPH_SCOPE
	ld [wCurItem], a
	ld hl, wNumItems
	call CheckItem
	ret nc

	ld a, 1
	ld [wPlayerCharging], a
	ret

PrintSilphScopeRevealIfNeeded::
	ld a, [wPlayerCharging]
	and a
	ret z
	xor a
	ld [wPlayerCharging], a
	ld hl, SilphScopeUnveiledText
	jp StdBattleTextbox


GetWildEnemyHeldItemName::
	ld b, 0
	ld a, [wBattleMode]
	dec a
	ret nz
	ld a, [wBattleType]
	cp BATTLETYPE_GHOST
	ret z
	ld a, [wEnemyMonItem]
	and a
	ret z
	ld [wNamedObjectIndex], a
	call GetItemName
	ld b, 1
	ret
