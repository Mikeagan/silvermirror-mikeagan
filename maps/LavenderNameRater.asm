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
	writetext .GiveMeWhatText
	loadmenu .PaymentMenuDataHeader
	verticalmenu
	closewindow
	ifequal $1, .GoldLeafChoice
	ifequal $2, .SilverLeafChoice
	sjump .Declined

.GoldLeafChoice:
	getitemname STRING_BUFFER_3, GOLD_LEAF
	checkitem GOLD_LEAF
	iffalse .NoItem
	special ChangeMonNature
	ifequal 0, .Declined
	ifequal 2, .IsEgg
	takeitem GOLD_LEAF
	sjump .ChangedSuccess

.SilverLeafChoice:
	getitemname STRING_BUFFER_3, SILVER_LEAF
	checkitem SILVER_LEAF
	iffalse .NoItem
	special ChangeMonNature
	ifequal 0, .Declined
	ifequal 2, .IsEgg
	takeitem SILVER_LEAF
; fallthrough

.ChangedSuccess:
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

.NoItem:
	writetext .NoItemText
	waitbutton
	closetext
	end

.PaymentMenuDataHeader:
	db $40 ; flags
	db 04, 00 ; start coords
	db 11, 14 ; end coords
	dw .PaymentMenuData
	db 1 ; default option

.PaymentMenuData:
	db $80 ; flags
	db 3 ; items
	db "GOLD LEAF@"
	db "SILVER LEAF@"
	db "CANCEL@"

.IntroText:
	text "I study the inner"
	line "nature of #MON."

	para "Pick a stat to"
	line "boost and one to"
	cont "lower. Choose the"
	cont "same stat twice"
	cont "for a neutral one."

	para "If you bring me a"
	line "GOLD or SILVER"
	cont "LEAF, I can guide"
	cont "a #MON's nature."

	para "Are you"
	line "interested?"
	done

.GiveMeWhatText:
	text "Which leaf will"
	line "you give me?"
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

.NoItemText:
	text "You don't have a"
	line "@"
	text_ram wStringBuffer3
	text "!"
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
	object_event  5,  3, SPRITE_GRANNY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, LavenderNatureChanger, -1
