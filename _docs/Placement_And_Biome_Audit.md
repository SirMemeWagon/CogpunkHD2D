# Placement, Biome & Ground Material Audit

**Audit type:** Read-only code audit (zero code edits)
**Baseline:** `HEAD` `074df88` (*Replace cobblestone with tundra/biome floors and recess Whiteout Pass reliefs into cliff outcrops*)
**Scope:** All 63 districts in `Campaign.TITLES` (`0–62`, `scripts/Campaign.gd:3`) plus `66` (Skysedge Park) and `67` (The Edge) from `Campaign.ALL_TITLES` (`scripts/Campaign.gd:4`). Brief addendum covers `63–65` and `68`.
**Uncommitted working-tree note:** At audit time, `scripts/Illustrated.gdshader`, `scripts/Inquiry.gd` (lines `187–205`, adjusting `Outcropping` rock offsets and adding `face.name = "CarvedFace"`), and `tests/ChaliceView.gd` had local unstaged edits from concurrent crew work. They were left untouched and do not alter `Inquiry.PLACES`, `_evidence_site()`, or case counts.

---

## 1. Executive Summary

| Metric | Count | Citation |
|---|---|---|
| Total districts audited (`0–62` + `66–67`) | **65** | `scripts/Campaign.gd:2-4` |
| Districts with `Terrain.BIOMES` painted floor (`zone_floor` + `trail_tint`) | **22** (`2,7*,15,16,17,18,19,20,21,27,31,33,41,42,43,44,45,46,47,50,51,52`) | `scripts/Terrain.gd:5-13`, `scripts/Region.gd:433-436` (*`7` overridden by `Continent.gd`) |
| Non-biome `Region.gd` districts with `=` tiles receiving cobblestone lanes (`tex_cobblestone.png`) | **32** active (plus **6** dead `PLANS` overridden by custom scripts, `61` skipped by `Terrain.gd:51`; also `66` `Skysedge.gd` & `11` `GrandArena.gd`) | `scripts/Painter.gd:37`, `scripts/Terrain.gd:51-54` |
| Districts in `Painter.gd:37` cobblestone `ground` allowlist | **15** (`0,3,4,5,8*,9,10,11*,12,13,26,32,53*,54,62`) | `scripts/Painter.gd:37` (*`8,11,53` use custom scenes) |
| Non-biome districts where `floor_art` is unset and `Painter.kind()` emits `"stone"` for `r.lane` | Includes airships (`24,30,40`), interiors (`22,23,25,26,32,38,55`), fey/dream/nightmare/crystal (`34,35,37,48,49,56-60,62`), marble park (`66`) | `scripts/Painter.gd:26-37`, `scripts/Skysedge.gd:16` |
| `Region.gd` `PLANS` entries dead due to custom scene overrides | **7** (`7,8,11,28,29,39,53`) | `scripts/Main.gd:506-513`, `scenes/maps/*.tscn` wrappers |
| `Terrain.RURAL` grass-tuft scatter districts | **8** (`7*,15,16,17,19,21,27,31`) — puts green/gold grass on ash (`21`) & pale mist (`27`) | `scripts/Terrain.gd:3`, `scripts/Region.gd:572-578` |
| `Leads.CASES` total | **81** (75 story-step cases + 6 `SPECIAL` `200–205`) | `scripts/Leads.gd:4-86`, `scripts/Inquiry.gd:6` |
| Inquiry cases with fixed `Inquiry.PLACES` coordinates | **18** (`9,14,16,20,21,86,87,112,113,120,151,155,162,169,200,201,202,203`) | `scripts/Inquiry.gd:7-18` |
| Inquiry cases still placed procedurally by `_evidence_site()` | **63** (77.8%) | `scripts/Inquiry.gd:105-124`, `143-152` |
| Inquiry cases spawning the generic 5-box lectern prop | **80** of 81 (only `120` has custom carving/chalice relief) | `scripts/Inquiry.gd:155-170` |
| `Residents.gd` districts using unseeded `dice.randomize()` | **16** (`CITIES`: `66,3,8,10,4,26,53,62`; `TOWNS`: `0,12,13,16,17,31,45,5`) | `scripts/Residents.gd:19-20`, `34-35`, `43-63` |

---

## 2. Systemic Issues Found

1. **Cobblestone default (`scripts/Painter.gd:26-41`, `scripts/Terrain.gd:53-54`):**
   - `Painter.kind()` only switches `r.lane`/`r.ground` to `"wash"` when `r.floor_art` is set (`Painter.gd:27`).
   - Otherwise line `37` returns `"stone"` (`tex_cobblestone.png`) for any color matching `r.get("lane")`, `STONE`, `r.STONE`, or `r.get("ground")` when `r.district in [0,3,4,5,8,9,10,11,12,13,26,32,53,54,62]`.
   - `Terrain.add_cell()` (`Terrain.gd:51-55`) skips `61`, bridges (`B`), and raised `SidePaths` decks, then paints raw `r.lane` on `=` tiles for every district absent from `Terrain.BIOMES`.
   - `Skysedge.gd:16` assigns `lane = MARBLE` without setting `floor_art`, so `Painter.kind()` hits `c==r.get("lane")` and textures marble paths/fountain rims with **cobblestone**.
2. **Mismatched `Terrain.BIOMES` textures (`scripts/Terrain.gd:5-12`):**
   - `2` (Smog-Gate Road) and `21` (Ashen Marches) use `solar_sandstone` (desert sandstone on wooded wagon road / volcanic ash wastes).
   - `27` (Pale Expanse) and `45` (Blackstone Beach) use `brine_salt` (salt crust on mist-choked plains / black volcanic shingle beach).
   - `33` (Xil's Cavern) uses `mirror_mesa` (mesa quartz inside an underground sea cave).
   - `18` (Twilight Spire) uses `mossy_shrine` while its sub-areas `34` and `35` aren't in `BIOMES` at all (cobblestone).
   - `51` (Living Stone) uses `luminary_marble` (royal marble in a petrified stone druid prison).
3. **Inappropriate `Terrain.RURAL` grass tufts (`scripts/Terrain.gd:3`, `scripts/Region.gd:572-578`):**
   - Scatters 56 boxes/tile colored `[#8ead58, #355e4b, #ecb44e]` (bright meadow green/gold) onto `21` (Ashen Marches), `27` (Pale Expanse), and `19` (Verdancy, whose palette is teal/purple).
4. **Shared/generic obstacle geometry:**
   - `FinalScenery.obstacle()` (`scripts/FinalScenery.gd:24-47`): `43,45,46,47,50,62` all share the same 5-box pillar cluster (`FinalScenery.gd:31-37`); `48,49` share striped tent blocks (`38-41`); `44,51,52,54,55,56,57,58,59,60` (including **ice temple `44`**, **stone cell `51`**, and **fox shrine `52`**!) all fall through to the generic `7.9 × h*0.88 × 6` slab with 3 buttresses (`42-47`).
   - `Depths.obstacle()` (`scripts/Depths.gd:6-39`): `20,41,33` share stacked box rock/crystal columns (`17-23`); `18,34,35,36,37` share the exact same purple fey wall cube (`24-32`), meaning Ruined Keep (`36`) and Cree · Nightmare (`37`) look like Twilight Spire.
   - `Region.forest()` (`scripts/Region.gd:581-597`): builds 5-tier stacked flattened spheres (`oval`) for all `^` mountains in non-Depths, non-Final districts (`2,4,15,21,27`), and generic `tree()` clusters (`#195347`, cherry `#ae557c` only for `17`).
   - `Region.build()` (`scripts/Region.gd:599-638`): `Sites.facade()` (`scripts/Sites.gd:17-27`) **only** defines unique facades for `district==0` (`Foundry`, `CopperLark`, `MayorsManor`, `Watermill`). Every other `H` builds the same `District.house()` (`District.gd:237-282`), and every `F` builds the same smokestack + gear factory (`Region.gd:619-626`) — including **casino `22`**, **noble gala manor `23`**, **fort `14`**, **bastion `5`**, **ash wasteland `21`**, and **mist wasteland `27`**!
5. **Unrendered `'K'` tile in `Region.PLANS[3]` (`scripts/Region.gd:32`):**
   - Spirehaven's plan contains `"BBBH.K.H.~.HBBB"`. `Atlas.gd:10,19` colors `K` as a building (`#182537`), and `Region.gd:451` creates a `7.4×5×7.4` wall collider, **but** neither `pave()`, `forest()`, nor `build()` renders geometry for `K`, leaving an invisible solid block over an ink pad.
6. **Non-deterministic `Residents.gd` (`scripts/Residents.gd:19-20, 34-63`):**
   - Uses unseeded `dice.randomize()` (`Residents.gd:35`), varying spawn positions, NPC IDs, heights (`pixel_size`), and `flip_h` every load.
   - Places urban citizens talking about newspapers, wheat, and train tickets inside `26` (Recon's 1-room Workshop), `5` (besieged Ironwall Bastion), `45` (Blackstone Beach), and `62` (Vespera · Crystal Palace).
7. **Dead `Region.gd` data & mismatched `FrontierScenery` themes:**
   - Custom scripts override `7` (`Continent.gd`), `8,28,53` (`StoryHalls.gd`), `11` (`GrandArena.gd`), `29,39` (`NorthBoundExpress.gd`), so `Region.PLANS`/`STOPS` for those IDs are dead code.
   - `37` (Cree · Nightmare) uses `theme="club"` (`FrontierScenery.gd:3`), `29` (Northbound Express) had `theme="room"` (dead), `12`/`13` (Passage/Cree) set `theme="port"` (wood tones) while `Painter.gd:37` forces cobblestone ground!
8. **Unused/underused PBR assets already in `assets/pbr/`:**
   - `tex_express_decking.jpg` (used only in `NorthBoundExpress.gd:16`), `manor_interiors.png` (used only in `MayorManor.gd:69`), `tex_luminary_marble.jpg` (used in `Expedition.gd:48` for `158,160,168` and `Terrain.gd:11` for `51`, **not** `56–58`!), `tex_wood_planks.png` (already in `Painter.MAPS["oak"]` but unreachable for `r.ground`/`r.lane` unless color matches `OAK` list).

---

## 3. District-by-District Audit (`0–62` plus `66–67`)

**Legend:**
- `SG` = in `Painter.gd:37` cobblestone `ground` list
- `RURAL` = in `Terrain.gd:3` grass-tuft scatter
- `BIOME` = in `Terrain.gd:5-13` (`zone_floor` + `trail_tint`, no cobblestone)
- `Sites.chest` = generic wooden chest (`Sites.gd:106-126`)
- `Detail.*` = shared `Workshop.gd` `lamp`/`barrel`/`crate`/`signboard`/`banner`/`steps`
- `Lectern` = generic 5-box brass/parchment/wax lectern (`Inquiry.gd:155-170`)

| ID | Title (`Campaign.gd`) | Live Scene / Script | Biome Intent | Current Ground / Lane Material | Obstacle Geometry Type | Generic / Reused Props | RNG / Dice Randomness |
|---:|---|---|---|---|---|---|---|
| 0 | Emberbrook | `Region.gd` (`Emberbrook.tscn`) | Steampunk mill village (urban hub) | No `BIOME`; `SG`; `ground=#716061` stone / `lane` **cobblestone** (`Painter.gd:37`), wood `SidePaths` deck (`SidePaths.gd:46`) | 4 unique facades (`Sites.gd:17-27`), generic `house()` (`District.gd:237`), `forest()` trees (`Region.gd:581`) | `Detail.*`, `Sites.chest` (`dock`), `lamp()`, `market` awning (`Region.gd:750`), `Residents` `TOWNS` | `rng.seed=920`, `build` height `4.1–5.7`, `house` timber/shingle/flower, `tree`; `Residents` **`dice.randomize()`** |
| 1 | The Copper Lark | `BurningTavern.gd` (`Emberbrook_BurningTavern.tscn`) | Burning tavern interior (3 levels) | Own decks using `OAK` -> `"oak"` planks (`BurningTavern.gd:20,101`, `Painter.gd:35`) | Custom room walls, stairs, balconies, charred beam | `Detail.barrel/crate`, `Sites.window`, `Scenery.blaze` fire/smoke/sparks, `citizens.png` patrons | None in `BurningTavern.gd` (does not call `super._ready()`) |
| 2 | Smog-Gate Road | `Region.gd` (`SmogGateRoad.tscn`) | Wooded highway & wagon ambush | `BIOME`: **`solar_sandstone`** (mismatch: desert on road) + `trail_tint` (`Terrain.gd:6`) | `forest()` trees + stacked-sphere `^` mountains (`Region.gd:581-597`), **`F` smokestacks** (`PLANS[2]`) | Ambush cart (`Region.gd:661-668`), `Sites.chest` (`chest`), `Detail.*`, `SidePaths` deck | `rng.seed=922`, `forest` pos/height, `build` `F` height `7–13`, `tree` |
| 3 | Spirehaven | `Region.gd` (`Spirehaven.tscn`) | Industrial canal port city | No `BIOME`; `SG`; `ground=#455372` / `lane` **cobblestone** (`Painter.gd:37`) | Generic tall `house()` (`7–13m`), `F` smokestacks, `forest()` trees, **unrendered `'K'` invisible wall** (`Region.gd:32`) | `Architecture.shop/court`, `Detail.*`, `Sites.chest`, `lamp()`, `Residents` `CITIES` | `rng.seed=923`, `build` `7–13`, `house`, `tree`; `Residents` **`dice.randomize()`** |
| 4 | Cinderreach | `Region.gd` (`Cinderreach.tscn`) | Rail frontier town (mist-border hub) | No `BIOME`; `SG`; `theme="rail"` `#304153` / `#4d6071` **cobblestone** (`Painter.gd:37`) | Generic `house()` (`4.1–5.7m`), `F` smokestacks, stacked-sphere `^`, `FrontierScenery` tree (`market_tree`) | `Architecture.shop/court`, `Detail.*`, `lamp()`, `Residents` `CITIES` | `rng.seed=924`, `build`, `house`, `forest`; `Residents` **`dice.randomize()`** |
| 5 | Ironwall Bastion | `Region.gd` (`Ironwall.tscn`) | Mountain military fortress | No `BIOME`; `SG`; `theme="war"` `#553e42` / `#765850` **cobblestone** (`Painter.gd:37`) | **Only `F` smokestacks** (zero `H` in `PLANS[5]`, `Region.gd:54`), `FrontierScenery` battlement walls (`94-103`) | `Architecture.court`, `Detail.*`, `Residents` `TOWNS` (urban chatter in besieged fort) | `rng.seed=925`, `build` `F` height `7–13`; `Residents` **`dice.randomize()`** |
| 6 | Somnium | `District.gd` (`Somnium.tscn`) | Surreal dream corridor | `District.gd:295` `#33224e` base -> `"wash"` (no `Terrain.gd`) | Giant gears + floating accent particles (`District.gd:322-324`) | Generic `lamp()`, `pipe()`, 160 random floor flecks (`District.gd:361-363`) | `rng.seed=104`, random particle coords, 160 floor flecks, side building heights (`342`) |
| 7 | Aethelgard | `Continent.gd` (`Aethelgard_Overworld.tscn`; `Main.gd:513`) | World overworld map | `Continent.gdshader` + `tex_cobblestone.png` roads (`Continent.gd:94-99`). `Terrain.BIOMES[7]`/`RURAL[7]`/`PLANS[7]` are **dead** | Procedural heightmap + 5 groves (`Continent.gd:116-123`) | Generic `tree()`, `settlement()` mini-houses, `station()`, `Sites.chest` (`CACHES`) | `rng.seed=459`, random grove tree positions/heights (`118,123`), settlement tree heights (`274`) |
| 8 | Spirehaven University | `StoryHalls.gd` (`Spirehaven_University.tscn`) | Grand academic observatory/archive | Masonry floor `#aaa2a2` -> `"wash"` (`StoryHalls.gd:17`). `Region.PLANS[8]`/`Painter.gd:37` (`8`) are **dead** | `StoryHalls` columns, arches, walls, bookshelves | `FieldLandmarks.observatory`, `Detail.crate`, `Sites.chest` (`strongbox`), `Residents` `CITIES` | `rng.seed=833`, random bookshelf book heights/colors (`StoryHalls.gd:132-133`); `Residents` **`dice.randomize()`** |
| 9 | The Underforge | `Region.gd` (`Underforge.tscn`) | Industrial subterranean foundry | No `BIOME`; `SG`; `ground=#433239` / `lane` **cobblestone** (`Painter.gd:37`), magma water `#a93817` | `F` smokestacks (`PLANS[9]`), canal bridges `B` | `Architecture.shop/court`, `Sites.chest` (`cache`), `Detail.*`, brass pylons (`pump`) | `rng.seed=929`, `build` `F` height `7–13` |
| 10 | Upper Clockwork Wards | `Region.gd` (`Cloudwalk.tscn`) | Elevated brass-and-stone skyward | No `BIOME`; `SG`; `ground=#947975` / `lane` **cobblestone** (`Painter.gd:37`) | Tall `house()` (`7–13m`), `forest()` trees, awnings (`Region.gd:614-618`) | `Architecture.shop/court`, `Detail.*`, `Skysedge` gate (`Region.gd:655-660`), `Residents` `CITIES` | `rng.seed=930`, `build`, `house`, `forest`; `Residents` **`dice.randomize()`** |
| 11 | Spirehaven Grand Arena | `GrandArena.gd` (`Spirehaven_GrandArena.tscn`; `Main.gd:508`) | Colosseum pit & foyer | Outer floor `STONE` -> **cobblestone** (`GrandArena.gd:57`, `Painter.gd:37`), sand pit `#d2a366` | Circular stepped arena walls, brass `BeastGate`, foyer | `citizens.png` crowd, `lamp()`, `Detail.*`. `Region.PLANS[11]`/`Painter.gd:37` (`11`) are **dead** | `rng.seed=836`, random crowd sprite slots (`GrandArena.gd:85`) |
| 12 | Passage | `Region.gd` (`Passage.tscn`) | Timber river port town | No `BIOME`; `SG`; `theme="port"` `#654432` / `#836049` **cobblestone** (clashes with port theme!) | Generic `house()` (`4.1–5.7m`) (`PLANS[12]`) | `Architecture.shop/court`, `Detail.*`, `FrontierScenery` banners, `Residents` `TOWNS` | `rng.seed=932`, `build`, `house`; `Residents` **`dice.randomize()`** |
| 13 | Cree | `Region.gd` (`Cree.tscn`) | Coastal fishing village | No `BIOME`; `SG`; `theme="port"` `#654432` / `#836049` **cobblestone** (clashes with port theme!) | Generic `house()` (`4.1–5.7m`), `forest()` trees (`PLANS[13]`) | `Architecture.shop/court`, `Detail.*`, `FrontierScenery` banners, `Residents` `TOWNS` | `rng.seed=933`, `build`, `house`, `forest`; `Residents` **`dice.randomize()`** |
| 14 | Smugglers' Fort | `Region.gd` (`SmugglerFort.tscn`) | Coastal bandit timber stockade | No `BIOME`; `theme="war"` `#553e42` / `lane` **cobblestone** (`Painter.gd:37`) | Generic `house()`, **`F` smokestack** (`PLANS[14]`), `forest()` trees | `lamp()`, `Sites.dress` road arch (`Architecture.court`), `FrontierScenery` motes | `rng.seed=934`, `build`, `house`, `forest` |
| 15 | The Whisperwood | `Region.gd` (`Whisperwood.tscn`) | Deep enchanted forest | `BIOME`: `mossy_shrine` + `trail_tint` (`Terrain.gd:6`); `RURAL` grass tufts (`Region.gd:572`) | `forest()` trees + stacked-sphere `^` mountains (`Region.gd:472,480`) | `lamp()`, `SidePaths` wood deck, `FrontierScenery` motes | `rng.seed=935`, `pave` 56 grass tufts/tile, `forest` pos/height, `tree` |
| 16 | Verdant Spire | `Region.gd` (`VerdantSpire.tscn`) | Great-Pine druidic village | `BIOME`: `mossy_shrine` + `trail_tint` (`Terrain.gd:6`); `RURAL` grass tufts (`Region.gd:572`) | Generic `house()` (`4.1–5.7m`), `forest()` trees (`PLANS[16]`) | `FrontierScenery` sacred tree (`elder`/`runes`/`pine`), `lamp()`, `Residents` `TOWNS` | `rng.seed=936`, `pave` grass tufts, `build`, `house`, `forest`; `Residents` **`dice.randomize()`** |
| 17 | Kokoro no Jundi | `Region.gd` (`Kokoro.tscn`) | Kitsune cherry-blossom village | `BIOME`: `mossy_shrine` + `trail_tint` (`Terrain.gd:7`); `RURAL` grass tufts (`Region.gd:572`) | Generic `house()` (`4.1–5.7m`), pink `forest()` trees (`#ae557c`, `Region.gd:589`) | `FrontierScenery` sacred tree (`shrine`/`grove`), banners (`kaede`), `Residents` `TOWNS` | `rng.seed=937`, `pave` grass tufts, `build`, `house`, `forest`; `Residents` **`dice.randomize()`** |
| 18 | Twilight Spire | `Region.gd` (`Feyspire.tscn`) | Otherworldly mirror fey tower | `BIOME`: **`mossy_shrine`** (`Terrain.gd:7`, mismatch for crystal/mirror spire!) | `Depths.obstacle()` purple fey wall block (`Depths.gd:24-32`) | `Depths.dress` perimeter pillars, `Depths.landing` stairs (`118-121`), `FrontierScenery` motes | `rng.seed=938` (minimal — `Depths` SPIRE branch is deterministic) |
| 19 | Verdancy | `Region.gd` (`Verdancy.tscn`) | Alien fey giant-grass river valley | `BIOME`: `mossy_shrine` + `trail_tint` (`Terrain.gd:7`); `RURAL` green/gold grass clashes with `theme="wild"` teal | `Depths.obstacle()` giant purple/teal trees (`Depths.gd:8-16`) | `lamp()`, `FrontierScenery` motes | `rng.seed=939`, `pave` 56 grass tufts/tile, `Depths` tree heights `10–16` (`Depths.gd:9`) |
| 20 | Brine Tunnels | `Region.gd` (`Brine.tscn`) | Flooded bioluminescent sea cave | `BIOME`: `brine_salt` + `trail_tint` (`Terrain.gd:7`) + 36 random floor chips/tile (`Region.gd:544`) | `Depths.obstacle()` stacked box columns (`Depths.gd:17-23`) | `Depths.dress` coral sticks & 1200 bubbles (`73-98`), `Depths.landing` arches (`122-126`) | `rng.seed=940`, 36 chips/tile (`546-548`), `Depths` column pos/height (`19-20`), coral lengths (`78`) |
| 21 | The Ashen Marches | `Region.gd` (`AshenMarches.tscn`) | Ash-choked war borderland | `BIOME`: **`solar_sandstone`** (mismatch: desert on ash!) + **`RURAL` green/gold grass tufts** (`Terrain.gd:3,8`) | `forest()` trees, stacked-sphere `^`, **`F` smokestacks** (`PLANS[21]`) | `Sites.chest` (`supply`), `SidePaths` wood deck, `FrontierScenery` ash motes | `rng.seed=941`, `pave` 56 grass tufts/tile, `forest`, `build` `F` height `7–13` |
| 22 | Underforge Casino | `Region.gd` (`NightClub.tscn`) | Secret velvet/neon casino interior | No `BIOME`; `theme="club"` `#304153` / `#4d6071` **cobblestone** (`Painter.gd:37`) | **`F` smokestacks** inside a casino (`PLANS[22]`, `Region.gd:104`)! | `Architecture.shop`, `Detail.*`, `lamp()` | `rng.seed=942`, `build` `F` height `7–13` |
| 23 | Gilded Gear Manor | `Region.gd` (`GearGala.tscn`) | Aristocratic gala ballroom/terrace | No `BIOME`; `theme="gala"` `#75425c` / `#b28568` **cobblestone** (`Painter.gd:37`) | Generic `house()` + **`F` smokestacks** at a noble manor (`PLANS[23]`, `Region.gd:111`)! | `FrontierScenery` red banners (`masque`,`heir`,`skiff`), `lamp()` | `rng.seed=943`, `build` `H`/`F` height `7–13` |
| 24 | The Kingfisher | `Region.gd` (`Kingfisher.tscn`) | Airship wooden/brass flight deck | No `BIOME`; `theme="deck"` `#654432` / `#836049` **cobblestone** (airship deck!) | Open `3×9` strip with `FrontierScenery` deck rails/sails (`140-165`) | `Depths.landing` wheel (`helm`, `101-106`), `Architecture.court` (`board`,`aft`), `lamp()` | `rng.seed=944` (minimal) |
| 25 | Mayor's Hall | `Region.gd` (`TownHall.tscn`) | Town council interior room | No `BIOME`; `theme="room"` `#654432` / `#836049` **cobblestone** (indoor floor!) | Open `5×7` room with `FrontierScenery` rear wall/windows (`148-158`) | `FrontierScenery` banners (`wylde`), `Detail.*`, `lamp()` | `rng.seed=945` (minimal) |
| 26 | Recon's Workshop | `Region.gd` (`Workshop.tscn`) | Cozy single-room inventor workshop | No `BIOME`; **`SG`**; `theme="room"` `#654432` / `#836049` **cobblestone** on ground & lane! | Open `5×7` room with `FrontierScenery` rear wall/windows (`148-158`) | `FrontierScenery` pylons (`suits`,`bench`), `Residents` `CITIES` (up to 8 random locals in 1 room!) | `rng.seed=946`; `Residents` **`dice.randomize()`** |
| 27 | The Pale Expanse | `Region.gd` (`PaleExpanse.tscn`) | Bleached spell-scarred mist plain | `BIOME`: **`brine_salt`** (`Terrain.gd:8`) + **`RURAL` green/gold grass tufts** (`Terrain.gd:3`) | **`F` smokestacks**, `forest()` trees, stacked-sphere `^` (`PLANS[27]`) | `Sites.chest` (`salvage`), `lamp()`, `FrontierScenery` motes | `rng.seed=947`, `pave` 56 grass tufts/tile, `forest`, `build` `F` height `7–13` |
| 28 | Mountain Forge | `StoryHalls.gd` (`MountainForge_Foundry.tscn`) | Industrial Mechan foundry switchyard | Coal masonry `#403744` -> `"wash"` (`StoryHalls.gd:17`). `Region.PLANS[28]`/`THEMES[28]` are **dead** | `StoryHalls` columns, furnaces, railcars, switch tracks | `Detail.crate`, `Scenery.blaze`, `mist()` | `rng.seed=853` (minimal in `forge_yard()`) |
| 29 | Northbound Express | `NorthBoundExpress.gd` (`NorthBound_Express.tscn`) | Moving Victorian dining train car | `floor_art = express_decking` (`NorthBoundExpress.gd:16`). `Region.PLANS[29]`/`THEMES[29]` are **dead** | Custom carriage booths, tables, windows, velvet runner | `Detail.crate/pool`, parallax trees/hills (`121-136`) | `rng.seed=1893`, passing trees & hills (`128,130`) |
| 30 | Fogbound Strait | `Region.gd` (`Strait.tscn`) | Ship deck sailing foggy sea | No `BIOME`; `theme="deck"` `#654432` / `#836049` **cobblestone** (ship deck!) | Open `3×7` strip with `FrontierScenery` deck rails/sails (`140-165`) | `lamp()` only (minimal deck dressing) | `rng.seed=950` (minimal) |
| 31 | Briarwatch Road | `Region.gd` (`Briarwatch.tscn`) | Forest-edge trade outpost (Nyr) | `BIOME`: `mossy_shrine` + `trail_tint` (`Terrain.gd:8`); `RURAL` grass tufts (`Region.gd:572`) | Generic `house()` (`7–13m`!), `forest()` trees (`PLANS[31]`) | `Architecture.court`, `lamp()`, `Residents` `TOWNS` | `rng.seed=951`, `pave` grass tufts, `build` `7–13`, `house`, `forest`; `Residents` **`dice.randomize()`** |
| 32 | Ironwall Bailey | `Region.gd` (`Bailey.tscn`) | Fortified castle inner hall/library | No `BIOME`; **`SG`**; `theme="room"` `#654432` / `#836049` **cobblestone** on ground & lane! | Open `3×13` hall + `SidePaths` wood deck | `FrontierScenery` pylons (`ward`), banners (`char`), `Sites.chest` (`strongbox`) | `rng.seed=952` (minimal) |
| 33 | Xil's Cavern | `Region.gd` (`SmugglersDepths.tscn`) | Underground smuggler sea cave | `BIOME`: **`mirror_mesa`** (`Terrain.gd:8`, mismatch!) + 36 random chips/tile (`Region.gd:544`) | `Depths.obstacle()` stacked box columns (`Depths.gd:17-23`) | `Depths.dress` lake/ladder (`53-65`), `Sites.chest` (`cache`) | `rng.seed=953`, 36 chips/tile (`546-548`), `Depths` column pos/height, water ripples (`56`) |
| 34 | Twilight Spire · Cells | `Region.gd` (`FoldedCells.tscn`) | Folded extradimensional fey prison | No `BIOME`; `theme="fey"` `#664366` / `#a08059` **cobblestone** (`Painter.gd:37`) | `Depths.obstacle()` purple fey wall + iron bars (`Depths.gd:24-32`) | `Depths.landing` barred doors (`113-117`) & stairs (`118-121`) | `rng.seed=954` (minimal) |
| 35 | Twilight Spire · Crown | `Region.gd` (`StarChamber.tscn`) | Celestial fey throne summit | No `BIOME`; `theme="fey"` `#664366` / `#a08059` **cobblestone** (`Painter.gd:37`) | `Depths.obstacle()` purple fey wall block (`Depths.gd:24-32`) | `Depths.landing` throne/carpet (`107-112`) & stairs (`118-121`) | `rng.seed=955` (minimal) |
| 36 | The Ruined Keep | `Region.gd` (`BrokenKeep.tscn`) | Overgrown goblin-held ruin | No `BIOME`; `theme="war"` `#553e42` / `#765850` **cobblestone** (`Painter.gd:37`) | `Depths.obstacle()` **purple fey wall block** (`Depths.gd:24-32`, wrong dungeon!) | `Depths.dress` dark spire perimeter walls (`45-52`), `lamp()` | `rng.seed=956` (minimal) |
| 37 | Cree · Nightmare | `Region.gd` (`NetDream.tscn`) | Surreal net-loft dream sequence | No `BIOME`; **`theme="club"`** `#304153` / `#4d6071` **cobblestone** (nightmare!) | `Depths.obstacle()` **purple fey wall block** (`Depths.gd:24-32`, wrong dungeon!) | `Depths.dress` spire walls, `Architecture.shop` (`sleep`) | `rng.seed=957` (minimal) |
| 38 | Syndicate Warehouse | `Region.gd` (`PowderStore.tscn`) | Indoor blasting-powder depot | No `BIOME`; `theme="room"` `#654432` / `#836049` **cobblestone** (`Painter.gd:37`) | `Depths.obstacle()` 3×3 crate stacks (`Depths.gd:33-38`) | `Detail.barrel` (`store`), `Architecture.court` (`wharf`), `FrontierScenery` wall | `rng.seed=958` (minimal) |
| 39 | Express Rooftop | `NorthBoundExpress.gd` (`TrainRoof.tscn`) | Moving train metal roof | `floor_art = express_decking` (`NorthBoundExpress.gd:16`). `Region.PLANS[39]` is **dead** | Steam vents, ladder hatch, smokestack | Parallax trees/hills, `vapour()` steam plumes | `rng.seed=1893`, passing trees & hills (`128,130`) |
| 40 | Cloudwalk · Underside | `Region.gd` (`CloudwalkRigging.tscn`) | Suspended skyward rigging/trusses | No `BIOME`; `theme="deck"` `#654432` / `#836049` **cobblestone** (suspended catwalk!) | Water/sky gaps `~` & wooden bridges `B`, `FrontierScenery` deck rails | `FrontierScenery` pylons (`charges`), banners (`oni`), `Architecture.court` (`launch`) | `rng.seed=960` (minimal) |
| 41 | Drowned Temple | `Region.gd` (`DrownedTemple.tscn`) | Submerged kelp/tide hag temple | `BIOME`: `brine_salt` + `trail_tint` (`Terrain.gd:9`) + 36 random floor chips/tile (`Region.gd:544`) | `Depths.obstacle()` stacked box columns (`Depths.gd:17-23`) | `Depths.dress` coral & 1200 bubbles (`73-98`), `Depths.landing` arches (`122-126`) | `rng.seed=961`, 36 chips/tile, `Depths` column pos/height, coral lengths (`78`) |
| 42 | Abandoned Grove | `Region.gd` (`LostGrove.tscn`) | Shadow-tainted childhood forest | `BIOME`: `mossy_shrine` + `trail_tint` (`Terrain.gd:9`) | `forest()` trees (`Region.gd:480,581`) | `FrontierScenery` sacred tree (`grove`), `lamp()` | `rng.seed=962`, `forest` pos/height, `tree` |
| 43 | Whiteout Pass | `Region.gd` (`IceShelf.tscn`) | Glacial tundra mountain pass | `BIOME`: `glacier_ice` + `snow=true` (`Terrain.gd:9,76`) + 24 scree/frost chips/tile (`Region.gd:560`) | `FinalScenery.obstacle()` **shared 5-box pillar cluster** (`FinalScenery.gd:31-37`) | `FinalScenery` giant/chalice reliefs (case `120` only!), `echo`/`lintel` brass pipe array (`147-151`) | `rng.seed=963`, 24 chips/tile (`562-570`), `FinalScenery` pillar pos/height (`27,33-34`) |
| 44 | Temple of Wishes | `Region.gd` (`WishTemple.tscn`) | Ancient frozen giant temple | `BIOME`: `glacier_ice` (note: `snow=false`, `Terrain.gd:9,76`) | `FinalScenery.obstacle()` **generic flat slab + 3 buttresses** (`FinalScenery.gd:42-47`)! | `FinalScenery` generic pedestal (`chalice`, `78-81`), `Architecture.court` | `rng.seed=964`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 45 | Blackstone Beach | `Region.gd` (`BlackShore.tscn`) | Black basalt coastal village | `BIOME`: **`brine_salt`** (`Terrain.gd:10`, salt crust tinted `#856b5c`!) | `FinalScenery.obstacle()` **shared 5-box pillar cluster** (`FinalScenery.gd:31-37`) | `FinalScenery` generic pedestal (`grave`), brass table (`hearth`), `Residents` `TOWNS` | `rng.seed=965`, `FinalScenery` pillar pos/height; `Residents` **`dice.randomize()`** |
| 46 | Mirror Mesa | `Region.gd` (`MirrorMesa.tscn`) | Reflective quartz desert plateau | `BIOME`: `mirror_mesa` + `trail_tint` (`Terrain.gd:10`) | `FinalScenery.obstacle()` **shared 5-box pillar cluster** (`FinalScenery.gd:31-37`) | `FinalScenery` `yew` stick tree (`98-101`), `lamp()` | `rng.seed=966`, `FinalScenery` pillar pos/height |
| 47 | The Hidden Village | `Region.gd` (`DeepVillage.tscn`) | Subterranean mesa refugee cavern | `BIOME`: `mirror_mesa` + `trail_tint` (`Terrain.gd:10`) | `FinalScenery.obstacle()` **shared 5-box pillar cluster** (`FinalScenery.gd:31-37`) | `Architecture.court` (`mouth`,`rift`), `lamp()` | `rng.seed=967`, `FinalScenery` pillar pos/height |
| 48 | Carnival of Torment | `Region.gd` (`Midway.tscn`) | Nightmarish circus midway | No `BIOME`; `FinalScenery` `#963a5e` / `lane` **cobblestone** (`Painter.gd:37`) | `FinalScenery.obstacle()` striped tent wall (`38-41`) | `FinalScenery` brass table (`mallet`,`knives`, `152-154`), `Architecture.court` | `rng.seed=968`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 49 | The Big Top | `Region.gd` (`BigTop.tscn`) | Circus tent interior ring | No `BIOME`; `FinalScenery` `#712046` / `lane` **cobblestone** (`Painter.gd:37`) | `FinalScenery.obstacle()` striped tent wall (`38-41`) | `Architecture.court` (`curtain`), `lamp()` | `rng.seed=969`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 50 | The Other Spire | `Region.gd` (`OtherSpire.tscn`) | Overgrown rival feyspire ruin | `BIOME`: `mossy_shrine` + `trail_tint` (`Terrain.gd:10`) | `FinalScenery.obstacle()` **shared 5-box pillar + rooftop `tree()`** (`FinalScenery.gd:31-37`) | `FinalScenery` `yew`/`roots`/`arch`, `supply_post` rack (`102-146`), `lamp()` | `rng.seed=970`, `FinalScenery` pillar pos/height + `tree` |
| 51 | Living Stone | `Region.gd` (`StoneCell.tscn`) | Petrified druid stone prison | `BIOME`: **`luminary_marble`** (`Terrain.gd:11`, royal marble in stone cell!) | `FinalScenery.obstacle()` **generic flat slab + 3 buttresses** (`FinalScenery.gd:42-47`)! | `FinalScenery` generic pedestal (`stone`, `78-81`), `Architecture.court` | `rng.seed=971`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 52 | Shrine Ascent | `Region.gd` (`FoxAscent.tscn`) | Forest kitsune shrine steps | `BIOME`: `mossy_shrine` + `trail_tint` (`Terrain.gd:11`) | `FinalScenery.obstacle()` **generic flat slab + 3 buttresses** (`FinalScenery.gd:42-47`)! | `FinalScenery` brass pipe array (`lanterns`, `147-151`), `lamp()` | `rng.seed=972`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 53 | Solarius • Fort Light | `StoryHalls.gd` (`FortLight_Citadel.tscn`) | Holy sandstone paladin citadel | Masonry floor `#aaa2a2` -> `"wash"` (`StoryHalls.gd:17`). `Region.PLANS[53]`/`Painter.gd:37` (`53`) are **dead** | `StoryHalls` columns, arches, walls, organ pipes, braziers | `Detail.crate`, `Sites.chest` (`strongbox`), `Scenery.blaze`, `Residents` `CITIES` | `rng.seed=878` (minimal); `Residents` **`dice.randomize()`** |
| 54 | The Aether Choir | `Region.gd` (`Choir.tscn`) | Grand cathedral choir hall | No `BIOME`; **`SG`**; `FinalScenery` `#736186` **cobblestone** ground & lane (`Painter.gd:37`) | `FinalScenery.obstacle()` **generic flat slab + 3 buttresses** (`42-47`) + `SidePaths` | `FinalScenery` brass pipe array (`echo`,`choir`), generic pedestal (`register`) | `rng.seed=974`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 55 | Cinderreach • Council | `Region.gd` (`WarTable.tscn`) | War-room council chamber | No `BIOME`; `FinalScenery` `#51433f` / `lane` **cobblestone** (indoor room!) | `FinalScenery.obstacle()` **generic flat slab + 3 buttresses** (`42-47`) | `FinalScenery` brass table (`table`, `152-154`), `lamp()` | `rng.seed=975`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 56 | Luminary • The Breach | `Region.gd` (`Luminary.tscn`) | Shattered eclipse marble city | No `BIOME`; `FinalScenery` `#4c5266` / `lane` **cobblestone** (`luminary_marble` unused!) | `FinalScenery.obstacle()` **generic flat slab + 3 buttresses** (`42-47`) | `Architecture.court` (`tear`,`spire_top`), `lamp()` | `rng.seed=976`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 57 | Luminary • The Cells | `Region.gd` (`SusanoCell.tscn`) | Eclipse marble dungeon cells | No `BIOME`; `FinalScenery` `#3e394e` / `lane` **cobblestone** (`luminary_marble` unused!) | `FinalScenery.obstacle()` **generic flat slab + 3 buttresses** (`42-47`) | `Architecture.court` (`descent`), `lamp()` | `rng.seed=977`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 58 | Court of the Usurper | `Region.gd` (`RedCourt.tscn`) | Royal eclipse throne court | No `BIOME`; `FinalScenery` `#683e48` / `lane` **cobblestone** (`luminary_marble` unused!) | `FinalScenery.obstacle()` **generic flat slab + 3 buttresses** (`42-47`) | `FinalScenery` brass pipe array (`false_king`), `Architecture.court` | `rng.seed=978`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 59 | Nightmare Sanctum • Blood Court | `Region.gd` (`BloodCourt.tscn`) | Crimson nightmare cathedral | No `BIOME`; `FinalScenery` `#4e203f` / `lane` **cobblestone** (`Painter.gd:37`) | `FinalScenery.obstacle()` **generic flat slab + 3 buttresses** (`42-47`) + `SidePaths` | `FinalScenery` generic pedestals (`blood_west/east/north`, `78-81`), `lamp()` | `rng.seed=979`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 60 | Nightmare Sanctum • Five Effigies | `Region.gd` (`RavenHall.tscn`) | Ritual hall of five witch effigies | No `BIOME`; `FinalScenery` `#372446` / `lane` **cobblestone** (`Painter.gd:37`) | `FinalScenery.obstacle()` **generic flat slab + 3 buttresses** (`42-47`) + `SidePaths` | `FinalScenery` `ravens` pedestals + `12_sheet.png` doubles (`56-71,82-97`), generic pedestal (`altar`) | `rng.seed=980`, `FinalScenery` wall height `3.2–7.0` (`27`) |
| 61 | Somnium • The Last Dream | `Region.gd` (`Fracture.tscn`) | Floating nightmare void | `Somnium.gdshader` plane (`FinalScenery.gd:174-184`). `Terrain.gd:51` & `Region.gd:540` skip ground/lane (`EARTH` under-quad remains) | `FinalScenery.obstacle()` returns early (`FinalScenery.gd:25`) — invisible wall colliders around rim | 5 floating story-event orbs (`185-204`), `DreamRing` (`155-172`) | `rng.seed=981` (unused) |
| 62 | Vespera • Crystal Palace | `Region.gd` (`CrystalPalace.tscn`) | Endgame crystalline epilogue palace | No `BIOME`; **`SG`**; `FinalScenery` `#5284a0` **cobblestone** on ground & lane! | `FinalScenery.obstacle()` **shared 5-box pillar cluster** (`FinalScenery.gd:31-37`) | `FinalScenery` brass pipe array (`crystal`), `DreamRing` (`challenge`), `Residents` `CITIES` | `rng.seed=982`, `FinalScenery` pillar pos/height; `Residents` **`dice.randomize()`** |
| 66 | Skysedge Park | `Skysedge.gd` (`Spirehaven_SkysedgePark.tscn`; `Main.gd:506`) | Elevated marble-and-garden park | Lawn `GREEN` box (`"wash"`), **`lane=MARBLE` (`#b69e86`) -> cobblestone** (`Skysedge.gd:16`, `Painter.gd:37`!) | Custom trees, willows, fountain, iron fence, skyline towers | `Sites.chest` (`park_chest`), benches, `Residents` `CITIES` | `rng.seed=891`, random petals (`49`) & skyline towers (`95-96`); `Residents` **`dice.randomize()`** |
| 67 | The Edge | `StoryHalls.gd` (`Spirehaven_TheEdge.tscn`) | Timber tavern interior under clocktower | Wood/stone tint `#9c846f` -> `"wash"` (`StoryHalls.gd:17`) | `StoryHalls` columns, hearth, booths, bookshelves | `Detail.barrel`, `Scenery.blaze`, `hall()` booths, `lamp()` | `rng.seed=892`, random bookshelf book heights/colors (`StoryHalls.gd:132-133`) |

### Addendum: Extra Scene IDs in `Campaign.ALL_TITLES` (`63–65`, `68`)
- `63` Wayside Camp (`WaysideCamp.gd`) — campfire rest scene.
- `64` Inner passage (`PassageRooms.gd` / `Expedition.gd`) — `PassageRooms.gd:45` hardcodes `mossy_shrine` for **all** passage rooms (even valve works & dream bridge!); `Expedition.gd:48` maps `57,58,71,121,131,158,160,168` to biome textures (leaving `28,35,78,95` unmapped).
- `65` Mayor's Manor (`MayorManor.gd`) — only scene using `assets/pbr/manor_interiors.png` (`MayorManor.gd:69`).
- `68` Cloudwalk Banquet (`StoryHalls.gd`, `Cloudwalk_BanquetHall.tscn`) — masonry `#aaa2a2` -> `"wash"` (`StoryHalls.gd:17`).

---

## 4. Non-Urban Zones Still Receiving Cobblestone Lanes via `Painter.kind()`

`Painter.kind()` (`scripts/Painter.gd:26-37`) returns `"stone"` (`tex_cobblestone.png`) whenever `r.floor_art` is unset and `c == r.get("lane")` (or `ground` for `SG` districts). The **22** `Terrain.BIOMES` districts already escape this (`Painter.gd:27`, `Terrain.gd:5-13`).

**Active non-urban / interior / supernatural zones still textured with cobblestone lanes:**
- **Airship, ship & suspended rigging decks (`theme="deck"`):** `24` (The Kingfisher), `30` (Fogbound Strait), `40` (Cloudwalk · Underside).
- **Indoor rooms, halls, warehouses & casinos:** `22` (Underforge Casino), `23` (Gilded Gear Manor), `25` (Mayor's Hall), `26` (Recon's Workshop — *also `ground`!*), `32` (Ironwall Bailey — *also `ground`!*), `38` (Syndicate Warehouse), `55` (Cinderreach • Council).
- **Fey, dream, nightmare, eclipse & crystal realms:** `34` (Twilight Spire · Cells), `35` (Twilight Spire · Crown), `36` (The Ruined Keep), `37` (Cree · Nightmare), `48` (Carnival of Torment), `49` (The Big Top), `56` (Luminary • The Breach), `57` (Luminary • The Cells), `58` (Court of the Usurper), `59` (Nightmare Sanctum • Blood Court), `60` (Nightmare Sanctum • Five Effigies), `62` (Vespera • Crystal Palace — *also `ground`!*).
- **Fort / wilderness-adjacent & marble park:** `14` (Smugglers' Fort), `66` (Skysedge Park — `Skysedge.gd:16` sets `lane = MARBLE` with no `floor_art`, hitting `Painter.gd:37`!).
- **Port towns with wood theme overridden by cobblestone ground:** `12` (Passage), `13` (Cree) — `FrontierScenery.gd:26-29` sets wood palette, `Painter.gd:37` forces cobblestone ground + lane.
- **Arena & urban-adjacent note:** `11` (`GrandArena.gd:57` uses `STONE` -> cobblestone), `5` (Ironwall Bastion — fortress), `54` (Aether Choir — cathedral interior, also `SG`!).

*(Urban hubs where cobblestone is intentionally appropriate: `0` Emberbrook, `3` Spirehaven, `4` Cinderreach, `9` Underforge, `10` Upper Clockwork Wards. Dead `PLANS` in `Painter.gd:37`: `8, 11, 53`.)*

---

## 5. Inquiry Evidence Sites Still Placed Procedurally on Open Tiles

`Inquiry.refresh()` (`scripts/Inquiry.gd:126-153`) checks `PLACES.has(id)` (`Inquiry.gd:7-18`, **18 fixed cases**). The remaining **63 of 81** cases in `Leads.CASES` call `_evidence_site()` (`Inquiry.gd:105-124`), scanning 32 rays × distances `5–14` for open tiles and spawning the **generic 5-box lectern** (`Inquiry.gd:155-170`).

| Case | District | Anchor Stop | Speaker | Evidence Sources (route 0 / route 1) |
|---:|---:|---|---|---|
| 3 | 0 | `gate` | Arthur | wheel ruts / thorn hedge |
| 4 | 2 | `guard` | Shinjiro | acid scar / compass needle |
| 8 | 3 | `academy` | University porter | credit seal / vault dispatch |
| 10 | 3 | `max` | Max | kitchen docket / pump tally |
| 15 | 10 | `hall` | Registrar | prize charter / team register |
| 17 | 66 | `ribbon` | Recon | bench engraving / gardener's plan |
| 22 | 66 | `gardeners` | Gardener | empty seed tray / porter's slate |
| 23 | 10 | `rail` | Conductor | ticket punch / station die |
| 27 | 12 | `captain` | Captain | dock chain / canal invoice |
| 30 | 30 | `song` | Rybak | vibrating rail / helm cord |
| 32 | 13 | `old_friend` | Rybak | mooring knot / rent board |
| 36 | 14 | `trapdoor` | Max | scuffed rug / cold draft |
| 38 | 13 | `old_friend` | Old friend | family knot / burial roll |
| 41 | 31 | `nyr` | Drover | harness tags / hoof prints |
| 43 | 15 | `outpost` | Outpost keeper | fox sketch / field book spine |
| 44 | 15 | `couriers` | Courier | saddle tag / pine trail |
| 46 | 15 | `spire` | Briar Cantor | briar seal / post stone |
| 47 | 16 | `elder` | Sylvaris | courier wax / council seal |
| 50 | 17 | `shrine` | Shinjiro | offering plate / shrine custom |
| 51 | 17 | `kaede` | Kaede | painted horizon / studio sightline |
| 53 | 17 | `stall` | Rybak | dry kettle / reflected lantern |
| 56 | 17 | `tower` | Shinjiro | broken stem / boot scrape |
| 62 | 18 | `owl` | Eversun | family signet / silent seal |
| 67 | 19 | `chief` | Chieftain | talon marks / shed pinion |
| 69 | 19 | `guide` | Sheriff | tide staff / salt reed |
| 70 | 19 | `pool` | Rybak | silt plume / cold eddy |
| 75 | 21 | `smithy` | Smith | well filter / crusted pipe |
| 76 | 21 | `poster` | Max | muddy notice / patrol tracks |
| 77 | 21 | `crex` | Iziz | quartermaster seal / portrait backing |
| 81 | 5 | `bailey` | Iziz | bailey plan / scorched lintel |
| 84 | 32 | `char` | Char | sealed panel / open panel |
| 85 | 5 | `lookout` | Shinjiro | lookout branch / copper knot |
| 89 | 22 | `bouncer` | Max | cloakroom token / guard roster |
| 90 | 22 | `manifest` | Iziz | barrel stubs / upstairs ledger |
| 92 | 38 | `wharf` | Recon | wharf code / barge lantern |
| 93 | 10 | `manor_gala` | Max | servants' list / freight seal |
| 97 | 23 | `heir` | Ilyra | survivor roll / mooring board |
| 102 | 26 | `suits` | Recon | pressure bath / sleeve joint |
| 103 | 4 | `council` | Rybak | leaf sample / water sample |
| 104 | 25 | `wylde` | Wylde | watch log / hoof marks |
| 106 | 25 | `ledger` | Recon | ration slips / clinic list |
| 107 | 4 | `clinic` | Shinjiro | living bud / portal bark |
| 108 | 26 | `bench` | Recon | collar gauge / mist chamber |
| 110 | 27 | `agovan` | Agovan | silver resonator / ridge echo |
| 116 | 4 | `works` | Recon | repair orders / relief roster |
| 117 | 26 | `bench` | Willow | amber thread / snow print |
| 118 | 4 | `willow` | Rybak | shell cord / mooring song |
| 124 | 43 | `shelter` | Willow | pitch pot / salt rope |
| 125 | 45 | `clara` | Rybak | wet mooring / family marker |
| 126 | 45 | `hearth` | Clara | black stones / shell trail |
| 129 | 4 | `gate_mist` | Iziz | quartz map / margin tracing |
| 132 | 47 | `chief_deep` | Iziz | cup marks / drum beat |
| 133 | 47 | `scout` | Max | fallen loaf / pool reflection |
| 135 | 48 | `turnstile` | Willow | ticket stub / painted palm |
| 140 | 47 | `chief_deep` | Iziz | chalk line / stone rubbing |
| 142 | 50 | `roots` | Druid | pack strap / root scars |
| 144 | 51 | `stone` | Shinjiro | leather loop / stone hand |
| 148 | 17 | `kaede` | Shinjiro | studio easel / letter roll |
| 150 | 4 | `clinic` | Elincia | refugee list / brake cipher |
| 154 | 54 | `register` | Shinjiro | refusal list / prayer margin |
| 156 | 55 | `table` | Agovan | siege timetable / beacon chart |
| 204 | 66 | `gardeners` | Recon | sweeper's pan / scored paving |
| 205 | 50 | `arch` | Tribal envoy | litter gauge / stone clearance |

*(Fixed in `Inquiry.PLACES`: `9, 14, 16, 20, 21, 86, 87, 112, 113, 120, 151, 155, 162, 169, 200, 201, 202, 203`.)*

---

## 6. Prioritized Fix Batches

Each batch is sized for a single focused crew task and verifiable with headless tests + 1280×720 screenshots.

### Batch 1 — Stop Cobblestone Leaks in Non-Urban `Region.gd` & `Skysedge.gd`
- **Files:** `scripts/Terrain.gd:5-13`, `scripts/Painter.gd:26-41`, `scripts/Skysedge.gd:16`, `scripts/Region.gd:433-436`
- **Changes:**
  - Add `luminary_marble` to `Terrain.BIOMES` for `56, 57, 58, 62` (and `54` Aether Choir / `60` or custom tint) — reuses existing `assets/pbr/tex_luminary_marble.jpg` already used in `Expedition.gd:48`.
  - Route deck/room/ship floors (`24, 30, 40`, `25, 26, 32, 38`, `12, 13`) to `tex_wood_planks.png` or `tex_express_decking.jpg` (existing PBR assets) and remove `12, 13, 26, 32, 62` from `Painter.gd:37` ground allowlist.
  - Fix `Skysedge.gd:16` so `MARBLE` resolves to `"wash"`/`luminary_marble` instead of hitting `c==r.get("lane")` cobblestone.
  - Remove dead IDs `7` (`Terrain.BIOMES`/`RURAL`) and `8, 11, 53` (`Painter.gd:37`) or document them clearly.

### Batch 2 — Fix Mismatched `BIOMES` & `RURAL` Grass Scatter
- **Files:** `scripts/Terrain.gd:3-13`, `scripts/Region.gd:572-578`, `assets/pbr/` *(request art if needed)*
- **Changes:**
  - Remove `21` (Ashen Marches) and `27` (Pale Expanse) from `Terrain.RURAL` so green/gold grass tufts stop spawning on ash/mist wastes; tint `19` (Verdancy) grass tufts to match its teal/violet palette.
  - Re-map `2` (Smog-Gate Road -> dirt/mossy trail instead of `solar_sandstone`), `21` (ash/basalt — **ART NEEDED** or darkened slate), `27` (mist plain — **ART NEEDED**), `33` (Xil's Cavern — wet slate/cave floor), `45` (Blackstone Beach — dark volcanic sand/shingle), `51` (Living Stone — carved rough stone instead of royal marble).
  - Add `snow=true` option evaluation for `44` (Temple of Wishes) vestibule or keep glacier-clean interior.

### Batch 3 — Fix Wrong `PLANS` Buildings (`F` Smokestacks), Unrendered `'K'` Tile & `Depths` Themes
- **Files:** `scripts/Region.gd:32, 54, 104, 111, 138`, `scripts/FrontierScenery.gd:3`, `scripts/Depths.gd:24-32`
- **Changes:**
  - Replace the unrendered `'K'` tile in `Region.PLANS[3]` (`Region.gd:32`) with a real landmark/building or open plaza.
  - Replace inappropriate `F` smokestack tiles in `22` (Underforge Casino), `23` (Gilded Gear Manor), `14` (Smugglers' Fort), and `27` (Pale Expanse) with biome-appropriate wall/facade types (`H`/barrels/palisades/boulders).
  - Fix `FrontierScenery.THEMES[37]` (`Cree · Nightmare`: `"club"` -> dream/nightmare palette) and give `36` (Ruined Keep) & `37` (Cree · Nightmare) distinct obstacle geometry in `Depths.gd` instead of Twilight Spire's purple wall block.
  - Fix `PassageRooms.gd:45` so it doesn't hardcode `mossy_shrine` across steam/rail/dream rooms.

### Batch 4 — Differentiate `FinalScenery.gd` Obstacles & Props
- **Files:** `scripts/FinalScenery.gd:24-47, 78-81`
- **Changes:**
  - Break out `44` (Temple of Wishes -> carved ice arches), `51` (Living Stone -> rough stone slabs/roots), `52` (Shrine Ascent -> torii/fox lanterns & cherry trees), `54` (Aether Choir -> arched stained-glass masonry), `55` (War Table -> timber walls), `56–58` (Luminary -> cracked eclipse marble pillars), `59–60` (Nightmare Sanctum -> gothic iron ribs/blood arches), `62` (Crystal Palace -> faceted translucent crystals) out of the generic flat slab fallback (`42-47`) and shared 5-box pillar cluster (`31-37`).
  - Give key altars (`chalice`, `grave`, `stone`, `altar`, `blood_*`) bespoke silhouettes instead of the single shared pedestal (`78-81`).

### Batch 5 — Fix Non-Deterministic `Residents.gd` & Inappropriate Hub Lists
- **Files:** `scripts/Residents.gd:19-20, 34-63`
- **Changes:**
  - Seed `dice` deterministically per district (`dice.seed = 4100 + r.district`) instead of `dice.randomize()` so resident placement is reproducible for tests & screenshots.
  - Remove/gate inappropriate districts from `CITIES`/`TOWNS`: `26` (Recon's 1-room Workshop), `5` (besieged Ironwall Bastion), `45` (Blackstone Beach), `62` (Vespera · Crystal Palace) — or give them custom NPC pools/dialogue.

### Batch 6 — Pin Remaining 63 Procedural `Inquiry` Evidence Sites (3 Sub-Batches)
- **Files:** `scripts/Inquiry.gd:7-18, 105-170`, `scripts/Residents.gd` (uses `Inquiry.reserved_places()`)
- **Suggested split:**
  - **6a (Acts 1–2, 23 cases):** `3,4,8,10,15,17,22,23,27,30,32,36,38,41,43,44,46,47,50,51,53,56,62`
  - **6b (Acts 3–4, 23 cases):** `67,69,70,75,76,77,81,84,85,89,90,92,93,97,102,103,104,106,107,108,110,116,117`
  - **6c (Finale & Special, 17 cases):** `118,124,125,126,129,132,133,135,140,142,144,148,150,154,156,204,205`
- Replace generic 5-box lectern (`Inquiry.gd:155-170`) with story-appropriate props (wagon tracks, kettle, roots, mooring knot, stone hand, etc.), starting with high-visibility hubs (`0,2,3,4,66`) and finale beats (`124,126,144,154`).

### Batch 7 — Clean Up Dead `Region.gd` Overrides & `GrandArena` Outer Floor
- **Files:** `scripts/Region.gd`, `scripts/GrandArena.gd:57`, `scripts/Campaign.gd`
- **Changes:**
  - Prune or mark dead `PLANS`/`STOPS` entries for `7, 8, 11, 28, 29, 39, 53` so future edits always target the live scene scripts (`Continent.gd`, `StoryHalls.gd`, `GrandArena.gd`, `NorthBoundExpress.gd`).
  - Verify `GrandArena.gd` arena floor uses dressed flagstone/sand instead of `STONE` cobblestone fallback (`GrandArena.gd:57`).

---

## 7. Verification Status

- Audit script cross-referenced `Campaign.gd`, `Region.gd`, `Terrain.gd`, `Painter.gd`, `FrontierScenery.gd`, `FinalScenery.gd`, `Depths.gd`, `Sites.gd`, `Residents.gd`, `Leads.gd`, `Inquiry.gd`, `Finale.gd`, and every `scenes/maps/*.tscn` wrapper.
- Zero code edits made (`git diff` untouched from initial state; only `_docs/Placement_And_Biome_Audit.md` created).
