DefaultOptions:
; wOptions: fast text speed
	db TEXT_DELAY_FAST ;TEXT_DELAY_MED
; wSaveFileExists: no
	db FALSE
; wTextboxFrame: frame 1
	db FRAME_1
; wTextboxFlags: use text speed
	db 1 << FAST_TEXT_DELAY_F
; wGBPrinterBrightness: normal
	db GBPRINTER_NORMAL
; wOptions2: menu clock on, trainer EVs normal (%00)
	db (1 << MENU_CLOCK) | DIFFICULTY_NORMAL

	db SAVE_FORMAT_V36_LEGACY ; wSaveFormatVersion
	db 0 ; wOptions3 (Cheap Items off)
.End
	assert DefaultOptions.End - DefaultOptions == wOptionsEnd - wOptions
