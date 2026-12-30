	object_const_def

Route11Gate2F_MapScripts:
	def_scene_scripts

	def_callbacks

TradeNPCLucas:
	faceplayer
	opentext
	trade NPC_TRADE_LUCAS
	waitbutton
	closetext
	end

Route11Gate2FOaksAideScript:
	faceplayer
	opentext
	checkevent EVENT_GOT_ITEMFINDER
	iftrue .GotItemfinder
	writetext Route11Gate2FOaksAideAskPokemonText
	yesorno
	iffalse .SaidNo
	readvar VAR_DEXCAUGHT
	getnum STRING_BUFFER_3
	ifless 20, .NotEnough
	writetext Route11Gate2FOaksAideCongratsText
	promptbutton
	verbosegiveitem ITEM_DROPPER
	iffalse .BagFull
	setevent EVENT_GOT_ITEMFINDER
.GotItemfinder
	writetext Route11Gate2FOaksAideItemfinderExplainText
	waitbutton
.BagFull
	closetext
	end

.NotEnough
	writetext Route11Gate2FOaksAideNotEnoughText
	promptbutton
.SaidNo
	writetext Route11Gate2FOaksAideLookForPokemonText
	waitbutton
	closetext
	end

Route11Gate2FOaksAideAskPokemonText:
	ntag "AIDE:"
	text "Hi! Remember me?"
	line "I'm PROF.OAK's AIDE."

	para "If you caught 20"
	line "kinds of #MON,"
	cont "I'm supposed to"
	roll "give you an"
	cont "ITEM DROPPER!"

	para "So, <PLAYER>! Have"
	line "you caught at"
	cont "least 20 kinds of"
	roll "#MON?"
	done

Route11Gate2FOaksAideNotEnoughText:
	ntag "AIDE:"
	text "You have only"
	line "caught @"
	text_ram wStringBuffer3
	text " kinds"
	cont "of #MON."
	done

Route11Gate2FOaksAideLookForPokemonText:
	ntag "AIDE:"
	text "Look for more"
	line "#MON in caves"
	cont "and tall grass!"
	done

Route11Gate2FOaksAideCongratsText:
	ntag "AIDE:"
	text "Great! You have"
	line "caught @"
	text_ram wStringBuffer3
	text " kinds"
	cont "of #MON!"
	
	para "Congratulations!"
	done

Route11Gate2FOaksAideItemfinderExplainText:
	ntag "AIDE:"
	text "Wild #MON often"
	line "hold items or"
	cont "BERRIES."

	para "With the ITEM"
	line "DROPPER in your"
	cont "BAG, defeated wild"
	roll "#MON drop what"
	cont "they're holding!"

	para "You can also use"
	line "it from your BAG"
	cont "to turn it ON/OFF."

	para "If you're looking"
	line "for hidden items,"
	cont "try using a SILPH"
	roll "SCOPE instead!"
	done


Route11Gate2FBinoculars:
	checkevent EVENT_ROUTE_12_SNORLAX
	iftrue .AfterSnorlax
	jumptext Route11Gate2FSnorlaxText

.AfterSnorlax
	opentext
	writetext Route11Gate2FBeautifulViewText
	waitbutton
	closetext
	checkevent EVENT_GOT_WIDE_LENS
	iftrue .End
	jumpstd BinocularsWideLensScript
.End
	end

Route11Gate2FSnorlaxText:
	text "Looked into the"
	line "binoculars."

	para "A big #MON is"
	line "blocking the road!"

	para "The only way to"
	line "get to LAVENDER"
	cont "TOWN from here is"
	roll "by going through"
	cont "ROCK TUNNEL, to"
	roll "the north."
	done

;	para "The only way to"
;	line "get from CERULEAN"
;	cont "CITY to LAVENDER"
;	roll "is by way of the"
;	cont "ROCK TUNNEL."
;	done

Route11Gate2FBeautifulViewText:
	text "Looked into the"
	line "binoculars."

	para "It's a beautiful"
	line "view!"
	done

Route11Gate2F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  6,  7, ROUTE_11_GATE, 5

	def_coord_events

	def_bg_events
	bg_event  2,  2, BGEVENT_UP, Route11Gate2FBinoculars
	bg_event  4,  2, BGEVENT_UP, Route11Gate2FBinoculars

	def_object_events
	object_event  2,  5, SPRITE_SCIENTIST, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Route11Gate2FOaksAideScript, -1
	object_event  5,  2, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TradeNPCLucas, -1
