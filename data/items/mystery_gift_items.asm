PickRandomMysteryGiftItem::
	call Random
	ld b, a
	ldh a, [rDIV]
	xor b
	ld b, a
	ldh a, [hRandomSub]
	add b
	ld c, a ; c = random roll 0..255
	ld hl, WeightedMysteryGiftItems
.loop
	ld a, [hli] ; weight
	cp -1
	jr z, .fallback
	ld b, a
	ld a, [hli] ; item id
	ld d, a
	ld a, c
	sub b
	jr c, .picked
	ld c, a
	jr .loop
.picked
	ld a, d
	ld [wScriptVar], a
	ret
.fallback
	ld a, ORAN_BERRY
	ld [wScriptVar], a
	ret

WeightedMysteryGiftItems:
	; Common: Berries (Total = 128 -> 50.0% | ~2.50 per 5-item day)
	db 16, ORAN_BERRY   ; restores 10 HP
	db 14, CHERI_BERRY  ; cures paralysis
	db 14, CHESTO_BERRY ; cures sleep
	db 13, RAWST_BERRY  ; cures burn
	db 13, ASPEAR_BERRY ; cures freeze
	db 13, PECHA_BERRY  ; cures poison
	db 13, PERSIM_BERRY ; cures confusion
	db 11, LUM_BERRY    ; cures any status condition
	db 11, SITRUS_BERRY ; restores 40 HP
	db 10, LEPPA_BERRY  ; restores 10 PP to one move

	; Uncommon: Poké Balls & Apricorn Balls (Total = 64 -> 25.0% | ~1.25 per 5-item day)
	db 15, POKE_BALL    ; 1x catch rate
	db 12, GREAT_BALL   ; 2x catch rate
	db  8, ULTRA_BALL   ; 4x catch rate
	db  4, FAST_BALL    ; 8x on Electric/Fighting + 200 happiness
	db  4, LEVEL_BALL   ; 8x on Flying/Ice + 200 happiness
	db  4, NET_BALL     ; 8x on Water/Bug + 200 happiness
	db  4, HEAVY_BALL   ; 8x on Rock/Ground/Steel + 200 happiness
	db  4, LOVE_BALL    ; 8x on Psychic/Fire/Dragon + 200 happiness
	db  4, FRIEND_BALL  ; 8x on Grass/Normal + 200 happiness
	db  4, DUSK_BALL    ; 8x on Dark/Ghost/Poison + 200 happiness
	db  1, MASTER_BALL  ; catches any wild Pokemon without fail

	; Rare: Vitamins & PP Up (Total = 28 -> 10.9% | ~0.55 per 5-item day)
	db  4, HP_UP        ; raises HP EVs
	db  4, PROTEIN      ; raises Attack EVs
	db  4, IRON         ; raises Defense EVs
	db  4, CARBOS       ; raises Speed EVs
	db  4, CALCIUM      ; raises Spcl.Atk EVs
	db  4, ZINC         ; raises Spcl.Def EVs
	db  4, PP_UP        ; raises max PP of one move

	; Very Rare: Recovery (Total = 26 -> 10.2% | ~0.51 per 5-item day)
	db  8, REVIVE       ; revives fainted Pokemon with half HP
	db  1, MAX_REVIVE   ; revives fainted Pokemon with full HP
	db  8, ETHER        ; restores 10 PP to one move
	db  1, MAX_ETHER    ; restores full PP to one move
	db  7, ELIXER       ; restores 10 PP to all moves
	db  1, MAX_ELIXER   ; restores full PP to all moves

	; Ultra Rare: Valuables, Held & Jackpot Items (Total = 10 -> 3.9% | ~0.20 per 5-item day)
	db  3, RARE_CANDY   ; raises Pokemon level by 1
	db  1, NUGGET       ; sells for high price | hold: chance to catch Pokerus in battle
	db  1, STARDUST     ; makes Pokemon shiny / sells well
	db  1, BOOSTER_CHIP ; grants traded-Pokemon 1.5x EXP boost without disobedience
	db  1, SCOPE_LENS   ; hold: +1 critical-hit stage
	db  1, WIDE_LENS    ; hold: +20% move accuracy
	db  1, LEFTOVERS    ; hold: restores 1/16 max HP each turn
	db  1, LUCKY_EGG    ; hold: +50% battle EXP
	db -1

MysteryGiftItems:
	db ORAN_BERRY
	db CHERI_BERRY
	db CHESTO_BERRY
	db RAWST_BERRY
	db ASPEAR_BERRY
	db PECHA_BERRY
	db GUARD_SPEC
	db X_DEFEND
	db X_ATTACK
	db PERSIM_BERRY
	db DIRE_HIT
	db X_SPECIAL
	db X_ACCURACY
;	db EON_MAIL
;	db MORPH_MAIL
;	db MUSIC_MAIL
	db LUM_BERRY
	db SITRUS_BERRY
	db REVIVE
	db GREAT_BALL
	db SUPER_REPEL
	db MAX_REPEL
	db ELIXER
	db ETHER
	db WATER_STONE
	db FIRE_STONE
	db LEAF_STONE
	db THUNDERSTONE
	db MAX_ETHER
	db MAX_ELIXER
	db MAX_REVIVE
	db SCOPE_LENS
	db HP_UP
	db PP_UP
	db RARE_CANDY
;	db BLUESKY_MAIL
;	db MIRAGE_MAIL
.End
