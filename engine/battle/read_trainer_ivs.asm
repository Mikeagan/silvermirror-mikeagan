GetTrainerIVsAndPersonality::
; Copy the 4-byte IVs + Gender/Shiny flags of wOtherTrainerClass into wEnemyMonIVs,
; and zero Personality and Spare bytes.
	push hl
	push de
	push bc

	ld a, [wOtherTrainerClass]
	dec a
	ld l, a
	ld h, 0
	add hl, hl ; * 2
	add hl, hl ; * 4
	ld bc, TrainerClassIVs
	add hl, bc

	ld de, wEnemyMonIVs
	ld bc, 4
	call CopyBytes

	xor a
	ld [de], a ; Personality: HARDY (0) + Ability 1 (0)
	inc de
	ld [de], a ; Spare: 0

	pop bc
	pop de
	pop hl
	ret

INCLUDE "data/trainers/ivs.asm"
