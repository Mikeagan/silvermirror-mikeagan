	const_def
		const DEXENTRY_LORE                 ; 0  / 0x00 ; bit 0, $1
	const DEXENTRY_BASESTATS            ; 1  / 0x01 ; bit 1, $2
	const DEXENTRY_LVLUP                ; 2  / 0x02 ; bit 2, $4
	const DEXENTRY_FIELD                ; 3  / 0x03 ; bit 3, $8
	const DEXENTRY_EGG                  ; 4  / 0x04 ; bit 4, $10, 16
	const DEXENTRY_TMS                  ; 5  / 0x05 ; bit 5, $20, 32
	; const DEXENTRY_HMS                ; bit 6, $40, 64
	const DEXENTRY_MTS                  ; 6  / 0x06 ; bit 7, $80, 128
	const DEXENTRY_EVO                  ; 7  / 0x07
	const DEXENTRY_PICS                 ; 8  / 0x08
	const DEXENTRY_AREA_NONE            ; 9  / 0x09
	const DEXENTRY_AREA_GRASS_JOHTO     ; 10 / 0x0A
	const DEXENTRY_AREA_GRASS_KANTO     ; 11 / 0x0B
	const DEXENTRY_AREA_GRASS_SWARM     ; 12 / 0x0C
	const DEXENTRY_AREA_GRASS_SWARM_ALT ; 13 / 0x0D
	const DEXENTRY_AREA_SURF_JOHTO      ; 14 / 0x0E
	const DEXENTRY_AREA_SURF_KANTO      ; 15 / 0x0F
	const DEXENTRY_AREA_SURF_SWARM      ; 16 / 0x10
	const DEXENTRY_AREA_SURF_SWARM_ALT  ; 17 / 0x11
	const DEXENTRY_AREA_OLD_ROD         ; 18 / 0x12
	const DEXENTRY_AREA_GOOD_ROD        ; 19 / 0x13
	const DEXENTRY_AREA_SUPER_ROD       ; 20 / 0x14
	const DEXENTRY_AREA_TREES_COMMON    ; 21 / 0x15
	const DEXENTRY_AREA_TREES_RARE      ; 22 / 0x16
	const DEXENTRY_AREA_ROCKSMASH       ; 23 / 0x17
	const DEXENTRY_AREA_CONTEST         ; 24 / 0x18
	const DEXENTRY_AREA_SAFARI          ; 25 / 0x19
	const DEXENTRY_AREA_ROAMING         ; 26 / 0x1A
	const DEXENTRY_AREA_CASINO          ; 27 / 0x1B
	const DEXENTRY_AREA_NPCTRADES       ; 28 / 0x1C
	const DEXENTRY_AREA_EVENTWILDMONS   ; 29 / 0x1D
	const DEXENTRY_AREA_GIFTMONS        ; 30 / 0x1E
	
EXPORT DEXENTRY_LORE
EXPORT DEXENTRY_BASESTATS
EXPORT DEXENTRY_LVLUP
EXPORT DEXENTRY_FIELD
EXPORT DEXENTRY_EGG
EXPORT DEXENTRY_TMS
; EXPORT DEXENTRY_HMS
EXPORT DEXENTRY_MTS
EXPORT DEXENTRY_EVO		 ; 7
EXPORT DEXENTRY_PICS      ; 8

EXPORT DEXENTRY_AREA_GRASS_JOHTO
EXPORT DEXENTRY_AREA_GRASS_KANTO
EXPORT DEXENTRY_AREA_GRASS_SWARM
EXPORT DEXENTRY_AREA_GRASS_SWARM_ALT

EXPORT DEXENTRY_AREA_SURF_JOHTO
EXPORT DEXENTRY_AREA_SURF_KANTO
EXPORT DEXENTRY_AREA_SURF_SWARM
EXPORT DEXENTRY_AREA_SURF_SWARM_ALT

EXPORT DEXENTRY_AREA_OLD_ROD
EXPORT DEXENTRY_AREA_GOOD_ROD
EXPORT DEXENTRY_AREA_SUPER_ROD
EXPORT DEXENTRY_AREA_TREES_COMMON
EXPORT DEXENTRY_AREA_TREES_RARE
EXPORT DEXENTRY_AREA_ROCKSMASH
EXPORT DEXENTRY_AREA_CONTEST
EXPORT DEXENTRY_AREA_SAFARI
EXPORT DEXENTRY_AREA_ROAMING
EXPORT DEXENTRY_AREA_CASINO
EXPORT DEXENTRY_AREA_NPCTRADES
EXPORT DEXENTRY_AREA_EVENTWILDMONS
EXPORT DEXENTRY_AREA_GIFTMONS

EXPORT DEXENTRY_AREA_NONE

DEF NUM_FIELD_MOVES EQU 8 
DEF MOVESPAGES_CONT_MASK EQU %00000011

AnimateDexSearchSlowpoke:
	ld hl, .FrameIDs
	ld b, 25
.loop
	ld a, [hli]

	; Wrap around
	cp $fe
	jr nz, .ok
	ld hl, .FrameIDs
	ld a, [hli]
.ok

	ld [wDexSearchSlowpokeFrame], a
	ld a, [hli]
	ld c, a
	push bc
	push hl
	call DoDexSearchSlowpokeFrame
	pop hl
	pop bc
	call DelayFrames
	dec b
	jr nz, .loop
	xor a
	ld [wDexSearchSlowpokeFrame], a
	call DoDexSearchSlowpokeFrame
	ld c, 32
	call DelayFrames
	ret

.FrameIDs:
	; frame ID, duration
	db 0, 7
	db 1, 7
	db 2, 7
	db 3, 7
	db 4, 7
	db -2

DoDexSearchSlowpokeFrame:
	ld a, [wDexSearchSlowpokeFrame]
	ld hl, .SlowpokeSpriteData
	ld de, wShadowOAMSprite00
.loop
	ld a, [hli]
	cp -1
	ret z
	ld [de], a ; y
	inc de
	ld a, [hli]
	ld [de], a ; x
	inc de
	ld a, [wDexSearchSlowpokeFrame]
	ld b, a
	add a
	add b
	add [hl]
	inc hl
	ld [de], a ; tile id
	inc de
	ld a, [hli]
	ld [de], a ; attributes
	inc de
	jr .loop

.SlowpokeSpriteData:
	dbsprite  9, 11, 0, 0, $00, 0
	dbsprite 10, 11, 0, 0, $01, 0
	dbsprite 11, 11, 0, 0, $02, 0
	dbsprite  9, 12, 0, 0, $10, 0
	dbsprite 10, 12, 0, 0, $11, 0
	dbsprite 11, 12, 0, 0, $12, 0
	dbsprite  9, 13, 0, 0, $20, 0
	dbsprite 10, 13, 0, 0, $21, 0
	dbsprite 11, 13, 0, 0, $22, 0
	db -1

HandlePageNumReset:
	ld b, a
	ld a, [wPokedexEntryType]
	cp b
	ret z
	ld a, b
	ld [wPokedexEntryType], a
	xor a
	ld [wPokedexEntryPageNum], a
	ret

DisplayDexEntry:
	ld a, [wPokedexEntryType]
	and a
	jr nz, .next
	ld a, DEXENTRY_LORE
	call HandlePageNumReset
	hlcoord 8, 1
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .not_shiny
	ld [hl], "<DEX_⁂>"
	jr .next
.not_shiny
	ld [hl], " "	
.next
	ld a, DEXENTRY_LORE
	call HandlePageNumReset
; erase bottom half of page
	hlcoord 1, 8
	lb bc, 8, SCREEN_WIDTH - 1
	call ClearBox
; take away page num and A press since we're assuming we haven't seen the mon
; will re-print if we have, later
	hlcoord 17, 5
	ld bc, 3 ; box 2 tiles high, 9 wide
	ld a, $4e ; category box horizontal line
	call ByteFill
; skinny horizontal line halfway down page
	hlcoord 1, 8
	ld bc, SCREEN_WIDTH - 1
	ld a, $55
	call ByteFill

	call DisplayDexMonType_CustomGFX

	ld a, [wTempSpecies]
	ld b, a
	call GetDexEntryPointer
	ld a, b
	hlcoord 9, 6
	call PlaceFarString ; dex species nickname
	hlcoord 9, 7
	ld de, String_pokemon
	call PlaceString

	ld a, [wTempSpecies]
	dec a
	call CheckCaughtMon
	jp z, UncaughtMon_Info_Erase_PageNum ; leave if we haven't caught

	; print (A) > indicator for caught mon
	hlcoord 18, 5
	ld [hl], $6c
	inc hl
	ld [hl], $60

	hlcoord 18, 7
	ld [hl], $61 ; P.
	inc hl
	ld a, [wPokedexEntryPageNum]
	and $1
	add $62 ; 1 or 2
	ld [hl], a

	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	ld a, [wTempSpecies]
	ld b, a
	ld a, [wPokedexEntryPageNum]
	and $1
	ld c, a
	call GetDexEntryPagePointer

	; b = bank, de = pointer to dex description text
	ld a, b
	hlcoord 2, 10
	call PrintDexEntrySafe
	ret


PrintDexEntrySafe:
; Prints a dex entry string at bank 'a', pointer 'de', to screen 'hl',
; using GetFarByte so ROMX never unmaps itself and screen ptr 'hl' is preserved.
	ld b, a
	push hl
.loop
	push hl
	push bc
	ld h, d
	ld l, e
	ld a, b
	call GetFarByte
	pop bc
	pop hl
	inc de
	cp "@"
	jr z, .done
	cp "<DEXEND>"
	jr z, .done_dot
	cp "<NEXT>"
	jr z, .next_line
	ld [hli], a
	jr .loop
.next_line
	pop hl
	push bc
	ld bc, 2 * SCREEN_WIDTH
	add hl, bc
	pop bc
	push hl
	jr .loop
.done_dot
	ld [hl], "."
.done
	pop hl
	ret



GetDexEntryPointer::
; return dex entry pointer b:de for species b
	push hl
	ld hl, PokedexDataPointerTable
	ld a, b
	dec a
	push af
	ld d, 0
	ld e, a
	add hl, de
	add hl, de
	ld a, BANK(PokedexDataPointerTable)
	call GetFarWord
	ld d, h
	ld e, l
	pop af
	rlca
	rlca
	maskbits NUM_DEX_ENTRY_BANKS
	ld hl, .PokedexEntryBanks
	ld b, 0
	ld c, a
	add hl, bc
	ld a, BANK(PokedexDataPointerTable)
	call GetFarByte
	ld b, a
	pop hl
	ret

.PokedexEntryBanks:
	db BANK("Pokedex Entries 001-064")
	db BANK("Pokedex Entries 065-128")
	db BANK("Pokedex Entries 129-192")
	db BANK("Pokedex Entries 193-251")


String_pokemon::
	db "POKéMON @"

GetDexEntryPagePointer:
	push bc
	call GetDexEntryPointer
	ld a, b ; preserve returned bank in a
	pop bc  ; restore c (page num 0 or 1)
	ld b, a ; put returned bank back in b

	push hl
	ld h, d
	ld l, e
; skip species name
.loop1
	push bc
	ld a, b
	call GetFarByte
	pop bc
	inc hl
	cp "@"
	jr nz, .loop1
; skip height and weight
rept 4
	inc hl
endr
; if c == 0: done (page 1)
	ld a, c
	and a
	jr z, .done

; skip entry
.loop2
	push bc
	ld a, b
	call GetFarByte
	pop bc
	inc hl
	cp "<PAGE>"
	jr z, .done
	cp "@"
	jr nz, .loop2
.done
	ld d, h
	ld e, l
	pop hl
	ret


DisplayDexMonType_CustomGFX:
	call GetBaseData
	ld a, [wBaseType1]

	ld c, a ; farcall will clobber a for the bank
	predef GetMonTypeIndex ; returns adjusted Type Index in 'c'
	ld a, c
; load the tiles
	ld hl, TypeLightIconGFX
	ld bc, 4 * LEN_2BPP_TILE
	call AddNTimes
	ld d, h
	ld e, l

	ld a, $1
	ldh [rVBK], a
	ld hl, vTiles2 tile $77
	lb bc, BANK(TypeLightIconGFX), 4
	call Request2bpp

	hlcoord 9, 4
	ld [hl], $77
	inc hl
	ld [hl], $78
	inc hl
	ld [hl], $79
	inc hl
	ld [hl], $7a

	ld a, $0
	ldh [rVBK], a

	; Set VRAM bank 1 ($08) on Type 1 badge tiles (hlcoord 9, 4, 4 tiles wide)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wAttrmap)
	ldh [rSVBK], a
	hlcoord 9, 4, wAttrmap
	ld c, 4
.attr_loop1
	ld a, [hl]
	or $08
	ld [hli], a
	dec c
	jr nz, .attr_loop1
	pop af
	ldh [rSVBK], a

; 2nd Type
	ld a, [wBaseType1]
	ld b, a
	ld a, [wBaseType2]
	cp b
	ret z

	ld c, a ; farcall will clobber a for the bank
	predef GetMonTypeIndex ; returns adjusted Type Index in 'c'
	ld a, c
; load type 2 tiles
	ld hl, TypeDarkIconGFX
	ld bc, 4 * LEN_2BPP_TILE
	call AddNTimes
	ld d, h
	ld e, l

	ld a, $1
	ldh [rVBK], a

	ld hl, vTiles2 tile $7b
	lb bc, BANK(TypeDarkIconGFX), 4
	call Request2bpp
	hlcoord 13, 4
	ld [hl], $7b
	inc hl
	ld [hl], $7c
	inc hl
	ld [hl], $7d
	inc hl
	ld [hl], $7e
	ld a, $0
	ldh [rVBK], a

	; Set VRAM bank 1 ($08) on Type 2 badge tiles (hlcoord 13, 4, 4 tiles wide)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wAttrmap)
	ldh [rSVBK], a
	hlcoord 13, 4, wAttrmap
	ld c, 4
.attr_loop2
	ld a, [hl]
	or $08
	ld [hli], a
	dec c
	jr nz, .attr_loop2
	pop af
	ldh [rSVBK], a
	ret


; DEX_NO_CUSTOM_GFX_PrintType_Short:
; ; Print type a at hl.
; 	; shouldnt need to double index
; 	push hl
; 	ld hl, .Types
; 	ld bc, 4 ; since each entry is 4 bytes
; 	call AddNTimes
; 	ld d, h
; 	ld e, l
; 	pop hl
; 	jp PlaceString

; .Types
; 	db "NRM@"
; 	db "FGT@"
; 	db "FLY@"
; 	db "PSN@"
; 	db "GRD@"
; 	db "RCK@"
; 	db "BUG@"
; 	db "GST@"
; 	db "STL@"
; 	db "FIR@"
; 	db "WTR@"
; 	db "GRS@"
; 	db "ELC@"
; 	db "PSY@"
; 	db "ICE@"
; 	db "DRG@"
; 	db "DRK@"

INCLUDE "data/pokemon/dex_entry_pointers.asm"
INCLUDE "engine/pokedex/pokedex_evolution_page.asm"
INCLUDE "engine/pokedex/pokedex_stats_page.asm"
INCLUDE "engine/pokedex/pokedex_pics_page.asm"
INCLUDE "engine/pokedex/pokedex_moves_page.asm"
INCLUDE "engine/pokedex/pokedex_area_page.asm"

Pokedex_Clearbox:
	lb bc, 7, SCREEN_WIDTH - 1
	hlcoord 1, 9
	call ClearBox

	; Reset BG palette bits (0..2) on rows 9..15 so AREA's Blue Moon palette ($07) never bleeds onto other tabs
	hlcoord 0, 9, wAttrmap
	ld bc, SCREEN_WIDTH * 7
.reset_attr_loop
	ld a, [hl]
	and $f8 ; keep VRAM bank bit ($08), clear palette bits (0..2) to Palette 0
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .reset_attr_loop
	ret

DexEntry_adjusthlcoord:
	; given: current printed lines in c
	push af
	push de
	ld a, 20
	; the num of moves already printed should still be in bc
	call SimpleMultiply ; uses c as the other number
	; result in a
	ld d, 0
	ld e, a
	add hl, de ; allows us to print on the proper row lol
	pop de
	pop af
	ret

;Updated to wrap around back to page 1 if hit the POKEDEX_STATSPAGE_MAX_PAGE_NUM
DexEntry_IncPageNum:
	ld a, [wPokedexEntryPageNum]
	inc a
	ld b, a
	ld a, [wPokedexEntryType] ; check HandlePageNumReset for your exact WRAM label
	cp DEXENTRY_BASESTATS
	ld a, b
	jr nz, .done
	cp POKEDEX_STATSPAGE_MAX_PAGE_NUM
	jr c, .done
	xor a
.done
	ld [wPokedexEntryPageNum], a
	ret

Pokedex_PrintPageNum:
	push hl
; print A > indicator
	hlcoord 19, 5
	ld [hl], $60
	dec hl
	ld [hl], $6c
; ; vertical line, right side	
; 	hlcoord 19, 6
; 	ld [hl], $6e

; print page num
	ld a, [wPokedexEntryPageNum]
	; a = page num, starting with 0 as page 1
	hlcoord 18, 7
	ld [hl], $61 ; p. vram1
	inc hl
	cp 10 ; if we are past nine pages
	jr c, .checkdone
	ld a, 9
.checkdone
	add $62 ; this is how we get the page num tile
	ld [hl], a ; #
	pop hl
	ld a, [wPokedexEntryPageNum]
	ret

DexEntry_NextCategory:
	ld [wPokedexEntryType], a
	xor a
	ld [wPokedexEntryPageNum], a
	ld [wPokedexStatus], a
	ret

Print_Category_text:
	; given: hl is bottom str ptr, de is top string ptr
	; they all go at 8,6 and 8,7, all strings are 12 chars
	push hl ; bottom str ptr
	hlcoord 9, 6
	; de is already loaded
	call PlaceString
	hlcoord 9, 7
	pop de ; bottom string ptr
	call PlaceString
	ret

UncaughtMon_Info_Erase_PageNum:
; overwrite the A button with plain line
; erase page num
	hlcoord 18, 5
	ld bc, 2
	ld a, $4e ; category box border
	call ByteFill
	hlcoord 18, 7
	ld bc, 2
	ld a, " " ; category box border
	call ByteFill	
	ret

SECTION "Pokedex CGB Helpers", ROMX

_CGB_Pokedex_EvoPage_Far::
	ld a, PREDEFPAL_POKEDEX
	farcall GetPredefPal
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, BANK(GetPredefPal)
	ld de, wBGPals1
	ld bc, 1 palettes
	call FarCopyBytes ; dex interface palette
	pop af
	ldh [rSVBK], a

	ld a, [wCurPartySpecies]
	farcall GetMonPalettePointer
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .not_shiny
	inc hl
	inc hl
	inc hl
	inc hl
.not_shiny
	ld de, wBGPals1 palette 1
	call .LoadMonPalFromBank2

	ld a, [wPokedexEvoStage2]
	and a
	jr z, .skip_stage2
	farcall GetMonPalettePointer
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .not_shiny2
	inc hl
	inc hl
	inc hl
	inc hl
.not_shiny2
	ld de, wBGPals1 palette 2
	call .LoadMonPalFromBank2
.skip_stage2

	ld a, [wPokedexEvoStage3]
	and a
	jr z, .skip_stage3
	farcall GetMonPalettePointer
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .not_shiny3
	inc hl
	inc hl
	inc hl
	inc hl
.not_shiny3
	ld de, wBGPals1 palette 3
	call .LoadMonPalFromBank2
.skip_stage3

	; Entire EVO screen uses VRAM Bank 1 ($08) for FontInversed, ExtraTiles, borders, and type badges
	hlcoord 0, 0, wAttrmap
	lb bc, SCREEN_HEIGHT, SCREEN_WIDTH
	ld a, $08 ; palette 0 + VRAM bank 1
	call FillBoxCGB

	; Slot 0 (Stage 1, rows 2..3, cols 16..19): type badges use palette 1 + VRAM bank 1
	hlcoord 16, 2, wAttrmap
	lb bc, 2, 4
	ld a, $1 | $08
	call FillBoxCGB

	; Slot 1 (rows 6..7, cols 16..19): type badges use palette 2 + VRAM bank 1
	hlcoord 16, 6, wAttrmap
	lb bc, 2, 4
	ld a, $2 | $08
	call FillBoxCGB

	; Slot 2 (rows 10..11, cols 16..19): type badges use palette 3 + VRAM bank 1
	hlcoord 16, 10, wAttrmap
	lb bc, 2, 4
	ld a, $3 | $08
	call FillBoxCGB

	; Slot 3 (rows 14..15, cols 16..19): type badges use palette 4 + VRAM bank 1
	hlcoord 16, 14, wAttrmap
	lb bc, 2, 4
	ld a, $4 | $08
	call FillBoxCGB

	farcall InitPartyMenuOBPals


.LoadMonPalFromBank2:
	; hl = 4-byte mon palette in BANK(PokemonPalettes), de = destination in wBGPals1
	push hl
	push de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	pop af
	ldh [rSVBK], a
	pop de
	pop hl
	inc de
	inc de
	push de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, BANK(PokemonPalettes)
	ld bc, 4
	call FarCopyBytes
	pop af
	ldh [rSVBK], a
	pop de
	inc de
	inc de
	inc de
	inc de
	farcall LoadSingleBlackPal
	ret

.LoadLocalPal:
	; hl = 8-byte palette in current bank, de = destination in wBGPals1/wOBPals1
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld bc, 8
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ret

.CursorPalette:
INCLUDE "gfx/pokedex/cursor.pal"

_CGB_Pokedex_PicsPage_Far::
	ld de, wBGPals1
	ld a, PREDEFPAL_POKEDEX
	call GetPredefPal
	call LoadHLPaletteIntoDE ; dex interface palette (pal 0)

	ld a, [wCurPartySpecies]
	cp $ff
	jr nz, .is_pokemon
	ld de, wBGPals1 palette 1
	ld hl, PokedexQuestionMarkPalette
	call LoadHLPaletteIntoDE
	jr .got_palette

.is_pokemon
	call GetMonPalettePointer
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .not_shiny
	inc hl
	inc hl
	inc hl
	inc hl
.not_shiny
	ld de, wBGPals1 palette 1
	call LoadPalette_White_Col1_Col2_Black ; mon palette (pal 1)

.got_palette
	; Default entire screen to Palette 0 + VRAM Bank 1 ($08) for black/border tiles
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, $0 | $08
	call ByteFill

	; Frontpic (top-left 7x7): Palette 1 + VRAM Bank 0
	hlcoord 2, 1, wAttrmap
	lb bc, 7, 7
	ld a, $1
	call FillBoxCGB

	; Backpic (top-right 6x6): Palette 1 + VRAM Bank 0
	hlcoord 11, 2, wAttrmap
	lb bc, 6, 6
	ld a, $1
	call FillBoxCGB

	; Caught Pokeball + Species Name on middle red bar: Palette 0 + VRAM Bank 0
	hlcoord 5, 11, wAttrmap
	lb bc, 1, 12
	ld a, $0
	call FillBoxCGB

	; Bottom button prompt text (SELECT>SHINY / START>CRY): Palette 0 + VRAM Bank 0
	hlcoord 2, 17, wAttrmap
	lb bc, 1, 16
	ld a, $0
	call FillBoxCGB

	ld de, wOBPals1
	ld a, PREDEFPAL_POKEDEX
	call GetPredefPal
	call LoadHLPaletteIntoDE
	ld de, wOBPals1 palette 1
	ld hl, PokedexCursorPalette
	call LoadHLPaletteIntoDE
	farcall CheckPokedexColor
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.PokedexQuestionMarkPalette:
INCLUDE "gfx/pokedex/question_mark.pal"

.CursorPalette:
INCLUDE "gfx/pokedex/cursor.pal"



CheckPokedexColor::
	ld a, [wCurPokedexColor]
	and a ; DEXCOLOR_RED
	ret z
	ld de, wBGPals1 palette 0 + 2
	ld hl, PokedexColorPalettes
	dec a
	ld b, 0
	ld c, a
	add hl, bc
	add hl, bc
	add hl, bc
	add hl, bc
	ld bc, 4
	farcall FarCopyColorWRAM

	ld a, [wCurPokedexColor]
	ld de, wOBPals1 palette 0 + 2
	ld hl, PokedexColorPalettes
	dec a
	ld b, 0
	ld c, a
	add hl, bc
	add hl, bc
	add hl, bc
	add hl, bc
	ld bc, 4
	farcall FarCopyColorWRAM
	ret

PokedexColorPalettes:
	RGB 13, 18, 31, 06, 10, 25 ; DEXCOLOR_BLUE
	RGB 24, 15, 31, 16, 07, 25 ; DEXCOLOR_PURPLE
	RGB 26, 20, 12, 18, 12, 05 ; DEXCOLOR_BROWN
	RGB 13, 28, 13, 05, 19, 05 ; DEXCOLOR_GREEN
	RGB 31, 18, 25, 25, 09, 17 ; DEXCOLOR_PINK
	RGB 31, 29, 09, 25, 21, 00 ; DEXCOLOR_YELLOW
	RGB 12, 29, 30, 04, 20, 22 ; DEXCOLOR_CYAN
	RGB 23, 23, 23, 14, 14, 14 ; DEXCOLOR_GRAY

LoadDexTypePals::
	; Loads Type 1 into wBGPals1 palette 2
	; Loads Type 2 into wBGPals1 palette 3
	ld a, [wBaseType1]
	ld c, a
	farcall GetMonTypeIndex
	ld de, wBGPals1 palette 2
	call .LoadSingleDexTypePal

	ld a, [wBaseType2]
	ld c, a
	farcall GetMonTypeIndex
	ld de, wBGPals1 palette 3


.LoadSingleDexTypePal:
	; Look up 2-byte RGB color at TypeIconPals[c] in BANK(TypeIconPals)
	ld hl, TypeIconPals
	ld a, c
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, BANK(TypeIconPals)
	call GetFarWord ; returns 2-byte RGB color in hl

	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a

	; Slot 1 = White
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de

	; Slot 2 = TypeIconPals[c]
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	inc de

	; Slot 3 = same TypeIconPals[c]
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	inc de

	; Slot 4 = Black
	xor a
	ld [de], a
	inc de
	ld [de], a

	pop af
	ldh [rSVBK], a
	ret


EVO_LoadDexTypePals::
	; b = Type 1 index, c = Type 2 index, de = destination wBGPals1 palette address
	push bc
	ld c, b
	call LoadDexTypePals.LoadSingleDexTypePal
	pop bc
	jp LoadDexTypePals.LoadSingleDexTypePal


PlaceFrontpicAtHL::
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