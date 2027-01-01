# Silver Mirror Mod Changelog

All notable changes made to this fork of Pokémon Silver Mirror are documented below in reverse chronological order.

---

## Version 42 (Silver Mirror v1.2.2) - December 30, 2026
- **`ITEMDROPPER` Key Item, Wild Held-Item HUD & Drop Rework (`constants/item_constants.asm`, `constants/event_flags.asm`, `data/items/names.asm`, `data/items/descriptions.asm`, `data/items/attributes.asm`, `data/text/common_2.asm`, `engine/items/item_effects.asm`, `engine/battle/core.asm`, `engine/pokemon/health.asm`, `maps/Route11Gate2F.asm`)**:
  - Replaced `ITEMFINDER` (item slot `35`) with **`ITEM_DROPPER`** (`"ITEMDROPPER"`, `ITEMMENU_CURRENT`) awarded by Oak's Aide on **Route 11 Gate 2F** after catching **20** Pokémon species (`EVENT_GOT_ITEMFINDER`), while keeping hidden-item detection dedicated to **`SILPH_SCOPE`** with updated `"SILPH SCOPE"` detector text (`_ItemfinderItemNearbyText`, `_ItemfinderNopeText`).
  - Added an `ON` / `OFF` toggle (`ItemDropperEffect` / `EVENT_ITEM_DROPPER_OFF` at slot `317`, defaulting to `ON`) so players can enable or disable wild held-item drops directly from the Key Items pocket.
  - Gated **`DropWildMonHeldItem`** (`engine/pokemon/health.asm`) behind owning `ITEM_DROPPER` (`ld hl, wNumItems` -> `CheckItem`) with `EVENT_ITEM_DROPPER_OFF` cleared, and preserved natural wild held items (`DRAGON_SCALE`, `KINGS_ROCK`, `METAL_COAT`) across all game modes in `LoadEnemyMon.UpdateItem`.
  - Moved wild held-item rolling into **`RollWildItem`** (`engine/pokemon/health.asm`) with a **5% random 8-Berry fallback pool** (`ORAN_BERRY`, `PECHA_BERRY`, `CHERI_BERRY`, `ASPEAR_BERRY`, `RAWST_BERRY`, `PERSIM_BERRY`, `CHESTO_BERRY`, `LEPPA_BERRY`), updating **`LoadEnemyMon.WildItem`** (`engine/battle/core.asm`) and `RollWildItem` to switch `rSVBK` to `BANK(wBaseItem1)` when reading base held-item slots, allow `NO_ITEM` species to reach `RollWildItem`, and write directly to `[wEnemyMonItem]` across `farcall`.
  - Updated **`DrawEnemyHUD`** (`engine/battle/core.asm`) to print the wild Pokémon's held item name at **`hlcoord 0, 4`** directly below the enemy HUD frame during wild battles, refreshing automatically if stolen (`Thief`) or consumed mid-battle and clearing cleanly on faint, capture, or switch via shared **`ClearEnemyHUDBox`**.
- **Unidentified Wild `GHOST` Encounters & Silph Scope Reveal (`constants/battle_constants.asm`, `engine/overworld/wildmons.asm`, `engine/battle/core.asm`, `engine/battle/effect_commands.asm`, `engine/pokemon/health.asm`, `engine/items/item_effects.asm`, `data/text/battle.asm`, `gfx/pics.asm`, `data/items/descriptions.asm`, `maps/Route11Gate2F.asm`, `maps/RocketHideoutB4F.asm`, `maps/PokemonTower2F.asm`)**:
  - Added **`BATTLETYPE_GHOST`** so wild **Gastly**, **Haunter**, **Gengar**, **Misdreavus**, and **Mismagius** encounters appear as unidentifiable **`GHOST`** sprites (`PokemonGhostPic`) without held-item HUD text or Pokédex registration whenever the player does not own the **`SILPH_SCOPE`**.
  - Blocked Poké Balls (`UseBallInNoCatchBattle`) and prevented both sides from attacking (`"<MON> is too scared to move!"` / `"The GHOST can't be identified!"`) during unidentified `BATTLETYPE_GHOST` battles while still allowing the player to flee freely.
  - Added a one-time **`"The SILPH SCOPE unveiled the ghost's identity!"`** reveal right after `"Wild <MON> appeared!"` (`MarkEnemyMonSeenAndCheckReveal` / `PrintSilphScopeRevealIfNeeded`) the first time each Ghost species is encountered while owning the **Silph Scope**.
  - Updated `SilphScopeDesc` (`data/items/descriptions.asm`), Oak's Aide on **Route 11 Gate 2F** (`maps/Route11Gate2F.asm`), the **Rocket Hideout B4F** Silph Scope pickup (`maps/RocketHideoutB4F.asm`), and the **Pokémon Tower 2F** Medium (`maps/PokemonTower2F.asm`) to clarify that the Silph Scope detects hidden items in addition to ghosts.
- **Start Menu Clock Time-of-Day Display (`engine/menus/start_menu.asm`)**:
  - Expanded the Start Menu clock box (`._DrawMenuClockTextBox`, `hlcoord 0, 0`) from height `1` to **`2`** (`lb bc, 2, 8`) and updated `.MenuClockText` to display full time-of-day labels (**`MORNING`**, **`DAY`**, **`EVENING`**, **`NIGHT`**) at **`hlcoord 1, 2`** directly beneath the clock using `MORN_HOUR`, `DAY_HOUR`, `EVE_HOUR`, and `NITE_HOUR`.
- **Rocket Hideout B1F Left Door Unlock, Save Compatibility & B4F Max Coin Stash (`maps/RocketHideoutB1F.asm`, `maps/RocketHideoutB4F.asm`, `constants/event_flags.asm`)**:
  - Updated **`TrainerRocketGruntM8`** on **Rocket Hideout B1F** (`(10, 15)`) to unlock the closed door at `(10, 14)` (`changeblock 10, 14, $64`, `EVENT_OPENED_ROCKET_HIDEOUT_B1F_LEFT_DOOR` at slot `315`) upon defeat and disabled `RocketHideoutB1FLockedDoor` once opened.
  - Updated **`.RocketHideoutB1FDoorCallback`** to check `EVENT_BEAT_GRUNTM_8` on map entry and automatically set `EVENT_OPENED_ROCKET_HIDEOUT_B1F_LEFT_DOOR` and open `(10, 14)`, preventing a closed door or invisible-Rocket dialogue on existing saves where `GRUNTM_8` was already defeated.
  - Added a gold/brown Poké Ball (`PAL_NPC_BROWN`, `RocketHideoutB4FCoins` / `EVENT_GOT_ROCKET_HIDEOUT_B4F_COINS` at slot `316`) on Giovanni's desk at `(18, 4)` next to the Silph Scope on **Rocket Hideout B4F** that spawns after defeating Giovanni (`EVENT_BEAT_GIOVANNI_HIDEOUT`) and fills the player's **Coin Case** to **`MAX_COINS`**, leaving the item in place if the player has no Coin Case or is already at max coins.
- **Page 2 Options Menu `Infinite Repel` Toggle (`constants/wram_constants.asm`, `engine/menus/options_menu.asm`, `engine/overworld/wildmons.asm`, `engine/items/item_effects.asm`)**:
  - Added an **`Infinite Repel` (`ON` / `OFF`)** toggle (`INF_REPEL_OPT` on bit 2 of `wOptions3`, defaulting to `OFF`) on row 7 of **Page 2** of the Options menu (`Options_InfiniteRepel`).
  - Updated **`CheckRepelEffect`** (`engine/overworld/wildmons.asm`) to continuously apply standard level-filtered wild encounter blocking whenever `INF_REPEL_OPT` is enabled, and updated **`UseRepel`** (`engine/items/item_effects.asm`) to block consumable Repel usage from the Bag (`"REPEL used earlier is still in effect"`) while `Infinite Repel` is `ON`.
- **Safari Zone Double Session Option (`maps/SafariZoneEntrance.asm`, `engine/events/safari_zone/safari.asm`, `engine/menus/menu_2.asm`)**:
  - Added a session selection menu (`STANDARD ¥500` / `DOUBLE ¥1000` / `CANCEL`) to **`SafariZoneEntranceMainOfficerScript`** alongside updated Ranger dialogue (`SafariZoneEntranceMainOfficer_Text`).
  - Added **`GiveDoubleSafariBalls`** (`60` Safari Balls and `1000` steps for `¥1,000`) while keeping **`GiveSafariBalls`** (`30` Safari Balls and `500` steps for `¥500`).
  - Widened the Start Menu Safari status step display in **`StartMenu_PrintSafariZoneStatus`** (`hlcoord 15, 16`, `lb bc, 2, 4`) so `1000` steps renders cleanly on entry.


---

## Version 41 (Silver Mirror v1.2.2) - December 28, 2026
- **Emulator-Friendly Daily Mystery Gift System (`engine/menus/main_menu.asm`, `engine/menus/intro_menu.asm`, `engine/link/mystery_gift.asm`, `data/items/mystery_gift_items.asm`, `engine/events/specials.asm`, `engine/events/std_scripts.asm`, `maps/*Pokecenter1F.asm`)**:
  - Unlocked **`MYSTERY GIFT`** on the Main/Load Menu (`MainMenu_GetWhichMenu` / `_ResetWRAM`) for all saves without requiring GBC Infrared hardware.
  - Rebuilt `DoMysteryGift` to run `DoMysteryGiftIfDayHasPassed` (emulator RTC day check) and roll **5 weighted random items** once per calendar day from **`WeightedMysteryGiftItems`** (`256`-weight pool: **50.0% Berries**, **25.0% Poké Balls & Apricorn Balls**, **10.9% Vitamins & PP MAX**, **10.2% Recovery items**, and **3.9% Rare Valuables/Held/Jackpot items**), displaying **`PICK UP ITEMS:`** and all 5 item names inside the `PRESENT` box (both when rolled and when checking unclaimed gifts) with clean `DisableLCD`/`EnableLCD` transitions and 18-character textbox wraps.
  - Placed a permanent **Delivery Man** (`SPRITE_OFFICER`, `PokecenterDeliveryGuyScript`) across all **24 Pokémon Center 1F maps**—at **`(12, 1)`** behind the right counter in all **13 Kanto Pokémon Centers** and at **`(8, 1)`** next to the PC in all **11 Johto Pokémon Centers** (shifting Violet's Youngster to `(7, 1)`)—with a dynamic **`1–5` MYSTERY GIFT** greeting (`CountMysteryGiftQueue`) and single-confirmation batch item delivery (`GetMysteryGiftItem`) that stops only if the Bag fills up.
  - Added a **`Mystery Gift` (`ONCE` / `INFINITE`)** toggle (`UNLIMITED_MG_OPT` on bit 1 of `wOptions3`, defaulting to `ONCE`) to **Page 2** of the Options menu (`Options_MysteryGift`): `ONCE` enforces the once-per-calendar-day limit across saves (`sMysteryGiftUnlocked`), while `INFINITE` bypasses the daily cap and lets the Delivery Man warn before saving and soft-resetting (`Reset`) to roll again.
- **Page 2 Options Menu `Cheap Items` Toggle (`ram/wram.asm`, `constants/wram_constants.asm`, `engine/menus/options_menu.asm`, `engine/items/items.asm`, `engine/items/mart.asm`, `engine/events/std_scripts.asm`)**:
  - Claimed the remaining spare byte inside the `wOptions` save block as **`wOptions3`** and added a **`Cheap Items` (`ON` / `OFF`)** toggle (`CHEAP_ITEMS_OPT` on bit 0 of `wOptions3`, defaulting to `OFF`) to **Page 2** of the Options menu (`Options_CheapItems`).
  - Added **`ApplyCheapItemsDiscount`** to divide buy and sell prices by **10** (minimum `¥1` on non-zero items) across standard Poké Marts (`GetItemPrice`), the **Goldenrod Underground Bargain Shop** (`BargainShopAskPurchaseQuantity`), and the **Goldenrod Dept. Store Rooftop Sale** (`RooftopSaleAskPurchaseQuantity` / `ReadMart`).
  - Added **`CheckCheapItemsOption`** (`callasm CheckCheapItemsOption`) in `GameCornerCoinVendorScript` (`engine/events/std_scripts.asm`) so **Goldenrod** and **Celadon Game Corner** Coin purchases also scale down 10x (**50 Coins for `¥100`** and **500 Coins for `¥1,000`**) when `Cheap Items` is enabled.
- **Baseline Item Price Restoration & Complete Evolution Mart (`data/items/attributes.asm`, `data/items/marts.asm`, `data/items/descriptions.asm`)**:
  - Restored full standard prices across previously discounted items now that `Cheap Items` is toggleable in Options: **Poké Ball** (`¥200`), **Great Ball** (`¥600`), **Ultra Ball** (`¥1,200`), **Kurt's Apricorn Balls** (`¥2,000` each), **Vitamins** (`¥9,800` each), **PP MAX** (`¥9,800`), **Booster Chip** (`¥9,800`), **Rare Candy** (`¥4,800`), and increased **Gold Leaf** (`¥1,500`).
  - Expanded **`MartEvolution1`** (Celadon Dept. Store 4F) to **14 items** by adding **`KINGS_ROCK`**, **`RAZOR_CLAW`**, and **`RAZOR_FANG`**, making all 13 evolution items purchasable in one shop, and updated `SitrusBerryDesc` to reflect its **`40HP`** heal amount.
- **Light Ball Raichu & Physical/Special Attack Boost (`engine/battle/effect_commands.asm`, `data/items/descriptions.asm`)**:
  - Updated **`LightBallBoost`** (`ld b, PIKACHU` / `ld c, RAICHU`) so **Raichu** receives the same **2x** stat boost as **Pikachu** when holding a **Light Ball**.
  - Added **`PhysicalItemBoost`** in **`PlayerAttackDamage`** and **`EnemyAttackDamage`** (with `jr .done` after `.thickclub`) so **Light Ball** doubles **both Physical Attack and Special Attack (`2x Atk` & `2x Spcl.Atk`)** for Pikachu and Raichu without double-dereferencing `wPlayerAttack`/`wEnemyAttack` on standard physical moves.
  - Updated **`LightBallDesc`** (`"Boosts Atk/Sp.Atk: PIKACHU & RAICHU."`) and **`ThickClubDesc`** (`"Boosts ATTACK of CUBONE & MAROWAK."`) within the 18-character textbox limit.
- **Stardust Nickname Textbox Line-Wrap Fix (`engine/items/item_effects.asm`)**:
  - Updated **`.UsedStardustText`** to break `"sparkled"` onto the next line (`line "sparkled and"` / `cont "turned SHINY!"`), preventing 18-character line overflows when using Stardust on Pokémon with 10-character nicknames.
- **4-Tier `Trainer EVs` Difficulty & Live EV Counter (`constants/wram_constants.asm`, `ram/wram.asm`, `data/default_options.asm`, `engine/battle/read_trainer_party.asm`, `engine/menus/options_menu.asm`)**:
  - Compacted `DIFFICULTY_MASK` in `wOptions2` from 3 bits (`%111`) to 2 bits (`%011`, freeing bit 2) and expanded `Trainer EVs` to four tiers: **`NORMAL`** (`0` EVs), **`CASUAL`** (`5 × badges`, `0–80` EVs), **`TOUGH`** (`10 × badges`, `0–160` EVs), and **`BRUTAL`** (`15 × (badges + 1)`, `15–255` EVs).
  - Added a live badge-scaled EV counter (`Trainer EVs (0)` / `(30)` / `(60)` / `(105)`) to Page 1 of the Options menu and simplified `Options_Difficulty` to read `wOptions2` directly without `GetDifficultySetting`.
- **Victory Road 3F Boulder Puzzle Fix (`maps/VictoryRoad3F.asm`)**:
  - Fixed mismatched boulder object constants in `VictoryRoad3FSetUpStoneTableCallback.StoneTable` (`VICTORYROAD2F_BOULDER1` / `VICTORYROAD2F_BOULDER2` -> `VICTORYROAD3F_BOULDER1` / `VICTORYROAD3F_BOULDER2`) and `.Boulder1` (`disappear VICTORYROAD1F_BOULDER` -> `disappear VICTORYROAD3F_BOULDER1`) so both the 3F pit boulder drop and the 3F gate switch trigger properly.


---

## Version 40 (Silver Mirror v1.2.2) - December 23, 2026
- **Wild Capture Nickname Prompt Skip (`engine/items/item_effects.asm`)**:
  - Added `NO_NICKNAMES_OPT` (`bit NO_NICKNAMES_OPT, [wOptions]`) checks in **`PokeBallEffect`** right before `AskGiveNicknameText` for both **party captures** (`.SkipPartyMonFriendBall` → `.return_from_capture`) and **PC box captures** (`.SkipBoxMonFriendBall` → `.SkipBoxMonNickname`).
  - Completes full nickname prompt skipping across standard wild encounters and **Safari Zone** (`SAFARI_BALL`) catches when `Nicknames` is set to `OFF` on Page 2 of the Options menu.

---

## Version 39 (Silver Mirror v1.2.2) - December 23, 2026
- **Page 2 Options Menu `Nicknames` Toggle (`constants/wram_constants.asm`, `engine/menus/options_menu.asm`, `engine/pokemon/caught_data.asm`, `engine/pokemon/breeding.asm`)**:
  - Added a **`Nicknames` (`ON` / `OFF`)** option (`NO_NICKNAMES_OPT` on bit 3 of `wOptions`, defaulting to `ON`) to **Page 2** of the Options menu (`Options_Nicknames`), allowing players to skip nickname prompts when catching wild Pokémon, receiving gift Pokémon, winning Bug-Catching Contest entries, or hatching Eggs.
  - Updated `Options_TextSpeed` to mask with `~TEXT_DELAY_MASK` (`$f8`) instead of `$f0` so changing Text Speed preserves bit 3 (`NO_NICKNAMES_OPT`).
- **Oak's Lab & Pokémon Tower 2F Rival Battle Crash Fixes (`maps/OaksLab.asm`, `maps/PokemonTower2F.asm`, `home/text.asm`, `ram/wram.asm`)**:
  - Replaced `loadmem VAR_BATTLETYPE, BATTLETYPE_CANLOSE` with **`loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE`** in `maps/OaksLab.asm` and `maps/PokemonTower2F.asm` so `wBattleType` is set properly instead of writing to ROM address `$0003`.
  - Initialized `bc` from `hl` (`ld b, h` / `ld c, l`) before calling `PlaceString` inside **`TextCommand_NAMETAG`** (`home/text.asm`) so `<RIVAL>` and other `print_name` control codes inside `ntag` banners no longer reset `hl` to ROM0 (`$00xx`).
  - Increased the `SECTION UNION "Miscellaneous WRAM 1"` offset in `ram/wram.asm` from `ds 78` to **`ds 94`**, placing `wWinTextPointer` (`01:d069`) and `wLossTextPointer` (`01:d06b`) cleanly past `wBufferMonEnd` (`01:d066`) so mid-battle level-ups (`CopyMonToTempMon`) no longer overwrite post-battle text pointers.

---

## Version 38 (Silver Mirror v1.2.2) - December 21, 2026
- **Native 4-Byte Trainer IVs & Gender/Shiny Flags (`data/trainers/ivs.asm`, `data/trainers/parties.asm`, `engine/battle/read_trainer_ivs.asm`, `engine/battle/read_trainer_party.asm`, `constants/trainer_data_constants.asm`, `engine/overworld/wildmons.asm`, `main.asm`)**:
  - Replaced legacy 2-byte `TrainerClassDVs` (`data/trainers/dvs.asm`) and `ConvertLegacyDVsToIVs` (`engine/battle/read_trainer_dvs.asm`) with native 4-byte **`TrainerClassIVs`** (`data/trainers/ivs.asm`) and **`GetTrainerIVsAndPersonality`** (`engine/battle/read_trainer_ivs.asm`), defining exact 6-stat IVs (`0–31`) alongside explicit **`TRAINER_MALE`**, **`TRAINER_FEMALE`**, and **`TRAINER_SHINY`** flags across all 75 trainer classes (including Sabrina's **Hidden Power Bug** IV spread) and freeing ~120 bytes in `ROMX bank #9`.
  - Replaced `TRAINERTYPE_DVS` with **`TRAINERTYPE_IVS`** and the `trainer_ivs hp, atk, def, spd, sp_atk, sp_def, flags` macro across `data/trainers/parties.asm` (`Rival1Group`, **CooltrainerM Mike's** Shiny Geodude and Graveler, `CoupleGroup`, and `CoolDuoGroup`) and updated `ReadTrainerPartyPieces` and `wildmons.asm` party-length calculations to read 4-byte IV entries directly.
- **Hall of Fame Trophy Box Rewards (`maps/HallOfFame.asm`, `data/items/attributes.asm`)**:
  - Added post-induction **Hall of Fame** checks awarding **`NORMAL_BOX`** (unlocks the **Silver Trophy** room decoration) on your first Elite Four victory with **8+ badges**, and **`GORGEOUS_BOX`** (unlocks the **Gold Trophy** room decoration) on your first victory with **all 16 badges**.
  - Verified against existing bedroom PC trophy flags (`EVENT_DECO_SILVER_TROPHY` / `EVENT_DECO_GOLD_TROPHY`), Bag items, and PC item storage (`wPCItems`) so repeat victories never award duplicates, and added `CANT_TOSS` to `NORMAL_BOX` and `GORGEOUS_BOX` in `data/items/attributes.asm` so they cannot be tossed or sold before opening.
- **Obtainable Mystery Gift Bedroom Dolls (`data/items/mom_phone.asm`, `engine/overworld/decorations.asm`)**:
  - Added all 5 previously Mystery-Gift-exclusive dolls (**`DECO_SURF_PIKACHU_DOLL`**, **`DECO_WEEDLE_DOLL`**, **`DECO_UNOWN_DOLL`**, **`DECO_TENTACOOL_DOLL`**, and **`DECO_BIG_ONIX_DOLL`**) to `MomItems_2` in `data/items/mom_phone.asm` so players can obtain every doll through Mom's savings calls without needing Mystery Gift.
  - Re-enabled **`DECO_BIG_ONIX_DOLL`** in `FindOwnedBigDolls` (`engine/overworld/decorations.asm`) so it can be selected and placed from the bedroom PC alongside Big Snorlax and Big Lapras.
- **Trainer Battle WRAM Union Overflow & Legacy DV Conversion Fix (`ram/wram.asm`)**:
  - Resolved a battle transition freeze when fighting trainers with custom IVs/moves (such as **CooltrainerM Mike** on Victory Road 2F) by keeping `wBattle` within the 480-byte `"Miscellaneous"` WRAM0 union (`assert wBattleEnd - wBattle <= 480`) and expanding the `wTempTrainer` union offset (`ds 78`) in `"Miscellaneous WRAM 1"` so `wBufferMon` no longer overwrites trainer battle pointers.
- **`YoungsterGroup` Trainer Constant Alignment (`constants/trainer_constants.asm`)**:
  - Commented out unused `const IAN_3` under `YOUNGSTER` so `IAN_0` and `JOEY_0` align 1:1 with their party definitions in `YoungsterGroup` (`data/trainers/parties.asm`) without spilling into `SchoolboyGroup`.
- **Player's Bedroom (`PlayersHouse2F`) Layout & Doll Palette Fix (`maps/PlayersHouse2F.asm`, `maps/PlayersHouse2F.blk`, `engine/gfx/color.asm`)**:
  - Repositioned the bedroom **Poster** to `(4, 0)` and **Big Doll** to `(5, 1)` along the top wall so neither disappears behind the bottom dialogue textbox when interacted with.
  - Assigned left-table ornaments (`DOLL_1`) to `PAL_OW_PURPLE` (mirroring `PAL_OW_BLUE` in `.DollPalettes`) so placing small dolls no longer overwrites `PAL_OW_BLUE` on Big Snorlax or Big Lapras.
- **Lavender Town Nature Guru Leaf Payment, Dialogue & Facing (`maps/LavenderNameRater.asm`)**:
  - Updated the **Nature Guru** to require **1 Gold Leaf** or **1 Silver Leaf** per nature adjustment via a payment selection menu (matching the Move Reminder's collector item pattern and consuming the chosen leaf only after a valid Pokémon's nature is updated).
  - Updated her intro dialogue to clarify that picking the **same stat twice** sets a **neutral nature** (`Hardy`, `Docile`, `Serious`, `Bashful`, or `Quirky`), and set her default overworld sprite facing downward (`SPRITEMOVEDATA_STANDING_DOWN`) to match the Name Rater.

---

## Version 37 (Silver Mirror v1.2.2) - December 18, 2026
- **Stat Calculation & EXP Scaling Fixes (`engine/pokemon/stats_screen.asm`, `engine/pokemon/mon_stats.asm`, `engine/battle/core.asm`)**:
  - Updated `CalcMonStatC` so non-HP stats scale accurately with **31-cap 6-stat IVs** (`((2 * Base + IV + EV / 4) * Level) / 100 + 5`) and **Natures (`+10%` / `-10%`)**, matching the level-up `CalcMonStats` calculation so summary screen stats never desynchronize when flipping tabs.
  - Updated `GetExpFraction` (`engine/pokemon/mon_stats.asm`) and `AnimateExpBar` (`engine/battle/core.asm`) to read exact 24-bit EXP values (`MON_EXP` / `hQuotient`), fixing a bug where the summary screen and battle EXP bars rendered empty until a Pokémon leveled up.
- **Oak's Lab Aide & Mr. Psychic 6-Stat IV/EV Upgrades (`maps/OaksLab.asm`, `maps/MrPsychicsHouse.asm`, `engine/events/specials.asm`)**:
  - Updated Oak's Lab Aide (`ShowTempMonIVsAsm`, `RerollLowDVsAsm`, `MaxSelectedMonDVsAsm`, `GetTempMonHiddenPowerTypeAsm`) to evaluate all 6 IVs (`HP`, `ATK`, `DEF`, `SP.ATK`, `SP.DEF`, `SPEED`), display the Pokémon's **current and newly rolled Hidden Power type** directly in the Aide's dialogue, reroll IVs `< 15` to **`15–31`** for a **Silver Leaf**, and roll all 6 IVs to **`30–31`** (preserving Gender and Shiny status, repeatable to hunt specific Hidden Power types) for a **Gold Leaf**.
  - Updated `ShowMonDVsAndStatExp` (`engine/events/specials.asm`) to display all 6 IVs (`0–31`) and all 6 EVs (`0–255`), and fixed a `GetPartyParamLocation` stack misalignment in `RevealHiddenPower` when reading `wTempMonIVs`.
- **Legacy Pokédex Evolution Page & Blue Moon Palette (`engine/pokedex/pokedex_evolution_page.asm`, `engine/pokedex/pokedex_2.asm`, `engine/pokedex/pokedex.asm`)**:
  - Added `GetPreEvolutionSpecies` (`engine/pokedex/pokedex_evolution_page.asm`) so the Pokédex `EVO` tab displays the full multi-stage evolution line even when viewing a middle or final evolution (e.g., viewing Charizard or Pidgeot displays Charmander → Charmeleon → Charizard or Pidgey → Pidgeotto → Pidgeot).
  - Updated `GetEvolutionMethodString` to show clear evolution requirements on the `EVO` tab (including `HAPPINESS`, `LV.##` + `SUN/DAY`/`NIGHT` + `HAPPINESS`, `LV.##` + `ATK > DEF`/`ATK < DEF`/`ATK = DEF`, `HOLD ITEM` names, and specific trade evolution items).
  - Updated `ApplyAreaBlueMoonPalette` (`engine/pokedex/pokedex_2.asm`) to tint night encounter Moon icons (`$6c`) blue on the `AREA` tab.
- **2-Page Options Menu & Early Gen 2 Evos Unlock (`engine/menus/options_menu.asm`, `engine/pokemon/evolve.asm`, `engine/events/halloffame.asm`)**:
  - Expanded the in-game Options screen into two pages (`PAGE 1/2 (NEXT)` / `PAGE 2/2 (PREV)` moved to the top row), adding **`EXP Boost` (`ON` / `OFF`, `+50%` / `1.5x` battle EXP)**, **`Early Gen 2 Evos` (`ON` / `OFF`)**, and **`Fast Hatch` (`ON` / `OFF`)** on Page 2.
  - Added `wChallengeMode` unlock flags (`GAME_CHALLENGE_MODE_F` / `GAME_POST_HOF_F`): selecting **Gen 2 Mode** at the start of a New Game or entering the **Hall of Fame** permanently unlocks cross-gen evolutions (`wOptions2` `GEN2_EVOS_OPT` forced on) and locks the option on Page 2 as `(GEN 2 MODE):ON` or `(POST-E4):ON`.
  - Updated `Options_Difficulty` to preserve `EXP_BOOST_OPT` and `GEN2_EVOS_OPT` bits in `wOptions2` when changing Difficulty Curve.
- **Battle HUD EXP Bar Refresh (`engine/battle/core.asm`)**:
  - Added `callfar UpdatePlayerHUD` before `AnimateExpBar` in `GiveExperiencePoints` so the battle EXP bar redraws cleanly when gaining experience.
- **4-Page Pokémon Summary Screen Redesign (`Pink` → `Green` → `Blue` → `Teal`) (`engine/pokemon/stats_screen.asm`, `constants/pokemon_data_constants.asm`, `gfx/stats/stats.pal`, `gfx/stats/pages.pal`, `engine/gfx/cgb_layouts.asm`)**:
  - Added a 4th summary screen page (styled in seafoam/mint teal `RGB 20, 31, 29` with matching 4-square tab indicators) and reorganized the Blue and Teal page layouts:
    - **Blue Page (`BLUE_PAGE`)**: Displays current calculated stats (`HP`, `ATTACK`, `DEFENCE`, `SP.ATK`, `SP.DEF`, `SPEED`), all **6 IVs (`0–31`)**, all **6 EVs (`0–255`)**, and **Hidden Power (`HIDDEN POWER:`)** with its **4-tile colored type badge** along row 17.
    - **4th Page (`ORANGE_PAGE` / Teal)**: Displays `IDNo.` and `OT/` (with Original Trainer gender icon) on the top row, **`HAPPINESS: ###/255`**, and **`NATURE: <NAME>`** with its active stat modifiers (**`+<STAT> -<STAT>`** or **`NEUTRAL`**) directly underneath.
  - Boosted contrast for the female (**`♀`**) and male (**`♂`**) gender icons (`RGB 28, 02, 04` crimson and `RGB 03, 10, 30` royal blue) and matched CGB tile attributes across both the top header and the OT line without palette bleed-through onto other pages.
  - Added a **pink heart icon (`♥`)** at `(19, 2)` in the upper header across all 4 summary tabs whenever a Pokémon's friendship reaches **`220` or higher** (indicating friendship evolution readiness).
  - Fixed Bill's PC Box summary screen OT name corruption when flipping between the Blue and 4th pages (`wTextDecimalByte` instead of `wBufferMonOT` in `.PrintIVByte`) and prevented CGB attribute bleed across tab switches.
- **Mr. Psychic Origin & Memory Reader (`maps/MrPsychicsHouse.asm`, `engine/events/poke_seer.asm`, `engine/events/specials.asm`)**:
  - Replaced Mr. Psychic's redundant IV/EV/Hidden Power evaluation menus with `MrPsychicMemoryReader`, allowing him to peer into any party Pokémon's past memories and reveal **where, when (`MORNING`/`DAY`/`NIGHT`), and at what level** it was met (handling caught, traded, hatched, and event Pokémon cleanly while keeping the Cianwood Seer intact).
- **Lucky Egg 1.5x EXP Fix (`engine/battle/core.asm`)**:
  - Fixed a stack misalignment and party struct lookup bug (`ld h, b` / `ld l, c` / `inc hl` before `BoostExp`, plus `push bc` / `pop bc` around `.show_exp_text` and zeroing `hQuotient + 0..1`) in `GiveExperiencePoints` so Pokémon holding a **Lucky Egg** properly receive the **1.5x battle experience boost** without freezing or corrupting text/options.
- **Pokédex `AREA` Blue Moon Attribute Cleanup (`engine/pokedex/pokedex_2.asm`, `engine/pokedex/pokedex.asm`)**:
  - Updated `Pokedex_Clearbox` to reset BG palette bits (`and $f8`) across rows 9–15 in `wAttrmap`, and updated `Pokedex_CleanupFromPics` to flush `wAttrmap` with `WaitBGMap2` when leaving the `AREA` tab so night Moon palette `$07` never leaves blank tiles on `STAT`, `MOVES`, or `INFO`.
- **5-Page Pokédex `STAT` Tab & Gen 3+ EV Yield Lookup Table (`engine/pokedex/pokedex_stats_page.asm`, `engine/battle/core.asm`)**:
  - Enabled all **5 pages (`P.1`–`P.5`)** of the Pokédex `STAT` tab (`P.1` Base Stats & BST, `P.2` **EV Yield** & Catch Rate, `P.3` Growth Rate, EXP Yield, Height & Weight, `P.4` Egg Cycles, Egg Groups & Gender Ratio, and `P.5` **Wild Held Items** showing `[100%]`, `[ 45%]`, and `[  5%]` slots simultaneously).
  - Replaced dynamic enemy-stat EV yields with a packed 2-byte-per-species **Gen 3+ EV Yield lookup table (`Gen3EVYieldTable`)** covering all 252 Pokémon (`#001 Bulbasaur`–`#252 Missingno`), ensuring Pokédex `P.2` (`HP`, `ATK`, `SP.ATK`, `SPEED`, `DEF`, `SP.DEF`) and post-battle EV awards match 100% authentic Gen 3+ EV yields (doubled when infected with active Pokérus).
- **Opponents EVs Option Rename (`NORMAL` | `MODERATE` | `HARD`) (`engine/menus/options_menu.asm`, `engine/battle/read_trainer_party.asm`)**:
  - Renamed the Options Menu `DIFFICULTY CURVE` setting to **`OPPONENTS EVS`** and updated its labels from `EASIER` / `NORMAL` / `HARDER` to **`NORMAL`** (`0` opponent EVs, matching vanilla baseline), **`MODERATE`** (`10 × Badges` EVs per stat, up to `160` at 16 badges), and **`HARD`** (`15 × Badges` EVs per stat, up to `240` at 16 badges) with 8-character space padding at `hlcoord 11, 11`.
- **MissingNo. Custom All-Stat EV Yield & Encounter Loop (`engine/pokedex/pokedex_stats_page.asm`, `data/pokemon/base_stats/missingno.asm`, `maps/CinnabarIsland.asm`, `maps/ViridianCity.asm`)**:
  - Configured **MissingNo.** (`#252`) to award **`+1` EV across all 6 stats** (`ev_yield 1, 1, 1, 1, 1, 1`), spawn holding a **100% Master Ball** (`MASTER_BALL` in both `ITEM_1` and `ITEM_2`), grant post-battle **Rare Candies**, and reset `SCENE_CINNABARISLAND_MISSINGNO` after each encounter so players can re-trigger it anytime via the catching tutorial Old Man in Viridian City.
  - **Shiny Odds (`1/256` Base / `~1/64` Swarms) & `STARDUST` Shiny Item (`engine/pokemon/move_mon.asm`, `engine/battle/core.asm`, `engine/battle/swarm_shiny.asm`, `engine/battle/swarm_shiny_alt.asm`, `engine/items/item_effects.asm`, `data/items/attributes.asm`, `data/items/descriptions.asm`)**:
  - Verified decoupled Shiny generation on bit 7 of `MON_IVS + 3`, granting **`1 in 256` (`0.39%`)** base Shiny odds across standard wild encounters, gifts, eggs, and roamers, and **`~1 in 64` (`1.56%`)** Shiny odds for active daily and post-E4 swarm species on their matching swarm landmark.
  - Enabled **`STARDUST`** to be used from the Bag on any non-Egg party Pokémon (`StardustEffect` / `ITEMMENU_PARTY`) to turn it **Shiny** (setting bit 7 of `MON_IVS + 3` while preserving Gender, all 6 IVs, and Hidden Power), updated its item description (`"Makes a #MON become SHINY."`), and kept **`STAR PIECE`** dedicated as high-value vendor treasure.
- **Lavender Town Nature Changer NPC & Sign (`maps/LavenderNameRater.asm`, `maps/LavenderTown.asm`, `maps/LavenderTown.blk`, `engine/events/specials.asm`, `data/events/special_pointers.asm`)**:
  - Added the **Nature Guru** NPC (`LavenderNatureChanger` / `ChangeMonNature`) inside **Lavender Town's Name Rater's House** (`(5, 3)`), allowing players to choose a boosted stat (`+10%`) and lowered stat (`-10%`) to set any of the **25 Natures** (`MON_PERSONALITY` bits 0–4) and immediately recalculate the Pokémon's stats (`CalcMonStats`).
  - Added a visible wooden sign outside the house in **Lavender Town** (`(5, 13)`, `LavenderTownNameRaterSign`) advertising both the **Name Rater** and **Nature Guru**.


---

## Version 36 (Silver Mirror v1.2.2) - December 11, 2026
### Gift Pokémon Random OT ID & NPC Trade Stat Calculation Fixes
- **Gift Pokémon Random OT ID (`engine/pokemon/move_mon.asm`)**:
  - Updated `GivePoke` to call `Random` a second time before writing the low byte of `wPartyMon1ID` when a gift Pokémon is sent directly to the party, ensuring full 16-bit random OT IDs (`00000`–`65535`) instead of mirrored single-byte IDs (e.g., `$3A3A`).
- **NPC Trade Stat Calculation (`engine/pokemon/move_mon.asm`)**:
  - Updated `ComputeNPCTrademonStats` to write the traded Pokémon's level to `wCurPartyLevel` instead of `MON_LEVEL` (ROM address `$001F`), ensuring NPC trade Pokémon immediately calculate accurate HP and stats for their actual level upon trade completion.
  - **Save Format Version Marker (`ram/wram.asm`, `constants/misc_constants.asm`, `data/default_options.asm`, `engine/menus/intro_menu.asm`, `engine/menus/save.asm`)**:
  - Added `wSaveFormatVersion` inside the existing `wOptions2` padding (preserving the 8-byte `wOptions` struct size) and defined `SAVE_FORMAT_V36_LEGACY` (`1`) and `SAVE_FORMAT_MODERN_STATS` (`2`).
  - Stamped `SAVE_FORMAT_V36_LEGACY` by default on boot, new games (`_ResetWRAM`), and save writes (`SaveOptions`) to enable seamless one-time save migration in future updates.
  - **2-Page Options Menu & Early Gen 2 Evos Toggle (`constants/wram_constants.asm`, `engine/pokemon/evolve.asm`, `engine/menus/options_menu.asm`)**:
  - Split the Options screen into two pages (`PAGE 1/2` and `PAGE 2/2`), moving `EXP Boost` and the new `Early Gen 2 Evos` toggle onto Page 2.
  - Added `GEN2_EVOS_OPT` (bit 6 of `wOptions2`) so players in Gen 1 Mode can optionally allow Pokémon to evolve into their Gen 2+ stages before defeating the Elite Four, while locking and annotating the option (`(GEN 2 MODE):ON` / `(POST-E4):ON`) when already unlocked.

---

## Version 35 (Silver Mirror v1.2.2) - December 9, 2026
### Oak's Lab Pokédex Seen Registration Aide & Unown Form A Default
- **Oak's Lab Pokédex Seen Registration (`maps/OaksLab.asm`)**:
  - Updated Prof. Oak's Aide in Pallet Town (`OaksAssistantScript` / `DebugFillPokedexSeen`) to register all **252 Pokémon** (including `MISSINGNO.`) as seen in the Pokédex regardless of game mode or Elite Four progress once the player receives the Pokédex.
  - Added `CheckAllPokedexSeenAsm` so the Aide automatically reverts to normal dialogue once all 252 seen flags are registered, and polished `OaksAssistantOfferSeenText` and `OaksAssistantDeclinedText`.
- **Unown Form A Default (`maps/OaksLab.asm`, `engine/pokedex/pokedex.asm`)**:
  - Updated `Pokedex_LoadSelectedMonTiles` to fall back to **`UNOWN_A`** when `wFirstUnownSeen` is `0` so Unown renders cleanly before being encountered in the wild.

---

## Version 34 (Silver Mirror v1.2.2) - December 9, 2026
### Dynamic Gen 1 / Gen 2 Encounter Switching, Nest Map Controls (`START` & `SELECT`), Blue Moon UI & Unified Pokédex Top Bar
- **Dynamic Gen 1 / Gen 2 (`ChallengeMode`) Encounter Switching (`engine/pokedex/pokedex_area_page.asm`, `engine/pokedex/pokedex_area_page_fishing.asm`, `engine/overworld/wildmons.asm`)**:
  - Updated the Pokédex **`AREA`** tab and Nest Map (`FindNest`) to dynamically switch between Classic (Gen 1) and Challenge (Gen 2) encounter tables (`wChallengeMode` / `GAME_CHALLENGE_MODE_F`) across Johto/Kanto Grass, Surfing, Swarms, Post-E4 Swarms (`SwarmGrassWildMonsAltChallenge` / `SwarmWaterWildMonsAltChallenge`), Bug-Catching Contest (`ContestMonsChallenge`), Safari Zone (`SafariMonsChallenge`), and **`SUPER ROD 2`** (`super_rod_2` / `TimeFishGroups`).
- **Pokédex Nest Map Encounter Cycling (`START`), Time-of-Day Filtering (`SELECT`), & Custom Icons (`engine/pokegear/pokegear.asm`, `engine/overworld/wildmons.asm`, `gfx/pokegear/area_type_ui.png`, `gfx/pokegear/dexmap_nest_icon.png`)**:
  - Updated the Nest Map top banner (`AreaTypeUIGFX` in VRAM Bank 1, Palette 7) to display **`SELECT ▶ ☀☾`** and **`START ▶ [MODE]`**: pressing **`START`** cycles across **`GRASS OR CAVE`**, **`SURFING`**, **`OLD ROD`**, **`GOOD ROD`**, and **`SUPER ROD`**, while pressing **`SELECT`** filters landmarks live by time of day (**All** `☀☾`, **Day** `☀`, or **Night** `☾`) across both grass and `TimeFishGroups` encounters.
  - Styled the banner's Sun icon in warm orange and Moon icon in royal blue alongside crisp black text on a medium-grey bar, keeping vanilla Town Map city and route colors intact.
  - Replaced the generic nest dot with **3 category-specific map icons** in `vTiles0` (`$7d` monster icon for Grass/Cave, `$7f` Lapras icon for Surfing, and `$7e` fishing hook icon for Old/Good/Super Rod) and added a permanently visible, solid player marker (`wShadowOAMSprite36`–`39`) in the active region so blinking nest dots layer cleanly on top.
- **Royal Blue Moon Icons on Pokédex `AREA` Tab (`engine/pokedex/pokedex_area_page.asm`, `engine/pokedex/pokedex.asm`)**:
  - Added `ApplyAreaBlueMoonPalette` to render Night (`☾`) icons (`$6c`) on the **`AREA`** tab in royal blue (`Palette 7`) to match the Nest Map banner while keeping Day (`☀`) icons orange, preserving the palette across Nest Map returns (`Area_Page_map`) and `UP`/`DOWN` species scrolling (`Pokedex_ReinitDexEntryScreen`).
- **Unified Top-Bar Controls & Flash-Free `PICS` Tab (`engine/pokedex/pokedex.asm`)**:
  - Unified top-bar controls across all 6 Pokédex tabs (`INFO`, `STAT`, `MOVES`, `AREA`, `EVO`, `PICS`): **`SELECT ► SHINY`** toggles shininess and plays the selected Pokémon's cry (`PlayMonCry`), while **`START ► MAP`** opens the Nest Map from every tab and restores the **`EVO`** tree or **`PICS`** backpic and animated mini-icon cleanly upon exit.
  - Updated Unown's **`A`**-button form switcher in `.do_menu_action` to refresh the active letter, front sprite, back sprite (`LoadSafeBackpic`), and center animated mini-icon (`LoadMenuMonIcon`) in-place without full-screen redraw flashes, and added a compile-time `POKEDEX_PICS_DEBUG` toggle for VRAM tile inspection.

---

## Version 33 (Silver Mirror v1.2.2) - December 6, 2026
### Pokédex `AREA` & `STAT` Tab Overhaul, Map-Based Fishing Rods, Town Map Alignment, Roamer/Event Gating & `PP MAX` Rename
- **Location-Based Fishing Rods (`OLD ROD`, `GOOD ROD`, `SUPER ROD`) (`engine/pokedex/pokedex_area_page_fishing.asm`, `engine/pokedex/pokedex_area_page.asm`, `engine/pokedex/pokedex_2.asm`, `data/wild/fish.asm`)**:
  - Replaced abstract `FISHGROUP_*` group names with three dedicated rod categories (**`OLD ROD`**, **`GOOD ROD`**, and **`SUPER ROD`**) that walk `FishMonMaps` and display actual route/city names alongside aligned Day (`☀️`) and Night (`🌙`) encounter percentages (`Print_Fishing_Map`).
  - Fixed `Adjust_percent_fish` 32-bit `Multiply`/`Divide` register handling (`hMultiplicand + 2` and `ld b, 4`) and cleaned up unused `FishGroups_Names` and backup tables in `data/wild/fish.asm`.
- **Town Map & Pokédex Area Map Landmark Alignment (`data/maps/landmarks.asm`, `data/maps/maps.asm`, `engine/pokegear/pokegear.asm`)**:
  - Centered 14 off-grid landmark coordinates in `data/maps/landmarks.asm` (`SlowpokeWellName`, `Route32Name`, `SproutTowerName`, `Route46Name`, `DragonsDenName`, `Route25Name`, `BillsHouseName`, both `DiglettsCaveName` entrances, `PowerPlantName`, `Route13Name`, `Route19Name`, `Route26Name`, and `Route28Name`) so blinking nest dots and cursors sit squarely on their 8×8 map tiles.
  - Assigned `LANDMARK_ROUTE_10_NORTH` to `Route10North` and `LANDMARK_TOHJO_FALLS` to `TohjoFallsOutside` in `data/maps/maps.asm` (replacing `LANDMARK_SPECIAL`) so encounters on both maps light up their blinking dots on the Pokédex Area Map, and updated `TownMap_GetKantoLandmarkLimits` (`ld e, LANDMARK_ROUTE_10_NORTH`) so Route 10 North is selectable on the Kanto Town Map.
- **Headbutt Trees, Rock Smash & Surfing Pagination Fixes (`engine/pokedex/pokedex_area_page_trees_rocks.asm`, `engine/pokedex/pokedex_area_page.asm`)**:
  - Updated `Dex_Check_Trees` and `Dex_Check_rocksmash` to scan `TreeMonMaps` and `RockMonMaps` directly (and fixed `RockSmash` table indexing into `TreeMons`), eliminating false blank boxes for Safari/Contest-only species (**Scyther**, **Pinsir**, **Paras**) and preventing `ROCK SMASH` from appearing on unrelated Pokémon.
  - Fixed `Surf_check_any_remaining` double-stride pointer advancement so multi-page surf lists (such as **Poliwhirl**) stop cleanly on their final valid page without trailing empty pages.
- **Full Encounter Category & Safari Zone Support (`engine/pokedex/pokedex_area_page.asm`, `engine/pokedex/pokedex_2.asm`)**:
  - Wired up `DEXENTRY_AREA_SAFARI` (`SAFARI ZONE AREA 1–4`) and added missing `SwarmWaterWildMonsAlt` detection in `Dex_FindFirstList` so every encounter table opens on its first valid category.
  - Aligned `AREA` tab rendering with Silver Mirror's 2-column Day/Nite grass layout (`20, 20, 15, 10, 10, 10, 5, 5, 4, 1`), 4-slot Surf tables (`50, 30, 10, 10`), 6-slot Headbutt trees (`50, 15, 15, 10, 5, 5`), 2-slot Rock Smash tables (`70, 30`), and 3-time-group Safari Zone / Bug-Catching Contest tables (`data/wild/treemons.asm`, `data/wild/bug_contest_safari_mons.asm`).
  - Cleaned up unreachable trailing dead code after `.giftmon_text` in `Pokedex_DetailedArea_giftmons`.
- **4-Roamer Tracking & Event/Gift Encounter Gating (`engine/pokedex/pokedex_area_page.asm`, `data/wild/non_wildmon_locations.asm`)**:
  - Updated `Dex_Check_roaming` and `Pokedex_DetailedArea_roaming` to scan all 4 roamer slots (`wRoamMon1`–`wRoamMon4`, covering **Raikou**, **Entei**, **Suicune**, and **Mew**) and display `NO LOCATION FOUND` when a roamer is inactive or not yet unlocked.
  - Fixed the 7-byte `specialencounter` table stride (`table_width 7` and `ld bc, 7` in `Pokedex_DetailedArea_eventmons`), gated `EventWildMons` and `GiftMons` behind active event flags (`EventFlagAction`), differentiated Rocket Base B2F Electrode traps (`TRAP 1` / `TRAP 2`), and configured **Mew** to display **`VERMILION PORT`** until `EVENT_FOUND_MEW` transitions it to **`ROAMING`**.
  - Verified and aligned all non-wild location tables in `data/wild/non_wildmon_locations.asm` (16 NPC trades, Goldenrod & Celadon Game Corners, 17 Static/Event encounters including Route 11/12/16 Snorlax and Union Cave Lapras, and 13 Gift Pokémon including Fighting Dojo Hitmonlee/Hitmonchan/Hitmontop, Silph Co. 7F Lapras, and Mt. Moon Magikarp).
- **Pokédex Wild Held Items (`[100%]` Display) (`engine/pokedex/pokedex_stats_page.asm`)**:
  - Updated `Pokedex_Get_Items` on page 4 (`P.4`) of the `STAT` tab to display a single **`[100%]`** row instead of separate `[23%]` and `[ 2%]` rows when both wild held item slots contain the same non-zero item (matching `LoadEnemyMon`'s 100% hold behavior in `engine/battle/core.asm`).
  - Reloaded `wBaseData` via `GetBaseData` for `wTempSpecies` before reading `wBaseItem1` and `wBaseItem2` so wild held items always reflect the currently viewed Pokémon when scrolling between species.
- **`PP UP` Renamed to `PP MAX` (`data/items/names.asm`, `data/items/descriptions.asm`, `data/text/std_text.asm`, `maps/*`)**:
  - Renamed the **`PP UP`** item display name to **`PP MAX`** (preserving the internal `PP_UP` constant for mart/save compatibility) and updated `PPUpDesc` to `"Maximizes PP of one move."` to match its single-use PP-maximizing behavior.
  - Updated hardcoded NPC dialogue, Bug-Catching Contest prize text, Radio Tower Lucky Number prize text, and Celadon Game Corner Prize Room menu strings from `PP UP` to `PP MAX`.


---

## Version 32 (Silver Mirror v1.2.2) - December 4, 2026
### Wild Held Item Drop Hotfix, Capture & Battle EXP Fix, New Pokédex Entry Page 2 & AREA Tab Fix
- **Wild Held Item Drop Crash Fix & Bag-Full Message (`engine/pokemon/health.asm`)**:
  - Replaced `StdBattleTextbox` with `BattleTextbox` in `DropWildMonHeldItem` so drop messages read directly from the active ROM bank instead of unmapping `health.asm` into `BANK(BattleText)`, and added the missing `done` terminator to `WildMonDroppedItemText` to prevent text parsing from falling through into `CheckNuggetPokerusOnBattleStart`.
  - Added a `.bag_full` branch (`WildMonDroppedItemBagFullText`) so knocking out a wild Pokémon holding an item displays `"The wild #MON dropped <ITEM>, but the BAG is full…"` when the corresponding pocket has no space instead of silently skipping the drop.
- **Battle EXP & Capture Double-Pass Hotfix (`engine/battle/core.asm`)**:
  - Removed the legacy double-pass `IsAnyMonHoldingExpShare` stat-halving and duplicate `GiveExperiencePoints` call inside `ApplyExperienceAfterEnemyCaught` (and its fallthrough from `UpdateBattleStateAndExperienceAfterEnemyFaint`).
  - Fixes a bug where defeating or catching a Pokémon while carrying an `EXP. SHARE` awarded double experience (200% to active battlers, 100% to benched/share holders) and risked corrupting `wEnemyMonBaseStats` or freezing after enemy faints.
- **New Pokédex Entry Page 2 Fix (`engine/pokedex/new_pokedex_entry.asm`)**:
  - Updated `NewPokedexEntry` to preserve `wTempSpecies` and set `wPokedexEntryType = DEXENTRY_LORE` and `wPokedexEntryPageNum = 1` before calling `DisplayDexEntry` on the second button press, fixing a bug where newly caught Pokémon skipped Page 2 (`P.2`) of their Pokédex entry before the nickname prompt.
- **Pokédex AREA Tab 10-Slot Encounter Rate Fix (`engine/pokedex/pokedex_area_page.asm`)**:
  - Updated `Add_encounter_percent_grass` from vanilla Crystal's 7-slot weights to Silver Mirror's 10-slot distribution (`20, 20, 15, 10, 10, 10, 5, 5, 4, 1`), fixing single-species locations like the Ruins of Alph Inner Chamber (Unown) summing to `103%` instead of `100%` and aligning all walking encounter percentages with their true route rates.

---

## Version 31 (Silver Mirror v1.2.2) - December 4, 2026
### Wild Battle HUD & Legacy Pokédex (`PICS` Overhaul, Unown Form Viewer & `EVO` Polish)
- **`PICS` Tab Side-by-Side Layout Redesign (`engine/pokedex/pokedex.asm`, `engine/gfx/cgb_layouts.asm`)**:
  - Reorganized the `PICS` tab from a stacked layout into a balanced side-by-side showcase with the front sprite on the left, Pokédex number (`No. ###`), footprint, and animated party mini-sprite in the center column, and the back sprite on the right, paired with a full-width species name, type, and **`FORMS`** banner framed by a horizontal divider bar underneath.
  - Added clean white tile backdrops (`$31` with BG Palette `1` in VRAM Bank `0`) behind the party mini-sprites on both **`PICS`** and **`EVO`**, and fixed a stray white tile between `EVO` and `PICS` on the bottom tab bar.
- **Interactive Unown `A`–`Z` Form Viewer & Caught Tracker (`engine/pokedex/pokedex.asm`, `engine/gfx/mon_icons.asm`, `engine/gfx/cgb_layouts.asm`)**:
  - Added an interactive form switcher on Unown's **`PICS`** tab (`(A) >` indicator on the divider bar): pressing **`A`** cycles smoothly through all 26 Unown forms (`UNOWN A` → `UNOWN Z` → `UNOWN A`), updating the front sprite, animated party mini-sprite, back sprite (`UnownPicPointers`), and `UNOWN [LETTER]` title simultaneously.
  - Added a centered `A–M` / `N–Z` tracker grid in the lower panel displaying captured Poké Ball icons (`$4f`) above every Unown form recorded in `wUnownDex`, while non-Unown species display **`NO OTHER FORMS`**.
- **Per-Form Wild Unown Captured Indicator**:
  - Updated `DrawEnemyHUDBorder` (`engine/battle/trainer_huds.asm`) so wild **Unown** encounters derive the opposing Unown's letter via `GetUnownLetter` and check `wUnownDex`, displaying the captured Poké Ball icon only if that specific form has been caught rather than checking species-wide capture status.
- **Pokédex Text Formatting**:
  - Replaced `#MON` control characters with explicit `POKéMON` text across `data/pokemon/dex_entries/*.asm` so Pokédex descriptions render cleanly alongside the Legacy Pokédex VRAM tilemap.

---

## Version 30 (Silver Mirror v1.2.2) - December 2, 2026
### Legacy Pokédex (`EVO`, `AREA`, `INFO`, & Tab Transition Polish)
- **`EVO` Tab Header & Sprite Cleanup**:
  - Added the **`EVOLUTION TREE`** two-line header inside the `EVO` sub-header bar to match the `AREA` page layout.
  - Cleared leftover `EVO` evolution mini-sprites and animations when switching to `AREA` or other tabs (`Area_Page` / `Pokedex_CleanupFromPics`).
- **Type Badges Across All Tabs**:
  - Enabled Pokémon type badge rendering (`DisplayDexMonType_CustomGFX`) on the **`STAT`**, **`MOVES`**, and **`AREA`** tabs to match `INFO`, `EVO`, and `PICS`.
- **Tab Transition & State Fixes**:
  - Restored `wTempSpecies`, `wCurSpecies`, and `wCurPartySpecies` after `Pokedex_DetailedArea` finishes scanning encounter rates so switching from `AREA` to `EVO` or `PICS` no longer overwrites the displayed species/type with the last encounter percentage ID.
  - Preserved `[wPokedexEntryType]` before `Pokedex_CleanupFromPics` in `Pokedex_Page` so switching from `EVO` or `PICS` to `INFO` opens on **Page 1 (`P.1`)** instead of Page 2 (`P.2`), and cleared leftover `MOVES` header text (`LVL-UP`) from the category box.
  - Removed redundant `Pokedex_DrawDexEntryScreenBG` and 4-frame `DelayFrames` stalls during tab transitions for faster switching out of `PICS` and across all Pokédex tabs.

---

## Version 29 (Silver Mirror v1.2.2) - December 2, 2026
### Legacy Pokédex (`STAT`, `EVO`, `AREA`, & List Polish)
- **`STAT` Tab Overhaul (4-Page Layout)**:
  - Added **Base Stat Total (`Base Total:`)** directly onto Page 1 (`P.1`) beneath the 6 base stats.
  - Moved **Wild Held Items** onto its own dedicated **Page 4 (`P.4`)**.
  - Fixed page wrap-around in `DexEntry_IncPageNum` so pressing **A** on the final page loops cleanly back to Page 1 (`P.1`) instead of incrementing into `P.5+`.
  - Added `GetBaseData` loading and `hBGMapMode` VBlank buffering in `DisplayDexMonStats` so stats update immediately when scrolling between species without mid-frame text flicker.
- **`EVO` Tab Clarity & Caught Indicators**:
  - Added caught Poké Ball icons next to each caught evolution stage on the `EVO` tab, aligned after the **`▶`** selection cursor to match the main Pokédex list layout.
  - Updated pure trade evolutions to display **`LINK CORD/TRADE`** to reflect both Link Cord usage and standard trading.
  - Expanded time-based friendship labels from `HAPPINESS D` / `HAPPINESS N` to full **`HAPPINESS DAY`** and **`HAPPINESS NIGHT`** text.
- **Main List Number Display & Tab Transition Fixes**:
  - Added **`No. ###`** display on the main Pokédex scrolling list and suppressed it inside entry tabs (`INFO`, `STAT`, `MOVES`, `AREA`, `EVO`, `PICS`) to prevent brief text flashing during page transitions.
  - Restored `wCurSpecies` and `wCurPartySpecies` after rendering `Evos_Page` so switching directly from `EVO` to `AREA` displays the selected Pokémon's wild locations properly instead of `NOT LOCATED`.
  - Preserved `AREA` tab compatibility across all Pokédex entries, including `MISSINGNO.`.
- **Viridian Mart Fixes**:
  - Restored and verified Viridian Mart shop/event fixes.

---

## Version 28 (Silver Mirror v1.2.2) - December 1, 2026
### 6-Tabbed Legacy Pokédex Overhaul
- **6-Tab Entry Interface (`engine/pokedex/*`, `gfx/pokedex/*`, `ram/wram.asm`)**:
  - Overhauled the Pokédex entry screen (inspired by *Pokémon Crystal Legacy*) into 6 navigable tabs (`INFO`, `STAT`, `MOVES`, `AREA`, `EVO`, `PICS`) using **Left / Right** to switch tabs and **Up / Down** to scroll.
- **`INFO` & `PICS` Tabs**:
  - Added **`SELECT ▶ SHINY`** palette toggling across all tabs, alongside a dual-sprite viewer (`PICS`) showing both front and back sprites, party mini icon, and cry playback.
- **`STAT` Tab**:
  - Displays complete base stats (`HP`, `ATK`, `DEF`, `SPA`, `SPD`, `SPE`), base stat total, and wild held item drop rates (`[23%]` common / `[2%]` rare).
- **`MOVES` Tab**:
  - Scrollable learnset viewer displaying level-up moves (with exact levels), TM/HM compatibility, and egg moves.
- **`AREA` & `EVO` Tabs**:
  - Upgraded encounter locator with Morning / Day / Night encounter percentages scaled to difficulty mode (`AREA`) and full pre-evolution/evolution trees with required levels, stones, items, and special conditions (`EVO`).

---

## Version 27 (Silver Mirror v1.2.2) - November 28, 2026
### Base Sync & Documentation Split
- **Upstream Base Merge**:
  - Synced fork with upstream **Silver Mirror v1.2.2** (`SM_GAME_VERSION`).
- **Documentation Split**:
  - Split project documentation into `README_MOD.md` (player feature guide and patching instructions) and `CHANGELOG_MOD.md` (full version history).

---

## Version 26 (Silver Mirror v1.2.1) - November 28, 2026
### Title Screen Version Display
- **Title Screen Mod Version (`engine/menus/intro_menu.asm`, `data/version.asm`)**:
  - Added custom `MOD V##` version text rendering on the title screen alongside the upstream Silver Mirror version number.

---

## Version 25 (Silver Mirror v1.2.1) - November 27, 2026
### Build Automation & Upstream Versioning
- **Makefile Version Commands (`Makefile`)**:
  - Added `make bump`, `make ver V=##`, and `make upstream U=X.X.X` targets to automate updating `GAME_VERSION` and `SM_GAME_VERSION` in `data/version.asm`.

---

## Version 24 (Silver Mirror v1.2.1) - November 26, 2026
### Build & Release Tooling
- **Automated Release Packaging (`Makefile`)**:
  - Added `make release` target to build `silvermirror.gbc` and generate ready-to-distribute `.bps` patches automatically.

---

## Version 23 (Silver Mirror v1.2.1) - November 24, 2026
### Safari Zone Step Counter Fix
- **Safari Zone Step Display (`engine/events/safari_game.asm`)**:
  - Fixed Safari Zone step counter formatting and HUD display consistency.

---

## Version 22 (Silver Mirror v1.2.1) - November 23, 2026
### Pokégear & Map QoL
- **Town Map Fly Cursor (`engine/pokegear/town_map.asm`)**:
  - Improved Fly destination cursor navigation and landmark name display.

---

## Version 21 (Silver Mirror v1.2.1) - November 22, 2026
### Battle UI Polish
- **Battle HUD & Move Info (`engine/battle/core.asm`)**:
  - Polished battle move type/category indicators and status icon alignment.

---

## Version 20 (Silver Mirror v1.2.1) - November 21, 2026
### Key Item Quick-Register (`SELECT` Menu)
- **Multi-Item `SELECT` Registration (`engine/items/pack.asm`, `ram/wram.asm`)**:
  - Expanded key item registration to support cycling/selecting multiple registered key items via `SELECT` in the overworld.

---

## Version 19 (Silver Mirror v1.2.1) - November 19, 2026
### Field Move & HM QoL
- **Streamlined Field Moves (`engine/events/overworld.asm`)**:
  - Added fast field move activation when interacting with Cut trees, Surf water, Strength boulders, and Rock Smash rocks if a party Pokémon knows the move.

---

## Version 18 (Silver Mirror v1.2.1) - November 17, 2026
### Repel Reuse Prompt
- **Auto-Repel Prompt (`engine/events/repel.asm`)**:
  - Added prompt to immediately use another Repel from the bag when the active Repel wears off.

---

## Version 17 (Silver Mirror v1.2.1) - November 15, 2026
### Exp. Share & Level Cap Polish
- **Party Exp. Share Improvements (`engine/battle/core.asm`)**:
  - Refined Exp. Share distribution messages and level-cap behavior.

---

## Version 16 (Silver Mirror v1.2.1) - November 13, 2026
### Documentation & Feature Overview
- **Mod Documentation (`README_MOD.md`)**:
  - Added comprehensive feature list and player setup guide for Silver Mirror Mikeagan Edition.

---

## Version 15 (Silver Mirror v1.2.1) - November 11, 2026
### Move Tutor & Reminder QoL
- **Move Relearner Access (`maps/BlackthornCity.asm`)**:
  - Simplified Move Relearner payment and move selection interface.

---

## Version 14 (Silver Mirror v1.2.1) - November 9, 2026
### Mart & Shop Improvements
- **Expanded Poké Mart Inventories (`data/items/marts.asm`)**:
  - Updated regional Poké Mart stock and badge-gated item availability.

---

## Version 13 (Silver Mirror v1.2.1) - November 7, 2026
### Save File Space Optimization
- **WRAM & SRAM Cleanup (`ram/wram.asm`, `ram/sram.asm`)**:
  - Freed unused save block bytes to safely store new mod flags and registered key item slots.

---

## Version 12 (Silver Mirror v1.2.1) - November 5, 2026
### Running Shoes Toggle
- **Indoor & Auto-Run Support (`engine/overworld/player_movement.asm`)**:
  - Enabled Running Shoes indoors and added B-button toggle behavior.

---

## Version 11 (Silver Mirror v1.2.1) - November 3, 2026
### Daycare & Breeding QoL
- **Daycare Egg & Stat Checks (`engine/events/daycare.asm`)**:
  - Improved Daycare Man dialogue and Egg readiness notifications.

---

## Version 10 (Silver Mirror v1.2.1) - November 1, 2026
### PC Box Management
- **Faster PC Box Switching (`engine/pokemon/bills_pc.asm`)**:
  - Reduced PC box save prompts and streamlined deposit/withdraw navigation.

---

## Version 9 (Silver Mirror v1.2.1) - October 30, 2026
### Evolution Item & Trade Evolution Adjustments
- **Link Cord & Trade Evolutions (`data/pokemon/evos_attacks.asm`)**:
  - Added Link Cord support for trade-only evolutions alongside standard link trading.

---

## Version 8 (Silver Mirror v1.2.1) - October 28, 2026
### Wild Encounter & Swarm Tweaks
- **Encounter Table Adjustments (`data/wild/*`)**:
  - Balanced regional encounter rates and swarm availability.

---

## Version 7 (Silver Mirror v1.2.1) - October 26, 2026
### Trainer & Gym Rematch Polish
- **Rematch Availability (`engine/phone/*`)**:
  - Made trainer rematches easier to trigger via Pokégear calls.

---

## Version 6 (Silver Mirror v1.2.1) - October 24, 2026
### Bug-Catching Contest QoL
- **Contest Timer & Scoring (`engine/events/bug_contest/*`)**:
  - Improved Bug-Catching Contest status checks and prize handling.

---

## Version 5 (Silver Mirror v1.2.1) - October 22, 2026
### Item Bag Sorting & Stack Limits
- **Bag Capacity & Organization (`engine/items/pack.asm`)**:
  - Increased item pocket usability and cleaned up item descriptions.

---

## Version 4 (Silver Mirror v1.2.1) - October 20, 2026
### Text Speed & Menu Responsiveness
- **Instant Text & Faster Menus (`engine/gfx/text_box.asm`)**:
  - Added faster text rendering option and snappier menu transitions.

---

## Version 3 (Silver Mirror v1.2.1) - October 18, 2026
### Starter & Gift Pokémon Adjustments
- **Gift Pokémon IV/Shiny Checks (`engine/events/give_poke.asm`)**:
  - Polished starter and gift Pokémon generation routines.

---

## Version 2 (Silver Mirror v1.2.1) - October 16, 2026
### Initial Balance & Encounter Tweaks
- **Early-Game Pacing (`data/wild/johto_grass.asm`)**:
  - Adjusted early Johto route wild Pokémon variety.

---

## Version 1 (Silver Mirror v1.2.1) - October 15, 2026
### Initial Mod Setup
- **Fork Initialization (`data/version.asm`, `Makefile`)**:
  - Initialized Silver Mirror Mikeagan Edition fork with custom build configuration and version tracking.
