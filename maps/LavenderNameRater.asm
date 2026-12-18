	object_const_def
	const LAVENDERNAMERATER_NAME_RATER
	const LAVENDERNAMERATER_NATURE_CHANGER

LavenderNameRater_MapScripts:
	def_scene_scripts

	def_callbacks

LavenderNameRaterNoopScene:
	end

LavenderNameRater:
	faceplayer
	opentext
	special NameRater
	waitbutton
	closetext
	end

LavenderNatureChanger:
	faceplayer
	opentext
	writetext .IntroText
	yesorno
	iffalse .Declined
	special ChangeMonNature
	ifequal 0, .Declined
	ifequal 2, .IsEgg
	playsound SFX_DEX_FANFARE_50_79
	writetext .ChangedText
	waitbutton
	closetext
	end

.Declined:
	writetext .DeclinedText
	waitbutton
	closetext
	end

.IsEgg:
	writetext .EggText
	waitbutton
	closetext
	end

.IntroText:
	text "I study the inner"
	line "nature of #MON."

	para "Want me to guide"
	line "a #MON's nature?"
	done

.ChangedText:
	text_ram wStringBuffer1
	text "'s nature"
	line "has changed!"
	done

.DeclinedText:
	text "Come back anytime"
	line "you want a change."
	done

.EggText:
	text "An EGG hasn't"
	line "hatched yet!"
	done

LavenderNameRaterDifficultBookshelf:
	jumpstd DifficultBookshelfScript

LavenderNameRater_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  2,  7, LAVENDER_TOWN, 4
	warp_event  3,  7, LAVENDER_TOWN, 4

	def_coord_events

	def_bg_events
	bg_event 0, 1, BGEVENT_READ, LavenderNameRaterDifficultBookshelf
	bg_event 1, 1, BGEVENT_READ, LavenderNameRaterDifficultBookshelf

	def_object_events
	object_event  2,  3, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, LavenderNameRater, -1
	object_event  5,  3, SPRITE_GRANNY, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, LavenderNatureChanger, -1
