# Shadows Over Spirehaven — Full Location & Single-Click Audit (All 173 Entries)

This audit extends `_docs/Acts_1-4_Audit.md` across **all 173 campaign entries** (indices `0–172`, covering `Campaign.gd` + `Finale.gd`) and verifies unique walkable locations, Aether-Lantern save points, map connections, and removal of non-travel single-click story beats.

## Summary of Changes

### 1. Extracted All 9 Shared `PassageRooms` Wings into Unique Dungeon Scenes
Previously, 9 major dungeon sequences shared `scenes/maps/PassageRooms.tscn` (`stage 64`). Each now has its own `.tscn` scene in `scenes/dungeons/` with `wing_key` and bespoke themed architecture (`PassageRooms.decorate_wing()`), an Aether-Lantern save/rest point, supply chest, bridge puzzle, and navmesh verification:

| Step | Scene | Title | Theme & Unique Set-Pieces |
|---|---|---|---|
| 13 | `scenes/dungeons/Underforge_ValveWorks.tscn` | Underforge • Valve Works | Overhead pressure manifold, brass gears, cooling drums |
| 45 | `scenes/dungeons/Whisperwood_FoxPaths.tscn` | Whisperwood • Fox Paths | Vermilion shrine gates framing the route |
| 63 | `scenes/dungeons/Kokoro_InariShrine.tscn` | Kokoro no Jundi • Inari Shrine | Cherry canopy and twin spirit lanterns |
| 79 | `scenes/dungeons/Ironwall_Breach.tscn` | Ironwall • The Breach | Rampart battlements, siege banners, gear emblems |
| 91 | `scenes/dungeons/Syndicate_PowderVault.tscn` | Crystal Smuggling Vault | Glowing crystal crates, barrels, containment chutes |
| 100 | `scenes/dungeons/Cinderreach_LostPlatforms.tscn` | Cinderreach • Lost Platforms | Iron platform arches and hanging station lamps |
| 105 | `scenes/dungeons/Cinderreach_SignalTower.tscn` | Cinderreach • Signal Tower | Semaphore gantries and glowing cyan signal lamps |
| 114 | `scenes/dungeons/MountainForge_MechanCore.tscn` | Mountain Forge • Mechan Core | Stamping pistons, ember conduits, foundry gears |
| 172 | `scenes/dungeons/NightmareSanctum_LastAscent.tscn` | Nightmare Sanctum • Last Ascent | Floating dream monoliths and twilight beacons |

Combined with the 12 `Expedition.gd` dungeons and `Spirehaven_GrandArena` / `FortLight_Citadel` / `MountainForge_Foundry`, all 24 dungeon/citadel encounters in `scenes/dungeons/` are unique scenes.

### 2. Added Walkable `Cloudwalk_BanquetHall.tscn` (Step 19)
Previously, step 19 (`banquet`) was a single-click transition from the Grand Arena lift straight to Spirehaven Quay.
- Added `scenes/towns/Cloudwalk_BanquetHall.tscn` (`stage 68`, using `StoryHalls.gd`).
- Features a gilded feast table with candelabra and plum pudding trays, tall mist-lit skyline backdrop, Sir Alek Alaine, Lady Elincia, Gala musicians, an Aether-Lantern save point, and lift connection back to `Crownspire` / `Spirehaven`.
- Preserves `Campaign.STEPS.size() == 173` and keeps existing save progress numbers unchanged.

### 3. Enlarged Cramped Hubs & Added Aether-Lantern Save Points
- Enlarged `TownHall` (`stage 25`) and `Workshop` (`stage 26`) from `5x3` to `7x5`, and `WarTable` (`stage 55`) from `7x5` to `9x7`.
- Added working, navmesh-reachable Aether-Lantern save points (`lantern`) to:
  - `Spirehaven_SkysedgePark.tscn` (`stage 66`)
  - `Cloudwalk_BanquetHall.tscn` (`stage 68`)
  - `TownHall.tscn` (`stage 25`)
  - `Workshop.tscn` (`stage 26`)
  - `OtherSpire.tscn` (`stage 50`) has a separate Aether-Lantern one tile east of the Supply Post. At step 145, `LocationsAudit` checks the path from `banner` and opens all three Save / Load slots through `interact()`. Closing the menu leaves the satchel in inventory and delivery pending.
  - `WarTable.tscn` (`stage 55`)
  - `RedCourt.tscn` (`stage 58`)
  - `BloodCourt.tscn` (`stage 59`)
  - `RavenHall.tscn` (`stage 60`)
  - `CrystalPalace.tscn` (`stage 62`)

### 4. Eliminated Remaining Finale In-Place Single-Click Events
- **Step 145** (`OtherSpire` / `supply_post` → `roots` — Return the supply bag): Added a distinct walkable **Supply Post** distribution rack (`(0, 0, 16)`, southern alcove off the main crossing in `OtherSpire`, stage `50`) with brass-bound timber canopy, moss-green druid lanterns, flanking crate/barrel, and dynamic `DeliveredSatchel` mesh. Returning from `StoneCell` (`banner`) now directs `objective()`, `waypoint()`, `QuestJournal.next_stop()`, and `FieldMarker` to `supply_post` first; talking to `roots` beforehand directs the party to the supply post without advancing or consuming item `67` (`Druid's Satchel`). Unpacking the satchel at `supply_post` consumes item `67` once, sets `Druid_Supplies_Delivered`, reveals the satchel/flasks on the rack, and switches the objective back to `roots` to unlock step `146` (`arch`). Preserves `Campaign.STEPS.size() == 173` and full compatibility with existing step `145` saves.
- **Step 162** (`RedCourt` / `sister` — Convince Vorastrix): Added two-route investigation in `Leads.gd` + `Inquiry.gd` (`silver armor clasp` vs `false decree`, expert: Okarthel) with an alternative deduction (`Expose the missing oath from Perth`).
- **Step 165** (`BloodCourt` / `blood_west` — Western Blood Lock): Added interactive `FieldPuzzle.gd` sequence trial.
- **Step 166** (`BloodCourt` / `blood_east` — Eastern Blood Lock): Added interactive `FieldPuzzle.gd` sequence trial.
- **Step 169** (`RavenHall` / `altar` — Offer the green orb): Added two-route investigation in `Leads.gd` + `Inquiry.gd` (`altar socket` vs `five-heart echo`, expert: Shinjiro) with an alternative deduction (`Anchor the harmonic ring through Belladonna's dream`), preserving Luna's altar confession text required by canon checks.

### 5. World Map & Region Chart Fixes
- Added missing `Chart.REGIONS` mappings in `scripts/Chart.gd`:
  - `65: 0` (`MayorManor` → Emberbrook)
  - `68: 3` (`Cloudwalk_BanquetHall` → Spirehaven)
- Note: All remaining direct interactions in the audit are ordinary map-to-map travel exits/departures (e.g., `SmogGateRoad → WorldMap`, `Passage → Strait`, `FortLight → Choir`). No non-travel single-click story beats remain.

## Verification
- `Godot_v4.8-stable_win64_console.exe --headless --quit`: exit 0, zero parse/compile errors.
- `tests/LocationsAudit.tscn`: verifies all 9 unique `PassageRooms` scenes, `Cloudwalk_BanquetHall`, all new Aether-Lantern save points, navmesh reachability, puzzles `165/166`, leads `162/169`, `Chart.REGIONS` mappings, and the full `StoneCell → OtherSpire` step `145` supply-post handoff (blocks early `roots` completion, reload compatibility, single satchel consumption, idempotent repeat visit, and `146` unlock).
- `tests/StoryReview.tscn`: PASS.
- `tests/FinaleCheck.tscn` & `tests/Acts.tscn`: run headlessly to verify all investigations, reachability, combat, and epilogue flow.
