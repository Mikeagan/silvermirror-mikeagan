SaveMenu:
	call LoadStandardMenuHeader
	farcall DisplaySaveInfoOnSave
	hlcoord 0, 12    ;
	lb bc, 4, 18     ;
	call Textbox
	call UpdateSprites
	farcall SaveMenu_CopyTilemapAtOnce
	call AskSaveTheGame_yesorno
	jr nz, .refused
	call AskOverwriteSaveFile
	jr c, .refused
	call PauseGameLogic
	call SavedTheGame
	call ResumeGameLogic
	call ExitMenu
	and a
	ret

.refused
	call ExitMenu
	call GSReloadPalettes
	farcall SaveMenu_CopyTilemapAtOnce
	scf
	ret

SaveAfterLinkTrade:
	call PauseGameLogic
	farcall StageRTCTimeForSave
	farcall BackupMysteryGift
	call SavePokemonData
	call SaveChecksum
	call SaveBackupPokemonData
	call SaveBackupChecksum
	farcall BackupPartyMonMail
	farcall SaveRTC
	call ResumeGameLogic
	ret

Link_SaveGame:
	call AskOverwriteSaveFile
	ret c
ForceGameSave:
	call PauseGameLogic
	call SavedTheGame
	call ResumeGameLogic
	and a
	ret

PauseGameLogic:
	ld a, TRUE
	ld [wGameLogicPaused], a
	ret

ResumeGameLogic:
	xor a ; FALSE
	ld [wGameLogicPaused], a
	ret

AddHallOfFameEntry:
	ld a, BANK(sHallOfFame)
	call OpenSRAM
	ld hl, sHallOfFame + HOF_LENGTH * (NUM_HOF_TEAMS - 1) - 1
	ld de, sHallOfFame + HOF_LENGTH * NUM_HOF_TEAMS - 1
	ld bc, HOF_LENGTH * (NUM_HOF_TEAMS - 1)
.loop
	ld a, [hld]
	ld [de], a
	dec de
	dec bc
	ld a, c
	or b
	jr nz, .loop
	ld hl, wHallOfFamePokemonList
	ld de, sHallOfFame
	ld bc, wHallOfFamePokemonListEnd - wHallOfFamePokemonList + 1
	call CopyBytes
	call CloseSRAM
	ret

AskOverwriteSaveFile:
	ld a, [wSaveFileExists]
	and a
	jr z, .erase
	call CompareLoadedAndSavedPlayerID
	ret z ; pretend the player answered "Yes", but without asking
	ld hl, AnotherSaveFileText
	call SaveTheGame_yesorno
	jr nz, .refused

.erase
	call ErasePreviousSave
	and a
	ret

.refused
	scf
	ret

AskSaveTheGame_yesorno:
	hlcoord 1, 13
	ld de, SaveVersionLine1
	call PlaceString
	hlcoord 1, 14
	ld de, SaveVersionLine2
	call PlaceString
	hlcoord 1, 15
	ld de, SavePromptLine1
	call PlaceString
	hlcoord 1, 16
	ld de, SavePromptLine2
	call PlaceString
	call LoadMenuTextbox
	lb bc, 0, 8          ; Changed from 0, 7 (shifts Yes/No box down 1 row)
	call PlaceYesNoBox
	ld a, [wMenuCursorY]
	dec a
	call CloseWindow
	push af
	call GSReloadPalettes
	pop af
	and a
	ret

SaveVersionLine1:
	db "S.MIRROR:{SM_GAME_VERSION}@"    ; Replace {BASE_VERSION} with your exact version.asm symbol
SaveVersionLine2:
	db "MIKEAGAN:{GAME_VERSION}@"   ; Replace {d:MOD_VERSION} with your exact version.asm symbol
SavePromptLine1:
	db "Would you like to@"
SavePromptLine2:
	db "save the game?@"

SaveTheGame_yesorno:
	ld b, BANK(WouldYouLikeToSaveTheGameText)
	call MapTextbox
	call LoadMenuTextbox
	lb bc, 0, 7
	call PlaceYesNoBox
	ld a, [wMenuCursorY]
	dec a
	call CloseWindow
	push af
	call GSReloadPalettes
	pop af
	and a
	ret

CompareLoadedAndSavedPlayerID:
	ld a, BANK(sPlayerData)
	call OpenSRAM
	ld hl, sPlayerData + (wPlayerID - wPlayerData)
	ld a, [hli]
	ld c, [hl]
	ld b, a
	call CloseSRAM
	ld a, [wPlayerID]
	cp b
	ret nz
	ld a, [wPlayerID + 1]
	cp c
	ret

SavedTheGame:
	ld hl, wOptions
	set NO_TEXT_SCROLL, [hl]
	push hl
	ld hl, .saving_text
	call PrintText
	pop hl
	res NO_TEXT_SCROLL, [hl]
	call SaveGameData
	; copy the original text speed setting to the stack
	ld a, [wOptions]
	push af
	; set text speed to fast
	ld a, TEXT_DELAY_FAST
	ld [wOptions], a
	; <PLAYER> saved the game!
	ld hl, SavedTheGameText
	call PrintText
	; restore the original text speed setting
	pop af
	ld [wOptions], a
	ld de, SFX_SAVE
	call WaitPlaySFX
	jp WaitSFX

.saving_text
	text "SAVING…"
	done

SaveGameData:
	ld a, TRUE
	ld [wSaveFileExists], a
	farcall StageRTCTimeForSave
	call ValidateSave
	call SaveOptions
	call SavePlayerData
	call SavePokemonData
	ld a, BANK(sBattleTowerChallengeState)
	call OpenSRAM
	ld a, [sBattleTowerChallengeState]
	cp BATTLETOWER_RECEIVED_REWARD
	jr nz, .ok
	xor a
	ld [sBattleTowerChallengeState], a
.ok
	call CloseSRAM

	; At this point, there is no longer any harm in setting this. We can't set
	; it earlier, because it might confuse the load routine into using bad
	; box/mail data, and we can't set it later because we need to set it
	; before our main save copy is valid.
	ld a, 1
	call SetSavePhase

	call SaveChecksum
	call WriteBackupSave
	farcall SaveRTC
	jp CloseSRAM ; just in case

WriteBackupSave:
; Runs after saving the main copy. Writes the "pseudo-WRAM" copies of storage
; and mail, then creates the backup save. This process is automatically run
; on game load if we have a valid main save but not a backup save.
	; Save storage, mail, mobile event and mystery gift to backup
	farcall BackupPartyMonMail
	farcall BackupGSBallFlag
	farcall BackupMysteryGift
	call SaveStorageSystem

	; Save the backup copy of game data.
	call ValidateBackupSave
	call SaveBackupOptions
	call SaveBackupPlayerData
	call SaveBackupPokemonData
	call SaveBackupChecksum

	; Finished saving.
	xor a
	call SetSavePhase
	jp CloseSRAM

LoadStorageSystem:
; Copy backup storage system to active.
	ld hl, sBackupNewBox1
	ld de, sNewBox1
	call CopyStorageSystem

	; Initialize allocation information.
	newfarjp FlushStorageSystem

SaveStorageSystem:
; Copy active storage system to backup.
	ld hl, sNewBox1
	ld de, sBackupNewBox1
	; fallthrough
CopyStorageSystem:
	ld a, BANK(sNewBox1)
	call OpenSRAM
	ld bc, sNewBoxEnd - sNewBox1
	call CopyBytes
	jp CloseSRAM

UpdateStackTop:
; sStackTop appears to be unused.
; It could have been used to debug stack overflow during saving.
	call FindStackTop
	ld a, BANK(sStackTop)
	call OpenSRAM
	ld a, [sStackTop + 0]
	ld e, a
	ld a, [sStackTop + 1]
	ld d, a
	or e
	jr z, .update
	ld a, e
	sub l
	ld a, d
	sbc h
	jr c, .done

.update
	ld a, l
	ld [sStackTop + 0], a
	ld a, h
	ld [sStackTop + 1], a

.done
	call CloseSRAM
	ret

FindStackTop:
; Find the furthest point that sp has traversed to.
; This is distinct from the current value of sp.
	ld hl, wStackBottom
.loop
	ld a, [hl]
	or a
	ret nz
	inc hl
	jr .loop

ErasePreviousSave:
	call EraseHallOfFame
	call EraseLinkBattleStats
	call EraseMysteryGift
	call SaveData
	call EraseBattleTowerStatus
	ld a, BANK(sStackTop)
	call OpenSRAM
	xor a
	ld [sStackTop + 0], a
	ld [sStackTop + 1], a
	call CloseSRAM
	ld a, $1
	ld [wSavedAtLeastOnce], a
	ret

EraseLinkBattleStats:
	ld a, BANK(sLinkBattleStats)
	call OpenSRAM
	ld hl, sLinkBattleStats
	ld bc, sLinkBattleStatsEnd - sLinkBattleStats
	xor a
	call ByteFill
	jp CloseSRAM

EraseMysteryGift:
	ld a, BANK(sBackupMysteryGiftItem)
	call OpenSRAM
	ld hl, sBackupMysteryGiftItem
	ld bc, sBackupMysteryGiftItemEnd - sBackupMysteryGiftItem
	xor a
	call ByteFill
	jp CloseSRAM

EraseHallOfFame:
	ld a, BANK(sHallOfFame)
	call OpenSRAM
	ld hl, sHallOfFame
	ld bc, sHallOfFameEnd - sHallOfFame
	xor a
	call ByteFill
	jp CloseSRAM

InitDefaultEZChatMsgs: ; unreferenced
	ld a, BANK(sEZChatMessages) ; MBC30 bank used by JP Crystal; inaccessible by MBC3
	call OpenSRAM
	ld hl, .Data
	ld de, sEZChatMessages
	ld bc, EASY_CHAT_MESSAGE_LENGTH * 4
	call CopyBytes
	jp CloseSRAM

.Data:
; introduction
	db $0d, EZCHAT_GREETINGS,    $00, EZCHAT_EXCLAMATIONS, $00, EZCHAT_POKEMON
	db $22, EZCHAT_GREETINGS,    $01, EZCHAT_EXCLAMATIONS, $00, EZCHAT_POKEMON
; begin battle
	db $03, EZCHAT_BATTLE,       $05, EZCHAT_CONDITIONS,   $03, EZCHAT_EXCLAMATIONS
	db $0e, EZCHAT_CONVERSATION, $03, EZCHAT_GREETINGS,    $00, EZCHAT_POKEMON
; win battle
	db $39, EZCHAT_FEELINGS,     $07, EZCHAT_BATTLE,       $00, EZCHAT_EXCLAMATIONS
	db $04, EZCHAT_FEELINGS,     $01, EZCHAT_EXCLAMATIONS, $00, EZCHAT_POKEMON
; lose battle
	db $0f, EZCHAT_EXCLAMATIONS, $14, EZCHAT_FEELINGS,     $05, EZCHAT_EXCLAMATIONS
	db $11, EZCHAT_TIME,         $0c, EZCHAT_CONVERSATION, $06, EZCHAT_BATTLE

EraseBattleTowerStatus:
	ld a, BANK(sBattleTowerChallengeState)
	call OpenSRAM
	xor a
	ld [sBattleTowerChallengeState], a
	jp CloseSRAM

SaveData:
	call _SaveData
	ret

Function14d6c: ; unreferenced
	ld a, BANK(s4_a60b) ; MBC30 bank used by JP Crystal; inaccessible by MBC3
	call OpenSRAM
	ld a, [s4_a60b] ; address of MBC30 bank
	ld b, $0
	and a
	jr z, .ok
	ld b, $2

.ok
	ld a, b
	ld [s4_a60b], a ; address of MBC30 bank
	call CloseSRAM
	ret

Function14d83: ; unreferenced
	ld a, BANK(s4_a60c) ; aka BANK(s4_a60d) ; MBC30 bank used by JP Crystal; inaccessible by MBC3
	call OpenSRAM
	xor a
	ld [s4_a60c], a ; address of MBC30 bank
	ld [s4_a60d], a ; address of MBC30 bank
	call CloseSRAM
	ret

DisableMobileStadium: ; unreferenced
	ld a, BANK(sMobileStadiumFlag)
	call OpenSRAM
	xor a
	ld [sMobileStadiumFlag], a
	call CloseSRAM
	ret

HallOfFame_InitSaveIfNeeded:
	ld a, [wSavedAtLeastOnce]
	and a
	ret nz
	call ErasePreviousSave
	ret

ValidateSave:
	ld a, BANK(sCheckValue1) ; aka BANK(sCheckValue2)
	call OpenSRAM
	ld a, SAVE_CHECK_VALUE_1
	ld [sCheckValue1], a
	ld a, SAVE_CHECK_VALUE_2
	ld [sCheckValue2], a
	jp CloseSRAM

SaveOptions:
	ld a, SAVE_FORMAT_MODERN_STATS ; SAVE_FORMAT_V36_LEGACY
	ld [wSaveFormatVersion], a
	ld a, BANK(sOptions)
	call OpenSRAM
	ld hl, wOptions
	ld de, sOptions
	ld bc, wOptionsEnd - wOptions
	call CopyBytes
	ld a, [wOptions]
	and ~(1 << NO_TEXT_SCROLL)
	ld [sOptions], a
	jp CloseSRAM

SavePlayerData:
	ld a, BANK(sPlayerData)
	call OpenSRAM
	ld hl, wPlayerData
	ld de, sPlayerData
	ld bc, wPlayerDataEnd - wPlayerData
	call CopyBytes
	ld hl, wCurMapData
	ld de, sCurMapData
	ld bc, wCurMapDataEnd - wCurMapData
	call CopyBytes
	jp CloseSRAM

SavePokemonData:
	ld a, BANK(sPokemonData)
	call OpenSRAM
	ld hl, wPokemonData
	ld de, sPokemonData
	ld bc, wPokemonDataEnd - wPokemonData
	call CopyBytes
	call CloseSRAM
;	ret

CopyPlayerPartyToMysteryGiftTrainer::
	ld a, BANK(sMysteryGiftData)
	call OpenSRAM

	ld a, TRUE
	ld [sMysteryGiftTrainerHouseFlag], a

	ld hl, wPlayerName
	ld de, sMysteryGiftPartnerName
	ld bc, NAME_LENGTH
	call CopyBytes

	ld hl, wPartySpecies
	ld de, sMysteryGiftTrainer
	ld bc, wPartyMons
.loop
	ld a, [hli]
	cp -1
	jr z, .party_end
	cp EGG
	jr z, .next
	push hl
	; copy level
	ld hl, MON_LEVEL
	add hl, bc
	ld a, [hl]
	ld [de], a
	inc de
	; copy species
	ld hl, MON_SPECIES
	add hl, bc
	ld a, [hl]
	ld [de], a
	inc de
	; copy moves
	ld hl, MON_MOVES
	add hl, bc
	push bc
	ld bc, NUM_MOVES
	call CopyBytes
	pop bc
	pop hl
.next
	push hl
	ld hl, PARTYMON_STRUCT_LENGTH
	add hl, bc
	ld b, h
	ld c, l
	pop hl
	jr .loop
.party_end
	ld a, -1
	ld [de], a

	jp CloseSRAM


SaveChecksum:
	ld hl, sGameData
	ld bc, sGameDataEnd - sGameData
	ld a, BANK(sGameData)
	call OpenSRAM
	call Checksum
	ld a, e
	ld [sChecksum + 0], a
	ld a, d
	ld [sChecksum + 1], a
	call CloseSRAM
	ret

ValidateBackupSave:
	ld a, BANK(sBackupCheckValue1) ; aka BANK(sBackupCheckValue2)
	call OpenSRAM
	ld a, SAVE_CHECK_VALUE_1
	ld [sBackupCheckValue1], a
	ld a, SAVE_CHECK_VALUE_2
	ld [sBackupCheckValue2], a
	call CloseSRAM
	ret

SaveBackupOptions:
	ld a, BANK(sBackupOptions)
	call OpenSRAM
	ld hl, wOptions
	ld de, sBackupOptions
	ld bc, wOptionsEnd - wOptions
	call CopyBytes
	call CloseSRAM
	ret

SaveBackupPlayerData:
	ld a, BANK(sBackupPlayerData)
	call OpenSRAM
	ld hl, wPlayerData
	ld de, sBackupPlayerData
	ld bc, wPlayerDataEnd - wPlayerData
	call CopyBytes
	ld hl, wCurMapData
	ld de, sBackupCurMapData
	ld bc, wCurMapDataEnd - wCurMapData
	call CopyBytes
	call CloseSRAM
	ret

SaveBackupPokemonData:
	ld a, BANK(sBackupPokemonData)
	call OpenSRAM
	ld hl, wPokemonData
	ld de, sBackupPokemonData
	ld bc, wPokemonDataEnd - wPokemonData
	call CopyBytes
	call CloseSRAM
	ret

SaveBackupChecksum:
	ld hl, sBackupGameData
	ld bc, sBackupGameDataEnd - sBackupGameData
	ld a, BANK(sBackupGameData)
	call OpenSRAM
	call Checksum
	ld a, e
	ld [sBackupChecksum + 0], a
	ld a, d
	ld [sBackupChecksum + 1], a
	call CloseSRAM
	ret

WasMidSaveAborted:
; Returns z if the system was reset mid-saving.
	ld a, BANK(sWritingBackup)
	call OpenSRAM
	ld a, [sWritingBackup]
	dec a
	jp CloseSRAM

SetSavePhase:
; set current save phase: 1 (saving), 0 (not saving).
	push af
	ld a, BANK(sWritingBackup)
	call OpenSRAM
	pop af
	ld [sWritingBackup], a
	jp CloseSRAM

TryLoadSaveFile:
	call VerifyChecksum
	jr nz, .backup
	call LoadPlayerData
	call LoadPokemonData
	; If a mid-save was aborted but main save data is good, finish it.
	call WasMidSaveAborted
	call z, WriteBackupSave
	farcall RestorePartyMonMail
	farcall RestoreGSBallFlag
	farcall RestoreMysteryGift
	call LoadStorageSystem
	ld a, [wSaveFormatVersion]
	cp SAVE_FORMAT_MODERN_STATS
	jr z, .already_migrated
	call MigrateLegacySaveIfNeeded
	call SaveGameData
	and a
	ret

.already_migrated
	; Just in case
	call WriteBackupSave
	and a
	ret

.backup
	call VerifyBackupChecksum
	jr nz, .corrupt
	call LoadBackupPlayerData
	call LoadBackupPokemonData
	farcall RestorePartyMonMail
	farcall RestoreGSBallFlag
	farcall RestoreMysteryGift
	call LoadStorageSystem
	call MigrateLegacySaveIfNeeded
	call SaveGameData
	and a
	ret

.corrupt
	ld a, [wOptions]
	push af
	set NO_TEXT_SCROLL, a
	ld [wOptions], a
	ld hl, SaveFileCorruptedText
	call PrintText
	pop af
	ld [wOptions], a
	scf
	ret

TryLoadSaveData:
	xor a ; FALSE
	ld [wSaveFileExists], a
	call CheckPrimarySaveFile
	ld a, [wSaveFileExists]
	and a
	jr z, .backup

	ld a, BANK(sPlayerData)
	call OpenSRAM
	ld hl, sPlayerData + wStartDay - wPlayerData
	ld de, wStartDay
	ld bc, 8
	call CopyBytes
	ld hl, sPlayerData + wStatusFlags - wPlayerData
	ld de, wStatusFlags
	ld a, [hl]
	ld [de], a
	call CloseSRAM
	ret

.backup
	call CheckBackupSaveFile
	ld a, [wSaveFileExists]
	and a
	jr z, .corrupt

	ld a, BANK(sBackupPlayerData)
	call OpenSRAM
	ld hl, sBackupPlayerData + wStartDay - wPlayerData
	ld de, wStartDay
	ld bc, 8
	call CopyBytes
	ld hl, sBackupPlayerData + wStatusFlags - wPlayerData
	ld de, wStatusFlags
	ld a, [hl]
	ld [de], a
	call CloseSRAM
	ret

.corrupt
	ld hl, DefaultOptions
	ld de, wOptions
	ld bc, wOptionsEnd - wOptions
	call CopyBytes
	call ClearClock
	ret

INCLUDE "data/default_options.asm"

CheckPrimarySaveFile:
	ld a, BANK(sCheckValue1) ; aka BANK(sCheckValue2)
	call OpenSRAM
	ld a, [sCheckValue1]
	cp SAVE_CHECK_VALUE_1
	jr nz, .nope
	ld a, [sCheckValue2]
	cp SAVE_CHECK_VALUE_2
	jr nz, .nope
	ld hl, sOptions
	ld de, wOptions
	ld bc, wOptionsEnd - wOptions
	call CopyBytes
	call CloseSRAM
	ld a, TRUE
	ld [wSaveFileExists], a

.nope
	jp CloseSRAM
;	call CloseSRAM
;	ret

CheckBackupSaveFile:
	ld a, BANK(sBackupCheckValue1) ; aka BANK(sBackupCheckValue2)
	call OpenSRAM
	ld a, [sBackupCheckValue1]
	cp SAVE_CHECK_VALUE_1
	jr nz, .nope
	ld a, [sBackupCheckValue2]
	cp SAVE_CHECK_VALUE_2
	jr nz, .nope
	ld hl, sBackupOptions
	ld de, wOptions
	ld bc, wOptionsEnd - wOptions
	call CopyBytes
	ld a, $2
	ld [wSaveFileExists], a

.nope
	call CloseSRAM
	ret

LoadPlayerData:
	ld a, BANK(sPlayerData)
	call OpenSRAM
	ld hl, sPlayerData
	ld de, wPlayerData
	ld bc, wPlayerDataEnd - wPlayerData
	call CopyBytes
	ld hl, sCurMapData
	ld de, wCurMapData
	ld bc, wCurMapDataEnd - wCurMapData
	call CopyBytes
	call CloseSRAM
	ld a, BANK(sBattleTowerChallengeState)
	call OpenSRAM
	ld a, [sBattleTowerChallengeState]
	cp BATTLETOWER_RECEIVED_REWARD
	jr nz, .not_4
	ld a, BATTLETOWER_WON_CHALLENGE
	ld [sBattleTowerChallengeState], a
.not_4
	call CloseSRAM
	ret

LoadPokemonData:
	ld a, BANK(sPokemonData)
	call OpenSRAM
	ld hl, sPokemonData
	ld de, wPokemonData
	ld bc, wPokemonDataEnd - wPokemonData
	call CopyBytes
	call CloseSRAM
	ret

VerifyChecksum:
	ld hl, sGameData
	ld bc, sGameDataEnd - sGameData
	ld a, BANK(sGameData)
	call OpenSRAM
	call Checksum
	ld a, [sChecksum + 0]
	cp e
	jr nz, .fail
	ld a, [sChecksum + 1]
	cp d
.fail
	push af
	call CloseSRAM
	pop af
	ret

LoadBackupPlayerData:
	ld a, BANK(sBackupPlayerData)
	call OpenSRAM
	ld hl, sBackupPlayerData
	ld de, wPlayerData
	ld bc, wPlayerDataEnd - wPlayerData
	call CopyBytes
	ld hl, sBackupCurMapData
	ld de, wCurMapData
	ld bc, wCurMapDataEnd - wCurMapData
	call CopyBytes
	call CloseSRAM
	ret

LoadBackupPokemonData:
	ld a, BANK(sBackupPokemonData)
	call OpenSRAM
	ld hl, sBackupPokemonData
	ld de, wPokemonData
	ld bc, wPokemonDataEnd - wPokemonData
	call CopyBytes
	call CloseSRAM
	ret

VerifyBackupChecksum:
	ld hl, sBackupGameData
	ld bc, sBackupGameDataEnd - sBackupGameData
	ld a, BANK(sBackupGameData)
	call OpenSRAM
	call Checksum
	ld a, [sBackupChecksum + 0]
	cp e
	jr nz, .fail
	ld a, [sBackupChecksum + 1]
	cp d
.fail
	push af
	call CloseSRAM
	pop af
	ret

_SaveData:
	; This is called within two scenarios:
	;   a) ErasePreviousSave (the process of erasing the save from a previous game file)
	;   b) unused mobile functionality
	; It is not part of a regular save.

	ld a, BANK(sCrystalData)
	call OpenSRAM
	ld hl, wCrystalData
	ld de, sCrystalData
	ld bc, wCrystalDataEnd - wCrystalData
	call CopyBytes

	; This block originally had some mobile functionality, but since we're still in
	; BANK(sCrystalData), it instead overwrites the sixteen wEventFlags starting at 1:s4_a60e with
	; garbage from wd479. This isn't an issue, since ErasePreviousSave is followed by a regular
	; save that unwrites the garbage.

	ld hl, wd479
	ld a, [hli]
	ld [s4_a60e + 0], a
	ld a, [hli]
	ld [s4_a60e + 1], a

	jp CloseSRAM

_LoadData:
	ld a, BANK(sCrystalData)
	call OpenSRAM
	ld hl, sCrystalData
	ld de, wCrystalData
	ld bc, wCrystalDataEnd - wCrystalData
	call CopyBytes

	; This block originally had some mobile functionality to mirror _SaveData above, but instead it
	; (harmlessly) writes the aforementioned wEventFlags to the unused wd479.

	ld hl, wd479
	ld a, [s4_a60e + 0]
	ld [hli], a
	ld a, [s4_a60e + 1]
	ld [hli], a

	jp CloseSRAM

Checksum:
	ld de, 0
.loop
	ld a, [hli]
	add e
	ld e, a
	ld a, 0
	adc d
	ld d, a
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

WouldYouLikeToSaveTheGameText:
	text_far _WouldYouLikeToSaveTheGameText
	text_end

SavedTheGameText:
	text_far _SavedTheGameText
	text_end

AnotherSaveFileText:
	text_far _AnotherSaveFileText
	text_end

SaveFileCorruptedText:
	text_far _SaveFileCorruptedText
	text_end


MigrateLegacySaveIfNeeded:
	ld a, [wSaveFormatVersion]
	cp SAVE_FORMAT_MODERN_STATS
	ret z

	; 1. Migrate Party Mons (wPartyMon1..wPartyMon6)
	ld a, [wPartyCount]
	and a
	jp z, .party_done
	cp PARTY_LENGTH + 1
	jr c, .valid_party_count
	ld a, PARTY_LENGTH
.valid_party_count
	ld b, a
	ld c, 0
	ld hl, wPartyMon1
.party_loop
	push bc
	push hl
	; Convert 12-byte StatExp+DVs -> EVs+IVs+Personality+Spare
	ld a, [hl] ; species
	ld d, a
	ld bc, MON_EVS
	add hl, bc
	call ConvertLegacyMon12Bytes

	; If this party slot is an unhatched EGG with all-zero IVs, roll valid genes
	pop hl
	pop bc
	push bc
	push hl
	push hl
	ld hl, wPartySpecies
	ld b, 0
	add hl, bc
	ld a, [hl]
	pop hl
	cp EGG
	jr nz, .not_party_egg
	ld a, [hl] ; hatched species
	ld bc, MON_IVS
	add hl, bc
	call RepairZeroEggIVs
.not_party_egg

	; Recalculate MaxHP and all 6 stats for this party mon
	pop hl
	pop bc
	push bc
	push hl
	ld a, [hl]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	call GetBaseData

	pop hl
	push hl
	ld bc, MON_LEVEL
	add hl, bc
	ld a, [hl]
	ld [wCurPartyLevel], a

	pop hl
	push hl
	ld bc, MON_MAXHP
	add hl, bc
	ld d, h
	ld e, l ; de = MON_MAXHP

	pop hl
	push hl
	ld bc, MON_EVS - 1
	add hl, bc ; hl = MON_EVS - 1
	ld b, TRUE
	predef CalcMonStats

	; Clamp current HP to new MaxHP
	pop hl
	push hl
	ld bc, MON_HP
	add hl, bc
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a ; de = current HP
	ld a, [hli]
	ld b, a
	ld c, [hl] ; bc = MaxHP
	ld a, d
	cp b
	jr c, .hp_ok
	jr nz, .clamp_hp
	ld a, e
	cp c
	jr c, .hp_ok
	jr z, .hp_ok
.clamp_hp
	dec hl
	dec hl
	ld [hl], c
	dec hl
	ld [hl], b
.hp_ok

	pop hl
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	inc c
	dec b
	jr nz, .party_loop

.party_done
	; 2. Migrate Daycare Mons & Bug Contest Mon
	ld hl, wBreedMon1
	ld a, [hl]
	and a
	jr z, .check_breed2
	ld d, a
	ld bc, MON_EVS
	add hl, bc
	call ConvertLegacyMon12Bytes
.check_breed2
	ld hl, wBreedMon2
	ld a, [hl]
	and a
	jr z, .check_contest
	ld d, a
	ld bc, MON_EVS
	add hl, bc
	call ConvertLegacyMon12Bytes
.check_eggmon
	ld a, [wDayCareMan]
	bit DAYCAREMAN_HAS_EGG_F, a
	jr z, .check_contest
	ld hl, wEggMon
	ld a, [hl]
	and a
	jr z, .check_contest
	ld d, a
	ld bc, MON_EVS
	add hl, bc
	call ConvertLegacyMon12Bytes
	ld a, [wEggMonSpecies]
	ld hl, wEggMonIVs
	call RepairZeroEggIVs

.check_contest
	ld hl, wContestMon
	ld a, [hl]
	and a
	jr z, .migrate_boxes
	ld d, a
	ld bc, MON_EVS
	add hl, bc
	call ConvertLegacyMon12Bytes

.migrate_boxes
	; 3. Migrate PC Storage Boxes in SRAM (sNewBoxMons1 & sNewBoxMons2)
	ld a, BANK(sNewBoxMons1)
	call OpenSRAM
	ld hl, sNewBoxMons1
	ld b, MONDB_ENTRIES
	call .MigrateBoxBankLoop
	call CloseSRAM

	ld a, BANK(sNewBoxMons2)
	call OpenSRAM
	ld hl, sNewBoxMons2
	ld b, MONDB_ENTRIES
	call .MigrateBoxBankLoop
	call CloseSRAM

	; Mark save format as modern v2 (SaveGameData runs immediately after)
	ld a, SAVE_FORMAT_MODERN_STATS
	ld [wSaveFormatVersion], a
	ret

.MigrateBoxBankLoop:
.box_entry_loop
	push bc
	push hl
	ld a, [hl] ; SAVEMON_SPECIES
	and a
	jr z, .next_box_entry
	cp NUM_POKEMON + 1
	jr nc, .next_box_entry

	; Copy savemon_struct from SRAM to wEncodedBufferMon
	ld de, wEncodedBufferMon
	ld bc, SAVEMON_STRUCT_LENGTH
	call CopyBytes

	; Convert 12-byte StatExp+DVs -> EVs+IVs+Personality+Spare in WRAM
	ld a, [wEncodedBufferMon + SAVEMON_SPECIES]
	ld d, a
	ld hl, wEncodedBufferMon + SAVEMON_EVS
	call ConvertLegacyMon12Bytes
	ld a, [wEncodedBufferMon + SAVEMON_ALTSPECIES]
	cp EGG
	jr z, .repair_box_egg
	ld a, [wEncodedBufferMon + SAVEMON_SPECIES]
	cp EGG
	jr nz, .skip_box_egg_repair
.repair_box_egg
	ld a, [wEncodedBufferMon + SAVEMON_SPECIES]
	ld hl, wEncodedBufferMon + SAVEMON_IVS
	call RepairZeroEggIVs
.skip_box_egg_repair

	; Recompute and write New Box System 16-bit checksum into wEncodedBufferMon
	newfarcall ChecksumBufferMon

	; Copy updated savemon_struct back to SRAM
	pop hl
	push hl
	ld d, h
	ld e, l
	ld hl, wEncodedBufferMon
	ld bc, SAVEMON_STRUCT_LENGTH
	call CopyBytes

.next_box_entry
	pop hl
	ld bc, SAVEMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	dec b
	jr nz, .box_entry_loop
	ret


RepairZeroEggIVs::
; If all 4 IV bytes at [hl] are 0, generate fresh random genes (IVs, Gender, Shiny, Nature, Ability)
; Input: hl = pointer to 4-byte MON_IVS, a = hatched species ID
	push hl
	push de
	push bc
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	ld a, [hli]
	or [hl]
	inc hl
	or [hl]
	inc hl
	or [hl]
	jr nz, .done
	call GetBaseData
	pop bc
	pop de
	pop hl
	push hl
	push de
	push bc
	ld d, h
	ld e, l
	farcall GenerateRandomMonGenes
.done
	pop bc
	pop de
	pop hl
	ret

ConvertLegacyMon12Bytes:
; Input:
;   hl = pointer to 12-byte legacy StatExp (10B) + DVs (2B) block
;   d  = species ID (for gender ratio lookup)
; Output:
;   Writes 12-byte modern EVs (6B) + IVs (4B) + Personality (1B) + Spare (1B) at hl
	push hl
	push de

	; Copy legacy 12 bytes into wStringBuffer1[0..11]
	ld de, wStringBuffer1
	ld bc, 12
	call CopyBytes

	; --- Build 6-byte EVs in wStringBuffer1[0..5] via ceil(sqrt(StatExp)) clamped to 255 ---
	; Legacy big-endian 16-bit StatExp in wStringBuffer1:
	;   [0..1] HPExp, [2..3] AtkExp, [4..5] DefExp, [6..7] SpdExp, [8..9] SpcExp
	ld hl, wStringBuffer1 + 0
	call .StatExpToEV
	ld d, a ; save HP EV temporarily
	ld hl, wStringBuffer1 + 2
	call .StatExpToEV
	ld e, a ; save Atk EV temporarily
	ld a, d
	ld [wStringBuffer1 + 0], a ; HPEV
	ld a, e
	ld [wStringBuffer1 + 1], a ; AtkEV

	ld hl, wStringBuffer1 + 4
	call .StatExpToEV
	ld [wStringBuffer1 + 2], a ; DefEV

	ld hl, wStringBuffer1 + 6
	call .StatExpToEV
	ld [wStringBuffer1 + 3], a ; SpdEV

	ld hl, wStringBuffer1 + 8
	call .StatExpToEV
	ld [wStringBuffer1 + 4], a ; SatEV
	ld [wStringBuffer1 + 5], a ; SdfEV


	; --- Decode legacy DVs: b = dv0 (Atk|Def), c = dv1 (Spd|Spc) ---
	ld a, [wStringBuffer1 + 10]
	ld b, a
	ld a, [wStringBuffer1 + 11]
	ld c, a

	; Derive HP DV (0..15) in d
	xor a
	bit 4, b ; Atk odd -> +8
	jr z, .hp_no8
	or 8
.hp_no8
	bit 0, b ; Def odd -> +4
	jr z, .hp_no4
	or 4
.hp_no4
	bit 4, c ; Spd odd -> +2
	jr z, .hp_no2
	or 2
.hp_no2
	bit 0, c ; Spc odd -> +1
	jr z, .hp_no1
	or 1
.hp_no1
	; Double HP DV (0..15) -> (0..30)
	add a
	ld d, a ; d = HP IV (0..30)

	; Double Atk DV (upper nibble of b) -> (0..30) in e
	ld a, b
	swap a
	and $0f
	add a
	ld e, a ; e = Atk IV (0..30)

	; Pack IV byte 0 = HP (bits 0..4) | (Atk & 7) << 5
	and $07
	swap a
	add a
	or d
	ld [wStringBuffer1 + 6], a

	; Double Def DV (lower nibble of b) -> (0..30) in d
	ld a, b
	and $0f
	add a
	ld d, a ; d = Def IV (0..30)

	; Pack IV byte 1 = (Atk >> 3) | (Def << 2) (Spd IV bit 0 is always 0 when doubled)
	srl e
	srl e
	srl e
	sla d
	sla d
	ld a, d
	or e
	ld [wStringBuffer1 + 7], a

	; Double Spd DV (upper nibble of c) -> (0..30) in d
	ld a, c
	swap a
	and $0f
	add a
	ld d, a ; d = Spd IV (0..30)

	; Compute Sp.Atk IV = Spc DV + Atk DV (0..30) in e
	ld a, b
	swap a
	and $0f ; Atk DV (0..15)
	ld e, a
	ld a, c
	and $0f ; Spc DV (0..15)
	add e
	ld e, a ; e = Sp.Atk IV (0..30)

	; Pack IV byte 2 = (Spd >> 1) | (Sp.Atk & $0f) << 4
	srl d
	ld a, e
	and $0f
	swap a
	or d
	ld [wStringBuffer1 + 8], a

	; Compute Sp.Def IV = Spc DV + Def DV (0..30) in d
	ld a, b
	and $0f ; Def DV (0..15)
	ld d, a
	ld a, c
	and $0f ; Spc DV (0..15)
	add d
	ld d, a ; d = Sp.Def IV (0..30)

	; Pack IV byte 3 = (Sp.Atk >> 4) | (Sp.Def << 1) | Gender (bit 6) | Shiny (bit 7)
	sla d ; d = Sp.Def << 1 (bits 1..5)
	bit 4, e ; test bit 4 of Sp.Atk IV
	jr z, .satk_bit4_0
	set 0, d ; bit 0 = Sp.Atk bit 4
.satk_bit4_0
	; d now holds bits 0..5 (Sp.Atk bit 4 + Sp.Def 0..30), ready for Shiny/Gender bits!

	; Check Gen 2 Shininess: Def == 10, Spd == 10, Spc == 10, (Atk & %0010) != 0
	ld a, b
	and $0f
	cp 10
	jr nz, .not_shiny
	ld a, c
	cp $aa ; Spd == 10 ($a) and Spc == 10 ($a)
	jr nz, .not_shiny
	bit 5, b ; Atk DV bit 1 (%0010)
	jr z, .not_shiny
	set 7, d
.not_shiny

	; Check Gen 2 Gender from Atk DV vs BaseGenderRatio (species saved on stack)
	pop hl ; h = species ID
	push hl
	push bc
	push de
	ld a, h
	dec a
	ld hl, BaseData + BASE_GENDER
	ld bc, BASE_DATA_SIZE
	call AddNTimes
	ld a, BANK(BaseData)
	call GetFarByte
	pop de
	pop bc
	cp GENDER_UNKNOWN
	jr z, .gender_done
	and a ; GENDER_F0
	jr z, .gender_done
	cp GENDER_F100
	jr z, .is_female
	; Compare Atk DV (0..15) with (BaseGenderRatio >> 4)
	swap a
	and $0f
	ld e, a ; threshold
	ld a, b
	swap a
	and $0f ; Atk DV
	cp e
	jr nc, .gender_done ; Atk DV >= threshold -> Male (bit 6 = 0)
.is_female
	set 6, d
.gender_done
	ld a, d
	ld [wStringBuffer1 + 9], a

	; --- Personality (byte 10): deterministic Nature (0..24) from (dv0 ^ dv1) % 25 ---
	ld a, b
	xor c
.mod25
	cp 25
	jr c, .got_nature
	sub 25
	jr .mod25
.got_nature
	ld [wStringBuffer1 + 10], a

	; --- Spare (byte 11): Gen 2 Unown letter (1..26) from DVs ---
	; bits = ((dv0 & $60) >> 5) | ((dv0 & $06) >> 1) | ((dv1 & $60) >> 3) | ((dv1 & $06) << 3)
	ld a, b
	and $60
	swap a
	srl a
	ld d, a
	ld a, b
	and $06
	srl a
	or d
	ld d, a
	ld a, c
	and $60
	srl a
	srl a
	srl a
	or d
	ld d, a
	ld a, c
	and $06
	add a
	add a
	add a
	or d ; a = 0..255
	; Divide by 10 -> 0..25, then + 1 -> 1..26
	ld e, 0
.div10
	cp 10
	jr c, .got_unown
	sub 10
	inc e
	jr .div10
.got_unown
	inc e
	ld a, e
	ld [wStringBuffer1 + 11], a

	; Write converted 12 bytes back to [hl]
	pop de
	pop hl
	ld d, h
	ld e, l
	ld hl, wStringBuffer1
	ld bc, 12
	jp CopyBytes


.StatExpToEV:
; Input: hl = pointer to big-endian 16-bit StatExp (0..65535)
; Output: a = min(255, ceil(sqrt(StatExp)))
	ld a, [hli]
	ld d, a
	ld e, [hl] ; de = 16-bit StatExp (big-endian)
	or e
	ret z ; 0 -> 0

	; Find smallest r in 1..255 such that r^2 >= de (using r^2 = sum of first r odd numbers)
	ld bc, 1 ; bc = current odd delta (1, 3, 5, ...)
	ld hl, 0 ; hl = r^2
	xor a ; a = r (0..255)
.sqrt_loop
	inc a
	add hl, bc
	jr c, .sqrt_done ; r^2 >= 65536 >= de
	push af
	ld a, h
	cp d
	jr c, .sqrt_next
	jr nz, .sqrt_pop_done
	ld a, l
	cp e
	jr nc, .sqrt_pop_done
.sqrt_next
	pop af
	cp 255
	ret z ; clamp max EV at 255
	inc bc
	inc bc
	jr .sqrt_loop
.sqrt_pop_done
	pop af
.sqrt_done
	ret
