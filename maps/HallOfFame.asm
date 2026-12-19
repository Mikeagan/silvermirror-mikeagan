	object_const_def
	const HALLOFFAME_OAK
	const HALLOFFAME_LANCE

HallOfFame_MapScripts:
	def_scene_scripts
	scene_script HallOfFameEnterScene, SCENE_HALLOFFAME_ENTER
	scene_script HallOfFameLanceScene, SCENE_HALLOFFAME_LANCE
	scene_script HallOfFameNoopScene,  SCENE_HALLOFFAME_NOOP

	def_callbacks

HallOfFameEnterScene:
	sdefer HallOfFameEnterScript
	end

HallOfFameLanceScene:
	sdefer HallOfFameLanceScript
	end

HallOfFameNoopScene:
	end

HallOfFameEnterScript:
	follow HALLOFFAME_OAK, PLAYER
	applymovement HALLOFFAME_OAK, HallOfFame_WalkUpWithOak
	stopfollow
	turnobject HALLOFFAME_OAK, LEFT
	turnobject PLAYER, RIGHT
	opentext
	writetext HallOfFame_OakText
	waitbutton
	closetext
	turnobject HALLOFFAME_OAK, UP
	setevent EVENT_BEAT_ELITE_FOUR
	sjump HallOfFameInductionScript

HallOfFameLanceScript:
	follow HALLOFFAME_LANCE, PLAYER
	applymovement HALLOFFAME_LANCE, HallOfFame_WalkUpWithOak
	stopfollow
	turnobject HALLOFFAME_LANCE, UP
	checkevent EVENT_OPENED_MT_SILVER
	iffalse HallOfFameInductionScript
	setevent EVENT_BEAT_ELITE_FOUR_REMATCH
	; fallthrough

HallOfFameInductionScript:
	applymovement PLAYER, HallOfFame_SlowlyApproachMachine
	setscene SCENE_HALLOFFAME_NOOP
	pause 15
	setval HEALMACHINE_HALL_OF_FAME
	special HealMachineAnim
	setevent EVENT_INDIGO_POKECENTER_GYM_GUIDE
	clearevent EVENT_KANTO_LEADER_REMATCHES
;	clearevent EVENT_OAK_IN_MT_SILVER
	special RespawnOneOffs
	special HealParty
	scall HallOfFameCheckTrophyRewardsScript
	checkevent EVENT_GOT_SS_TICKET_FROM_OAK
	iftrue .SkipPhoneCall
	specialphonecall SPECIALCALL_SSTICKET
	setmapscene VERMILION_CITY, SCENE_VERMILIONCITY_SSAQUA_FIRST_TIME
	setmapscene PALLET_TOWN, SCENE_PALLETTOWN_REMATCH_NOTIFY
.SkipPhoneCall:
	halloffame
	end

HallOfFameCheckTrophyRewardsScript:
	readvar VAR_BADGES
	ifless 8, .Done
	; Check Silver Trophy (8+ badges)
	checkevent EVENT_DECO_SILVER_TROPHY
	iftrue .CheckGoldTrophy
	checkitem NORMAL_BOX
	iftrue .CheckGoldTrophy
	setval NORMAL_BOX
	callasm .CheckPCItem
	iftrue .CheckGoldTrophy
	opentext
	writetext HallOfFame_SilverTrophyGiftText
	promptbutton
	verbosegiveitem NORMAL_BOX
	closetext
.CheckGoldTrophy:
	readvar VAR_BADGES
	ifless 16, .Done
	checkevent EVENT_DECO_GOLD_TROPHY
	iftrue .Done
	checkitem GORGEOUS_BOX
	iftrue .Done
	setval GORGEOUS_BOX
	callasm .CheckPCItem
	iftrue .Done
	opentext
	writetext HallOfFame_GoldTrophyGiftText
	promptbutton
	verbosegiveitem GORGEOUS_BOX
	closetext
.Done:
	end

.CheckPCItem:
	ld a, [wScriptVar]
	ld b, a
	ld hl, wPCItems
.loop
	ld a, [hli]
	cp -1
	jr z, .not_found
	cp b
	jr z, .found
	inc hl ; skip quantity
	jr .loop
.found
	ld a, TRUE
	ld [wScriptVar], a
	ret
.not_found
	xor a
	ld [wScriptVar], a
	ret

HallOfFame_WalkUpWithOak:
	step UP
	step UP
	step UP
	step UP
	step RIGHT
	step_end

HallOfFame_SlowlyApproachMachine:
	slow_step UP
	step_end

HallOfFame_SilverTrophyGiftText:
	text "To commemorate"
	line "your #MON"
	cont "LEAGUE victory,"

	para "please accept this"
	line "special keepsake"
	cont "for your room!"
	done

HallOfFame_GoldTrophyGiftText:
	text "To honor your"
	line "conquest of all"
	cont "16 GYMS and the"
	roll "#MON LEAGUE,"

	para "please accept this"
	line "grand keepsake"
	cont "for your room!"
	done

HallOfFame_OakText:
	ntag "PROF.OAK:"
	text "Er-hem!"
	line "Congratulations"
	cont "<PLAYER>!"

	para "This is the"
	line "#MON LEAGUE"
	cont "HALL OF FAME!"

	para "#MON LEAGUE"
	line "CHAMPIONs are"
	cont "honored for their"
	roll "achievments here!"

	para "Their #MON are"
	line "also recorded in"
	cont "the HALL OF FAME!"

	para "<PLAYER>! You have"
	line "endeavored hard"
	cont "to become the new"
	roll "LEAGUE CHAMPION!"

	para "Congratulations,"
	line "<PLAYER>, you and"
	cont "your #MON are"
	roll "HALL OF FAMERs!"
	done

HallOfFame_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4,  9, E4_LANCES_ROOM, 3
	warp_event  5,  9, E4_LANCES_ROOM, 4

	def_coord_events

	def_bg_events

	def_object_events
	object_event  4,  8, SPRITE_OAK, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_HALL_OF_FAME_OAK
	object_event  4,  8, SPRITE_LANCE, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_HALL_OF_FAME_LANCE
