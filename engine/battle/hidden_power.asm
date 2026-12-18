HiddenPowerDamage:
; Override Hidden Power's type and power based on the user's IVs.
	farcall GetHiddenPowerBattleType ; returns type in a, base power 60 in d

; Overwrite the current move type.
	push af
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVarAddr
	pop af
	or SPECIAL ;phys/spec split
	ld [hl], a

; Get the rest of the damage formula variables
; based on the new type, but keep base power.
	ld a, 60
	push af
	farcall BattleCommand_DamageStats ; damagestats
	pop af
	ld d, a
	ret

