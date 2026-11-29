# Factorio 2.1 – Mod-Ports

Dies sind Factorio Mods die am 29.11.2026 noch nicht auf 2.1 geupdatet wurden

11 Mods, die unter Factorio 2.1 nicht mehr geladen haben, portiert auf 2.1 inklusive Bugfixes.

## Aufbau

```
mods/      Quellcode aller 11 Mods (Originalnamen, so wie sie im Mod-Ordner liegen würden)
tools/     Test- und Build-Skripte
CHANGES.md Was pro Mod geändert wurde und warum
```

## Git-Historie

| Commit | Inhalt |
|---|---|
| 1 | Die Original-2.0-Versionen, unverändert |
| 2 | Alle 2.1-Anpassungen und Bugfixes |
| 3 | Test-Tools, README, CHANGES |

Alle Code-Änderungen ansehen:

```bash
git diff HEAD~2 HEAD~1            # kompletter Diff Original -> 2.1
git diff HEAD~2 HEAD~1 -- mods/beltcounter2   # nur eine Mod
```

## Tests (lokal)

Factorio selbst wird **nicht** gebraucht. Die Tools simulieren das Laden von Factorio (Settings- und Data-Stage) mit Lua 5.2,
der Lua-Version von Factorio, auf Basis der offiziellen Prototyp-Daten (github.com/wube/factorio-data, aktuell 2.1.25).

```bash
tools/setup.sh                 # einmalig: factorio-data + flib klonen, lupa installieren
python3 tools/run.py           # Data-Stage aller Mods + Validierung
OVERRIDES='{"load-furn-legacy": true}' python3 tools/run.py    # mit geänderten Startup-Settings
python3 tools/control_smoke.py # lädt jede control.lua mit nachgebauter Runtime-API
python3 tools/build.py         # baut die Upload-Zips nach dist/
```

`run.py` prüft unter anderem:
- Lua-Fehler beim Laden (settings/data/data-updates/data-final-fixes)
- Rezepte mit dem in 2.1 entfernten `category` (wird von 2.1 stillschweigend ignoriert)
- unbekannte Rezept-, Crafting-, Fuel- und Resource-Kategorien
- fehlende Items und Fluids in Rezepten, Techs und `place_result`/`minable`
- in 2.1 entfernte Prototyp-Properties (Liste in `tools/validate.lua`)
- ob jede `__mod__/...`-Grafik- oder Sounddatei der Mods wirklich existiert

**Grenzen:** Die Engine-eigene Prototyp-Validierung (Typen, Pflichtfelder, Sprite-Größen) und das Verhalten im laufenden Spiel
(control.lua-Events) werden nicht vollständig simuliert. Deshalb unbedingt im echten Spiel testen.

## Upload-Versionen

`tools/build.py` erzeugt umbenannte Forks (`<Name>-21fix`) mit:
- `factorio_version: 2.1`, `base >= 2.1.0`
- `! <Originalname>` (verhindert, dass Original und Fork gleichzeitig aktiv sind)
- Credits/Link zum Original in Titel und Beschreibung, Changelog-Eintrag
- interne `__Name__`-Pfade auf den neuen Namen umgeschrieben
- RampantResources: `migrates_from`, damit die gespeicherten Daten übernommen werden

`simhelper` behält seinen Namen (andere Mods hängen namentlich davon ab) und ist nicht zum Hochladen gedacht.

Prototyp-Namen (Gebäude, Items, Rezepte) und Setting-Namen sind unverändert, d. h. bestehende Spielstände
und Mod-Einstellungen bleiben erhalten.
