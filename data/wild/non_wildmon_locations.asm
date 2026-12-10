MACRO casinomon
; species, coins needed
	db \1
	dw \2
ENDM

MACRO specialencounter
; species, EVENT_FLAG, map_id, blurb string ptr
	db \1
	dw \2
	map_id \3
	dw \4
ENDM

CasinoMons::
	; Goldenrod Game Corner (sells Odd Egg only in Silver Mirror)
	map_id GOLDENROD_GAME_CORNER
	table_width 3
	db -1
	; Celadon Game Corner Prize Room
	map_id CELADON_GAME_CORNER_PRIZE_ROOM
	; Celadon Game Corner prizes (Kanto)
	casinomon CLEFAIRY,  2000
	casinomon DRATINI,   4000
	casinomon CHANSEY,   6000
	casinomon PORYGON,   8000
	; Goldenrod Game Corner prizes (moved to Celadon Prize Room in Silver Mirror)
	casinomon DUNSPARCE, 2000
	casinomon MURKROW,   3000
	casinomon SLUGMA,    4000
	casinomon LARVITAR,  6000
	db -1

NPCTradeMons_Locations::
; corresponds to NPCTrades:: in data/events/npc_trades.asm
	table_width 2 ; map is 2 bytes
	map_id ROUTE_2_NUGGET_HOUSE          ; NPC_TRADE_MATEO (MR__MIME)
	map_id ROUTE_5_UNDERGROUND_PATH_ENTRANCE ; NPC_TRADE_MIA (NIDORAN_M)
	map_id ROUTE_10_POKECENTER_1F        ; NPC_TRADE_HIROSHI (SEEL)
	map_id ROUTE_11_GATE_2F              ; NPC_TRADE_LUCAS (CUBONE)
	map_id ROUTE_18_GATE_2F              ; NPC_TRADE_NOAH (LICKITUNG)
	map_id CERULEAN_TRADE_SPEECH_HOUSE   ; NPC_TRADE_MASON (JYNX)
	map_id VERMILION_MAGNET_TRAIN_SPEECH_HOUSE ; NPC_TRADE_ELYSSA (FARFETCH_D)
	map_id ROUTE_7_UNDERGROUND_PATH_ENTRANCE ; NPC_TRADE_SOKKA (MEOWTH)
	map_id SAFARI_ZONE_ENTRANCE          ; NPC_TRADE_FRANK (SCYTHER)
	map_id SAFARI_ZONE_ENTRANCE          ; NPC_TRADE_ARATA (PINSIR)
	map_id CINNABAR_LAB_FOSSIL_ROOM      ; NPC_TRADE_JIM (DITTO)
	map_id CINNABAR_LAB                  ; NPC_TRADE_CLIFTON (CHANSEY)
	map_id CINNABAR_LAB                  ; NPC_TRADE_NORMA (TANGELA)
	map_id DANCE_THEATER                 ; NPC_TRADE_JACKSON (KANGASKHAN)
	map_id VIOLET_KYLES_HOUSE            ; NPC_TRADE_CHRIS (HERACROSS)
	map_id BLACKTHORN_EMYS_HOUSE         ; NPC_TRADE_EMY (PINECO)
	assert_table_length NUM_NPC_TRADES

EventWildMons::
; corresponds to EventWildMons in engine/pokedex/pokedex_area_page.asm
	table_width 7
	specialencounter LAPRAS,    0,                               UNION_CAVE_B2F,              Friday_Lapras_Str
	specialencounter SNORLAX,   EVENT_ROUTE_11_SNORLAX_RESPAWN,  ROUTE_11,                    Route11_Snorlax_Str
	specialencounter SNORLAX,   EVENT_ROUTE_12_SNORLAX,          ROUTE_12,                    Pokeflute_Snorlax_Str
	specialencounter SNORLAX,   EVENT_ROUTE_16_SNORLAX,          ROUTE_16,                    Pokeflute_Snorlax_Str
	specialencounter VOLTORB,   EVENT_POWER_PLANT_VOLTORB_1,     POWER_PLANT,                 Trap1_Voltorb_Str
	specialencounter VOLTORB,   EVENT_POWER_PLANT_VOLTORB_2,     POWER_PLANT,                 Trap2_Voltorb_Str
	specialencounter VOLTORB,   EVENT_POWER_PLANT_VOLTORB_3,     POWER_PLANT,                 Trap3_Voltorb_Str
	specialencounter VOLTORB,   EVENT_POWER_PLANT_VOLTORB_4,     POWER_PLANT,                 Trap4_Voltorb_Str
	specialencounter VOLTORB,   EVENT_POWER_PLANT_VOLTORB_5,     POWER_PLANT,                 Trap5_Voltorb_Str
	specialencounter VOLTORB,   EVENT_POWER_PLANT_VOLTORB_6,     POWER_PLANT,                 Shiny_Voltorb_Str
	specialencounter ELECTRODE, EVENT_POWER_PLANT_ELECTRODE_1,   POWER_PLANT,                 Trap1_Electrode_Str
	specialencounter ELECTRODE, EVENT_POWER_PLANT_ELECTRODE_2,   POWER_PLANT,                 Trap2_Electrode_Str
	specialencounter SUDOWOODO, EVENT_FOUGHT_SUDOWOODO,          ROUTE_36,                    Squirtbottle_Sudowoodo_Str
	specialencounter MAGIKARP,  EVENT_DEFEATED_GOLD_MAGIKARP,    LAKE_OF_RAGE,                Shiny_Magikarp_Str
	specialencounter SUICUNE,   EVENT_FOUGHT_SUICUNE,            TIN_TOWER_1F,                ClearBell_Suicune_Str
	specialencounter LUGIA,     EVENT_FOUGHT_LUGIA,              WHIRL_ISLAND_LUGIA_CHAMBER,  SilverWing_Lugia_Str
	specialencounter HO_OH,     EVENT_FOUGHT_HO_OH,              TIN_TOWER_ROOF,              RainbowWing_HoOh_Str
	specialencounter CELEBI,    EVENT_PUT_GS_BALL_IN_SHRINE,     ILEX_FOREST,                 GSBall_Celebi_Str
	specialencounter ARTICUNO,  EVENT_FOUGHT_ARTICUNO,           SEAFOAM_ISLANDS_B4F,         Legendary_Bird_Str
	specialencounter ZAPDOS,    EVENT_FOUGHT_ZAPDOS,             POWER_PLANT,                 Legendary_Bird_Str
	specialencounter MOLTRES,   EVENT_FOUGHT_MOLTRES,            VICTORY_ROAD_2F,             Legendary_Bird_Str
	specialencounter MEWTWO,    EVENT_FOUGHT_MEWTWO,             CERULEAN_CAVE_B1F,           Cerulean_Mewtwo_Str
	specialencounter MEW,       EVENT_FOUND_MEW,                 VERMILION_PORT,              Mystery_Mew_Str
	specialencounter MISSINGNO, 0,                               CINNABAR_ISLAND,             Cinnabar_Missingno_Str
	db -1

Friday_Lapras_Str:
	db "WEEKENDS"
	next "LV.20@"

Pokeflute_Snorlax_Str:
	db "#FLUTE"
	next "LV.30@"

Route11_Snorlax_Str:
	db "#FLUTE"
	next "LV.50@"

Trap1_Voltorb_Str:
Trap2_Voltorb_Str:
Trap3_Voltorb_Str:
Trap4_Voltorb_Str:
Trap5_Voltorb_Str:
	db "AN ITEM?"
	next "LV.29@"

Shiny_Voltorb_Str:
	db "A TM?"
	next "LV.29@"

Trap1_Electrode_Str:
Trap2_Electrode_Str:
	db "AN ITEM?"
	next "LV.30@"

Squirtbottle_Sudowoodo_Str:
	db "USE SQUIRTBOTTLE"
	next "LV.40@"

Shiny_Magikarp_Str:
	db "SHINY"
	next "LV.20@"

ClearBell_Suicune_Str:
	db "CLEAR BELL"
	next "LV.40@"

SilverWing_Lugia_Str:
	db "SILVER WING"
	next "LV.60@"

RainbowWing_HoOh_Str:
	db "RAINBOW WING"
	next "LV.60@"

GSBall_Celebi_Str:
	db "GS BALL"
	next "LV.30@"

Legendary_Bird_Str:
	db "LEGENDARY BIRD"
	next "LV.50@"

Cerulean_Mewtwo_Str:
	db "POST-LEAGUE"
	next "LV.70@"

Mystery_Mew_Str:
	db "MYSTERIOUS"
	next "LV.50@"

Cinnabar_Missingno_Str:
	db "EAST COAST"
	next "LV.30@"


GiftMons::
	table_width 7
	specialencounter HITMONLEE,  EVENT_GOT_HITMONLEE_FROM_DOJO,          FIGHTING_DOJO,               Dojo_Hitmonlee_Str
	specialencounter HITMONCHAN, EVENT_GOT_HITMONCHAN_FROM_DOJO,         FIGHTING_DOJO,               Dojo_Hitmonchan_Str
	specialencounter HITMONTOP,  EVENT_GOT_POKEMON_FROM_DOJO_2,          FIGHTING_DOJO,               Dojo_Hitmontop_Str
	specialencounter LAPRAS,     EVENT_GOT_LAPRAS_FROM_SILPH_CO,         SILPH_CO_7F,                 Silph_Lapras_Str
	specialencounter MAGIKARP,   EVENT_BOUGHT_MAGIKARP,                  MOUNT_MOON_POKECENTER_1F,    Magikarp_Salesman_Str
	specialencounter DRATINI,    EVENT_GOT_DRATINI,                      DRAGON_SHRINE,               Extremespeed_Dratini_Str
	specialencounter EEVEE,      EVENT_GOT_EEVEE_FROM_CELADON_MANSION,   CELADON_MANSION_ROOF_HOUSE,  Bills_Eevee_Str
	specialencounter HITMONTOP,  EVENT_GOT_HITMONTOP_FROM_KIYO,          MOUNT_MORTAR_B1F,            Kiyo_Hitmontop_Str
	specialencounter AERODACTYL, 0,                                      CINNABAR_LAB_FOSSIL_ROOM,    Old_Amber_Str
	specialencounter KABUTO,     0,                                      CINNABAR_LAB_FOSSIL_ROOM,    Dome_Fossil_Str
	specialencounter OMANYTE,    0,                                      CINNABAR_LAB_FOSSIL_ROOM,    Helix_Fossil_Str
	db -1

Dojo_Hitmonlee_Str:
Dojo_Hitmonchan_Str:
Dojo_Hitmontop_Str:
	db "FIGHTING DOJO"
	next "LV.30@"

Silph_Lapras_Str:
	db "SILPH CO. 7F"
	next "LV.25@"

Magikarp_Salesman_Str:
	db "SALESMAN ¥500"
	next "LV.5@"

Extremespeed_Dratini_Str:
	db "EXTREMESPEED"
	next "LV.15@"

Bills_Eevee_Str:
	db "GIFT"
	next "LV.10@"

Kiyo_Hitmontop_Str:
	db "KARATE KING"
	next "LV.50@"

Old_Amber_Str:
	db "OLD AMBER"
	next "LV.30@"

Dome_Fossil_Str:
	db "DOME FOSSIL"
	next "LV.30@"

Helix_Fossil_Str:
	db "HELIX FOSSIL"
	next "LV.30@"
