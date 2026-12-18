; Set to 1 to enable VRAM Bank 1 tile dump on the PICS tab; set to 0 for normal release
DEF POKEDEX_PICS_DEBUG EQU 0

; Pokedex_RunJumptable.Jumptable indexes
	const_def
	const DEXSTATE_MAIN_SCR
	const DEXSTATE_UPDATE_MAIN_SCR
	const DEXSTATE_DEX_ENTRY_SCR
	const DEXSTATE_UPDATE_DEX_ENTRY_SCR
	const DEXSTATE_REINIT_DEX_ENTRY_SCR
	const DEXSTATE_SEARCH_SCR
	const DEXSTATE_UPDATE_SEARCH_SCR
	const DEXSTATE_OPTION_SCR
	const DEXSTATE_UPDATE_OPTION_SCR
	const DEXSTATE_SEARCH_RESULTS_SCR
	const DEXSTATE_UPDATE_SEARCH_RESULTS_SCR
	const DEXSTATE_UNOWN_MODE
	const DEXSTATE_UPDATE_UNOWN_MODE
	const DEXSTATE_COLOR_OPTION
	const DEXSTATE_UPDATE_COLOR_OPTION
	const DEXSTATE_EXIT

POKEDEX_SCX EQU 5
EXPORT POKEDEX_SCX

Pokedex:
	ldh a, [hWX]
	ld l, a
	ldh a, [hWY]
	ld h, a
	push hl
	ldh a, [hSCX]
	push af
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	ld a, [wVramState]
	push af
	xor a
	ld [wVramState], a
	ldh a, [hInMenu]
	push af
	ld a, $1
	ldh [hInMenu], a

	xor a
	ldh [hMapAnims], a
	call InitPokedex
	call DelayFrame

.main
	call JoyTextDelay
	ld a, [wJumptableIndex]
	bit 7, a
	jr nz, .exit
	call Pokedex_RunJumptable
	call DelayFrame
	jr .main

.exit
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	call WaitSFX
	call ClearSprites
	ld a, [wCurDexMode]
	ld [wLastDexMode], a

	xor a
	ld [wPokedexShinyToggle], a

	pop af
	ldh [hInMenu], a
	pop af
	ld [wVramState], a
	pop af
	ld [wOptions], a
	pop af
	ldh [hSCX], a
	pop hl
	ld a, l
	ldh [hWX], a
	ld a, h
	ldh [hWY], a
	ret

InitPokedex:
	call ClearBGPalettes
	call ClearSprites
	call ClearTilemap
	call Pokedex_LoadGFX

	ld hl, wPokedexDataStart
	ld bc, wPokedexDataEnd - wPokedexDataStart
	xor a
	call ByteFill

	xor a
	ld [wJumptableIndex], a
	ld [wPrevDexEntryJumptableIndex], a
	ld [wPrevDexEntryBackup], a
	ld [wUnusedPokedexByte], a

	call Pokedex_CheckUnlockedUnownMode

	ld a, [wLastDexMode]
	ld [wCurDexMode], a

	call Pokedex_OrderMonsByMode
	call Pokedex_InitCursorPosition
	call Pokedex_GetLandmark
	farcall DrawDexEntryScreenRightEdge
	call Pokedex_ResetBGMapMode
	ret

Pokedex_CheckUnlockedUnownMode:
	ld a, [wStatusFlags]
	bit STATUSFLAGS_UNOWN_DEX_F, a
	jr nz, .unlocked

	xor a
	ld [wUnlockedUnownMode], a
	ret

.unlocked
	ld a, TRUE
	ld [wUnlockedUnownMode], a
	ret

Pokedex_InitCursorPosition:
	ld hl, wPokedexOrder
	ld a, [wPrevDexEntry]
	and a
	jr z, .done
	cp NUM_POKEMON + 1
	jr nc, .done

	ld b, a
	ld a, [wDexListingEnd]
	cp $8
	jr c, .only_one_page

	sub $7
	ld c, a
.loop1
	ld a, b
	cp [hl]
	jr z, .done
	inc hl
	ld a, [wDexListingScrollOffset]
	inc a
	ld [wDexListingScrollOffset], a
	dec c
	jr nz, .loop1

.only_one_page
	ld c, $7
.loop2
	ld a, b
	cp [hl]
	jr z, .done
	inc hl
	ld a, [wDexListingCursor]
	inc a
	ld [wDexListingCursor], a
	dec c
	jr nz, .loop2

.done
	ret

Pokedex_GetLandmark:
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation

	cp LANDMARK_SPECIAL
	jr nz, .load

	ld a, [wBackupMapGroup]
	ld b, a
	ld a, [wBackupMapNumber]
	ld c, a
	call GetWorldMapLocation

.load
	ld [wDexCurLocation], a
	ret

Pokedex_RunJumptable:
	ld a, [wJumptableIndex]
	ld hl, .Jumptable
	call Pokedex_LoadPointer
	jp hl

.Jumptable:
; entries correspond to DEXSTATE_* constants
	dw Pokedex_InitMainScreen
	dw Pokedex_UpdateMainScreen
	dw Pokedex_InitDexEntryScreen
	dw Pokedex_UpdateDexEntryScreen
	dw Pokedex_ReinitDexEntryScreen
	dw Pokedex_InitSearchScreen
	dw Pokedex_UpdateSearchScreen
	dw Pokedex_InitOptionScreen
	dw Pokedex_UpdateOptionScreen
	dw Pokedex_InitSearchResultsScreen
	dw Pokedex_UpdateSearchResultsScreen
	dw Pokedex_InitUnownMode
	dw Pokedex_UpdateUnownMode
	dw Pokedex_InitColorOption
	dw Pokedex_UpdateColorOption
	dw Pokedex_Exit

Pokedex_IncrementDexPointer:
	ld hl, wJumptableIndex
	inc [hl]
	ret

Pokedex_Exit:
	ld hl, wJumptableIndex
	set 7, [hl]
	ret

Pokedex_InitMainScreen:
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	xor a
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_HEIGHT * SCREEN_WIDTH
	call ByteFill
	farcall DrawPokedexListWindow
	hlcoord 0, 17
	ld de, String_START_SEARCH
	call Pokedex_PlaceString
	ld a, 7
	ld [wDexListingHeight], a
	call Pokedex_PrintListing
	call Pokedex_SetBGMapMode_3ifDMG_4ifCGB
	call Pokedex_ResetBGMapMode
	call Pokedex_DrawMainScreenBG
	call Pokedex_PrintSelectedNumber
	ld a, POKEDEX_SCX
	ldh [hSCX], a

	ld a, [wCurDexMode]
	cp DEXMODE_OLD
	ld a, $4a
	jr z, .okay
	ld a, $47
.okay
	ldh [hWX], a
	xor a
	ldh [hWY], a
	call WaitBGMap

	call Pokedex_ResetBGMapMode
	ld a, -1
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	call Pokedex_UpdateCursorOAM
	farcall DrawPokedexListWindow
	hlcoord 0, 17
	ld de, String_START_SEARCH
	call Pokedex_PlaceString
	ld a, 7
	ld [wDexListingHeight], a
	call Pokedex_PrintListing
	call Pokedex_IncrementDexPointer
	ret

Pokedex_UpdateMainScreen:
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
	jr nz, .b
	ld a, [hl]
	and A_BUTTON
	jr nz, .a
	ld a, [hl]
	and SELECT
	jr nz, .select
	ld a, [hl]
	and START
	jr nz, .start
	call Pokedex_ListingHandleDPadInput
	push af
	call Pokedex_PrintSelectedNumber
	pop af
	ret nc
	call Pokedex_UpdateCursorOAM
	xor a
	ldh [hBGMapMode], a
	call Pokedex_PrintListing
	call Pokedex_SetBGMapMode3
	call Pokedex_ResetBGMapMode
	ret

.a
	call Pokedex_GetSelectedMon
	call Pokedex_CheckSeen
	ret z
	call Pokedex_ClearSelectedNumber
	ld a, DEXSTATE_DEX_ENTRY_SCR
	ld [wJumptableIndex], a
	ld a, DEXSTATE_MAIN_SCR
	ld [wPrevDexEntryJumptableIndex], a
	ret

.select
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_OPTION_SCR
	ld [wJumptableIndex], a
	xor a
	ldh [hSCX], a
	ld a, $a7
	ldh [hWX], a
	call DelayFrame
	ret

.start
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_SEARCH_SCR
	ld [wJumptableIndex], a
	xor a
	ldh [hSCX], a
	ld a, $a7
	ldh [hWX], a
	call DelayFrame
	ret

.b
	ld a, DEXSTATE_EXIT
	ld [wJumptableIndex], a
	ret

Pokedex_InitDexEntryScreen:
	call LowVolume
	xor a ; page 1
	ld [wPokedexStatus], a ; moves machines index
	ld [wPokedexEntryPageNum], a
	ld [wPokedexEntryType], a
	ld [wPokedexEvoStage2], a
	ld [wPokedexEvoStage3], a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	call Pokedex_LoadCurrentFootprint
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_InitArrowCursor
	call Pokedex_GetSelectedMon
	ld [wPrevDexEntry], a
	call Pokedex_DrawFootprint
	call Pokedex_LoadPageNums ; <-- ADD THIS LINE!
	call Pokedex_ClearSelectedNumber
	farcall DisplayDexEntry
	call WaitBGMap
	ld a, $a7
	ldh [hWX], a
	ld a, [wCurPartySpecies]
	call PlayMonCry
	call Pokedex_IncrementDexPointer
	ret

Pokedex_UpdateDexEntryScreen:
	ld de, DexEntryScreen_ArrowCursorData
	call Pokedex_MoveArrowCursor
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
	jp nz, .return_to_prev_screen
	vc_hook print_forbid_5
	ld a, [hl]
	and A_BUTTON
	jp nz, .do_menu_action
	ld a, [hl] ;
	and START ;
	jp nz, .start_pressed;jp nz, Area_Page_map ; .toCry ;
	ld a, [hl]
	and SELECT ;
	call nz, Pokedex_toggle_shininess_Entry
	call Pokedex_NextOrPreviousDexEntry
	ret nc
	call Pokedex_ClearSelectedNumber
	call Pokedex_IncrementDexPointer
	ret

.do_menu_action
	ld a, [wDexArrowCursorPosIndex]
	cp 5 ; PICS tab
	jp nz, .normal_menu_action
	ld a, [wPokedexEntryType]
	cp DEXENTRY_PICS
	jr nz, .normal_menu_action
	call Pokedex_GetSelectedMon
	cp UNOWN
IF POKEDEX_PICS_DEBUG
	jp nz, .cycle_vram_dump
ELSE
	jr nz, .normal_menu_action
ENDC
	ld a, [wPokedexStatus]
	inc a
	cp NUM_UNOWN + 1 ; 27
	jr c, .set_next_unown
	ld a, 1 ; wrap Z -> A
.set_next_unown
	ld [wPokedexStatus], a
	ld [wUnownLetter], a

	; Update active form letter at (7, 9) in-place ("UNOWN A" .. "UNOWN Z")
	dec a ; 0..25
	add "A"
	hlcoord 7, 9
	ld [hl], a

	; Reload frontpic, backpic, and center mini-icon for the new Unown letter
	xor a
	ldh [hBGMapMode], a
	call Pokedex_LoadSelectedMonTiles
	call Pics_Page.LoadSafeBackpic

	call ClearSprites
	callfar ClearSpriteAnims
	ld a, [wStatsScreenFlags]
	push af
	call Pokedex_GetSelectedMon
	ld [wTempSpecies], a
	ld [wTempIconSpecies], a
	xor a
	ld [wCurIcon], a
	ld [wCurIconTile], a
	ld a, 12 ; bottom-right coordinates in Pokedex_InitAnimatedMonIcon
	ld [wStatsScreenFlags], a
	xor a
	ldh [hObjectStructIndex], a
	ld hl, LoadMenuMonIcon
	ld a, BANK(LoadMenuMonIcon)
	ld e, MONICON_UNUSED
	rst FarCall
	call DelayFrame
	pop af
	ld [wStatsScreenFlags], a
	callfar PlaySpriteAnimations
	farcall SetDexMonIconColor_NoShiny

	ld a, 1
	ldh [hBGMapMode], a
	call WaitBGMap2
	ret



IF POKEDEX_PICS_DEBUG
.cycle_vram_dump
	ld a, [wPokedexStatus]
	add $20
	and %11100000
	ld [wPokedexStatus], a
	jp Pics_Page.keep_unown_form
ENDC
	
	
.normal_menu_action
	ld a, [wDexArrowCursorPosIndex]
	ld hl, DexEntryScreen_MenuActionJumptable
	call Pokedex_LoadPointer
	jp hl

.start_pressed
	jp Area_Page_map

.return_to_prev_screen
	ld a, [wLastVolume]
	and a
	jr z, .max_volume
	ld a, MAX_VOLUME
	ld [wLastVolume], a

.max_volume
	call MaxVolume
	call Pokedex_CleanupFromPics
	ld a, DEXSTATE_MAIN_SCR
	ld [wPrevDexEntryJumptableIndex], a
	ld [wJumptableIndex], a
	ret



Pokedex_Page:
	ld a, [wPokedexEntryType]
	push af
	call Pokedex_CleanupFromPics
	pop af
	and a
	jr z, .toggle_lore_page
	xor a
	ld [wPokedexEntryType], a
	ld [wPokedexEntryPageNum], a
	hlcoord 9, 6
	lb bc, 2, 11
	call ClearBox
	hlcoord 1, 9
	lb bc, 7, 18
	call ClearBox
	call Pokedex_GetSelectedMon
	ld [wPrevDexEntry], a
	farcall DisplayDexEntry
	call WaitBGMap
	ret

.toggle_lore_page
	hlcoord 9, 6
	lb bc, 2, 11 ; clears cols 9..19 on rows 6..7 (or use lb bc, 2, 9 to keep cols 18..19)
	call ClearBox
	ld a, [wPokedexEntryPageNum]
	xor 1 ; toggle page 0 <-> 1
	ld [wPokedexEntryPageNum], a
	call Pokedex_GetSelectedMon
	ld [wPrevDexEntry], a
	farcall DisplayDexEntry
	call WaitBGMap
	ret


Pokedex_toggle_shininess_Entry:
	call Pokedex_toggle_shininess1
; refresh palettes
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout

	; add or remove shiny icon
	hlcoord 8, 1
	ld a, [hl]
	cp "<DEX_⁂>"
	jr z, .shinyicon_set
	ld [hl], "<DEX_⁂>"
	jr .done
.shinyicon_set
	ld [hl], " "
.done
	call WaitBGMap

	; Flush VRAM Bank 1 attribute on (13, 0) and (14, 0) for ► CRY on PICS page
;	ld a, [wPokedexEntryType]
;	cp DEXENTRY_PICS
;	jr nz, .not_pics_shiny
;	hlcoord 13, 0, wAttrmap
;	set 3, [hl]
;	inc hl
;	set 3, [hl]
;	ld a, 2
;	ldh [hBGMapMode], a
;	call WaitBGMap2
;	ld a, 1
;	ldh [hBGMapMode], a
;.not_pics_shiny

	call Pokedex_toggle_shininess2
	ret


Pokedex_toggle_shininess_Pics:
	call Pokedex_toggle_shininess1
; refresh palettes
	ld a, SCGB_POKEDEX_PICS
	call Pokedex_GetSGBLayout
	; add or remove shiny icon
	hlcoord 3, 11
	ld a, [hl]
	cp "<DEX_⁂>"
	jr z, .shinyicon_set
	ld [hl], "<DEX_⁂>"
	jr .done
.shinyicon_set
	ld [hl], " "
.done	
	call Pokedex_toggle_shininess2
	ret

Pokedex_toggle_shininess1:
; toggle the current shininess setting
	ld hl, wPokedexShinyToggle
	bit 0, [hl]
	jr z, .set
	; already set, so clear it
	res 0, [hl]
	ret
	; jr .update_palettes
.set ; bit is not set, so set it
	set 0, [hl]
	ret
Pokedex_toggle_shininess2:
; play the selected Pokemon's cry when toggling shininess
	call Pokedex_GetSelectedMon
	call PlayMonCry
	ret

Pokedex_ReinitDexEntryScreen:
; Reinitialize the Pokédex entry screen after changing the selected mon.
	call Pokedex_BlackOutBG
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_LoadCurrentFootprint
	call Pokedex_GetSelectedMon
	ld [wPrevDexEntry], a
	ld a, [wPokedexEntryType]
	cp DEXENTRY_AREA_NONE
	jr c, .not_area
	; find first area entry or none
	xor a
	ld [wPokedexEntryPageNum], a
	ld [wPokedexEntryType], a
	call Area_Page
	jr .cont
.not_area
	ld a, [wPokedexEntryType]
	cp DEXENTRY_PICS
	jr nz, .evo
	xor a
	ld [wPokedexEntryPageNum], a
	call Pics_Page
	jr .cont	
.evo
	ld a, [wPokedexEntryType]
	cp DEXENTRY_EVO
	jr nz, .lore
.evo2
	xor a
	ld [wPokedexEntryPageNum], a
	call Evos_Page
	jr .cont

.lore
	cp DEXENTRY_LORE
	jr nz, .basestats_check
	xor a
	ld [wPokedexEntryPageNum], a
	farcall DisplayDexEntry
	jr .cont
.basestats_check
	; so we can preserve the place for easy swithing when comparing base stats
	; since each mon will have the same number and layout of base stats
	ld a, [wPokedexEntryType]
	cp DEXENTRY_BASESTATS
	jr nz, .moves
	
	; dec page, since it's auto inc'd after printing
	ld a, [wPokedexEntryPageNum]
	dec a
	cp $ff ; were we on the max page? would have page num turned to 0, -1 is $ff
	jr nz, .basestats
	ld a, POKEDEX_STATSPAGE_MAX_PAGE_NUM - 1 ; 3 for vanilla, 4 for EVs.
.basestats
	ld [wPokedexEntryPageNum], a
	farcall DisplayDexMonStats
	jr .cont

; if not lore or base stats, it's moves
.moves
	; for moves, we can have different numbers of pages.
	; but we can at least keep them on the first move page of the category they were in
	; roll back category if page is 0
	; since it auto inc's category and xors page num after printing last page of move category
	ld a, [wPokedexEntryPageNum]
	and a
	jr nz, .moves_done
; .rollbackcategory
	ld a, [wPokedexEntryType]
	dec a ; make sure the order of the consts is right!!!
	ld [wPokedexEntryType], a
	cp DEXENTRY_BASESTATS
	jr nz, .moves_done
	; if a is now DEXENTRY_BASESTATS, we know we were in LVLUP moves category
	; meaning, the last actuall printed category was for the last const, DEXENTRY_MTS 
	ld a, DEXENTRY_MTS
	ld [wPokedexEntryType], a
.moves_done
	xor a
	ld [wPokedexEntryPageNum], a
	ld [wPokedexStatus], a ; moves machines index
	farcall DisplayDexMonMoves
.cont
	call Pokedex_DrawFootprint
	call Pokedex_LoadSelectedMonTiles
	hlcoord 8, 1
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .not_shiny
	ld [hl], "<DEX_⁂>"
	jr .shiny_done
.not_shiny
	ld [hl], " "
.shiny_done
	call WaitBGMap
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout

	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	ld a, [wPokedexEntryType]
	cp DEXENTRY_AREA_NONE
	jr c, .not_area_reinit
	farcall ApplyAreaBlueMoonPalette
.not_area_reinit

	ld a, [wCurPartySpecies]
	call PlayMonCry
	ld hl, wJumptableIndex
	dec [hl]
	ld a, [wLastDexMode]
	cp -2
	jp z, Pokedex_Handle_Reinit_Evo
	ret


Pokedex_Handle_Reinit_Evo:
	ld a, [wCurDexMode]
	ld [wLastDexMode], a
	jp Pokedex_IncrementDexPointer
	ret

DexEntryScreen_ArrowCursorData:
	db D_RIGHT | D_LEFT, 6
	dwcoord 1, 17  ; INFO
	dwcoord 4, 17  ; STAT
	dwcoord 7, 17  ; MOVES
	dwcoord 11, 17 ; AREA
	dwcoord 14, 17 ; EVO
	dwcoord 17, 17 ; PICS

DexEntryScreen_MenuActionJumptable:
	dw Pokedex_Page
	dw BaseStat_Page
	dw Moves_Page
	dw Area_Page
	dw Evos_Page
	dw Pics_Page ; .SpriteAnim

Handle_Button_Banner:
;	hlcoord 2, 0
;	ld a, [hl]
;	cp $41 ; first tile of START > MAP button banner
;	ret nz
; overwrite the button banner
;	ld a, $48 ; SELECT 1
;	ld [hli], a
;	inc a ; $49, SELECT 2
;	ld [hli], a
;	inc a ; $4a, SELECT 3
;	ld [hli], a
;	ld a, $61 ; SHINY 1
;	ld [hli], a
;	inc a ; $62, SHINY 2
;	ld [hli], a
;	ld [hl], $63 ; SHINY 2
	ret

BaseStat_Page:
	call Pokedex_CleanupFromPics
	call Handle_Button_Banner
	call Pokedex_GetSelectedMon
	farcall DisplayDexMonStats
	ret

Moves_Page:
	call Pokedex_CleanupFromPics
	call Handle_Button_Banner
	call Pokedex_GetSelectedMon
	farcall DisplayDexMonMoves
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	ld [wTempSpecies], a
	ld [wTempMonSpecies], a
	ret

Area_Page:
	ld a, [wPokedexEntryType]
	cp DEXENTRY_PICS
	jr z, .from_pics
	cp DEXENTRY_EVO
	jr nz, .not_from_pics
	call ClearSprites
	callfar ClearSpriteAnims
	jr .not_from_pics
.from_pics
	call Pokedex_CleanupFromPics
	call Pokedex_GetSelectedMon
	ld [wTempSpecies], a
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_DrawFootprint
	farcall DisplayDexMonType_CustomGFX
	call Pokedex_LoadSelectedMonTiles
	call WaitBGMap
.not_from_pics
	ld a, [wPrevDexEntryJumptableIndex] ; same ram as wStatsScreenFlags
	push af
	call Pokedex_GetSelectedMon
	ld [wTempSpecies], a
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	xor a
	ldh [hBGMapMode], a
	farcall Pokedex_DetailedArea
	call WaitBGMap
	pop af
	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
	call Pokedex_GetSelectedMon
	ld [wTempSpecies], a
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	ret


Area_Page_map:
	ld a, [wPrevDexEntryJumptableIndex] ; same ram as wStatsScreenFlags
	push af
	call LoadTilemapToTempTilemap
	call Pokedex_BlackOutBG
	xor a
	ldh [hSCX], a
	call DelayFrame
	ld a, $7
	ldh [hWX], a
	ld a, $90
	ldh [hWY], a
	call Pokedex_GetSelectedMon
	ld a, [wDexCurLocation]
	ld e, a
	predef Pokedex_GetArea
	call Pokedex_BlackOutBG
	call DelayFrame
	xor a
	ldh [hBGMapMode], a
	ld a, $90
	ldh [hWY], a
	ld a, POKEDEX_SCX
	ldh [hSCX], a
	call DelayFrame
	call Pokedex_RedisplayDexEntry
	call Pokedex_LoadSelectedMonTiles
	call WaitBGMap
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout

	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	ld a, [wPokedexEntryType]
	cp DEXENTRY_AREA_NONE
	jr c, .not_area_map_return
	farcall ApplyAreaBlueMoonPalette
.not_area_map_return
	
	ld a, [wPokedexEntryType]
	cp DEXENTRY_EVO
	jr nz, .not_evo_map_return
	ld a, [wPokedexEntryPageNum]
	dec a
	ld [wPokedexEntryPageNum], a
	call Evos_Page
.not_evo_map_return
	pop af
	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
	ld a, [wPokedexEntryType]
	cp DEXENTRY_PICS
	jr nz, .not_pics_map_return
	xor a
	ld [wPokedexEntryType], a
	call Pics_Page
.not_pics_map_return
	ret

;	ld a, [wPokedexEntryType]
;	cp DEXENTRY_EVO
;	jr nz, .not_evo_map_return
;	ld a, [wPokedexEntryPageNum]
;	dec a
;	ld [wPokedexEntryPageNum], a
;	call Evos_Page
;.not_evo_map_return
;	pop af
;	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
;	ret

Evos_Page:
	; Clean up if switching from PICS
	ld a, [wPokedexEntryType]
	cp DEXENTRY_PICS
	call z, Pokedex_CleanupFromPics

	; Advance page if already on DEXENTRY_EVO (for multi-branch lines like Eevee)
	ld a, [wPokedexEntryType]
	cp DEXENTRY_EVO
	jr z, .same_tab
	ld a, DEXENTRY_EVO
	ld [wPokedexEntryType], a
	xor a
	ld [wPokedexEntryPageNum], a
	jr .tab_ready
.same_tab
	ld a, [wPokedexEntryPageNum]
	inc a
	ld [wPokedexEntryPageNum], a
.tab_ready
	xor a
	ldh [hBGMapMode], a

	; Clear any leftover sprite animations before redrawing
	call ClearSprites
	callfar ClearSpriteAnims

	; Reload custom VRAM Bank 1 UI tiles ($4e, $50-$51, $60-$76, $7f) in case AREA overwrote them
	call Pokedex_LoadPageNums

	; Draw standard INFO frame & header (frontpic, name, dex #, footprint, type badges, bottom bar)
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_DrawFootprint
	farcall DisplayDexMonType_CustomGFX
	call Pokedex_LoadSelectedMonTiles
	;call Pokedex_ClearSelectedNumber
	
	; Clear the description box (rows 9..15)
	hlcoord 1, 9
	lb bc, 7, 18
	call ClearBox

	; Draw "EVOLUTION / TREE" header in rows 6..7
	hlcoord 9, 6
	ld de, .EvoHeaderLine1
	call PlaceString
	hlcoord 11, 7
	ld de, .EvoHeaderLine2
	call PlaceString
	
	; Build evolution chain in sScratch
	ld a, BANK(sScratch)
	call OpenSRAM
	call .BuildEvoChain
	ld a, [sScratch] ; total entries
	cp 2
	jr nc, .has_evos

	; Single-stage Pokemon: print "DOES NOT EVOLVE."
	call CloseSRAM
	hlcoord 3, 12
	ld de, .DoesNotEvolveText
	call PlaceString
	call Pokedex_GetSelectedMon
	ld [wTempSpecies], a
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	jp .finish_draw

.has_evos
	; Check if wPokedexEntryPageNum * 3 >= total entries; if so, wrap to page 0
	ld a, [wPokedexEntryPageNum]
	ld c, 3
	call SimpleMultiply
	ld d, a ; wPokedexEntryPageNum * 3
	ld a, [sScratch] ; total count
	ld b, a
	ld a, d
	cp b
	jr c, .page_ok
	xor a
	ld [wPokedexEntryPageNum], a
.page_ok

	; Draw "(A) >" prompt at (18, 5) and "P.X" at (18, 7) if total > 3 (matching INFO/STAT/MOVES)
	ld a, [sScratch]
	cp 4
	jr c, .no_page_num
	hlcoord 18, 5
	ld [hl], $6c
	inc hl
	ld [hl], $60
	hlcoord 18, 7
	ld [hl], $61 ; P.
	inc hl
	ld a, [wPokedexEntryPageNum]
	add $62 ; 1, 2, 3...
	ld [hl], a
.no_page_num


	; Render up to 3 entries for the current page
	ld a, [wPokedexEntryPageNum]
	ld c, 3
	call SimpleMultiply
	ld d, a ; starting entry index
	ld e, 0 ; slot 0..2 on screen
.render_loop
	ld a, [sScratch]
	cp d
	jr z, .render_done
	jr c, .render_done
	ld a, e
	cp 3
	jr nc, .render_done

	push de
	call .DrawSingleEvoEntry
	pop de
	inc d
	inc e
	jr .render_loop

.render_done
	call CloseSRAM

	call Pokedex_GetSelectedMon
	ld [wTempSpecies], a
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a

.finish_draw
	; Restore shiny star if active
	hlcoord 8, 1
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .not_shiny
	ld [hl], "<DEX_⁂>"
	jr .shiny_done
.not_shiny
	ld [hl], " "
.shiny_done
	xor a
	ld [wStatsScreenFlags], a
	callfar PlaySpriteAnimations
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	call WaitBGMap
	call Pokedex_ClearSelectedNumber
	ret

.CheckSunMoonAttr:
	ld a, [hl]
	cp $74
	jr z, .set_bank1
	cp $75
	ret nz
.set_bank1
	ld de, wAttrmap - wTilemap
	add hl, de
	set 3, [hl]
	ret

.EvoHeaderLine1:
	db "EVOLUTION@"
.EvoHeaderLine2:
	db "TREE@"
.DoesNotEvolveText:
	db "DOES NOT EVOLVE.@"

; Builds sScratch:
; [sScratch] = count
; [sScratch + 1 + i*4] = species, evo_type (0 = base), param1, param2
.BuildEvoChain:
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	; Walk back up to 2 pre-evolutions to find base stage
	callfar GetPreEvolution
	callfar GetPreEvolution
	ld a, [wCurPartySpecies]
	ld [sScratch + 1], a
	xor a
	ld [sScratch + 2], a
	ld [sScratch + 3], a
	ld [sScratch + 4], a
	ld a, 1
	ld [sScratch], a

	; Append all direct evolutions of the base stage
	ld a, [sScratch + 1]
	call .AppendEvosOfSpecies
	; If base had exactly 1 evolution (linear chain like Bulbasaur -> Ivysaur -> Venusaur),
	; also append evolutions of Stage 2!
	ld a, [sScratch]
	cp 2
	ret nz
	ld a, [sScratch + 5]
	call .AppendEvosOfSpecies
	ret

; Appends all evolutions of species in 'a' to sScratch
.AppendEvosOfSpecies:
	dec a
	ld c, a
	ld b, 0
	ld hl, EvosAttacksPointers
	add hl, bc
	add hl, bc
	ld a, BANK(EvosAttacksPointers)
	call GetFarWord
.evo_scan_loop
	ld a, BANK(EvosAttacksPointers)
	call GetFarByte
	inc hl
	and a
	ret z ; end of evolutions

	ld b, a ; evo_type
	ld a, BANK(EvosAttacksPointers)
	call GetFarByte
	inc hl
	ld c, a ; param1

	ld d, 0 ; param2
	ld a, b
	cp EVOLVE_STAT
	jr z, .has_param2
	cp EVOLVE_HOLD
	jr nz, .no_param2
.has_param2
	ld a, BANK(EvosAttacksPointers)
	call GetFarByte
	inc hl
	ld d, a ; param2
.no_param2
	ld a, BANK(EvosAttacksPointers)
	call GetFarByte
	inc hl
	ld e, a ; target species

	; Skip duplicate target species (e.g., dual-method Leafeon/Glaceon)
	ld a, [sScratch]
	and a
	jr z, .not_dup
	push hl
	push bc
	ld c, a
	ld hl, sScratch + 1
.dup_loop
	ld a, [hl]
	cp e
	jr z, .is_dup
	inc hl
	inc hl
	inc hl
	inc hl
	dec c
	jr nz, .dup_loop
	pop bc
	pop hl
	jr .not_dup
.is_dup
	pop bc
	pop hl
	jr .evo_scan_loop
.not_dup

	; Write 4-byte record if count < 15
	ld a, [sScratch]
	cp 15
	ret nc
	push hl
	push bc
	push de
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, sScratch + 1
	add hl, bc
	pop de ; e = target species, d = param2
	pop bc ; b = evo_type, c = param1
	ld [hl], e ; species
	inc hl
	ld [hl], b ; evo_type
	inc hl
	ld [hl], c ; param1
	inc hl
	ld [hl], d ; param2
	ld a, [sScratch]
	inc a
	ld [sScratch], a
	pop hl
	jr .evo_scan_loop


; Draws entry index 'd' at screen slot 'e' (0, 1, or 2 -> rows 9, 11, 13)
.DrawSingleEvoEntry:
	; Compute pointer to sScratch + 1 + d*4
	ld l, d
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, sScratch + 1
	add hl, bc
	ld a, [hli]
	ld [wCurSpecies], a ; target species
	ld [wNamedObjectIndex], a
	ld a, [hli]
	ld b, a ; evo_type
	ld a, [hli]
	ld c, a ; param1
	ld a, [hl]
	ld d, a ; param2
	push bc
	push de

	; Compute screen row (9 + e*2)
	ld a, e
	add a
	add 9
	ld b, a ; row
	ld c, 4 ; col 4
	push bc
	push de

	; Load party menu icon for this species at slot (13 + e)
	ld a, [wCurSpecies]
	ld [wTempSpecies], a
	ld [wTempIconSpecies], a
	ld a, e
	ld c, 12
	call SimpleMultiply
	ld [wCurIconTile], a
	ld a, 13
	add e
	ld [wStatsScreenFlags], a
	ld a, e
	ldh [hObjectStructIndex], a
	ld hl, LoadMenuMonIcon
	ld a, BANK(LoadMenuMonIcon)
	ld e, MONICON_UNUSED
	rst FarCall

	; Restore wTempSpecies to the currently viewed Dex entry
	call Pokedex_GetSelectedMon
	ld [wTempSpecies], a

	pop de
	pop bc
	; Get hlcoord(4, row)
	call Coord2Tile
	
	;This is the white box behind the ICONs for the EVO tab
	; Draw 2x2 white backdrop behind icon at (1, row) using tile $00 (Palette 1 Color 0)
	push hl
	dec hl
	dec hl
	dec hl ; col 1, row
	ld a, $31
	;xor a
	ld [hli], a
	ld [hl], a
	ld bc, SCREEN_WIDTH - 1
	add hl, bc ; col 1, row + 1
	ld [hli], a
	ld [hl], a
	pop hl

	; Mark with "▶" at column 3 if this entry matches the currently selected Pokemon
	ld a, [wTempSpecies]
	ld e, a
	ld a, [wCurSpecies]
	cp e
	jr nz, .not_selected_mon
	dec hl
	ld [hl], "▶"
	inc hl
.not_selected_mon
	inc hl
	push hl
	ld a, [wCurSpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	pop hl
	call PlaceString

	; Print caught Pokeball icon at column 3 (to the left of the name)
	ld a, [wCurSpecies]
	dec a
	call CheckCaughtMon
	jr z, .not_caught_evo
	ldh a, [hObjectStructIndex]
	add a
	add 9 ; row (9, 11, or 13)
	ld b, a
	ld c, 4 ; column 3 (right between the sprite and the name)
	call Coord2Tile
	ld [hl], $4f ; Pokeball caught tile
.not_caught_evo
	; Move down 1 row to print evolution requirement at (5, row + 1)
	pop de
	pop bc
	; Recompute hlcoord(5, row + 1)
	push bc
	push de
	ld a, [wCurSpecies]
	; Find screen row from hObjectStructIndex
	ldh a, [hObjectStructIndex]
	add a
	add 10 ; row + 1
	ld b, a
	ld c, 4 ;5 RUN FLUSH WITH POKEMON NAME
	call Coord2Tile
	pop de
	pop bc

	ld a, b ; evo_type
	and a
	jr nz, .not_base
	ld de, .BaseStageText
	call PlaceString
	ret
.not_base
	cp EVOLVE_LEVEL
	jr nz, .not_level
	ld [hl], "L"
	inc hl
	ld [hl], "V"
	inc hl
	ld [hl], "."
	inc hl
	ld a, c
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	lb bc, 1, 3
	call PrintNum
	ret
.not_level
	cp EVOLVE_ITEM
	jr z, .print_item
	cp EVOLVE_HOLD
	jr z, .print_item
	cp EVOLVE_TRADE
	jr nz, .not_trade
	ld a, c
	cp -1
	jr nz, .print_item
	ld de, .TradeText
	call PlaceString
	ret
.not_trade
	cp EVOLVE_HAPPINESS
	jr nz, .not_happiness
	ld a, c
	cp TR_MORNDAYEVE
	jr z, .happiness_day
	cp TR_NITE
	jr z, .happiness_nite
	ld de, .HappinessText
	call PlaceString
	ret
.happiness_day
	ld de, .HappinessDayText
	call PlaceString
	ret
.happiness_nite
	ld de, .HappinessNiteText
	call PlaceString
	ret
.not_happiness

	cp EVOLVE_MOVE
	jr nz, .not_move
	ld a, c
	ld [wNamedObjectIndex], a
	push hl
	call GetMoveName
	pop hl
	call PlaceString
	ret
.not_move
	cp EVOLVE_LOCATION
	jr nz, .not_location
	push hl
	ld e, c
	farcall GetLandmarkName
	pop hl
	ld de, wStringBuffer1
	call PlaceString
	ret
.not_location
	; EVOLVE_STAT
	ld de, .StatText
	call PlaceString
	ret

.print_item
	ld a, c
	ld [wNamedObjectIndex], a
	push hl
	call GetItemName
	pop hl
	call PlaceString
	ret

.BaseStageText:
	db "BASE STAGE@"
.TradeText:
	db "LINK CORD/TRADE@"
.HappinessText:
	db "HAPPINESS@"
.HappinessDayText:
	db "HAPPINESS DAY@"
.HappinessNiteText:
	db "HAPPINESS NIGHT@"
.LocationText:
	db "SPECIAL AREA@"
.StatText:
	db "LEVEL + STAT@"


Pics_Page:
	; Check if already on PICS
	ld a, [wPokedexEntryType]
	cp DEXENTRY_PICS
	jr nz, .not_already_pics

	; Only short-circuit if the player pressed A (not UP/DOWN scrolling!)
	ldh a, [hJoyPressed]
	and A_BUTTON
	jr z, .keep_unown_form

	; If Unown, reload so pressing A cycles Unown forms
	call Pokedex_GetSelectedMon
	cp UNOWN
	jr z, .keep_unown_form

	; Same non-Unown species + A pressed on PICS: play cry with zero flicker!
	ret;jp PlayMonCry

.not_already_pics
	; Entering PICS from another tab: reset Unown form to A (1)
	ld a, 1
	ld [wPokedexStatus], a
	ld [wUnownLetter], a
.keep_unown_form
	; Switch entry type to DEXENTRY_PICS so UP/DOWN scrolling stays on PICS
	ld a, DEXENTRY_PICS
	ld [wPokedexEntryType], a
	xor a
	ld [wPokedexEntryPageNum], a
	ldh [hBGMapMode], a


	; Clear any leftover sprite animations before redrawing
	call ClearSprites
	callfar ClearSpriteAnims

	; Redraw the standard INFO frame & top header (frontpic, name, number, divider, bottom bar)
	call Pokedex_DrawDexEntryScreenBG

	;-----------------------------------------------------------------------------
	; First lets move the Pokemon's Dex Number
	; Clear default horizontal "No.###" at (10, 1..14, 1) 
	; and stack No. / ### at (9, 1) and (9, 2)
	hlcoord 10, 1
	lb bc, 1, 5
	call ClearBox

	hlcoord 10, 1
	ld a, $5c ; No
	ld [hli], a
	ld a, $e8 ; .
	ld [hl], a

	hlcoord 9, 2
	ld de, wTempSpecies
	lb bc, PRINTNUM_LEADINGZEROS | 1, 3
	call PrintNum
	;------------------------------------------------------------------------------
	; Now lets clear the Pokemons name from its current position
	; This way we can Print it somewhere else
	hlcoord 9, 3
	lb bc, 1, 10
	call ClearBox
	;------------------------------------------------------------------------------
	
	call Pokedex_DrawFootprint
	farcall DisplayDexMonType_CustomGFX
	call Pokedex_LoadSelectedMonTiles

	; Load 6x6 Backpic into VRAM Bank 1 (vTiles2 tile $00-$23) so ZERO UI/border tiles are overwritten!
	call Pokedex_GetSelectedMon
	ld [wTempSpecies], a
	call .LoadSafeBackpic
	
	; Place "▶ MAP" using PokedexLZ ($5e-$60 in VRAM Bank 0)
	hlcoord 13, 0
	ld a, $5e ; ►
	ld [hli], a
	ld a, $5f ; MA
	ld [hli], a
	ld a, $60 ; P
	ld [hli], a
	ld [hl], $58 ; curved text border, right at col 16


	; Clear the description area (rows 9..15)
	hlcoord 1, 9 ;1,9
	lb bc, 7, 18  ;7,18
	call ClearBox
	
	;------------------------------------------------------------------------------
	; Now print the Pokemon's name at (1, 9) 
	ld a, [wTempSpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlcoord 1, 9
	ld de, wStringBuffer1
	call PlaceString	
	;----------------------------------------------------------------------------
	; This handles the Pokemon types.
	; Copy the exact 8 type-badge tiles drawn by DisplayDexMonType_CustomGFX
	; from (9, 4..16, 4) down to (1, 10..8, 10), then clear row 4
	hlcoord 9, 4
	decoord 1, 10
	ld bc, 8
	call CopyBytes

	hlcoord 9, 4
	lb bc, 1, 10
	call ClearBox
	; This will be paired with a change on engine/gfx/cgb_layouts.asm
	;----------------------------------------------------------------------------
	; Move caught Poké Ball icon from (16, 1) to (X, Y) on PICS page
	hlcoord 16, 1
	ld a, [hl]
	ld [hl], " "
	hlcoord 10, 10
	ld [hl], a
	;----------------------------------------------------------------------------
	; Draw horizontal orange divider below the name and types (cols 1..18, row 11)
	hlcoord 1, 11
	ld bc, 19
	ld a, $4e
	call ByteFill;----------------------------------------------------------------------------
	
	; If viewing UNOWN, show active letter after "UNOWN" and draw caught Poké Balls above A-Z
	; Print "FORMS" label on the right side of the nameplate banner (col 13, row 9)
	hlcoord 13, 9
	ld de, .forms_header_text
	call PlaceString

	; Check if viewing UNOWN; otherwise print default "NO OTHER FORMS" message
	ld a, [wTempSpecies]
	cp UNOWN
	jr nz, .not_unown_forms

	; Draw the (A) > button prompt at the right end of the row 11 orange bar (cols 18..19)
	hlcoord 18, 11
	ld [hl], $6c
	inc hl
	ld [hl], $60

	; Print active form letter at (7, 9) -> "UNOWN A" .. "UNOWN Z"
	ld a, [wPokedexStatus] ; 1..26 (or 0 on first entry)
	and a
	jr nz, .valid_unown_status
	ld a, 1
	ld [wPokedexStatus], a
.valid_unown_status
	dec a ; 0..25
	add "A"
	hlcoord 7, 9
	ld [hl], a

	; Draw "ABCDEFGHIJKLM" flush left on row 13, cols 1..13
	hlcoord 4, 13
	ld a, "A"
	ld b, 13
.draw_am_loop
	ld [hli], a
	inc a
	dec b
	jr nz, .draw_am_loop

	; Draw "NOPQRSTUVWXYZ" flush left on row 15, cols 1..13
	hlcoord 4, 15
	ld a, "N"
	ld b, 13
.draw_nz_loop
	ld [hli], a
	inc a
	dec b
	jr nz, .draw_nz_loop

	; Loop through wUnownDex (up to NUM_UNOWN = 26 caught entries) and place Poké Ball ($4f) ; Loop through wUnownDex and place Poké Ball ($4f) above each caught letter
	ld hl, wUnownDex
	ld d, NUM_UNOWN
.unown_caught_tracker_loop
	ld a, [hli]
	and a
	jr z, .done_forms_box
	push hl
	push de
	dec a ; 0..25
	cp 13
	jr c, .ball_top_row
	sub 13
	hlcoord 4, 14 ; row 14 (directly above N-Z)
	jr .place_tracker_ball
.ball_top_row
	hlcoord 4, 12 ; row 12 (directly above A-M)
.place_tracker_ball
	ld c, a
	ld b, 0
	add hl, bc
	ld [hl], $4f ; Poké Ball tile
	pop de
	pop hl
	dec d
	jr nz, .unown_caught_tracker_loop
	jr .done_forms_box
.not_unown_forms
IF POKEDEX_PICS_DEBUG
; Debug: Dump VRAM Bank 1 tiles into rows 12..16 (8 tiles per row)
	ld a, [wPokedexStatus]
	and %11100000
	ld [wPokedexStatus], a
	ld d, a ; starting tile ID ($00, $20, $40, ...)

	hlcoord 1, 12
	ld b, 4 ; 4 rows (rows 12..15: +00, +08, +10, +18)
.vram_dump_row_loop
	push bc
	push hl

	; Print 2-digit hex label ("00:")
	ld a, d
	swap a
	and $0f
	call .PrintHexNibble
	ld [hli], a
	ld a, d
	and $0f
	call .PrintHexNibble
	ld [hli], a
	ld a, ":"
	ld [hli], a
	inc hl ; 1 space

	; Print 8 consecutive VRAM Bank 1 tiles
	ld c, 8
.vram_dump_tile_loop
	ld a, d
	ld [hl], a
	push hl
	push bc
	ld bc, wAttrmap - wTilemap
	add hl, bc
	set 3, [hl]
	pop bc
	pop hl
	inc hl
	inc d
	dec c
	jr nz, .vram_dump_tile_loop

	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .vram_dump_row_loop
	jp .done_forms_box
ELSE
	hlcoord 3, 13
	ld de, .no_other_forms_text
	call PlaceString
ENDC

.done_forms_box
	;----------------------------------------------------------------------
	; Draw the 2x2 footprint at (9, 3..10, 4) AFTER row 4 is cleared & tiles are loaded
	call Pokedex_DrawFootprint
	;----------------------------------------------------------------------
	
	; Erase the short orange divider above the mini-icon (cols 8..12, row 5)
	hlcoord 8, 5
	ld bc, 5
	ld a, " "
	call ByteFill
	
	;--------------------------------------------------------------------
	; This is the white box behind the small ICON of the Pokemon.
	; Draw white background box behind the party menu icon
	ld a, $31;xor a ;
	hlcoord 9, 6 ;13,6
	ld [hli], a
	ld [hli], a
	ld [hl], a
	hlcoord 9, 7 ;13,7
	ld [hli], a
	ld [hli], a
	ld [hl], a
	; The ICON itself can be found on engine/gfx/mon_icons.asm
	;--------------------------------------------------------------------
	;ld a, $7e;xor a ;
	hlcoord 13, 1 ;13,1
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	
	;Place 7x6 Backpic at (12, 2)
	ld a, $00 ;$00 ;$20 ;30
	ldh [hGraphicStartTile], a
	hlcoord 13, 2 ;13,2
	lb bc, 7, 6
	predef PlaceGraphic
	
	; Restore shiny star icon if active
	hlcoord 8, 1
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .not_shiny
	ld [hl], "<DEX_⁂>"
	jr .shiny_done
.not_shiny
	ld [hl], " "
.shiny_done
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	;call WaitBGMap

	; Keep VRAM Bank 1 enabled on (13, 0) and (14, 0) for $50/$51 (> CRY)
	;hlcoord 13, 0, wAttrmap
	;set 3, [hl]
	;inc hl
	;set 3, [hl]

IF POKEDEX_PICS_DEBUG
; Force VRAM Bank 0 (clear bit 3) on cols 5..12 of rows 12..15 so the dump shows Bank 0 (pokedex.png)!
	hlcoord 5, 12, wAttrmap
	ld b, 4
.bank1_attr_row
	ld c, 8
.bank1_attr_col
	res 3, [hl]
	inc hl
	dec c
	jr nz, .bank1_attr_col
	ld de, SCREEN_WIDTH - 8
	add hl, de
	dec b
	jr nz, .bank1_attr_row
ENDC

	ld a, 2
	ldh [hBGMapMode], a
	call WaitBGMap2
	ld a, 1
	ldh [hBGMapMode], a
	call WaitBGMap2

	; Load Party Menu Mon Icon cleanly at bottom-right
	ld a, [wStatsScreenFlags]
	push af
	call Pokedex_GetSelectedMon
	ld [wTempSpecies], a
	ld [wTempIconSpecies], a
	xor a
	ld [wCurIconTile], a
	ld a, 12 ; bottom-right coordinates in Pokedex_InitAnimatedMonIcon
	ld [wStatsScreenFlags], a
	xor a
	ldh [hObjectStructIndex], a
	ld hl, LoadMenuMonIcon
	ld a, BANK(LoadMenuMonIcon)
	ld e, MONICON_UNUSED
	rst FarCall
	pop af
	ld [wStatsScreenFlags], a
	callfar PlaySpriteAnimations
	farcall SetDexMonIconColor_NoShiny

	;ldh a, [hJoyPressed]
	;and A_BUTTON
	;jr z, .skip_entry_cry
	;call Pokedex_GetSelectedMon
	;call PlayMonCry
;.skip_entry_cry
	ret

IF POKEDEX_PICS_DEBUG
.PrintHexNibble:
	cp 10
	jr c, .digit
	add "A" - 10
	ret
.digit
	add "0"
	ret
ENDC

.LoadSafeBackpic:
	ld a, BANK(sScratch)
	call OpenSRAM
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	cp UNOWN
	jr z, .unown_backpic

	ld hl, PokemonPicPointers
	dec a
	ld bc, 6
	call AddNTimes
	ld bc, 3
	add hl, bc
	ld a, BANK(PokemonPicPointers)
	call GetFarByte
	push af
	inc hl
	ld a, BANK(PokemonPicPointers)
	call GetFarWord
	jr .decompress_backpic

.unown_backpic
	ld a, [wUnownLetter]
	and a
	jr nz, .got_unown_letter
	ld a, [wUnownDex] ; first caught Unown letter (1..26), or 0 if none caught
	and a
	jr nz, .got_unown_letter
	ld a, 1 ; default to Unown A (1)
.got_unown_letter
	ld [wUnownLetter], a
	ld hl, UnownPicPointers
	dec a
	ld bc, 6
	call AddNTimes
	ld bc, 3
	add hl, bc
	ld a, BANK(UnownPicPointers)
	call GetFarByte
	push af
	inc hl
	ld a, BANK(UnownPicPointers)
	call GetFarWord

.decompress_backpic
	ld de, sScratch
	pop af
	call FarDecompress

	; Transfer 6x7 tiles into VRAM Bank 1 (vTiles2 tile $00) and wait for all 42 tiles to finish before CloseSRAM!
	ld a, $1
	ldh [rVBK], a
	ld de, sScratch
	ld hl, vTiles2 tile $00
	lb bc, BANK(@), 6 * 7
	call Request2bpp
	;call DelayFrame
	;call DelayFrame
	;call DelayFrame
	xor a
	ldh [rVBK], a
	call CloseSRAM
	ret

.forms_header_text:
	db "FORMS@"

.no_other_forms_text:
	db "NO OTHER FORMS@"


Pokedex_CleanupFromPics:
	ld a, [wPokedexEntryType]
	cp DEXENTRY_AREA_NONE
	jr c, .not_area
	xor a
	ld [wPokedexEntryType], a
	farcall Pokedex_Clearbox
	call WaitBGMap2
	ret
.not_area
	cp DEXENTRY_EVO
	jr nz, .check_pics
	xor a
	ld [wPokedexEntryType], a
	call ClearSprites
	callfar ClearSpriteAnims
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	ret
.check_pics
	cp DEXENTRY_PICS
	ret nz
	xor a
	ld [wPokedexEntryType], a
	call ClearSprites
	callfar ClearSpriteAnims
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_DrawFootprint
	call Pokedex_GetSelectedMon
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlcoord 9, 3
	ld de, wStringBuffer1
	call PlaceString
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	ret



Pokedex_RedisplayDexEntry:
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_GetSelectedMon
	call SafeLoadTempTilemapToTilemap
	call Pokedex_DrawFootprint
	ret

Pokedex_InitOptionScreen:
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_DrawOptionScreenBG
	call Pokedex_InitArrowCursor
	ld [wDexArrowCursorPosIndex], a
	call Pokedex_DisplayModeDescription
	call WaitBGMap
	ld a, SCGB_POKEDEX_SEARCH_OPTION
	call Pokedex_GetSGBLayout
	call Pokedex_IncrementDexPointer
	ret

Pokedex_UpdateOptionScreen:
	ld a, [wUnlockedUnownMode]
	and a
	jr nz, .okay
	ld de, .NoUnownModeArrowCursorData
	jr .okay2
.okay
	ld de, .ArrowCursorData
.okay2
	call Pokedex_MoveArrowCursor
	call c, Pokedex_DisplayModeDescription
	ld hl, hJoyPressed
	ld a, [hl]
	and SELECT | B_BUTTON
	jr nz, .return_to_main_screen
	ld a, [hl]
	and A_BUTTON
	jr nz, .do_menu_action
	ret

.do_menu_action
	ld a, [wDexArrowCursorPosIndex]
	ld hl, .MenuActionJumptable
	call Pokedex_LoadPointer
	jp hl

.return_to_main_screen
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

.NoUnownModeArrowCursorData:
	db D_UP | D_DOWN, 5
	dwcoord 2,  3 ; NAYRU'S DEX INFO PAGE
	dwcoord 2,  4 ; NEW
	dwcoord 2,  5 ; OLD
	dwcoord 2,  6 ; ABC
	dwcoord 2,  7 ; COLOR

.ArrowCursorData:
	db D_UP | D_DOWN, 6
	dwcoord 2,  3 ; NAYRU'S DEX INFO PAGE
	dwcoord 2,  4 ; NEW
	dwcoord 2,  5 ; OLD
	dwcoord 2,  6 ; ABC
	dwcoord 2,  7 ; COLOR
	dwcoord 2,  8 ; UNOWN

.MenuActionJumptable:
	dw .MenuAction_NayDexInfoPage
	dw .MenuAction_NewMode
	dw .MenuAction_OldMode
	dw .MenuAction_ABCMode
	dw .MenuAction_ColorOption
	dw .MenuAction_UnownMode

.MenuAction_NayDexInfoPage
	ret

.MenuAction_NewMode:
	ld b, DEXMODE_NEW
	jr .ChangeMode

.MenuAction_OldMode:
	ld b, DEXMODE_OLD
	jr .ChangeMode

.MenuAction_ABCMode:
	ld b, DEXMODE_ABC

.ChangeMode:
	ld a, [wCurDexMode]
	cp b
	jr z, .skip_changing_mode ; Skip if new mode is same as current.

	ld a, b
	ld [wCurDexMode], a
	call Pokedex_OrderMonsByMode
	call Pokedex_DisplayChangingModesMessage
	xor a
	ld [wDexListingScrollOffset], a
	ld [wDexListingCursor], a
	call Pokedex_InitCursorPosition

.skip_changing_mode
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

.MenuAction_ColorOption
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_COLOR_OPTION
	ld [wJumptableIndex], a
	ret

.MenuAction_UnownMode:
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_UNOWN_MODE
	ld [wJumptableIndex], a
	ret

Pokedex_InitSearchScreen:
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_LoadGFX ; restoring our precious Slowpoke Sprite
	call Pokedex_DrawSearchScreenBG
	call Pokedex_InitArrowCursor
	ld a, NORMAL + 1
	ld [wDexSearchMonType1], a
	xor a
	ld [wDexSearchMonType2], a
	call Pokedex_PlaceSearchScreenTypeStrings
	xor a
	ld [wDexSearchSlowpokeFrame], a
	farcall DoDexSearchSlowpokeFrame
	call WaitBGMap
	ld a, SCGB_POKEDEX_SEARCH_OPTION
	call Pokedex_GetSGBLayout
	call Pokedex_IncrementDexPointer
	ret

Pokedex_UpdateSearchScreen:
	ld de, .ArrowCursorData
	call Pokedex_MoveArrowCursor
	call Pokedex_UpdateSearchMonType
	call c, Pokedex_PlaceSearchScreenTypeStrings
	ld hl, hJoyPressed
	ld a, [hl]
	and START | B_BUTTON
	jr nz, .cancel
	ld a, [hl]
	and A_BUTTON
	jr nz, .do_menu_action
	ret

.do_menu_action
	ld a, [wDexArrowCursorPosIndex]
	ld hl, .MenuActionJumptable
	call Pokedex_LoadPointer
	jp hl

.cancel
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

.ArrowCursorData:
	db D_UP | D_DOWN, 4
	dwcoord 2, 4  ; TYPE 1
	dwcoord 2, 6  ; TYPE 2
	dwcoord 2, 13 ; BEGIN SEARCH
	dwcoord 2, 15 ; CANCEL

.MenuActionJumptable:
	dw .MenuAction_MonSearchType
	dw .MenuAction_MonSearchType
	dw .MenuAction_BeginSearch
	dw .MenuAction_Cancel

.MenuAction_MonSearchType:
	call Pokedex_NextSearchMonType
	call Pokedex_PlaceSearchScreenTypeStrings
	ret

.MenuAction_BeginSearch:
	call Pokedex_SearchForMons
	farcall AnimateDexSearchSlowpoke
	ld a, [wDexSearchResultCount]
	and a
	jr nz, .show_search_results

; No mon with matching types was found.
	call Pokedex_OrderMonsByMode
	call Pokedex_DisplayTypeNotFoundMessage
	xor a
	ldh [hBGMapMode], a
	call Pokedex_DrawSearchScreenBG
	call Pokedex_InitArrowCursor
	call Pokedex_PlaceSearchScreenTypeStrings
	call WaitBGMap
	ret

.show_search_results
	ld [wDexListingEnd], a
	ld a, [wDexListingScrollOffset]
	ld [wDexListingScrollOffsetBackup], a
	ld a, [wDexListingCursor]
	ld [wDexListingCursorBackup], a
	ld a, [wPrevDexEntry]
	ld [wPrevDexEntryBackup], a
	xor a
	ld [wDexListingScrollOffset], a
	ld [wDexListingCursor], a
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_SEARCH_RESULTS_SCR
	ld [wJumptableIndex], a
	ret

.MenuAction_Cancel:
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

Pokedex_InitSearchResultsScreen:
	xor a
	ldh [hBGMapMode], a
	xor a
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	call ByteFill
	call Pokedex_SetBGMapMode4
	call Pokedex_ResetBGMapMode
	farcall DrawPokedexSearchResultsWindow
	call Pokedex_PlaceSearchResultsTypeStrings
	ld a, 4
	ld [wDexListingHeight], a
	call Pokedex_PrintListing
	call Pokedex_SetBGMapMode3
	call Pokedex_ResetBGMapMode
	call Pokedex_DrawSearchResultsScreenBG
	ld a, POKEDEX_SCX
	ldh [hSCX], a
	ld a, $4a
	ldh [hWX], a
	xor a
	ldh [hWY], a
	call WaitBGMap
	call Pokedex_ResetBGMapMode
	farcall DrawPokedexSearchResultsWindow
	call Pokedex_PlaceSearchResultsTypeStrings
	call Pokedex_UpdateSearchResultsCursorOAM
	ld a, -1
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	call Pokedex_IncrementDexPointer
	ret

Pokedex_UpdateSearchResultsScreen:
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
	jr nz, .return_to_search_screen
	ld a, [hl]
	and A_BUTTON
	jr nz, .go_to_dex_entry
	call Pokedex_ListingHandleDPadInput
	ret nc
	call Pokedex_UpdateSearchResultsCursorOAM
	xor a
	ldh [hBGMapMode], a
	call Pokedex_PrintListing
	call Pokedex_SetBGMapMode3
	call Pokedex_ResetBGMapMode
	ret

.go_to_dex_entry
	call Pokedex_GetSelectedMon
	call Pokedex_CheckSeen
	ret z
	ld a, DEXSTATE_DEX_ENTRY_SCR
	ld [wJumptableIndex], a
	ld a, DEXSTATE_SEARCH_RESULTS_SCR
	ld [wPrevDexEntryJumptableIndex], a
	ret

.return_to_search_screen
	ld a, [wDexListingScrollOffsetBackup]
	ld [wDexListingScrollOffset], a
	ld a, [wDexListingCursorBackup]
	ld [wDexListingCursor], a
	ld a, [wPrevDexEntryBackup]
	ld [wPrevDexEntry], a
	call Pokedex_BlackOutBG
	call ClearSprites
	call Pokedex_OrderMonsByMode
	ld a, DEXSTATE_SEARCH_SCR
	ld [wJumptableIndex], a
	xor a
	ldh [hSCX], a
	ld a, $a7
	ldh [hWX], a
	ret

Pokedex_InitUnownMode:
	call Pokedex_LoadUnownFont
	call Pokedex_DrawUnownModeBG
	xor a
	ld [wDexCurUnownIndex], a
	call Pokedex_LoadUnownFrontpicTiles
	call Pokedex_UnownModePlaceCursor
	farcall PrintUnownWord
	call WaitBGMap
	ld a, SCGB_POKEDEX_UNOWN_MODE
	call Pokedex_GetSGBLayout
	call Pokedex_IncrementDexPointer
	ret

Pokedex_UpdateUnownMode:
	ld hl, hJoyPressed
	ld a, [hl]
	and A_BUTTON | B_BUTTON
	jr nz, .a_b
	call Pokedex_UnownModeHandleDPadInput
	ret

.a_b
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_OPTION_SCR
	ld [wJumptableIndex], a
	call DelayFrame
	call Pokedex_CheckSGB
	jr nz, .decompress
	farcall LoadSGBPokedexGFX2
	jr .done

.decompress
	ld hl, PokedexLZ
	ld de, vTiles2 tile $31
	lb bc, BANK(PokedexLZ), 58
	call DecompressRequest2bpp
.done
	ret

Pokedex_UnownModeHandleDPadInput:
	ld hl, hJoyLast
	ld a, [hl]
	and D_RIGHT
	jr nz, .right
	ld a, [hl]
	and D_LEFT
	jr nz, .left
	ret

.right
	ld a, [wDexUnownCount]
	ld e, a
	ld hl, wDexCurUnownIndex
	ld a, [hl]
	inc a
	cp e
	ret nc
	ld a, [hl]
	inc [hl]
	jr .update

.left
	ld hl, wDexCurUnownIndex
	ld a, [hl]
	and a
	ret z
	ld a, [hl]
	dec [hl]

.update
	push af
	xor a
	ldh [hBGMapMode], a
	pop af
	call Pokedex_UnownModeEraseCursor
	call Pokedex_LoadUnownFrontpicTiles
	call Pokedex_UnownModePlaceCursor
	farcall PrintUnownWord
	ld a, $1
	ldh [hBGMapMode], a
	call DelayFrame
	call DelayFrame
	ret

Pokedex_UnownModeEraseCursor:
	ld c, " "
	jr Pokedex_UnownModeUpdateCursorGfx

Pokedex_UnownModePlaceCursor:
	ld a, [wDexCurUnownIndex]
	ld c, FIRST_UNOWN_CHAR + NUM_UNOWN ; diamond cursor

Pokedex_UnownModeUpdateCursorGfx:
	ld e, a
	ld d, 0
	ld hl, UnownModeLetterAndCursorCoords + 2
rept 4
	add hl, de
endr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld [hl], c
	ret

Pokedex_NextOrPreviousDexEntry:
	ld a, [wDexListingCursor]
	ld [wBackupDexListingCursor], a
	ld a, [wDexListingScrollOffset]
	ld [wBackupDexListingPage], a
	ld hl, hJoyLast
	ld a, [hl]
	and D_UP
	jr nz, .up
	ld a, [hl]
	and D_DOWN
	jr nz, .down
	and a
	ret

.up
	ld a, [wDexListingHeight]
	ld d, a
	ld a, [wDexListingEnd]
	ld e, a
	call Pokedex_ListingMoveCursorUp
	jr nc, .nope
	call Pokedex_GetSelectedMon
	call Pokedex_CheckSeen
	jr nz, .yep
	jr .up

.down
	ld a, [wDexListingHeight]
	ld d, a
	ld a, [wDexListingEnd]
	ld e, a
	call Pokedex_ListingMoveCursorDown
	jr nc, .nope
	call Pokedex_GetSelectedMon
	call Pokedex_CheckSeen
	jr nz, .yep
	jr .down

.yep
	scf
	ret

.nope
	ld a, [wBackupDexListingCursor]
	ld [wDexListingCursor], a
	ld a, [wBackupDexListingPage]
	ld [wDexListingScrollOffset], a
	and a
	ret

Pokedex_ListingHandleDPadInput:
; Handles D-pad input for a list of Pokémon.
	ld a, [wDexListingHeight]
	ld d, a
	ld a, [wDexListingEnd]
	ld e, a
	ld hl, hJoyLast
	ld a, [hl]
	and D_UP
	jr nz, Pokedex_ListingMoveCursorUp
	ld a, [hl]
	and D_DOWN
	jr nz, Pokedex_ListingMoveCursorDown
	ld a, d
	cp e
	jr nc, Pokedex_ListingPosStayedSame
	ld a, [hl]
	and D_LEFT
	jr nz, Pokedex_ListingMoveUpOnePage
	ld a, [hl]
	and D_RIGHT
	jr nz, Pokedex_ListingMoveDownOnePage
	jr Pokedex_ListingPosStayedSame

Pokedex_ListingMoveCursorUp:
	ld hl, wDexListingCursor
	ld a, [hl]
	and a
	jr z, .try_scrolling
	dec [hl]
	jr Pokedex_ListingPosChanged
.try_scrolling
	ld hl, wDexListingScrollOffset
	ld a, [hl]
	and a
	jr z, Pokedex_ListingPosStayedSame
	dec [hl]
	jr Pokedex_ListingPosChanged

Pokedex_ListingMoveCursorDown:
	ld hl, wDexListingCursor
	ld a, [hl]
	inc a
	cp e
	jr nc, Pokedex_ListingPosStayedSame
	cp d
	jr nc, .try_scrolling
	inc [hl]
	jr Pokedex_ListingPosChanged
.try_scrolling
	ld hl, wDexListingScrollOffset
	add [hl]
	cp e
	jr nc, Pokedex_ListingPosStayedSame
	inc [hl]
	jr Pokedex_ListingPosChanged

Pokedex_ListingMoveUpOnePage:
	ld hl, wDexListingScrollOffset
	ld a, [hl]
	and a
	jr z, Pokedex_ListingPosStayedSame
	cp d
	jr nc, .not_near_top
; If we're already less than page away from the top, go to the top.
	xor a
	ld [hl], a
	jr Pokedex_ListingPosChanged
.not_near_top
	sub d
	ld [hl], a
	jr Pokedex_ListingPosChanged

Pokedex_ListingMoveDownOnePage:
; When moving down a page, the return value always report a change in position.
	ld hl, wDexListingScrollOffset
	ld a, d
	add a
	add [hl]
	jr c, .near_bottom
	cp e
	jr c, .not_near_bottom
.near_bottom
	ld a, e
	sub d
	ld [hl], a
	jr Pokedex_ListingPosChanged
.not_near_bottom
	ld a, [hl]
	add d
	ld [hl], a
	jr Pokedex_ListingPosChanged

Pokedex_ListingPosStayedSame:
	and a
	ret

Pokedex_ListingPosChanged:
	scf
	ret

Pokedex_FillColumn:
; Fills a column starting at hl, going downwards.
; b is the height of the column, and a is the tile it's filled with.
	push de
	ld de, SCREEN_WIDTH
.loop
	ld [hl], a
	add hl, de
	dec b
	jr nz, .loop
	pop de
	ret

Pokedex_DrawMainScreenBG:
; Draws the left sidebar and the bottom bar on the main screen.
	hlcoord 0, 17
	ld de, String_START_SEARCH
	call Pokedex_PlaceString
	ld a, $32
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	call ByteFill
	hlcoord 0, 0
	lb bc, 7, 7
	call Pokedex_PlaceBorder
	hlcoord 0, 9
	lb bc, 6, 7
	call Pokedex_PlaceBorder
	hlcoord 1, 12
	ld de, String_SEEN
	call Pokedex_PlaceString
	ld hl, wPokedexSeen
	ld b, wEndPokedexSeen - wPokedexSeen
	call CountSetBits
	ld de, wNumSetBits
	hlcoord 5, 13
	lb bc, 1, 3
	call PrintNum
	hlcoord 1, 14
	ld de, String_OWN
	call Pokedex_PlaceString
	ld hl, wPokedexCaught
	ld b, wEndPokedexCaught - wPokedexCaught
	call CountSetBits
	ld de, wNumSetBits
	hlcoord 5, 15
	lb bc, 1, 3
	call PrintNum
	hlcoord 1, 17
	ld de, String_SELECT_OPTION
	call Pokedex_PlaceString
	hlcoord 8, 1
	ld b, 7
	ld a, $5a
	call Pokedex_FillColumn
	hlcoord 8, 10
	ld b, 6
	ld a, $5a
	call Pokedex_FillColumn
	hlcoord 8, 0
	ld [hl], $59
	hlcoord 8, 8
	ld [hl], $53
	hlcoord 8, 9
	ld [hl], $54
	hlcoord 8, 16
	ld [hl], $5b
	call Pokedex_PlaceFrontpicTopLeftCorner
	ret

String_SEEN:
	db "SEEN", -1
String_OWN:
	db "OWN", -1
String_SELECT_OPTION:
	db $3b, $48, $49, $4a, $44, $45, $46, $47 ; SELECT > OPTION
	; fallthrough
String_START_SEARCH:
	db $3c, $3b, $41, $42, $43, $4b, $4c, $4d, $3c, $32, -1 ; START > SEARCH

Pokedex_DrawDexEntryScreenBG:
	hlcoord 0, 0
	lb bc, 15, 18
	call Pokedex_PlaceBorder
	hlcoord 19, 0
	ld [hl], $34
	hlcoord 19, 1
	ld a, " "
	ld b, 15
	call Pokedex_FillColumn
	ld [hl], $39

; SELECT > SHINY, START > MAP
	; SELECT > $48, $49, $4a
	; > SHINY $61-63
	; START > $41, $42, $43
	; > MAP $5e, $5f, $60
	hlcoord 1, 0
	ld [hl], $57 ; curved text border, left
	inc hl
	ld a, $48 ; SELECT 1
	ld [hli], a
	inc a ; $49, SELECT 2
	ld [hli], a
	inc a ; $4a, SELECT 3
	ld [hli], a
	ld a, $61 ; SHINY 1
	ld [hli], a
	inc a ; $62, SHINY 2
	ld [hli], a
	inc a ; $63, SHINY 3
	ld [hli], a
	ld [hl], $58 ; curved text border, right
	inc hl
	ld [hl], $57 ; curved text border, left
	inc hl
	ld a, $41 ; START 1
	ld [hli], a
	inc a ; $42, START 2
	ld [hli], a
	inc a ; $43, START 3
	ld [hli], a
	ld a, $5e ; MAP 1
	ld [hli], a
	inc a ; $5f, MAP 2
	ld [hli], a
	inc a ; $60, MAP 3
	ld [hli], a
	ld [hl], $58 ; curved text border, right

; clear the row for bottom menu
	hlcoord 1, 17
	ld bc, SCREEN_WIDTH - 2
	ld a, " "
	call ByteFill
	;ld c, 4
	;call DelayFrames
; erase the bottom half of screen where info will go
	lb bc, 8, SCREEN_WIDTH - 1 ; 8 tiles high, 19 tiles wide
	hlcoord 1, 8 
	call ClearBox
; horizonal skinny line ending in the page num tab
	hlcoord 1, 8
	ld bc, 19
	ld a, $55
	call ByteFill
; category enclosure
; ; corners
; 	hlcoord 8, 5
; 	ld [hl], $6f
; 	inc hl
; plaine horizontal line
	hlcoord 8, 5
	ld a, $4e ; VRAM 1
	ld bc, 12
	call ByteFill
; ; vertical lateral lines	
; 	hlcoord 8, 6
; 	ld [hl], $6e
; 	hlcoord 8, 7
; 	ld [hl], $6e
; place species name
	ld a, [wTempSpecies]
	ld [wCurSpecies], a
	;farcall DisplayDexMonType_CustomGFX
	call GetPokemonName
	hlcoord 9, 3
	call PlaceString ; mon species	
; .print_dex_num ; Print dex number
	hlcoord 10, 1
	ld a, $5c ; No
	ld [hli], a
	ld a, $e8 ; .
	ld [hli], a
	ld de, wTempSpecies
	lb bc, PRINTNUM_LEADINGZEROS | 1, 3
	call PrintNum
; up/down arrow indicators
	hlcoord 19, 0
	ld [hl], $3f
	hlcoord 19, 16
	ld [hl], $40
; place bottom row menu
	hlcoord 0, 17
	ld de, .MenuItems
	call Pokedex_PlaceString
	call Pokedex_PlaceFrontpicTopLeftCorner
; Check to see if we caught it.  Get out of here if we haven't.
	ld a, [wTempSpecies]
	dec a
	call CheckCaughtMon
	ret z
; place Caught ball icon
	hlcoord 16, 1
	ld [hl], $4f ; pokeball icon
	ret
.MenuItems:
	db $3b, " ", $79, $7a, " ", \ ; INFO
		$71, $72, " ", \ ; STATS
		$74, $75, $76, " ", \ ; MOVES
		$77, $78, " ", \ ; AREA
		$7d, $7e, \ ; EVO
		" ", $7b, $7c, -1 ; PICS

Pokedex_LoadTextboxSpaceGFX:
	nop
	push hl
	push de
	push bc
	push af
	call DelayFrame
	ldh a, [rVBK]
	push af
	ld a, $1
	ldh [rVBK], a
	ld de, TextboxSpaceGFX
	lb bc, BANK(TextboxSpaceGFX), 1
	ld hl, vTiles2 tile " "
	call Get2bpp
	pop af
	ldh [rVBK], a
	pop af
	pop bc
	pop de
	pop hl
	ret

Pokedex_DrawOptionScreenBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 0, 2
	lb bc, 8, 18
	call Pokedex_PlaceBorder
	hlcoord 0, 12
	lb bc, 4, 18
	call Pokedex_PlaceBorder
	hlcoord 0, 1
	ld de, .Title
	call Pokedex_PlaceString
	hlcoord 3, 3
	ld de, .NayrusPokedex
	call PlaceString	
	hlcoord 3, 4
	ld de, .NewMode
	call PlaceString
	hlcoord 3, 5
	ld de, .OldMode
	call PlaceString
	hlcoord 3, 6
	ld de, .AtoZMode
	call PlaceString
	hlcoord 3, 7
	ld de, .Color
	call PlaceString
	ld a, [wUnlockedUnownMode]
	and a
	ret z
	hlcoord 3, 8
	ld de, .UnownMode
	call PlaceString
	ret

.Title:
	db $3b, " OPTION ", $3c, -1

.NayrusPokedex:
	db "#DEX INFO@"

.NewMode:
	db "NEW #DEX MODE@"

.OldMode:
	db "OLD #DEX MODE@"

.AtoZMode:
	db "A to Z MODE@"
	
.Color:
	db "#DEX COLOR@"

.UnownMode:
	db "UNOWN MODE@"

Pokedex_DrawColorScreenBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 0, 2
	lb bc, 14, 18
	call Pokedex_PlaceBorder
	hlcoord 0, 1
	ld de, .Title
	call Pokedex_PlaceString
	hlcoord 3, 3
	ld de, .Red
	call Pokedex_PlaceString	
	hlcoord 3, 4
	ld de, .Blue
	call Pokedex_PlaceString
	hlcoord 3, 5
	ld de, .Purple
	call Pokedex_PlaceString
	hlcoord 3, 6
	ld de, .Brown
	call Pokedex_PlaceString
	hlcoord 3, 7
	ld de, .Green
	call Pokedex_PlaceString
	hlcoord 3, 8
	ld de, .Pink
	call Pokedex_PlaceString
	hlcoord 3, 9
	ld de, .Yellow
	call Pokedex_PlaceString
	hlcoord 3, 10
	ld de, .Cyan
	call Pokedex_PlaceString
	hlcoord 3, 11
	ld de, .Gray
	jp Pokedex_PlaceString
	; hlcoord 3, 12
	; ld de, .Mewtwo
	; jp Pokedex_PlaceString

 .Title:
	db $3b, " COLORS ", $3c, -1

 .Red
	db "RED    ", $4f, -1
	
 .Blue
	db "BLUE   ", $4f, -1

 .Purple
	db "PURPLE ", $4f, -1

 .Brown
	db "BROWN  ", $4f, -1

 .Green
	db "GREEN  ", $4f, -1	
	
 .Pink
	db "PINK   ", $4f, -1	
	
 .Yellow
	db "YELLOW ", $4f, -1	
	
 .Cyan
	db "CYAN   ", $4f, -1
	
 .Gray
	db "GRAY   ", $4f, -1	
	
;  .Mewtwo
; 	db "MEWTWO ", $4f, -1	

 Pokedex_UpdateColorOption:
	ld de, .ArrowCursorData
	call Pokedex_MoveArrowCursor
	ld hl, hJoyPressed
	ld a, [hl]
	and SELECT | B_BUTTON
	jr nz, .return_to_main_screen
	ld a, [hl]
	and A_BUTTON
	jr nz, .do_menu_action
	ret
	
 .ArrowCursorData:
	db D_UP | D_DOWN, 9
	dwcoord 2,  3  ; Red
	dwcoord 2,  4  ; Blue
	dwcoord 2,  5  ; Purple
	dwcoord 2,  6  ; Brown
	dwcoord 2,  7  ; Green
	dwcoord 2,  8  ; Pink
	dwcoord 2,  9  ; Yellow	
	dwcoord 2,  10 ; Cyan
	dwcoord 2,  11 ; Gray
	; dwcoord 2,  12 ; Mewtwo
	
 .do_menu_action
	ld a, [wDexArrowCursorPosIndex]
	ld hl, .MenuActionJumptable
	call Pokedex_LoadPointer
	jp hl
	
 .return_to_main_screen
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

 .MenuActionJumptable:
	dw .MenuAction_Red
	dw .MenuAction_Blue
	dw .MenuAction_Purple
	dw .MenuAction_Brown
	dw .MenuAction_Green
	dw .MenuAction_Pink
	dw .MenuAction_Yellow
	dw .MenuAction_Cyan
	dw .MenuAction_Gray
	; dw .MenuAction_Mewtwo
	
 .MenuAction_Red
	ld b, DEXCOLOR_RED
	jr .ChangeColor
	
 .MenuAction_Blue
	ld b, DEXCOLOR_BLUE
	jr .ChangeColor

 .MenuAction_Purple
	ld b, DEXCOLOR_PURPLE
	jr .ChangeColor
	
 .MenuAction_Brown
	ld b, DEXCOLOR_BROWN
	jr .ChangeColor

 .MenuAction_Green
	ld b, DEXCOLOR_GREEN
	jr .ChangeColor

 .MenuAction_Pink
	ld b, DEXCOLOR_PINK
	jr .ChangeColor
	
 .MenuAction_Yellow
	ld b, DEXCOLOR_YELLOW
	jr .ChangeColor
	
 .MenuAction_Cyan
	ld b, DEXCOLOR_CYAN
	jr .ChangeColor	
	
 .MenuAction_Gray
	ld b, DEXCOLOR_GRAY
	jr .ChangeColor	

 ; .MenuAction_Mewtwo
; 	ld b, DEXCOLOR_MEWTWO
	
 .ChangeColor:
	ld a, [wCurPokedexColor]
	cp b
	jr z, .skip_changing_color

	ld a, b
	ld [wCurPokedexColor], a
	
 .skip_changing_color
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_COLOR_OPTION
	ld [wJumptableIndex], a
	ret
Pokedex_DrawSearchScreenBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 0, 2
	lb bc, 14, 18
	call Pokedex_PlaceBorder
	hlcoord 0, 1
	ld de, .Title
	call Pokedex_PlaceString
	hlcoord 8, 4
	ld de, .TypeLeftRightArrows
	call Pokedex_PlaceString
	hlcoord 8, 6
	ld de, .TypeLeftRightArrows
	call Pokedex_PlaceString
	hlcoord 3, 4
	ld de, .Types
	call PlaceString
	hlcoord 3, 13
	ld de, .Menu
	call PlaceString
	ret

.Title:
	db $3b, " SEARCH ", $3c, -1

.TypeLeftRightArrows:
	db $3d, "        ", $3e, -1

.Types:
	db   "TYPE1"
	next "TYPE2"
	db   "@"

.Menu:
	db   "BEGIN SEARCH!!"
	next "CANCEL"
	db   "@"

Pokedex_DrawSearchResultsScreenBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 0, 0
	lb bc, 7, 7
	call Pokedex_PlaceBorder
	hlcoord 0, 11
	lb bc, 5, 18
	call Pokedex_PlaceBorder
	hlcoord 1, 12
	ld de, .BottomWindowText
	call PlaceString
	ld de, wDexSearchResultCount
	hlcoord 1, 16
	lb bc, 1, 3
	call PrintNum
	hlcoord 8, 0
	ld [hl], $59
	hlcoord 8, 1
	ld b, 7
	ld a, $5a
	call Pokedex_FillColumn
	hlcoord 8, 8
	ld [hl], $53
	hlcoord 8, 9
	ld [hl], $69
	hlcoord 8, 10
	ld [hl], $6a
	call Pokedex_PlaceFrontpicTopLeftCorner
	ret

.BottomWindowText:
	db   "SEARCH RESULTS"
	next "  TYPE"
	next "    FOUND!"
	db   "@"

Pokedex_PlaceSearchResultsTypeStrings:
	ld a, [wDexSearchMonType1]
	hlcoord 0, 14
	call Pokedex_PlaceTypeString
	ld a, [wDexSearchMonType1]
	ld b, a
	ld a, [wDexSearchMonType2]
	and a
	jr z, .done
	cp b
	jr z, .done
	hlcoord 2, 15
	call Pokedex_PlaceTypeString
	hlcoord 1, 15
	ld [hl], "/"
.done
	ret

Pokedex_DrawUnownModeBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 2, 1
	lb bc, 10, 13
	call Pokedex_PlaceBorder
	hlcoord 2, 14
	lb bc, 1, 13
	call Pokedex_PlaceBorder
	hlcoord 2, 15
	ld [hl], $3d
	hlcoord 16, 15
	ld [hl], $3e
	hlcoord 6, 5
	call Pokedex_PlaceFrontpicAtHL
	ld de, 0
	ld b, 0
	ld c, NUM_UNOWN
.loop
	ld hl, wUnownDex
	add hl, de
	ld a, [hl]
	and a
	jr z, .done
	push af
	ld hl, UnownModeLetterAndCursorCoords
rept 4
	add hl, de
endr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	add FIRST_UNOWN_CHAR - 1 ; Unown A
	ld [hl], a
	inc de
	inc b
	dec c
	jr nz, .loop
.done
	ld a, b
	ld [wDexUnownCount], a
	ret

UnownModeLetterAndCursorCoords:
; entries correspond to Unown forms
;           letter, cursor
	dwcoord   4,11,   3,11 ; A
	dwcoord   4,10,   3,10 ; B
	dwcoord   4, 9,   3, 9 ; C
	dwcoord   4, 8,   3, 8 ; D
	dwcoord   4, 7,   3, 7 ; E
	dwcoord   4, 6,   3, 6 ; F
	dwcoord   4, 5,   3, 5 ; G
	dwcoord   4, 4,   3, 4 ; H
	dwcoord   4, 3,   3, 2 ; I
	dwcoord   5, 3,   5, 2 ; J
	dwcoord   6, 3,   6, 2 ; K
	dwcoord   7, 3,   7, 2 ; L
	dwcoord   8, 3,   8, 2 ; M
	dwcoord   9, 3,   9, 2 ; N
	dwcoord  10, 3,  10, 2 ; O
	dwcoord  11, 3,  11, 2 ; P
	dwcoord  12, 3,  12, 2 ; Q
	dwcoord  13, 3,  13, 2 ; R
	dwcoord  14, 3,  15, 2 ; S
	dwcoord  14, 4,  15, 4 ; T
	dwcoord  14, 5,  15, 5 ; U
	dwcoord  14, 6,  15, 6 ; V
	dwcoord  14, 7,  15, 7 ; W
	dwcoord  14, 8,  15, 8 ; X
	dwcoord  14, 9,  15, 9 ; Y
	dwcoord  14,10,  15,10 ; Z

Pokedex_FillBackgroundColor2:
	hlcoord 0, 0
	ld a, $32
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	call ByteFill
	ret

Pokedex_PlaceFrontpicTopLeftCorner:
	hlcoord 1, 1
Pokedex_PlaceFrontpicAtHL:
	xor a
	ld b, $7
.row
	ld c, $7
	push af
	push hl
.col
	ld [hli], a
	add $7
	dec c
	jr nz, .col
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	pop af
	inc a
	dec b
	jr nz, .row
	ret

Pokedex_PlaceString:
.loop
	ld a, [de]
	cp -1
	ret z
	inc de
	ld [hli], a
	jr .loop

Pokedex_PlaceBorder:
	push hl
	ld a, $33
	ld [hli], a
	ld d, $34
	call .FillRow
	ld a, $35
	ld [hl], a
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
.loop
	push hl
	ld a, $36
	ld [hli], a
	ld d, $7f
	call .FillRow
	ld a, $37
	ld [hl], a
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .loop
	ld a, $38
	ld [hli], a
	ld d, $39
	call .FillRow
	ld a, $3a
	ld [hl], a
	ret

.FillRow:
	ld e, c
.row_loop
	ld a, e
	and a
	ret z
	ld a, d
	ld [hli], a
	dec e
	jr .row_loop

Pokedex_PrintListing:
; Prints the list of Pokémon on the main Pokédex screen.

; ; This check is completely useless.
; 	ld a, [wCurDexMode]
; 	cp DEXMODE_OLD
; 	jr z, .okay
; 	ld c, 11
; 	jr .resume
; .okay
; 	ld c, 11
; ; End useless check

; .resume
	ld c, 11
; Clear (2 * [wDexListingHeight] + 1) by 11 box starting at 0,1
	hlcoord 0, 1
	ld a, [wDexListingHeight]
	add a
	inc a
	ld b, a
	ld a, " "
	call Pokedex_FillBox

; Load de with wPokedexOrder + [wDexListingScrollOffset]
	ld a, [wDexListingScrollOffset]
	ld e, a
	ld d, 0
	ld hl, wPokedexOrder
	add hl, de
	ld e, l
	ld d, h
	hlcoord 0, 2
	ld a, [wDexListingHeight]
.loop
	push af
	ld a, [de]
	ld [wTempSpecies], a ; also sets wNamedObjectIndex
	assert wTempSpecies == wNamedObjectIndex
	push de
	push hl
	call .PrintEntry
	pop hl
	ld de, 2 * SCREEN_WIDTH
	add hl, de
	pop de
	inc de
	pop af
	dec a
	jr nz, .loop
	call Pokedex_LoadSelectedMonTiles
	call Pokedex_PrintSelectedNumber
	ret

.PrintEntry:
; Prints one entry in the list of Pokémon on the main Pokédex screen.
	and a
	ret z
	call Pokedex_PrintNumberIfOldMode
	call Pokedex_PlaceDefaultStringIfNotSeen
	ret c
	call Pokedex_PlaceCaughtSymbolIfCaught
	push hl
	call GetPokemonName
	pop hl
	call PlaceString
	ret

Pokedex_PrintSelectedNumber:
	ld a, [wJumptableIndex]
	cp DEXSTATE_DEX_ENTRY_SCR
	ret nc
	call Pokedex_GetSelectedMon
	ld [wTempSpecies], a
	ld hl, wStringBuffer3
	ld a, "N"
	ld [hli], a
	ld a, "o"
	ld [hli], a
	ld a, "."
	ld [hli], a
	ld a, " "
	ld [hli], a
	ld de, wTempSpecies
	lb bc, PRINTNUM_LEADINGZEROS | 1, 3
	call PrintNum
	ld hl, wStringBuffer3
	debgcoord 1, 10, vBGMap0
	ld c, 7
.vram_loop
	ldh a, [rSTAT]
	and %10
	jr nz, .vram_loop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .vram_loop
	ret
	
;Pokedex_PrintSelectedNumber:
;	call Pokedex_GetSelectedMon
;	ld [wTempSpecies], a
;	ld hl, wStringBuffer3
;	ld a, "N"
;	ld [hli], a
;	ld a, "o"
;	ld [hli], a
;	ld a, "."
;	ld [hli], a
;	ld a, " "
;	ld [hli], a
;	ld de, wTempSpecies
;	lb bc, PRINTNUM_LEADINGZEROS | 1, 3
;	call PrintNum
;	ld hl, wStringBuffer3
;	debgcoord 1, 10, vBGMap0
;	ld c, 7
;.vram_loop
;	ldh a, [rSTAT]
;	and %10
;	jr nz, .vram_loop
;	ld a, [hli]
;	ld [de], a
;	inc de
;	dec c
;	jr nz, .vram_loop
;	ret

Pokedex_ClearSelectedNumber:
	debgcoord 1, 10, vBGMap0
	ld c, 7
.vram_loop
	ldh a, [rSTAT]
	and %10
	jr nz, .vram_loop
	ld a, " "
	ld [de], a
	inc de
	dec c
	jr nz, .vram_loop
	ret

Pokedex_PrintNumberIfOldMode:
	ld a, [wCurDexMode]
	cp DEXMODE_OLD
	jr z, .printnum
	ret

.printnum
	push hl
	ld de, -SCREEN_WIDTH
	add hl, de
	ld de, wTempSpecies
	lb bc, PRINTNUM_LEADINGZEROS | 1, 3
	call PrintNum
	pop hl
	ret

Pokedex_PlaceCaughtSymbolIfCaught:
	call Pokedex_CheckCaught
	jr nz, .place_caught_symbol
	inc hl
	ret

.place_caught_symbol
	ld a, $4f
	ld [hli], a
	ret

Pokedex_PlaceDefaultStringIfNotSeen:
	call Pokedex_CheckSeen
	ret nz
	inc hl
	ld de, .NameNotSeen
	call PlaceString
	scf
	ret

.NameNotSeen:
	db "-----@"

Pokedex_DrawFootprint:
	ld a, [wPokedexEntryType]
	cp DEXENTRY_PICS
	jr z, .pics_footprint
	hlcoord 18, 1
	jr .draw
.pics_footprint
	hlcoord 9, 3
.draw
	ld a, $6d
	ld [hli], a
	inc a
	ld [hl], a
	ld de, SCREEN_WIDTH - 1
	add hl, de
	ld a, $6f
	ld [hli], a
	inc a
	ld [hl], a
	ret


Pokedex_GetSelectedMon:
; Gets the species of the currently selected Pokémon. This corresponds to the
; position of the cursor in the main listing, but this function can be used
; on all Pokédex screens.
	ld a, [wDexListingCursor]
	ld hl, wDexListingScrollOffset
	add [hl]
	ld e, a
	ld d, 0
	ld hl, wPokedexOrder
	add hl, de
	ld a, [hl]
	ld [wTempSpecies], a
	ret

Pokedex_CheckCaught:
	push de
	push hl
	ld a, [wTempSpecies]
	dec a
	call CheckCaughtMon
	pop hl
	pop de
	ret

Pokedex_CheckSeen:
	push de
	push hl
	ld a, [wTempSpecies]
	dec a
	call CheckSeenMon
	; ld a, 1 ; DEBUG, to unlock all unseen mon
	; and a ; DEBUG, to unlock all unseen mon
	pop hl
	pop de
	ret

Pokedex_OrderMonsByMode:
	ld hl, wPokedexOrder
	ld bc, wPokedexOrderEnd - wPokedexOrder
	xor a
	call ByteFill
	ld a, [wCurDexMode]
	ld hl, .Jumptable
	call Pokedex_LoadPointer
	jp hl

.Jumptable:
	dw .NewMode
	dw .OldMode
	dw Pokedex_ABCMode

.NewMode:
	ld de, NewPokedexOrder
	ld hl, wPokedexOrder
	ld c, NUM_POKEMON
.loopnew
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .loopnew
	call .FindLastSeen
	ret

.OldMode:
	ld hl, wPokedexOrder
	ld a, $1
	ld c, NUM_POKEMON
.loopold
	ld [hli], a
	inc a
	dec c
	jr nz, .loopold
	call .FindLastSeen
	ret

.FindLastSeen:
	ld hl, wPokedexOrder + NUM_POKEMON - 1
	ld d, NUM_POKEMON
	ld e, d
.loopfindend
	ld a, [hld]
	ld [wTempSpecies], a
	call Pokedex_CheckSeen
	jr nz, .foundend
	dec d
	dec e
	jr nz, .loopfindend
.foundend
	ld a, d
	ld [wDexListingEnd], a
	ret

Pokedex_ABCMode:
	xor a
	ld [wDexListingEnd], a
	ld hl, wPokedexOrder
	ld de, AlphabeticalPokedexOrder
	ld c, NUM_POKEMON
.loop1abc
	push bc
	ld a, [de]
	ld [wTempSpecies], a
	call Pokedex_CheckSeen
	jr z, .skipabc
	ld a, [wTempSpecies]
	ld [hli], a
	ld a, [wDexListingEnd]
	inc a
	ld [wDexListingEnd], a

.skipabc
	inc de
	pop bc
	dec c
	jr nz, .loop1abc
	ld a, [wDexListingEnd]
	ld c, 0
.loop2abc
	cp NUM_POKEMON
	jr z, .doneabc
	ld [hl], c
	inc hl
	inc a
	jr .loop2abc

.doneabc
	ret

INCLUDE "data/pokemon/dex_order_alpha.asm"

INCLUDE "data/pokemon/dex_order_new.asm"

Pokedex_DisplayModeDescription:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, 18
	call Pokedex_PlaceBorder
	ld a, [wDexArrowCursorPosIndex]
	ld hl, .Modes
	call Pokedex_LoadPointer
	ld e, l
	ld d, h
	hlcoord 1, 14
	call Pokedex_PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ret

.Modes:
	dw .NayDexInfo
	dw .NewMode
	dw .OldMode
	dw .ABCMode
	dw .Color
	dw .UnownMode

.NayDexInfo:	
	db   $41, $42, $43, $56, " FULL AREA MAP", $37, $36, \
		 "                  ", $37, $36, \
		 $48, $49, $4a, $56, " TOGGLE SHINY", -1	

.NewMode:
	db   "<PK><MN> are listed by  ", $37, $36, \
		 "                  ", $37, $36, \
		 "evolution type.", -1

.OldMode:
	db   "<PK><MN> are listed by  ", $37, $36, \
		 "                  ", $37, $36, \
		 "official type.", -1

.ABCMode:
	db   "<PK><MN> are listed     ", $37, $36, \
		 "                  ", $37, $36, \
		 "alphabetically.", -1

.Color
	db   "Change the color  ", $37, $36, \
		 "                  ", $37, $36, \
		 "of the border.", -1

.UnownMode:
	db   "UNOWN are listed  ", $37, $36, \
		 "                  ", $37, $36, \
		 "in catching order.", -1

Pokedex_DisplayChangingModesMessage:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, 18
	call Pokedex_PlaceBorder
	ld de, String_ChangingModesPleaseWait
	hlcoord 1, 14
	call PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ld c, 64
	call DelayFrames
	ld de, SFX_CHANGE_DEX_MODE
	call PlaySFX
	ld c, 64
	call DelayFrames
	ret

String_ChangingModesPleaseWait:
	db   "Changing modes."
	next "Please wait.@"

Pokedex_UpdateSearchMonType:
	ld a, [wDexArrowCursorPosIndex]
	cp 2
	jr nc, .no_change
	ld hl, hJoyLast
	ld a, [hl]
	and D_LEFT
	jr nz, Pokedex_PrevSearchMonType
	ld a, [hl]
	and D_RIGHT
	jr nz, Pokedex_NextSearchMonType
.no_change
	and a
	ret

Pokedex_PrevSearchMonType:
	ld a, [wDexArrowCursorPosIndex]
	and a
	jr nz, .type2

	ld hl, wDexSearchMonType1
	ld a, [hl]
	cp 1
	jr z, .wrap_around
	dec [hl]
	jr .done

.type2
	ld hl, wDexSearchMonType2
	ld a, [hl]
	and a
	jr z, .wrap_around
	dec [hl]
	jr .done

.wrap_around
	ld [hl], NUM_TYPES

.done
	scf
	ret

Pokedex_NextSearchMonType:
	ld a, [wDexArrowCursorPosIndex]
	and a
	jr nz, .type2

	ld hl, wDexSearchMonType1
	ld a, [hl]
	cp NUM_TYPES
	jr nc, .type1_wrap_around
	inc [hl]
	jr .done
.type1_wrap_around
	ld [hl], 1
	jr .done

.type2
	ld hl, wDexSearchMonType2
	ld a, [hl]
	cp NUM_TYPES
	jr nc, .type2_wrap_around
	inc [hl]
	jr .done
.type2_wrap_around
	ld [hl], 0

.done
	scf
	ret

Pokedex_PlaceSearchScreenTypeStrings:
	xor a
	ldh [hBGMapMode], a
	hlcoord 9, 3
	lb bc, 4, 8
	ld a, " "
	call Pokedex_FillBox
	ld a, [wDexSearchMonType1]
	hlcoord 9, 4
	call Pokedex_PlaceTypeString
	ld a, [wDexSearchMonType2]
	hlcoord 9, 6
	call Pokedex_PlaceTypeString
	ld a, $1
	ldh [hBGMapMode], a
	ret

Pokedex_PlaceTypeString:
	push hl
	ld e, a
	ld d, 0
	ld hl, PokedexTypeSearchStrings
rept POKEDEX_TYPE_STRING_LENGTH
	add hl, de
endr
	ld e, l
	ld d, h
	pop hl
	call PlaceString
	ret

INCLUDE "data/types/search_strings.asm"

Pokedex_SearchForMons:
	ld a, [wDexSearchMonType2]
	and a
	call nz, .Search
	ld a, [wDexSearchMonType1]
	and a
	call nz, .Search
	ret

.Search:
	dec a
	ld e, a
	ld d, 0
	ld hl, PokedexTypeSearchConversionTable
	add hl, de
	ld a, [hl]
	ld [wDexConvertedMonType], a
	ld hl, wPokedexOrder
	ld de, wPokedexOrder
	ld c, NUM_POKEMON
	xor a
	ld [wDexSearchResultCount], a
.loop
	push bc
	ld a, [hl]
	and a
	jr z, .next_mon
	ld [wTempSpecies], a
	ld [wCurSpecies], a
	; call Pokedex_CheckCaught
	call Pokedex_CheckSeen
	jr z, .next_mon
	push hl
	push de
	call GetBaseData
	pop de
	pop hl
	ld a, [wDexConvertedMonType]
	ld b, a
	ld a, [wBaseType1]
	cp b
	jr z, .match_found
	ld a, [wBaseType2]
	cp b
	jr nz, .next_mon

.match_found
	ld a, [wTempSpecies]
	ld [de], a
	inc de
	ld a, [wDexSearchResultCount]
	inc a
	ld [wDexSearchResultCount], a

.next_mon
	inc hl
	pop bc
	dec c
	jr nz, .loop

	ld l, e
	ld h, d
	ld a, [wDexSearchResultCount]
	ld c, 0

.zero_remaining_mons
	cp NUM_POKEMON
	jr z, .done
	ld [hl], c
	inc hl
	inc a
	jr .zero_remaining_mons

.done
	ret

INCLUDE "data/types/search_types.asm"

Pokedex_DisplayTypeNotFoundMessage:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, 18
	call Pokedex_PlaceBorder
	ld de, .TypeNotFound
	hlcoord 1, 14
	call PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ld c, $80
	call DelayFrames
	ret

.TypeNotFound:
	db   "The specified type"
	next "was not found.@"

Pokedex_UpdateCursorOAM:
	ld a, [wCurDexMode]
	cp DEXMODE_OLD
	jp z, Pokedex_PutOldModeCursorOAM
	call Pokedex_PutNewModeABCModeCursorOAM
	call Pokedex_PutScrollbarOAM
	ret

.old_mode
	call Pokedex_PutOldModeCursorOAM
	call Pokedex_PrintSelectedNumber
	ret

Pokedex_PutOldModeCursorOAM:
	ld hl, .CursorOAM
	ld a, [wDexListingCursor]
	or a
	jr nz, .okay
	ld hl, .CursorAtTopOAM
.okay
	call Pokedex_LoadCursorOAM
	ret

.CursorOAM:
	dbsprite  9,  3, -1,  0, $30, 7
	dbsprite  9,  2, -1,  0, $31, 7
	dbsprite 10,  2, -1,  0, $32, 7
	dbsprite 11,  2, -1,  0, $32, 7
	dbsprite 12,  2, -1,  0, $32, 7
	dbsprite 13,  2, -1,  0, $33, 7
	dbsprite 16,  2, -2,  0, $33, 7 | X_FLIP
	dbsprite 17,  2, -2,  0, $32, 7 | X_FLIP
	dbsprite 18,  2, -2,  0, $32, 7 | X_FLIP
	dbsprite 19,  2, -2,  0, $32, 7 | X_FLIP
	dbsprite 20,  2, -2,  0, $31, 7 | X_FLIP
	dbsprite 20,  3, -2,  0, $30, 7 | X_FLIP
	dbsprite  9,  4, -1,  0, $30, 7 | Y_FLIP
	dbsprite  9,  5, -1,  0, $31, 7 | Y_FLIP
	dbsprite 10,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 11,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 12,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 13,  5, -1,  0, $33, 7 | Y_FLIP
	dbsprite 16,  5, -2,  0, $33, 7 | X_FLIP | Y_FLIP
	dbsprite 17,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 18,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 19,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  5, -2,  0, $31, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  4, -2,  0, $30, 7 | X_FLIP | Y_FLIP
	db -1

.CursorAtTopOAM:
; OAM data for when the cursor is at the top of the list. The tiles at the top
; are cut off so they don't show up outside the list area.
	dbsprite  9,  3, -1,  0, $30, 7
	dbsprite  9,  2, -1,  0, $34, 7
	dbsprite 10,  2, -1,  0, $35, 7
	dbsprite 11,  2, -1,  0, $35, 7
	dbsprite 12,  2, -1,  0, $35, 7
	dbsprite 13,  2, -1,  0, $36, 7
	dbsprite 16,  2, -2,  0, $36, 7 | X_FLIP
	dbsprite 17,  2, -2,  0, $35, 7 | X_FLIP
	dbsprite 18,  2, -2,  0, $35, 7 | X_FLIP
	dbsprite 19,  2, -2,  0, $35, 7 | X_FLIP
	dbsprite 20,  2, -2,  0, $34, 7 | X_FLIP
	dbsprite 20,  3, -2,  0, $30, 7 | X_FLIP
	dbsprite  9,  4, -1,  0, $30, 7 | Y_FLIP
	dbsprite  9,  5, -1,  0, $31, 7 | Y_FLIP
	dbsprite 10,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 11,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 12,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 13,  5, -1,  0, $33, 7 | Y_FLIP
	dbsprite 16,  5, -2,  0, $33, 7 | X_FLIP | Y_FLIP
	dbsprite 17,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 18,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 19,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  5, -2,  0, $31, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  4, -2,  0, $30, 7 | X_FLIP | Y_FLIP
	db -1

Pokedex_PutNewModeABCModeCursorOAM:
	ld hl, .CursorOAM
	call Pokedex_LoadCursorOAM
	ret

.CursorOAM:
	dbsprite  9,  3, -1,  3, $30, 7
	dbsprite  9,  2, -1,  3, $31, 7
	dbsprite 10,  2, -1,  3, $32, 7
	dbsprite 11,  2, -1,  3, $32, 7
	dbsprite 12,  2, -1,  3, $33, 7
	dbsprite 16,  2,  0,  3, $33, 7 | X_FLIP
	dbsprite 17,  2,  0,  3, $32, 7 | X_FLIP
	dbsprite 18,  2,  0,  3, $32, 7 | X_FLIP
	dbsprite 19,  2,  0,  3, $31, 7 | X_FLIP
	dbsprite 19,  3,  0,  3, $30, 7 | X_FLIP
	dbsprite  9,  4, -1,  3, $30, 7 | Y_FLIP
	dbsprite  9,  5, -1,  3, $31, 7 | Y_FLIP
	dbsprite 10,  5, -1,  3, $32, 7 | Y_FLIP
	dbsprite 11,  5, -1,  3, $32, 7 | Y_FLIP
	dbsprite 12,  5, -1,  3, $33, 7 | Y_FLIP
	dbsprite 16,  5,  0,  3, $33, 7 | X_FLIP | Y_FLIP
	dbsprite 17,  5,  0,  3, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 18,  5,  0,  3, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 19,  5,  0,  3, $31, 7 | X_FLIP | Y_FLIP
	dbsprite 19,  4,  0,  3, $30, 7 | X_FLIP | Y_FLIP
	db -1

Pokedex_UpdateSearchResultsCursorOAM:
	ld a, [wCurDexMode]
	cp DEXMODE_OLD
	jp z, Pokedex_PutOldModeCursorOAM
	ld hl, .CursorOAM
	call Pokedex_LoadCursorOAM
	ret

.CursorOAM:
	dbsprite  9,  3, -1,  3, $30, 7
	dbsprite  9,  2, -1,  3, $31, 7
	dbsprite 10,  2, -1,  3, $32, 7
	dbsprite 11,  2, -1,  3, $32, 7
	dbsprite 12,  2, -1,  3, $32, 7
	dbsprite 13,  2, -1,  3, $33, 7
	dbsprite 16,  2, -2,  3, $33, 7 | X_FLIP
	dbsprite 17,  2, -2,  3, $32, 7 | X_FLIP
	dbsprite 18,  2, -2,  3, $32, 7 | X_FLIP
	dbsprite 19,  2, -2,  3, $32, 7 | X_FLIP
	dbsprite 20,  2, -2,  3, $31, 7 | X_FLIP
	dbsprite 20,  3, -2,  3, $30, 7 | X_FLIP
	dbsprite  9,  4, -1,  3, $30, 7 | Y_FLIP
	dbsprite  9,  5, -1,  3, $31, 7 | Y_FLIP
	dbsprite 10,  5, -1,  3, $32, 7 | Y_FLIP
	dbsprite 11,  5, -1,  3, $32, 7 | Y_FLIP
	dbsprite 12,  5, -1,  3, $32, 7 | Y_FLIP
	dbsprite 13,  5, -1,  3, $33, 7 | Y_FLIP
	dbsprite 16,  5, -2,  3, $33, 7 | X_FLIP | Y_FLIP
	dbsprite 17,  5, -2,  3, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 18,  5, -2,  3, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 19,  5, -2,  3, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  5, -2,  3, $31, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  4, -2,  3, $30, 7 | X_FLIP | Y_FLIP
	db -1

Pokedex_LoadCursorOAM:
	ld de, wShadowOAMSprite00
.loop
	ld a, [hl]
	cp -1
	ret z
	ld a, [wDexListingCursor]
	and $7
	swap a
	add [hl] ; y
	inc hl
	ld [de], a
	inc de
	ld a, [hli] ; x
	ld [de], a
	inc de
	ld a, [hli] ; tile id
	ld [de], a
	inc de
	ld a, [hli] ; attributes
	ld [de], a
	inc de
	jr .loop

Pokedex_PutScrollbarOAM:
; Writes the OAM data for the scrollbar in the new mode and ABC mode.
	push de
	ld a, [wDexListingEnd]
	dec a
	ld e, a
	ld a, [wDexListingCursor]
	ld hl, wDexListingScrollOffset
	add [hl]
	cp e
	jr z, .max
	ld hl, 0
	ld bc, 121 ; max y - min y
	call AddNTimes
	ld e, l
	ld d, h
	ld b, 0
	ld a, d
	or e
	jr z, .done
	ld a, [wDexListingEnd]
	ld c, a
.loop
	ld a, e
	sub c
	ld e, a
	ld a, d
	sbc 0
	ld d, a
	jr c, .done
	inc b
	jr .loop
.max
	ld b, 121 ; max y - min y
.done
	ld a, 20 ; min y
	add b
	pop hl
	ld [hli], a
	ld a, 161 ; x
	ld [hli], a
	ld a, $3f ; $0f ; tile id
	ld [hli], a
	ld [hl], 0 ; attributes
	ret

Pokedex_InitArrowCursor:
	xor a
	ld [wDexArrowCursorPosIndex], a
	ld [wDexArrowCursorDelayCounter], a
	ld [wDexArrowCursorBlinkCounter], a
	ret

Pokedex_MoveArrowCursor:
; bc = [de] - 1
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	dec a
	ld c, a
	inc de
	call Pokedex_BlinkArrowCursor

	ld hl, hJoyPressed
	ld a, [hl]
	and D_LEFT | D_UP
	and b
	jr nz, .move_left_or_up
	ld a, [hl]
	and D_RIGHT | D_DOWN
	and b
	jr nz, .move_right_or_down
	ld a, [hl]
	and SELECT
	and b
	jr nz, .select
	call Pokedex_ArrowCursorDelay
	jr c, .no_action
	ld hl, hJoyLast
	ld a, [hl]
	and D_LEFT | D_UP
	and b
	jr nz, .move_left_or_up
	ld a, [hl]
	and D_RIGHT | D_DOWN
	and b
	jr nz, .move_right_or_down
	jr .no_action

.move_left_or_up
	ld a, [wDexArrowCursorPosIndex]
	and a
	jr z, .no_action
	call Pokedex_GetArrowCursorPos
	ld [hl], " "
	ld hl, wDexArrowCursorPosIndex
	dec [hl]
	jr .update_cursor_pos

.move_right_or_down
	ld a, [wDexArrowCursorPosIndex]
	cp c
	jr nc, .no_action
	call Pokedex_GetArrowCursorPos
	ld [hl], " "
	ld hl, wDexArrowCursorPosIndex
	inc [hl]

.update_cursor_pos
	call Pokedex_GetArrowCursorPos
	ld [hl], "▶"
	ld a, 12
	ld [wDexArrowCursorDelayCounter], a
	xor a
	ld [wDexArrowCursorBlinkCounter], a
	scf
	ret

.no_action
	and a
	ret

.select
	call Pokedex_GetArrowCursorPos
	ld [hl], " "
	ld a, [wDexArrowCursorPosIndex]
	cp c
	jr c, .update
	ld a, -1
.update
	inc a
	ld [wDexArrowCursorPosIndex], a
	jr .update_cursor_pos

Pokedex_GetArrowCursorPos:
	ld a, [wDexArrowCursorPosIndex]
	add a
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

Pokedex_BlinkArrowCursor:
	ld hl, wDexArrowCursorBlinkCounter
	ld a, [hl]
	inc [hl]
	and $8
	jr z, .blink_on
	call Pokedex_GetArrowCursorPos
	ld [hl], " "
	ret

.blink_on
	call Pokedex_GetArrowCursorPos
	ld [hl], "▶"
	ret

Pokedex_ArrowCursorDelay:
; Updates the delay counter set when moving the arrow cursor.
; Returns whether the delay is active in carry.
	ld hl, wDexArrowCursorDelayCounter
	ld a, [hl]
	and a
	ret z

	dec [hl]
	scf
	ret

Pokedex_FillBox:
	jp FillBoxWithByte

Pokedex_BlackOutBG:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1
	ld bc, 8 palettes
	xor a
	call ByteFill
	pop af
	ldh [rSVBK], a

Pokedex_ApplyPrintPals:
	ld a, $ff
	call DmgToCgbBGPals
	call DelayFrame
	ret

Pokedex_GetSGBLayout:
	ld b, a
	call GetSGBLayout

	; Keep VRAM Bank 1 enabled on (13, 0) and (14, 0) for ► CRY on PICS page
;	ld a, [wPokedexEntryType]
;	cp DEXENTRY_PICS
;	ret nz
;	hlcoord 13, 0, wAttrmap
;	set 3, [hl]
;	inc hl
;	set 3, [hl]
	ret

Pokedex_ApplyUsualPals:
; This applies the palettes used for most Pokédex screens.
	ld a, $e4
	call DmgToCgbBGPals
	ret

Pokedex_LoadPointer:
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

Pokedex_LoadSelectedMonTiles:
; Loads the tiles of the currently selected Pokémon.
	call Pokedex_GetSelectedMon
	ld [wTempSpecies], a
	call Pokedex_CheckSeen
	jr z, .QuestionMark
	ld a, [wPokedexEntryType]
	cp DEXENTRY_PICS
	jr nz, .default_unown
	ld a, [wUnownLetter]
	and a
	jr nz, .keep_unown_letter
.default_unown
	ld a, [wFirstUnownSeen]
	and a
	jr nz, .got_default_unown
	ld a, UNOWN_A
.got_default_unown
	ld [wUnownLetter], a
.keep_unown_letter
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	call GetBaseData
	ld de, vTiles2
	predef GetMonFrontpic
	jr .done


.QuestionMark:
	ld a, BANK(sScratch)
	call OpenSRAM
	farcall LoadQuestionMarkPic
	ld hl, vTiles2
	ld de, sScratch
	ld c, 7 * 7
	ldh a, [hROMBank]
	ld b, a
	call Get2bpp
	call CloseSRAM

.done
	call Pokedex_PrintSelectedNumber
	ret


Pokedex_LoadCurrentFootprint:
	call Pokedex_GetSelectedMon

Pokedex_LoadAnyFootprint:
	ld a, [wTempSpecies]
	dec a
	and %11111000
	srl a
	srl a
	srl a
	ld e, 0
	ld d, a
	ld a, [wTempSpecies]
	dec a
	and %111
	swap a
	add a, a
	ld l, a
	ld h, 0
	add hl, de
	ld de, Footprints
	add hl, de

	ld e, l
	ld d, h
	ld hl, vTiles2 tile $6d;$7c ; moved from $6d so $6d-$6f stay free for ► CRY
	lb bc, BANK(Footprints), 4
	call Request1bpp
	ret

Pokedex_LoadGFX:
	call Pokedex_LoadPageNums
	call DisableLCD
	ld hl, vTiles2
	ld bc, $31 tiles
	xor a
	call ByteFill
	call Pokedex_LoadInvertedFont
	call LoadFontsExtra
	ld hl, vTiles2 tile $60
	ld bc, $20 tiles
	call Pokedex_InvertTiles
	ld hl, vTiles2 tile " "
	ld bc, 1 tiles
	xor a
	call ByteFill
	call Pokedex_CheckSGB
	jr nz, .LoadPokedexLZ
	farcall LoadSGBPokedexGFX
	jr .LoadPokedexSlowpokeLZ

.LoadPokedexLZ:
	ld a, BANK(PokedexLZ)
	ld hl, PokedexLZ
	ld de, vTiles2 tile $31
	call FarDecompress

.LoadPokedexSlowpokeLZ:
	ld a, BANK(PokedexSlowpokeLZ)
	ld hl, PokedexSlowpokeLZ
	ld de, vTiles0
	call FarDecompress
	
	ld hl, vTiles0 tile $3f
	ld de, vTiles0 tile 15
	lb bc, BANK(vTiles0), 1 ; tile
	call Get2bpp

	ld a, 6
	call SkipMusic
	call EnableLCD
	ret

Pokedex_LoadPageNums:
; load pagenum & custom Pokédex UI tiles into VRAM Bank 1 (vTiles2)
; LCD must be enabled before Request2bpp or the game will hang/crash!
	ldh a, [rLCDC]
	push af ; preserve LCDC state to restore on exit
	bit rLCDC_ENABLE, a
	jr nz, .lcdalreadyon
	call EnableLCD

.lcdalreadyon
	ld a, $1
	ldh [rVBK], a ; switch to VRAM Bank 1

	; Load "(A)" prompt ($60) + "P.1"–"P.0" ($61–$6c) + horizontal orange divider ($6d)
	ld de, Pokedex_PageNumTiles tile 0
	ld hl, vTiles2 tile $60
	lb bc, BANK(Pokedex_PageNumTiles), 14 ; tiles 0..13 -> VRAM Bank 1 $60..$6d
	call Request2bpp

; ; corner of box (unused)
	; ld de, Pokedex_PageNumTiles tile 16
	; ld hl, vTiles2 tile $6f
	; lb bc, BANK(Pokedex_PageNumTiles), 1
	; call Request2bpp

	; Load plain horizontal orange divider line into VRAM Bank 1 $4e
	ld de, Pokedex_PageNumTiles tile 13
	ld hl, vTiles2 tile $4e
	lb bc, BANK(Pokedex_PageNumTiles), 1 ; tile 13 -> VRAM Bank 1 $4e
	call Request2bpp

; ; vertical line (unused)
; 	ld de, Pokedex_PageNumTiles tile 15
; 	ld hl, vTiles2 tile $5a
; 	lb bc, BANK(Pokedex_PageNumTiles), 1
; 	call Request2bpp

	; Load solid black tile into VRAM Bank 1 $7f (used for blank/space background cells)
	ld de, Pokedex_ExtraTiles tile 31
	ld hl, vTiles2 tile $7f
	lb bc, BANK(Pokedex_ExtraTiles), 1 ; tile 31 -> VRAM Bank 1 $7f
	call Request2bpp

	; Load secondary page-number digits (".5.6.7.0.9.+") into VRAM Bank 1 $70–$76
	ld de, Pokedex_ExtraTiles tile 38
	ld hl, vTiles2 tile $70
	lb bc, BANK(Pokedex_ExtraTiles), 7 ; tiles 38..44 -> VRAM Bank 1 $70..$76
	call Request2bpp

	; Load "▶ CRY" button label (Row 1, Cols 4–5 of Pokedex_ExtraTiles) into VRAM Bank 1 $50–$51
;	ld de, Pokedex_ExtraTiles tile 19
;	ld hl, vTiles2 tile $50
;	lb bc, BANK(Pokedex_ExtraTiles), 2 ; tiles 24..25 -> VRAM Bank 1 $50..$51
;	call Request2bpp

	ld a, $0
	ldh [rVBK], a ; switch back to VRAM Bank 0
	pop af
	ldh [rLCDC], a ; restore original LCDC state
	ret


Pokedex_LoadInversedFont:
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles1
	lb bc, BANK(FontInversed), 128 ; $80 tiles
	ld de, FontInversed
	call Request1bpp

	ld a, $0
	ldh [rVBK], a
	ret

Pokedex_LoadInvertedFont:
	call LoadStandardFont
	ld hl, vTiles1
	ld bc, $80 tiles

Pokedex_InvertTiles:
.loop
	ld a, [hl]
	xor $ff
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

Pokedex_CheckSGB:
	ldh a, [hCGB]
	or a
	ret nz
	ldh a, [hSGB]
	dec a
	ret

Pokedex_LoadUnownFont:
	ld a, BANK(sScratch)
	call OpenSRAM
	ld hl, UnownFont
	; sScratch + $188 was the address of sDecompressBuffer in pokegold
	ld de, sScratch + $188
	ld bc, 39 tiles
	ld a, BANK(UnownFont)
	call FarCopyBytes
	ld hl, sScratch + $188
	ld bc, (NUM_UNOWN + 1) tiles
	call Pokedex_InvertTiles
	ld de, sScratch + $188
	ld hl, vTiles2 tile FIRST_UNOWN_CHAR
	lb bc, BANK(Pokedex_LoadUnownFont), NUM_UNOWN + 1
	call Request2bpp
	call CloseSRAM
	ret

Pokedex_LoadUnownFrontpicTiles:
	ld a, [wUnownLetter]
	push af
	ld a, [wDexCurUnownIndex]
	ld e, a
	ld d, 0
	ld hl, wUnownDex
	add hl, de
	ld a, [hl]
	ld [wUnownLetter], a
	ld a, UNOWN
	ld [wCurPartySpecies], a
	call GetBaseData
	ld de, vTiles2 tile $00
	predef GetMonFrontpic
	pop af
	ld [wUnownLetter], a
	ret

_NewPokedexEntry:
	xor a
	ldh [hBGMapMode], a
	farcall DrawDexEntryScreenRightEdge
	call Pokedex_ResetBGMapMode
	call DisableLCD
	call LoadStandardFont
	call LoadFontsExtra
	call Pokedex_LoadGFX
	call Pokedex_LoadAnyFootprint
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_DrawFootprint
	hlcoord 0, 17
	ld [hl], $3b
	inc hl
	ld bc, 19
	ld a, " "
	call ByteFill
	farcall DisplayDexEntry
	call EnableLCD
	call WaitBGMap
	call GetBaseData
	ld de, vTiles2
	predef GetMonFrontpic
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	ld a, [wCurPartySpecies]
	call PlayMonCry
	ret

Pokedex_SetBGMapMode3:
	ld a, $3
	ldh [hBGMapMode], a
	ld c, 4
	call DelayFrames
	ret

Pokedex_SetBGMapMode4:
	ld a, $4
	ldh [hBGMapMode], a
	ld c, 4
	call DelayFrames
	ret

Pokedex_SetBGMapMode_3ifDMG_4ifCGB:
	ldh a, [hCGB]
	and a
	jr z, .DMG
	call Pokedex_SetBGMapMode4
.DMG:
	call Pokedex_SetBGMapMode3
	ret

Pokedex_ResetBGMapMode:
	xor a
	ldh [hBGMapMode], a
	ret

Pokedex_InitColorOption:
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_DrawColorScreenBG
	call Pokedex_InitArrowCursor
	ld a, [wCurPokedexColor]
	ld [wDexArrowCursorPosIndex], a
	call WaitBGMap
	ld a, SCGB_POKEDEX_SEARCH_OPTION
	call Pokedex_GetSGBLayout
	jp Pokedex_IncrementDexPointer
