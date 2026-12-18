DEF POKEDEX_STATSPAGE_MAX_PAGE_NUM EQU 5
EXPORT POKEDEX_STATSPAGE_MAX_PAGE_NUM

String_BASE_text:
	db "BASE       @" ; @ 8, 6
String_STATS_text:
	db " STATS     @" ; @ 8, 7
DisplayDexMonStats::
	ld a, [wTempSpecies]
	ld [wCurSpecies], a
	call GetBaseData		;make sure corrct data displayed when switch pokemon being viewed

	ld a, DEXENTRY_BASESTATS
	call HandlePageNumReset
	xor a					;eliminate the 1-frame flicker 
	ldh [hBGMapMode], a		;when flipping between pages
	call Pokedex_Clearbox
	farcall DisplayDexMonType_CustomGFX

; place category name
	ld de, String_BASE_text
	ld hl, String_STATS_text
	call Print_Category_text	

	call Pokedex_PrintPageNum ; page num is also returned in a
	and a
	jr z, .print_page1
	cp 1
	jr z, .print_page2
	cp 2
	jr z, .print_page3
	cp 3
	jr z, .print_page4
	jr .print_page5

; Page 1: Base Stats, BST
.print_page1
	call Pokedex_GBS_Stats
	call Pokedex_BST
	jr .done

; Page 2: Catch Rate, EV Yield
.print_page2
	call Pokedex_CatchRate
	call Pokedex_PrintBaseEVs
	jr .done

; Page 3: Growth Speed, EXP Yield
.print_page3
	call Pokedex_Get_Growth
	call Pokedex_PrintBaseExp
	call Pokedex_HeightWeight
	jr .done

; Page 4: Egg Cycles, Egg Groups, Gender Ratio
.print_page4
	call Pokedex_EggG_SetUp
	call Pokedex_PrintHatchSteps
	call Pokedex_Get_GenderRatio
	jr .done

; Page 5: Wild Held Items, Height & Weight
.print_page5
	call Pokedex_Get_Items
	

.done
	ld a, 1					;eliminate the 1-frame flicker 
	ldh [hBGMapMode], a		;when flipping between pages
	jp DexEntry_IncPageNum  ;Change next page number
	
.Base_stats_text:
	db "BASE STATS@"

Pokedex_GBS_Stats:
	hlcoord 1, 9
	ld de, .String_abbrv_BS_text1
	call PlaceString
	hlcoord 1, 10
	ld de, .String_abbrv_BS_text2
	call PlaceString
	hlcoord 1, 11
	ld de, .String_abbrv_BS_text3
	call PlaceString

	hlcoord 6, 9
	ld de, wBaseHP
	lb bc, 1, 3 ; 1 byte, 3 digits
	call PrintNum
	hlcoord 15, 9
	ld de, wBaseSpeed
	lb bc, 1, 3 ; 1 byte, 3 digits
	call PrintNum

	hlcoord 6, 10
	ld de, wBaseAttack
	lb bc, 1, 3 ; 1 byte, 3 digits
	call PrintNum
	hlcoord 15, 10
	ld de, wBaseDefense
	lb bc, 1, 3 ; 1 byte, 3 digits
	call PrintNum

	hlcoord 6, 11
	ld de, wBaseSpecialAttack
	lb bc, 1, 3 ; 1 byte, 3 digits
	call PrintNum
	hlcoord 15, 11
	ld de, wBaseSpecialDefense
	lb bc, 1, 3 ; 1 byte, 3 digits
	call PrintNum
	ret

.String_abbrv_BS_text1:
	db "  HP      SPE     @"
.String_abbrv_BS_text2:
	db " ATK      DEF     @"
.String_abbrv_BS_text3:
	db " SPA      SPD     @"

Pokedex_BST:
	hlcoord 2, 13
	ld de, .BS_Total_text
	call PlaceString

	xor a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	
	ld h, 0
	ld a, [wBaseHP]
	ld l, a
	ld b, h
	ld c, l
	ld h, 0
	ld a, [wBaseSpeed]
	ld l, a
	add hl, bc

	ld b, h
	ld c, l
	ld h, 0
	ld a, [wBaseAttack]
	ld l, a
	add hl, bc

	ld b, h
	ld c, l
	ld h, 0
	ld a, [wBaseDefense]
	ld l, a
	add hl, bc

	ld b, h
	ld c, l
	ld h, 0
	ld a, [wBaseSpecialAttack]
	ld l, a
	add hl, bc

	ld b, h
	ld c, l
	ld h, 0
	ld a, [wBaseSpecialDefense]
	ld l, a
	add hl, bc

	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a

	hlcoord 15, 13
	ld de, wCurDamage
	lb bc, 2, 3
	call PrintNum

	xor a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ret
.BS_Total_text:
	db "Base Total:@"

Pokedex_Get_Items:
	ld a, [wCurSpecies]
	push af
	ld a, [wTempSpecies]
	ld [wCurSpecies], a
	call GetBaseData

	hlcoord 2, 9
	ld de, .BS_ITEM_text
	call PlaceString

	hlcoord 2, 11
	ld de, .BS_ITEM100
	call PlaceString
	hlcoord 2, 13
	ld de, .BS_ITEM1
	call PlaceString
	hlcoord 2, 15
	ld de, .BS_ITEM2
	call PlaceString

	; Check if both held items are identical (and not NO_ITEM)
	ld a, [wBaseItem1]
	and a
	jr z, .Not100Percent
	ld b, a
	ld a, [wBaseItem2]
	cp b
	jr nz, .Not100Percent

	; Same non-zero item in both slots -> populate [100%], show "---" for [45%] and [5%]
	ld a, [wBaseItem1]
	ld b, a
	farcall TimeCapsule_ReplaceTeruSama
	ld a, b
	ld [wNamedObjectIndex], a
	call GetItemName
	hlcoord 8, 11
	call PlaceString

	hlcoord 8, 13
	ld de, .ThreeDashes
	call PlaceString
	hlcoord 8, 15
	ld de, .ThreeDashes
	call PlaceString
	jr .Done

.Not100Percent:
	; Show "---" for [100%], then populate [45%] and [5%]
	hlcoord 8, 11
	ld de, .ThreeDashes
	call PlaceString

.WildHeldItems1:
	ld de, .ThreeDashes
	ld a, [wBaseItem1]
	and a
	jr z, .Item1Done
	ld b, a
	farcall TimeCapsule_ReplaceTeruSama
	ld a, b
	ld [wNamedObjectIndex], a
	call GetItemName
.Item1Done
	hlcoord 8, 13
	call PlaceString

.WildHeldItems2:
	ld de, .ThreeDashes
	ld a, [wBaseItem2]
	and a
	jr z, .Item2Done
	ld b, a
	farcall TimeCapsule_ReplaceTeruSama
	ld a, b
	ld [wNamedObjectIndex], a
	call GetItemName
.Item2Done
	hlcoord 8, 15
	call PlaceString

.Done:
	pop af
	ld [wCurSpecies], a
	ld [wTempSpecies], a
	ret

.ThreeDashes:
	db "---@"
.BS_ITEM_text:
	db "Wild Held Items:@"
.BS_ITEM100:
	db "[100<%>]@"
.BS_ITEM1:
	db "[ 45<%>]@"
.BS_ITEM2:
	db "[  5<%>]@"




Pokedex_CatchRate:
	hlcoord 2, 14
	ld de, .BS_Catchrate
	call PlaceString
	hlcoord 15, 14
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	ld de, wBaseCatchRate
	call PrintNum
	ret
;Catch Rate
.BS_Catchrate:
	db "Catch Rate: @"
	
Pokedex_PrintBaseExp:
	hlcoord 2, 9
	ld de, .Exp_text
	call PlaceString
	hlcoord 14, 9
	ld de, wBaseExp
	lb bc, 1, 3 ; 1 byte, 3 possible digits
	call PrintNum
	ret
.Exp_text:
	db "EXP Yield:@"

Pokedex_Get_Growth::
;Growth rate
	ld a, [wBaseGrowthRate]
	ld de, .growth_Medfast
	cp GROWTH_MEDIUM_FAST
	jr z, .Growth_print
	ld a, [wBaseGrowthRate]
	ld de, .growth_slightfast
	cp GROWTH_SLIGHTLY_FAST
	jr z, .Growth_print
	ld a, [wBaseGrowthRate]
	ld de, .growth_slightslow
	cp GROWTH_SLIGHTLY_SLOW
	jr z, .Growth_print
	ld a, [wBaseGrowthRate]
	ld de, .growth_medslow
	cp GROWTH_MEDIUM_SLOW
	jr z, .Growth_print
	ld a, [wBaseGrowthRate]
	ld de, .growth_fast
	cp GROWTH_FAST
	jr z, .Growth_print
	ld de, .growth_slow
.Growth_print
	hlcoord 2, 11
	call PlaceString
	ret

.growth_Medfast:
	db "Med. Fast Growth@"
.growth_slightfast
	db "Sml. Fast Growth@"
.growth_slightslow
	db "Sml. Slow Growth@"
.growth_medslow
	db "Med. Slow Growth@"
.growth_fast
	db "Fast Growth@"
.growth_slow
	db "Slow Growth@"

Pokedex_EggG_SetUp:
	ld a, [wBaseEggGroups]
	push af
	and $f
	ld b, a
	pop af
	and $f0
	swap a
	ld c, a
	hlcoord 2, 11
	ld de, .BS_Egg_text1
	push bc
	call PlaceString
	pop bc
	call Pokedex_Get_EggGroup
	hlcoord 4, 12
	push bc
	call PlaceString
	pop bc
	ld a, b
	cp c
	jr z, .EggGroups_DONE
;;; Print second egg group
	hlcoord 2, 11
	ld de, .BS_Egg_text2
	push bc
	call PlaceString
	pop bc
	ld b, c
	call Pokedex_Get_EggGroup
	hlcoord 4, 13
	call PlaceString ;no longer need to preserve bc
.EggGroups_DONE
	ret
.BS_Egg_text1:
	db "Egg Group: @"
.BS_Egg_text2:
	db "Egg Groups: @"

Pokedex_Get_EggGroup:
;; have the fixed group num in 'a' already
;; return 'de' as the text for matching group
	ld a, b
	ld de, .EggG_Monster_text
	cp EGG_MONSTER
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Amphibian_text
	cp EGG_WATER_1
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Bug_text
	cp EGG_BUG
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Flying_text
	cp EGG_FLYING
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Field_text
	cp EGG_GROUND
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Fairy_text
	cp EGG_FAIRY
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Grass_text
	cp EGG_PLANT
	jr z, .Eggret
	ld a, b
	ld de, .EggG_HumanLike_text
	cp EGG_HUMANSHAPE
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Invertebrate_text
	cp EGG_WATER_3
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Mineral_text
	cp EGG_MINERAL
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Amorphous_text
	cp EGG_INDETERMINATE
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Fish_text
	cp EGG_WATER_2
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Dragon_text
	cp EGG_DRAGON
	jr z, .Eggret
	ld a, b
	ld de, .EggG_Ditto_text
	cp EGG_DITTO
	jr z, .Eggret
	ld de, DexEntry_NONE_text
.Eggret
	ret
;;;Egg Groups
.EggG_Monster_text:
	db "Monster@"
.EggG_Amphibian_text:
	db "Amphibian@"
.EggG_Bug_text:
	db "Bug@"
.EggG_Flying_text:
	db "Flying@"
.EggG_Field_text:
	db "Field@"
.EggG_Fairy_text:
	db "Fairy@"
.EggG_Grass_text:
	db "Grass@"
.EggG_HumanLike_text:
	db "Humane-Like@"
.EggG_Invertebrate_text:
	db "Invertebrate@"
.EggG_Mineral_text:
	db "Mineral@"
.EggG_Amorphous_text:
	db "Amorphous@"
.EggG_Fish_text:
	db "Fish@"
.EggG_Ditto_text:
	db "ALL@"
.EggG_Dragon_text:
	db "Dragon@"

Pokedex_Get_GenderRatio::
	hlcoord 2, 14
	ld de, .GR_Text
	call PlaceString
	ld a, [wBaseGender]
	ld de, .GR_always_fem
	cp GENDER_F100
	jr z, .GR_print
	ld a, [wBaseGender]
	ld de, .GR_always_male
	cp GENDER_F0
	jr z, .GR_print
	ld a, [wBaseGender]
	ld de, .GR_QuarterF
	cp GENDER_F25
	jr z, .GR_print
	ld a, [wBaseGender]
	ld de, .GR_Equal
	cp GENDER_F50
	jr z, .GR_print
	ld a, [wBaseGender]
	ld de, .GR_QuartM
	cp GENDER_F75
	jr z, .GR_print
	ld a, [wBaseGender]
	ld de, .GR_MostMale
	cp GENDER_F12_5
	jr z, .GR_print
	ld de, DexEntry_NONE_text
.GR_print
	hlcoord 4, 15
	call PlaceString
	ret

.GR_Text
	db "Gender Ratio: @"
.GR_always_fem:
	db "♀ Only@"
.GR_always_male
	db "♂ Only@"
.GR_QuarterF
	db "1♀:4♂@"
.GR_Equal
	db "1♂:1♀@"
.GR_QuartM
	db "4♀:1♂@"
.GR_MostMale
	db "7♂:1♀@"

Pokedex_PrintHatchSteps:
; wBaseEggSteps
	hlcoord 2, 9
	ld de, .HatchSteps_text
	call PlaceString
	hlcoord 13, 9
	ld de, wBaseEggSteps
	lb bc, 1, 3 ; 1 byte, 3 digits
	call PrintNum
	ret
.HatchSteps_text:
	db "Egg Cycles:@"

MACRO ev_yield
; \1=HP, \2=ATK, \3=DEF, \4=SPE, \5=SPA, \6=SPD
	dw (\1) | ((\2) << 2) | ((\3) << 4) | ((\4) << 6) | ((\5) << 8) | ((\6) << 10)
ENDM

GetSpeciesEVYields::
; Input: [wCurSpecies] = species ID (1..NUM_POKEMON)
; Output: wStringBuffer1[0..5] = authentic Gen 3+ EV yield (0..3) for HP, ATK, DEF, SPE, SPA, SPD
	push hl
	push bc
	push de

	ld a, [wCurSpecies]
	and a
	jr z, .zero
	dec a
	ld e, a
	ld d, 0
	ld hl, Gen3EVYieldTable
	add hl, de
	add hl, de
	ld a, [hli]
	ld c, a
	ld b, [hl] ; bc = 16-bit packed EV yields

	ld hl, wStringBuffer1
	ld d, 6
.unpack_loop
	ld a, c
	and $03
	ld [hli], a
	srl b
	rr c
	srl b
	rr c
	dec d
	jr nz, .unpack_loop
	jr .done

.zero
	ld hl, wStringBuffer1
	ld bc, 6
	xor a
	call ByteFill

.done
	pop de
	pop bc
	pop hl
	ret

Gen3EVYieldTable:
	table_width 2, Gen3EVYieldTable
; Authentic Gen 3+ EV yields: HP, ATK, DEF, SPE, SPA, SPD (exact order of base_stats.asm)
	ev_yield 0, 0, 0, 0, 1, 0 ; 001 BULBASAUR
	ev_yield 0, 0, 0, 0, 1, 1 ; 002 IVYSAUR
	ev_yield 0, 0, 0, 0, 2, 1 ; 003 VENUSAUR
	ev_yield 0, 0, 0, 1, 0, 0 ; 004 CHARMANDER
	ev_yield 0, 0, 0, 1, 1, 0 ; 005 CHARMELEON
	ev_yield 0, 0, 0, 0, 3, 0 ; 006 CHARIZARD
	ev_yield 0, 0, 1, 0, 0, 0 ; 007 SQUIRTLE
	ev_yield 0, 0, 1, 0, 0, 1 ; 008 WARTORTLE
	ev_yield 0, 0, 0, 0, 0, 3 ; 009 BLASTOISE
	ev_yield 1, 0, 0, 0, 0, 0 ; 010 CATERPIE
	ev_yield 0, 0, 2, 0, 0, 0 ; 011 METAPOD
	ev_yield 0, 0, 0, 0, 2, 1 ; 012 BUTTERFREE
	ev_yield 0, 0, 0, 1, 0, 0 ; 013 WEEDLE
	ev_yield 0, 0, 2, 0, 0, 0 ; 014 KAKUNA
	ev_yield 0, 2, 0, 0, 0, 1 ; 015 BEEDRILL
	ev_yield 0, 0, 0, 1, 0, 0 ; 016 PIDGEY
	ev_yield 0, 0, 0, 2, 0, 0 ; 017 PIDGEOTTO
	ev_yield 0, 0, 0, 3, 0, 0 ; 018 PIDGEOT
	ev_yield 0, 0, 0, 1, 0, 0 ; 019 RATTATA
	ev_yield 0, 0, 0, 2, 0, 0 ; 020 RATICATE
	ev_yield 0, 0, 0, 1, 0, 0 ; 021 SPEAROW
	ev_yield 0, 0, 0, 2, 0, 0 ; 022 FEAROW
	ev_yield 0, 1, 0, 0, 0, 0 ; 023 EKANS
	ev_yield 0, 2, 0, 0, 0, 0 ; 024 ARBOK
	ev_yield 0, 0, 0, 2, 0, 0 ; 025 PIKACHU
	ev_yield 0, 0, 0, 3, 0, 0 ; 026 RAICHU
	ev_yield 0, 0, 1, 0, 0, 0 ; 027 SANDSHREW
	ev_yield 0, 0, 2, 0, 0, 0 ; 028 SANDSLASH
	ev_yield 1, 0, 0, 0, 0, 0 ; 029 NIDORAN_F
	ev_yield 2, 0, 0, 0, 0, 0 ; 030 NIDORINA
	ev_yield 3, 0, 0, 0, 0, 0 ; 031 NIDOQUEEN
	ev_yield 0, 1, 0, 0, 0, 0 ; 032 NIDORAN_M
	ev_yield 0, 2, 0, 0, 0, 0 ; 033 NIDORINO
	ev_yield 0, 3, 0, 0, 0, 0 ; 034 NIDOKING
	ev_yield 2, 0, 0, 0, 0, 0 ; 035 CLEFAIRY
	ev_yield 3, 0, 0, 0, 0, 0 ; 036 CLEFABLE
	ev_yield 0, 0, 0, 1, 0, 0 ; 037 VULPIX
	ev_yield 0, 0, 0, 1, 0, 1 ; 038 NINETALES
	ev_yield 2, 0, 0, 0, 0, 0 ; 039 JIGGLYPUFF
	ev_yield 3, 0, 0, 0, 0, 0 ; 040 WIGGLYTUFF
	ev_yield 0, 0, 0, 1, 0, 0 ; 041 ZUBAT
	ev_yield 0, 0, 0, 2, 0, 0 ; 042 GOLBAT
	ev_yield 0, 0, 0, 0, 1, 0 ; 043 ODDISH
	ev_yield 0, 0, 0, 0, 2, 0 ; 044 GLOOM
	ev_yield 0, 0, 0, 0, 3, 0 ; 045 VILEPLUME
	ev_yield 0, 1, 0, 0, 0, 0 ; 046 PARAS
	ev_yield 0, 2, 1, 0, 0, 0 ; 047 PARASECT
	ev_yield 0, 0, 0, 0, 0, 1 ; 048 VENONAT
	ev_yield 0, 0, 0, 1, 1, 0 ; 049 VENOMOTH
	ev_yield 0, 0, 0, 1, 0, 0 ; 050 DIGLETT
	ev_yield 0, 0, 0, 2, 0, 0 ; 051 DUGTRIO
	ev_yield 0, 0, 0, 1, 0, 0 ; 052 MEOWTH
	ev_yield 0, 0, 0, 2, 0, 0 ; 053 PERSIAN
	ev_yield 0, 0, 0, 0, 1, 0 ; 054 PSYDUCK
	ev_yield 0, 0, 0, 0, 2, 0 ; 055 GOLDUCK
	ev_yield 0, 1, 0, 0, 0, 0 ; 056 MANKEY
	ev_yield 0, 2, 0, 0, 0, 0 ; 057 PRIMEAPE
	ev_yield 0, 1, 0, 0, 0, 0 ; 058 GROWLITHE
	ev_yield 0, 2, 0, 0, 0, 0 ; 059 ARCANINE
	ev_yield 0, 0, 0, 1, 0, 0 ; 060 POLIWAG
	ev_yield 0, 0, 0, 2, 0, 0 ; 061 POLIWHIRL
	ev_yield 0, 0, 3, 0, 0, 0 ; 062 POLIWRATH
	ev_yield 0, 0, 0, 0, 1, 0 ; 063 ABRA
	ev_yield 0, 0, 0, 0, 2, 0 ; 064 KADABRA
	ev_yield 0, 0, 0, 0, 3, 0 ; 065 ALAKAZAM
	ev_yield 0, 1, 0, 0, 0, 0 ; 066 MACHOP
	ev_yield 0, 2, 0, 0, 0, 0 ; 067 MACHOKE
	ev_yield 0, 3, 0, 0, 0, 0 ; 068 MACHAMP
	ev_yield 0, 1, 0, 0, 0, 0 ; 069 BELLSPROUT
	ev_yield 0, 2, 0, 0, 0, 0 ; 070 WEEPINBELL
	ev_yield 0, 3, 0, 0, 0, 0 ; 071 VICTREEBEL
	ev_yield 0, 0, 0, 0, 0, 1 ; 072 TENTACOOL
	ev_yield 0, 0, 0, 0, 0, 2 ; 073 TENTACRUEL
	ev_yield 0, 0, 1, 0, 0, 0 ; 074 GEODUDE
	ev_yield 0, 0, 2, 0, 0, 0 ; 075 GRAVELER
	ev_yield 0, 0, 3, 0, 0, 0 ; 076 GOLEM
	ev_yield 0, 0, 0, 1, 0, 0 ; 077 PONYTA
	ev_yield 0, 0, 0, 2, 0, 0 ; 078 RAPIDASH
	ev_yield 1, 0, 0, 0, 0, 0 ; 079 SLOWPOKE
	ev_yield 0, 0, 2, 0, 0, 0 ; 080 SLOWBRO
	ev_yield 0, 0, 0, 0, 1, 0 ; 081 MAGNEMITE
	ev_yield 0, 0, 0, 0, 2, 0 ; 082 MAGNETON
	ev_yield 0, 1, 0, 0, 0, 0 ; 083 FARFETCH_D
	ev_yield 0, 1, 0, 0, 0, 0 ; 084 DODUO
	ev_yield 0, 2, 0, 0, 0, 0 ; 085 DODRIO
	ev_yield 0, 0, 0, 0, 0, 1 ; 086 SEEL
	ev_yield 0, 0, 0, 0, 0, 2 ; 087 DEWGONG
	ev_yield 1, 0, 0, 0, 0, 0 ; 088 GRIMER
	ev_yield 1, 1, 0, 0, 0, 0 ; 089 MUK
	ev_yield 0, 0, 1, 0, 0, 0 ; 090 SHELLDER
	ev_yield 0, 0, 2, 0, 0, 0 ; 091 CLOYSTER
	ev_yield 0, 0, 0, 0, 1, 0 ; 092 GASTLY
	ev_yield 0, 0, 0, 0, 2, 0 ; 093 HAUNTER
	ev_yield 0, 0, 0, 0, 3, 0 ; 094 GENGAR
	ev_yield 0, 0, 1, 0, 0, 0 ; 095 ONIX
	ev_yield 0, 0, 0, 0, 0, 1 ; 096 DROWZEE
	ev_yield 0, 0, 0, 0, 0, 2 ; 097 HYPNO
	ev_yield 0, 1, 0, 0, 0, 0 ; 098 KRABBY
	ev_yield 0, 2, 0, 0, 0, 0 ; 099 KINGLER
	ev_yield 0, 0, 0, 1, 0, 0 ; 100 VOLTORB
	ev_yield 0, 0, 0, 2, 0, 0 ; 101 ELECTRODE
	ev_yield 0, 0, 1, 0, 0, 0 ; 102 EXEGGCUTE
	ev_yield 0, 0, 0, 0, 2, 0 ; 103 EXEGGUTOR
	ev_yield 0, 0, 1, 0, 0, 0 ; 104 CUBONE
	ev_yield 0, 0, 2, 0, 0, 0 ; 105 MAROWAK
	ev_yield 0, 2, 0, 0, 0, 0 ; 106 HITMONLEE
	ev_yield 0, 0, 0, 0, 0, 2 ; 107 HITMONCHAN
	ev_yield 2, 0, 0, 0, 0, 0 ; 108 LICKITUNG
	ev_yield 0, 0, 1, 0, 0, 0 ; 109 KOFFING
	ev_yield 0, 0, 2, 0, 0, 0 ; 110 WEEZING
	ev_yield 0, 0, 1, 0, 0, 0 ; 111 RHYHORN
	ev_yield 0, 2, 0, 0, 0, 0 ; 112 RHYDON
	ev_yield 2, 0, 0, 0, 0, 0 ; 113 CHANSEY
	ev_yield 0, 0, 1, 0, 0, 0 ; 114 TANGELA
	ev_yield 2, 0, 0, 0, 0, 0 ; 115 KANGASKHAN
	ev_yield 0, 0, 0, 0, 1, 0 ; 116 HORSEA
	ev_yield 0, 0, 0, 0, 1, 1 ; 117 SEADRA
	ev_yield 0, 1, 0, 0, 0, 0 ; 118 GOLDEEN
	ev_yield 0, 2, 0, 0, 0, 0 ; 119 SEAKING
	ev_yield 0, 0, 0, 1, 0, 0 ; 120 STARYU
	ev_yield 0, 0, 0, 2, 0, 0 ; 121 STARMIE
	ev_yield 0, 0, 0, 0, 0, 2 ; 122 MR__MIME
	ev_yield 0, 1, 0, 0, 0, 0 ; 123 SCYTHER
	ev_yield 0, 0, 0, 0, 2, 0 ; 124 JYNX
	ev_yield 0, 0, 0, 2, 0, 0 ; 125 ELECTABUZZ
	ev_yield 0, 0, 0, 0, 2, 0 ; 126 MAGMAR
	ev_yield 0, 2, 0, 0, 0, 0 ; 127 PINSIR
	ev_yield 0, 1, 0, 1, 0, 0 ; 128 TAUROS
	ev_yield 0, 0, 0, 1, 0, 0 ; 129 MAGIKARP
	ev_yield 0, 2, 0, 0, 0, 0 ; 130 GYARADOS
	ev_yield 2, 0, 0, 0, 0, 0 ; 131 LAPRAS
	ev_yield 1, 0, 0, 0, 0, 0 ; 132 DITTO
	ev_yield 0, 0, 0, 0, 0, 1 ; 133 EEVEE
	ev_yield 2, 0, 0, 0, 0, 0 ; 134 VAPOREON
	ev_yield 0, 0, 0, 2, 0, 0 ; 135 JOLTEON
	ev_yield 0, 2, 0, 0, 0, 0 ; 136 FLAREON
	ev_yield 0, 0, 0, 0, 1, 0 ; 137 PORYGON
	ev_yield 0, 0, 1, 0, 0, 0 ; 138 OMANYTE
	ev_yield 0, 0, 2, 0, 0, 0 ; 139 OMASTAR
	ev_yield 0, 0, 1, 0, 0, 0 ; 140 KABUTO
	ev_yield 0, 2, 0, 0, 0, 0 ; 141 KABUTOPS
	ev_yield 0, 0, 0, 2, 0, 0 ; 142 AERODACTYL
	ev_yield 2, 0, 0, 0, 0, 0 ; 143 SNORLAX
	ev_yield 0, 0, 0, 0, 0, 3 ; 144 ARTICUNO
	ev_yield 0, 0, 0, 0, 3, 0 ; 145 ZAPDOS
	ev_yield 0, 0, 0, 0, 3, 0 ; 146 MOLTRES
	ev_yield 0, 1, 0, 0, 0, 0 ; 147 DRATINI
	ev_yield 0, 2, 0, 0, 0, 0 ; 148 DRAGONAIR
	ev_yield 0, 3, 0, 0, 0, 0 ; 149 DRAGONITE
	ev_yield 0, 0, 0, 0, 3, 0 ; 150 MEWTWO
	ev_yield 3, 0, 0, 0, 0, 0 ; 151 MEW
	ev_yield 0, 0, 0, 0, 0, 1 ; 152 CHIKORITA
	ev_yield 0, 0, 1, 0, 0, 1 ; 153 BAYLEEF
	ev_yield 0, 0, 1, 0, 0, 2 ; 154 MEGANIUM
	ev_yield 0, 0, 0, 1, 0, 0 ; 155 CYNDAQUIL
	ev_yield 0, 0, 0, 1, 1, 0 ; 156 QUILAVA
	ev_yield 0, 0, 0, 0, 3, 0 ; 157 TYPHLOSION
	ev_yield 0, 1, 0, 0, 0, 0 ; 158 TOTODILE
	ev_yield 0, 1, 1, 0, 0, 0 ; 159 CROCONAW
	ev_yield 0, 2, 1, 0, 0, 0 ; 160 FERALIGATR
	ev_yield 0, 1, 0, 0, 0, 0 ; 161 SENTRET
	ev_yield 0, 0, 0, 2, 0, 0 ; 162 FURRET
	ev_yield 1, 0, 0, 0, 0, 0 ; 163 HOOTHOOT
	ev_yield 2, 0, 0, 0, 0, 0 ; 164 NOCTOWL
	ev_yield 0, 0, 0, 0, 0, 1 ; 165 LEDYBA
	ev_yield 0, 0, 0, 0, 0, 2 ; 166 LEDIAN
	ev_yield 0, 1, 0, 0, 0, 0 ; 167 SPINARAK
	ev_yield 0, 2, 0, 0, 0, 0 ; 168 ARIADOS
	ev_yield 0, 0, 0, 3, 0, 0 ; 169 CROBAT
	ev_yield 1, 0, 0, 0, 0, 0 ; 170 CHINCHOU
	ev_yield 2, 0, 0, 0, 0, 0 ; 171 LANTURN
	ev_yield 0, 0, 0, 0, 1, 0 ; 172 NATU
	ev_yield 0, 0, 0, 1, 1, 0 ; 173 XATU
	ev_yield 0, 0, 0, 0, 1, 0 ; 174 MAREEP
	ev_yield 0, 0, 0, 0, 2, 0 ; 175 FLAAFFY
	ev_yield 0, 0, 0, 0, 3, 0 ; 176 AMPHAROS
	ev_yield 0, 0, 0, 0, 3, 0 ; 177 BELLOSSOM
	ev_yield 2, 0, 0, 0, 0, 0 ; 178 MARILL
	ev_yield 3, 0, 0, 0, 0, 0 ; 179 AZUMARILL
	ev_yield 0, 0, 2, 0, 0, 0 ; 180 SUDOWOODO
	ev_yield 0, 0, 0, 0, 0, 3 ; 181 POLITOED
	ev_yield 0, 0, 0, 0, 0, 1 ; 182 HOPPIP
	ev_yield 0, 0, 0, 2, 0, 0 ; 183 SKIPLOOM
	ev_yield 0, 0, 0, 3, 0, 0 ; 184 JUMPLUFF
	ev_yield 0, 0, 0, 1, 0, 0 ; 185 AIPOM
	ev_yield 0, 0, 0, 0, 1, 0 ; 186 SUNKERN
	ev_yield 0, 0, 0, 0, 2, 0 ; 187 SUNFLORA
	ev_yield 0, 0, 0, 1, 0, 0 ; 188 YANMA
	ev_yield 0, 2, 0, 0, 0, 0 ; 189 YANMEGA
	ev_yield 1, 0, 0, 0, 0, 0 ; 190 WOOPER
	ev_yield 2, 0, 0, 0, 0, 0 ; 191 QUAGSIRE
	ev_yield 0, 0, 0, 0, 2, 0 ; 192 ESPEON
	ev_yield 0, 0, 0, 0, 0, 2 ; 193 UMBREON
	ev_yield 0, 0, 0, 1, 0, 0 ; 194 MURKROW
	ev_yield 0, 2, 0, 0, 0, 0 ; 195 HONCHKROW
	ev_yield 0, 0, 0, 0, 0, 3 ; 196 SLOWKING
	ev_yield 0, 0, 0, 0, 0, 1 ; 197 MISDREAVUS
	ev_yield 0, 0, 0, 0, 1, 1 ; 198 MISMAGIUS
	ev_yield 0, 1, 0, 0, 1, 0 ; 199 UNOWN
	ev_yield 2, 0, 0, 0, 0, 0 ; 200 WOBBUFFET
	ev_yield 0, 0, 0, 0, 2, 0 ; 201 GIRAFARIG
	ev_yield 0, 0, 1, 0, 0, 0 ; 202 PINECO
	ev_yield 0, 0, 2, 0, 0, 0 ; 203 FORRETRESS
	ev_yield 1, 0, 0, 0, 0, 0 ; 204 DUNSPARCE
	ev_yield 0, 0, 1, 0, 0, 0 ; 205 GLIGAR
	ev_yield 0, 0, 2, 0, 0, 0 ; 206 GLISCOR
	ev_yield 0, 0, 2, 0, 0, 0 ; 207 STEELIX
	ev_yield 0, 1, 0, 0, 0, 0 ; 208 SNUBBULL
	ev_yield 0, 2, 0, 0, 0, 0 ; 209 GRANBULL
	ev_yield 0, 1, 0, 0, 0, 0 ; 210 QWILFISH
	ev_yield 0, 2, 0, 0, 0, 0 ; 211 SCIZOR
	ev_yield 0, 0, 1, 0, 0, 1 ; 212 SHUCKLE
	ev_yield 0, 2, 0, 0, 0, 0 ; 213 HERACROSS
	ev_yield 0, 0, 0, 1, 0, 0 ; 214 SNEASEL
	ev_yield 0, 1, 0, 1, 0, 0 ; 215 WEAVILE
	ev_yield 0, 1, 0, 0, 0, 0 ; 216 TEDDIURSA
	ev_yield 0, 2, 0, 0, 0, 0 ; 217 URSARING
	ev_yield 0, 0, 0, 0, 1, 0 ; 218 SLUGMA
	ev_yield 0, 0, 1, 0, 1, 0 ; 219 MAGCARGO
	ev_yield 0, 1, 0, 0, 0, 0 ; 220 SWINUB
	ev_yield 1, 1, 0, 0, 0, 0 ; 221 PILOSWINE
	ev_yield 0, 3, 0, 0, 0, 0 ; 222 MAMOSWINE
	ev_yield 0, 0, 1, 0, 0, 1 ; 223 CORSOLA
	ev_yield 0, 0, 0, 0, 1, 0 ; 224 REMORAID
	ev_yield 0, 1, 0, 0, 1, 0 ; 225 OCTILLERY
	ev_yield 0, 0, 0, 1, 0, 0 ; 226 DELIBIRD
	ev_yield 0, 0, 0, 0, 0, 2 ; 227 MANTINE
	ev_yield 0, 0, 2, 0, 0, 0 ; 228 SKARMORY
	ev_yield 0, 0, 0, 0, 1, 0 ; 229 HOUNDOUR
	ev_yield 0, 0, 0, 0, 2, 0 ; 230 HOUNDOOM
	ev_yield 0, 1, 0, 0, 1, 1 ; 231 KINGDRA
	ev_yield 1, 0, 0, 0, 0, 0 ; 232 PHANPY
	ev_yield 0, 1, 1, 0, 0, 0 ; 233 DONPHAN
	ev_yield 0, 1, 0, 0, 0, 0 ; 234 STANTLER
	ev_yield 0, 0, 0, 1, 0, 0 ; 235 SMEARGLE
	ev_yield 0, 0, 0, 0, 0, 2 ; 236 HITMONTOP
	ev_yield 0, 0, 0, 0, 3, 0 ; 237 MAGNEZONE
	ev_yield 0, 0, 2, 0, 0, 0 ; 238 TANGROWTH
	ev_yield 0, 0, 2, 0, 0, 0 ; 239 LEAFEON
	ev_yield 0, 0, 0, 0, 2, 0 ; 240 GLACEON
	ev_yield 0, 0, 2, 0, 0, 0 ; 241 MILTANK
	ev_yield 3, 0, 0, 0, 0, 0 ; 242 BLISSEY
	ev_yield 0, 0, 0, 2, 1, 0 ; 243 RAIKOU
	ev_yield 1, 2, 0, 0, 0, 0 ; 244 ENTEI
	ev_yield 0, 0, 1, 0, 0, 2 ; 245 SUICUNE
	ev_yield 0, 1, 0, 0, 0, 0 ; 246 LARVITAR
	ev_yield 0, 2, 0, 0, 0, 0 ; 247 PUPITAR
	ev_yield 0, 3, 0, 0, 0, 0 ; 248 TYRANITAR
	ev_yield 0, 0, 0, 0, 0, 3 ; 249 LUGIA
	ev_yield 0, 0, 0, 0, 0, 3 ; 250 HO_OH
	ev_yield 3, 0, 0, 0, 0, 0 ; 251 CELEBI
	ev_yield 1, 1, 1, 1, 1, 1 ; 252 MISSINGNO
	assert_table_length NUM_POKEMON

Pokedex_PrintBaseEVs:
	call GetSpeciesEVYields

	ld de, .EVyield_text
	hlcoord 2, 9
	call PlaceString

	; Row 10: HP (0) & SPEED (3)
	ld de, .EV_HP_text
	hlcoord 2, 10
	call PlaceString
	ld a, [wStringBuffer1 + 0]
	add "0"
	hlcoord 9, 10
	ld [hl], a

	ld de, .EV_SPEED_text
	hlcoord 11, 10
	call PlaceString
	ld a, [wStringBuffer1 + 3]
	add "0"
	hlcoord 18, 10
	ld [hl], a

	; Row 11: ATK (1) & DEF (2)
	ld de, BS_ATK_text
	hlcoord 2, 11
	call PlaceString
	ld a, [wStringBuffer1 + 1]
	add "0"
	hlcoord 9, 11
	ld [hl], a

	ld de, BS_DEF_text
	hlcoord 11, 11
	call PlaceString
	ld a, [wStringBuffer1 + 2]
	add "0"
	hlcoord 18, 11
	ld [hl], a

	; Row 12: SP.ATK (4) & SP.DEF (5)
	ld de, .EV_SPATK_text
	hlcoord 2, 12
	call PlaceString
	ld a, [wStringBuffer1 + 4]
	add "0"
	hlcoord 9, 12
	ld [hl], a

	ld de, .EV_SPDEF_text
	hlcoord 11, 12
	call PlaceString
	ld a, [wStringBuffer1 + 5]
	add "0"
	hlcoord 18, 12
	ld [hl], a
	ret

.EVyield_text:
	db "EV Yield:@"
.EV_HP_text:
	db "HP@"
.EV_SPEED_text:
	db "SPEED@"
.EV_SPATK_text:
	db "SP.ATK@"
.EV_SPDEF_text:
	db "SP.DEF@"



Pokedex_HeightWeight:
	push hl
	push bc
	push de

	; --- 1. Place Height & Weight Labels (2 rows apart) ---
	hlcoord 2, 13
	ld de, .String_Height_blank
	call PlaceString

	hlcoord 2, 15
	ld de, .String_Weight_blank
	call PlaceString

	; --- 2. Get Pokémon's dex entry ptr in b:de ---
	ld a, [wTempSpecies]
	ld b, a
	call GetDexEntryPointer
	ld h, d
	ld l, e
; skip species nickname
.loop1
	ld a, b ; bank
	call GetFarByte
	inc hl
	cp "@"
	jr nz, .loop1
; hl should now be at height
	push hl ; keep the ptr, for weight
	ld a, b ; bank
	push af ; keep bank

	; --- 3. Print Height (Adaptive: always 1 space after "HEIGHT:") ---
	call GetFarWord
	ld a, h
	ld [wPoisonStepCount], a ; height ptr, 2 bytes
	ld a, l
	ld [wPoisonStepCount + 1], a ; height ptr, 2 bytes
	ld de, wPoisonStepCount

	hlcoord 10, 13
	lb bc, PRINTNUM_LEFTALIGN | 2, (2 << 4) | 4
	call PrintNum
	; PrintNum with LEFTALIGN leaves hl right after the 2nd inch digit!
	ld [hl], "″"
	; Replace the decimal point (3 tiles back from hl: -3 = '.', -2 = tens_in, -1 = ones_in)
	dec hl
	dec hl
	dec hl
	ld [hl], "′"

	; --- 4. Get & Print Weight (Adaptive: always 1 space after "WEIGHT:") ---
	pop af ; bank
	pop hl ; ptr
	inc hl
	inc hl
	call GetFarWord
	ld a, h
	ld [wPoisonStepCount], a ; weight ptr, 2 bytes
	ld a, l
	ld [wPoisonStepCount + 1], a ; weight ptr, 2 bytes
	ld de, wPoisonStepCount

	hlcoord 10, 15
	lb bc, PRINTNUM_LEFTALIGN | 2, (4 << 4) | 5
	call PrintNum
	; PrintNum leaves hl right where the decimal point would go, so PlaceString writes "lbs" right after the last digit!
	ld de, .String_pounds
	call PlaceString

	pop de
	pop bc
	pop hl
	ret

.String_Height_blank:
	db "HEIGHT: @"
.String_Weight_blank:
	db "WEIGHT: @"
.String_pounds:
	db "LBS@"

BS_HP_text:
	db " HP@"
BS_SPEED_text:
	db "SPE@"
BS_ATK_text:
	db "ATK@"
BS_DEF_text:
	db "DEF@"
BS_SPCL_text:
	db "SPA@"
BS_SPCLDEF_text:
	db "SPD@"

