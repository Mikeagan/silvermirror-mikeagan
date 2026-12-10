;;;;;;;;;;;;;;;;;;;;;;; FISHING RODS (BY MAP) ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

Dex_Check_OldRod:
	ld a, DEXENTRY_AREA_OLD_ROD
	jr Dex_Check_Rod_Common

Dex_Check_GoodRod:
	ld a, DEXENTRY_AREA_GOOD_ROD
	jr Dex_Check_Rod_Common

Dex_Check_SuperRod:
	ld a, DEXENTRY_AREA_SUPER_ROD
	; fallthrough

Dex_Check_Rod_Common:
	ld b, a
	ld a, [wPokedexEntryType]
	push af
	ld a, b
	ld [wPokedexEntryType], a
	xor a
	ld [wPokedexStatus], a
	call AnyRemaining_Fishing
	ld b, a
	xor a
	ld [wPokedexStatus], a
	pop af
	ld [wPokedexEntryType], a
	ld a, b
	ret

Pokedex_DetailedArea_rods:
	ld a, [wPokedexStatus] ; FishMonMaps entry index
	and a
	jr nz, .start

	ld a, [wPokedexEntryType]
	call Dex_Check_Rod_Common
	and a
	jp nz, Pokedex_Skip_Empty_Area_Category

.start
	xor a
	ld [wPokedexEvoStage2], a ; lines printed (0, 2, 4 -> max 6)
	ld [wPokedexEvoStage3], a

	; Print category title: OLD ROD / GOOD ROD / SUPER ROD
	ld a, [wPokedexEntryType]
	cp DEXENTRY_AREA_GOOD_ROD
	jr z, .good_title
	cp DEXENTRY_AREA_SUPER_ROD
	jr z, .super_title
	ld de, .old_text
	jr .print_title
.good_title
	ld de, .good_text
	jr .print_title
.super_title
	ld de, .super_text
.print_title
	ld hl, .rod_text
	call Print_Category_text

.map_loop
	ld hl, FishMonMaps
	ld bc, 3 ; map_id (2 bytes) + FISHGROUP_* (1 byte)
	ld a, [wPokedexStatus]
	call AddNTimes

	; Check for -1 end of FishMonMaps
	ld a, BANK(FishMonMaps)
	call GetFarByte
	cp -1
	jr z, .donedone

	push hl ; pointer to map group/num in FishMonMaps
	inc hl
	inc hl
	ld a, BANK(FishMonMaps)
	call GetFarByte ; FISHGROUP_* (1-based)
	call Check_FishGroup_For_Current_Rod ; returns e = day%, d = nite%
	pop hl ; pointer to map group/num in FishMonMaps

	ld a, e
	or d
	jr nz, .print_map

	call inc_fishing_map_index
	jr .map_loop

.print_map
	; hl points to map_id in FishMonMaps, e = day%, d = nite%
	call Print_Fishing_Map
	call inc_fishing_map_index

	ld a, [wPokedexEvoStage2]
	inc a
	inc a
	ld [wPokedexEvoStage2], a
	cp 6 ; 3 maps per page (6 rows)
	jr z, .thispagedone
	jp .map_loop

.thispagedone
	call AnyRemaining_Fishing
	and a
	jr nz, .donedone
	call DexEntry_IncPageNum
	xor a
	ret

.donedone
	xor a
	ld [wPokedexStatus], a
	ld [wPokedexEntryPageNum], a
	ld a, [wPokedexEntryType]
	inc a
	call DexEntry_NextCategory
	xor a
	ret

.old_text:
	db "OLD       @"
.good_text:
	db "GOOD      @"
.super_text:
	db "SUPER     @"
.rod_text:
	db " ROD     @"
	
Print_Fishing_Map:
	; Input: HL = ptr to map_id in FishMonMaps, E = Day %, D = Nite %
	push de ; preserve Day % (E) and Nite % (D)
	ld a, BANK(FishMonMaps)
	call GetFarWord ; HL = map_id (H = map num, L = map group)
	ld d, h
	ld e, l
	farcall GetMapGroupNum_Name ; returns landmark name ptr in DE

	; Calculate screen row: row = 9 + [wPokedexEvoStage2]
	ld a, [wPokedexEvoStage2]
	hlcoord 2, 9
	ld bc, SCREEN_WIDTH
	call AddNTimes
	push hl ; save map name screen coord
	ld a, BANK(MapGroupNum_Names)
	call PlaceFarString

	; Move down 1 row for Day % and Nite %
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop de ; restore Day % (E) and Nite % (D)
	push de ; save Day % (E) and Nite % (D)
	push hl ; save row start coord

	; Print Day icon + Day % at col 3
	inc hl ; col 3
	ld [hl], $6b ; Day sun icon
	inc hl ; col 4 (1-space padding before 3-char right-aligned PrintNum)
	ld a, e ; Day %
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	lb bc, 1, 3
	call PrintNum
	ld [hl], "<%>"

	; Print Night icon + Nite % at col 11
	pop hl ; row start coord (col 2)
	ld bc, 9
	add hl, bc ; col 11
	ld [hl], $6c ; Night moon icon
	inc hl ; col 12 (1-space padding before 3-char right-aligned PrintNum)
	pop de ; D = Nite %
	ld a, d
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	lb bc, 1, 3
	call PrintNum
	ld [hl], "<%>"
	ret


inc_fishing_map_index:
	ld a, [wPokedexStatus]
	inc a
	ld [wPokedexStatus], a
	ret

AnyRemaining_Fishing:
	; Checks FishMonMaps starting from [wPokedexStatus]
	; Returns 0 in 'a' if a match is found, else 1 in 'a'
	ld a, [wPokedexStatus]
	push af
.map_loop
	ld hl, FishMonMaps
	ld bc, 3
	ld a, [wPokedexStatus]
	call AddNTimes

	ld a, BANK(FishMonMaps)
	call GetFarByte
	cp -1
	jr z, .notfound

	inc hl
	inc hl
	ld a, BANK(FishMonMaps)
	call GetFarByte ; FISHGROUP_* (1-based)
	call Check_FishGroup_For_Current_Rod ; returns e = day%, d = nite%
	ld a, e
	or d
	jr nz, .found

	call inc_fishing_map_index
	jr .map_loop

.found
	pop af
	ld [wPokedexStatus], a
	xor a
	ret

.notfound
	pop af
	ld [wPokedexStatus], a
	ld a, 1
	ret

Check_FishGroup_For_Current_Rod:
	; Input: A = FISHGROUP_* (1-based)
	; Output: E = Day %, D = Nite % (0 if not found)
	dec a ; convert 1-based FISHGROUP_* to 0-based index
	ldh [hMultiplicand + 2], a
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, FISHGROUP_DATA_LENGTH
	ldh [hMultiplier], a
	call Multiply
	ldh a, [hProduct + 2]
	ld b, a
	ldh a, [hProduct + 3]
	ld c, a
	ld hl, FishGroups
	add hl, bc
	inc hl ; skip bite rate byte -> points to Old Rod pointer

	ld a, [wPokedexEntryType]
	cp DEXENTRY_AREA_GOOD_ROD
	jr z, .good_rod
	cp DEXENTRY_AREA_SUPER_ROD
	jr z, .super_rod
	jr .read_rod_ptr

.good_rod
	inc hl
	inc hl
	jr .read_rod_ptr

.super_rod
	inc hl
	inc hl
	inc hl
	inc hl ; points to Super Rod pointer
	ld a, [wChallengeMode]
	bit GAME_CHALLENGE_MODE_F, a
	jr z, .read_rod_ptr
	inc hl
	inc hl ; points to Super Rod 2 pointer (Gen 2 / Challenge Mode)

.read_rod_ptr
	ld a, BANK(FishGroups)
	call GetFarWord ; HL = pointer to rod encounter table

	xor a
	ld [wPokedexEvoStage3], a ; Day cumulative raw rate (out of 255)
	ld d, 0 ; Nite cumulative raw rate (out of 255)
	ld b, 0 ; previous threshold byte

.slot_loop
	push de ; preserve Nite raw rate in D
	ld a, BANK(FishGroups)
	call GetFarByte ; threshold out of 255
	ld c, a
	sub b ; slot probability = current threshold - previous threshold
	ld b, c ; update previous threshold
	ld c, a ; C = this slot's raw probability

	inc hl ; point to species byte
	ld a, BANK(FishGroups)
	call GetFarByte
	ld d, a ; day species
	ld e, a ; nite species
	and a
	call z, Dex_FishTimeGroupsGet ; if 0, loads day species in D, nite species in E

	ld a, [wCurSpecies]
	cp d
	jr nz, .check_nite
	ld a, [wPokedexEvoStage3]
	add c
	ld [wPokedexEvoStage3], a

.check_nite
	ld a, [wCurSpecies]
	cp e
	pop de ; restore Nite raw rate in D
	jr nz, .next_slot
	ld a, d
	add c
	ld d, a

.next_slot
	ld a, b
	cp 255
	jr z, .done_slots
	inc hl ; skip species byte -> level byte
	inc hl ; skip level byte -> next threshold byte
	jr .slot_loop

.done_slots
	; Convert raw rates (out of 255) to percentages (0..100)
	ld a, d ; Nite raw rate
	and a
	jr z, .nite_zero
	call Adjust_percent_fish
.nite_zero
	ld d, a ; D = Nite %

	ld a, [wPokedexEvoStage3] ; Day raw rate
	and a
	jr z, .day_zero
	call Adjust_percent_fish
.day_zero
	ld e, a ; E = Day %
	ret

Dex_FishTimeGroupsGet:
	push hl
	push bc
	push af
	inc hl ; point to TimeFishGroups index
	ld a, BANK(FishGroups)
	call GetFarByte
	ld hl, TimeFishGroups
	ld b, 0
	ld c, a
	add hl, bc
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, BANK(TimeFishGroups)
	call GetFarByte
	ld d, a ; Day species
	inc hl
	inc hl
	ld a, BANK(TimeFishGroups)
	call GetFarByte
	ld e, a ; Nite species
	pop af
	pop bc
	pop hl
	ret

Adjust_percent_fish:
	push hl
	push bc
	push de
	ldh [hMultiplicand + 2], a
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, 100
	ldh [hMultiplier], a
	call Multiply
	ld b, 4
	ld a, 255
	ldh [hDivisor], a
	call Divide
	pop de
	pop bc
	pop hl
	ldh a, [hRemainder]
	cp 128
	ldh a, [hQuotient + 3]
	ret c
	inc a
	ret


FishMonMaps::
; Johto & Kanto maps with fishing encounters (derived from data/maps/maps.asm)
	; Johto
	treemon_map NEW_BARK_TOWN,              FISHGROUP_CHINCHOU_NO_SWARM
	treemon_map ROUTE_29,                   FISHGROUP_SHORE
	treemon_map CHERRYGROVE_CITY,           FISHGROUP_SHORE
	treemon_map ROUTE_30,                   FISHGROUP_POND
	treemon_map ROUTE_31,                   FISHGROUP_POND
	treemon_map VIOLET_CITY,                FISHGROUP_POND
	treemon_map ROUTE_32,                   FISHGROUP_QWILFISH
	treemon_map RUINS_OF_ALPH_OUTSIDE,      FISHGROUP_POND
	treemon_map UNION_CAVE_1F,              FISHGROUP_LAKE
	treemon_map UNION_CAVE_B1F,             FISHGROUP_LAKE
	treemon_map UNION_CAVE_B2F,             FISHGROUP_CHINCHOU_NO_SWARM
	treemon_map ROUTE_33,                   FISHGROUP_POND
	treemon_map AZALEA_TOWN,                FISHGROUP_POND
	treemon_map SLOWPOKE_WELL_B1F,          FISHGROUP_LAKE
	treemon_map SLOWPOKE_WELL_B2F,          FISHGROUP_LAKE
	treemon_map ILEX_FOREST,                FISHGROUP_POND
	treemon_map ROUTE_34,                   FISHGROUP_LAKE
	treemon_map GOLDENROD_CITY,             FISHGROUP_POND
	treemon_map ROUTE_35,                   FISHGROUP_POND
	treemon_map NATIONAL_PARK,              FISHGROUP_POND
	treemon_map ROUTE_36,                   FISHGROUP_LAKE
	treemon_map ROUTE_37,                   FISHGROUP_POND
	treemon_map ECRUTEAK_CITY,              FISHGROUP_POND
	treemon_map ROUTE_38,                   FISHGROUP_POND
	treemon_map ROUTE_39,                   FISHGROUP_POND
	treemon_map OLIVINE_CITY,               FISHGROUP_CHINCHOU
	treemon_map OLIVINE_PORT,               FISHGROUP_OCEAN
	treemon_map ROUTE_40,                   FISHGROUP_SHORE
	treemon_map BATTLE_TOWER_OUTSIDE,       FISHGROUP_POND
	treemon_map ROUTE_41,                   FISHGROUP_OCEAN
	treemon_map WHIRL_ISLAND_CAVES,         FISHGROUP_WHIRL_ISLANDS
	treemon_map WHIRL_ISLAND_B1F_B2F,       FISHGROUP_WHIRL_ISLANDS
	treemon_map WHIRL_ISLAND_LUGIA_CHAMBER, FISHGROUP_WHIRL_ISLANDS
	treemon_map CIANWOOD_CITY,              FISHGROUP_SHORE
	treemon_map ROUTE_42,                   FISHGROUP_LAKE
	treemon_map MOUNT_MORTAR_1F_OUTSIDE,    FISHGROUP_LAKE
	treemon_map MOUNT_MORTAR_1F_INSIDE,     FISHGROUP_LAKE
	treemon_map MOUNT_MORTAR_2F_INSIDE,     FISHGROUP_LAKE
	treemon_map MOUNT_MORTAR_B1F,           FISHGROUP_LAKE
	treemon_map MAHOGANY_TOWN,              FISHGROUP_POND
	treemon_map ROUTE_43,                   FISHGROUP_POND
	treemon_map LAKE_OF_RAGE,               FISHGROUP_GYARADOS
	treemon_map ROUTE_44,                   FISHGROUP_REMORAID
	treemon_map ICE_PATH_1F,                FISHGROUP_LAKE
	treemon_map ICE_PATH_B1F,               FISHGROUP_LAKE
	treemon_map ICE_PATH_B2F_B3F,           FISHGROUP_LAKE
	treemon_map BLACKTHORN_CITY,            FISHGROUP_GYARADOS
	treemon_map DRAGONS_DEN_1F,             FISHGROUP_DRATINI
	treemon_map DRAGONS_DEN_B1F,            FISHGROUP_DRATINI
	treemon_map DRAGON_SHRINE,              FISHGROUP_DRATINI
	treemon_map ROUTE_45,                   FISHGROUP_DRATINI_NO_SWARM
	treemon_map DARK_CAVE_VIOLET_ENTRANCE,  FISHGROUP_LAKE
	treemon_map DARK_CAVE_BLACKTHORN_ENTRANCE, FISHGROUP_LAKE
	treemon_map ROUTE_46,                   FISHGROUP_LAKE
	treemon_map ROUTE_27_WEST,              FISHGROUP_CHINCHOU_NO_SWARM
	treemon_map TOHJO_FALLS,                FISHGROUP_LAKE
	treemon_map TOHJO_FALLS_OUTSIDE,        FISHGROUP_GYARADOS
	treemon_map ROUTE_26,                   FISHGROUP_SHORE
	treemon_map ROUTE_27_EAST,              FISHGROUP_SHORE
	treemon_map ROUTE_28,                   FISHGROUP_GYARADOS
	treemon_map SILVER_CAVE_OUTSIDE,        FISHGROUP_GYARADOS
	treemon_map SILVER_CAVE_ROOM_1,         FISHGROUP_LAKE
	treemon_map SILVER_CAVE_ROOM_2,         FISHGROUP_LAKE
	treemon_map SILVER_CAVE_ROOM_3,         FISHGROUP_LAKE
	treemon_map SILVER_CAVE_ITEM_ROOMS,     FISHGROUP_LAKE
	; Kanto
	treemon_map PALLET_TOWN,                FISHGROUP_SHORE
	treemon_map VIRIDIAN_CITY,              FISHGROUP_POND
	treemon_map ROUTE_22,                   FISHGROUP_POND
	treemon_map CERULEAN_CITY,              FISHGROUP_LAKE
	treemon_map ROUTE_4,                    FISHGROUP_LAKE
	treemon_map ROUTE_24,                   FISHGROUP_LAKE
	treemon_map ROUTE_25,                   FISHGROUP_LAKE
	treemon_map BILLS_BACK_YARD,            FISHGROUP_LAKE
	treemon_map CERULEAN_CAVE_1F,           FISHGROUP_GYARADOS
	treemon_map CERULEAN_CAVE_B1F,          FISHGROUP_GYARADOS
	treemon_map ROUTE_10,                   FISHGROUP_CHINCHOU_LAKE
	treemon_map ROUTE_10_NORTH,             FISHGROUP_CHINCHOU_LAKE
	treemon_map VERMILION_CITY,             FISHGROUP_SHELLDER
	treemon_map VERMILION_PORT,             FISHGROUP_OCEAN
	treemon_map ROUTE_6,                    FISHGROUP_POND
	treemon_map ROUTE_11,                   FISHGROUP_SHORE
	treemon_map ROUTE_12,                   FISHGROUP_QWILFISH
	treemon_map ROUTE_13,                   FISHGROUP_QWILFISH
	treemon_map ROUTE_14,                   FISHGROUP_SHORE
	treemon_map ROUTE_15,                   FISHGROUP_SHORE
	treemon_map CELADON_CITY,               FISHGROUP_POND
	treemon_map ROUTE_16,                   FISHGROUP_SHORE
	treemon_map FUCHSIA_CITY,               FISHGROUP_GYARADOS
	treemon_map SAFARI_ZONE_AREA_1,         FISHGROUP_DRATINI_NO_SWARM
	treemon_map SAFARI_ZONE_AREA_2,         FISHGROUP_DRATINI_NO_SWARM
	treemon_map SAFARI_ZONE_AREA_3,         FISHGROUP_DRATINI_NO_SWARM
	treemon_map SAFARI_ZONE_AREA_4,         FISHGROUP_DRATINI_NO_SWARM
	treemon_map ROUTE_17,                   FISHGROUP_SHORE
	treemon_map ROUTE_18,                   FISHGROUP_SHORE
	treemon_map ROUTE_19,                   FISHGROUP_STARYU
	treemon_map ROUTE_20,                   FISHGROUP_HORSEA
	treemon_map ROUTE_21,                   FISHGROUP_OCEAN
	treemon_map CINNABAR_ISLAND,            FISHGROUP_SHORE
	treemon_map SEAFOAM_ISLANDS,            FISHGROUP_OCEAN
	treemon_map SEAFOAM_ISLANDS_B1F,        FISHGROUP_OCEAN
	treemon_map SEAFOAM_ISLANDS_B2F,        FISHGROUP_OCEAN
	treemon_map SEAFOAM_ISLANDS_B3F,        FISHGROUP_OCEAN
	treemon_map SEAFOAM_ISLANDS_B4F,        FISHGROUP_OCEAN
	treemon_map ROUTE_23,                   FISHGROUP_DRATINI_NO_SWARM
	treemon_map ROUTE_23_NORTH,             FISHGROUP_DRATINI_NO_SWARM
	treemon_map MOUNT_MOON_SQUARE,          FISHGROUP_LAKE
	db -1