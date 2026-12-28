Special::
; Run script special de.
	ld hl, SpecialsPointers
	add hl, de
	add hl, de
	add hl, de
	ld b, [hl]
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, b
	rst FarCall
	ret

INCLUDE "data/events/special_pointers.asm"

;UnusedDummySpecial:
;	ret

SetPlayerPalette:
	ld a, [wScriptVar]
	ld d, a
	farcall _SetPlayerPalette
	ret

GameCornerPrizeMonCheckDex:
	ld a, [wScriptVar]
	dec a
	call CheckCaughtMon
	ret nz
	ld a, [wScriptVar]
	dec a
	call SetSeenAndCaughtMon
	call FadeToMenu
	ld a, [wScriptVar]
	ld [wNamedObjectIndex], a
	farcall NewPokedexEntry
	call ExitAllMenus
	ret

ShowPokedexEntry: ; silvermirror+
	ld a, [wScriptVar]
	dec a
	call SetSeenMon
	call FadeToMenu
	ld a, [wScriptVar]
	ld [wNamedObjectIndex], a
	farcall NewPokedexEntry
	call ExitAllMenus
	ret

SilentSetSeenMon:
	ld a, [wScriptVar]
	dec a
	call SetSeenMon
	ret

FindPartyMonAboveLevel:
	ld a, [wScriptVar]
	ld b, a
	farcall _FindPartyMonAboveLevel
	jr z, FoundNone
	jr FoundOne

FindPartyMonAtLeastThatHappy:
	ld a, [wScriptVar]
	ld b, a
	farcall _FindPartyMonAtLeastThatHappy
	jr z, FoundNone
	jr FoundOne

FindPartyMonThatSpecies:
	ld a, [wScriptVar]
	ld b, a
	farcall _FindPartyMonThatSpecies
	jr z, FoundNone
	jr FoundOne

FindPartyMonThatSpeciesYourTrainerID:
	ld a, [wScriptVar]
	ld b, a
	farcall _FindPartyMonThatSpeciesYourTrainerID
	jr z, FoundNone
	jr FoundOne

FoundOne:
	ld a, TRUE
	ld [wScriptVar], a
	ret

FoundNone:
	xor a
	ld [wScriptVar], a
	ret

NameRival:
	ld b, NAME_RIVAL
	ld de, wRivalName
	farcall _NamingScreen
	ld hl, wRivalName
	ld de, .DefaultName
	call InitName
	ret

.DefaultName:
	db "BLUE@"

NameRater:
	farcall _NameRater
	ret

OverworldTownMap:
	call FadeToMenu
	farcall _TownMap
	call ExitAllMenus
	ret

UnownPrinter:
	call FadeToMenu
	farcall _UnownPrinter
	call ExitAllMenus
	ret

DisplayLinkRecord:
	call FadeToMenu
	farcall _DisplayLinkRecord
	call ExitAllMenus
	ret

PlayersHousePC:
	xor a
	ld [wScriptVar], a
	farcall _PlayersHousePC
	ld a, c
	ld [wScriptVar], a
	ret

CheckMysteryGift:
	ld a, BANK(sMysteryGiftItem)
	call OpenSRAM
	ld a, [sMysteryGiftItem]
	and a
	jr z, .no
	inc a

.no
	ld [wScriptVar], a
	call CloseSRAM
	ret

GetMysteryGiftItem:
	ld a, BANK(sMysteryGiftItem)
	call OpenSRAM
	ld a, [sMysteryGiftItem]
	and a
	jr z, .no_room
	ld [wCurItem], a
	ld a, 1
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call ReceiveItem
	jr nc, .no_room

	; Advance 5-item queue: shift bytes 1..4 -> 0..3 and clear byte 4
	ld hl, sDailyMysteryGiftPartnerIDs + 1
	ld de, sDailyMysteryGiftPartnerIDs
	ld bc, 4
	call CopyBytes
	xor a
	ld [sDailyMysteryGiftPartnerIDs + 4], a

	; Set next queued item (or 0 if all 5 picked up) into sMysteryGiftItem
	ld a, [sDailyMysteryGiftPartnerIDs]
	ld [sMysteryGiftItem], a
	ld [sBackupMysteryGiftItem], a
	call CloseSRAM
	ld a, [wCurItem]
	ld [wNamedObjectIndex], a
	call GetItemName
	ld hl, .ReceiveItemText
	call PrintText
	ld a, TRUE
	ld [wScriptVar], a
	ret

.no_room
	call CloseSRAM
	xor a
	ld [wScriptVar], a
	ret

.ReceiveItemText:
	text_far _ReceiveItemText
	text_end

;FOR DEBUGGING MYSTERY GIFT
ResetMysteryGiftLimitForTesting::
	ld a, BANK(sNumDailyMysteryGiftPartnerIDs)
	call OpenSRAM
	xor a
	ld [sNumDailyMysteryGiftPartnerIDs], a
	jp CloseSRAM
;END FOR DEBUGGING MYSTERY GIFT

BugContestJudging:
	farcall _BugContestJudging
	ld a, b
	ld [wScriptVar], a
	ret

MapRadio:
	ld a, [wScriptVar]
	ld e, a
	farcall PlayRadio
	ret

UnownPuzzle:
	call FadeToMenu
	farcall _UnownPuzzle
	ld a, [wSolvedUnownPuzzle]
	ld [wScriptVar], a
	call ExitAllMenus
	ret

SlotMachine:
	call CheckCoinsAndCoinCase
	ret c
	ld a, BANK(_SlotMachine)
	ld hl, _SlotMachine
	call StartGameCornerGame
	ret

CardFlip:
	call CheckCoinsAndCoinCase
	ret c
	ld a, BANK(_CardFlip)
	ld hl, _CardFlip
	call StartGameCornerGame
	ret

;UnusedMemoryGame:
;	call CheckCoinsAndCoinCase
;	ret c
;	ld a, BANK(_MemoryGame)
;	ld hl, _MemoryGame
;	call StartGameCornerGame
;	ret

StartGameCornerGame:
	call FarQueueScript
	call FadeToMenu
	ld hl, wQueuedScriptBank
	ld a, [hli]
	push af
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	rst FarCall
	call ExitAllMenus
	ret

CheckCoinsAndCoinCase:
	ld hl, wCoins
	ld a, [hli]
	or [hl]
	jr z, .no_coins
	ld a, COIN_CASE
	ld [wCurItem], a
	ld hl, wNumItems
	call CheckItem
	jr nc, .no_coin_case
	and a
	ret

.no_coins
	ld hl, .NoCoinsText
	jr .print

.no_coin_case
	ld hl, .NoCoinCaseText

.print
	call PrintText
	scf
	ret

.NoCoinsText:
	text_far _NoCoinsText
	text_end

.NoCoinCaseText:
	text_far _NoCoinCaseText
	text_end

ClearBGPalettesBufferScreen:
	call ClearBGPalettes
	call BufferScreen
	ret

ScriptReturnCarry:
	jr c, .carry
	xor a
	ld [wScriptVar], a
	ret
.carry
	ld a, 1
	ld [wScriptVar], a
	ret

UnusedCheckUnusedTwoDayTimer:
	farcall CheckUnusedTwoDayTimer
	ld a, [wUnusedTwoDayTimer]
	ld [wScriptVar], a
	ret

ActivateFishingSwarm:
	ld a, [wScriptVar]
	ld [wFishingSwarmFlag], a
	jr SetSwarmFlag

StoreSwarmMapIndices::
	ld a, d
	ld [wSwarmMapGroup], a
	ld a, e
	ld [wSwarmMapNumber], a

SetSwarmFlag:
	ld hl, wDailyFlags1
	set DAILYFLAGS1_SWARM_F, [hl]
	ld hl, wSwarmFlags
	res SWARMFLAGS_ALT_SWARM_F, [hl]
	ret

StoreSwarmMapIndicesAlternate::
	ld a, d
	ld [wSwarmMapGroup], a
	ld a, e
	ld [wSwarmMapNumber], a

SetAltSwarmFlag:
	ld hl, wDailyFlags1
	res DAILYFLAGS1_SWARM_F, [hl]
	ld hl, wSwarmFlags
	set SWARMFLAGS_ALT_SWARM_F, [hl]
	ret

CheckSwarmFlag::
	ld hl, wDailyFlags1
	bit DAILYFLAGS1_SWARM_F, [hl]
	jr z, .clear_swarm
	xor a
	ld [wScriptVar], a
	ret

.clear_swarm
	ld a, 1
	ld [wScriptVar], a
	xor a
	ld [wFishingSwarmFlag], a
	ld [wSwarmMapGroup], a
	ld [wSwarmMapNumber], a
	ret

CheckPokerus:
; Check if a monster in your party has Pokerus
	farcall _CheckPokerus
	jp ScriptReturnCarry

ResetLuckyNumberShowFlag:
	farcall LoadOrRegenerateLuckyIDNumber
	ret

CheckLuckyNumberShowFlag:
	ld hl, wLuckyNumberShowFlag
	bit LUCKYNUMBERSHOW_GAME_OVER_F, [hl]
	ret

SnorlaxAwake:
; Check if the Poké Flute channel is playing, and if the player is standing
; next to Snorlax.

; outputs:
; wScriptVar is 1 if the conditions are met, otherwise 0.

; check background music
	ld a, [wMapMusic]
	cp MUSIC_POKE_FLUTE_CHANNEL
	jr nz, .nope

;	ld a, [wXCoord]
;	ld b, a
;	ld a, [wYCoord]
;	ld c, a
;
;	ld hl, .ProximityCoords
;.loop
;	ld a, [hli]
;	cp -1
;	jr z, .nope
;	cp b
;	jr nz, .nextcoord
;	ld a, [hli]
;	cp c
;	jr nz, .loop

	ld a, TRUE
	jr .done

;.nextcoord
;	inc hl
;	jr .loop

.nope
	xor a
.done
	ld [wScriptVar], a
	ret

;.ProximityCoords:
;	;   x,  y
;	db  7,  6 ; left
;	db  7,  7 ; left
;	db 10,  6 ; right
;	db 10,  7 ; right
;;respawn
;	db 50, 11 ; left
;	db 50, 12 ; left
;	db 53, 11 ; right
;	db 53, 12 ; right
;	db 51, 13 ; down
;	db 52, 13 ; down
;	db -1

PlayCurMonCry:
	ld a, [wCurPartySpecies]
	jp PlayMonCry

GameboyCheck:
	ldh a, [hCGB]
	and a
	jr nz, .cgb
	ldh a, [hSGB]
	and a
	jr nz, .sgb
; gb
	xor a ; GBCHECK_GB
	jr .done

.sgb
	ld a, GBCHECK_SGB
	jr .done

.cgb
	ld a, GBCHECK_CGB
.done
	ld [wScriptVar], a
	ret

FadeOutMusic:
	ld a, LOW(MUSIC_NONE)
	ld [wMusicFadeID], a
	ld a, HIGH(MUSIC_NONE)
	ld [wMusicFadeID + 1], a
	ld a, $2
	ld [wMusicFade], a
	ret

Diploma:
	call FadeToMenu
	farcall _Diploma
	call ExitAllMenus
	ret

PrintDiploma:
	call FadeToMenu
	farcall _PrintDiploma
	call ExitAllMenus
	ret

TrainerHouse:
	ld a, BANK(sMysteryGiftTrainerHouseFlag)
	call OpenSRAM
	ld a, [sMysteryGiftTrainerHouseFlag]
	ld [wScriptVar], a
	jp CloseSRAM

RespawnOneOffs:
; Set CHECK_FLAG once to be used multiple times
	ld b, CHECK_FLAG

;silvermirror- respawn SUDOWOODO regardless
;	ld de, ENGINE_PLAYER_CAUGHT_SUDOWOODO
;	farcall EngineFlagAction
;	jr nz, .CaughtSudowoodo
	eventflagreset EVENT_ROUTE_36_SUDOWOODO
;.CaughtSudowoodo

	ld de, ENGINE_PLAYER_CAUGHT_MAGIKARP
	farcall EngineFlagAction
	jr nz, .CaughtMagikarp
	eventflagreset EVENT_LAKE_OF_RAGE_GOLD_MAGIKARP
.CaughtMagikarp

	ld de, ENGINE_PLAYER_WOKE_BOTH_SNORLAX
	farcall EngineFlagAction
	jr z, .DontRespawnSnorlax
	eventflagreset EVENT_ROUTE_11_SNORLAX_RESPAWN
.DontRespawnSnorlax

	ld de, ENGINE_PLAYER_CAUGHT_ARTICUNO
	farcall EngineFlagAction
	jr nz, .CaughtArticuno
	eventflagreset EVENT_ARTICUNO_APPEAR
.CaughtArticuno

	ld de, ENGINE_PLAYER_CAUGHT_ZAPDOS
	farcall EngineFlagAction
	jr nz, .CaughtZapdos
	eventflagreset EVENT_ZAPDOS_APPEAR
.CaughtZapdos

	ld de, ENGINE_PLAYER_CAUGHT_MOLTRES
	farcall EngineFlagAction
	jr nz, .CaughtMoltres
	eventflagreset EVENT_MOLTRES_APPEAR
.CaughtMoltres

	ld de, ENGINE_PLAYER_CAUGHT_MEWTWO
	farcall EngineFlagAction
	jr nz, .CaughtMewtwo
	eventflagreset EVENT_MEWTWO_APPEAR
.CaughtMewtwo

;	ld de, ENGINE_PLAYER_CAUGHT_MEW
;	farcall EngineFlagAction
;	jr nz, .CaughtMew
;	eventflagreset EVENT_FOUGHT_MEW
;.CaughtMew
	ld de, EVENT_FOUND_MEW
	call EventFlagAction
	jr z, .MewNoRespawn

	ld de, ENGINE_PLAYER_CAUGHT_MEW
	farcall EngineFlagAction
	jr nz, .MewNoRespawn
	ld hl, wRoamMon4Species
	ld a, [hl]
	and a
	call z, RespawnRoamingMew
.MewNoRespawn

	ld de, EVENT_RELEASED_THE_BEASTS
	call EventFlagAction
	jr z, .SuicuneNoRespawn

	ld de, ENGINE_PLAYER_CAUGHT_RAIKOU
	farcall EngineFlagAction
	jr nz, .RaikouNoRespawn
	ld hl, wRoamMon1Species
	ld a, [hl]
	and a
	call z, RespawnRoamingRaikou
.RaikouNoRespawn

	ld de, ENGINE_PLAYER_CAUGHT_ENTEI
	farcall EngineFlagAction
	jr nz, .EnteiNoRespawn
	ld hl, wRoamMon2Species
	ld a, [hl]
	and a
	call z, RespawnRoamingEntei
.EnteiNoRespawn

;	ld de, ENGINE_PLAYER_CAUGHT_SUICUNE
;	farcall EngineFlagAction
;	jr nz, .CaughtOrNeverFoughtSuicune
;	eventflagreset EVENT_TIN_TOWER_1F_SUICUNE
;.CaughtOrNeverFoughtSuicune
	ld de, ENGINE_PLAYER_CAUGHT_SUICUNE
	farcall EngineFlagAction
	jr nz, .SuicuneNoRespawn
	ld hl, wRoamMon3Species
	ld a, [hl]
	and a
	call z, RespawnRoamingSuicune
.SuicuneNoRespawn

	ld de, ENGINE_PLAYER_CAUGHT_LUGIA
	farcall EngineFlagAction
	jr nz, .CaughtLugia
	eventflagreset EVENT_WHIRL_ISLAND_LUGIA_CHAMBER_LUGIA
	eventflagreset EVENT_FOUGHT_LUGIA
.CaughtLugia

	ld de, ENGINE_PLAYER_CAUGHT_HO_OH
	farcall EngineFlagAction
;	ret nz
	jr nz, .CaughtHooh
	eventflagreset EVENT_TIN_TOWER_ROOF_HO_OH
	eventflagreset EVENT_FOUGHT_HO_OH
	ret

.CaughtHooh
	eventflagreset EVENT_TIN_TOWER_ROOF_SACRED_ASH
	ret

RespawnRoamingRaikou:
	ld a, RAIKOU
	ld [wRoamMon1Species], a
	ld a, 50
	ld [wRoamMon1Level], a
	ld a, GROUP_ROUTE_42
	ld [wRoamMon1MapGroup], a
	ld a, MAP_ROUTE_42
	ld [wRoamMon1MapNumber], a
	xor a ; generate new stats
	ld [wRoamMon1HP], a
	ret

RespawnRoamingEntei:
	ld a, ENTEI
	ld [wRoamMon2Species], a
	ld a, 50
	ld [wRoamMon2Level], a
	ld a, GROUP_ROUTE_37
	ld [wRoamMon2MapGroup], a
	ld a, MAP_ROUTE_37
	ld [wRoamMon2MapNumber], a
	xor a ; generate new stats
	ld [wRoamMon2HP], a
	ret

RespawnRoamingSuicune:
	ld a, SUICUNE
	ld [wRoamMon3Species], a
	ld a, 50
	ld [wRoamMon3Level], a
	ld a, GROUP_ROUTE_38
	ld [wRoamMon3MapGroup], a
	ld a, MAP_ROUTE_38
	ld [wRoamMon3MapNumber], a
	xor a ; generate new stats
	ld [wRoamMon3HP], a
	ret

RespawnRoamingMew:
	ld a, MEW
	ld [wRoamMon4Species], a
	ld a, 20
	ld [wRoamMon4Level], a
	ld a, GROUP_ROUTE_6
	ld [wRoamMon4MapGroup], a
	ld a, MAP_ROUTE_6
	ld [wRoamMon4MapNumber], a
	xor a ; generate new stats
	ld [wRoamMon4HP], a
	ret

MrPsychic:
	farcall MrPsychicMemoryReader
	ret
	
GetHiddenPowerTypeToBuffer4:
	; GetHiddenPowerType uses [wCurPartyMon] and returns type ID 1..16 (skipping Normal) in a
	farcall GetHiddenPowerType ; returns type ID 1..16 in e (and a)
	ld a, e
	dec a ; convert 1..16 -> 0..15 index into .HiddenPowerTypeNames
	; Look up pointer to type name string
	ld hl, .HiddenPowerTypeNames
	ld e, a
	ld d, 0
	add hl, de
	add hl, de         ; 2 bytes per pointer
	ld a, [hli]
	ld h, [hl]
	ld l, a
	; Explicitly copy bytes from hl into wStringBuffer4 until '@'
	ld de, wStringBuffer4
.copyLoop:
	ld a, [hli]
	ld [de], a
	inc de
	cp "@"
	jr nz, .copyLoop
	ret

.HiddenPowerTypeNames:
	dw .Fighting
	dw .Flying
	dw .Poison
	dw .Ground
	dw .Rock
	dw .Bug
	dw .Ghost
	dw .Steel
	dw .Fire
	dw .Water
	dw .Grass
	dw .Electric
	dw .Psychic
	dw .Ice
	dw .Dragon
	dw .Dark

.Fighting: db "FIGHTING@"
.Flying:   db "FLYING@"
.Poison:   db "POISON@"
.Ground:   db "GROUND@"
.Rock:     db "ROCK@"
.Bug:      db "BUG@"
.Ghost:    db "GHOST@"
.Steel:    db "STEEL@"
.Fire:     db "FIRE@"
.Water:    db "WATER@"
.Grass:    db "GRASS@"
.Electric: db "ELECTRIC@"
.Psychic:  db "PSYCHIC@"
.Ice:      db "ICE@"
.Dragon:   db "DRAGON@"
.Dark:     db "DARK@"
	
RevealHiddenPower:
	call GetCurNickname
	call GetHiddenPowerTypeToBuffer4
	ld hl, MeditationHiddenPowerText
	call PrintText
	call WaitButton
	ret

; ----------------------------------------------------
; Text Pointer Maps/Definitions
; ----------------------------------------------------
MrPsychicWhichMonText:
	text_far _MrPsychicWhichMonText
	text_end

MrPsychicReadingText:
	text_far _MrPsychicReadingText
	text_end

MrPsychicPotentialText:
	text_far _MrPsychicPotentialText
	text_end

MrPsychicEVsText:
	text_far _MrPsychicEVsText
	text_end

MrPsychicFinishedReadingText:
	text_far _MrPsychicFinishedReadingText
	text_end

MrPsychicComeAgainText:
	text_far _MrPsychicComeAgainText
	text_end

MrPsychicEggText:
	text_far _MrPsychicEggText
	text_end

MeditationHiddenPowerText:
	text_far _MeditationHiddenPowerText
	text_end

ChangeMonNature::
	; 1. Select a party Pokemon
	ld b, PARTYMENUACTION_CHOOSE_POKEMON
	farcall SelectMonFromParty
	jp c, .canceled

	ld a, [wCurPartySpecies]
	cp EGG
	jp z, .is_egg

	; Save selected party index
	ld a, [wCurPartyMon]
	ld [wScriptVar], a

	; 2. Choose boosted stat (+10%)
	ld hl, .BoostStatText
	call PrintText
	ld hl, .StatMenuHeader
	call LoadMenuHeader
	call VerticalMenu
	call CloseWindow
	jr c, .canceled
	ld a, [wMenuCursorY]
	dec a ; 0=Atk, 1=Def, 2=Spe, 3=SpA, 4=SpD
	ld b, a
	push bc

	; 3. Choose lowered stat (-10%)
	ld hl, .LowerStatText
	call PrintText
	ld hl, .StatMenuHeader
	call LoadMenuHeader
	call VerticalMenu
	call CloseWindow
	pop bc
	jr c, .canceled
	ld a, [wMenuCursorY]
	dec a ; 0=Atk, 1=Def, 2=Spe, 3=SpA, 4=SpD
	ld c, a

	; 4. Compute Nature ID = (b * 5) + c (0..24)
	ld a, b
	add a ; *2
	add a ; *4
	add b ; *5
	add c ; + MinusStat
	ld d, a

	; 5. Write Nature ID into bits 0-4 of MON_PERSONALITY (preserve upper 3 bits)
	ld a, [wScriptVar]
	ld [wCurPartyMon], a
	ld a, MON_PERSONALITY
	call GetPartyParamLocation
	ld a, [hl]
	and %11100000
	or d
	ld [hl], a

	; 6. Load base stats for [wCurPartySpecies] and recalculate party stats
	call GetBaseData

	ld a, [wCurPartyMon]
	ld hl, wPartyMon1Species
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	push hl ; save base pointer of wPartyMonX

	ld bc, MON_LEVEL
	add hl, bc
	ld a, [hl]
	ld [wCurPartyLevel], a

	pop de
	push de
	ld hl, MON_MAXHP
	add hl, de
	ld d, h
	ld e, l ; de = MON_MAXHP

	pop hl
	ld bc, MON_EVS - 1
	add hl, bc ; hl = MON_EVS - 1

	ld b, TRUE ; include EVs
	farcall CalcMonStats

	; 7. Load Pokemon nickname into wStringBuffer1 for confirmation text
	ld a, [wCurPartyMon]
	ld hl, wPartyMonNicknames
	call GetNickname

	ld a, 1 ; Success
	ld [wScriptVar], a
	ret

.is_egg
	ld a, 2 ; Egg
	ld [wScriptVar], a
	ret

.canceled
	xor a ; Canceled
	ld [wScriptVar], a
	ret

.StatMenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 0, 0, 10, 11
	dw .StatMenuData
	db 1

.StatMenuData:
	db STATICMENU_CURSOR
	db 5
	db "ATTACK@"
	db "DEFENSE@"
	db "SPEED@"
	db "SP.ATK@"
	db "SP.DEF@"

.BoostStatText:
	text "Which stat should"
	line "be raised?"
	done

.LowerStatText:
	text "Which stat should"
	line "be lowered?"
	done
