# Pokémon Silver Mirror — Custom Mod (Mikeagan)
**Base Version:** SM 1.2.2 | **Mod Version:** 36

A custom fork of *Pokémon Silver Mirror* adding quality-of-life improvements, a 6-tabbed Legacy Pokédex encyclopedia, rebalanced Poké Balls and shops, expanded learnsets, training tools, and new NPC utilities. For a version-by-version release history, see [CHANGELOG_MOD.md](CHANGELOG_MOD.md).

---

## Legacy Pokédex (`INFO` | `STAT` | `MOVES` | `AREA` | `EVO` | `PICS`) — Updated in Version 34
- **Main List**: Displays **`No. ###`** for the currently highlighted Pokémon alongside caught status indicators.
- **`INFO`**: Displays species category, height, weight, and Pokédex entry lore across both `P.1` and `P.2` (including during new-catch Pokédex registration).
- **`STAT`**: 4-page stat breakdown cycling cleanly from `P.1` to `P.4`:
  - **Page 1**: Base Stats (`HP`, `SPE`, `ATK`, `DEF`, `SPA`, `SPD`) and **Base Stat Total (`Base Total:`)**.
  - **Page 2**: Catch Rate, EXP Yield, Growth Rate.
  - **Page 3**: Egg Cycles, Egg Groups, and Gender Ratio.
  - **Page 4**: Wild Held Items (`[23%]` common / `[ 2%]` rare, or `[100%]` when both item slots match) and Height/Weight.
- **`MOVES`**: Lists Level-Up, Egg, and TM/Move Tutor compatibility.
- **`AREA` & Interactive Nest Map (`START ► MAP`)**: Dynamically switches between Classic (Gen 1) and Gen 2 encounter tables based on active game mode, displaying complete encounter locations and Day (`☀`) / Night (`☾`) percentages across Johto/Kanto Grass, Swarms, Post-E4 Swarms, Surfing, Fishing (**`OLD ROD`**, **`GOOD ROD`**, and **`SUPER ROD`** / **`SUPER ROD 2`** by route/city), Common/Rare Headbutt Trees, Rock Smash, Bug-Catching Contest, **Safari Zone (Areas 1–4)**, **All 4 Roamers** (`Raikou`, `Entei`, `Suicune`, `Mew` when active), Game Corner Prizes, NPC Trades, Special/Event Encounters (gated by event flags, including Mew at Vermilion Port prior to roaming), and Gift Pokémon. Pressing **`START`** on any Pokédex tab opens the Johto/Kanto Nest Map with a solid player marker, blinking category-specific nest icons (Grass/Cave, Surfing, and Fishing Rod), **`START`** cycling across **`GRASS OR CAVE`**, **`SURFING`**, **`OLD ROD`**, **`GOOD ROD`**, and **`SUPER ROD`**, and **`SELECT`** filtering active nests by **All (`☀☾`)**, **Day (`☀`)**, or **Night (`☾`)**.
- **`EVO`**: Displays the **`EVOLUTION TREE`** header and full evolution chains with animated party mini-sprites framed on crisp white backdrops, a **`▶`** selection cursor marking the current species, caught Poké Ball icons next to each caught evolution stage, and clear requirements (`LINK CORD/TRADE`, `HAPPINESS DAY`, `HAPPINESS NIGHT`, usable/held evolution items, and location-based evolutions).
- **`PICS`**: Side-by-side showcase featuring the front sprite, centered Pokédex number (`No. ###`), footprint, framed animated party mini-sprite, and back sprite across the top row, above a full-width species name, type, and **`FORMS`** banner (`SELECT ► SHINY` with Pokémon cry playback and `START ► MAP` supported across all 6 tabs). For - **Unown**, pressing **`A`** cycles smoothly in-place through all 26 forms (`UNOWN A`–`Z`) across the front sprite, mini-sprite, and back sprite while displaying a centered `A–M` / `N–Z` caught tracker with Poké Ball icons above every captured letter (`wUnownDex`), defaulting safely to **Unown Form A** (`UNOWN_A`) even before Unown is encountered in the wild; all other species display **`NO OTHER FORMS`**.

---

## Quality of Life & Controls
- **2-Page Options Menu & Early Gen 2 Evos Toggle**: Expanded the Options screen to two pages (`PAGE 1/2` and `PAGE 2/2`), moving **`EXP Boost`** to Page 2 alongside a new **`Early Gen 2 Evos`** toggle (`ON` / `OFF`) that lets Gen 1 Mode players evolve Pokémon into Gen 2+ stages before the Elite Four (automatically locked and annotated as `(GEN 2 MODE):ON` or `(POST-E4):ON` once unlocked).
- **EXP Boost Option**: Added an **EXP Boost (`ON` / `OFF`)** toggle on Page 2 of the in-game Options menu that doubles all battle experience points earned when active.
- **Save Format Version Marker (`wSaveFormatVersion`)**: Embedded a save version marker inside `wOptions2` padding (preserving save struct sizes) so Version 36 saves can be seamlessly migrated to the upcoming modern EV/IV system.
- **Per-Form Wild Unown Captured Indicator**: During wild **Unown** encounters, the enemy HUD captured Poké Ball icon checks `wUnownDex` for that specific Unown letter (`A`–`Z`) rather than species-wide capture status, showing at a glance whether that form has already been caught.
- **Dual Registered Key Items**: Assign two key items simultaneously from the Pack menu—**Tap `SELECT`** (`TAP.SEL`) to use the primary item, or **Hold `SELECT`** (`HOLD.SEL`) to use the secondary item. Selecting the same slot again unregisters the item.
- **Upgraded Itemfinder**: When detecting a hidden item nearby, the player automatically turns toward the item's direction (and spins in place twice when standing directly on top of it).
- **In-Game Version Display & Save Screen Layout**: Displays the current base and mod versions (`S.MIRROR:1.2.2` / `MIKEAGAN:##` on the Main Menu and Save confirmation prompt, and `M.##` on the Title Screen, where `##` is the current mod version), alongside a tightened Save/Continue status box (`PLAYER`, `BADGES`, `#DEX`, `TIME`) and repositioned `YES / NO` window so the overworld sprite and clock remain unobstructed.
- **Summary Screen Happiness Display**: The Pokémon summary screen displays a heart icon alongside the Pokémon's exact friendship value out of **`/255`**.
- **Full 50-Contact Pokégear Phone**: Expanded Pokégear storage capacity to **50** phone numbers so every contact in the game can be registered without deleting existing entries.
- **5x Berry & Apricorn Yields**: Increased fruit/apricorn tree harvests across Johto and Kanto to **5** items per tree.
- **Pokémon Center Healing**: The player automatically turns downward away from Nurse Joy after healing.

---

## Experience, Items & Training
- **Unsplit Active Battle EXP**: Active battle participants always receive **100% unsplit EXP**, even when multiple Pokémon participate or when **EXP. SHARE** / **EXP. ALL** is active.
- **EXP. SHARE & EXP. ALL Redistribution**:
  - **EXP. SHARE**: Gifted by the Gentleman in **Mt. Moon Pokémon Center 1F** after purchasing the ¥500 Magikarp (grants **50% EXP** to the holder).
  - **EXP. ALL**: Toggleable key item awarded by Professor Oak's Aide at **Route 2 Gate** (grants **50% EXP** to all benched party members when toggled `ON`).
- **Booster Chip (`¥980`)**: Available on **Celadon Dept. Store 5F** (`MartVitamins1`). Grants any non-traded Pokémon a permanent **1.5x traded EXP boost** without trade obedience penalties, marked by an upward triangle (**`▲`**) next to `EXP.POINTS` on the summary screen.
- **Vitamins (`¥980`)**: Raised the Stat EXP cap per stat from **100** to **200** and doubled the gain per vitamin from **+10** to **+20**.
- **PP MAX (`¥980`)**: Renamed from **PP UP** to match its upgraded effect—instantly maximizes a selected move's PP (applying all 3 PP Ups) in a single use.
- **Pokérus Battle Trigger**: Non-Egg party Pokémon holding a **Nugget** have a **~10% chance** of contracting active Pokérus upon entering battle (preserving existing Pokérus or Booster Chip flags).
- **Wild Held Item Drops**: Defeated wild Pokémon automatically drop their held item directly into the appropriate Bag pocket (Items, Balls, or Berries), or notify you if the pocket is full.
- **Starter Held Items**: All six starter Pokémon in Oak's Lab come holding an **Oran Berry**.
- **Capture & Faint EXP Consistency**: Fixed `ApplyExperienceAfterEnemyCaught` so capturing or defeating wild Pokémon while holding an `EXP. SHARE` cleanly awards single-pass experience without double-counting or corrupting enemy stat buffers.

---

## Custom Poké Ball Multipliers & Mechanics
- **Catch Formula & PC Storage Fixes**: Fixed the High-HP (>341 Max HP) integer overflow bug in the capture formula and resolved a fallthrough bug when sending caught Pokémon to Bill's PC.
- **Standard & Special Poké Balls**:
  - **Poké Ball (`¥20`)**: `1x` catch rate.
  - **Great Ball (`¥60`)**: Increased from `1.5x` to **`2x`** catch rate.
  - **Ultra Ball (`¥120`)**: Increased from `2x` to **`4x`** catch rate.
  - **Safari & Park Balls**: Increased to **`8x`** catch rate.
- **Kurt's Custom Apricorn Balls (`¥1,000` each)**: Each ball provides an **`8x` catch rate** on matching target types and sets the captured Pokémon's base friendship to **200** (both in party and PC storage):
  - **Heavy Ball**: `8x` on **Ground**, **Rock**, and **Steel** types.
  - **Level Ball**: `8x` on **Flying** and **Ice** types.
  - **Net Ball**: `8x` on **Water** and **Bug** types.
  - **Fast Ball**: `8x` on **Electric** and **Fighting** types.
  - **Friend Ball**: `8x` on **Grass** and **Normal** types.
  - **Dusk Ball**: `8x` on **Dark**, **Ghost**, and **Poison** types.
  - **Love Ball**: `8x` on **Dragon**, **Fire**, and **Psychic** types.

---

## Shops & Prize Rebalances
- **General Item Price Reductions**: Lowered standard prices on **Poké Balls** (`¥20`/`¥60`/`¥120`), **Vitamins** (`¥980`), **PP MAX** (`¥980`), and **Rare Candy** (`¥480`).
- **New 8-Badge Mart Tiers**: Added top-tier Poké Ball (`MART_BALLS_SEVEN`) and Medicine (`MART_MED_EIGHT`) tiers across Johto and Kanto Poké Marts and Dept. Stores, making **Master Ball**, **Max Revive**, and **Full Restore** purchasable after earning **8 badges**.
- **Celadon Dept. Store 4F (`MartEvolution1`)**: Expanded to stock 11 items including **Fire**, **Thunder**, **Water**, **Leaf**, **Sun**, **Moon**, and **Dusk Stones**, plus **Metal Coat**, **Dragon Scale**, and **Linking Cord**.
- **Goldenrod Underground Bargain Shop**: Shifted schedule from morning-only on select days to **every night (`NITE`) across all 7 days of the week**.
- **Buena's Password Prizes**: Reduced prize costs to **1 point** (**Ultra Ball**, **Full Restore**, **Rare Candy**) and **2 points** (**PP MAX** and all **Vitamins**).

---

## Pokémon & Move Changes
- **Stone Evolution Level-Up Movesets**: Added complete post-evolution level-up learnsets to **Raichu**, **Nidoqueen**, **Nidoking**, **Clefable**, **Ninetales**, **Wigglytuff**, **Vileplume**, **Arcanine**, **Poliwrath**, **Victreebel**, **Cloyster**, **Exeggutor**, **Starmie**, **Bellossom**, and **Honchkrow**.
- **Caterpie, Weedle & Butterfree**: Lowered **Bug Bite** learnset level to **9** on Caterpie and Weedle, and added **Bug Bite** at level **28** to Butterfree.
- **Abra**: Added **Kinesis** at level **8** and **Disable** at level **10**.
- **Magikarp & Gyarados**: Updated Magikarp's learnset to **Splash** (Lv. 1), **Flail** (Lv. 5), **Tackle** (Lv. 10), **Water Gun** (Lv. 15), and **Bounce** (Lv. 19) with **Water Gun** TM compatibility, and added **Bounce** (Lv. 50) to Gyarados.

---

## World, NPCs & Events
- **Oak's Lab Aide (Pallet Town)**: Evaluates party Pokémon genetics and offers to reroll any DV under `10` up to `10–15` in exchange for **1 Silver Leaf**, or maximize all DVs to `15` (Shiny + Female if able, Dark Hidden Power) for Pokémon that already have solid stats in exchange for **1 Gold Leaf** *(both leaves can be found by using Headbutt on trees)*.
- **Oak's Lab Pokédex Aide (Pallet Town)**: Once you obtain the Pokédex, offers to register all **252 Pokémon** as seen so you can browse full Pokédex data and encounter locations right away, stopping the prompt once all 252 entries are registered.
- **Mr. Psychic (Saffron City)**: Evaluates any party Pokémon across three screens: **DVs**, **Stat EXP** (all 5 stats out of `65535`), and **Hidden Power type**.
- **Fighting Dojo (Saffron City)**: Both **Hitmonlee** and **Hitmonchan** can be claimed after defeating the Karate Master, and winning the post-rematch battle awards a **Lv. 30 Hitmontop**.
- **Silph Co. 11F**: The President rewards **5 Master Balls** (up from 1).
- **Lavender Mart**: Added a Cooltrainer dialogue hint pointing to the **Nugget** Pokérus secret.
- **Celadon Cafe**: Added a hidden **Leftovers** pickup.
- **Mt. Moon Pokémon Center 1F**: Added a readable Team Rocket newspaper on the table.

---

## Planned Features
- **Modern EVs (`0–255`), 6-Stat IVs (`0–31`) & Decoupled Shiny/Gender**: Overhaul the 12-byte stat block (without changing struct sizes) to replace Stat EXP and DVs with 6 independent `0–255` EVs (`floor((EV + 1) / 4)` for up to **+64** per stat at Lv. 100 with no total EV cap), 6 independent `0–31` IVs, and independent Shiny/Gender flags—complete with one-time automatic save migration from Version 36 saves.
- **Natures, Ability Slots & Independent Unown Forms**: Reserve personality bits in the updated struct to support 25 Natures (`+10%` / `-10%` stat modifiers), Ability slots (`Ability 1`, `Ability 2`, and `Hidden Ability`), and Unown form tracking (`A–Z`) decoupled from IVs.

---

## Future Ideas
- **Summary Screen IVs / EVs Toggle**: Press `START` on the Pokémon summary screen to cycle between Current Stats, IVs, and EVs in the party menu.
- **Fast Berry & Apricorn Respawns**: Remove the midnight daily reset lock so trees replenish dynamically.
- **Faster Egg Hatching**: Implement a held-item or ability-based bonus alongside a Day-Care Man dialogue option to check remaining Egg cycles and reduce steps by half.
