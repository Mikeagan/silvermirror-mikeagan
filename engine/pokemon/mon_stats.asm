DrawPlayerHP:
	ld a, $1
	jr DrawHP

DrawEnemyHP:
	ld a, $2

DrawHP:
	ld [wWhichHPBar], a
	push hl
	push bc
	; box mons have full HP
	ld a, [wMonType]
	cp BOXMON
	jr z, .at_least_1_hp

	ld a, [wTempMonHP]
	ld b, a
	ld a, [wTempMonHP + 1]
	ld c, a

; Any HP?
	or b
	jr nz, .at_least_1_hp

	xor a
	ld c, a
	ld e, a
	ld a, 6
	ld d, a
	jp .fainted

.at_least_1_hp
	ld a, [wTempMonMaxHP]
	ld d, a
	ld a, [wTempMonMaxHP + 1]
	ld e, a
	ld a, [wMonType]
	cp BOXMON
	jr nz, .not_boxmon

	ld b, d
	ld c, e

.not_boxmon
	predef ComputeHPBarPixels
	ld a, 6
	ld d, a
	ld c, a

.fainted
	ld a, c
	pop bc
	ld c, a
	pop hl
	push de
	push hl
	push hl
	call DrawBattleHPBar
	pop hl

; Print HP
	bccoord 1, 1, 0
	add hl, bc
	ld de, wTempMonHP
	ld a, [wMonType]
	cp BOXMON
	jr nz, .not_boxmon_2
	ld de, wTempMonMaxHP
.not_boxmon_2
	lb bc, 2, 3
	call PrintNum

	ld a, "/"
	ld [hli], a

; Print max HP
	ld de, wTempMonMaxHP
	lb bc, 2, 3
	set 6, b
	call PrintNum
	pop hl
	pop de
	ret

PrintTempMonStats:
; Print wTempMon's stats at hl, with spacing bc.
	push bc
	push hl
	ld de, .StatNames
	call PlaceString
	pop hl
	pop bc
	add hl, bc
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld de, wTempMonAttack
	lb bc, 2, 3
	call .PrintStat
	ld de, wTempMonDefense
	call .PrintStat
	ld de, wTempMonSpclAtk
	call .PrintStat
	ld de, wTempMonSpclDef
	call .PrintStat
	ld de, wTempMonSpeed
	jp PrintNum

.PrintStat:
	push hl
	call PrintNum
	pop hl
	ld de, SCREEN_WIDTH * 2
	add hl, de
	ret

.StatNames:
	db   "ATTACK"
	next "DEFENSE"
	next "SP.ATK"
	next "SP.DEF"
	next "SPEED"
	next "@"

PrintTempMonIVs::
	farcall LoadFontsBattleExtra

	; Draw 15x8 box at top-left (x=0, y=0 -> top border row 0, inner rows 1..6, bottom border row 7)
	hlcoord 0, 0
	lb bc, 6, 13
	call Textbox

	; 1. HP IV (byte 0 bits 0..4) -> tile $64, row 1
	ld a, [wTempMonIVs + 0]
	and $1f
	ld b, $64
	ld de, .HPStr
	hlcoord 1, 1
	call .PrintIVRow

	; 2. ATK IV (byte 0 bits 5..7 | byte 1 bits 0..1 << 3) -> tile $68, row 2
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
	ld b, $68
	ld de, .AtkStr
	hlcoord 1, 2
	call .PrintIVRow

	; 3. DEF IV (byte 1 bits 2..6) -> tile $6c, row 3
	ld a, [wTempMonIVs + 1]
	srl a
	srl a
	and $1f
	ld b, $6c
	ld de, .DefStr
	hlcoord 1, 3
	call .PrintIVRow

	; 4. SPE IV (byte 1 bit 7 | byte 2 bits 0..3 << 1) -> tile $70, row 4
	ld a, [wTempMonIVs + 1]
	rlca
	and $01
	ld b, a
	ld a, [wTempMonIVs + 2]
	and $0f
	add a
	or b
	ld b, $70
	ld de, .SpeStr
	hlcoord 1, 4
	call .PrintIVRow

	; 5. SAT IV (byte 2 bits 4..7 | byte 3 bit 0 << 4) -> tile $74, row 5
	ld a, [wTempMonIVs + 2]
	swap a
	and $0f
	ld b, a
	ld a, [wTempMonIVs + 3]
	and $01
	swap a
	or b
	ld b, $74
	ld de, .SatStr
	hlcoord 1, 5
	call .PrintIVRow

	; 6. SDF IV (byte 3 bits 1..5) -> tile $78, row 6
	ld a, [wTempMonIVs + 3]
	srl a
	and $1f
	ld b, $78
	ld de, .SdfStr
	hlcoord 1, 6

.PrintIVRow:
	; Input: a = 5-bit IV (0..31), b = starting vTiles2 tile ID ($64..$78), de = label string, hl = row start (col 1)
	ld [wPokedexStatus], a
	push hl
	push bc

	; Place 3-char stat label at col 1
	call PlaceString

	; Compute source pointer in StatDataGFX for (IV / 2) into de
	ld a, [wPokedexStatus]
	srl a ; 0..15 bar index
	ld hl, StatDataGFX
	ld bc, 4 * LEN_2BPP_TILE
	call AddNTimes
	ld d, h
	ld e, l

	; Compute destination VRAM address vTiles2 + (tile_id * 16) into hl
	pop bc
	push bc
	ld l, b
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, vTiles2
	add hl, bc

	lb bc, BANK(StatDataGFX), 4
	call Request2bpp

	; Print 2-digit IV number at col + 7 (col 8..9), then 4 bar tiles at col + 9 (col 10..13)
	pop bc ; b = starting tile ID
	pop hl ; hl = col 1
	push bc
	push hl
	ld de, 7
	add hl, de
	ld de, wPokedexStatus
	lb bc, 1, 2
	call PrintNum

	pop hl
	pop bc
	ld de, 9
	add hl, de ; col 10..13
	ld [hl], b
	inc b
	inc hl
	ld [hl], b
	inc b
	inc hl
	ld [hl], b
	inc b
	inc hl
	ld [hl], b
	ret

.HPStr:  db "HP    @"
.AtkStr: db "ATK   @"
.DefStr: db "DEF   @"
.SpeStr: db "SPEED @"
.SatStr: db "SP.ATK@"
.SdfStr: db "SP.DEF@"



GetGender:
; Return the gender of a given monster (wCurPartyMon/wCurOTMon/wCurWildMon).
; When calling this function, a should be set to an appropriate wMonType value.

; return values:
; a = 1: f = nc|nz; male
; a = 0: f = nc|z;  female
;        f = c:  genderless

; Figure out what type of monster struct we're looking at.

; 0: PartyMon
	ld hl, wPartyMon1IVs
	ld bc, PARTYMON_STRUCT_LENGTH
	ld a, [wMonType]
	and a
	jr z, .PartyMon

	ld hl, wBufferMonIVs
	cp BUFFERMON
	jr z, .IVs

; 1: OTPartyMon
	ld hl, wOTPartyMon1IVs
	dec a
	jr z, .PartyMon

; 2: sBoxMon
	dec a
	jr z, .sBoxMon

; 3: Unknown
	ld hl, wTempMonIVs
	dec a
	jr z, .IVs

; else: WildMon
	ld hl, wEnemyMonIVs
	jr .IVs

.sBoxMon:
	; old box code access; crash
	di
	jp @

.PartyMon:
	ld a, [wCurPartyMon]
	call AddNTimes

.IVs:
; Read Bit 6 of MON_IVS + 3 (0 = Male, 1 = Female) into b
	inc hl
	inc hl
	inc hl
	ld a, [hl]
	and %01000000
	ld b, a

; Check the species' gender ratio for genderless / single-gender overrides.
	push bc
	ld a, [wCurPartySpecies]
	dec a
	ld hl, BaseData + BASE_GENDER
	ld bc, BASE_DATA_SIZE
	call AddNTimes
	pop bc

	ld a, BANK(BaseData)
	call GetFarByte

	cp GENDER_UNKNOWN
	jr z, .Genderless

	and a ; GENDER_F0?
	jr z, .Male

	cp GENDER_F100
	jr z, .Female

; Mixed-gender species: bit 6 == 0 -> Male, bit 6 != 0 -> Female
	ld a, b
	and a
	jr z, .Male

.Female:
	xor a
	ret

.Male:
	ld a, 1
	and a
	ret

.Genderless:
	scf
	ret


ListMovePP:
	ld a, [wNumMoves]
	inc a
	ld c, a
	ld a, NUM_MOVES
	sub c
	ld b, a
	push hl
	ld a, [wListMovesLineSpacing]
	ld e, a
	ld d, 0
	ld a, $3e ; P
	call .load_loop
	ld a, b
	and a
	jr z, .skip
	ld c, a
	ld a, "-"
	call .load_loop

.skip
	pop hl
	inc hl
	inc hl
	inc hl
	ld d, h
	ld e, l
	ld hl, wTempMonMoves
	ld b, 0
.loop
	ld a, [hli]
	and a
	jr z, .done
	push bc
	push hl
	push de
	ld hl, wMenuCursorY
	ld a, [hl]
	push af
	ld [hl], b
	push hl
	callfar GetMaxPPOfMove
	pop hl
	pop af
	ld [hl], a
	pop de
	pop hl
	push hl
	ld bc, wTempMonPP - (wTempMonMoves + 1)
	add hl, bc
	ld a, [hl]
	and $3f
	ld [wStringBuffer1 + 4], a
	ld h, d
	ld l, e
	push hl
	ld de, wStringBuffer1 + 4
	lb bc, 1, 2
	call PrintNum
	ld a, "/"
	ld [hli], a
	ld de, wTempPP
	lb bc, 1, 2
	set 6, b
	call PrintNum
	pop hl
	ld a, [wListMovesLineSpacing]
	ld e, a
	ld d, 0
	add hl, de
	ld d, h
	ld e, l
	pop hl
	pop bc
	inc b
	ld a, b
	cp NUM_MOVES
	jr nz, .loop

.done
	ret

.load_loop
	ld [hli], a
	ld [hld], a
	add hl, de
	dec c
	jr nz, .load_loop
	ret

;BrokenPlacePPUnits: ; unreferenced
;; Probably would have these parameters:
;; hl = starting coordinate
;; de = SCREEN_WIDTH or SCREEN_WIDTH * 2
;; c = the number of moves (1-4)
;.loop
;	ld [hl], $32 ; typo for P?
;	inc hl
;	ld [hl], $3e ; P
;	dec hl
;	add hl, de
;	dec c
;	jr nz, .loop
;	ret

Unused_PlaceEnemyHPLevel:
	push hl
	push hl
	ld hl, wPartyMonNicknames
	ld a, [wCurPartyMon]
	call GetNickname
	pop hl
	call PlaceString
	call CopyMonToTempMon
	pop hl
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .egg
	push hl
	ld bc, -12
	add hl, bc
	ld b, 0
	call DrawEnemyHP
	pop hl
	ld bc, 5
	add hl, bc
	push de
	call PrintLevel
	pop de

.egg
	ret

;PlaceStatusString:
;; Return nz if the status is not OK
;	push de
;	inc de
;	inc de
;	ld a, [de]
;	ld b, a
;	inc de
;	ld a, [de]
;	or b
;	pop de
;	jr nz, PlaceNonFaintStatus
;	push de
;	ld de, FntString
;	call CopyStatusString
;	pop de
;	ld a, TRUE
;	and a
;	ret
;
;FntString:
;	db "FNT@"

;CopyStatusString:
;	ld a, [de]
;	inc de
;	ld [hli], a
;	ld a, [de]
;	inc de
;	ld [hli], a
;	ld a, [de]
;	ld [hl], a
;	ret

;PlaceNonFaintStatus:
;	push de
;	ld a, [de]
;	ld de, PsnString
;	bit PSN, a
;	jr nz, .place
;	ld de, BrnString
;	bit BRN, a
;	jr nz, .place
;	ld de, FrzString
;	bit FRZ, a
;	jr nz, .place
;	ld de, ParString
;	bit PAR, a
;	jr nz, .place
;	ld de, SlpString
;	and SLP_MASK
;	jr z, .no_status
;
;.place
;	call CopyStatusString
;	ld a, TRUE
;	and a
;
;.no_status
;	pop de
;	ret

;SlpString: db "SLP@"
;PsnString: db "PSN@"
;BrnString: db "BRN@"
;FrzString: db "FRZ@"
;ParString: db "PAR@"

ListMoves:
; List moves at hl, spaced every [wListMovesLineSpacing] tiles.
	ld de, wListMoves_MoveIndicesBuffer
	ld b, 0
.moves_loop
	ld a, [de]
	inc de
	and a
	jr z, .no_more_moves
	push de
	push hl
	push hl
	ld [wCurSpecies], a
	ld a, MOVE_NAME
	ld [wNamedObjectType], a
	call GetName
	ld de, wStringBuffer1
	pop hl
	push bc
	call PlaceString
	pop bc
	ld a, b
	ld [wNumMoves], a
	inc b
	pop hl
	push bc
	ld a, [wListMovesLineSpacing]
	ld c, a
	ld b, 0
	add hl, bc
	pop bc
	pop de
	ld a, b
	cp NUM_MOVES
	jr z, .done
	jr .moves_loop

.no_more_moves
	ld a, b
.nonmove_loop
	push af
	ld [hl], "-"
	ld a, [wListMovesLineSpacing]
	ld c, a
	ld b, 0
	add hl, bc
	pop af
	inc a
	cp NUM_MOVES
	jr nz, .nonmove_loop

.done
	ret


Player_CheckToxicStatus:
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TOXIC, a
	ret z
	scf ; if we are Toxic'd set carry flag
	ret

Enemy_CheckToxicStatus:
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TOXIC, a
	ret z
	scf ; if we are Toxic'd set carry flag
	ret

Player_LoadNonFaintStatus:
	ld bc, 0	
	call Player_CheckToxicStatus
	jr nc, .player_check_status_nottoxic
	ld a, 7 ; status condition index for Toxic
	jr .player_loadgfx ; yes, we are toxic
.player_check_status_nottoxic
	ld de, wBattleMonStatus
	call GetStatusConditionIndex
	and a
	ret z ; .no_status
	cp $6 ; status condition index for FNT
	ret z
.player_loadgfx
	push af ; status index
; Load Player Status Tiles GFX into VRAM
	ld hl, StatusIconGFX
	ld bc, 2 * LEN_2BPP_TILE
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles2 tile $70
	lb bc, BANK(StatusIconGFX), 2
	call Request2bpp
	pop de ; status index, needs to be in 'd'
	push de ; status condition index
	farcall LoadPlayerStatusIconPalette
	pop af
	cp 6
	jr z, .player_fnt
	ld c, a
	ret
.player_fnt
	xor a
	ld c, a
	ret

Enemy_LoadNonFaintStatus:
	ld bc, 0
	call Enemy_CheckToxicStatus
	jr nc, .enemy_check_nontoxic
	ld a, 7 ; status condition index for Toxic
	jr .enemy_loadgfx ; yes, we are toxic
.enemy_check_nontoxic
	ld de, wEnemyMonStatus
	call GetStatusConditionIndex
	and a ; could also use c but this was a local call, so a is not clobbered
	ret z ; .no_status
	cp $6 ; faint
	ret z
.enemy_loadgfx
; Load Enemy Status Tiles GFX into VRAM
	push af ; status condition index
	ld hl, EnemyStatusIconGFX
	ld bc, 2 * LEN_2BPP_TILE
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles2 tile $72
	lb bc, BANK(EnemyStatusIconGFX), 2
	call Request2bpp

	pop de ; status condition index, needs to be in 'd'
	push de ; status condition index
	farcall LoadEnemyStatusIconPalette
	pop af ; status condition index
	cp 6 ; index 6 means the mon is fainted
	jr z, .enemy_fnt
	ld c, a ; status condition index
	ret
.enemy_fnt
	xor a ; status condition index
	ld c, a
	ret


GetMonTypeIndex:
	; type in c, because farcall clobbers a
	ld a, c
	and TYPE_MASK ; Phys/Spec Split only
;	; Skip Bird
;	cp BIRD_TYPE
;	jr c, .done
;	cp UNUSED_TYPES
;	dec a
;	jr c, .done
;	sub UNUSED_TYPES
;.done
	ld c, a
	ret


GetStatusConditionIndex:
; 'de' points to status condition bytes of a pokemon from a party_struct or battle_struct
; return the status condition index in 'a', and also 'd' for those who farcall
	push de
	inc de
	inc de
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	or b
	pop de
	jr z, .fnt
	ld a, [de]
	ld b, a
	and SLP_MASK
	ld a, 0
	jr nz, .slp
	bit PSN, b
	jr nz, .psn
	bit PAR, b
	jr nz, .par
	bit BRN, b
	jr nz, .brn
	bit FRZ, b
	jr nz, .frz
	ld d, a
	ret
	
.fnt
	inc a ; 6
.frz
	inc a ; 5
.brn
	inc a ; 4
.slp
	inc a ; 3
.par
	inc a ; 2
.psn
	inc a ; 1
	ld d, a
	ret

PrintTempMonEVs::
	; Top-left box: top border row 0, inner rows 1..6, bottom border row 7 (16 inner cols + 2 border = 18 wide)
	hlcoord 0, 0
	lb bc, 6, 14
	call Textbox

	; 1. HP EV (row 1)
	hlcoord 1, 1
	ld de, .HPEVStr
	ld bc, wTempMonEVs + 0
	call .PrintEVRow

	; 2. ATK EV (row 2)
	hlcoord 1, 2
	ld de, .AtkEVStr
	ld bc, wTempMonEVs + 1
	call .PrintEVRow

	; 3. DEF EV (row 3)
	hlcoord 1, 3
	ld de, .DefEVStr
	ld bc, wTempMonEVs + 2
	call .PrintEVRow

	; 4. SPD EV (row 4)
	hlcoord 1, 4
	ld de, .SpdEVStr
	ld bc, wTempMonEVs + 3
	call .PrintEVRow

	; 5. SAT EV (row 5)
	hlcoord 1, 5
	ld de, .SatEVStr
	ld bc, wTempMonEVs + 4
	call .PrintEVRow

	; 6. SDF EV (row 6)
	hlcoord 1, 6
	ld de, .SdfEVStr
	ld bc, wTempMonEVs + 5

.PrintEVRow:
	push bc
	push hl
	call PlaceString
	pop hl
	ld de, 11 ; col 1 + 11 = col 12..14 ("060")
	add hl, de
	pop de
	lb bc, PRINTNUM_LEADINGZEROS | 1, 3
	jp PrintNum

.HPEVStr:  db "HP     EV:@"
.AtkEVStr: db "ATK    EV:@"
.DefEVStr: db "DEF    EV:@"
.SpdEVStr: db "SPEED  EV:@"
.SatEVStr: db "SP.ATK EV:@"
.SdfEVStr: db "SP.DEF EV:@"

