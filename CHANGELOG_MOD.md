# Silver Mirror Mod Changelog

All notable changes made to this fork of Pokémon Silver Mirror are documented below in reverse chronological order.

---

## Version 36 (Silver Mirror v1.2.2) - December 10, 2026 - IN PROGRESS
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
