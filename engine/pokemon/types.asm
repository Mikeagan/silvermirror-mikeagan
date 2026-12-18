PrintMonTypes:
; Print one or both types of [wCurSpecies]
; on the stats screen at hl.

	push hl
	call GetBaseData
	pop hl

	push hl
	ld a, [wBaseType1]
	call .Print

	; Single-typed monsters really
	; have two of the same type.
	ld a, [wBaseType1]
	ld b, a
	ld a, [wBaseType2]
	cp b
	pop hl
	jr z, .hide_type_2

	ld bc, SCREEN_WIDTH
	add hl, bc

.Print:
	ld b, a
	jp PrintType

.hide_type_2
	; Erase any type name that was here before.
	; Seems to be pointless in localized versions.
	ld a, " "
	ld bc, SCREEN_WIDTH - 3
	add hl, bc
	ld [hl], a
	inc bc
	add hl, bc
	ld bc, NAME_LENGTH_JAPANESE - 1
	jp ByteFill

GetHiddenPowerType:
	ld hl, wPartyMon1IVs
	ld bc, PARTYMON_STRUCT_LENGTH
	ld a, [wCurPartyMon]
	call AddNTimes
	jr HiddenPowerType

GetHiddenPowerBattleType:
	ld hl, wBattleMonIVs
	ldh a, [hBattleTurn]
	and a
	jr z, HiddenPowerType
	ld hl, wEnemyMonIVs
HiddenPowerType::
; Input: hl = pointer to MON_IVS (4 bytes)
; Output: a = Hidden Power type ID (1..16, skipping Normal), d = 60 base power
	ld d, 60
	push de
	push bc

	; Extract LSB of each of the 6 5-bit IVs from 4-byte MON_IVS at hl:
	;   HP   LSB: byte 0 bit 0 -> bit 0 (+1)
	;   Atk  LSB: byte 0 bit 5 -> bit 1 (+2)
	;   Def  LSB: byte 1 bit 2 -> bit 2 (+4)
	;   Spd  LSB: byte 1 bit 7 -> bit 3 (+8)
	;   SAtk LSB: byte 2 bit 4 -> bit 4 (+16)
	;   SDef LSB: byte 3 bit 1 -> bit 5 (+32)
	ld b, 0
	ld a, [hl]
	bit 0, a
	jr z, .no_hp
	set 0, b
.no_hp
	bit 5, a
	jr z, .no_atk
	set 1, b
.no_atk
	inc hl
	ld a, [hl]
	bit 2, a
	jr z, .no_def
	set 2, b
.no_def
	bit 7, a
	jr z, .no_spd
	set 3, b
.no_spd
	inc hl
	ld a, [hl]
	bit 4, a
	jr z, .no_satk
	set 4, b
.no_satk
	inc hl
	ld a, [hl]
	bit 1, a
	jr z, .no_sdef
	set 5, b
.no_sdef

	; Compute floor((b * 15) / 63) + 1
	; b is 0..63, so b * 15 <= 945 (fits in 16 bits)
	ld a, b
	ld l, a
	ld h, 0
	ld e, l
	ld d, h
	add hl, hl ; * 2
	add hl, hl ; * 4
	add hl, hl ; * 8
	add hl, hl ; * 16
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a ; hl = b * 15

	; Divide hl by 63 via repeated subtraction (max 15 iterations)
	ld c, 0
.div63
	ld a, l
	sub 63
	ld e, a
	ld a, h
	sbc 0
	jr c, .got_type
	ld h, a
	ld l, e
	inc c
	jr .div63

.got_type
	ld a, c
	inc a ; Skip Normal (1..16)
	pop bc
	pop de
	ld e, a ; preserve return value in e across farcall!
	ret



PrintBattleMoveType:
; Print the type of move b at hl.
	push hl
	ld a, b
	cp HIDDEN_POWER
	jr z, .print_hidden_power
	dec a
	ld bc, MOVE_LENGTH
	ld hl, Moves
	call AddNTimes
	ld de, wStringBuffer1
	ld a, BANK(Moves)
	call FarCopyBytes
	ld a, [wStringBuffer1 + MOVE_TYPE]
	and TYPE_MASK ;phys/spec split
	pop hl

	ld b, a
	jp PrintType

.print_hidden_power
	call GetHiddenPowerBattleType
	pop hl
	ld b, a
	jp PrintType

PrintMoveType:
; Print the type of move b at hl.

	push hl
	ld a, b
	cp HIDDEN_POWER
	jr z, .print_hidden_power
	dec a
	ld bc, MOVE_LENGTH
	ld hl, Moves
	call AddNTimes
	ld de, wStringBuffer1
	ld a, BANK(Moves)
	call FarCopyBytes
	ld a, [wStringBuffer1 + MOVE_TYPE]
	and TYPE_MASK ;phys/spec split
	pop hl

	ld b, a
	jr PrintType

.print_hidden_power
	call GetHiddenPowerType
	pop hl
	ld b, a
; fallthrough
PrintType:
; Print type b at hl.

	ld a, b

	push hl
	add a
	ld hl, TypeNames
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hli]
	ld e, a
	ld d, [hl]
	pop hl

	jp PlaceString

GetTypeName:
; Copy the name of type [wNamedObjectIndex] to wStringBuffer1.

	ld a, [wNamedObjectIndex]
	ld hl, TypeNames
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wStringBuffer1
	ld bc, MOVE_NAME_LENGTH
	jp CopyBytes

INCLUDE "data/types/names.asm"

HiddenPower_StringBuffer1:
	call GetHiddenPowerType
	ld [wNamedObjectIndex], a
;	ld c, a ; for type index
;	push bc
	call GetTypeName
;	pop bc
	ret
