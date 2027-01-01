; Page 1 option indexes (bit 7 = 0)
	const_def
	const OPT_PAGE1_NEXT    ; 0
	const OPT_TEXT_SPEED    ; 1
	const OPT_BATTLE_SCENE  ; 2
	const OPT_BATTLE_STYLE  ; 3
	const OPT_PHYS_SPEC     ; 4
	const OPT_SOUND         ; 5 (Difficulty)
	const OPT_MENU_CLOCK    ; 6
	const OPT_FRAME         ; 7
	const OPT_PAGE1_CANCEL  ; 8
DEF NUM_PAGE1_OPTIONS EQU const_value ; 9

; Page 2 option indexes (bit 7 = 1)
	const_def $80
	const OPT_PAGE2_PREV    ; $80
	const OPT_EXP_BOOST     ; $81
	const OPT_GEN2_EVOS     ; $82
	const OPT_FAST_HATCH    ; $83
	const OPT_NICKNAMES     ; $84
	const OPT_CHEAP_ITEMS   ; $85
	const OPT_MYSTERY_GIFT  ; $86
	const OPT_INF_REPEL     ; $87
	const OPT_PAGE2_CANCEL  ; $88
DEF NUM_PAGE2_ITEMS EQU 9

_Option:
	call ClearJoypad
	ld hl, hInMenu
	ld a, [hl]
	push af
	ld [hl], TRUE
	call ClearBGPalettes
	xor a
	ld [wJumptableIndex], a
	call Options_DrawPage

	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	call SetPalettes

.joypad_loop
	call JoyTextDelay
	ldh a, [hJoyPressed]
	and START | B_BUTTON
	jr nz, .ExitOptions
	call OptionsControl
	jr c, .dpad
	call GetOptionPointer
	jr c, .ExitOptions

.dpad
	call Options_UpdateCursorPosition
	ld c, 3
	call DelayFrames
	jr .joypad_loop

.ExitOptions:
	ld de, SFX_TRANSACTION
	call PlaySFX
	call WaitSFX
	pop af
	ldh [hInMenu], a
	ret

Options_DrawPage:
	hlcoord 0, 0
	ld b, SCREEN_HEIGHT - 2
	ld c, SCREEN_WIDTH - 2
	call Textbox

	ld a, [wJumptableIndex]
	bit 7, a
	jr nz, .draw_page2

; --- Page 1 ---
	hlcoord 2, 1
	ld de, StringOptionsPage1
	call PlaceString

	ld a, OPT_TEXT_SPEED ; index 1 (skips index 0: PAGE 1/2 (NEXT))
	ld [wJumptableIndex], a
	ld c, OPT_FRAME - OPT_TEXT_SPEED ; 6 items (Text Speed through Menu Clock)
.print_p1_loop
	push bc
	xor a
	ldh [hJoyLast], a
	call GetOptionPointer
	pop bc
	ld hl, wJumptableIndex
	inc [hl]
	dec c
	jr nz, .print_p1_loop
	call UpdateFrame ; display the frame type (index 7)
	ld a, OPT_PAGE1_NEXT ; start cursor at row 1: PAGE 1/2 (NEXT)
	ld [wJumptableIndex], a
	jr .finish_draw

.draw_page2
	hlcoord 2, 1
	ld de, StringOptionsPage2
	call PlaceString

	ld a, OPT_EXP_BOOST
	ld [wJumptableIndex], a
	xor a
	ldh [hJoyLast], a
	call Options_ExpBoost

	ld a, OPT_GEN2_EVOS
	ld [wJumptableIndex], a
	xor a
	ldh [hJoyLast], a
	call Options_Gen2Evos

	ld a, OPT_FAST_HATCH
	ld [wJumptableIndex], a
	xor a
	ldh [hJoyLast], a
	call Options_FastHatch

	ld a, OPT_NICKNAMES
	ld [wJumptableIndex], a
	xor a
	ldh [hJoyLast], a
	call Options_Nicknames
	
	ld a, OPT_CHEAP_ITEMS
	ld [wJumptableIndex], a
	xor a
	ldh [hJoyLast], a
	call Options_CheapItems

	ld a, OPT_MYSTERY_GIFT
	ld [wJumptableIndex], a
	xor a
	ldh [hJoyLast], a
	call Options_MysteryGift
	
	ld a, OPT_INF_REPEL
	ld [wJumptableIndex], a
	xor a
	ldh [hJoyLast], a
	call Options_InfiniteRepel


	ld a, OPT_PAGE2_PREV ; start cursor at row 1: PAGE 2/2 (PREV)
	ld [wJumptableIndex], a

.finish_draw
	call Options_UpdateCursorPosition
	ld a, 1
	ldh [hBGMapMode], a
	jp WaitBGMap

StringOptionsPage1:
	db "PAGE 1/2  (NEXT)<LF>"
	db "Text Speed<LF>"
	db "        :<LF>"
	db "Battle Animation<LF>"
	db "        :<LF>"
	db "Battle Style<LF>"
	db "        :<LF>"
	db "Phys/Special<LF>"
	db "        :<LF>"
	db "Trainer EVs<LF>"
	db "        :<LF>"
	db "Menu Clock<LF>"
	db "        :<LF>"
	db "Frame Style<LF>"
	db "        :TYPE<LF>"
	db "CONFIRM@"

StringOptionsPage2:
	db "PAGE 2/2  (PREV)<LF>"
	db "EXP Boost<LF>"
	db "        :<LF>"
	db "Early Gen 2 Evos<LF>"
	db "        :<LF>"
	db "Fast Hatch<LF>"
	db "        :<LF>"
	db "Nicknames<LF>"
	db "        :<LF>"
	db "Cheap Items<LF>"
	db "        :<LF>"
	db "Mystery Gift<LF>"
	db "        :<LF>"
	db "Infinite Repel<LF>"
	db "        :<LF>"
	db "CONFIRM@"


GetOptionPointer:
	ld a, [wJumptableIndex]
	bit 7, a
	jr nz, .page2
	jumptable .Pointers1, wJumptableIndex

.Pointers1:
; entries correspond to OPT_* constants (Page 1)
	dw Options_NextPage
	dw Options_TextSpeed
	dw Options_BattleScene
	dw Options_BattleStyle
	dw Options_Phys_Spec
	dw Options_Difficulty
	dw Options_MenuClock
	dw Options_Frame
	dw Options_Cancel

.page2
	and $7f
	ld e, a
	ld d, 0
	ld hl, .Pointers2
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.Pointers2:
; entries correspond to OPT_* constants (Page 2)
	dw Options_PrevPage
	dw Options_ExpBoost
	dw Options_Gen2Evos
	dw Options_FastHatch
	dw Options_Nicknames
	dw Options_CheapItems
	dw Options_MysteryGift
	dw Options_InfiniteRepel
	dw Options_Cancel

Options_NextPage:
	ldh a, [hJoyPressed]
	and A_BUTTON | D_RIGHT | D_LEFT
	jr z, .done
	xor a
	ldh [hJoyPressed], a ; <-- ADD THIS so Options_DrawPage doesn't trigger Left/Right on every option!
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	ld a, OPT_PAGE2_PREV
	ld [wJumptableIndex], a
	call Options_DrawPage
.done
	and a
	ret

Options_PrevPage:
	ldh a, [hJoyPressed]
	and A_BUTTON | D_RIGHT | D_LEFT
	jr z, .done
	xor a
	ldh [hJoyPressed], a ; <-- ADD THIS so Options_DrawPage doesn't trigger Left/Right on every option!
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	ld a, OPT_PAGE1_NEXT
	ld [wJumptableIndex], a
	call Options_DrawPage
.done
	and a
	ret

	const_def
	const OPT_TEXT_SPEED_FAST ; 0
	const OPT_TEXT_SPEED_MED  ; 1
	const OPT_TEXT_SPEED_SLOW ; 2
	const OPT_TEXT_SPEED_NONE ; 3

Options_TextSpeed:
	call GetTextSpeed
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	ld a, c ; right pressed
	cp OPT_TEXT_SPEED_NONE
	jr c, .Increase
	ld c, OPT_TEXT_SPEED_FAST - 1

.Increase:
	inc c
	ld a, e
	jr .Save

.LeftPressed:
	ld a, c
	and a
	jr nz, .Decrease
	ld c, OPT_TEXT_SPEED_NONE + 1

.Decrease:
	dec c
	ld a, d

.Save:
	ld b, a
	ld a, [wOptions]
	and ~TEXT_DELAY_MASK
	or b
	ld [wOptions], a

.NonePressed:
	ld b, 0
	ld hl, .Strings
	add hl, bc
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	hlcoord 11, 3
	call PlaceString
	and a
	ret

.Strings:
; entries correspond to OPT_TEXT_SPEED_* constants
	dw .Fast
	dw .Mid
	dw .Slow
	dw .None

.Fast: db "FAST   @"
.Mid:  db "MEDIUM @"
.Slow: db "SLOW   @"
.None: db "INSTANT@"

GetTextSpeed:
; converts TEXT_DELAY_* value in a to OPT_TEXT_SPEED_* value in c,
; with previous/next TEXT_DELAY_* values in d/e
	ld a, [wOptions]
	and TEXT_DELAY_MASK
	cp TEXT_DELAY_SLOW
	jr z, .slow
	cp TEXT_DELAY_FAST
	jr z, .fast
	cp TEXT_DELAY_NONE
	jr z, .none
	; none of the above
	ld c, OPT_TEXT_SPEED_MED
	lb de, TEXT_DELAY_FAST, TEXT_DELAY_SLOW
	ret

.slow
	ld c, OPT_TEXT_SPEED_SLOW
	lb de, TEXT_DELAY_MED, TEXT_DELAY_NONE
	ret

.fast
	ld c, OPT_TEXT_SPEED_FAST
	lb de, TEXT_DELAY_NONE, TEXT_DELAY_MED
	ret

.none
	ld c, OPT_TEXT_SPEED_NONE
	lb de, TEXT_DELAY_SLOW, TEXT_DELAY_FAST
	ret

Options_BattleScene:
	ld hl, wOptions
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit BATTLE_SCENE, [hl]
	jr nz, .ToggleOn
	jr .ToggleOff

.LeftPressed:
	bit BATTLE_SCENE, [hl]
	jr z, .ToggleOff
	jr .ToggleOn

.NonePressed:
	bit BATTLE_SCENE, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.ToggleOn:
	res BATTLE_SCENE, [hl]
	ld de, .On
	jr .Display

.ToggleOff:
	set BATTLE_SCENE, [hl]
	ld de, .Off

.Display:
	hlcoord 11, 5
	call PlaceString
	and a
	ret

.On:  db "ON @"
.Off: db "OFF@"

Options_BattleStyle:
	ld hl, wOptions
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit BATTLE_SHIFT, [hl]
	jr nz, .ToggleShift
	jr .ToggleSet

.LeftPressed:
	bit BATTLE_SHIFT, [hl]
	jr z, .ToggleSet
	jr .ToggleShift

.NonePressed:
	bit BATTLE_SHIFT, [hl]
	jr nz, .ToggleSet

.ToggleShift:
	res BATTLE_SHIFT, [hl]
	ld de, .Shift
	jr .Display

.ToggleSet:
	set BATTLE_SHIFT, [hl]
	ld de, .Set

.Display:
	hlcoord 11, 7
	call PlaceString
	and a
	ret

.Shift: db "SHIFT@"
.Set:   db "SET  @"

Options_Phys_Spec:
	ld hl, wOptions2
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit PHYS_SPEC_SPLIT, [hl]
	jr nz, .ToggleSplit
	jr .ToggleClassic

.LeftPressed:
	bit PHYS_SPEC_SPLIT, [hl]
	jr z, .ToggleClassic
	jr .ToggleSplit

.NonePressed:
	bit PHYS_SPEC_SPLIT, [hl]
	jr nz, .ToggleClassic

.ToggleSplit:
	res PHYS_SPEC_SPLIT, [hl]
	ld de, .Split
	jr .Display

.ToggleClassic:
	set PHYS_SPEC_SPLIT, [hl]
	ld de, .Classic

.Display:
	hlcoord 11, 9
	call PlaceString
	and a
	ret

.Split:   db "SPLIT  @"
.Classic: db "CLASSIC@"

Options_Difficulty:
	ld a, [wOptions2]
	and DIFFICULTY_MASK
	ld c, a
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	ld a, c ; right pressed
	cp DIFFICULTY_HARD
	jr c, .Increase
	ld c, DIFFICULTY_NORMAL - 1

.Increase:
	inc c
	jr .Save

.LeftPressed:
	ld a, c
	and a
	jr nz, .Decrease
	ld c, DIFFICULTY_HARD + 1

.Decrease:
	dec c

.Save:
	ld a, [wOptions2]
	and ~DIFFICULTY_MASK ; Preserves bit 2 (free), bit 3 (EXP_BOOST_OPT), and bits 4-7!
	or c
	ld [wOptions2], a

.NonePressed:
	push bc
	ld b, 0
	ld hl, .Strings
	add hl, bc
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	hlcoord 11, 11 ; row 11 = Trainer EVs value row
	call PlaceString
	pop bc

	call .PrintCurrentTrainerEVs
	and a
	ret

.PrintCurrentTrainerEVs:
	ld b, 0
	ld hl, .Multipliers
	add hl, bc
	ld c, [hl]
	ld a, c
	and a
	jr z, .print_evs
	push bc
	ld hl, wBadges
	ld b, 2
	call CountSetBits
	pop bc
	ld d, a
	ld a, c
	cp 15
	ld a, d
	jr nz, .multiply_evs
	inc a
.multiply_evs
	call SimpleMultiply

.print_evs
	ld [wBuffer1], a
	hlcoord 14, 10 ; x = 14 leaves 1 space after "Trainer EVs" (x = 2..12)
	ld de, .EVTemplate
	call PlaceString
	hlcoord 15, 10 ; x = 15 prints right after '('
	ld de, wBuffer1
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
	ld [hl], ")"
	ret

.EVTemplate:
	db "(    @"

.Multipliers:
	db 0  ; DIFFICULTY_NORMAL
	db 5  ; DIFFICULTY_CASUAL
	db 10 ; DIFFICULTY_MODERATE
	db 15 ; DIFFICULTY_HARD

.Strings:
	dw .Normal
	dw .Casual
	dw .Moderate
	dw .Hard

.Normal:   db "NORMAL  @"
.Casual:   db "CASUAL  @"
.Moderate: db "TOUGH   @"
.Hard:     db "BRUTAL  @"


	const_def
	const OPT_PRINT_LIGHTEST ; 0
	const OPT_PRINT_LIGHTER  ; 1
	const OPT_PRINT_NORMAL   ; 2
	const OPT_PRINT_DARKER   ; 3
	const OPT_PRINT_DARKEST  ; 4


GetPrinterSetting:
; converts GBPRINTER_* value in a to OPT_PRINT_* value in c,
; with previous/next GBPRINTER_* values in d/e
	ld a, [wGBPrinterBrightness]
	and a
	jr z, .IsLightest
	cp GBPRINTER_LIGHTER
	jr z, .IsLight
	cp GBPRINTER_DARKER
	jr z, .IsDark
	cp GBPRINTER_DARKEST
	jr z, .IsDarkest
	; none of the above
	ld c, OPT_PRINT_NORMAL
	lb de, GBPRINTER_LIGHTER, GBPRINTER_DARKER
	ret

.IsLightest:
	ld c, OPT_PRINT_LIGHTEST
	lb de, GBPRINTER_DARKEST, GBPRINTER_LIGHTER
	ret

.IsLight:
	ld c, OPT_PRINT_LIGHTER
	lb de, GBPRINTER_LIGHTEST, GBPRINTER_NORMAL
	ret

.IsDark:
	ld c, OPT_PRINT_DARKER
	lb de, GBPRINTER_NORMAL, GBPRINTER_DARKEST
	ret

.IsDarkest:
	ld c, OPT_PRINT_DARKEST
	lb de, GBPRINTER_DARKER, GBPRINTER_LIGHTEST
	ret


Options_MenuClock:
	ld hl, wOptions2
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit MENU_CLOCK, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit MENU_CLOCK, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit MENU_CLOCK, [hl]
	jr nz, .ToggleOn

.ToggleOff:
	res MENU_CLOCK, [hl]
	ld de, .Off
	jr .Display

.ToggleOn:
	set MENU_CLOCK, [hl]
	ld de, .On

.Display:
	hlcoord 11, 13
	call PlaceString
	and a
	ret

.Off: db "OFF@"
.On:  db "ON @"


Options_Frame:
	ld hl, wTextboxFrame
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr nz, .RightPressed
	and a
	ret

.RightPressed:
	ld a, [hl]
	inc a
	jr .Save

.LeftPressed:
	ld a, [hl]
	dec a

.Save:
	maskbits NUM_FRAMES
	ld [hl], a
UpdateFrame:
	ld a, [wTextboxFrame]
	hlcoord 16, 15 ; where on the screen the number is drawn
	add "1"
	ld [hl], a
	call LoadFontsExtra
	and a
	ret

Options_ExpBoost:
	ld hl, wOptions2
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit EXP_BOOST_OPT, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit EXP_BOOST_OPT, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit EXP_BOOST_OPT, [hl]
	jr nz, .ToggleOn
	jr .ToggleOff

.ToggleOn:
	set EXP_BOOST_OPT, [hl] ; Bit 3 = 1 when ON
	ld de, .On
	jr .Display

.ToggleOff:
	res EXP_BOOST_OPT, [hl] ; Bit 3 = 0 when OFF
	ld de, .Off

.Display:
	hlcoord 11, 3 ; Page 2 row 3
	call PlaceString
	and a
	ret

.On:  db "ON @"
.Off: db "OFF@"

Options_Gen2Evos:
	ld a, [wChallengeMode]
	and a
	jr z, .editable

	; Locked ON in Gen 2 Mode or Post-Hall of Fame (replaces ":ON" on row 5)
	bit GAME_CHALLENGE_MODE_F, a
	ld de, .Gen2ModeNote
	jr nz, .print_locked
	ld de, .PostHOFNote
.print_locked
	hlcoord 2, 5
	call PlaceString
	and a
	ret

.editable
	ld hl, wOptions2
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit GEN2_EVOS_OPT, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit GEN2_EVOS_OPT, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit GEN2_EVOS_OPT, [hl]
	jr nz, .ToggleOn
	jr .ToggleOff

.ToggleOn:
	set GEN2_EVOS_OPT, [hl] ; Bit 6 = 1 when ON
	ld de, .On
	jr .Display

.ToggleOff:
	res GEN2_EVOS_OPT, [hl] ; Bit 6 = 0 when OFF
	ld de, .Off

.Display:
	hlcoord 11, 5 ; Page 2 row 5
	call PlaceString
	and a
	ret

.On:           db "ON @"
.Off:          db "OFF@"
.Gen2ModeNote: db "(GEN 2 MODE):ON@"
.PostHOFNote:  db "   (POST-E4):ON@"

Options_FastHatch:
	ld hl, wOptions2
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit FAST_HATCH_OPT, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit FAST_HATCH_OPT, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit FAST_HATCH_OPT, [hl]
	jr nz, .ToggleOn
	jr .ToggleOff

.ToggleOn:
	set FAST_HATCH_OPT, [hl]
	ld de, .On
	jr .Display

.ToggleOff:
	res FAST_HATCH_OPT, [hl]
	ld de, .Off

.Display:
	hlcoord 11, 7 ; Page 2 row 7
	call PlaceString
	and a
	ret

.On:  db "ON @"
.Off: db "OFF@"

Options_Nicknames:
	ld hl, wOptions
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit NO_NICKNAMES_OPT, [hl]
	jr nz, .ToggleOn
	jr .ToggleOff

.LeftPressed:
	bit NO_NICKNAMES_OPT, [hl]
	jr z, .ToggleOff
	jr .ToggleOn

.NonePressed:
	bit NO_NICKNAMES_OPT, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.ToggleOn:
	res NO_NICKNAMES_OPT, [hl] ; Bit 3 = 0 when ON (ask for nicknames)
	ld de, .On
	jr .Display

.ToggleOff:
	set NO_NICKNAMES_OPT, [hl] ; Bit 3 = 1 when OFF (skip nicknames)
	ld de, .Off

.Display:
	hlcoord 11, 9 ; Page 2 row 9
	call PlaceString
	and a
	ret

.On:  db "ON @"
.Off: db "OFF@"

Options_CheapItems:
	ld hl, wOptions3
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit CHEAP_ITEMS_OPT, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit CHEAP_ITEMS_OPT, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit CHEAP_ITEMS_OPT, [hl]
	jr nz, .ToggleOn
	jr .ToggleOff

.ToggleOn:
	set CHEAP_ITEMS_OPT, [hl]
	ld de, .On
	jr .Display

.ToggleOff:
	res CHEAP_ITEMS_OPT, [hl]
	ld de, .Off

.Display:
	hlcoord 11, 11 ; Page 2 row 11
	call PlaceString
	and a
	ret

.On:  db "ON @"
.Off: db "OFF@"

Options_MysteryGift:
	ld hl, wOptions3
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit UNLIMITED_MG_OPT, [hl]
	jr nz, .ToggleOnce
	jr .ToggleUnlimited

.LeftPressed:
	bit UNLIMITED_MG_OPT, [hl]
	jr z, .ToggleUnlimited
	jr .ToggleOnce

.NonePressed:
	bit UNLIMITED_MG_OPT, [hl]
	jr nz, .ToggleUnlimited
	jr .ToggleOnce

.ToggleUnlimited:
	set UNLIMITED_MG_OPT, [hl]
	ld de, .Unlimited
	jr .Display

.ToggleOnce:
	res UNLIMITED_MG_OPT, [hl]
	ld de, .Once

.Display:
	hlcoord 11, 13 ; Page 2 row 13
	call PlaceString
	and a
	ret

.Once:      db "ONCE    @"
.Unlimited: db "INFINITE@"

Options_InfiniteRepel:
	ld hl, wOptions3
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit INF_REPEL_OPT, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit INF_REPEL_OPT, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit INF_REPEL_OPT, [hl]
	jr nz, .ToggleOn
	jr .ToggleOff

.ToggleOn:
	set INF_REPEL_OPT, [hl]
	ld de, .On
	jr .Display

.ToggleOff:
	res INF_REPEL_OPT, [hl]
	ld de, .Off

.Display:
	hlcoord 11, 15 ; Page 2 row 15
	call PlaceString
	and a
	ret

.On:  db "ON @"
.Off: db "OFF@"

Options_Cancel:
	ldh a, [hJoyPressed]
	and A_BUTTON
	jr nz, .Exit
	and a
	ret

.Exit:
	scf
	ret


OptionsControl:
	ld hl, wJumptableIndex
	ldh a, [hJoyLast]
	cp D_DOWN
	jr z, .DownPressed
	cp D_UP
	jr z, .UpPressed
	and a
	ret

.DownPressed:
	ld a, [hl]
	bit 7, a
	jr nz, .down_p2
	cp OPT_PAGE1_CANCEL
	jr nz, .inc
	ld [hl], OPT_PAGE1_NEXT
	scf
	ret
.down_p2
	cp OPT_PAGE2_CANCEL
	jr nz, .check_skip_gen2_down
	ld [hl], OPT_PAGE2_PREV
	scf
	ret
.check_skip_gen2_down
	cp OPT_EXP_BOOST
	jr nz, .inc
	ld a, [wChallengeMode]
	and a
	jr z, .inc
	ld [hl], OPT_FAST_HATCH
	scf
	ret
.inc
	inc [hl]
	scf
	ret

.UpPressed:
	ld a, [hl]
	bit 7, a
	jr nz, .up_p2
	cp OPT_PAGE1_NEXT
	jr nz, .dec
	ld [hl], OPT_PAGE1_CANCEL
	scf
	ret
.up_p2
	cp OPT_PAGE2_PREV
	jr nz, .check_skip_gen2_up
	ld [hl], OPT_PAGE2_CANCEL
	scf
	ret
.check_skip_gen2_up
	cp OPT_FAST_HATCH
	jr nz, .dec
	ld a, [wChallengeMode]
	and a
	jr z, .dec
	ld [hl], OPT_EXP_BOOST
	scf
	ret
.dec
	dec [hl]
	scf
	ret


Options_UpdateCursorPosition:
	hlcoord 1, 1
	ld de, SCREEN_WIDTH
	ld c, SCREEN_HEIGHT - 2
.loop
	ld [hl], " "
	add hl, de
	dec c
	jr nz, .loop

	ld a, [wJumptableIndex]
	bit 7, a
	jr nz, .cursor_p2

; Page 1 cursor rows
	cp OPT_PAGE1_NEXT
	jr nz, .check_p1_cancel
	hlcoord 1, 1
	ld [hl], "▶"
	ret
.check_p1_cancel
	cp OPT_PAGE1_CANCEL
	jr nz, .p1_standard
	hlcoord 1, 16
	ld [hl], "▶"
	ret
.p1_standard
	dec a ; index 1..7 -> 0..6 -> rows 2, 4, 6, 8, 10, 12, 14
	hlcoord 1, 2
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	ld [hl], "▶"
	ret

.cursor_p2
; Page 2 cursor rows
	cp OPT_PAGE2_PREV
	jr nz, .check_p2_cancel
	hlcoord 1, 1
	ld [hl], "▶"
	ret
.check_p2_cancel
	cp OPT_PAGE2_CANCEL
	jr nz, .p2_standard
	hlcoord 1, 16
	ld [hl], "▶"
	ret
.p2_standard
	and $7f
	dec a ; index 1..3 -> 0..2 -> rows 2, 4, 6
	hlcoord 1, 2
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	ld [hl], "▶"
	ret

