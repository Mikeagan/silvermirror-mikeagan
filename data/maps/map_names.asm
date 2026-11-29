MapGroupNum_Names::
	table_width 2, MapGroupNum_Names
	dw Pallet_Map_Names
	dw Viridian_Map_Names
	dw Pewter_Map_Names
	dw Cerulean_Map_Names
	dw Vermilion_Map_Names
	dw SS_Anne_Map_Names
	dw Lavender_Map_Names
	dw Celadon_Map_Names
	dw Fuchsia_Map_Names
	dw Safari_Zone_Map_Names
	dw Saffron_Map_Names
	dw Cinnabar_Map_Names
	dw Indigo_Map_Names
	dw New_Bark_Map_Names
	dw Cherrygrove_Map_Names
	dw Violet_Map_Names
	dw Azalea_Map_Names
	dw Goldenrod_Map_Names
	dw Ecruteak_Map_Names
	dw Olivine_Map_Names
	dw Cianwood_Map_Names
	dw Mahogany_Map_Names
	dw Lake_of_Rage_Map_Names
	dw Blackthorn_Map_Names
	dw Silver_Map_Names
	dw Dungeons_Map_Names
	dw Cable_Club_Map_Names
	dw Safari_Zone_Gate_Map_Names
	assert_table_length NUM_MAP_GROUPS

GetMapGroupNum_Name::
	dec d ; map num
	dec e ; map group
	push de
	ld d, 0
	ld hl, MapGroupNum_Names
	add hl, de
	add hl, de
	ld a, [hli]
	ld e, a
	ld a, [hl]
	ld d, a
	ld h, d
	ld l, e
	pop de
	ld e, d
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld e, a
	ld a, [hl]
	ld d, a
	; return string ptr in de
	ret

Pallet_Map_Names:
	table_width 2, Pallet_Map_Names
	dw .Map1  ; PALLET_TOWN
	dw .Map2  ; PLAYERS_HOUSE_1F
	dw .Map3  ; PLAYERS_HOUSE_2F
	dw .Map4  ; OAKS_LAB
	dw .Map5  ; BLUES_HOUSE
	dw .Map6  ; BLUES_HOUSE_2F
	dw .Map7  ; ROUTE_1
	assert_table_length NUM_PALLET_MAPS
.Map1: db "PALLET TOWN@"
.Map2: db "PLAYER'S HOUSE 1F@"
.Map3: db "PLAYER'S HOUSE 2F@"
.Map4: db "OAK'S LAB@"
.Map5: db "BLUE'S HOUSE@"
.Map6: db "BLUE'S HOUSE 2F@"
.Map7: db "ROUTE 1@"

Viridian_Map_Names:
	table_width 2, Viridian_Map_Names
	dw .Map1  ; VIRIDIAN_CITY
	dw .Map2  ; VIRIDIAN_POKECENTER_1F
	dw .Map3  ; VIRIDIAN_MART
	dw .Map4  ; VIRIDIAN_GYM
	dw .Map5  ; EARLS_POKEMON_ACADEMY
	dw .Map6  ; VIRIDIAN_NICKNAME_SPEECH_HOUSE
	dw .Map7  ; ROUTE_2_SOUTH
	dw .Map8  ; ROUTE_2_GATE
	dw .Map9  ; ROUTE_22
	assert_table_length NUM_VIRIDIAN_MAPS
.Map1: db "VIRIDIAN CITY@"
.Map2: db "VIRIDIAN <PKMN> CEN.@"
.Map3: db "VIRIDIAN <POKE>MART@"
.Map4: db "VIRIDIAN GYM@"
.Map5: db "EARL'S ACADEMY@"
.Map6: db "VIRIDIAN HOUSE 2@"
.Map7: db "ROUTE 2 SOUTH@"
.Map8: db "ROUTE 2 GATE@"
.Map9: db "ROUTE 22@"

Pewter_Map_Names:
	table_width 2, Pewter_Map_Names
	dw .Map1  ; PEWTER_CITY
	dw .Map2  ; PEWTER_POKECENTER_1F
	dw .Map3  ; PEWTER_MART
	dw .Map4  ; PEWTER_GYM
	dw .Map5  ; PEWTER_MUSEUM_1F
	dw .Map6  ; PEWTER_MUSEUM_2F
	dw .Map7  ; PEWTER_SNOOZE_SPEECH_HOUSE
	dw .Map8  ; PEWTER_NIDORAN_SPEECH_HOUSE
	dw .Map9  ; ROUTE_2
	dw .Map10 ; ROUTE_2_NUGGET_HOUSE
	dw .Map11 ; VIRIDIAN_FOREST
	dw .Map12 ; VIRIDIAN_FOREST_GATE_N
	dw .Map13 ; VIRIDIAN_FOREST_GATE_S
	dw .Map14 ; ROUTE_3
	dw .Map15 ; MOUNT_MOON_POKECENTER_1F
	assert_table_length NUM_PEWTER_MAPS
.Map1:  db "PEWTER CITY@"
.Map2:  db "PEWTER <PKMN> CENTER@"
.Map3:  db "PEWTER <POKE>MART@"
.Map4:  db "PEWTER GYM@"
.Map5:  db "PEWTER MUSEUM 1F@"
.Map6:  db "PEWTER MUSEUM 2F@"
.Map7:  db "PEWTER HOUSE 2@"
.Map8:  db "PEWTER HOUSE 1@"
.Map9:  db "ROUTE 2@"
.Map10: db "RT 2 NUGGET HOUSE@"
.Map11: db "VIRIDIAN FOREST@"
.Map12: db "FOREST GATE N@"
.Map13: db "FOREST GATE S@"
.Map14: db "ROUTE 3@"
.Map15: db "MT.MOON <PKMN> CEN.@"

Cerulean_Map_Names:
	table_width 2, Cerulean_Map_Names
	dw .Map1  ; CERULEAN_CITY
	dw .Map2  ; CERULEAN_POKECENTER_1F
	dw .Map3  ; CERULEAN_MART
	dw .Map4  ; CERULEAN_GYM
	dw .Map5  ; CERULEAN_TRASHED_HOUSE
	dw .Map6  ; CERULEAN_GYM_BADGE_SPEECH_HOUSE
	dw .Map7  ; CERULEAN_TRADE_SPEECH_HOUSE
	dw .Map8  ; BIKE_SHOP
	dw .Map9  ; DAY_CARE
	dw .Map10 ; ROUTE_4
	dw .Map11 ; ROUTE_24
	dw .Map12 ; ROUTE_25
	dw .Map13 ; BILLS_HOUSE
	dw .Map14 ; ROUTE_9
	dw .Map15 ; ROUTE_10
	dw .Map16 ; ROUTE_10_POKECENTER_1F
	dw .Map17 ; ROUTE_10_NORTH
	dw .Map18 ; BILLS_BACK_YARD
	assert_table_length NUM_CERULEAN_MAPS
.Map1:  db "CERULEAN CITY@"
.Map2:  db "CERULEAN <PKMN> CEN.@"
.Map3:  db "CERULEAN <POKE>MART@"
.Map4:  db "CERULEAN GYM@"
.Map5:  db "TRASHED HOUSE@"
.Map6:  db "CERULEAN HOUSE 1@"
.Map7:  db "CERULEAN HOUSE 2@"
.Map8:  db "BIKE SHOP@"
.Map9:  db "DAY CARE@"
.Map10: db "ROUTE 4@"
.Map11: db "ROUTE 24@"
.Map12: db "ROUTE 25@"
.Map13: db "BILL'S HOUSE@"
.Map14: db "ROUTE 9@"
.Map15: db "ROUTE 10@"
.Map16: db "ROUTE 10 <PKMN> CEN.@"
.Map17: db "ROUTE 10, NORTH@"
.Map18: db "BILL'S BACKYARD@"

Vermilion_Map_Names:
	table_width 2, Vermilion_Map_Names
	dw .Map1  ; VERMILION_CITY
	dw .Map2  ; VERMILION_POKECENTER_1F
	dw .Map3  ; VERMILION_MART
	dw .Map4  ; VERMILION_GYM
	dw .Map5  ; POKEMON_FAN_CLUB
	dw .Map6  ; VERMILION_FISHING_SPEECH_HOUSE
	dw .Map7  ; VERMILION_DIGLETTS_CAVE_SPEECH_HOUSE
	dw .Map8  ; VERMILION_MAGNET_TRAIN_SPEECH_HOUSE
	dw .Map9  ; ROUTE_6
	dw .Map10 ; ROUTE_6_UNDERGROUND_PATH_ENTRANCE
	dw .Map11 ; ROUTE_6_SAFFRON_GATE
	dw .Map12 ; ROUTE_11
	dw .Map13 ; ROUTE_11_GATE
	dw .Map14 ; ROUTE_11_GATE_2F
	assert_table_length NUM_VERMILION_MAPS
.Map1:  db "VERMILION CITY@"
.Map2:  db "VERMILION <PKMN> CEN.@"
.Map3:  db "VERMILION <POKE>MART@"
.Map4:  db "VERMILION GYM@"
.Map5:  db "VERMILION FANCLUB@"
.Map6:  db "VERMILION HOUSE 1@"
.Map7:  db "VERMILION HOUSE 3@"
.Map8:  db "VERMILION HOUSE 2@"
.Map9:  db "ROUTE 6@"
.Map10: db "ROUTE 6 UNDER.@"
.Map11: db "ROUTE 6 GATE@"
.Map12: db "ROUTE 11@"
.Map13: db "ROUTE 11 GATE 1F@"
.Map14: db "ROUTE 11 GATE 2F@"

SS_Anne_Map_Names:
	table_width 2, SS_Anne_Map_Names
	dw .Map1  ; VERMILION_PORT
	dw .Map2  ; OLIVINE_PORT
	dw .Map3  ; SS_ANNE_1F
	dw .Map4  ; SS_ANNE_ROOMS_NORTH
	dw .Map5  ; SS_ANNE_ROOMS_SOUTH
	dw .Map6  ; SS_ANNE_KITCHEN
	dw .Map7  ; SS_ANNE_2F
	dw .Map8  ; SS_ANNE_ROOMS_2F
	dw .Map9  ; SS_ANNE_BOW
	dw .Map10 ; FAST_SHIP_1F
	dw .Map11 ; FAST_SHIP_B1F
	dw .Map12 ; FAST_SHIP_CABINS_NORTH
	dw .Map13 ; FAST_SHIP_CABINS_SOUTH
	dw .Map14 ; FAST_SHIP_CAPTAINS_CABIN
	dw .Map15 ; FAST_SHIP_ENGINE_ROOM
	assert_table_length NUM_SS_ANNE_MAPS
.Map1:  db "VERMILION MARINA@"
.Map2:  db "OLIVINE MARINA@"
.Map3:  db "S.S. ANNE 1F@"
.Map4:  db "S.S. ANNE ROOMS N@"
.Map5:  db "S.S. ANNE ROOMS S@"
.Map6:  db "S.S. ANNE KITCHEN@"
.Map7:  db "S.S. ANNE 2F@"
.Map8:  db "S.S. ANNE ROOMS2F@"
.Map9:  db "S.S. ANNE BOW@"
.Map10: db "S.S. AQUA@"
.Map11: db "S.S. AQUA GALLEY@"
.Map12: db "S.S. AQUA CABIN N@"
.Map13: db "S.S. AQUA CABIN S@"
.Map14: db "S.S. AQUA CPTQTRS@"
.Map15: db "S.S. AQUA ENGINE@"

Lavender_Map_Names:
	table_width 2, Lavender_Map_Names
	dw .Map1  ; LAVENDER_TOWN
	dw .Map2  ; LAVENDER_POKECENTER_1F
	dw .Map3  ; LAVENDER_MART
	dw .Map4  ; MR_FUJIS_HOUSE
	dw .Map5  ; LAVENDER_SPEECH_HOUSE
	dw .Map6  ; LAVENDER_NAME_RATER
	dw .Map7  ; ROUTE_10_SOUTH
	dw .Map8  ; ROUTE_8
	dw .Map9  ; ROUTE_8_UNDERGROUND_PATH_ENTRANCE
	dw .Map10 ; ROUTE_8_SAFFRON_GATE
	dw .Map11 ; ROUTE_12
	dw .Map12 ; ROUTE_12_GATE
	dw .Map13 ; ROUTE_12_GATE_2F
	dw .Map14 ; ROUTE_12_SUPER_ROD_HOUSE
	dw .Map15 ; ROUTE_13
	dw .Map16 ; ROUTE_14
	dw .Map17 ; ROUTE_15
	assert_table_length NUM_LAVENDER_MAPS
.Map1:  db "LAVENDER TOWN@"
.Map2:  db "LAVENDER <PKMN> CEN.@"
.Map3:  db "LAVENDER <POKE>MART@"
.Map4:  db "MR.FUJI'S HOUSE@"
.Map5:  db "LAVENDER HOUSE 1@"
.Map6:  db "KANTO NAME RATER@"
.Map7:  db "ROUTE 10 S.@"
.Map8:  db "ROUTE 8@"
.Map9:  db "ROUTE 8 UNDER.@"
.Map10: db "ROUTE 8 GATE@"
.Map11: db "ROUTE 12@"
.Map12: db "ROUTE 12 GATE 1F@"
.Map13: db "ROUTE 12 GATE 2F@"
.Map14: db "ROUTE 12 ANGLER@"
.Map15: db "ROUTE 13@"
.Map16: db "ROUTE 14@"
.Map17: db "ROUTE 15@"

Celadon_Map_Names:
	table_width 2, Celadon_Map_Names
	dw .Map1  ; CELADON_CITY
	dw .Map2  ; CELADON_POKECENTER_1F
	dw .Map3  ; CELADON_DEPT_STORE_1F
	dw .Map4  ; CELADON_DEPT_STORE_2F
	dw .Map5  ; CELADON_DEPT_STORE_3F
	dw .Map6  ; CELADON_DEPT_STORE_4F
	dw .Map7  ; CELADON_DEPT_STORE_5F
	dw .Map8  ; CELADON_DEPT_STORE_ROOF
	dw .Map9  ; CELADON_DEPT_STORE_ELEVATOR
	dw .Map10 ; CELADON_GYM
	dw .Map11 ; CELADON_MANSION_1F
	dw .Map12 ; CELADON_MANSION_2F
	dw .Map13 ; CELADON_MANSION_3F
	dw .Map14 ; CELADON_MANSION_ROOF
	dw .Map15 ; CELADON_MANSION_ROOF_HOUSE
	dw .Map16 ; CELADON_GAME_CORNER
	dw .Map17 ; CELADON_GAME_CORNER_PRIZE_ROOM
	dw .Map18 ; CELADON_CAFE
	dw .Map19 ; CELADON_CHIEF_HOUSE
	dw .Map20 ; CELADON_HOTEL
	dw .Map21 ; ROUTE_7
	dw .Map22 ; ROUTE_7_UNDERGROUND_PATH_ENTRANCE
	dw .Map23 ; ROUTE_7_SAFFRON_GATE
	dw .Map24 ; ROUTE_16
	dw .Map25 ; ROUTE_16_FUCHSIA_SPEECH_HOUSE
	dw .Map26 ; ROUTE_16_GATE
	assert_table_length NUM_CELADON_MAPS
.Map1:  db "CELADON CITY@"
.Map2:  db "CELADON <PKMN> CENTER@"
.Map3:  db "CEL. DEPTSTORE 1F@"
.Map4:  db "CEL. DEPTSTORE 2F@"
.Map5:  db "CEL. DEPTSTORE 3F@"
.Map6:  db "CEL. DEPTSTORE 4F@"
.Map7:  db "CEL. DEPTSTORE 5F@"
.Map8:  db "CEL. DEPT ROOF@"
.Map9:  db "CELADON DEPT LIFT@"
.Map10: db "CELADON GYM@"
.Map11: db "CELADON MANSION1F@"
.Map12: db "CELADON MANSION2F@"
.Map13: db "CELADON MANSION3F@"
.Map14: db "CEL. MANSION ROOF@"
.Map15: db "CELADON MANSION4F@"
.Map16: db "CEL. GAME CORNER@"
.Map17: db "CELADON PRIZEROOM@"
.Map18: db "CELADON CAFE@"
.Map19: db "CELADON HOUSE@"
.Map20: db "CELADON HOTEL@"
.Map21: db "ROUTE 7@"
.Map22: db "ROUTE 7 UNDER.@"
.Map23: db "ROUTE 7 GATE@"
.Map24: db "ROUTE 16@"
.Map25: db "ROUTE 16 HOUSE@"
.Map26: db "ROUTE 16 GATE@"

Fuchsia_Map_Names:
	table_width 2, Fuchsia_Map_Names
	dw .Map1  ; FUCHSIA_CITY
	dw .Map2  ; FUCHSIA_POKECENTER_1F
	dw .Map3  ; FUCHSIA_MART
	dw .Map4  ; FUCHSIA_GYM
	dw .Map5  ; SAFARI_ZONE_WARDENS_HOME
	dw .Map6  ; SAFARI_ZONE_MAIN_OFFICE
	dw .Map7  ; BILLS_BROTHERS_HOUSE
	dw .Map8  ; FUCHSIA_GOOD_ROD_HOUSE
	dw .Map9  ; FUCHSIA_MOVES_HOUSE
	dw .Map10 ; ROUTE_15_GATE
	dw .Map11 ; ROUTE_15_GATE_2F
	dw .Map12 ; ROUTE_17
	dw .Map13 ; ROUTE_18
	dw .Map14 ; ROUTE_18_GATE
	dw .Map15 ; ROUTE_18_GATE_2F
	dw .Map16 ; ROUTE_19_GATE
	assert_table_length NUM_FUCHSIA_MAPS
.Map1:  db "FUCHSIA CITY@"
.Map2:  db "FUCHSIA <PKMN> CENTER@"
.Map3:  db "FUCHSIA <POKE>MART@"
.Map4:  db "FUCHSIA GYM@"
.Map5:  db "WARDEN'S HOUSE@"
.Map6:  db "SAFARI ZONE HQ@"
.Map7:  db "BILL'S BRO HOUSE@"
.Map8:  db "FUCHSIA ANGLER@"
.Map9:  db "FUCHSIA MOVE HS.@"
.Map10: db "ROUTE 15 GATE 1F@"
.Map11: db "ROUTE 15 GATE 2F@"
.Map12: db "ROUTE 17@"
.Map13: db "ROUTE 18@"
.Map14: db "ROUTE 18 GATE 1F@"
.Map15: db "ROUTE 18 GATE 2F@"
.Map16: db "ROUTE 19 GATE@"
Safari_Zone_Map_Names:
	table_width 2, Safari_Zone_Map_Names
	dw .Map1  ; SAFARI_ZONE_ENTRANCE
	dw .Map2  ; SAFARI_ZONE_AREA_1
	dw .Map3  ; SAFARI_ZONE_AREA_2
	dw .Map4  ; SAFARI_ZONE_AREA_3
	dw .Map5  ; SAFARI_ZONE_AREA_4
	dw .Map6  ; SAFARI_REST_HOUSE_AREA_1
	dw .Map7  ; SAFARI_REST_HOUSE_AREA_2
	dw .Map8  ; SAFARI_REST_HOUSE_AREA_3
	dw .Map9  ; SAFARI_REST_HOUSE_AREA_4
	dw .Map10 ; SAFARI_SECRET_HOUSE
	assert_table_length NUM_SAFARI_ZONE_MAPS
.Map1:  db "SAFARI ENTRANCE@"
.Map2:  db "SAFARI ZONE 1@"
.Map3:  db "SAFARI ZONE 2@"
.Map4:  db "SAFARI ZONE 3@"
.Map5:  db "SAFARI ZONE 4@"
.Map6:  db "SAFARI REST 1@"
.Map7:  db "SAFARI REST 2@"
.Map8:  db "SAFARI REST 3@"
.Map9:  db "SAFARI REST 4@"
.Map10: db "SAFARI SECRET HS.@"
Saffron_Map_Names:
	table_width 2, Saffron_Map_Names
	dw .Map1  ; SAFFRON_CITY
	dw .Map2  ; SAFFRON_POKECENTER_1F
	dw .Map3  ; SAFFRON_MART
	dw .Map4  ; SAFFRON_GYM
	dw .Map5  ; FIGHTING_DOJO
	dw .Map6  ; MR_PSYCHICS_HOUSE
	dw .Map7  ; COPYCATS_HOUSE_1F
	dw .Map8  ; COPYCATS_HOUSE_2F
	dw .Map9  ; SAFFRON_PIDGEY_HOUSE
	dw .Map10 ; SAFFRON_MAGNET_TRAIN_STATION
	dw .Map11 ; ROUTE_5
	dw .Map12 ; ROUTE_5_UNDERGROUND_PATH_ENTRANCE
	dw .Map13 ; ROUTE_5_SAFFRON_GATE
	dw .Map14 ; KURTS_SONS_HOUSE_1F
	assert_table_length NUM_SAFFRON_MAPS
.Map1:  db "SAFFRON CITY@"
.Map2:  db "SAFFRON  CENTER@"
.Map3:  db "SAFFRON MART@"
.Map4:  db "SAFFRON GYM@"
.Map5:  db "FIGHTING DOJO@"
.Map6:  db "MR.PSYCHICS HOUSE@"
.Map7:  db "COPYCAT HOUSE 1F@"
.Map8:  db "COPYCAT HOUSE 2F@"
.Map9:  db "SAFFRON HOUSE@"
.Map10: db "SAFFRON STATION@"
.Map11: db "ROUTE 5@"
.Map12: db "ROUTE 5 UNDERGRND@"
.Map13: db "ROUTE 5 GATE@"
.Map14: db "KURT'S SON HOUSE@"
Cinnabar_Map_Names:
	table_width 2, Cinnabar_Map_Names
	dw .Map1  ; CINNABAR_ISLAND
	dw .Map2  ; CINNABAR_POKECENTER_1F
	dw .Map3  ; CINNABAR_MART
	dw .Map4  ; CINNABAR_GYM
	dw .Map5  ; CINNABAR_LAB
	dw .Map6  ; CINNABAR_LAB_RESEARCH_ROOM
	dw .Map7  ; CINNABAR_LAB_FOSSIL_ROOM
	dw .Map8  ; ROUTE_19
	dw .Map9  ; ROUTE_20
	dw .Map10 ; ROUTE_21
	assert_table_length NUM_CINNABAR_MAPS
.Map1:  db "CINNABAR ISLAND@"
.Map2:  db "CINNABAR  CEN.@"
.Map3:  db "CINNABAR MART@"
.Map4:  db "CINNABAR GYM@"
.Map5:  db "CINNABAR LAB@"
.Map6:  db "CINNABAR LAB R&D@"
.Map7:  db "FOSSIL LAB@"
.Map8:  db "ROUTE 19@"
.Map9:  db "ROUTE 20@"
.Map10: db "ROUTE 21@"
Indigo_Map_Names:
	table_width 2, Indigo_Map_Names
	dw .Map1  ; VICTORY_ROAD_GATE
	dw .Map2  ; ROUTE_23
	dw .Map3  ; ROUTE_23_NORTH
	dw .Map4  ; INDIGO_PLATEAU_POKECENTER_1F
	dw .Map5  ; E4_LORELEIS_ROOM
	dw .Map6  ; E4_BRUNOS_ROOM
	dw .Map7  ; E4_AGATHAS_ROOM
	dw .Map8  ; E4_LANCES_ROOM
	dw .Map9  ; HALL_OF_FAME
	dw .Map10 ; ROUTE_26
	dw .Map11 ; ROUTE_26_GATE
	dw .Map12 ; ROUTE_26_HEAL_HOUSE
	dw .Map13 ; DAY_OF_WEEK_SIBLINGS_HOUSE
	dw .Map14 ; ROUTE_27_EAST
	assert_table_length NUM_INDIGO_MAPS
.Map1:  db "VICTORY ROAD GATE@"
.Map2:  db "ROUTE 23@"
.Map3:  db "ROUTE 23 NORTH@"
.Map4:  db "INDIGO PLATEAU@"
.Map5:  db "E4 LORELEI'S ROOM@"
.Map6:  db "E4 BRUNO'S ROOM@"
.Map7:  db "E4 AGATHA'S ROOM@"
.Map8:  db "E4 LANCE'S ROOM@"
.Map9:  db "E4 HALL OF FAME@"
.Map10: db "ROUTE 26@"
.Map11: db "ROUTE 26 GATE@"
.Map12: db "ROUTE 26 HOUSE@"
.Map13: db "DAY SIBLINGS' HS.@"
.Map14: db "ROUTE 27 EAST@"
New_Bark_Map_Names:
	table_width 2, New_Bark_Map_Names
	dw .Map1 ; NEW_BARK_TOWN
	dw .Map2 ; ELMS_LAB
	dw .Map3 ; ELMS_HOUSE
	dw .Map4 ; PLAYERS_NEIGHBORS_HOUSE
	dw .Map5 ; ROUTE_29
	dw .Map6 ; ROUTE_29_ROUTE_46_GATE
	dw .Map7 ; ROUTE_27_WEST
	dw .Map8 ; REDS_HOUSE_1F
	dw .Map9 ; REDS_HOUSE_2F
	assert_table_length NUM_NEW_BARK_MAPS
.Map1: db "NEW BARK TOWN@"
.Map2: db "ELM'S LAB@"
.Map3: db "ELM'S HOUSE@"
.Map4: db "NEW BARK HOUSE@"
.Map5: db "ROUTE 29@"
.Map6: db "ROUTE 29 GATE@"
.Map7: db "ROUTE 27 WEST@"
.Map8: db "RED'S HOUSE 1F@"
.Map9: db "RED'S HOUSE 2F@"
Cherrygrove_Map_Names:
	table_width 2, Cherrygrove_Map_Names
	dw .Map1  ; CHERRYGROVE_CITY
	dw .Map2  ; CHERRYGROVE_POKECENTER_1F
	dw .Map3  ; CHERRYGROVE_MART
	dw .Map4  ; GUIDE_GENTS_HOUSE
	dw .Map5  ; CHERRYGROVE_GYM_SPEECH_HOUSE
	dw .Map6  ; CHERRYGROVE_EVOLUTION_SPEECH_HOUSE
	dw .Map7  ; ROUTE_30
	dw .Map8  ; ROUTE_30_BERRY_HOUSE
	dw .Map9  ; MR_POKEMONS_HOUSE
	dw .Map10 ; ROUTE_31
	dw .Map11 ; ROUTE_31_VIOLET_GATE
	assert_table_length NUM_CHERRYGROVE_MAPS
.Map1:  db "CHERRYGROVE CITY@"
.Map2:  db "CHERRY.  CENTER@"
.Map3:  db "CHERRYGROVE MART@"
.Map4:  db "GUIDE GENT HOUSE@"
.Map5:  db "CHERRYG. HOUSE 1@"
.Map6:  db "CHERRYG. HOUSE 2@"
.Map7:  db "ROUTE 30@"
.Map8:  db "ROUTE 30 HOUSE@"
.Map9:  db "MR. #MON HOUSE@"
.Map10: db "ROUTE 31@"
.Map11: db "ROUTE 31 GATE@"
Violet_Map_Names:
	table_width 2, Violet_Map_Names
	dw .Map1  ; VIOLET_CITY
	dw .Map2  ; VIOLET_POKECENTER_1F
	dw .Map3  ; VIOLET_MART
	dw .Map4  ; VIOLET_GYM
	dw .Map5  ; TRAINER_HOUSE_1F
	dw .Map6  ; TRAINER_HOUSE_B1F
	dw .Map7  ; VIOLET_KYLES_HOUSE
	dw .Map8  ; VIOLET_NICKNAME_SPEECH_HOUSE
	dw .Map9  ; ROUTE_32
	dw .Map10 ; ROUTE_32_RUINS_OF_ALPH_GATE
	dw .Map11 ; ROUTE_32_POKECENTER_1F
	dw .Map12 ; ROUTE_35
	dw .Map13 ; ROUTE_35_GOLDENROD_GATE
	dw .Map14 ; ROUTE_35_NATIONAL_PARK_GATE
	dw .Map15 ; ROUTE_36
	dw .Map16 ; ROUTE_36_RUINS_OF_ALPH_GATE
	dw .Map17 ; ROUTE_36_NATIONAL_PARK_GATE
	assert_table_length NUM_VIOLET_MAPS
.Map1:  db "VIOLET CITY@"
.Map2:  db "VIOLET  CENTER@"
.Map3:  db "VIOLET MART@"
.Map4:  db "VIOLET GYM@"
.Map5:  db "VIOLET HOUSE 1F@"
.Map6:  db "VIOLET HOUSE B1F@"
.Map7:  db "KYLE'S HOUSE@"
.Map8:  db "VIOLET HOUSE 1@"
.Map9:  db "ROUTE 32@"
.Map10: db "ROUTE 32-R. GATE@"
.Map11: db "ROUTE 32  CEN.@"
.Map12: db "ROUTE 35@"
.Map13: db "ROUTE 35-G. GATE@"
.Map14: db "ROUTE 35-P. GATE@"
.Map15: db "ROUTE 36@"
.Map16: db "ROUTE 36-R. GATE@"
.Map17: db "ROUTE 36-P. GATE@"
Azalea_Map_Names:
	table_width 2, Azalea_Map_Names
	dw .Map1 ; AZALEA_TOWN
	dw .Map2 ; AZALEA_POKECENTER_1F
	dw .Map3 ; AZALEA_MART
	dw .Map4 ; AZALEA_GYM
	dw .Map5 ; KURTS_HOUSE
	dw .Map6 ; CHARCOAL_KILN
	dw .Map7 ; ROUTE_33
	dw .Map8 ; ILEX_FOREST_AZALEA_GATE
	assert_table_length NUM_AZALEA_MAPS
.Map1: db "AZALEA TOWN@"
.Map2: db "AZALEA  CENTER@"
.Map3: db "AZALEA MART@"
.Map4: db "AZALEA GYM@"
.Map5: db "KURT'S HOUSE@"
.Map6: db "CHARCOAL KILN@"
.Map7: db "ROUTE 33@"
.Map8: db "AZALEA GATE@"
Goldenrod_Map_Names:
	table_width 2, Goldenrod_Map_Names
	dw .Map1  ; GOLDENROD_CITY
	dw .Map2  ; GOLDENROD_POKECENTER_1F
	dw .Map3  ; GOLDENROD_DEPT_STORE_1F
	dw .Map4  ; GOLDENROD_DEPT_STORE_2F
	dw .Map5  ; GOLDENROD_DEPT_STORE_3F
	dw .Map6  ; GOLDENROD_DEPT_STORE_4F
	dw .Map7  ; GOLDENROD_DEPT_STORE_5F
	dw .Map8  ; GOLDENROD_DEPT_STORE_ELEVATOR
	dw .Map9  ; GOLDENROD_DEPT_STORE_ROOF
	dw .Map10 ; GOLDENROD_GYM
	dw .Map11 ; GOLDENROD_MAGNET_TRAIN_STATION
	dw .Map12 ; GOLDENROD_HAPPINESS_RATER
	dw .Map13 ; BILLS_FAMILYS_HOUSE
	dw .Map14 ; GOLDENROD_FLOWER_SHOP
	dw .Map15 ; GOLDENROD_PP_SPEECH_HOUSE
	dw .Map16 ; GOLDENROD_NAME_RATER
	dw .Map17 ; GOLDENROD_GAME_CORNER
	dw .Map18 ; ROUTE_34
	dw .Map19 ; ROUTE_34_ILEX_FOREST_GATE
	assert_table_length NUM_GOLDENROD_MAPS
.Map1:  db "GOLDENROD CITY@"
.Map2:  db "GOLDENROD  CEN.@"
.Map3:  db "GOLD.DEPTSTORE 1F@"
.Map4:  db "GOLD.DEPTSTORE 2F@"
.Map5:  db "GOLD.DEPTSTORE 3F@"
.Map6:  db "GOLD.DEPTSTORE 4F@"
.Map7:  db "GOLD.DEPTSTORE 5F@"
.Map8:  db "GOLD. DEPT LIFT@"
.Map9:  db "GOLD. DEPT ROOF@"
.Map10: db "GOLDENROD GYM@"
.Map11: db "TRAIN STATION 1@"
.Map12: db "HAPPINESS RATER@"
.Map13: db "BILL'S FAM. HOUSE@"
.Map14: db "FLOWER SHOP@"
.Map15: db "GOLDENROD HOUSE 1@"
.Map16: db "GOLD. NAME RATER@"
.Map17: db "GOLD. GAME CORNER@"
.Map18: db "ROUTE 34@"
.Map19: db "ILEX GATE@"
Ecruteak_Map_Names:
	table_width 2, Ecruteak_Map_Names
	dw .Map1  ; ECRUTEAK_CITY
	dw .Map2  ; ECRUTEAK_POKECENTER_1F
	dw .Map3  ; ECRUTEAK_MART
	dw .Map4  ; ECRUTEAK_GYM
	dw .Map5  ; DANCE_THEATER
	dw .Map6  ; ECRUTEAK_TIN_TOWER_ENTRANCE
	dw .Map7  ; WISE_TRIOS_ROOM
	dw .Map8  ; ECRUTEAK_LUGIA_SPEECH_HOUSE
	dw .Map9  ; ECRUTEAK_ITEMFINDER_HOUSE
	dw .Map10 ; ROUTE_37
	assert_table_length NUM_ECRUTEAK_MAPS
.Map1:  db "ECRUTEAK CITY@"
.Map2:  db "ECRUTEAK  CEN.@"
.Map3:  db "ECRUTEAK MART@"
.Map4:  db "ECRUTEAK GYM@"
.Map5:  db "DANCE THEATER@"
.Map6:  db "TIN TOWER PATH@"
.Map7:  db "WISE TRIO ROOM@"
.Map8:  db "ECRUTEAK HOUSE 1@"
.Map9:  db "ITEMFINDER HOUSE@"
.Map10: db "ROUTE 37@"
Olivine_Map_Names:
	table_width 2, Olivine_Map_Names
	dw .Map1  ; OLIVINE_CITY
	dw .Map2  ; OLIVINE_POKECENTER_1F
	dw .Map3  ; OLIVINE_MART
	dw .Map4  ; OLIVINE_GYM
	dw .Map5  ; OLIVINE_CAFE
	dw .Map6  ; OLIVINE_GOOD_ROD_HOUSE
	dw .Map7  ; OLIVINE_TIMS_HOUSE
	dw .Map8  ; OLIVINE_PUNISHMENT_SPEECH_HOUSE
	dw .Map9  ; ROUTE_38
	dw .Map10 ; ROUTE_38_ECRUTEAK_GATE
	dw .Map11 ; ROUTE_39
	dw .Map12 ; ROUTE_39_BARN
	dw .Map13 ; ROUTE_39_FARMHOUSE
	assert_table_length NUM_OLIVINE_MAPS
.Map1:  db "OLIVINE CITY@"
.Map2:  db "OLIVINE  CENTER@"
.Map3:  db "OLIVINE MART@"
.Map4:  db "OLIVINE GYM@"
.Map5:  db "OLIVINE CAFE@"
.Map6:  db "OLIVINE HOUSE 2@"
.Map7:  db "TIM'S HOUSE@"
.Map8:  db "OLIVINE HOUSE 1@"
.Map9:  db "ROUTE 38@"
.Map10: db "ROUTE 38 GATE@"
.Map11: db "ROUTE 39@"
.Map12: db "ROUTE 39 BARN@"
.Map13: db "ROUTE 39 HOUSE@"
Cianwood_Map_Names:
	table_width 2, Cianwood_Map_Names
	dw .Map1  ; CIANWOOD_CITY
	dw .Map2  ; CIANWOOD_POKECENTER_1F
	dw .Map3  ; CIANWOOD_PHARMACY
	dw .Map4  ; CIANWOOD_GYM
	dw .Map5  ; MANIAS_HOUSE
	dw .Map6  ; CIANWOOD_PHOTO_STUDIO
	dw .Map7  ; CIANWOOD_LUGIA_SPEECH_HOUSE
	dw .Map8  ; POKE_SEERS_HOUSE
	dw .Map9  ; ROUTE_40
	dw .Map10 ; ROUTE_40_BATTLE_TOWER_GATE
	dw .Map11 ; BATTLE_TOWER_OUTSIDE
	dw .Map12 ; BATTLE_TOWER_1F
	dw .Map13 ; BATTLE_TOWER_ELEVATOR
	dw .Map14 ; BATTLE_TOWER_HALLWAY
	dw .Map15 ; BATTLE_TOWER_BATTLE_ROOM
	dw .Map16 ; ROUTE_41
	assert_table_length NUM_CIANWOOD_MAPS
.Map1:  db "CIANWOOD CITY@"
.Map2:  db "CIANWOOD  CEN.@"
.Map3:  db "CIANWOOD PHARMACY@"
.Map4:  db "CIANWOOD GYM@"
.Map5:  db "MANIA'S HOUSE@"
.Map6:  db "CIANWOOD STUDIO@"
.Map7:  db "CIANWOOD HOUSE@"
.Map8:  db "SEER HOUSE@"
.Map9:  db "ROUTE 40@"
.Map10: db "ROUTE 40 GATE@"
.Map11: db "BATTLE TOWER@"
.Map12: db "BATTLE TOWER 1F@"
.Map13: db "BATTLE TOWER LIFT@"
.Map14: db "BATTLE TOWER HALL@"
.Map15: db "BATTLE TOWER ROOM@"
.Map16: db "ROUTE 41@"
Mahogany_Map_Names:
	table_width 2, Mahogany_Map_Names
	dw .Map1 ; MAHOGANY_TOWN
	dw .Map2 ; MAHOGANY_POKECENTER_1F
	dw .Map3 ; MAHOGANY_GYM
	dw .Map4 ; MAHOGANY_RED_GYARADOS_SPEECH_HOUSE
	dw .Map5 ; ROUTE_42
	dw .Map6 ; ROUTE_42_ECRUTEAK_GATE
	dw .Map7 ; ROUTE_44
	assert_table_length NUM_MAHOGANY_MAPS
.Map1: db "MAHOGANY TOWN@"
.Map2: db "MAHOGANY  CEN.@"
.Map3: db "MAHOGANY GYM@"
.Map4: db "MAHOGANY HOUSE@"
.Map5: db "ROUTE 42@"
.Map6: db "ROUTE 42 GATE@"
.Map7: db "ROUTE 44@"
Lake_of_Rage_Map_Names:
	table_width 2, Lake_of_Rage_Map_Names
	dw .Map1 ; LAKE_OF_RAGE
	dw .Map2 ; LAKE_OF_RAGE_HIDDEN_POWER_HOUSE
	dw .Map3 ; LAKE_OF_RAGE_MAGIKARP_HOUSE
	dw .Map4 ; ROUTE_43
	dw .Map5 ; ROUTE_43_GATE
	dw .Map6 ; ROUTE_43_MAHOGANY_GATE
	assert_table_length NUM_LAKE_OF_RAGE_MAPS
.Map1: db "LAKE OF RAGE@"
.Map2: db "HIDDEN POWER HS@"
.Map3: db "MAGIKARP HOUSE@"
.Map4: db "ROUTE 43@"
.Map5: db "ROUTE 43 GATE 2@"
.Map6: db "ROUTE 43 GATE 1@"
Blackthorn_Map_Names:
	table_width 2, Blackthorn_Map_Names
	dw .Map1  ; BLACKTHORN_CITY
	dw .Map2  ; BLACKTHORN_POKECENTER_1F
	dw .Map3  ; BLACKTHORN_MART
	dw .Map4  ; BLACKTHORN_GYM_1F
	dw .Map5  ; BLACKTHORN_GYM_2F
	dw .Map6  ; BLACKTHORN_DRAGON_SPEECH_HOUSE
	dw .Map7  ; BLACKTHORN_EMYS_HOUSE
	dw .Map8  ; BLACKTHORN_MOVES_HOUSE
	dw .Map9  ; ROUTE_45
	dw .Map10 ; ROUTE_46
	assert_table_length NUM_BLACKTHORN_MAPS
.Map1:  db "BLACKTHORN CITY@"
.Map2:  db "BLKTH.  CENTER@"
.Map3:  db "BLACKTHORN MART@"
.Map4:  db "BLACKTHORN GYM@"
.Map5:  db "BLACKTHORN GYM B1@"
.Map6:  db "DRAGON HOUSE@"
.Map7:  db "EMY'S HOUSE@"
.Map8:  db "MOVE DELETER@"
.Map9:  db "ROUTE 45@"
.Map10: db "ROUTE 46@"
Silver_Map_Names:
	table_width 2, Silver_Map_Names
	dw .Map1 ; ROUTE_28
	dw .Map2 ; SILVER_CAVE_OUTSIDE
	dw .Map3 ; SILVER_CAVE_POKECENTER_1F
	dw .Map4 ; MOUNT_MOON_SQUARE
	dw .Map5 ; MOUNT_MOON_GIFT_SHOP
	dw .Map6 ; TIN_TOWER_ROOF
	dw .Map7 ; TOHJO_FALLS_OUTSIDE
	assert_table_length NUM_SILVER_MAPS
.Map1: db "ROUTE 28@"
.Map2: db "MT. SILVER@"
.Map3: db "SILVER  CENTER@"
.Map4: db "MT. MOON SQUARE@"
.Map5: db "MT. MOON SHOP@"
.Map6: db "TIN TOWER ROOF@"
.Map7: db "TOHJO FALLS OUT.@"
Dungeons_Map_Names:
	table_width 2, Dungeons_Map_Names
	dw .Map1   ; SPROUT_TOWER_1F
	dw .Map2   ; SPROUT_TOWER_2F_3F
	dw .Map3   ; TIN_TOWER_1F
	dw .Map4   ; TIN_TOWER_FLOORS
	dw .Map5   ; BURNED_TOWER_1F
	dw .Map6   ; BURNED_TOWER_B1F
	dw .Map7   ; NATIONAL_PARK
	dw .Map8   ; NATIONAL_PARK_BUG_CONTEST
	dw .Map9   ; RADIO_TOWER_1F
	dw .Map10  ; RADIO_TOWER_2F
	dw .Map11  ; RADIO_TOWER_3F
	dw .Map12  ; RADIO_TOWER_4F
	dw .Map13  ; RADIO_TOWER_5F
	dw .Map14  ; RUINS_OF_ALPH_OUTSIDE
	dw .Map15  ; RUINS_OF_ALPH_KABUTO_CHAMBER
	dw .Map16  ; RUINS_OF_ALPH_AERODACTYL_CHAMBER
	dw .Map17  ; RUINS_OF_ALPH_OMANYTE_CHAMBER
	dw .Map18  ; RUINS_OF_ALPH_HO_OH_CHAMBER
	dw .Map19  ; RUINS_OF_ALPH_INNER_CHAMBER
	dw .Map20  ; RUINS_OF_ALPH_KABUTO_ITEM_ROOM
	dw .Map21  ; RUINS_OF_ALPH_AERODACTYL_ITEM_ROOM
	dw .Map22  ; RUINS_OF_ALPH_OMANYTE_ITEM_ROOM
	dw .Map23  ; RUINS_OF_ALPH_HO_OH_ITEM_ROOM
	dw .Map24  ; RUINS_OF_ALPH_WORD_ROOM
	dw .Map25  ; UNION_CAVE_1F
	dw .Map26  ; UNION_CAVE_B1F
	dw .Map27  ; UNION_CAVE_B2F
	dw .Map28  ; SLOWPOKE_WELL_B1F
	dw .Map29  ; SLOWPOKE_WELL_B2F
	dw .Map30  ; OLIVINE_LIGHTHOUSE_1F
	dw .Map31  ; OLIVINE_LIGHTHOUSE_2F
	dw .Map32  ; OLIVINE_LIGHTHOUSE_3F
	dw .Map33  ; OLIVINE_LIGHTHOUSE_4F
	dw .Map34  ; OLIVINE_LIGHTHOUSE_5F
	dw .Map35  ; OLIVINE_LIGHTHOUSE_6F
	dw .Map36  ; OLIVINE_LIGHTHOUSE_ELEVATOR
	dw .Map37  ; MAHOGANY_MART_1F
	dw .Map38  ; TEAM_ROCKET_BASE_B1F
	dw .Map39  ; TEAM_ROCKET_BASE_B2F
	dw .Map40  ; TEAM_ROCKET_BASE_B3F
	dw .Map41  ; ILEX_FOREST
	dw .Map42  ; GOLDENROD_UNDERGROUND
	dw .Map43  ; GOLDENROD_UNDERGROUND_SWITCH_ROOM_ENTRANCES
	dw .Map44  ; GOLDENROD_DEPT_STORE_B1F
	dw .Map45  ; GOLDENROD_UNDERGROUND_WAREHOUSE
	dw .Map46  ; MOUNT_MORTAR_1F_OUTSIDE
	dw .Map47  ; MOUNT_MORTAR_1F_INSIDE
	dw .Map48  ; MOUNT_MORTAR_2F_INSIDE
	dw .Map49  ; MOUNT_MORTAR_B1F
	dw .Map50  ; ICE_PATH_1F
	dw .Map51  ; ICE_PATH_B1F
	dw .Map52  ; ICE_PATH_B2F_B3F
	dw .Map53  ; WHIRL_ISLAND_CAVES
	dw .Map54  ; WHIRL_ISLAND_B1F_B2F
	dw .Map55  ; WHIRL_ISLAND_LUGIA_CHAMBER
	dw .Map56  ; SILVER_CAVE_ROOM_1
	dw .Map57  ; SILVER_CAVE_ROOM_2
	dw .Map58  ; SILVER_CAVE_ROOM_3
	dw .Map59  ; SILVER_CAVE_ITEM_ROOMS
	dw .Map60  ; DARK_CAVE_VIOLET_ENTRANCE
	dw .Map61  ; DARK_CAVE_BLACKTHORN_ENTRANCE
	dw .Map62  ; DRAGONS_DEN_1F
	dw .Map63  ; DRAGONS_DEN_B1F
	dw .Map64  ; DRAGON_SHRINE
	dw .Map65  ; TOHJO_FALLS
	dw .Map66  ; MOUNT_MOON
	dw .Map67  ; MOUNT_MOON_B2F
	dw .Map68  ; UNDERGROUND_PATH
	dw .Map69  ; DIGLETTS_CAVE
	dw .Map70  ; ROCK_TUNNEL_1F
	dw .Map71  ; ROCK_TUNNEL_B1F
	dw .Map72  ; UNDERGROUND_PATH_EW
	dw .Map73  ; ROCKET_HIDEOUT_B1F
	dw .Map74  ; ROCKET_HIDEOUT_B2F
	dw .Map75  ; ROCKET_HIDEOUT_B3F
	dw .Map76  ; ROCKET_HIDEOUT_B4F
	dw .Map77  ; ROCKET_HIDEOUT_ELEVATOR
	dw .Map78  ; POKEMON_TOWER_1F
	dw .Map79  ; POKEMON_TOWER_2F
	dw .Map80  ; POKEMON_TOWER_3F
	dw .Map81  ; POKEMON_TOWER_4F
	dw .Map82  ; POKEMON_TOWER_5F
	dw .Map83  ; POKEMON_TOWER_6F
	dw .Map84  ; POKEMON_TOWER_7F
	dw .Map85  ; SILPH_CO_1F
	dw .Map86  ; SILPH_CO_2F
	dw .Map87  ; SILPH_CO_3F
	dw .Map88  ; SILPH_CO_4F
	dw .Map89  ; SILPH_CO_5F
	dw .Map90  ; SILPH_CO_6F
	dw .Map91  ; SILPH_CO_7F
	dw .Map92  ; SILPH_CO_8F
	dw .Map93  ; SILPH_CO_9F
	dw .Map94  ; SILPH_CO_10F
	dw .Map95  ; SILPH_CO_11F
	dw .Map96  ; SILPH_CO_ELEVATOR
	dw .Map97  ; SEAFOAM_ISLANDS
	dw .Map98  ; SEAFOAM_ISLANDS_B1F
	dw .Map99  ; SEAFOAM_ISLANDS_B2F
	dw .Map100 ; SEAFOAM_ISLANDS_B3F
	dw .Map101 ; SEAFOAM_ISLANDS_B4F
	dw .Map102 ; POWER_PLANT
	dw .Map103 ; POKEMON_MANSION_1F
	dw .Map104 ; POKEMON_MANSION_2F
	dw .Map105 ; POKEMON_MANSION_3F
	dw .Map106 ; POKEMON_MANSION_B1F
	dw .Map107 ; VICTORY_ROAD_1F
	dw .Map108 ; VICTORY_ROAD_2F
	dw .Map109 ; VICTORY_ROAD_3F
	dw .Map110 ; CERULEAN_CAVE_1F
	dw .Map111 ; CERULEAN_CAVE_2F
	dw .Map112 ; CERULEAN_CAVE_B1F
	dw .Map113 ; DEBUG_SOUND_ROOM
	assert_table_length NUM_DUNGEONS_MAPS
.Map1:   db "SPROUT TOWER 1F@"
.Map2:   db "SPROUT TOWER 2F@"
.Map3:   db "TIN TOWER 1F@"
.Map4:   db "TIN TOWER@"
.Map5:   db "BURNED TOWER 1F@"
.Map6:   db "BURNED TOWER B1F@"
.Map7:   db "NATIONAL PARK@"
.Map8:   db "BUG CONTEST@"
.Map9:   db "RADIO TOWER 1F@"
.Map10:  db "RADIO TOWER 2F@"
.Map11:  db "RADIO TOWER 3F@"
.Map12:  db "RADIO TOWER 4F@"
.Map13:  db "RADIO TOWER 5F@"
.Map14:  db "RUINS OF ALPH@"
.Map15:  db "KABUTO CHAMBER@"
.Map16:  db "AERO CHAMBER@"
.Map17:  db "OMANYTE CHAMBER@"
.Map18:  db "HO-OH CHAMBER@"
.Map19:  db "RUINS CHAMBER@"
.Map20:  db "KABUTO PRIZE ROOM@"
.Map21:  db "AERO PRIZE ROOM@"
.Map22:  db "OMANYTE PRIZEROOM@"
.Map23:  db "HO-OH PRIZE ROOM@"
.Map24:  db "RUINS WORD ROOM@"
.Map25:  db "UNION CAVE 1F@"
.Map26:  db "UNION CAVE B1F@"
.Map27:  db "UNION CAVE B2F@"
.Map28:  db "SLOWPOKE WELL B1@"
.Map29:  db "SLOWPOKE WELL B2@"
.Map30:  db "LIGHTHOUSE 1F@"
.Map31:  db "LIGHTHOUSE 2F@"
.Map32:  db "LIGHTHOUSE 3F@"
.Map33:  db "LIGHTHOUSE 4F@"
.Map34:  db "LIGHTHOUSE 5F@"
.Map35:  db "LIGHTHOUSE 6F@"
.Map36:  db "LIGHTHOUSE LIFT@"
.Map37:  db "MAHOGANY MART@"
.Map38:  db "ROCKET BASE B1F@"
.Map39:  db "ROCKET BASE B2F@"
.Map40:  db "ROCKET BASE B3F@"
.Map41:  db "ILEX FOREST@"
.Map42:  db "GOLD. UNDERGROUND@"
.Map43:  db "GOLD. SWITCH ROOM@"
.Map44:  db "GOLD. DEPT B1F@"
.Map45:  db "GOLD. WAREHOUSE@"
.Map46:  db "MT. MORTAR@"
.Map47:  db "MT. MORTAR 1F@"
.Map48:  db "MT. MORTAR 2F@"
.Map49:  db "MT. MORTAR B1F@"
.Map50:  db "ICE PATH 1F@"
.Map51:  db "ICE PATH B1F@"
.Map52:  db "ICE PATH B2F-B3F@"
.Map53:  db "WHIRL ISLANDS@"
.Map54:  db "WHIRL ISLANDS B1F@"
.Map55:  db "WHIRL CHAMBER@"
.Map56:  db "SILVER CAVE ROOM1@"
.Map57:  db "SILVER CAVE ROOM2@"
.Map58:  db "SILVER CAVE ROOM3@"
.Map59:  db "SILVER CAVE ROOM4@"
.Map60:  db "DARK CAVE, WEST@"
.Map61:  db "DARK CAVE, EAST@"
.Map62:  db "DRAGONS DEN 1F@"
.Map63:  db "DRAGONS DEN B1@"
.Map64:  db "DRAGON SHRINE@"
.Map65:  db "TOHJO FALLS@"
.Map66:  db "MT. MOON 1F@"
.Map67:  db "MT. MOON B2F@"
.Map68:  db "UNDERGROUND PATH@"
.Map69:  db "DIGLETT'S CAVE@"
.Map70:  db "ROCK TUNNEL 1F@"
.Map71:  db "ROCK TUNNEL B1F@"
.Map72:  db "UNDERGROUND E-W@"
.Map73:  db "ROCKET HIDEOUTB1F@"
.Map74:  db "ROCKET HIDEOUTB2F@"
.Map75:  db "ROCKET HIDEOUTB3F@"
.Map76:  db "ROCKET HIDEOUTB4F@"
.Map77:  db "HIDEOUT LIFT@"
.Map78:  db "POKEMON TOWER 1F@"
.Map79:  db "POKEMON TOWER 2F@"
.Map80:  db "POKEMON TOWER 3F@"
.Map81:  db "POKEMON TOWER 4F@"
.Map82:  db "POKEMON TOWER 5F@"
.Map83:  db "POKEMON TOWER 6F@"
.Map84:  db "POKEMON TOWER 7F@"
.Map85:  db "SILPH CO. 1F@"
.Map86:  db "SILPH CO. 2F@"
.Map87:  db "SILPH CO. 3F@"
.Map88:  db "SILPH CO. 4F@"
.Map89:  db "SILPH CO. 5F@"
.Map90:  db "SILPH CO. 6F@"
.Map91:  db "SILPH CO. 7F@"
.Map92:  db "SILPH CO. 8F@"
.Map93:  db "SILPH CO. 9F@"
.Map94:  db "SILPH CO. 10F@"
.Map95:  db "SILPH CO. 11F@"
.Map96:  db "SILPH CO. LIFT@"
.Map97:  db "SEAFOAM ISLANDS@"
.Map98:  db "SEAFOAM B1F@"
.Map99:  db "SEAFOAM B2F@"
.Map100: db "SEAFOAM B3F@"
.Map101: db "SEAFOAM B4F@"
.Map102: db "POWER PLANT@"
.Map103: db "PKMN MANSION 1F@"
.Map104: db "PKMN MANSION 2F@"
.Map105: db "PKMN MANSION 3F@"
.Map106: db "PKMN MANSION B1F@"
.Map107: db "VICTORY ROAD 1F@"
.Map108: db "VICTORY ROAD 2F@"
.Map109: db "VICTORY ROAD 3F@"
.Map110: db "CERULEAN CAVE 1F@"
.Map111: db "CERULEAN CAVE 2F@"
.Map112: db "CERULEAN CAVE B1F@"
.Map113: db "DEBUG SOUND ROOM@"

Cable_Club_Map_Names:
	table_width 2, Cable_Club_Map_Names
	assert_table_length NUM_CABLE_CLUB_MAPS
	
Safari_Zone_Gate_Map_Names:
	table_width 2, Safari_Zone_Gate_Map_Names
	assert_table_length NUM_SAFARI_ZONE_GATE_MAPS