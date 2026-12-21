GetTrainerDVs:
; Return the DVs of wOtherTrainerClass in bc

	push hl
	ld a, [wOtherTrainerClass]
	dec a
	ld c, a
	ld b, 0

	ld hl, TrainerClassDVs
	add hl, bc
	add hl, bc

	ld a, [hli]
	ld b, a
	ld c, [hl]

	pop hl
	ret

INCLUDE "data/trainers/dvs.asm"

GetTrainerIVsAndPersonality::
	call GetTrainerDVs
	; fallthrough

ConvertLegacyDVsToIVs::

; Input: bc = legacy 2-byte DVs (b = Atk/Def, c = Spd/Spc)
; Output: fills 6 bytes at wEnemyMonIVs (4 IV bytes + Personality + Spare)
	; Check legacy shiny DVs before modifying bc:
	; Spd == 10 ($a), Spc == 10 ($a), Def == 10 ($a), and bit 1 of Atk DV is set (bit 5 of b)
	ld d, 0
	ld a, c
	cp $aa
	jr nz, .not_shiny
	ld a, b
	and $0f
	cp $0a
	jr nz, .not_shiny
	bit 5, b
	jr z, .not_shiny
	set 7, d ; Shiny bit 7
.not_shiny
	; Compute Gender bit 6 from Atk DV vs wBaseGender (matches Gen 2 DV gender logic):
	; Genderless -> bit 6 = 0; Female if (Atk DV << 4) < wBaseGender
	ld a, [wBaseGender]
	cp GENDER_UNKNOWN
	jr z, .gender_done
	ld e, a
	ld a, b
	and $f0
	cp e
	jr nc, .gender_done
	set 6, d ; Female bit 6
.gender_done
	push de ; save Gender (bit 6) | Shiny (bit 7) flags on stack


	ld hl, wEnemyMonIVs
	; Convert 4-bit DVs (0..15) -> 5-bit IVs (dv * 2 + (dv & 1))
	; Atk DV = b >> 4, Def DV = b & $f, Spd DV = c >> 4, Spc DV = c & $f
	; HP IV = ((Atk & 1)<<3 | (Def & 1)<<2 | (Spd & 1)<<1 | (Spc & 1)) * 2 + 1
	push bc
	ld a, b
	swap a
	and $f
	ld d, a ; Atk DV
	ld a, b
	and $f
	ld e, a ; Def DV
	; Compute HP DV (0..15)
	xor a
	bit 0, d
	jr z, .no_hp8
	add 8
.no_hp8
	bit 0, e
	jr z, .no_hp4
	add 4
.no_hp4
	bit 4, c
	jr z, .no_hp2
	add 2
.no_hp2
	bit 0, c
	jr z, .no_hp1
	add 1
.no_hp1
	; Scale HP DV -> 5-bit IV (a * 2 + (a & 1))
	ld b, a
	add a
	bit 0, b
	jr z, .hp_even
	inc a
.hp_even
	ld b, a ; b = HP IV (0..31)

	; Scale Atk DV (d) -> 5-bit IV
	ld a, d
	add a
	bit 0, d
	jr z, .atk_even
	inc a
.atk_even
	ld d, a ; d = Atk IV (0..31)

	; Byte 0: HP IV (bits 0..4) | (Atk IV & 7) << 5
	ld a, d
	and $07
	swap a
	add a
	or b
	ld [hli], a

	; Scale Def DV (e) -> 5-bit IV
	ld a, e
	add a
	bit 0, e
	jr z, .def_even
	inc a
.def_even
	ld e, a ; e = Def IV (0..31)

	pop bc ; restore original c = Spd/Spc DV byte
	push bc
	ld a, c
	swap a
	and $f
	ld b, a ; Spd DV
	add a
	bit 0, b
	jr z, .spd_even
	inc a
.spd_even
	ld b, a ; b = Spd IV (0..31)

	; Byte 1: (Atk IV >> 3) | (Def IV << 2) | ((Spd IV & 1) << 7)
	ld a, d
	rrca
	rrca
	rrca
	and $03
	ld d, a
	ld a, e
	add a
	add a
	or d
	bit 0, b
	jr z, .byte1_done
	set 7, a
.byte1_done
	ld [hli], a

	pop bc
	ld a, c
	and $f
	ld d, a ; Spc DV
	add a
	bit 0, d
	jr z, .spc_even
	inc a
.spc_even
	ld d, a ; d = Spc IV (0..31)

	; Byte 2: (Spd IV >> 1) | ((Spc IV & $f) << 4)
	ld a, b
	srl a
	and $0f
	ld b, a
	ld a, d
	swap a
	and $f0
	or b
	ld [hli], a

	; Byte 3: (Spc IV >> 4) | (Spc IV << 1) | Gender (bit 6) | Shiny (bit 7)
	ld a, d
	swap a
	and $01
	ld b, a
	ld a, d
	add a
	and $3e
	or b
	ld b, a

	pop de ; restore Gender (bit 6) | Shiny (bit 7) flags in d
	ld a, b
	or d
	ld [hli], a ; byte 3: SpD[4:0] | Gender(6) | Shiny(7)


	; Byte 4 (Personality): HARDY (0) + Ability 1 (0)
	xor a
	ld [hli], a
	; Byte 5 (Spare): 0
	ld [hl], a
	ret