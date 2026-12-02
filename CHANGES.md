# Änderungen pro Mod

Grundlage: Factorio 2.1.25 (Modding-Changelog + API-Doku). Alle Mods: `factorio_version` → 2.1.

## Electric Furnaces · FasterRoboportChargingUpdated · UltimateBeltsSpaceAge
Keine Code-Änderung nötig, nur die Versionsangabe.

## TheBigFurnace-Fork
- `data.lua`: Rezepte `category = "big-smelting"` → `categories = {"big-smelting"}`.
  2.1 hat `RecipePrototype::category` entfernt und ignoriert es stillschweigend. Ohne Fix landen die Rezepte in der
  Standardkategorie „crafting“ und lassen sich in Assemblern oder per Hand herstellen.
- `control.lua` hat toten Code (`event.created_entity` gibt es seit 2.0 nicht mehr, `on_built` ist nicht definiert).
  Unverändert gelassen, weil er nie ausgeführt wird.

## Load-Furn-2-SpaceAgeFix
- `prototypes/furnaces/recipes.lua`: „cool“ (Holz → Kohle), „steel-plate2“ und Ofen-Rezepte auf `categories` umgestellt.
  `add_furnace_recipe{category=...}` bleibt ein Funktionsparameter.
- `recipesFix.lua` / `data-final-fixes.lua`: Der Legacy-Modus las `recipe.category` der Vanilla-Rezepte. Die heißt in 2.1 `categories`,
  deshalb wurden keine Rezepte mehr erkannt. Dafür gibt es jetzt die neue Hilfsfunktion `advfurn_recipe_in_categories`.
- **Alter Bug seit 2.0:** `snapping.lua` + `control.lua` rechneten mit 8 Richtungen (0/2/4/6). Seit 2.0 gibt es 16 Richtungen
  (N=0, O=4, S=8, W=12). Dadurch funktionierten Loader-Snapping und das Be- und Entladen von Waggons nur nach Norden.
  Jetzt wird `defines.direction.*` verwendet.
- Neues `on_configuration_changed`: baut den Waggon/Loader-Cache neu auf, weil alte Saves noch die alten Richtungswerte gespeichert haben.
- `snapping.lua`: `entity.neighbours` (entfernt) → `entity.underground_belt_neighbour`.

## PipeVisualizer-Updated
- 2.1 hat `LuaEntity::fluidbox` / `LuaFluidBox` entfernt. Neues Modul `scripts/fluid-compat.lua` bildet die benutzten Funktionen
  auf die neuen LuaEntity-Methoden ab (`fluids_count`, `has_fluid_segment`, `get_fluid_segment_id`,
  `get_fluid_box_pipe_connections`, `get_fluid_segment_fluid`, `get_fluid`). Es arbeitet zustandslos, weil die
  Entity-Daten in `storage` liegen und dort keine Funktionen gespeichert werden dürfen.
- `PipeConnection.target` ist in 2.1 direkt die `LuaEntity` → `connection.target.owner` → `connection.target`.
- Bug: `if (not fluid_segment_id == "none")` war immer false (Operator-Präzedenz), daher wurde bei „color by fluid“ nie der
  Segment-Inhalt benutzt. Jetzt steht dort `~=`. Die gleiche Konstruktion in Zeile ~105 (Skip-Logik) ist bewusst unverändert,
  weil eine Korrektur dort das Iterationsverhalten ändern würde.
- **2.4.7:** Absturz beim Laden im echten Spiel: `module __flib__.migration not found`. Die flib-Version für 2.1 enthält
  dieses Modul nicht mehr. Die sechs benutzten flib-Module (`migration`, `math`, `queue`, `bounding-box`, `position`, `table`,
  MIT-Lizenz) und `black.png` liegen jetzt in `scripts/flib/` bzw. `graphics/flib-black.png`. flib ist keine Abhängigkeit mehr.

## Lighted-Poles-Plus
- `control.lua`: `lamp.minable = false` → `lamp.minable_flag = false` (Schreibzugriff auf `minable` wurde in 2.1 entfernt → Laufzeitfehler).

## RampantResources
- `control.lua` `onInit`: übernimmt `storage._migrated["RampantResources"]`, das per `migrates_from` aus der Original-Mod kommt.
  Ohne das würde der Fork beim ersten Laden alle unendlichen Ressourcen neu auswürfeln.

## beltcounter2
- **Alter Bug seit 2.0:** Die Mod schrieb in `global`. Das heißt seit 2.0 `storage`, `global` war nur eine normale, nicht
  gespeicherte Lua-Tabelle. Nach dem Laden eines Saves zählten bestehende Belt-Counter nicht mehr.
  Fix: `global = storage` (auch in den Lifecycle-Events, siehe `lib/lib_control.lua`). Die eigenen Handler, die `storage`
  in `on_load` beschrieben hätten (verboten), sind entfernt. Sie wurden ohnehin von der lib überschrieben.
- Neu: `rescan_beltcounters()` registriert bei init/Update alle vorhandenen Counter neu.
- `lib/lib_control.lua`: `e.minable=` → `minable_flag`, `fluidbox[1]` → `get_fluid(1)`, `remove_fluid{...}` → `extract_fluid{...}`.

## big-heat-furnace
- `adamofacts.lua` (Hilfsbibliothek): `category` → `categories`, `fuel_category` → `fuel_categories`. Die Mod selbst nutzt nur
  `Adamo.energy.multiply`, die Stellen sind also defensiv. Übrige Altlasten der Bibliothek (`probability`, `catalyst_amount`)
  werden nicht ausgeführt und sind unverändert.

## simhelper
- `modloader.lua`: Sandbox reicht `storage` statt `global` durch (beide Namen funktionieren).
