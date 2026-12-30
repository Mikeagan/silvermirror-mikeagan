# Pokémon Silver Mirror — Custom Mod (Mikeagan)
**Base Version:** SM 1.2.2 | **Mod Version:** 42

A custom fork of *Pokémon Silver Mirror* adding modern 6-stat EVs (`0–255`), 6-stat IVs (`0–31`), 25 Natures, decoupled Shiny/Gender/Hidden Power/Unown genetics, a 6-tabbed Legacy Pokédex encyclopedia, rebalanced Poké Balls and shops, expanded learnsets, training tools, and new NPC utilities. For a version-by-version release history, see [CHANGELOG_MOD.md](CHANGELOG_MOD.md).

---

## Modern EVs, 6-Stat IVs, Natures & Decoupled Genetics — Added in Version 37
- **6 Independent Effort Values (`0–255` per stat, uncapped total)**: Replaced Gen 2 Stat EXP with 6 independent 1-byte EVs (`HP`, `ATK`, `DEF`, `SPEED`, `SP.ATK`, `SP.DEF`) capped at **`255`** per stat with no global total cap, granting `floor((EV + 1) / 4)` for up to **`+64` bonus stat points** per stat at Level 100. Defeated Pokémon award authentic **Gen 3+ EV yields (`1` to `3` total EVs)** in their specific yield stat(s) via a per-species lookup table (doubled when infected with active Pokérus).
- **6 Independent Individual Values (`0–31` per stat)**: Replaced packed 4-bit DVs with 6 independent 5-bit IVs (`0–31`) packed across 4 bytes without changing party or PC box struct sizes, including native 4-byte trainer class and custom party IV spreads (`TRAINERTYPE_IVS`) with explicit gender and shiny flags.
- **25 Natures & Personality Byte**: Added full 25-Nature stat modifiers (`+10%` boosted stat / `-10%` hindered stat on non-HP stats) stored in `MON_PERSONALITY` and customizable anytime via the **Nature Guru** in **Lavender Town** for **1 Gold Leaf** or **1 Silver Leaf**.
- **Decoupled Shiny, Gender, Hidden Power & Unown Forms**:
  - **Shiny (`1 in 256` base / `~1 in 64` swarms)**: Stored independently in bit 7 of `MON_IVS + 3`, raising base shiny odds across wild encounters, gifts, starters, eggs, stationary encounters, and roamers to **1 in 256** (`~1 in 64` on active swarm species) while allowing shiny Pokémon of any gender and any IV spread (including full `31`s).
  - **Gender**: Stored independently in bit 6 of `MON_IVS + 3` alongside species gender ratio rules.
  - **Hidden Power (Fixed 60 Base Power)**: Calculated from the least significant bits of all 6 IVs (`floor((bits * 15) / 63) + 1`, skipping Normal) at a consistent **60** base power.
  - **Independent Unown Forms**: Stored in `MON_SPARE` (`A`–`Z`) so Unown forms no longer depend on IVs.
- **Automatic Save Migration (`V36` → `V37`)**: Loading a Version 36 (or earlier) save automatically detects legacy saves on both primary and backup loads, converts all Pokémon across the Party, Daycare (including waiting Daycare eggs), Bug-Catching Contest, and PC Storage Boxes (`sNewBoxMons1` & `sNewBoxMons2`, recalculating New Box System integrity checksums so stored Pokémon never turn into Bad Eggs) from legacy Stat EXP + DVs into modern EVs (`ceil(sqrt(StatExp))`), IVs (`HP/ATK/DEF/SPD` doubled, `SP.ATK = Spc + Atk`, `SP.DEF = Spc + Def`), Natures, Shiny/Gender flags, and Unown forms, repairs any unhatched legacy eggs with all-zero IVs (`RepairZeroEggIVs`), safely recalculates/clamps party HP, and updates the save file seamlessly.

---

## Legacy Pokédex (`INFO` | `STAT` | `MOVES` | `AREA` | `EVO` | `PICS`) — Updated in Version 34
- **Main List**: Displays **`No. ###`** for the currently highlighted Pokémon alongside caught status indicators.
- **`INFO`**: Displays species category, height, weight, and Pokédex entry lore across both `P.1` and `P.2` (including during new-catch Pokédex registration).
- **`STAT`**: 5-page stat breakdown cycling cleanly from `P.1` to `P.5`:
  - **Page 1**: Base Stats (`HP`, `SPE`, `ATK`, `DEF`, `SPA`, `SPD`) and **Base Stat Total (`Base Total:`)**.
  - **Page 2**: Authentic **Gen 3+ EV Yields** (`HP`, `ATK`, `SP.ATK`, `SPEED`, `DEF`, `SP.DEF`) and **Catch Rate**.
  - **Page 3**: Growth Rate, EXP Yield, Height, and Weight.
  - **Page 4**: Egg Cycles, Egg Groups, and Gender Ratio.
  - **Page 5**: Wild Held Items displaying all three slots (`[100%]`, `[ 45%]`, and `[  5%]`).
- **`MOVES`**: Lists Level-Up, Egg, and TM/Move Tutor compatibility.
- **`AREA` & Interactive Nest Map (`START ► MAP`)**: Dynamically switches between Classic (Gen 1) and Gen 2 encounter tables based on active game mode, displaying complete encounter locations and Day (`☀`) / Night (`☾`) percentages across Johto/Kanto Grass, Swarms, Post-E4 Swarms, Surfing, Fishing (**`OLD ROD`**, **`GOOD ROD`**, and **`SUPER ROD`** / **`SUPER ROD 2`** by route/city), Common/Rare Headbutt Trees, Rock Smash, Bug-Catching Contest, **Safari Zone (Areas 1–4)**, **All 4 Roamers** (`Raikou`, `Entei`, `Suicune`, `Mew` when active), Game Corner Prizes, NPC Trades, Special/Event Encounters (gated by event flags, including Mew at Vermilion Port prior to roaming), and Gift Pokémon. Pressing **`START`** on any Pokédex tab opens the Johto/Kanto Nest Map with a solid player marker, blinking category-specific nest icons (Grass/Cave, Surfing, and Fishing Rod), **`START`** cycling across **`GRASS OR CAVE`**, **`SURFING`**, **`OLD ROD`**, **`GOOD ROD`**, and **`SUPER ROD`**, and **`SELECT`** filtering active nests by **All (`☀☾`)**, **Day (`☀`)**, or **Night (`☾`)**.
- **`EVO`**: Displays the **`EVOLUTION TREE`** header and full evolution chains with animated party mini-sprites framed on crisp white backdrops, a **`▶`** selection cursor marking the current species, caught Poké Ball icons next to each caught evolution stage, and clear requirements (`LINK CORD/TRADE`, `HAPPINESS DAY`, `HAPPINESS NIGHT`, usable/held evolution items, and location-based evolutions).
- **`PICS`**: Side-by-side showcase featuring the front sprite, centered Pokédex number (`No. ###`), footprint, framed animated party mini-sprite, and back sprite across the top row, above a full-width species name, type, and **`FORMS`** banner (`SELECT ► SHINY` with Pokémon cry playback and `START ► MAP` supported across all 6 tabs). For **Unown**, pressing **`A`** cycles smoothly in-place through all 26 forms (`UNOWN A`–`Z`) across the front sprite, mini-sprite, and back sprite while displaying a centered `A–M` / `N–Z` caught tracker with Poké Ball icons above every captured letter (`wUnownDex`), defaulting safely to **Unown Form A** (`UNOWN_A`) even before Unown is encountered in the wild; all other species display **`NO OTHER FORMS`**.

---

## Quality of Life & Controls
- **4-Tier `Trainer EVs` Scaling (`NORMAL`, `CASUAL`, `TOUGH`, & `BRUTAL`)**: Configure enemy trainer Effort Values anytime from Page 1 of the Options menu with a live badge-scaled EV preview—**`NORMAL`** (`0` EVs), **`CASUAL`** (`5 × badges`, up to `80` EVs), **`TOUGH`** (`10 × badges`, up to `160` EVs), and **`BRUTAL`** (`15 × (badges + 1)`, starting at `15` EVs and reaching `255` EVs at 16 badges).
- **2-Page Options Menu (`Early Gen 2 Evos`, `EXP Boost`, `Fast Hatch`, `Nicknames`, `Cheap Items`, & `Infinite Repel`)**: Expanded the Options screen to two pages with the **`PAGE 1/2 (NEXT)`** / **`PAGE 2/2 (PREV)`** switcher on the top row, featuring **`EXP Boost`** (`ON` / `OFF`, granting **+50% (`1.5x`)** battle experience points), **`Early Gen 2 Evos`** (`ON` / `OFF`, automatically locked as `(GEN 2 MODE):ON` or `(POST-E4):ON` once unlocked), **`Fast Hatch`** (`ON` / `OFF`, reducing egg hatch time to a single 256-step cycle when enabled), **`Nicknames`** (`ON` / `OFF`, automatically skipping nickname prompts when catching, receiving, or hatching Pokémon when set to `OFF`), **`Cheap Items`** (`ON` / `OFF`, reducing all Poké Mart, Bargain Shop, Rooftop Sale, and Game Corner Coin prices by **10x** when toggled `ON`), and **`Infinite Repel`** (`ON` / `OFF`, continuously blocking lower-level wild encounters without consuming Repel items from the Bag when toggled `ON`).
- **Emulator-Friendly Daily Mystery Gift (`MYSTERY GIFT` on Load Screen & Page 2 Options)**: Available on the Main/Load Menu without IR hardware—selecting **`MYSTERY GIFT`** rolls **5 weighted random items** (Berries, Poké Balls & Apricorn Balls, Vitamins & PP MAX, Recovery items, and rare Valuables/Held/Jackpot items), previews **`PICK UP ITEMS:`** in the `PRESENT` box, and queues them for single-confirmation batch pickup from the **Delivery Man** in any Kanto (`(12, 1)`) or Johto (`(8, 1)`) Pokémon Center 1F. Includes a **`Mystery Gift` (`ONCE` / `INFINITE`)** toggle on Page 2 of the Options menu (`ONCE` by default; `INFINITE` removes the daily limit and lets the Delivery Man save and soft-reset for another roll).
- **Save Format Version Marker (`wSaveFormatVersion`)**: Embedded a save version marker inside `wOptions2` padding (`SAVE_FORMAT_V36_LEGACY` = `1`, `SAVE_FORMAT_MODERN_STATS` = `2`) to automatically migrate Version 36 saves into Version 37's modern EV/IV format on load.
- **Per-Form Wild Unown Captured Indicator**: During wild **Unown** encounters, the enemy HUD captured Poké Ball icon checks `wUnownDex` for that specific Unown letter (`A`–`Z`) rather than species-wide capture status, showing at a glance whether that form has already been caught.
- **Dual Registered Key Items**: Assign two key items simultaneously from the Pack menu—**Tap `SELECT`** (`TAP.SEL`) to use the primary item, or **Hold `SELECT`** (`HOLD.SEL`) to use the secondary item. Selecting the same slot again unregisters the item.
- **Upgraded Itemfinder**: When detecting a hidden item nearby, the player automatically turns toward the item's direction (and spins in place twice when standing directly on top of it).
- **In-Game Version Display & Save Screen Layout**: Displays the current base and mod versions (`S.MIRROR:1.2.2` / `MIKEAGAN:##` on the Main Menu and Save confirmation prompt, and `M.##` on the Title Screen, where `##` is the current mod version), alongside a tightened Save/Continue status box (`PLAYER`, `BADGES`, `#DEX`, `TIME`) and repositioned `YES / NO` window so the overworld sprite and clock remain unobstructed.
- **Start Menu Clock & Time-of-Day Display**: When **Menu Clock** is enabled in Options, the Start Menu top-left clock window displays both the current time and the active time of day (**`MORNING`**, **`DAY`**, **`EVENING`**, or **`NIGHT`**) directly underneath.
- **4-Page Pokémon Summary Screen (`Pink` | `Green` | `Blue` | `Teal`)**: Added a dedicated 4th summary screen page (styled in mint teal with high-contrast crimson **`♀`** and royal blue **`♂`** gender icons) and reorganized the layout—the **Blue Page** displays current calculated stats (`HP`, `ATTACK`, `DEFENCE`, `SP.ATK`, `SP.DEF`, `SPEED`), all **6 IVs (`0–31`)**, all **6 EVs (`0–255`)**, and **Hidden Power** with a colored type badge, while the **Teal Page** displays **`IDNo.`**, **`OT/`** (with trainer gender), **`HAPPINESS: ###/255`**, and **`NATURE`** alongside its **`+10% / -10%`** stat modifiers (or **`NEUTRAL`**). A **pink heart icon (`♥`)** appears next to the Pokémon's nickname across all 4 tabs once friendship reaches **`220+`** (ready for friendship evolution).
- **Full 50-Contact Pokégear Phone**: Expanded Pokégear storage capacity to **50** phone numbers so every contact in the game can be registered without deleting existing entries.
- **5x Berry & Apricorn Yields**: Increased fruit/apricorn tree harvests across Johto and Kanto to **5** items per tree.
- **Pokémon Center Healing**: The player automatically turns downward away from Nurse Joy after healing.

---

## Experience, Items & Training
- **Unsplit Active Battle EXP**: Active battle participants always receive **100% unsplit EXP**, even when multiple Pokémon participate or when **EXP. SHARE** / **EXP. ALL** is active.
- **EXP. SHARE & EXP. ALL Redistribution**:
  - **EXP. SHARE**: Gifted by the Gentleman in **Mt. Moon Pokémon Center 1F** after purchasing the ¥500 Magikarp (grants **50% EXP** to the holder).
  - **EXP. ALL**: Toggleable key item awarded by Professor Oak's Aide at **Route 2 Gate** (grants **50% EXP** to all benched party members when toggled `ON`).
- **Booster Chip (`¥9800`)**: Available on **Celadon Dept. Store 5F** (`MartVitamins1`). Grants any non-traded Pokémon a permanent **1.5x traded EXP boost** without trade obedience penalties, marked by an upward triangle (**`▲`**) next to `EXP.POINTS` on the summary screen.
- **All 6 Vitamins Including Zinc (`¥9800`)**: Added **Zinc** (`+10` Special Defense EVs) alongside **HP Up**, **Protein**, **Iron**, **Carbos**, and **Calcium**, raising EVs by **`+10` per vitamin** all the way up to the **`255`** per-stat cap.
- **PP MAX (`¥9800`)**: Renamed from **PP UP** to match its upgraded effect—instantly maximizes a selected move's PP (applying all 3 PP Ups) in a single use.
- **Pokérus Battle Trigger**: Non-Egg party Pokémon holding a **Nugget** have a **~10% chance** of contracting active Pokérus upon entering battle (preserving existing Pokérus or Booster Chip flags).
- **`ITEMDROPPER`, Wild Held-Item HUD & Drops (`maps/Route11Gate2F.asm`, `engine/battle/core.asm`, `engine/pokemon/health.asm`)**: Replaces the Itemfinder reward from Oak's Aide on **Route 11 Gate 2F** (`20` caught species) with the toggleable **`ITEMDROPPER`** Key Item (toggled **`ON` / `OFF`** directly from the Bag; hidden-item detection and updated Bag/NPC hints remain on the **Silph Scope**). Wild Pokémon holding an item display the held item's name directly beneath the enemy HUD bar during battle, and when `ITEMDROPPER` is owned and toggled **`ON`**, defeated wild Pokémon automatically drop their held item into the appropriate Bag pocket (Items, Balls, or Berries) or notify you if the pocket is full—with a **5% chance** for species with no natural held items to hold and drop a random Berry (`Oran`, `Pecha`, `Cheri`, `Aspear`, `Rawst`, `Persim`, `Chesto`, or `Leppa`).
- **Starter Held Items**: All six starter Pokémon in Oak's Lab come holding an **Oran Berry**.
- **Lucky Egg (`1.5x` EXP)**: Fixed `GiveExperiencePoints` held-item detection so Pokémon holding a **Lucky Egg** reliably gain **1.5x battle experience**.
- **MissingNo. Glitch Encounter & Yields**: Speaking to the catching tutorial Old Man in **Viridian City** activates the east coast **Cinnabar Island** encounter (`SCENE_CINNABARISLAND_MISSINGNO`), where MissingNo. spawns holding a **100% Master Ball** (`ITEM_1` & `ITEM_2`), awards **`+1` EV across all 6 stats** when defeated, drops **Rare Candies** post-battle, and resets the scene so you can re-trigger it anytime.
- **Stardust (Shiny Catalyst)**: Can be used directly from the Bag on any non-Egg party Pokémon to turn it **Shiny** while preserving its Gender, all 6 IVs, and Hidden Power (while **Star Piece** remains a high-value vendor treasure).
- **Light Ball (`2x Atk` & `2x Spcl.Atk` on Pikachu & Raichu)**: Upgraded **Light Ball** to double **both Physical Attack and Special Attack** (matching modern games) and extended its effect to work on **Raichu** as well as **Pikachu**.


---

## Custom Poké Ball Multipliers & Mechanics
- **Catch Formula & PC Storage Fixes**: Fixed the High-HP (>341 Max HP) integer overflow bug in the capture formula and resolved a fallthrough bug when sending caught Pokémon to Bill's PC.
- **Standard & Special Poké Balls**:
  - **Poké Ball (`¥200`)**: `1x` catch rate.
  - **Great Ball (`¥600`)**: Increased from `1.5x` to **`2x`** catch rate.
  - **Ultra Ball (`¥1,200`)**: Increased from `2x` to **`4x`** catch rate.
  - **Safari & Park Balls**: Increased to **`8x`** catch rate.
- **Kurt's Custom Apricorn Balls (`¥2,000` each)**: Each ball provides an **`8x` catch rate** on matching target types and sets the captured Pokémon's base friendship to **200** (both in party and PC storage):
  - **Heavy Ball**: `8x` on **Ground**, **Rock**, and **Steel** types.
  - **Level Ball**: `8x` on **Flying** and **Ice** types.
  - **Net Ball**: `8x` on **Water** and **Bug** types.
  - **Fast Ball**: `8x` on **Electric** and **Fighting** types.
  - **Friend Ball**: `8x` on **Grass** and **Normal** types.
  - **Dusk Ball**: `8x` on **Dark**, **Ghost**, and **Poison** types.
  - **Love Ball**: `8x` on **Dragon**, **Fire**, and **Psychic** types.

---

## Shops & Prize Rebalances
- **Standard Item Pricing & `Cheap Items` Toggle**: Uses standard baseline shop prices by default, with an option to toggle **10x cheaper prices** anytime via **`Cheap Items`** on Page 2 of the Options menu.
- **New 8-Badge Mart Tiers**: Added top-tier Poké Ball (`MART_BALLS_SEVEN`) and Medicine (`MART_MED_EIGHT`) tiers across Johto and Kanto Poké Marts and Dept. Stores, making **Master Ball**, **Max Revive**, and **Full Restore** purchasable after earning **8 badges**.
- **Celadon Dept. Store 4F (`MartEvolution1`)**: Expanded to stock 14 items including all 13 evolution items—**Fire**, **Thunder**, **Water**, **Leaf**, **Sun**, **Moon**, and **Dusk Stones**, plus **King's Rock**, **Metal Coat**, **Dragon Scale**, **Razor Claw**, **Razor Fang**, and **Linking Cord**.
- **Goldenrod Underground Bargain Shop**: Shifted schedule from morning-only on select days to **every night (`NITE`) across all 7 days of the week**.
- **Buena's Password Prizes**: Reduced prize costs to **1 point** (**Ultra Ball**, **Full Restore**, **Rare Candy**) and **2 points** (**PP MAX** and all **Vitamins**).
- **Vitamin Marts (`MartVitamins1` / `MartVitamins2`)**: Now stock **Silver Leaf** and **Gold Leaf** alongside all 6 Vitamins and the Booster Chip for easy IV training.

---

## Pokémon & Move Changes
- **Stone Evolution Level-Up Movesets**: Added complete post-evolution level-up learnsets to **Raichu**, **Nidoqueen**, **Nidoking**, **Clefable**, **Ninetales**, **Wigglytuff**, **Vileplume**, **Arcanine**, **Poliwrath**, **Victreebel**, **Cloyster**, **Exeggutor**, **Starmie**, **Bellossom**, and **Honchkrow**.
- **Caterpie, Weedle & Butterfree**: Lowered **Bug Bite** learnset level to **9** on Caterpie and Weedle, and added **Bug Bite** at level **28** to Butterfree.
- **Abra**: Added **Kinesis** at level **8** and **Disable** at level **10**.
- **Magikarp & Gyarados**: Updated Magikarp's learnset to **Splash** (Lv. 1), **Flail** (Lv. 5), **Tackle** (Lv. 10), **Water Gun** (Lv. 15), and **Bounce** (Lv. 19) with **Water Gun** TM compatibility, and added **Bounce** (Lv. 50) to Gyarados.

---

## World, NPCs & Events
- **Oak's Lab Aide (Pallet Town)**: Evaluates all **6 IVs** (`HP`, `ATK`, `DEF`, `SP.ATK`, `SP.DEF`, `SPEED`) on a `0–31` scale with live visual bars, displays your Pokémon's current and new **Hidden Power type**, rerolls any IV under `15` to **`15–31`** for **1 Silver Leaf**, and rolls all 6 IVs to **`30–31`** (preserving Gender and Shiny status, repeatable to hunt specific Hidden Power types) for **1 Gold Leaf** *(available in Vitamin Marts or via Headbutt trees)*.
- **Oak's Lab Pokédex Aide (Pallet Town)**: Once you obtain the Pokédex, offers to register all **252 Pokémon** as seen so you can browse full Pokédex data and encounter locations right away, stopping the prompt once all 252 entries are registered.
- **Mr. Psychic (Saffron City)**: Gives **TM04 (Calm Mind)** and peers into a party Pokémon's past memories to reveal **where, when (`Morning`/`Day`/`Evening`/`Night`), and at what level** you met it.
- **Name Rater's House (Lavender Town)**: Houses both the **Name Rater** and the new **Nature Guru** (marked by a sign outside the building), who customizes any party Pokémon's **Nature** for **1 Gold Leaf** or **1 Silver Leaf** *(available in Vitamin Marts or via Headbutt trees)* by selecting which stat to raise (`+10%`) and which stat to lower (`-10%`)—or selecting the **same stat twice** for a **neutral nature**.
- **Hall of Fame Trophy Boxes (`maps/HallOfFame.asm`)**: Defeating the **Elite Four & Champion** in the **Hall of Fame** now awards **`NORMAL_BOX`** (which opens into the **Silver Trophy** bedroom decoration) on your first victory with **8+ badges**, and **`GORGEOUS_BOX`** (which opens into the **Gold Trophy** bedroom decoration) on your first victory with **all 16 badges**. Both boxes are protected against duplication (checking your bedroom PC decorations, Bag, and PC item storage) and marked `CANT_TOSS` so they cannot be tossed or sold before opening.
- **Expanded Bedroom Decorations & Mom's Phone Shopping (`data/items/mom_phone.asm`, `engine/overworld/decorations.asm`, `maps/PlayersHouse2F.asm`, `engine/gfx/color.asm`)**: Made all previously Mystery-Gift-exclusive bedroom dolls obtainable in-game by adding **Surf Pikachu Doll**, **Weedle Doll**, **Unown Doll**, **Tentacool Doll**, and **Big Onix Doll** to Mom's savings purchase pool, re-enabled **Big Onix Doll** in the bedroom PC (`FindOwnedBigDolls`), and updated the `PlayersHouse2F` wall layout and sprite palettes (`PAL_OW_PURPLE`) so Posters and Big Dolls display cleanly without textbox overlap or palette conflicts.
- **Fighting Dojo (Saffron City)**: Both **Hitmonlee** and **Hitmonchan** can be claimed after defeating the Karate Master, and winning the post-rematch battle awards a **Lv. 30 Hitmontop**.
- **Silph Co. 11F**: The President rewards **5 Master Balls** (up from 1).
- **Lavender Mart**: Added a Cooltrainer dialogue hint pointing to the **Nugget** Pokérus secret.
- **Celadon Cafe**: Added a hidden **Leftovers** pickup.
- **Mt. Moon Pokémon Center 1F**: Added a readable Team Rocket newspaper on the table.
- **Safari Zone Double Session (`maps/SafariZoneEntrance.asm`)**: The Safari Zone entrance ranger offers a choice between a **Standard Session (`¥500`)** for **30 Safari Balls** and **500 steps**, or a **Double Session (`¥1,000`)** for **60 Safari Balls** and **1,000 steps** with full 4-digit step counter support on the Start Menu.
- **Rocket Hideout B1F Door & B4F Coin Stash (`maps/RocketHideoutB1F.asm`, `maps/RocketHideoutB4F.asm`)**: Defeating the Rocket Grunt guarding the left door on **Rocket Hideout B1F** (`(10, 15)`) unlocks the door at `(10, 14)` (and automatically opens it upon entering B1F on existing saves where that Grunt was already defeated), while defeating **Giovanni** on **Rocket Hideout B4F** spawns a gold/brown Poké Ball on his desk at `(18, 4)` next to the Silph Scope that fills your **Coin Case** to **`MAX_COINS`** (remaining on the desk if you don't have a Coin Case yet or are already full).
- **Unidentified Wild `GHOST` Encounters & Silph Scope Reveal (`engine/overworld/wildmons.asm`, `engine/battle/core.asm`, `engine/battle/effect_commands.asm`, `engine/pokemon/health.asm`)**: Wild **Gastly**, **Haunter**, **Gengar**, **Misdreavus**, and **Mismagius** encounters appear as unidentifiable **`GHOST`** sprites (`PokemonGhostPic`) without held-item HUD text, Pokédex registration, capture ability, or attacks from either side until you obtain the **Silph Scope**—which permanently unveils Ghost Pokémon and displays a one-time reveal message the first time each Ghost species is encountered.


---

## Planned Features
- **Ability Slots (`Ability 1`, `Ability 2` & `Hidden Ability`)**: Per-species ability tables and battle/overworld ability hooks using the remaining bits in `MON_PERSONALITY`, plus an **Ability Capsule / Ability Patch** item.

---

## Future Ideas
- **Fast Berry & Apricorn Respawns**: Remove the midnight daily reset lock so trees replenish dynamically. I was thinking every hour of play if possible.

---

## Known Bugs
- **NONE that I know of**: Any new bugs I discover will be added here

---

## Beta Testers
- **Joshua Mendoza**: Playtesting and bug reporting.



