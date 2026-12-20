; TrainerClassIVs
; 4-byte packed IVs + Gender/Shiny flags (matches MON_IVS layout):
; Byte 0: [Spd IV (5 bits: 7-3)] [Atk IV upper 3 bits (2-0)]
; Byte 1: [Atk IV lower 2 bits (7-6)] [Def IV (5 bits: 5-1)] [HP IV bit 4 (0)]
; Byte 2: [HP IV lower 4 bits (7-4)] [SpA IV upper 4 bits (3-0)]
; Byte 3: [Shiny (bit 7)] [Gender (bit 6: 0=Male, 1=Female)] [SpA IV bit 0 (5)] [SpD IV (5 bits: 4-0)]

MACRO trainer_ivs
	; usage: trainer_ivs hp, atk, def, spd, spa, spd_def, flags
	db ((\4) << 3) | ((\2) >> 2)
	db (((\2) & %11) << 6) | ((\3) << 1) | ((\1) >> 4)
	db (((\1) & %1111) << 4) | ((\5) >> 1)
	db (\7) | (((\5) & 1) << 5) | (\6)
ENDM

DEF TRAINER_MALE   EQU 0
DEF TRAINER_FEMALE EQU (1 << 6)
DEF TRAINER_SHINY  EQU (1 << 7)

TrainerClassIVs:
; entries correspond to trainer classes (see constants/trainer_constants.asm)
	table_width 4, TrainerClassIVs
	;           hp, atk, def, spd, spa, spd, flags
	trainer_ivs 17,  19,  17,  17,  17,  17, TRAINER_MALE   ; FALKNER
	trainer_ivs 17,  19,  17,  17,  17,  17, TRAINER_MALE   ; BUGSY
	trainer_ivs 19,  15,  17,  19,  19,  19, TRAINER_FEMALE ; WHITNEY
	trainer_ivs 17,  19,  17,  17,  17,  17, TRAINER_MALE   ; MORTY
	trainer_ivs 17,  19,  17,  17,  17,  17, TRAINER_MALE   ; CHUCK
	trainer_ivs 19,  15,  17,  19,  19,  19, TRAINER_FEMALE ; JASMINE
	trainer_ivs 17,  19,  17,  17,  17,  17, TRAINER_MALE   ; PRYCE
	trainer_ivs 23,  15,  21,  21,  23,  23, TRAINER_FEMALE ; CLAIR
	trainer_ivs 29,  29,  29,  27,  29,  29, TRAINER_MALE   ; POKEMON_PROF
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; RIVAL1
	trainer_ivs 21,  21,  21,  21,  21,  21, TRAINER_MALE   ; RIVAL2
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; BROCK
	trainer_ivs 19,  15,  17,  19,  19,  19, TRAINER_FEMALE ; MISTY
	trainer_ivs 17,  19,  17,  17,  17,  17, TRAINER_MALE   ; LT_SURGE
	trainer_ivs 19,  15,  17,  19,  19,  19, TRAINER_FEMALE ; ERIKA
	trainer_ivs 17,  19,  17,  23,  17,  17, TRAINER_MALE   ; KOGA
	trainer_ivs 19,  10,  19,  20,  19,  19, TRAINER_FEMALE ; SABRINA (Hidden Power Bug)
	trainer_ivs 17,  19,  17,  17,  17,  17, TRAINER_MALE   ; BLAINE
	trainer_ivs 25,  25,  25,  25,  25,  25, TRAINER_MALE   ; BLUE
	trainer_ivs 25,  25,  25,  25,  25,  25, TRAINER_MALE   ; GIOVANNI
	trainer_ivs 21,  21,  21,  21,  21,  21, TRAINER_MALE   ; ROCKET BOSS
	trainer_ivs 23,  19,  21,  21,  23,  23, TRAINER_FEMALE ; LORELEI
	trainer_ivs 21,  21,  21,  21,  21,  21, TRAINER_MALE   ; BRUNO
	trainer_ivs 23,  19,  21,  21,  23,  23, TRAINER_FEMALE ; AGATHA
	trainer_ivs 25,  25,  25,  25,  25,  25, TRAINER_MALE   ; LANCE
	trainer_ivs 25,  25,  25,  25,  25,  25, TRAINER_MALE   ; CHAMPION
	trainer_ivs 25,  25,  25,  25,  25,  25, TRAINER_MALE   ; CAL
	trainer_ivs 19,  15,  17,  23,  19,  19, TRAINER_FEMALE ; JANINE
	trainer_ivs 17,  17,  15,  15,  17,  17, TRAINER_MALE   ; GRUNTM
	trainer_ivs 15,  15,  17,  17,  15,  15, TRAINER_FEMALE ; GRUNTF
	trainer_ivs 21,  21,  21,  21,  21,  21, TRAINER_MALE   ; EXECUTIVEM
	trainer_ivs 23,  19,  21,  21,  23,  23, TRAINER_FEMALE ; EXECUTIVEF
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; SCIENTIST
	trainer_ivs 17,  17,  15,  15,  17,  17, TRAINER_MALE   ; YOUNGSTER
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; SCHOOLBOY
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; BIRD_KEEPER
	trainer_ivs 15,  15,  17,  19,  15,  15, TRAINER_FEMALE ; LASS
	trainer_ivs 15,  15,  17,  19,  15,  15, TRAINER_FEMALE ; TEACHER
	trainer_ivs 21,  21,  19,  19,  21,  21, TRAINER_MALE   ; COOLTRAINERM
	trainer_ivs 23,  19,  17,  19,  23,  23, TRAINER_FEMALE ; COOLTRAINERF
	trainer_ivs 15,  15,  17,  19,  15,  15, TRAINER_FEMALE ; BEAUTY
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; POKEMANIAC
	trainer_ivs 17,  19,  19,  19,  17,  17, TRAINER_MALE   ; GENTLEMAN
	trainer_ivs 19,  15,  17,  19,  19,  19, TRAINER_FEMALE ; SKIER
	trainer_ivs 17,  17,  15,  15,  17,  17, TRAINER_MALE   ; BUG_CATCHER
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; FISHER
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; SWIMMERM
	trainer_ivs 15,  15,  17,  19,  15,  15, TRAINER_FEMALE ; SWIMMERF
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; SAILOR
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; SUPER_NERD
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; GUITARIST
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; HIKER
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; BIKER
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; BURGLAR
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; FIREBREATHER
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; CYCLIST
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; JUGGLER
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; BLACKBELT_T
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; PSYCHIC_T
	trainer_ivs 15,  15,  17,  17,  15,  15, TRAINER_FEMALE ; PICNICKER
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; CAMPER
	trainer_ivs 17,  19,  17,  17,  17,  17, TRAINER_MALE   ; SAGE
	trainer_ivs 15,  15,  17,  19,  15,  15, TRAINER_FEMALE ; MEDIUM
	trainer_ivs 17,  19,  17,  17,  17,  17, TRAINER_MALE   ; BOARDER
	trainer_ivs 17,  19,  17,  17,  17,  17, TRAINER_MALE   ; POKEFANM
	trainer_ivs 15,  15,  17,  17,  15,  15, TRAINER_FEMALE ; POKEFANF
	trainer_ivs 23,  19,  21,  21,  23,  23, TRAINER_FEMALE ; KIMONO_GIRL
	trainer_ivs 15,  15,  17,  17,  15,  15, TRAINER_FEMALE ; TWINS
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; OFFICER
	trainer_ivs 17,  17,  17,  21,  17,  17, TRAINER_MALE   ; NINJA
	trainer_ivs 17,  21,  17,  21,  17,  17, TRAINER_MALE   ; NINJA
	trainer_ivs 17,  17,  17,  17,  17,  17, TRAINER_MALE   ; COUPLE
	trainer_ivs 21,  21,  19,  19,  21,  21, TRAINER_MALE   ; COOL_DUO
	trainer_ivs 29,  25,  27,  27,  29,  29, TRAINER_MALE   ; RED
	trainer_ivs 27,  27,  27,  27,  27,  27, TRAINER_FEMALE ; GREEN
	assert_table_length NUM_TRAINER_CLASSES - 3 ; exclude AERODACTYLE_FOSSIL, KABUTOPS_FOSSIL, POKEMON_GHOST
