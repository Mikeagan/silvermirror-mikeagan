INCLUDE "engine/pokedex/pokedex_area_page_trees_rocks.asm"
INCLUDE "engine/pokedex/pokedex_area_page_fishing.asm"
INCLUDE "data/wild/non_wildmon_locations.asm"

String_johto_text:
	db "JOHTO:     @"
String_kanto_text:
	db "KANTO:     @"
String_swarm_text:
	db "SWARM:     @"
String_swarm_alt_text:
	db "SWARM E4:  @"

GetActiveGrassBank:
	ld a, [wChallengeMode]
	bit GAME_CHALLENGE_MODE_F, a
	jr nz, .challenge
	ld a, BANK(JohtoGrassWildMons)
	ret
.challenge
	ld a, BANK(JohtoGrassWildMonsChallenge)
	ret

GetActiveWaterBank:
	ld a, [wChallengeMode]
	bit GAME_CHALLENGE_MODE_F, a
	jr nz, .challenge
	ld a, BANK(JohtoWaterWildMons)
	ret
.challenge
	ld a, BANK(JohtoWaterWildMonsChallenge)
	ret

GetActiveContestTable:
	ld a, [wChallengeMode]
	bit GAME_CHALLENGE_MODE_F, a
	jr nz, .challenge
	ld hl, ContestMons
	ld a, BANK(ContestMons)
	ret
.challenge
	ld hl, ContestMonsChallenge
	ld a, BANK(ContestMonsChallenge)
	ret

GetActiveSafariTable:
	ld a, [wChallengeMode]
	bit GAME_CHALLENGE_MODE_F, a
	jr nz, .challenge
	ld hl, SafariMons
	ld a, BANK(SafariMons)
	ret
.challenge
	ld hl, SafariMonsChallenge
	ld a, BANK(SafariMonsChallenge)
	ret


Pokedex_DetailedArea:
	xor a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ld [wPokedexEvoStage2], a ; highest lvl
	ld [wPokedexEvoStage3], a ; lowest lvl
	ld [wStatsScreenFlags], a ; misc counters
	ld a, [wPokedexEntryType]
	cp DEXENTRY_AREA_NONE
	ret z
.checkpoint
	call Pokedex_Clearbox
	farcall DisplayDexMonType_CustomGFX
	ld a, [wPokedexEntryType]
	cp DEXENTRY_AREA_NONE
	jp c, .first
	call Pokedex_PrintPageNum
	ld a, [wPokedexEntryType]

	ld b, a
	ld a, [wChallengeMode]
	bit GAME_CHALLENGE_MODE_F, a
	ld a, b
	jr nz, .challenge_tables

	ld hl, JohtoGrassWildMons
	cp DEXENTRY_AREA_GRASS_JOHTO
	jp z, .grass ; _johto
	ld hl, KantoGrassWildMons
	cp DEXENTRY_AREA_GRASS_KANTO
	jp z, .grass ; _kanto
	ld hl, SwarmGrassWildMons
	cp DEXENTRY_AREA_GRASS_SWARM
	jp z, .grass ; _swarm
	ld hl, SwarmGrassWildMonsAlt
	cp DEXENTRY_AREA_GRASS_SWARM_ALT
	jp z, .grass ; _swarm_alt

	ld hl, JohtoWaterWildMons
	cp DEXENTRY_AREA_SURF_JOHTO
	jp z, .surf
	ld hl, KantoWaterWildMons
	cp DEXENTRY_AREA_SURF_KANTO
	jp z, .surf
	ld hl, SwarmWaterWildMons
	cp DEXENTRY_AREA_SURF_SWARM
	jp z, .surf
	ld hl, SwarmWaterWildMonsAlt
	cp DEXENTRY_AREA_SURF_SWARM_ALT
	jp z, .surf
	jr .check_non_grass_water

.challenge_tables
	ld hl, JohtoGrassWildMonsChallenge
	cp DEXENTRY_AREA_GRASS_JOHTO
	jp z, .grass ; _johto
	ld hl, KantoGrassWildMonsChallenge
	cp DEXENTRY_AREA_GRASS_KANTO
	jp z, .grass ; _kanto
	ld hl, SwarmGrassWildMonsChallenge
	cp DEXENTRY_AREA_GRASS_SWARM
	jp z, .grass ; _swarm
	ld hl, SwarmGrassWildMonsAltChallenge
	cp DEXENTRY_AREA_GRASS_SWARM_ALT
	jp z, .grass ; _swarm_alt

	ld hl, JohtoWaterWildMonsChallenge
	cp DEXENTRY_AREA_SURF_JOHTO
	jp z, .surf
	ld hl, KantoWaterWildMonsChallenge
	cp DEXENTRY_AREA_SURF_KANTO
	jp z, .surf
	ld hl, SwarmWaterWildMonsChallenge
	cp DEXENTRY_AREA_SURF_SWARM
	jp z, .surf
	ld hl, SwarmWaterWildMonsAltChallenge
	cp DEXENTRY_AREA_SURF_SWARM_ALT
	jp z, .surf

.check_non_grass_water
	cp DEXENTRY_AREA_OLD_ROD
	jp z, .rods
	cp DEXENTRY_AREA_GOOD_ROD
	jp z, .rods
	cp DEXENTRY_AREA_SUPER_ROD
	jp z, .rods

	cp DEXENTRY_AREA_TREES_COMMON
	jp z, .trees
	cp DEXENTRY_AREA_TREES_RARE
	jp z, .trees	
	cp DEXENTRY_AREA_ROCKSMASH
	jp z, .rocksmash

	cp DEXENTRY_AREA_CONTEST
	jp z, .bugcontest
	
	cp DEXENTRY_AREA_SAFARI
	jp z, .safari

	cp DEXENTRY_AREA_ROAMING
	jp z, .roaming

	cp DEXENTRY_AREA_CASINO
	jp z, .casino

	cp DEXENTRY_AREA_NPCTRADES
	jp z, .npctrades

	cp DEXENTRY_AREA_EVENTWILDMONS
	jp z, .eventwildmons

	cp DEXENTRY_AREA_GIFTMONS
	jp z, .giftmons

	
	; loop back around as if we are arriving for the first time, creating a closed-loop rotation
.first
	xor a
	ld [wPokedexEntryPageNum], a
	call Dex_FindFirstList
	cp DEXENTRY_AREA_NONE
	jr nz, .found
.none
	ld [wPokedexEntryType], a
	ld de, .none_found_text ; _wild_text
	hlcoord 2, 9
	call PlaceString
	xor a
	ld [wPokedexStatus], a ; wildmon entry index
	ld [wPokedexEntryPageNum], a ; page num

; erase category banner, page number and A > indicator	
	hlcoord 9, 6
	lb bc, 2, 11 ; erase a box 2 tiles high, 9 wide
	; to 18, 7
	call ClearBox
; overwrite the A button with plain line
	hlcoord 18, 5
	ld bc, 2
	ld a, $4e ; category box border
	call ByteFill

; ; corners, lateral sides	
; 	hlcoord 19, 5
; 	ld [hl], $6f
; 	hlcoord 19, 6
; 	ld [hl], $6e
; 	hlcoord 19, 7
; 	ld [hl], $6e	
	ret
.found
	ld [wPokedexEntryType], a
	xor a
	ld [wPokedexStatus], a ; wildmon entry index
	ld [wPokedexEntryPageNum], a ; page num
	call Pokedex_DetailedArea
	ret

.grass
	; hl contains the table we are looking at, JohtoGrassWildMons, KantoGrassWildMons, or SwarmGrassWildMons  	
	call Pokedex_DetailedArea_grass
	jr .skip_empty_area_check
.surf
	call Pokedex_DetailedArea_surf
	jr .skip_empty_area_check
.rods
	call Pokedex_DetailedArea_rods
	jr .skip_empty_area_check
.trees
	call Pokedex_DetailedArea_Trees
	jr .skip_empty_area_check	
.rocksmash
	call Pokedex_DetailedArea_rocksmash
	jr .skip_empty_area_check
.bugcontest
	call Pokedex_DetailedArea_bugcontest
	jr .skip_empty_area_check
.safari
	call Pokedex_DetailedArea_safari
	jr .skip_empty_area_check
.roaming
	call Pokedex_DetailedArea_roaming
	jr .skip_empty_area_check
.casino
	call Pokedex_DetailedArea_casino
	jr .skip_empty_area_check
.npctrades
	call Pokedex_DetailedArea_npctrades
	jr .skip_empty_area_check
.eventwildmons
	call Pokedex_DetailedArea_eventwildmons
	jr .skip_empty_area_check
.giftmons
	call Pokedex_DetailedArea_giftmons
	; fallthrough
.skip_empty_area_check
	cp -1 ; -1 means we skipped, ;;;; 0 is normal
	jp z, .checkpoint
; .done
	call ApplyAreaBlueMoonPalette
	xor a
	ret
.none_found_text:
	db "NOT LOCATED@"

ApplyAreaBlueMoonPalette::
	; 1. Load BG Palette 7: Black bg, White text, Royal Blue accent (Color 2)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, .AreaBlueMoonPal7
	ld de, wBGPals1 palette 7
	ld bc, 8
	call CopyBytes
	ld hl, .AreaBlueMoonPal7
	ld de, wBGPals2 palette 7
	ld bc, 8
	call CopyBytes
	pop af
	ldh [rSVBK], a

	; 2. Scan wTilemap rows 9..15 (7 rows = 140 tiles) for Moon tile ($6c)
	;    and assign Palette 7 ($07) in wAttrmap (preserving any VRAM bank bit)
	hlcoord 0, 9
	ld bc, SCREEN_WIDTH * 7
.scan_loop
	ld a, [hl]
	cp $6c
	jr nz, .next_tile
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld a, [hl]
	and $f8 ; preserve VRAM bank bit (bit 3) and priority/flip bits
	or $07  ; set BG Palette 7
	ld [hl], a
	pop hl
.next_tile
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .scan_loop

	ld a, $1
	ldh [hCGBPalUpdate], a
	call WaitBGMap2
	ret

.AreaBlueMoonPal7:
	RGB 00, 00, 00 ; Color 0: Black background
	RGB 04, 14, 31 ; Color 1: Royal Blue Moon (matches Nest Map)
	RGB 04, 14, 31 ; Color 2: Royal Blue Moon
	RGB 00, 00, 00 ; Color 3: Black


Dex_FindFirstList:
; contest, trees(+rocks), grass swarm, grass, rods, water surf, surf
; grass, grass swarm, contest, trees(+rocks), surf, surf swarm, rods
	ld a, [wChallengeMode]
	bit GAME_CHALLENGE_MODE_F, a
	jp nz, .find_first_challenge

	ld hl, JohtoGrassWildMons
	ld a, BANK(JohtoGrassWildMons)
	call Dex_Check_Grass
	and a
	jp z, .grass_johto

	ld hl, KantoGrassWildMons
	ld a, BANK(KantoGrassWildMons)
	call Dex_Check_Grass
	and a
	jp z, .grass_kanto

	ld hl, SwarmGrassWildMons
	ld a, BANK(SwarmGrassWildMons)
	call Dex_Check_Grass
	and a
	jp z, .grass_swarm

	ld hl, SwarmGrassWildMonsAlt
	ld a, BANK(SwarmGrassWildMonsAlt)
	call Dex_Check_Grass
	and a
	jp z, .grass_swarm_alt

	ld hl, JohtoWaterWildMons
	ld a, BANK(JohtoWaterWildMons)
	call Dex_Check_Surf
	and a
	jp z, .surf_johto

	ld hl, KantoWaterWildMons
	ld a, BANK(KantoWaterWildMons)
	call Dex_Check_Surf
	and a
	jp z, .surf_kanto

	ld hl, SwarmWaterWildMons
	ld a, BANK(SwarmWaterWildMons)
	call Dex_Check_Surf
	and a
	jp z, .surf_swarm

	ld hl, SwarmWaterWildMonsAlt
	ld a, BANK(SwarmWaterWildMonsAlt)
	call Dex_Check_Surf
	and a
	jp z, .surf_swarm_alt
	jr .find_first_rods

.find_first_challenge
	ld hl, JohtoGrassWildMonsChallenge
	ld a, BANK(JohtoGrassWildMonsChallenge)
	call Dex_Check_Grass
	and a
	jp z, .grass_johto

	ld hl, KantoGrassWildMonsChallenge
	ld a, BANK(KantoGrassWildMonsChallenge)
	call Dex_Check_Grass
	and a
	jp z, .grass_kanto

	ld hl, SwarmGrassWildMonsChallenge
	ld a, BANK(SwarmGrassWildMonsChallenge)
	call Dex_Check_Grass
	and a
	jp z, .grass_swarm

	ld hl, SwarmGrassWildMonsAltChallenge
	ld a, BANK(SwarmGrassWildMonsAltChallenge)
	call Dex_Check_Grass
	and a
	jp z, .grass_swarm_alt

	ld hl, JohtoWaterWildMonsChallenge
	ld a, BANK(JohtoWaterWildMonsChallenge)
	call Dex_Check_Surf
	and a
	jp z, .surf_johto

	ld hl, KantoWaterWildMonsChallenge
	ld a, BANK(KantoWaterWildMonsChallenge)
	call Dex_Check_Surf
	and a
	jp z, .surf_kanto

	ld hl, SwarmWaterWildMonsChallenge
	ld a, BANK(SwarmWaterWildMonsChallenge)
	call Dex_Check_Surf
	and a
	jp z, .surf_swarm

	ld hl, SwarmWaterWildMonsAltChallenge
	ld a, BANK(SwarmWaterWildMonsAltChallenge)
	call Dex_Check_Surf
	and a
	jp z, .surf_swarm_alt

.find_first_rods
	call Dex_Check_OldRod
	and a
	jp z, .old_rod

	call Dex_Check_GoodRod
	and a
	jp z, .good_rod

	call Dex_Check_SuperRod
	and a
	jp z, .super_rod


	call Dex_Check_Trees_firstcommon
	and a
	jp z, .commontrees

	call Dex_Check_Trees_firstrare
	and a
	jp z, .raretrees

	call Dex_Check_rocksmash
	and a
	jp z, .rocksmash

	call Dex_Check_bugcontest
	and a
	jp z, .contest
	
	call Dex_Check_safari
	and a
	jp z, .safari

	call Dex_Check_roaming
	and a
	jr z, .roaming

	call Dex_Check_casino
	and a
	jr z, .casino

	call Dex_Check_npctrades
	and a
	jr z, .npctrades

	ld hl, EventWildMons
	call Dex_Check_eventmons
	and a
	jr z, .eventwildmons

	ld hl, GiftMons
	call Dex_Check_eventmons
	and a
	jr z, .giftmons			

; none found
	ld a, DEXENTRY_AREA_NONE
	ret
.grass_johto
	ld a, DEXENTRY_AREA_GRASS_JOHTO
	ret
.grass_kanto
	ld a, DEXENTRY_AREA_GRASS_KANTO
	ret
.grass_swarm
	ld a, DEXENTRY_AREA_GRASS_SWARM
	ret
.grass_swarm_alt
	ld a, DEXENTRY_AREA_GRASS_SWARM_ALT
	ret
.surf_johto
	ld a, DEXENTRY_AREA_SURF_JOHTO
	ret
.surf_kanto
	ld a, DEXENTRY_AREA_SURF_KANTO
	ret
.surf_swarm
	ld a, DEXENTRY_AREA_SURF_SWARM
	ret
.surf_swarm_alt
	ld a, DEXENTRY_AREA_SURF_SWARM_ALT
	ret
.old_rod
	ld a, DEXENTRY_AREA_OLD_ROD
	ret
.good_rod
	ld a, DEXENTRY_AREA_GOOD_ROD
	ret
.super_rod
	ld a, DEXENTRY_AREA_SUPER_ROD
	ret
.commontrees
	ld a, DEXENTRY_AREA_TREES_COMMON
	ret
.raretrees
	ld a, DEXENTRY_AREA_TREES_RARE
	ret
.rocksmash
	ld a, DEXENTRY_AREA_ROCKSMASH
	ret
.contest
	ld a, DEXENTRY_AREA_CONTEST
	ret
.safari
	ld a, DEXENTRY_AREA_SAFARI
	ret
.roaming
	ld a, DEXENTRY_AREA_ROAMING
	ret
.casino
	ld a, DEXENTRY_AREA_CASINO
	ret
.npctrades
	ld a, DEXENTRY_AREA_NPCTRADES
	ret
.eventwildmons
	ld a, DEXENTRY_AREA_EVENTWILDMONS
	ret
.giftmons
	ld a, DEXENTRY_AREA_GIFTMONS
	ret

Print_area_entry:
; day (e), nite (d), map name (hl)
	push hl ; pointer to map group/num
	push bc ; c = current print line
	push de ; e = day %, d = nite %

	hlcoord 3, 10
	call DexEntry_adjusthlcoord
	ld [hl], $6b ; Day icon tile (sun)
	ld de, 8
	add hl, de
	ld [hl], $6c ; Night icon tile (moon)

	hlcoord 7, 10
	call DexEntry_adjusthlcoord
	ld [hl], "<%>"
	ld de, 8
	add hl, de
	ld [hl], "<%>"

	pop de ; e = day %, d = nite %
	pop bc ; c = current print line
	push bc
	push de

; encounter % for day (e)
	ld a, e
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	hlcoord 4, 10
	call DexEntry_adjusthlcoord
	lb bc, 1, 3
	call PrintNum

	pop de ; e = day %, d = nite %
	pop bc ; c = current print line
	push bc

; encounter % for nite (d)
	ld a, d
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	hlcoord 12, 10
	call DexEntry_adjusthlcoord
	lb bc, 1, 3
	call PrintNum

	pop bc ; c = current print line
	pop hl ; pointer to map group/num
	push bc
	call GetActiveGrassBank
	call GetFarWord
	pop bc
	ld d, h
	ld e, l
	farcall GetMapGroupNum_Name
	hlcoord 2, 9
	call DexEntry_adjusthlcoord
	ld a, BANK(MapGroupNum_Names)
	push bc
	call PlaceFarString
	ld c, 4
	call DelayFrames
	pop bc
	ret

DexArea_IncWildMonIndex:
	ld a, [wPokedexStatus]
	inc a
	ld [wPokedexStatus], a
	ret

Pokedex_Skip_Empty_Area_Category:
	xor a
	ld [wPokedexStatus], a ; wildmon entry index
	ld [wPokedexEntryPageNum], a ; page num
	ld a, [wPokedexEntryType] ; johto, kanto, swarm
	inc a
	call DexEntry_NextCategory
	ld a, -1 ; will signify 
	ret

Pokedex_DetailedArea_grass:
	push hl ; JohtoGrassWildMons, KantoGrassWildMons, or SwarmGrassWildMons. still need this push because the function probably clobbers hl
	; need to preserve Wildmon Index
	ld a, [wPokedexStatus]; wildmon entry index
	push af ; wildmon index
	call GetActiveGrassBank ; same bank for all 3 thankfully
	call Dex_Check_Grass ; since we automatically roll into the next category, we need to check if there's even anything there for us again
	ld b, a ; placeholder for a
	pop af ; wildmon index
	ld [wPokedexStatus], a ; wildmon entry index
	pop hl ; in case we are about to exit
	ld a, b
	and a
	jp nz, Pokedex_Skip_Empty_Area_Category

	push hl ; JohtoGrassWildMons, KantoGrassWildMons, or SwarmGrassWildMons
	ld a, [wPokedexEntryType]
	cp DEXENTRY_AREA_GRASS_JOHTO
	jr nz, .chk_kanto
	ld de, String_johto_text
	jr .title_done
.chk_kanto
	cp DEXENTRY_AREA_GRASS_KANTO
	jr nz, .chk_swarm
	ld de, String_kanto_text
	jr .title_done
.chk_swarm
	cp DEXENTRY_AREA_GRASS_SWARM
	jr nz, .swarm_alt
	ld de, String_swarm_text
	jr .title_done
.swarm_alt
	ld de, String_swarm_alt_text
.title_done
	ld hl, .grass_walk_text
	call Print_Category_text

	ld a, [wPokedexStatus] ; wildmon index
	ldh [hMultiplicand + 2], a
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
; Multiply hMultiplicand (3 bytes) by hMultiplier. Result in hProduct.
	ld a, GRASS_WILDDATA_LENGTH
	ldh [hMultiplier], a
	call Multiply ; wildmon entry index
	ldh a, [hProduct + 2]
	ld b, a
	ldh a, [hProduct + 3]
	ld c, a ; result of simple multiply in a
	; ld hl, JohtoGrassWildMons
	pop hl ; JohtoGrassWildMons, KantoGrassWildMons, or SwarmGrassWildMons
	add hl, bc; pointing to map group and num?
	ld bc, 0 ; printed line count
	push bc ; printed line count
	push hl ; points to map group/num
.landmark_loop
	call GetActiveGrassBank
	call GetFarWord
	pop hl  ; points to map group/num
	pop bc ; line counter
	push bc ; line counter
	push hl ; points to map group/num
	call IsGrassEntryDummy
	jr z, .done
	; skip map encounter rates
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl ; should now point to lvl of encounter slot
	inc hl ; now pointing to species
; day (index 0 in Silver Mirror)
	xor a ; day
	call Pokedex_Parse_grass ; encounter % in a
	ld e, a
; nite (index 1 in Silver Mirror)
	ld a, 1 ; nite
	call Pokedex_Parse_grass ; encounter % in a
	ld d, a
	ld a, e
	and a
	jr nz, .print
	ld a, d
	and a
	jr z, .done
.print
	pop hl
	push hl
	call Print_area_entry
	pop hl ; points to map group/num
	pop bc ; line counter in c
	inc c
	inc c
	push bc ; print line counter
	push hl
.done
	pop hl ; points to map group/num
	pop bc ; line counter in c
	push bc ; line counter in c
	ld b, 0
	ld c, GRASS_WILDDATA_LENGTH
	add hl, bc
	; check to see if there is a next entry
	call GetActiveGrassBank
	call GetFarByte ; ***hl is preserved***
	pop bc ; line counter in c
	cp -1 ; if we've printed a 3rd entry, this doesn't get checked
	jr z, .reached_end ; end of data table 
	; we dont need to handle having printed all 3 slots if we were at the end of the table
	ld a, c
	cp $6 ; 3 entries, 6 rows
	jr z, .max_print

	call DexArea_IncWildMonIndex
	push bc ; print counter
	push hl
	jr .landmark_loop
.reached_end
	xor a
	ld [wPokedexStatus], a ; wildmon entry index
	ld [wPokedexEntryPageNum], a ; page num
	ld a, [wPokedexEntryType] ; johto, kanto, swarm
	inc a
	call DexEntry_NextCategory
	xor a ; to ensure a isnt actually returned at -1. 0 is for normal
	ret
.max_print
	call Grass_check_any_remaining
	and a
	jr z, .reached_end
	call DexArea_IncWildMonIndex
	call DexEntry_IncPageNum
	; page number is currently in a
	xor a ; to ensure a isnt actually returned at -1. 0 is for normal
	ret
.grass_walk_text:
	; db "GRASS     @"
	db " WALKING @"
	; db "GRASS/WALKING@"

Pokedex_Parse_grass:
	push hl ; first species byte in day
	push bc ; current print line
	ld c, NUM_GRASSMON * 2 ; 10 entries * 2 bytes = 20 in Silver Mirror
	call SimpleMultiply
	ld b, 0
	ld c, a ; time of day adjustment
	add hl, bc
	ld c, 0 ; up to NUM_GRASSMON (10)
	ld b, 0 ; for calcing encounter %
	push bc ; % and NUM_GRASSMON
.map_loop
	call GetActiveGrassBank
	call GetFarByte
	; a is species
	inc hl ; pointing to next mon lvl
	inc hl ; pointing to next mon species
	ld d, a
	ld a, [wCurSpecies]
	pop bc ; % and NUM_GRASSMON
	cp d ; mon species
	jr nz, .not_match
	call Add_encounter_percent_grass
	add b
	ld b, a
.not_match
	inc c
	push bc ; % and NUM_GRASSMON
	ld a, c
	cp NUM_GRASSMON
	jr z, .map_loop_end ; end of time-of-day group
	jr .map_loop

.map_loop_end
	pop bc ; % and NUM_GRASSMON
	ld a, b ; %
	pop bc ; print line, do not modify
	pop hl ; first species byte in day
	ret


Grass_check_any_remaining:
	push hl ; pointing to next index's first entry byte: map group/num
	push de
	push bc
.landmark_loop
	call IsGrassEntryDummy
	jr z, .skip_dummy
	ld bc, 6
	add hl, bc
	push hl ; now pointing to species

; day
	xor a
	call Pokedex_Parse_grass ; encounter % in a
	ld e, a
; nite
	ld a, 1
	call Pokedex_Parse_grass ; encounter % in a
	ld d, a
	pop hl ; now pointing to species
	ld a, e
	and a
	jr nz, .entries_remaining
	ld a, d
	and a
	jr nz, .entries_remaining
	ld b, 0
	ld c, GRASS_WILDDATA_LENGTH - 6
	add hl, bc
	jr .check_next
.skip_dummy
	ld b, 0
	ld c, GRASS_WILDDATA_LENGTH
	add hl, bc
.check_next
	call GetActiveGrassBank
	call GetFarByte ; hl is preserved
	cp -1
	jr nz, .landmark_loop
	xor a
.done
	pop bc
	pop de
	pop hl
	ret
.entries_remaining
	ld a, 1
	jr .done



Add_encounter_percent_grass:
	; total in b
	; current count in c
	push bc
	call .body
	ld a, b
	pop bc
	ret
.body:
	ld a, c
	ld b, 20 ; slot 0 (20%)
	and a
	ret z
	ld b, 20 ; slot 1 (20%)
	cp 1
	ret z
	ld b, 15 ; slot 2 (15%)
	cp 2
	ret z
	ld b, 10 ; slot 3 (10%)
	cp 3
	ret z
	ld b, 10 ; slot 4 (10%)
	cp 4
	ret z
	ld b, 10 ; slot 5 (10%)
	cp 5
	ret z
	ld b, 5  ; slot 6 (5%)
	cp 6
	ret z
	ld b, 5  ; slot 7 (5%)
	cp 7
	ret z
	ld b, 4  ; slot 8 (4%)
	cp 8
	ret z
	ld b, 1  ; slot 9 (1%)
	ret



;;;;;;;;;;;;;;;;;;;;;;; SURF ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Pokedex_DetailedArea_surf:
	push hl ; JohtoWaterWildMons, KantoWaterWildMons, or SwarmWaterWildMons. still need this push because the function probably clobbers hl
	; need to preserve Wildmon Index
	ld a, [wPokedexStatus]; wildmon entry index
	push af ; wildmon index
	call GetActiveWaterBank ; same bank for all 3 thankfully
	call Dex_Check_Surf ; since we automatically roll into the next category, we need to check if there's even anything there for us again
	ld b, a ; placeholder for a
	pop af ; wildmon index
	ld [wPokedexStatus], a ; wildmon entry index
	pop hl ; in case we are about to exit
	ld a, b
	and a
	jp nz, Pokedex_Skip_Empty_Area_Category

	push hl ; JohtoWaterWildMons, KantoWaterWildMons, or SwarmWaterWildMons
	ld a, [wPokedexEntryType]
	cp DEXENTRY_AREA_SURF_JOHTO
	jr nz, .chk_kanto
	ld de, String_johto_text
	jr .title_done
.chk_kanto
	cp DEXENTRY_AREA_SURF_KANTO
	jr nz, .chk_swarm
	ld de, String_kanto_text
	jr .title_done
.chk_swarm
	cp DEXENTRY_AREA_SURF_SWARM
	jr nz, .swarm_alt
	ld de, String_swarm_text
	jr .title_done
.swarm_alt
	ld de, String_swarm_alt_text
.title_done

	ld hl, .surfing_text
	call Print_Category_text

	ld a, [wPokedexStatus] ; wildmon index
	ldh [hMultiplicand + 2], a
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
; Multiply hMultiplicand (3 bytes) by hMultiplier. Result in hProduct.
	ld a, WATER_WILDDATA_LENGTH
	ldh [hMultiplier], a
	call Multiply ; wildmon entry index
	ldh a, [hProduct + 2]
	ld b, a
	ldh a, [hProduct + 3]
	ld c, a ; result of simple multiply in a
	; ld hl, JohtoWaterWildMons
	pop hl ; JohtoWaterWildMons, KantoWaterWildMons, or SwarmWaterWildMons
	add hl, bc; pointing to map group and num?
	ld bc, 0 ; printed line count
	push bc ; printed line count
	push hl ; points to map group/num
.landmark_loop
	call GetActiveWaterBank
	call GetFarWord
	pop hl  ; points to map group/num
	pop bc ; line counter
	push bc ; line counter
	push hl ; points to map group/num
	; skip map encounter rates, surf only has one, grass has 3
	inc hl
	inc hl
	inc hl ; should now point to lvl of encounter slot
	inc hl ; now pointing to species
; morn
	ld a, 0 ; morn
	call Pokedex_Parse_surf ; encounter % in a
	ld b, a ; pretend morning
	ld d, a ; pretend day
	ld e, a ; pretend night
	and a
	jr z, .done
.print
	pop hl
	push hl
	call Print_area_entry
	pop hl ; points to map group/num
	pop bc ; line counter in c
	inc c
	inc c
	push bc ; print line counter
	push hl
.done
	pop hl ; points to map group/num
	pop bc ; line counter in c
	push bc ; line counter in c
	ld b, 0
	ld c, WATER_WILDDATA_LENGTH
	add hl, bc
	; check to see if there is a next entry
	call GetActiveWaterBank
	call GetFarByte ; ***hl is preserved***
	pop bc ; line counter in c
	cp -1 ; if we've printed a 3rd entry, this doesn't get checked
	jr z, .reached_end ; end of data table 
	; we dont need to handle having printed all 3 slots if we were at the end of the table
	ld a, c
	cp $6 ; 3 entries, 6 rows
	jr z, .max_print

	call DexArea_IncWildMonIndex
	push bc ; print counter
	push hl
	jr .landmark_loop
.reached_end
	xor a
	ld [wPokedexStatus], a ; wildmon entry index
	ld [wPokedexEntryPageNum], a ; page num
	ld a, [wPokedexEntryType] ; johto, kanto, swarm
	inc a
	call DexEntry_NextCategory
	xor a ; to ensure a isnt actually returned at -1. 0 is for normal
	ret
.max_print
	call Surf_check_any_remaining
	and a
	jr z, .reached_end
	call DexArea_IncWildMonIndex
	call DexEntry_IncPageNum
	; page number is currently in a
	xor a ; to ensure a isnt actually returned at -1. 0 is for normal
	ret
.surfing_text:
	db " SURFING @"

Pokedex_Parse_surf:
	push hl ; first species byte, surfing has no time of day
	push bc ; current print line
	ld c, 0; up to NUM_WATERMON ; unlike grass, which is 21, this is only 3. and no time of day shenanigans
	ld b, 0 ; for calcing encounter %
	; 60%, 30%, 10%
	push bc ; % and NUM_WATERMON
.map_loop
	call GetActiveWaterBank
	call GetFarByte ; bkup hl and change to getfarword for pk16?
	; a is species
	inc hl ; pointing to next mon lvl
	inc hl ; pointing to next mon species
	; a is mon species 
	ld d, a
	ld a, [wCurSpecies]
	pop bc ; % and NUM_GRASSMON
	cp d ; mon species 
	jr nz, .not_match
	call Add_encounter_percent_water
	add b ; accumulated encounter total for this species is in b, this slot % is in a
	ld b, a ; new accumulated encounter % total in b
.not_match
	inc c 
	push bc ; % and NUM_WATERMON
	ld a, c
	cp NUM_WATERMON
	jr z, .map_loop_end ; end of day group
	jr .map_loop

.map_loop_end ; reach end of day group
	pop bc ; % and NUM_WATERMON
	ld a, b ; %
	pop bc ; print line, do not modify
	pop hl ; first species byte in morn
	ret

Surf_check_any_remaining:
	; once we have printed max number of entries per page
	; need to determine if there's anymore in this category (johto/kanto/swarm) before switching to next category
	push hl
	push de
	push bc

	ld bc, 0 ; fake print line counter
	push bc
	push hl
.landmark_loop
	call GetActiveWaterBank
	call GetFarWord
	pop hl  ; points to map group/num
	pop bc ; line counter
	push bc ; line counter
	push hl ; points to map group/num
	; skip map encounter rates, minus two for surf
	inc hl
	inc hl
	inc hl ; should now point to lvl of encounter slot
	inc hl ; now pointing to species
; morn
	ld a, 0 ; morn
	call Pokedex_Parse_surf ; encounter % in a
	and a
	jr nz, .entries_remaining
.done
	pop hl ; points to map group/num
	pop bc ; line counter in c
	push bc ; line counter in c
	ld b, 0
	ld c, WATER_WILDDATA_LENGTH
	add hl, bc
	pop bc ; print counter
	; check to see if there is a next entry
	call GetActiveWaterBank
	call GetFarByte ; hl is preserved
	cp -1
	jr z, .reached_end
	push bc
	push hl
	jr .landmark_loop

.reached_end
	pop bc
	pop de
	pop hl
	; 0 means none left
	xor a
	ret
.entries_remaining
	pop hl ; realign stack, dont care about values
	pop bc ; realign stack, dont care about values
	
	pop bc
	pop de
	pop hl
	ld a, 1
	ret

Add_encounter_percent_water:
	ld a, c
	and a
	jr nz, .slot2
	ld a, 50
	jr .done
.slot2
	cp 1
	jr nz, .slot3
	ld a, 30
	jr .done
.slot3
	ld a, 10
.done
	ret

	; whatever value is currently in a will added to b
	ret

;;;;;;;; First Pass Checking ;;;;;;;;;;;;;;
IsGrassEntryDummy:
	; Input: HL = pointer to map group/num of a grass wildmon entry
	; Output: Z if encounter rate is 0% (Safari Zone dummy map), NZ if real map
	push hl
	inc hl
	inc hl ; point to morning encounter rate byte
	call GetActiveGrassBank
	call GetFarByte
	and a
	pop hl
	ret

Dex_Check_Grass:
	; hl is JohtoGrassWildMons, KantoGrassWildMons, or SwarmGrassWildMons
	call GetFarByte
	cp -1 ; swarm water table will be empty, just -1
	ret z
.landmark_loop
	push hl ; points to map group/num
	call IsGrassEntryDummy
	jr z, .skip_dummy
	inc hl
	inc hl
	inc hl
	inc hl ; should now point to lvl of encounter slot
	inc hl ; now pointing to species
	inc hl
	call GetActiveGrassBank
	call Pokedex_LookCheck_grass
	and a
	jr z, .found
.skip_dummy
	pop hl ; points to map group/num
	call DexArea_IncWildMonIndex
	ld b, 0
	ld c, GRASS_WILDDATA_LENGTH
	add hl, bc
	; check to see if there is a next entry
	call GetActiveGrassBank
	call GetFarByte ; hl is preserved
	cp -1
	ret z
	; push hl ; hl is JohtoGrassWildMons, KantoGrassWildMons, or SwarmGrassWildMons
	jr .landmark_loop
.found
	pop hl
	xor a
	ret


Pokedex_LookCheck_grass:
	ld bc, 0 ; up to NUM_GRASSMON * 2 (day / nite)
	push af ; bank
.map_loop
	pop af
	push af
	push bc
	call GetFarByte
	; a is species
	inc hl ; pointing to next mon lvl
	inc hl ; pointing to next mon species
	ld d, a
	ld a, [wCurSpecies]
	pop bc
	cp d
	jr z, .found
	inc c
	push bc
	ld a, c
	cp NUM_GRASSMON * 2
	jr z, .map_loop_end ; end of wildmon entry, species not found in day or nite
	pop bc
	jr .map_loop
.map_loop_end
	pop bc
	pop af
	ld a, 1
	ret
.found
	pop af
	xor a
	ret



Dex_Check_Surf:
	; hl is JohtoGrassWildMons, KantoGrassWildMons, or SwarmGrassWildMons
	call GetFarByte
	cp -1 ; swarm water table will be empty, just -1
	ret z
.landmark_loop
	push hl ; points to map group/num
	; db 2 percent ; encounter rate
	; db 15, WOOPER
	; db 20, QUAGSIRE
	; db 15, QUAGSIRE
	inc hl
	inc hl ; should now point to lvl of encounter slot
	inc hl ; now pointing to species
	inc hl
	call GetActiveWaterBank
	; ld a, BANK(KantoWaterWildMons)
	call Pokedex_LookCheck_surf
	and a
	jr z, .found
	pop hl ; points to map group/num
	call DexArea_IncWildMonIndex
	ld b, 0
	ld c, WATER_WILDDATA_LENGTH
	add hl, bc
	; check to see if there is a next entry
	call GetActiveWaterBank
	call GetFarByte ; hl is preserved
	cp -1
	;jr z, .reached_end
	ret z
	; push hl ; hl is JohtoGrassWildMons, KantoGrassWildMons, or SwarmGrassWildMons
	jr .landmark_loop
.found
	pop hl
	xor a
	ret

Pokedex_LookCheck_surf:
	ld bc, 0; up to NUM_WATERMON ; * 3 ; total mon entries, 1 per day, 3 per
	; push bc ; up to NUM_WATERMON * 3
	push af ; bank
.map_loop
	pop af
	push af
	push bc
	call GetFarByte ; bkup hl and change to getfarword for pk16?
	; a is species
	inc hl ; pointing to next mon lvl
	inc hl ; pointing to next mon species
	; a is mon species 
	ld d, a
	ld a, [wCurSpecies]
	pop bc
	cp d
	jr z, .found
	; pop bc ; % and NUM_WATERMON
	inc c
	push bc ; % and NUM_WATERMON
	ld a, c
	cp NUM_WATERMON ; no time of day considerations
	jr z, .map_loop_end ; end of wildmon entry, species not found in any time
	pop bc
	jr .map_loop
.map_loop_end
	pop bc
	pop af
	ld a, 1
	ret
.found
	pop af
	xor a
	ret


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; BUG CATCHING CONTEST ;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Dex_Check_bugcontest:
	call GetActiveContestTable
	ld b, 30 ; 10 Morn + 10 Day + 10 Nite entries in ContestMons
.loop
	inc hl
	push hl
	call GetActiveContestTable
	pop hl
	call GetFarByte
	ld c, a ; pokemon species
	ld a, [wCurSpecies]
	cp c
	jr z, .found
	inc hl
	inc hl
	inc hl
	dec b
	jr nz, .loop
	ld a, 1
	ret
.found
	xor a
	ret


Pokedex_DetailedArea_bugcontest:
	call Dex_Check_bugcontest
	and a
	jp nz, Pokedex_Skip_Empty_Area_Category

	xor a
	ld [wPokedexEvoStage2], a
	ld [wPokedexEvoStage3], a

	; print the title, BUG CONTEST
	ld de, .bugcontest_text
	ld hl, .contest_text
	call Print_Category_text

	hlcoord 1, 9
	ld de, .park_text
	call PlaceString
	hlcoord 2, 10
	ld de, .String_Tuesday
	call PlaceString
	hlcoord 2, 11
	ld de, .String_Thursday
	call PlaceString
	hlcoord 2, 12
	ld de, .String_Saturday
	call PlaceString

	call GetActiveContestTable
	call .CalcContestRates ; returns D = Morn%, E = Day%, B = Nite%
	ld a, d
	or e
	or b
	jr z, .donedone
	call BugContest_Print
.donedone
	ld a, [wPokedexEntryType] ; bug
	inc a
	call DexEntry_NextCategory
	ret

.CalcContestRates:
	; Input: HL = ContestMons. Output: D = Morn%, E = Day%, B = Nite%
	ld d, 0
	ld c, 10
.morn_loop
	call .CheckEntry
	add d
	ld d, a
	dec c
	jr nz, .morn_loop

	ld e, 0
	ld c, 10
.day_loop
	call .CheckEntry
	add e
	ld e, a
	dec c
	jr nz, .day_loop

	ld b, 0
	ld c, 10
.nite_loop
	call .CheckEntry
	add b
	ld b, a
	dec c
	jr nz, .nite_loop
	ret

.CheckEntry:
	push bc
	push de
	push hl
	call GetActiveContestTable
	pop hl
	call GetFarByte ; % chance
	ld d, a
	inc hl
	push hl
	call GetActiveContestTable
	pop hl
	call GetFarByte ; species
	inc hl
	inc hl
	inc hl ; advance HL to next 4-byte entry
	ld e, a
	ld a, [wCurSpecies]
	cp e
	jr nz, .no_match
	ld a, d
	pop de
	pop bc
	ret
.no_match
	pop de
	pop bc
	xor a
	ret

.bugcontest_text:
	db "BUG       @" ; CATCH CONTEST@"
.contest_text:
	db " CONTEST @"
.park_text:
	db " NATIONAL PARK@"
.String_Tuesday:
	db " Tuesdays@"
.String_Thursday:
	db " Thursdays@"
.String_Saturday:
	db " Saturdays@"


BugContest_Print:
	; Input: D = Morn%, E = Day%, B = Nite%
	push bc
	push de
	hlcoord 2, 14
	pop de
	pop bc

	ld [hl], $65 ; Morning icon tile (rising sun)
	inc hl
	ld a, d
	call .PrintPercent
	inc hl
	ld [hl], $6b ; Day icon tile (sun)
	inc hl
	ld a, e
	call .PrintPercent
	inc hl
	ld [hl], $6c ; Night icon tile (moon)
	inc hl
	ld a, b
	call .PrintPercent
	ret

.PrintPercent:
	ld [wTextDecimalByte], a
	push de
	push bc
	ld de, wTextDecimalByte
	lb bc, 1, 2
	call PrintNum
	pop bc
	pop de
	ld [hl], "<%>"
	inc hl
	ret



Dex_Check_safari:
	call GetActiveSafariTable ; HL = SafariMons or SafariMonsChallenge
	ld c, 4 ; 4 Safari Zone areas
.area_loop
	ld b, 30 ; 30 entries per area (10 Morn, 10 Day, 10 Nite)
.entry_loop
	inc hl ; species byte
	push hl
	call GetActiveSafariTable
	pop hl
	call GetFarByte
	ld d, a
	ld a, [wCurSpecies]
	cp d
	jr z, .found
	inc hl
	inc hl
	inc hl ; advance to next 4-byte entry
	dec b
	jr nz, .entry_loop
	inc hl
	inc hl ; skip next map_id (2 bytes)
	dec c
	jr nz, .area_loop
	ld a, 1
	ret
.found
	xor a
	ret


Pokedex_DetailedArea_safari:
	call Dex_Check_safari
	and a
	jp nz, Pokedex_Skip_Empty_Area_Category
	xor a
	ld [wPokedexEvoStage2], a
	ld [wPokedexEvoStage3], a ; rows printed on this page (0..2)

	; Print category title: SAFARI ZONE
	ld de, .safari_text
	ld hl, .zone_text
	call Print_Category_text

	ld a, [wPokedexStatus] ; current area index (0..3)
	ld c, a
.area_loop
	ld a, c
	cp 4
	jp nc, .done_all_areas

	call .GetAreaPtr ; HL = SafariMons + (c * 122)
	push bc
	call .CalcAreaRates ; returns D = Morn%, E = Day%, B = Nite%
	ld a, d
	or e
	or b
	jr z, .next_area_pop ; species not in this area

	; Print area name on row (9 + row*2) and rates on row (10 + row*2)
	ld a, b ; save Nite% in A temporarily
	pop bc ; C = area index (0..3)
	ld b, a ; put Nite% back into B!
	push bc
	push de
	push bc ; save Nite% in B
	ld a, [wPokedexEvoStage3]
	call .PrintAreaName
	pop bc ; restore Nite% in B
	pop de ; restore Morn% in D, Day% in E
	ld a, [wPokedexEvoStage3]
	call .PrintAreaRates


	ld a, [wPokedexEvoStage3]
	inc a
	ld [wPokedexEvoStage3], a
	cp 3
	jr z, .page_full_pop

.next_area_pop
	pop bc
	inc c
	jr .area_loop

.page_full_pop
	pop bc
	inc c
	ld a, c
	ld [wPokedexStatus], a
.check_more
	ld a, c
	cp 4
	jr nc, .done_all_areas
	call .GetAreaPtr
	push bc
	call .CalcAreaRates
	pop bc
	ld a, d
	or e
	or b
	jr nz, .has_more_pages
	inc c
	jr .check_more

.has_more_pages
	call DexEntry_IncPageNum
	xor a
	ret

.done_all_areas
	xor a
	ld [wPokedexStatus], a
	ld [wPokedexEntryPageNum], a
	ld a, [wPokedexEntryType]
	inc a
	call DexEntry_NextCategory
	xor a
	ret

.GetAreaPtr:
	; Input: C = area index (0..3). Output: HL = SafariMons + (C * 122)
	call GetActiveSafariTable
	ld a, c
	and a
	ret z
	ld de, 122 ; (30 entries * 4 bytes) + 2-byte map_id
.offset_loop
	add hl, de
	dec a
	jr nz, .offset_loop
	ret

.CalcAreaRates:
	; Input: HL = start of 30 entries. Output: D = Morn%, E = Day%, B = Nite%
	ld d, 0
	ld c, 10
.morn_loop
	call .CheckEntry
	add d
	ld d, a
	dec c
	jr nz, .morn_loop

	ld e, 0
	ld c, 10
.day_loop
	call .CheckEntry
	add e
	ld e, a
	dec c
	jr nz, .day_loop

	ld b, 0
	ld c, 10
.nite_loop
	call .CheckEntry
	add b
	ld b, a
	dec c
	jr nz, .nite_loop
	ret

.CheckEntry:
	push bc
	push de
	push hl
	call GetActiveSafariTable
	pop hl
	call GetFarByte ; % chance
	ld d, a
	inc hl
	push hl
	call GetActiveSafariTable
	pop hl
	call GetFarByte ; species
	inc hl
	inc hl
	inc hl ; advance HL to next 4-byte entry
	ld e, a
	ld a, [wCurSpecies]
	cp e
	jr nz, .no_match
	ld a, d
	pop de
	pop bc
	ret
.no_match
	pop de
	pop bc
	xor a
	ret


.PrintAreaName:
	; Input: A = row slot (0..2), C = area index (0..3)
	push bc
	add a ; *2
	add 9 ; row 9, 11, or 13
	ld b, a
	ld c, 2
	call .GetTileCoord ; HL = wTilemap + (row * 20) + 2
	pop bc
	push hl
	ld a, c
	add a ; *2
	ld e, a
	ld d, 0
	ld hl, .AreaNames
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop hl
	call PlaceString
	ret

.PrintAreaRates:
	; Input: A = row slot (0..2), D = Morn%, E = Day%, B = Nite%
	push bc
	push de
	add a ; *2
	add 10 ; row 10, 12, or 14
	ld b, a
	ld c, 2
	call .GetTileCoord ; HL = wTilemap + ((row+1) * 20) + 2
	pop de
	pop bc

	ld [hl], $65 ; Morning icon tile (rising sun)
	inc hl
	ld a, d
	call .PrintPercent
	inc hl
	ld [hl], $6b ; Day icon tile (sun)
	inc hl
	ld a, e
	call .PrintPercent
	inc hl
	ld [hl], $6c ; Night icon tile (moon)
	inc hl
	ld a, b
	call .PrintPercent
	ret


.PrintPercent:
	ld [wPokedexEvoStage2], a
	push de
	push bc
	ld de, wPokedexEvoStage2
	lb bc, 1, 2
	call PrintNum
	pop bc
	pop de
	ld [hl], "<%>"
	inc hl
	ret

.GetTileCoord:
	; Input: B = row, C = col. Output: HL = wTilemap + B*20 + C
	hlcoord 0, 0
	ld de, SCREEN_WIDTH
	ld a, b
	and a
	jr z, .add_col
.row_loop
	add hl, de
	dec a
	jr nz, .row_loop
.add_col
	ld b, 0
	add hl, bc
	ret

.safari_text:
	db "SAFARI    @"
.zone_text:
	db " ZONE    @"
.AreaNames:
	dw .Area1Name
	dw .Area2Name
	dw .Area3Name
	dw .Area4Name
.Area1Name:
	db "AREA 1 (FIELD)@"
.Area2Name:
	db "AREA 2 (FOREST)@"
.Area3Name:
	db "AREA 3 (SAVANNAH)@"
.Area4Name:
	db "AREA 4 (DEEP)@"


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; CONTEST END ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; ROAMING ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; wRoamMon1:: roam_struct wRoamMon1
; wRoamMon2:: roam_struct wRoamMon2
; wRoamMon3:: roam_struct wRoamMon3
; roam_struct: MACRO
; \1Species::   db
; \1Level::     db
; \1MapGroup::  db
; \1MapNumber:: db
; \1HP::        db
; \1DVs::       dw
; ENDM

Dex_Check_roaming:
	ld a, [wCurSpecies]
	ld hl, wRoamMon1Species
	cp [hl]
	jr z, .found
	ld hl, wRoamMon2Species
	cp [hl]
	jr z, .found
	ld hl, wRoamMon3Species
	cp [hl]
	jr z, .found
	ld hl, wRoamMon4Species
	cp [hl]
	jr z, .found
	; none found
	ld a, 1
	ret
.found
	xor a
	ret

Pokedex_DetailedArea_roaming:
	call Dex_Check_roaming
	and a
	jp nz, Pokedex_Skip_Empty_Area_Category
	
	xor a
	ld [wPokedexEvoStage2], a
	ld [wPokedexEvoStage3], a

	; print the title, ROAMING
	ld de, .roaming_text
	ld hl, String_pokemon
	call Print_Category_text

	ld bc, 0 ; print line counter for 'DexEntry_adjusthlcoord' in 'c'
	ld a, [wCurSpecies]
	ld hl, wRoamMon1Species
	cp [hl]
	call z, Dex_Print_Roamer_Info
	
	ld a, [wCurSpecies]
	ld hl, wRoamMon2Species
	cp [hl]
	call z, Dex_Print_Roamer_Info

	ld a, [wCurSpecies]
	ld hl, wRoamMon3Species
	cp [hl]
	call z, Dex_Print_Roamer_Info

	ld a, [wCurSpecies]
	ld hl, wRoamMon4Species
	cp [hl]
	call z, Dex_Print_Roamer_Info
.donedone
	ld a, [wPokedexEntryType] ; roaming
	inc a
	call DexEntry_NextCategory
	ret
.roaming_text:
	db "ROAMING   @"


Dex_Print_Roamer_Info:
	; push bc ; line counter in c
	; roamer ptr in hl
	; line counter in c
	inc hl ; now pointing to LVL
	ld a, [hl] ; roamer LVL
	ld [wPokedexEvoStage2], a ; roamer LVL

	inc hl ; now pointing to map group
	ld a, [hli] ; now pointing to map num
	ld e, a
	ld a, [hli] ; now pointing to HP
	ld d, a

	ld a, [hli] ; now pointing to DVs
	ld [wPokedexEvoStage3], a ; Roamer HP

	push hl ; now pointing to DVs

	farcall GetMapGroupNum_Name ; map info in 'de'
	; map name ptr is in de
	hlcoord 2 , 9
	call DexEntry_adjusthlcoord ; current print line needs to be in c
	ld a, BANK(MapGroupNum_Names)
	push bc ; current print line in c
	call PlaceFarString
	pop bc ; current print line in c

	;print roamer's lvl	
	ld a, [wPokedexEvoStage2]
	cp 100
	jr nz, .two_digits
	hlcoord 4, 10
	jr .lvl_spot_decided
.two_digits
	hlcoord 3, 10
.lvl_spot_decided
	call DexEntry_adjusthlcoord ; current print line needs to be in c
	push bc ; current print line in c
	lb bc, 1, 3 ; num of bytes of the number, max digits
	ld de, wPokedexEvoStage2 ; roamer's LVL
	call PrintNum
	pop bc ; current print line in c
	; print lvl symbol
	hlcoord 3, 10
	call DexEntry_adjusthlcoord ; current print line needs to be in c
	ld [hl], "<DEX_LV>" ; lvl symbol

; if HP is 0, means the DVs havent been init'd yet upon seeing it in battle for the first time
; if HP is 0, don't print
	push bc ; current print line in c
	ld a, [wPokedexEvoStage3] ; Roamer's HP
	and a
	jr z, .not_initd
; HP string and /
	hlcoord 8, 10
	call DexEntry_adjusthlcoord ; current print line needs to be in c
	ld de, .hp_text
	call PlaceString
	pop bc ; current print line in c
	; current HP
	
	hlcoord 12, 10
	call DexEntry_adjusthlcoord ; current print line needs to be in c
	ld de, wPokedexEvoStage3 ; Roamer's HP
	push bc ; current print line in c
	lb bc, 1, 3 ; num of bytes of the number, max digits
	call PrintNum
	ld a, 1 ; for next check

.not_initd
	pop bc ; current print line in c
	pop hl ; ; now pointing to DVs
; check if shiny
	push bc  ; current print line in c
	; check if DVs are init'd
	and a ; will still be zero if we jumped here after DV check, else will be 1
	jr z, .not_shiny

	ld b, h
	ld c, l
	farcall CheckShininess ; ptr needs to be in bc
	; scf if shiny
	; jr nc, .not_shiny
	; shiny tile is $64
	pop bc ; current print line in c
	push bc ; current print line in c
	hlcoord 1, 10
	call DexEntry_adjusthlcoord ; current print line needs to be in c
	ld [hl], "<DEX_⁂>"
; shiny check done
.not_shiny
	pop bc ; line counter in c
	inc c ; for next print, in case there are mult roamers of same species
	inc c
	ret
.hp_text:
	db "HP:@"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; ROAMING END ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; CASINO ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Dex_Check_casino:
; assume no repeat species entries per region
; return zero in 'a' if found, else 1 in 'a'
	xor a
	ld [wPokedexEvoStage2], a
	ld hl, CasinoMons ; pointing to johto casino map_id
	inc hl
	inc hl ; pointing to casino mon species
.loop ; for johto casino
	ld a, BANK(CasinoMons)
	call GetFarByte
	cp -1
	jr z, .check_kanto_casino
	; we arent at the end yet, so this byte is the species
	ld c, a ; pokemon species of entry in EventWildMons/GiftMons
	ld a, [wCurSpecies] ; current pokedex entry species
	cp c
	jr z, .found
	; species didnt match, inc hl by 3, need to check for -1
.loop_b	
	ld de, 3 ; size of casinomon entry, 3 bytes
	add hl, de
	jr .loop
.check_kanto_casino
	ld a, [wPokedexEvoStage2]
	and a
	jr nz, .notfound
	inc a
	ld [wPokedexEvoStage2], a
	jr .loop_b
.found
	xor a
	ret
.notfound
	ld a, 1
	ret

Pokedex_DetailedArea_casino:
; 2 lines per entry: map name, coins
	call Dex_Check_casino
	and a
	jp nz, Pokedex_Skip_Empty_Area_Category
	
	xor a
	ld [wPokedexEvoStage2], a ; 0 if we havent printed a johto casino mon
	ld [wPokedexEvoStage3], a

	; print the title, CASINO PRIZE
	ld de, .casino_text
	ld hl, .prize_text
	call Print_Category_text

; johto casino
	ld hl, CasinoMons + 2 ; ptr to 1st johto casinomon species
.johto_loop
	ld a, BANK(CasinoMons)
	call GetFarByte
	cp -1
	jr z, .kanto_loop_setup
	; we arent at the end yet, so this byte is the species
	ld c, a ; pokemon species of entry in EventWildMons/GiftMons
	ld a, [wCurSpecies] ; current pokedex entry species
	ld de, CasinoMons ; johto casino map_id
	cp c
	call z, Print_casinomon
	; inc hl by 3, need to check for -1
	ld de, 3 ; size of casinomon entry, 3 bytes
	add hl, de
	jr .johto_loop
.kanto_loop_setup
	inc hl ; ptr to kanto casino map_id
	push hl ; ptr to kanto casino map_id
	inc hl
	inc hl ; first kanto casinomon species
.kanto_loop
	ld a, BANK(CasinoMons)
	call GetFarByte
	cp -1
	jr z, .kanto_done
	; we arent at the end yet, so this byte is the species
	ld c, a ; pokemon species of entry in EventWildMons/GiftMons
	ld a, [wCurSpecies] ; current pokedex entry species
	pop de ; kanto casino map_id ptr
	push de ; kanto casino map_id ptr
	cp c
	call z, Print_casinomon
	; inc hl by 3, need to check for -1
	ld de, 3 ; size of casinomon entry, 3 bytes
	add hl, de
	jr .kanto_loop
.kanto_done
	pop hl ; ptr to kanto casino map_id, clean stack
.donedone
	ld a, [wPokedexEntryType] ; casino
	inc a
	call DexEntry_NextCategory
	ret
.casino_text:
	db "CASINO    @"
.prize_text:
	db " PRIZE   @"

Print_casinomon:
	; 'de' has casino map_id ptr
	push hl ; current casinomon species ptr

	ld h, d
	ld l, e
	ld a, BANK(CasinoMons)
	call GetFarWord
	ld d, h
	ld e, l
	farcall GetMapGroupNum_Name ; map info in 'de'
	ld a, [wPokedexEvoStage2]
	and a
	jr z, .first_print_map_id
	hlcoord 2, 12
	jr .print_map_id
.first_print_map_id
	hlcoord 2, 9
.print_map_id
	; map name ptr is in de
	ld a, BANK(MapGroupNum_Names)
	call PlaceFarString
	
	pop hl ; current casinomon species ptr
	push hl ; current casinomon species ptr
	inc hl ; pointing to coins ptr
	ld a, BANK(CasinoMons)
	call GetFarWord ; hl contains coins
	
	; print Casino Coins req, a 2 byte number, using wCurDamage
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
	ld de, wCurDamage

	ld a, [wPokedexEvoStage2]
	and a
	jr z, .first_print_coins
	hlcoord 2, 13
	jr .print_coins
.first_print_coins
	hlcoord 2, 11
.print_coins
	lb bc, 2, 5 ; 2 byte number, up to 5 digits
	push hl ; print location
	call PrintNum
	pop hl ; print location
	ld de, 7 ; spaces to inc print line over
	add hl, de
	ld de, .coins_text
	call PlaceString

	ld a, 1
	ld [wPokedexEvoStage2], a
	pop hl ; current casinomon species ptr
	ret

.coins_text:
	db "COINS@"
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; CASINO END ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; NPC TRADES ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; NPCTrades::
; NPCTRADE_GIVEMON  rb
; NPCTRADE_GETMON   rb
; NPCTRADE_ITEM     rb
; NPCTRADE_GENDER   rb
	; species wanted, species offering, item mon holds, requested gender, map
	; check corresponding trade flag array: wram.asm, wTradeFlags
		; ld b, CHECK_FLAG
		; call TradeFlagAction
		; ld hl, wTradeFlags
		; ld a, [wJumptableIndex]
		; ld c, a
		; predef SmallFarFlagAction
		; ld a, c
		; and a
		; ret

Dex_Check_npctrades:
; return zero in 'a' if found (and not yet completed), else 1 in 'a'
	ld hl, NPCTrades
	ld bc, 0 ; count in b, corresponding to NUM_NPC_TRADES
	ld de, NPCTRADE_GETMON
	add hl, de
.loop
	ld a, NUM_NPC_TRADES
	cp b ; count, trade entry index
	jr z, .notfound

	ld a, BANK(NPCTrades)
	call GetFarByte

	ld c, a ; pokemon species of entry in NPCTrades
	ld a, [wCurSpecies] ; current pokedex entry species
	cp c
	jr nz, .next

	; Skip if this NPC trade has already been completed
	push hl
	push bc
	ld c, b ; trade index in c for SmallFarFlagAction
	ld hl, wTradeFlags
	ld b, CHECK_FLAG
	predef SmallFarFlagAction
	ld a, c
	pop bc
	pop hl
	and a
	jr z, .found

.next
	; species didnt match or trade already done, inc hl by NPCTRADE_STRUCT_LENGTH
	ld de, NPCTRADE_STRUCT_LENGTH ; size of npctrade entry, NPCTRADE_STRUCT_LENGTH
	add hl, de
	inc b ; count, trade entry index
	jr .loop
.found
	xor a
	ret
.notfound
	ld a, 1
	ret

Pokedex_DetailedArea_npctrades:
; 1 full page per entry
	call Dex_Check_npctrades
	and a
	jp nz, Pokedex_Skip_Empty_Area_Category

	xor a
	ld [wPokedexEvoStage2], a ; signals additional species entries
	ld [wPokedexEvoStage3], a

	; print the title, NPC Trade
	ld de, .npctrade_text
	ld hl, .trade_text
	call Print_Category_text

; cannot assume there will be no species repeats
	ld hl, NPCTrades
	ld c, NPCTRADE_STRUCT_LENGTH
	ld a, [wPokedexStatus] ; wildmon index
	call AddNTimes
	ld a, [wPokedexStatus] ; wildmon index
	ld b, a ; count in b, corresponding to NUM_NPC_TRADES
	ld de, NPCTRADE_GETMON
	add hl, de

.loop
	ld a, NUM_NPC_TRADES
	cp b ; count, trade entry index
	jr z, .donedone

	ld a, BANK(NPCTrades)
	call GetFarByte

	ld c, a ; pokemon species of entry in NPCTrades
	ld a, [wCurSpecies] ; current pokedex entry species
	cp c
	jr nz, .return

	; Skip if this NPC trade has already been completed
	push hl
	push bc
	ld c, b ; trade index in c for SmallFarFlagAction
	ld hl, wTradeFlags
	ld b, CHECK_FLAG
	predef SmallFarFlagAction
	ld a, c
	pop bc
	pop hl
	and a
	jr z, .found

.return
	; species didnt match or trade already done, inc hl by NPCTRADE_STRUCT_LENGTH
	ld de, NPCTRADE_STRUCT_LENGTH ; size of npctrade entry, NPCTRADE_STRUCT_LENGTH
	add hl, de
	inc b ; count, trade entry index
	call DexArea_IncWildMonIndex
	jr .loop
.donedone
	ld a, [wPokedexEntryType] ; NPC trade
	inc a
	call DexEntry_NextCategory
	ret
.inc_page
	call DexArea_IncWildMonIndex
	call DexEntry_IncPageNum
	; page number is currently in a
	xor a ; to ensure a isnt actually returned at -1. 0 is for normal
	ret
.found
	ld a, [wPokedexEvoStage2]
	and a
	jr nz, .inc_page
	; if we're here, means print the entry, and set wPokedexEvoStage2 to 1
	inc a
	ld [wPokedexEvoStage2], a ; next time, if we find a species match, it's a look-ahead
	; hl is pointing to Target Trade Mon
	call Dex_Print_TradeMon_Info
	jr .return

.npctrade_text:
	db "NPC       @"
.trade_text:
	db " TRADE   @"


Dex_Print_TradeMon_Info:
	; 'de': location: 		hlcoord 2, 10
	; 'hl': blurb/hint: 	hlcoord 2, 11
	push bc ; 'b' is current count out of max NUM_NPC_TRADES
	; 'hl' is currently pointing to Target Trade Mon in NPCTrades
	dec hl ; 'hl' now pointing to base of NPCTrades entry, Requested Species
	dec hl
	push hl ; pointing to base of NPCTrades entry, Requested Species
	
	; use 'b' to get map from NPCTradeMons_Locations
	ld hl, NPCTradeMons_Locations
	ld c, b
	ld b, 0
	add hl, bc
	add hl, bc ; add twice because map_id is 2 bytes
	ld a, BANK(NPCTradeMons_Locations)
	call GetFarWord
	ld d, h 
	ld e, l	
	farcall GetMapGroupNum_Name ; map info in 'de'
	; map name ptr is in de
	hlcoord 2 , 9
	ld a, BANK(MapGroupNum_Names)
	call PlaceFarString

	hlcoord 2, 11
	ld de, .OT_Name_Text ; "OT/@"
	call PlaceString
	hlcoord 2, 12
	ld de, .Nickname_Text ; "NAME/@"
	call PlaceString
	hlcoord 2, 13
	ld de, .GivenItem_Text ; "HOLDING/@"
	call PlaceString
	hlcoord 2, 14
	ld de, .WantedMon_Text ; "FOR/@"
	call PlaceString

; requested mon species, hlcoord 8, 15
	pop hl ; pointing to base of NPCTrades entry, Requested Species
	push hl ; pointing to base of NPCTrades entry, Requested Species
	ld bc, NPCTRADE_GIVEMON
	add hl, bc	
	ld a, [wTempSpecies]
	push af ; real current mon species
	ld a, BANK(NPCTrades)
	call GetFarByte
	ld [wCurSpecies], a
	ld [wTempSpecies], a
	call GetPokemonName
	hlcoord 8, 14
	call PlaceString
	pop af ; real species
	ld [wCurSpecies], a
	ld [wTempSpecies], a
; if gender req, put at hlcoord 7, 15
	pop hl ; pointing to base of NPCTrades entry, NPCTRADE_DIALOG
	push hl ; pointing to base of NPCTrades entry, NPCTRADE_DIALOG
	ld bc, NPCTRADE_GENDER
	add hl, bc
	ld a, BANK(NPCTrades)
	call GetFarByte
	ld c, " "
	cp TRADE_GENDER_EITHER
	jr z, .gender_done
	ld c, "♂"
	cp TRADE_GENDER_MALE
	jr z, .gender_done
	ld c, "♀"
	; fallthrough
.gender_done
	hlcoord 7, 14
	ld [hl], c
; original trainer name
	pop hl ; pointing to base of NPsCTrades entry, NPCTRADE_DIALOG
	push hl ; pointing to base of NPCTrades entry, NPCTRADE_DIALOG
	ld bc, NPCTRADE_OT_NAME
	add hl, bc
	ld d, h 
	ld e, l	
	hlcoord 8, 11
	ld a, BANK(NPCTrades)
	call PlaceFarString

; held item, hlcoord 8, 14
	pop hl ; pointing to base of NPCTrades entry, Requested Species
	push hl ; pointing to base of NPCTrades entry, Requested Species
	ld bc, NPCTRADE_ITEM
	add hl, bc	
	ld a, [wTempSpecies]
	push af ; real current mon species
	ld a, BANK(NPCTrades)
	call GetFarByte
	ld [wNamedObjectIndex], a
	call GetItemName
	hlcoord 8, 13
	call PlaceString
	pop af ; real species
	ld [wCurSpecies], a
	ld [wTempSpecies], a

; traded mon nickname
	pop hl ; pointing to base of NPsCTrades entry, NPCTRADE_DIALOG
	push hl ; pointing to base of NPCTrades entry, NPCTRADE_DIALOG
	ld bc, NPCTRADE_NICKNAME
	add hl, bc
	ld d, h 
	ld e, l	
	hlcoord 8, 12
	ld a, BANK(NPCTrades)
	call PlaceFarString

	pop hl ; pointing to base of NPCTrades entry, NPCTRADE_DIALOG
	inc hl
	inc hl ; pointing to Target Trade Mon in NPCTrades
	pop bc ; 'b' is current count out of max NUM_NPC_TRADES
	ret

.OT_Name_Text:
	db "OT/@"
.Nickname_Text:
	db "NAME/@"
.GivenItem_Text:
	db "HOLD/@"
.WantedMon_Text:
	db "FOR/@"	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; NPC TRADES END ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; EVENT MONS ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
IsRoamerSpecies:
	; Input: C = species ID
	; Output: Z if C is one of the 4 roamers (RAIKOU, ENTEI, SUICUNE, MEW), NZ otherwise
	ld a, c
	cp RAIKOU
	ret z
	cp ENTEI
	ret z
	cp SUICUNE
	ret z
	cp MEW
	ret

Dex_Check_eventmons:
; EventWildMons or GiftMons in 'hl'
; return zero in 'a' if found, else 1 in 'a'
	; species, EVENT_FLAG, map_id, blurb string ptr
	; ends with -1
.loop
	ld a, BANK(EventWildMons)
	call GetFarByte ; will be -1 at the end, otherwise it's the species
	cp -1
	jr z, .notfound
	; we arent at the end yet, so this byte is the species
	ld c, a ; pokemon species of entry in EventWildMons/GiftMons
	ld a, [wCurSpecies] ; current pokedex entry species
	cp c
	jr nz, .skip_entry

	cp MISSINGNO
	jr z, .check_missingno_scene

	; check event flag (skip if already triggered/obtained)
	push hl ; pointing to species byte
	inc hl ; now pointing to event flag
	ld a, BANK(EventWildMons)
	call GetFarWord
	ld d, h
	ld e, l
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	pop hl ; restore pointer to species byte
	and a
	jr z, .found
	jr .skip_entry

.check_missingno_scene
	ld a, [wCinnabarIslandSceneID]
	cp SCENE_CINNABARISLAND_MISSINGNO
	jr z, .found

.skip_entry
	; species didnt match or event already completed, inc hl by 7
	ld de, 7 ; size of specialencounter entry, 7 bytes
	add hl, de
	jr .loop
.found
	xor a
	ret
.notfound
	ld a, 1
	ret

Pokedex_DetailedArea_eventmons:
	; 'hl' is EventWildMons/GiftMons
	ld bc, 7 ; specialencounter is 7 bytes, need to check for -1
	ld a, [wPokedexStatus] ; wildmon index
	call AddNTimes
.loop
	ld a, BANK(EventWildMons)
	call GetFarByte ; will be -1 at the end, otherwise it's the species
	cp -1
	jr z, .donedone

	ld c, a ; pokemon species of entry in EventWildMons/GiftMons
	ld a, [wCurSpecies] ; current pokedex entry species
	cp c
	jr nz, .notfound

	cp MISSINGNO
	jr z, .check_missingno_scene

	; check event flag (skip if already triggered/obtained)
	push hl ; pointing to species byte
	inc hl ; now pointing to event flag
	ld a, BANK(EventWildMons)
	call GetFarWord ; event flag constant in 'hl'
	ld d, h ; event flag
	ld e, l ; event flag
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	pop hl ; restore pointer to species byte
	and a
	jr nz, .notfound
	jr .show_entry

.check_missingno_scene
	ld a, [wCinnabarIslandSceneID]
	cp SCENE_CINNABARISLAND_MISSINGNO
	jr nz, .notfound

.show_entry
	; get map name
	inc hl
	inc hl
	inc hl ; now pointing to map_id
	push hl ; pointing to map_id
	ld a, BANK(EventWildMons)
	call GetFarWord ; map_id in 'hl'
	ld d, h
	ld e, l
	pop hl ; pointing to map_id

	; get blurb str
	inc hl
	inc hl ; now pointing to hint blurb str double ptr
	push hl ; pointing to hint blurb str double ptr
	ld a, BANK(EventWildMons)
	call GetFarWord ; blurb hint ptr in 'hl'
	call Dex_Print_EventMon_Info
	pop hl ; pointing to hint blurb str double ptr

	; check any remaining
	inc hl
	inc hl ; now pointing to next species index
	call Dex_Check_eventmons ; 0 means found
	and a
	jr z, .inc_page
	; else, fallthrough
.donedone
	ld a, [wPokedexEntryType] ; event mon
	inc a
	call DexEntry_NextCategory
	ret

.notfound
	; species didnt match or event flag already set, inc hl by 7
	ld de, 7 ; size of specialencounter entry, 7 bytes
	add hl, de ; pointing to next species byte
	call DexArea_IncWildMonIndex
	jp .loop

.inc_page
	call DexArea_IncWildMonIndex
	call DexEntry_IncPageNum
	; page number is currently in a
	xor a ; to ensure a isnt actually returned at -1. 0 is for normal
	ret



Dex_Print_EventMon_Info:
	; 'de': location: 		hlcoord 2, 10
	; 'hl': blurb/hint: 	hlcoord 2, 11
	push hl ; blurb/hint str ptr

	farcall GetMapGroupNum_Name ; map info in 'de'
	; map name ptr is in de
	hlcoord 2 , 9
	ld a, BANK(MapGroupNum_Names)
	call PlaceFarString

	pop de ; blurb/hint str ptr
	hlcoord 2 , 11
	ld a, BANK(EventWildMons)
	call PlaceFarString	
	ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; EVENT WILD MONS ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Pokedex_DetailedArea_eventwildmons:
	ld hl, EventWildMons
	call Dex_Check_eventmons
	and a
	jp nz, Pokedex_Skip_Empty_Area_Category
	
	xor a
	ld [wPokedexEvoStage2], a
	ld [wPokedexEvoStage3], a

	; print the title, SPECIAL ENCOUNTER
	ld de, .eventwildmon_text
	ld hl, .eventwildmon_text2
	call Print_Category_text	

	ld hl, EventWildMons
	jp Pokedex_DetailedArea_eventmons
	
.eventwildmon_text:
	db "SPECIAL   @"
.eventwildmon_text2:
	db "ENCOUNTER@"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; EVENT WILD MONS END ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; GIFT MONS ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Pokedex_DetailedArea_giftmons:
	ld hl, GiftMons
	call Dex_Check_eventmons
	and a
	jp nz, Pokedex_Skip_Empty_Area_Category
	
	xor a
	ld [wPokedexEvoStage2], a
	ld [wPokedexEvoStage3], a

	; print the title, GIFT POKEMON
	ld de, .giftmon_text
	ld hl, String_pokemon
	call Print_Category_text	

	ld hl, GiftMons
	jp Pokedex_DetailedArea_eventmons

.giftmon_text:
	db "GIFT      @"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; GIFT MONS END ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; EVENT MONS END ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
