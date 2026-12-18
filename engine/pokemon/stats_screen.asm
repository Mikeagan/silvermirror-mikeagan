	const_def 1
	const PINK_PAGE   ; 1
	const GREEN_PAGE  ; 2
	const BLUE_PAGE   ; 3
	const ORANGE_PAGE ; 4
DEF NUM_STAT_PAGES EQU const_value - 1

DEF STAT_PAGE_MASK EQU %00000111 ; Must be %00000111, NOT %00000011!

BattleStatsScreenInit:
	ld a, [wLinkMode]
	cp LINK_MOBILE
	jr nz, StatsScreenInit

	ld a, [wBattleMode]
	and a
	jr z, StatsScreenInit
	jr _MobileStatsScreenInit

StatsScreenInit:
	ld hl, StatsScreenMain
	jr StatsScreenInit_gotaddress

_MobileStatsScreenInit:
	ld hl, StatsScreenMobile
	jr StatsScreenInit_gotaddress

StatsScreenInit_gotaddress:
	ldh a, [hMapAnims]
	push af
	xor a
	ldh [hMapAnims], a ; disable overworld tile animations
	ld a, [wBoxAlignment] ; whether sprite is to be mirrorred
	push af
	ld a, [wJumptableIndex]
	ld b, a
	ld a, [wStatsScreenFlags]
	ld c, a

	push bc
	push hl
	call ClearBGPalettes
	call ClearTilemap
	call UpdateSprites
	farcall StatsScreen_LoadFont
	pop hl
	call _hl_
	call ClearBGPalettes
	call ClearTilemap
	pop bc

	; restore old values
	ld a, b
	ld [wJumptableIndex], a
	ld a, c
	ld [wStatsScreenFlags], a
	pop af
	ld [wBoxAlignment], a
	pop af
	ldh [hMapAnims], a
	ret

StatsScreenMain:
	xor a
	ld [wJumptableIndex], a
; ???
	ld [wStatsScreenFlags], a
	ld a, [wStatsScreenFlags]
	and ~STAT_PAGE_MASK
	or PINK_PAGE ; first_page
	ld [wStatsScreenFlags], a
.loop
	ld a, [wJumptableIndex]
	and ~(1 << 7)
	ld hl, StatsScreenPointerTable
	rst JumpTable
	call StatsScreen_WaitAnim
	ld a, [wJumptableIndex]
	bit 7, a
	jr z, .loop
	ret

StatsScreenMobile:
	xor a
	ld [wJumptableIndex], a
; ???
	ld [wStatsScreenFlags], a
	ld a, [wStatsScreenFlags]
	and ~STAT_PAGE_MASK
	or PINK_PAGE ; first_page
	ld [wStatsScreenFlags], a
.loop
	farcall Mobile_SetOverworldDelay
	ld a, [wJumptableIndex]
	and $7f
	ld hl, StatsScreenPointerTable
	rst JumpTable
	call StatsScreen_WaitAnim
	farcall MobileComms_CheckInactivityTimer
	jr c, .exit
	ld a, [wJumptableIndex]
	bit 7, a
	jr z, .loop

.exit
	ret

StatsScreenPointerTable:
	dw MonStatsInit       ; regular pokémon
	dw EggStatsInit       ; egg
	dw StatsScreenWaitCry
	dw EggStatsJoypad
	dw StatsScreen_LoadPage
	dw StatsScreenWaitCry
	dw MonStatsJoypad
	dw StatsScreen_Exit

StatsScreen_WaitAnim:
	ld hl, wStatsScreenFlags
	bit 6, [hl]
	jr nz, .try_anim
	bit 5, [hl]
	jr nz, .finish
	call DelayFrame
	ret

.try_anim
	farcall SetUpPokeAnim
	jr nc, .finish
	ld hl, wStatsScreenFlags
	res 6, [hl]
.finish
	ld hl, wStatsScreenFlags
	res 5, [hl]
	farcall HDMATransferTilemapToWRAMBank3
	ret

StatsScreen_SetJumptableIndex:
	ld a, [wJumptableIndex]
	and $80
	or h
	ld [wJumptableIndex], a
	ret

StatsScreen_Exit:
	ld hl, wJumptableIndex
	set 7, [hl]
	ret

MonStatsInit:
	ld hl, wStatsScreenFlags
	res 6, [hl]
	call ClearBGPalettes
	call ClearTilemap
	farcall HDMATransferTilemapToWRAMBank3
	call StatsScreen_CopyToTempMon
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .egg
	call StatsScreen_InitUpperHalf
	ld hl, wStatsScreenFlags
	set 4, [hl]
	ld h, 4
	call StatsScreen_SetJumptableIndex
	ret

.egg
	ld h, 1
	call StatsScreen_SetJumptableIndex
	ret

EggStatsInit:
	call EggStatsScreen
	ld a, [wJumptableIndex]
	inc a
	ld [wJumptableIndex], a
	ret

EggStatsJoypad:
	call StatsScreen_GetJoypad
	bit A_BUTTON_F, a
	jr nz, .quit
if DEF(_DEBUG)
	cp START
	jr z, .hatch
endc
	and D_DOWN | D_UP | A_BUTTON | B_BUTTON
	jp StatsScreen_JoypadAction

.quit
	ld h, 7
	call StatsScreen_SetJumptableIndex
	ret

if DEF(_DEBUG)
.hatch
	ld a, [wMonType]
	or a
	jr nz, .skip
	push bc
	push de
	push hl
	ld a, [wCurPartyMon]
	ld bc, PARTYMON_STRUCT_LENGTH
	ld hl, wPartyMon1Happiness
	call AddNTimes
	ld [hl], 1
	ld a, 1
	ld [wTempMonHappiness], a
	ld a, 127
	ld [wStepCount], a
	ld de, .HatchSoonString
	hlcoord 8, 17
	call PlaceString
	ld hl, wStatsScreenFlags
	set 5, [hl]
	pop hl
	pop de
	pop bc
.skip
	xor a
	jp StatsScreen_JoypadAction

.HatchSoonString:
	db "▶HATCH SOON!@"
endc

StatsScreen_LoadPage:
	call StatsScreen_LoadGFX
	ld hl, wStatsScreenFlags
	res 4, [hl]
	ld a, [wJumptableIndex]
	inc a
	ld [wJumptableIndex], a
	ret

MonStatsJoypad:
	call StatsScreen_GetJoypad
	jr nc, .next
	ld h, 0
	call StatsScreen_SetJumptableIndex
	ret

.next
	and D_DOWN | D_UP | D_LEFT | D_RIGHT | A_BUTTON | B_BUTTON
	jp StatsScreen_JoypadAction

StatsScreenWaitCry:
	call IsSFXPlaying
	ret nc
	ld a, [wJumptableIndex]
	inc a
	ld [wJumptableIndex], a
	ret

StatsScreen_CopyToTempMon:
	ld a, [wMonType]
	cp BUFFERMON
	jr nz, .not_tempmon
	ld a, [wBufferMonSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld hl, wBufferMon
	ld de, wTempMon
	ld bc, PARTYMON_STRUCT_LENGTH
	call CopyBytes
	jr .done

.not_tempmon
	farcall CopyMonToTempMon
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .done
	ld a, [wMonType]
	cp BOXMON
	jr c, .done
	farcall CalcTempmonStats
.done
	and a
	ret

StatsScreen_GetJoypad:
	call GetJoypad
	ldh a, [hJoyPressed]
	and a
	ret

StatsScreen_JoypadAction:
	push af
	ld a, [wStatsScreenFlags]
	and STAT_PAGE_MASK
	ld c, a
	pop af
	bit B_BUTTON_F, a
	jp nz, .b_button
	bit D_LEFT_F, a
	jr nz, .d_left
	bit D_RIGHT_F, a
	jr nz, .d_right
	bit A_BUTTON_F, a
	jr nz, .a_button
	bit D_UP_F, a
	jr nz, .d_up
	bit D_DOWN_F, a
	jr nz, .d_down
	jr .done

.d_down
	ld a, [wMonType]
	cp BUFFERMON
	jr z, .next_storage
	cp BOXMON
	jr nc, .done
	and a
	ld a, [wPartyCount]
	jr z, .next_mon
	ld a, [wOTPartyCount]
.next_mon
	ld b, a
	ld a, [wCurPartyMon]
	inc a
	cp b
	jr z, .done
	ld [wCurPartyMon], a
	ld b, a
	ld a, [wMonType]
	and a
	jr nz, .load_mon
	ld a, b
	inc a
	ld [wPartyMenuCursor], a
	jr .load_mon

.d_up
	ld a, [wMonType]
	cp BUFFERMON
	jr z, .prev_storage
	ld a, [wCurPartyMon]
	and a
	jr z, .done
	dec a
	ld [wCurPartyMon], a
	ld b, a
	ld a, [wMonType]
	and a
	jr nz, .load_mon
	ld a, b
	inc a
	ld [wPartyMenuCursor], a
	jr .load_mon

.a_button
	ld a, c
	cp NUM_STAT_PAGES ; must be NUM_STAT_PAGES (4), not BLUE_PAGE (3)
	jr z, .b_button
.d_right
	inc c
	ld a, NUM_STAT_PAGES ; must be NUM_STAT_PAGES (4), not BLUE_PAGE (3)
	cp c
	jr nc, .set_page
	ld c, PINK_PAGE
	jr .set_page

.d_left
	dec c
	jr nz, .set_page
	ld c, NUM_STAT_PAGES ; must be NUM_STAT_PAGES (4), not BLUE_PAGE (3)
	jr .set_page

.prev_storage
	newfarcall PrevStorageBoxMon
	jr nz, .load_storage_mon
.done
	ret

.set_page
	ld a, [wStatsScreenFlags]
	and ~STAT_PAGE_MASK
	or c
	ld [wStatsScreenFlags], a
	ld h, 4
	call StatsScreen_SetJumptableIndex
	ret

.next_storage
	newfarcall NextStorageBoxMon
	jr z, .done
.load_storage_mon
	ld a, [wBufferMonAltSpecies]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
.load_mon
	ld h, 0
	call StatsScreen_SetJumptableIndex
	ret

.b_button
	ld h, 7
	call StatsScreen_SetJumptableIndex
	ret

StatsScreen_InitUpperHalf:
	call .PlaceHPBar
	xor a
	ldh [hBGMapMode], a
	ld a, [wBaseDexNo]
	ld [wTextDecimalByte], a
	ld [wCurSpecies], a
	hlcoord 8, 0
	ld [hl], "№"
	inc hl
	ld [hl], "."
	inc hl
	hlcoord 10, 0
	lb bc, PRINTNUM_LEADINGZEROS | 1, 3
	ld de, wTextDecimalByte
	call PrintNum
	hlcoord 14, 0
	call PrintLevel
	ld hl, .NicknamePointers
	call GetNicknamePointer
	call CopyNickname
	hlcoord 8, 2
	call PlaceString
	hlcoord 17, 0 ;18, 0
	call .PlaceGenderChar
	hlcoord 9, 4
	ld a, "/"
	ld [hli], a
	ld a, [wBaseDexNo]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	call PlaceString
	call StatsScreen_PlaceHorizontalDivider
	call StatsScreen_PlacePageSwitchArrows
	call StatsScreen_PlaceShinyIcon
	
	; Show pink heart at (19, 2) across all tabs if happiness >= 220
	hlcoord 19, 2
	ld [hl], " "
	hlcoord 19, 2, wAttrmap
	ld [hl], $3 ; Pink palette (white background)
	ld a, [wTempMonHappiness]
	cp 220
	jr c, .no_happiness_heart
	hlcoord 19, 2
	ld [hl], $34 ; heart icon
.no_happiness_heart
	ret

.PlaceHPBar:
	ld hl, wTempMonHP
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld hl, wTempMonMaxHP
	ld a, [hli]
	ld d, a
	ld e, [hl]
	farcall ComputeHPBarPixels
	ld hl, wCurHPPal
	call SetHPPal
	ld b, SCGB_STATS_SCREEN_HP_PALS
	call GetSGBLayout
	call DelayFrame
	ret

.PlaceGenderChar:
	push hl
	farcall GetGender
	pop hl
	ret c
	ld a, $32 ;"♂"
	jr nz, .got_gender
	ld a, $33 ;"♀"
.got_gender
	ld [hl], a
	ret

.NicknamePointers:
	dw wPartyMonNicknames
	dw wOTPartyMonNicknames
	dw wBufferMonNickname ; unused
	dw wBufferMonNickname ; unused
	dw wBufferMonNickname ; unused
	dw wBufferMonNickname

StatsScreen_PlaceVerticalDivider: ; unreferenced
; The Japanese stats screen has a vertical divider.
	hlcoord 7, 0
	ld bc, SCREEN_WIDTH
	ld d, SCREEN_HEIGHT
.loop
	ld a, $31 ; vertical divider
	ld [hl], a
	add hl, bc
	dec d
	jr nz, .loop
	ret

StatsScreen_PlaceHorizontalDivider:
	hlcoord 0, 7
	ld b, SCREEN_WIDTH
	ld a, $62 ; horizontal divider (empty HP/exp bar)
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ret

StatsScreen_PlacePageSwitchArrows:
	hlcoord 10, 6
	ld [hl], "◀"
	hlcoord 19, 6
	ld [hl], "▶"
	ret

StatsScreen_PlaceShinyIcon:
	ld bc, wTempMonIVs
	farcall CheckShininess
	ret nc
	hlcoord 19, 0
	ld [hl], "⁂"
	ret

StatsScreen_LoadGFX:
	ld a, [wBaseDexNo]
	ld [wTempSpecies], a
	ld [wCurSpecies], a
	xor a
	ldh [hBGMapMode], a
	call .ClearBox
	call .PageTilemap
	call .LoadPals
	
	ld a, [wStatsScreenFlags]
	and STAT_PAGE_MASK
	cp ORANGE_PAGE
	jr nz, .not_orange
	hlcoord 18, 10, wAttrmap
	ld [hl], $7
	jr .attr_done
.not_orange
	hlcoord 17, 10, wAttrmap
	ld a, [hli] ; reads the exact palette of the tile right next to it (17, 10)!
	ld [hl], a  ; copies it directly into (18, 10)!
.attr_done
	ld hl, wStatsScreenFlags
	bit 4, [hl]
	jr nz, .place_frontpic
	farcall HDMATransferAttrmapToWRAMBank3
	call SetPalettes
	ret

.place_frontpic
	call StatsScreen_PlaceFrontpic
	ret

.ClearBox:
	ld a, [wStatsScreenFlags]
	and STAT_PAGE_MASK
	ld c, a
	call StatsScreen_LoadPageIndicators
	hlcoord 0, 8
	lb bc, 10, 20
	call ClearBox

	hlcoord 15, 17, wAttrmap
	xor a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

.LoadPals:
	ld a, [wStatsScreenFlags]
	and STAT_PAGE_MASK
	ld c, a
	farcall LoadStatsScreenPals
	call DelayFrame
	ld hl, wStatsScreenFlags
	set 5, [hl]
	ret

.PageTilemap:
	ld a, [wStatsScreenFlags]
	and STAT_PAGE_MASK
	dec a
	ld hl, .Jumptable
	rst JumpTable
	ret

.Jumptable:
; entries correspond to *_PAGE constants
	table_width 2, StatsScreen_LoadGFX.Jumptable
	dw LoadPinkPage
	dw LoadGreenPage
	dw LoadBluePage
	dw LoadOrangePage
	assert_table_length NUM_STAT_PAGES

LoadPinkPage:
	hlcoord 0, 9
	ld b, $0
	predef DrawPlayerHP
	hlcoord 8, 9
	ld [hl], $41 ; right HP/exp bar end cap
;	ld de, .Status_Type
	ld de, .Status_Text ; string for "STATUS/"
	hlcoord 0, 12
	call PlaceString

	ld de, .Type_Text ; string for "TYPE/"
	hlcoord 0, 14
	call PlaceString
	call PrintMonTypeTiles ; custom GFX function

	ld a, [wTempMonPokerusStatus]
	ld b, a
	and $7
	jr nz, .HasPokerus
	ld a, b
	and $f0
	jr z, .NotImmuneToPkrs
;	hlcoord 8, 8
	hlcoord 0, 8 ;19, 1
	ld [hl], $35 ;"." ; Pokérus immunity dot
.NotImmuneToPkrs:
	ld a, [wMonType]
	cp BOXMON
;	jr z, .StatusOK
;	hlcoord 6, 13
;	push hl
	jr z, .done_status

	ld de, wTempMonStatus
;	predef PlaceStatusString
;	pop hl
;	jr nz, .done_status
;	jr .StatusOK
	predef GetStatusConditionIndex
	ld a, d
	and a
	jr z, .StatusOK

	; status index in a
	ld hl, StatusIconGFX
	ld bc, 2 * LEN_2BPP_TILE
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles2 tile $50
	lb bc, BANK(StatusIconGFX), 2
	call Request2bpp

	hlcoord 7, 12
	ld a, $50 ; status tile first half
	ld [hli], a
	inc a ; status tile 2nd half
	ld [hl], a
	jr .done_status

.HasPokerus:
;	ld de, .PkrsStr
;	hlcoord 1, 13
;	call PlaceString
;;	jr .done_status
;	jr .NotImmuneToPkrs

	hlcoord 0, 8
	ld [hl], $4c ; PKRS icon left
	inc hl
	ld [hl], $4d ; PKRS icon middle
	inc hl
	ld [hl], $4e ; PKRS icon right
	jr .NotImmuneToPkrs

.StatusOK:
	hlcoord 7, 12
	ld de, .OK_str
	call PlaceString
.done_status
;	hlcoord 1, 15
;	predef PrintMonTypes
	hlcoord 9, 8
	ld de, SCREEN_WIDTH
	ld b, 10
	ld a, $31 ; vertical divider
.vertical_divider
	ld [hl], a
	add hl, de
	dec b
	jr nz, .vertical_divider
	ld de, .ExpPointStr
	hlcoord 10, 9
	call PlaceString
	call PlaceExpBoostMarker
	hlcoord 17, 14
	call .PrintNextLevel
	hlcoord 13, 10
	lb bc, 3, 7
	ld de, wTempMonExp
	call PrintNum
	call .CalcExpToNextLevel
	hlcoord 13, 13
	lb bc, 3, 7
	ld de, wExpToNextLevel
	call PrintNum
	ld de, .LevelUpStr
	hlcoord 10, 12
	call PlaceString
	ld de, .ToStr
	hlcoord 14, 14
	call PlaceString
	hlcoord 11, 16
	ld a, [wTempMonLevel]
	ld b, a
	ld de, wTempMonExp + 2
	predef FillInExpBar
	hlcoord 10, 16
	ld [hl], $40 ; left exp bar end cap
	hlcoord 19, 16
	ld [hl], $41 ; right exp bar end cap
	ret

.PrintNextLevel:
	ld a, [wTempMonLevel]
	push af
	cp MAX_LEVEL
	jr z, .AtMaxLevel
	inc a
	ld [wTempMonLevel], a
.AtMaxLevel:
	call PrintLevel
	pop af
	ld [wTempMonLevel], a
	ret

.CalcExpToNextLevel:
	ld a, [wTempMonLevel]
	cp MAX_LEVEL
	jr z, .AlreadyAtMaxLevel
	inc a
	ld d, a
	farcall CalcExpAtLevel
	ld hl, wTempMonExp + 2
	ld hl, wTempMonExp + 2
	ldh a, [hQuotient + 3]
	sub [hl]
	dec hl
	ld [wExpToNextLevel + 2], a
	ldh a, [hQuotient + 2]
	sbc [hl]
	dec hl
	ld [wExpToNextLevel + 1], a
	ldh a, [hQuotient + 1]
	sbc [hl]
	ld [wExpToNextLevel], a
	ret

.AlreadyAtMaxLevel:
	ld hl, wExpToNextLevel
	xor a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

;.Status_Type:
;	db   "STATUS/"
;	next "TYPE/@"
.Status_Text:
	db   "STATUS:@"
.Type_Text:
	db   "TYPE:@"

.OK_str:
	db "OK @"

.ExpPointStr:
	db "EXP.POINTS@"

.LevelUpStr:
	db "LEVEL UP:@"

.ToStr:
	db "TO:@"

.PkrsStr:
	db "#RUS@"

PrintMonTypeTiles:
	call GetBaseData
	ld a, [wBaseType1]
	ld c, a ; farcall will clobber a for the bank
	farcall GetMonTypeIndex

	; Restore Type 1 color in palette 7 slot 1 (in case Orange page overwrote it)
	push bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a

	push bc
	ld de, wBGPals1 palette 7 + 2
	farcall LoadMonBaseTypePal
	pop bc

	ld de, wBGPals2 palette 7 + 2
	farcall LoadMonBaseTypePal

	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	pop bc

	ld a, c
	ld hl, TypeLightIconGFX ; from gfx\stats\types_light.png
	ld bc, 4 * LEN_2BPP_TILE ; Type GFX is 4 tiles wide
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles2 tile $75 ;$4c
	lb bc, BANK(TypeLightIconGFX), 4 ; Bank in 'c', Number of Tiles in 'c'
	call Request2bpp

; placing the Type1 Tiles (from gfx\stats\types_light.png)
	hlcoord 5, 14
	ld [hl], $75 ;$4c
	inc hl
	ld [hl], $76 ;$4d
	inc hl
	ld [hl], $77 ;$4e
	inc hl
	ld [hl], $78 ;$4f
	inc hl
	ld a, [wBaseType1]
	ld b, a
	ld a, [wBaseType2]
	cp b
	ret z; Pokemon only has one Type

	; Load Type2 GFX
	; 2nd Type
	ld c, a ; Pokemon's second type
	farcall GetMonTypeIndex
	ld a, c
	ld hl, TypeDarkIconGFX ; from gfx\stats\types_dark.png
	ld bc, 4 * LEN_2BPP_TILE ; Type GFX is 4 Tiles Wide
	call AddNTimes ; type index needs to be in 'a'
	ld d, h
	ld e, l
	ld hl, vTiles2 tile $5c
	lb bc, BANK(TypeDarkIconGFX), 4 ; Bank in 'c', Number of Tiles in 'c'
	call Request2bpp
	
; place Type 2 GFX
	hlcoord 5, 15
	ld [hl], $5c
	inc hl
	ld [hl], $5d
	inc hl
	ld [hl], $5e
	inc hl
	ld [hl], $5f
	ret


PlaceExpBoostMarker:
; Check Booster Chip bit (bit 3 of wTempMonPokerusStatus)
	ld a, [wTempMonPokerusStatus]
	bit 3, a
	jr nz, .draw_marker

; Check if Pokemon is traded (wTempMonID != wPlayerID)
	ld hl, wTempMonID
	ld a, [wPlayerID]
	cp [hl]
	jr nz, .draw_marker
	inc hl
	ld a, [wPlayerID + 1]
	cp [hl]
	ret z ; normal EXP gain, draw nothing

.draw_marker
	hlcoord 11, 10
	ld [hl], "▲" ; or "▲" / "<STAR>"
	ret

LoadGreenPage:
	ld de, .Item
	hlcoord 0, 8
	call PlaceString
	call .GetItemName
	hlcoord 8, 8
	call PlaceString
	ld de, .Move
	hlcoord 0, 10
	call PlaceString
	ld hl, wTempMonMoves
	ld de, wListMoves_MoveIndicesBuffer
	ld bc, NUM_MOVES
	call CopyBytes
	hlcoord 8, 10
	ld a, SCREEN_WIDTH * 2
	ld [wListMovesLineSpacing], a
	predef ListMoves
	hlcoord 12, 11
	ld a, SCREEN_WIDTH * 2
	ld [wListMovesLineSpacing], a
	predef ListMovePP
	ret

.GetItemName:
	ld de, .ThreeDashes
	ld a, [wTempMonItem]
	and a
	ret z
	ld b, a
	farcall TimeCapsule_ReplaceTeruSama
	ld a, b
	ld [wNamedObjectIndex], a
	call GetItemName
	ret

.Item:
	db "ITEM@"

.ThreeDashes:
	db "---@"

.Move:
	db "MOVE@"

LoadOrangePage:
	call .PlaceOTInfo
	call StatsScreen_PrintHappiness
	call StatsScreen_PrintNature
	ret

.PlaceOTInfo:
	ld de, IDNoString
	hlcoord 0, 9
	call PlaceString
	hlcoord 2, 10
	lb bc, PRINTNUM_LEADINGZEROS | 2, 5
	ld de, wTempMonID
	call PrintNum

	ld de, OTString
	hlcoord 9, 9
	call PlaceString
	ld hl, .OTNamePointers
	call GetNicknamePointer
	call CopyNickname
	farcall CorrectNickErrors
	hlcoord 11, 10
	call PlaceString
	ld a, [wTempMonCaughtGender]
	and a
	jr z, .done
	cp $7f
	jr z, .done
	and CAUGHT_GENDER_MASK
	ld a, $32 ; "♂"
	jr z, .got_gender
	ld a, $33 ; "♀"
.got_gender
	hlcoord 18, 10
	ld [hl], a

	; Load Orange-background Red (♀) & Blue (♂) into Palette 7 (both wBGPals1 & wBGPals2)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a

	ld hl, .OrangeGenderPal
	ld de, wBGPals1 palette 7
	ld bc, 1 palettes
	call CopyBytes

	ld hl, .OrangeGenderPal
	ld de, wBGPals2 palette 7
	ld bc, 1 palettes
	call CopyBytes

	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
.done
	ret

.OrangeGenderPal:
	RGB 25, 31, 29 ; now mint ;       RGB 31, 28, 25 ; peach-orange background (matches Orange page)
	RGB 28, 02, 04 ; female (deep crimson red)
	RGB 03, 10, 30 ; male (rich royal blue)
	RGB 00, 00, 00 ; black


.OTNamePointers:
	dw wPartyMonOTs
	dw wOTPartyMonOTs
	dw wBufferMonOT ; unused
	dw wBufferMonOT ; unused
	dw wBufferMonOT ; unused
	dw wBufferMonOT

IDNoString:
	db "<ID>№.@"

OTString:
	db "OT/@"

StatsScreen_PrintHappiness:
	ld de, .HappinessString
	hlcoord 0, 12 ; was 0, 11
	call PlaceString

	hlcoord 11, 12 ; was 11, 11
	lb bc, 1, 3
	ld de, wTempMonHappiness
	call PrintNum

	ld de, .MaxHappinessString
	hlcoord 14, 12 ; was 14, 11
	call PlaceString
	ret
	
.HappinessString:
	db "HAPPINESS:@"

.MaxHappinessString:
	db "/255@"

StatsScreen_PrintNature:
	ld de, .NatureHeaderString
	hlcoord 0, 14
	call PlaceString

	ld a, [wTempMonPersonality]
	and $1f
	cp NUM_NATURES
	jr c, .valid_nature
	xor a
.valid_nature
	ld e, a
	ld d, 0
	push de
	ld hl, .NatureNames
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 8, 14
	call PlaceString

	pop de
	ld hl, .NatureStatEffects
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 0, 15
	call PlaceString
	ret

.NatureHeaderString:
	db "NATURE:@"

.NatureNames:
	dw .Hardy
	dw .Lonely
	dw .Brave
	dw .Adamant
	dw .Naughty
	dw .Bold
	dw .Docile
	dw .Relaxed
	dw .Impish
	dw .Lax
	dw .Timid
	dw .Hasty
	dw .Serious
	dw .Jolly
	dw .Naive
	dw .Modest
	dw .Mild
	dw .Quiet
	dw .Bashful
	dw .Rash
	dw .Calm
	dw .Gentle
	dw .Sassy
	dw .Careful
	dw .Quirky

.Hardy:   db "HARDY@"
.Lonely:  db "LONELY@"
.Brave:   db "BRAVE@"
.Adamant: db "ADAMANT@"
.Naughty: db "NAUGHTY@"
.Bold:    db "BOLD@"
.Docile:  db "DOCILE@"
.Relaxed: db "RELAXED@"
.Impish:  db "IMPISH@"
.Lax:     db "LAX@"
.Timid:   db "TIMID@"
.Hasty:   db "HASTY@"
.Serious: db "SERIOUS@"
.Jolly:   db "JOLLY@"
.Naive:   db "NAIVE@"
.Modest:  db "MODEST@"
.Mild:    db "MILD@"
.Quiet:   db "QUIET@"
.Bashful: db "BASHFUL@"
.Rash:    db "RASH@"
.Calm:    db "CALM@"
.Gentle:  db "GENTLE@"
.Sassy:   db "SASSY@"
.Careful: db "CAREFUL@"
.Quirky:  db "QUIRKY@"

.NatureStatEffects:
	dw .Neutral   ; HARDY
	dw .AtkDef    ; LONELY
	dw .AtkSpd    ; BRAVE
	dw .AtkSAtk   ; ADAMANT
	dw .AtkSDef   ; NAUGHTY
	dw .DefAtk    ; BOLD
	dw .Neutral   ; DOCILE
	dw .DefSpd    ; RELAXED
	dw .DefSAtk   ; IMPISH
	dw .DefSDef   ; LAX
	dw .SpdAtk    ; TIMID
	dw .SpdDef    ; HASTY
	dw .Neutral   ; SERIOUS
	dw .SpdSAtk   ; JOLLY
	dw .SpdSDef   ; NAIVE
	dw .SAtkAtk   ; MODEST
	dw .SAtkDef   ; MILD
	dw .SAtkSpd   ; QUIET
	dw .Neutral   ; BASHFUL
	dw .SAtkSDef  ; RASH
	dw .SDefAtk   ; CALM
	dw .SDefDef   ; GENTLE
	dw .SDefSpd   ; SASSY
	dw .SDefSAtk  ; CAREFUL
	dw .Neutral   ; QUIRKY

.Neutral:  db "NEUTRAL@"
.AtkDef:   db "+ATTACK -DEFENSE@"
.AtkSpd:   db "+ATTACK -SPEED@"
.AtkSAtk:  db "+ATTACK -SP.ATK@"
.AtkSDef:  db "+ATTACK -SP.DEF@"
.DefAtk:   db "+DEFENSE -ATTACK@"
.DefSpd:   db "+DEFENSE -SPEED@"
.DefSAtk:  db "+DEFENSE -SP.ATK@"
.DefSDef:  db "+DEFENSE -SP.DEF@"
.SpdAtk:   db "+SPEED -ATTACK@"
.SpdDef:   db "+SPEED -DEFENSE@"
.SpdSAtk:  db "+SPEED -SP.ATK@"
.SpdSDef:  db "+SPEED -SP.DEF@"
.SAtkAtk:  db "+SP.ATK -ATTACK@"
.SAtkDef:  db "+SP.ATK -DEFENSE@"
.SAtkSpd:  db "+SP.ATK -SPEED@"
.SAtkSDef: db "+SP.ATK -SP.DEF@"
.SDefAtk:  db "+SP.DEF -ATTACK@"
.SDefDef:  db "+SP.DEF -DEFENSE@"
.SDefSpd:  db "+SP.DEF -SPEED@"
.SDefSAtk: db "+SP.DEF -SP.ATK@"


LoadBluePage:
	ld de, .HeaderStr
	hlcoord 1, 8
	call PlaceString

; Horizontal separator under header (columns 1..18)
	hlcoord 1, 9
	ld b, 18
	ld a, $62
.sep_loop
	ld [hli], a
	dec b
	jr nz, .sep_loop
	
; Vertical divider between STATS (x=1..10) and IVs/EVs (x=12..18) at x = 11
	hlcoord 11, 8
	ld de, SCREEN_WIDTH
	ld b, 8 ; rows 8 through 15 (ends flush with SPEED row)
	ld a, $31
.vert_loop
	ld [hl], a
	add hl, de
	dec b
	jr nz, .vert_loop

; Print compact stat labels (max 6 chars, columns 1..6)
	ld de, .HPStr
	hlcoord 1, 10
	call PlaceString
	ld de, .AtkStr
	hlcoord 1, 11
	call PlaceString
	ld de, .DefStr
	hlcoord 1, 12
	call PlaceString
	ld de, .SpAtkStr
	hlcoord 1, 13
	call PlaceString
	ld de, .SpDefStr
	hlcoord 1, 14
	call PlaceString
	ld de, .SpeedStr
	hlcoord 1, 15
	call PlaceString

; --- Print Current Stats (3 digits, columns 8..10) ---
	lb bc, 2, 3
	ld de, wTempMonMaxHP
	hlcoord 8, 10
	call PrintNum
	lb bc, 2, 3
	ld de, wTempMonAttack
	hlcoord 8, 11
	call PrintNum
	lb bc, 2, 3
	ld de, wTempMonDefense
	hlcoord 8, 12
	call PrintNum
	lb bc, 2, 3
	ld de, wTempMonSpclAtk
	hlcoord 8, 13
	call PrintNum
	lb bc, 2, 3
	ld de, wTempMonSpclDef
	hlcoord 8, 14
	call PrintNum
	lb bc, 2, 3
	ld de, wTempMonSpeed
	hlcoord 8, 15
	call PrintNum

; --- Print IVs (0-31, columns 13..14) ---
; HP IV
	ld a, [wTempMonIVs + 0]
	and $1f
	hlcoord 13, 10
	call .PrintIVByte
; ATK IV
	ld a, [wTempMonIVs + 0]
	rlca
	rlca
	rlca
	and $07
	ld b, a
	ld a, [wTempMonIVs + 1]
	and $03
	add a
	add a
	add a
	or b
	hlcoord 13, 11
	call .PrintIVByte
; DEF IV
	ld a, [wTempMonIVs + 1]
	srl a
	srl a
	and $1f
	hlcoord 13, 12
	call .PrintIVByte
; SP.ATK IV
	ld a, [wTempMonIVs + 2]
	swap a
	and $0f
	ld b, a
	ld a, [wTempMonIVs + 3]
	and $01
	swap a
	or b
	hlcoord 13, 13
	call .PrintIVByte
; SP.DEF IV
	ld a, [wTempMonIVs + 3]
	srl a
	and $1f
	hlcoord 13, 14
	call .PrintIVByte
; SPEED IV
	ld a, [wTempMonIVs + 1]
	rlca
	and $01
	ld b, a
	ld a, [wTempMonIVs + 2]
	and $0f
	add a
	or b
	hlcoord 13, 15
	call .PrintIVByte

; --- Print EVs (0-255, columns 16..18) ---
	lb bc, 1, 3
	ld de, wTempMonEVs + 0 ;
	hlcoord 16, 10
	call PrintNum
	lb bc, 1, 3
	ld de, wTempMonEVs + 1 ;
	hlcoord 16, 11
	call PrintNum
	lb bc, 1, 3
	ld de, wTempMonEVs + 2 ;
	hlcoord 16, 12
	call PrintNum
	lb bc, 1, 3
	ld de, wTempMonEVs + 4 ;
	hlcoord 16, 13
	call PrintNum
	lb bc, 1, 3
	ld de, wTempMonEVs + 5 ;
	hlcoord 16, 14
	call PrintNum
	lb bc, 1, 3
	ld de, wTempMonEVs + 3 ; SPEED EV
	hlcoord 16, 15
	call PrintNum
	
	; Draw "HIDDEN POWER:" on row 17 (cols 1..13)
	ld de, .HiddenPowerStr
	hlcoord 1, 17
	call PlaceString

	; Draw the 4-tile colored Hidden Power badge on row 17 (cols 15..18)
	call .PrintHiddenPowerTypeTile
	ret
	
.GetTempMonHiddenPowerType:
; Computes Gen 3+ Hidden Power type index (0..15) directly from wTempMonIVs
	ld c, 0
; HP LSB -> +1 (byte 0 bit 0)
	ld a, [wTempMonIVs + 0]
	bit 0, a
	jr z, .no_hp
	set 0, c
.no_hp
; ATK LSB -> +2 (byte 0 bit 5)
	bit 5, a
	jr z, .no_atk
	set 1, c
.no_atk
; DEF LSB -> +4 (byte 1 bit 2)
	ld a, [wTempMonIVs + 1]
	bit 2, a
	jr z, .no_def
	set 2, c
.no_def
; SPD LSB -> +8 (byte 1 bit 7)
	bit 7, a
	jr z, .no_spd
	set 3, c
.no_spd
; SPA LSB -> +16 (byte 2 bit 4)
	ld a, [wTempMonIVs + 2]
	bit 4, a
	jr z, .no_spa
	set 4, c
.no_spa
; SP.DEF LSB -> +32 (byte 3 bit 1)
	ld a, [wTempMonIVs + 3]
	bit 1, a
	jr z, .no_spdef
	set 5, c
.no_spdef
; Compute floor((c * 15) / 63)
	ld h, 0
	ld l, c
	add hl, hl ; * 2
	add hl, hl ; * 4
	add hl, hl ; * 8
	add hl, hl ; * 16
	ld a, l
	sub c
	ld l, a
	jr nc, .no_borrow
	dec h
.no_borrow
; Divide hl (0..945) by 63 -> a = 0..15
	ld b, 0
.div_loop
	ld a, l
	sub 63
	ld l, a
	ld a, h
	sbc 0
	ld h, a
	jr c, .div_done
	inc b
	jr .div_loop
.div_done
	ld a, b
	ret

.PrintHiddenPowerTypeTile:
	call .GetTempMonHiddenPowerType ; returns 0..15 in a
	ld e, a
	ld d, 0
	ld hl, .HiddenPowerTypeIDs
	add hl, de
	ld c, [hl] ; Type constant (FIGHTING .. DARK)
	farcall GetMonTypeIndex ; returns type GFX/palette index in c

	; Load 4-tile type badge into vTiles2 tile $75 (same slot as Pink page Type 1)
	push bc
	ld a, c
	ld hl, TypeLightIconGFX
	ld bc, 4 * LEN_2BPP_TILE
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles2 tile $75
	lb bc, BANK(TypeLightIconGFX), 4
	call Request2bpp
	pop bc

	; Load the Hidden Power type color into palette 7 slot 1 (both wBGPals1 & wBGPals2)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a

	push bc
	ld de, wBGPals1 palette 7 + 2
	farcall LoadMonBaseTypePal
	pop bc

	ld de, wBGPals2 palette 7 + 2
	farcall LoadMonBaseTypePal

	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a

; Place the 4 badge tiles at (15, 17)..(18, 17) and assign palette 7 in wAttrmap
	hlcoord 15, 17
	ld [hl], $75
	inc hl
	ld [hl], $76
	inc hl
	ld [hl], $77
	inc hl
	ld [hl], $78

	hlcoord 15, 17, wAttrmap
	ld a, $7
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

.HiddenPowerStr:
	db "HIDDEN POWER:@"

.HiddenPowerTypeIDs:
	db FIGHTING
	db FLYING
	db POISON
	db GROUND
	db ROCK
	db BUG
	db GHOST
	db STEEL
	db FIRE
	db WATER
	db GRASS
	db ELECTRIC
	db PSYCHIC_TYPE
	db ICE
	db DRAGON
	db DARK

.PrintIVByte:
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	lb bc, 1, 2
	jp PrintNum

.HeaderStr:
	db "STATS      IVs EVs@"

.HPStr:    db "HP@"
.AtkStr:   db "ATTACK@"
.DefStr:   db "DEFENCE@"
.SpAtkStr: db "SP.ATK@"
.SpDefStr: db "SP.DEF@"
.SpeedStr: db "SPEED@"

	
StatsScreen_PlaceFrontpic:
	ld hl, wBufferMonIVs
	predef GetUnownLetter
	call StatsScreen_GetAnimationParam
	jr c, .egg
	and a
	jr z, .no_cry
	jr .cry

.egg
	call .AnimateEgg
	call SetPalettes
	ret

.no_cry
	call .AnimateMon
	call SetPalettes
	ret

.cry
	call SetPalettes
	call .AnimateMon
	ld a, [wCurPartySpecies]
	call PlayMonCry2
	ret

.AnimateMon:
	ld hl, wStatsScreenFlags
	set 5, [hl]
	ld a, [wCurPartySpecies]
	cp UNOWN
	jr z, .unown
	hlcoord 0, 0
	call PrepMonFrontpic
	ret

.unown
	xor a
	ld [wBoxAlignment], a
	hlcoord 0, 0
	call _PrepMonFrontpic
	ret

.AnimateEgg:
	ld a, [wCurPartySpecies]
	cp UNOWN
	jr z, .unownegg
	ld a, TRUE
	ld [wBoxAlignment], a
	call .get_animation
	ret

.unownegg
	xor a
	ld [wBoxAlignment], a
	call .get_animation
	ret

.get_animation
	ld a, [wCurPartySpecies]
	call IsAPokemon
	ret c
	call StatsScreen_LoadTextboxSpaceGFX
	ld de, vTiles2 tile $00
	predef GetAnimatedFrontpic
	hlcoord 0, 0
	ld d, $0
	ld e, ANIM_MON_MENU
	predef LoadMonAnimation
	ld hl, wStatsScreenFlags
	set 6, [hl]
	ret

StatsScreen_GetAnimationParam:
	ld a, [wMonType]
	ld hl, .Jumptable
	rst JumpTable
	ret

.Jumptable:
	dw .PartyMon
	dw .OTPartyMon
	dw .BoxMon ; unused
	dw .Tempmon ; unused
	dw .Wildmon
	dw .Buffermon

.PartyMon:
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld b, h
	ld c, l
	jr .CheckEggFaintedFrzSlp

.OTPartyMon:
	xor a
	ret

.BoxMon:
.Buffermon
.Tempmon:
	ld bc, wTempMonSpecies
	jr .CheckEggFaintedFrzSlp ; utterly pointless

.CheckEggFaintedFrzSlp:
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .egg
	call CheckFaintedFrzSlp
	jr c, .FaintedFrzSlp
.egg
	xor a
	scf
	ret

.Wildmon:
	ld a, $1
	and a
	ret

.FaintedFrzSlp:
	xor a
	ret

StatsScreen_LoadTextboxSpaceGFX:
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

StatsScreenSpaceGFX: ; unreferenced
INCBIN "gfx/font/space.2bpp"

EggStatsScreen:
	xor a
	ldh [hBGMapMode], a
	ld hl, wCurHPPal
	call SetHPPal
	ld b, SCGB_STATS_SCREEN_HP_PALS
	call GetSGBLayout
	call StatsScreen_PlaceHorizontalDivider
	ld de, EggString
	hlcoord 8, 1
	call PlaceString
	ld de, IDNoString
	hlcoord 8, 3
	call PlaceString
	ld de, OTString
	hlcoord 8, 5
	call PlaceString
	ld de, FiveQMarkString
	hlcoord 11, 3
	call PlaceString
	ld de, FiveQMarkString
	hlcoord 11, 5
	call PlaceString
if DEF(_DEBUG)
	ld de, .PushStartString
	hlcoord 8, 17
	call PlaceString
	jr .placed_push_start

.PushStartString:
	db "▶PUSH START.@"

.placed_push_start
endc
	ld a, [wTempMonHappiness] ; egg status
	ld de, EggSoonString
	cp $6
	jr c, .picked
	ld de, EggCloseString
	cp $b
	jr c, .picked
	ld de, EggMoreTimeString
	cp $29
	jr c, .picked
	ld de, EggALotMoreTimeString
.picked
	hlcoord 1, 9
	call PlaceString
	ld hl, wStatsScreenFlags
	set 5, [hl]
	call SetPalettes ; pals
	call DelayFrame
	hlcoord 0, 0
	call PrepMonFrontpic
	farcall HDMATransferTilemapToWRAMBank3
	call StatsScreen_AnimateEgg

	ld a, [wTempMonHappiness]
	cp 6
	ret nc
	ld de, SFX_2_BOOPS
	call PlaySFX
	ret

EggString:
	db "EGG@"

FiveQMarkString:
	db "?????@"

EggSoonString:
	db   "It's making sounds"
	next "inside. It's going"
	next "to hatch soon!@"

EggCloseString:
	db   "It moves around"
	next "inside sometimes."
;	next "It must be close"
;	next "to hatching.@"
	next "But it needs a"
	next "little more time.@"

EggMoreTimeString:
;	db   "Wonder what's"
;	next "inside? It needs"
;	next "more time, though.@"
	db   "Something's inside,"
	next "But it's not ready"
	next "to hatch yet.@"

EggALotMoreTimeString:
	db   "This EGG needs a"
	next "lot more time to"
	next "hatch.@"

StatsScreen_AnimateEgg:
	call StatsScreen_GetAnimationParam
	ret nc
	ld a, [wTempMonHappiness]
	ld e, $7
	cp 6
	jr c, .animate
	ld e, $8
	cp 11
	jr c, .animate
	ret

.animate
	push de
	ld a, $1
	ld [wBoxAlignment], a
	call StatsScreen_LoadTextboxSpaceGFX
	ld de, vTiles2 tile $00
	predef GetAnimatedFrontpic
	pop de
	hlcoord 0, 0
	ld d, $0
	predef LoadMonAnimation
	ld hl, wStatsScreenFlags
	set 6, [hl]
	ret

StatsScreen_LoadPageIndicators:
	hlcoord 11, 5
	ld a, $42 ; Pink
	call .load_square
	hlcoord 13, 5
	ld a, $36 ; Green
	call .load_square
	hlcoord 15, 5
	ld a, $42 ; Blue
	call .load_square
	hlcoord 17, 5
	ld a, $36 ; Orange
	call .load_square

	ld a, c
	cp PINK_PAGE
	hlcoord 11, 5
	jr z, .load_highlighted_square_alt
	cp GREEN_PAGE
	hlcoord 13, 5
	jr z, .load_highlighted_square
	cp BLUE_PAGE
	hlcoord 15, 5
	jr z, .load_highlighted_square_alt
	; ORANGE_PAGE
	hlcoord 17, 5
	jr .load_highlighted_square

.load_highlighted_square
	ld a, $3a ; first of 4 large square tiles
;	hlcoord 13, 5 ; PINK_PAGE (< GREEN_PAGE)
;	jr c, .load_square
;	hlcoord 15, 5 ; GREEN_PAGE (= GREEN_PAGE)
;	jr z, .load_square
;	hlcoord 17, 5 ; BLUE_PAGE (> GREEN_PAGE)
.load_square
	push bc
	ld [hli], a
	inc a
	ld [hld], a
	ld bc, SCREEN_WIDTH
	add hl, bc
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	pop bc
	ret

.load_highlighted_square_alt
	ld a, $46 ; first of 4 large square tiles, alternate Gray pixels for use of 3rd color slot
	jr .load_square


CopyNickname:
	ld de, wStringBuffer1
	ld bc, MON_NAME_LENGTH
	push de
	call CopyBytes
	pop de
	ret

GetNicknamePointer:
	ld a, [wMonType]
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wMonType]
	cp BUFFERMON
	ret z
	ld a, [wCurPartyMon]
	jp SkipNames

CheckFaintedFrzSlp:
	ld hl, MON_HP
	add hl, bc
	ld a, [hli]
	or [hl]
	jr z, .fainted_frz_slp
	ld hl, MON_STATUS
	add hl, bc
	ld a, [hl]
	and 1 << FRZ | SLP_MASK
	jr nz, .fainted_frz_slp
	and a
	ret

.fainted_frz_slp
	scf
	ret
