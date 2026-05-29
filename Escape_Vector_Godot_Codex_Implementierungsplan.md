# Escape Vector – Godot-Implementierungsplan mit Codex-Prompting

Stand: 26. Mai 2026

## 1. Zielbild

Escape Vector wird als mobile/tablet-fähiges 2D-/2.5D-Taktikspiel in Godot umgesetzt. Der spielbare Kern basiert auf asymmetrischen Tafl-Regeln: Eine Fluchtseite versucht, einen KI-Kern aus einer Orbitalblockade zu einem von vier Sprungtoren zu bringen; die Blockadeseite versucht, den Kern durch Einkesseln zu deaktivieren.

Die vorhandenen PNG-Mockups dienen als Art-Direction-Referenz, Pitch-Material und teilweise als temporäre UI-/Splash-Assets. Sie ersetzen nicht die eigentlichen Ingame-Elemente, die modular in Godot gebaut werden.

## 2. Empfohlener MVP-Scope

### MVP-Funktionen

- Lokales 1-gegen-1 auf einem 9×9-Gitter.
- Rollenwahl: Fluchtseite oder Blockade.
- Vollständige Bewegungslogik, Fanglogik, Sieg-/Niederlage-Erkennung.
- Touch-Input: Figur antippen, gültige Felder anzeigen, Ziel antippen.
- Visuelle Zugvorschau, EMP-Klammer-VFX, einfache Sound-/Haptik-Hooks.
- Tutorial mit fünf How-To-Schritten.
- Einfacher KI-Gegner als späterer MVP+-Schritt.
- Android-Testbuild; iOS vorbereiten, aber erst nach stabiler Android-Version priorisieren.

### Nicht im MVP

- Online-Multiplayer.
- Monetarisierung.
- Umfangreiche 3D-Modelle.
- Prozedurale Kampagne.
- Persistente Meta-Progression außer einfacher Level-/Tutorial-Fortschritt.

## 3. Präzise Regeldefinition für die erste Implementierung

### Brett

- Größe: 9×9.
- Koordinaten: `Vector2i(x, y)`, `x` und `y` jeweils 0–8.
- Sprungtore/Ecken: `(0,0)`, `(8,0)`, `(0,8)`, `(8,8)`.
- Startzentrum: `(4,4)`.

### Parteien und Figuren

- `Side.ESCAPE`: KI-Kern + Eskorten.
- `Side.BLOCKADE`: Drohnen.
- `PieceType.CORE`: einzige Figur, die durch Erreichen einer Ecke gewinnt.
- `PieceType.ESCORT`: normale Fluchtfigur.
- `PieceType.DRONE`: normale Blockadefigur.

### Startaufstellung

Escape:

- Core: `(4,4)`
- Escorts: `(4,3)`, `(4,5)`, `(3,4)`, `(5,4)`, `(3,3)`, `(3,5)`, `(5,3)`, `(5,5)`

Blockade:

- Oben: `(3,0)`, `(4,0)`, `(5,0)`, `(4,1)`
- Unten: `(3,8)`, `(4,8)`, `(5,8)`, `(4,7)`
- Links: `(0,3)`, `(0,4)`, `(0,5)`, `(1,4)`
- Rechts: `(8,3)`, `(8,4)`, `(8,5)`, `(7,4)`

### Bewegung

- Alle Figuren ziehen orthogonal beliebig weit wie ein Turm im Schach.
- Figuren dürfen nicht über andere Figuren springen.
- Nur der KI-Kern darf auf ein Sprungtor/Eckfeld ziehen.
- Andere Figuren dürfen Sprungtore nicht betreten.
- Eine Figur darf nur auf ein leeres Feld ziehen.

### Fangen normaler Figuren

Nach jedem Zug werden in den vier orthogonalen Richtungen Fangmuster geprüft:

- Eine gegnerische Nicht-Core-Figur wird gefangen, wenn sie direkt neben der gezogenen Figur steht und auf der gegenüberliegenden Seite direkt eine weitere eigene Figur steht.
- Beispiel: eigene Figur – gegnerische Figur – eigene Figur.
- Gefangene Figuren werden nach dem Zug entfernt.
- Mehrfachfang durch einen Zug ist erlaubt.

### KI-Kern-Fang

- Der KI-Kern wird gefangen, wenn alle vier orthogonalen Nachbarfelder entweder von Blockade-Drohnen besetzt oder durch den Brettrand blockiert sind.
- Zusätzlich muss der KI-Kern null legale Züge haben.
- Dadurch ist die Siegbedingung klar testbar und vermeidet vage „keine Flucht mehr möglich“-Heuristiken.

### Siegbedingungen

- Escape gewinnt sofort, wenn der KI-Kern ein Eckfeld erreicht.
- Blockade gewinnt sofort, wenn der KI-Kern gefangen ist.
- Optionaler Draw-Timer für spätere Version: Remis nach 80 Halbzügen ohne Fang.

## 4. Godot-Architektur

### Grundsatz

Die Spiellogik wird von der Darstellung getrennt. Regeln und Spielzustand liegen in reinen GDScript-Klassen ohne Szene-Abhängigkeit. Dadurch kann Codex gezielt Tests erzeugen, Logik refaktorieren und Bugs reproduzieren, ohne UI-Dateien anfassen zu müssen.

### Ordnerstruktur

```text
escape-vector/
  project.godot
  AGENTS.md
  README.md
  docs/
    game_design.md
    rules_spec.md
    codex_prompts.md
    reference_mockups/
      00_cover_key_art_mockup.png
      01_phone_home_screen_mockup.png
      ...
  assets/
    textures/
    ui/
    vfx/
    audio/
  data/
    levels/
      level_001_default.json
    tutorial/
      tutorial_steps.json
  scenes/
    Main.tscn
    screens/
      HomeScreen.tscn
      RoleSelectScreen.tscn
      GameScreen.tscn
      TutorialScreen.tscn
      ResultsScreen.tscn
      CampaignMapScreen.tscn
    game/
      BoardView.tscn
      CellView.tscn
      PieceView.tscn
      MoveHintView.tscn
      CaptureEffectView.tscn
  scripts/
    autoload/
      App.gd
      SceneRouter.gd
      SaveStore.gd
      AudioManager.gd
    domain/
      EVEnums.gd
      PieceState.gd
      GameState.gd
      Move.gd
      RulesEngine.gd
      CaptureResolver.gd
      WinConditionResolver.gd
      LevelFactory.gd
    game/
      GameController.gd
      TurnManager.gd
      InputController.gd
      BoardPresenter.gd
      AiPlayer.gd
    ui/
      HomeScreen.gd
      GameHud.gd
      TutorialOverlay.gd
      ResultsScreen.gd
  tests/
    run_tests.gd
    test_rules_engine.gd
    test_capture_resolver.gd
    test_win_conditions.gd
  builds/
    android/
    desktop/
```

### Domain-Klassen

`GameState.gd`

- Brettgröße.
- Aktive Partei.
- Array/Dictionary aller Figuren.
- Zughistorie.
- Status: running, escape_win, blockade_win, draw.

`RulesEngine.gd`

- `get_legal_moves(state, piece_id) -> Array[Move]`
- `is_move_legal(state, move) -> bool`
- `apply_move(state, move) -> GameState`
- Gibt neuen Zustand zurück, statt Zustand unkontrolliert zu mutieren.

`CaptureResolver.gd`

- Prüft nach einem Zug normale Sandwich-Fänge.
- Liefert Liste gefangener Figuren-IDs.

`WinConditionResolver.gd`

- Prüft Core-Ecke.
- Prüft Core-Capture.

`LevelFactory.gd`

- Erzeugt Startzustand aus JSON oder aus Default-Layout.

### Szenen

`Main.tscn`

- Root für App-Start.
- Lädt HomeScreen.

`GameScreen.tscn`

- Enthält BoardView, GameHud, Overlay-Layer, VFX-Layer.
- Keine Regelberechnung direkt in UI-Knoten.

`BoardView.tscn`

- Zeichnet Raster, Zellen, Sprungtore, Zentrum.
- Kennt nur visuelle Koordinaten und Presenter-Daten.

`PieceView.tscn`

- Visuelle Repräsentation einer Figur.
- Animationen: selected, moved, captured, idle.

## 5. Produktionsphasen

## Phase 0 – Repo, Dokumente und Codex-Leitplanken

### Ziel

Repository und Codex-Kontext so vorbereiten, dass jede spätere Codex-Aufgabe konsistente Ergebnisse liefert.

### Deliverables

- Godot-Projekt mit leerer Main-Szene.
- `AGENTS.md` mit Projektregeln.
- `docs/rules_spec.md` mit der oben definierten Regelbasis.
- `docs/game_design.md` mit Pitch, Rollen, visueller Richtung.
- Mockups in `docs/reference_mockups/`.

### Codex-Prompt

```text
/goal
Du arbeitest in einem Godot-4.6-Projekt namens Escape Vector. Erstelle die Projektgrundstruktur für ein mobiles 2D-Taktikspiel. Lege Ordner für docs, assets, data, scenes, scripts und tests an. Erstelle README.md, docs/game_design.md, docs/rules_spec.md und AGENTS.md. Nutze die im Prompt angehängte Regeldefinition und schreibe sie sauber in docs/rules_spec.md. Erzeuge noch keine komplexe Spiellogik. Definition of done: Projekt lässt sich in Godot öffnen, Main.tscn existiert, README beschreibt Setup und Testbefehle.
```

## Phase 1 – Reine Regel-Engine

### Ziel

Das Spiel muss in der Konsole/testbar funktionieren, bevor UI gebaut wird.

### Deliverables

- `EVEnums.gd`
- `PieceState.gd`
- `Move.gd`
- `GameState.gd`
- `RulesEngine.gd`
- `CaptureResolver.gd`
- `WinConditionResolver.gd`
- Testskripte für Startposition, legale Züge, Fänge, Core-Flucht, Core-Capture.

### Codex-Prompt

```text
Implementiere die reine Domain-Logik für Escape Vector in scripts/domain. Verwende typed GDScript. Keine UI, keine Szenenabhängigkeit. Lies docs/rules_spec.md und halte dich exakt daran. Schreibe zusätzlich tests/test_rules_engine.gd, tests/test_capture_resolver.gd und tests/test_win_conditions.gd sowie tests/run_tests.gd als SceneTree-Skript. Die Tests sollen über `godot --headless --path . -s tests/run_tests.gd` ausführbar sein. Brich die Arbeit in kleine Dateien auf und erkläre am Ende, welche Regeln durch Tests abgedeckt sind.
```

### Abnahmekriterien

- Default-Setup erzeugt 1 Core, 8 Escorts, 16 Drones.
- Nicht-Core-Figuren dürfen nicht auf Eckfelder ziehen.
- Fänge funktionieren in allen vier Richtungen.
- Mehrfachfang funktioniert.
- Escape-Sieg wird sofort erkannt.
- Blockade-Sieg wird erkannt, wenn Core vierseitig blockiert und ohne legalen Zug ist.

## Phase 2 – BoardView und lokale Spielsteuerung

### Ziel

Die Regel-Engine wird spielbar visualisiert.

### Deliverables

- `GameScreen.tscn`
- `BoardView.tscn`
- `CellView.tscn`
- `PieceView.tscn`
- `GameController.gd`
- `InputController.gd`
- `BoardPresenter.gd`

### Codex-Prompt

```text
Baue eine spielbare lokale Godot-Szene für Escape Vector. Nutze die bestehende Domain-Logik aus scripts/domain. Erstelle GameScreen.tscn mit BoardView, HUD-Platzhaltern und Touch-/Maus-Input. Beim Antippen einer Figur der aktiven Partei sollen gültige Zielzellen hervorgehoben werden; beim Antippen eines Zieles wird der Move angewendet. BoardView darf nur visualisieren und Input weitergeben, die Regeln bleiben in RulesEngine. Erstelle einfache Platzhalter-Grafiken mit ColorRect/TextureRect, keine finalen Assets nötig.
```

### Abnahmekriterien

- Partie auf Desktop per Maus spielbar.
- Partie auf Touchscreen-Emulation bedienbar.
- Illegaler Zug wird visuell abgelehnt.
- Gefangene Figuren verschwinden nach dem Zug.
- Siegscreen wird bei Flucht oder Core-Capture angezeigt.

## Phase 3 – Sci-Fi-UI und Mockup-Übertragung

### Ziel

Die vorhandenen photorealistischen Mockups werden in ein umsetzbares UI-System übersetzt.

### Deliverables

- HomeScreen, RoleSelectScreen, ResultsScreen.
- UI-Theme mit Sci-Fi-Look.
- Importierte Referenz-PNGs als Styleguide oder temporäre Splash-/Background-Texturen.
- Responsive Layout für 9:16, 16:9, 16:10.

### Codex-Prompt

```text
Übertrage die Art-Direction aus docs/reference_mockups in ein Godot-UI-System. Erstelle HomeScreen, RoleSelectScreen und ResultsScreen als Control-Szenen. Nutze keine fest codierten Pixelpositionen, sondern Container, Anchors und responsive Layouts. Das Gameplay-Board soll auf Phone und Tablet zentriert, groß und touchfreundlich bleiben. Nutze vorhandene PNGs nur als Referenz bzw. temporären Hintergrund, nicht als komplette starre UI. Dokumentiere die Layout-Regeln in docs/ui_styleguide.md.
```

### Abnahmekriterien

- UI skaliert auf 1080×1920, 1920×1080 und 2048×1536.
- Board bleibt bedienbar und nicht zu klein.
- Ergebnisbildschirm zeigt Sieger, Zugzahl, gefangene Einheiten.

## Phase 4 – Tutorial / How-To

### Ziel

Die fünf How-To-Screens werden interaktiv statt nur statisch.

### Deliverables

- `TutorialScreen.tscn`
- `TutorialOverlay.gd`
- `data/tutorial/tutorial_steps.json`
- Geführte Mini-Szenarien: Ziel, Bewegung, Fang, Flucht, Rollenwahl.

### Codex-Prompt

```text
Implementiere ein interaktives Tutorial für Escape Vector mit fünf Schritten: Ziel, Bewegung, Fang, Flucht, Rollenwahl. Nutze data/tutorial/tutorial_steps.json für Texte und Schrittlogik. Jeder Schritt soll ein kleines vorbereitetes Board-Setup laden und nur die relevanten Interaktionen erlauben. Nach erfolgreicher Aktion geht es zum nächsten Schritt. Halte Tutorial-Logik getrennt von RulesEngine; RulesEngine darf nicht verändert werden, außer Tests zeigen einen Regelbug.
```

### Abnahmekriterien

- Tutorial kann komplett ohne Vorwissen absolviert werden.
- Jeder Schritt hat eine klare Erfolgserkennung.
- Nutzer kann Tutorial überspringen.

## Phase 5 – KI-Gegner

### Ziel

Ein einfacher, glaubwürdiger Singleplayer-Modus.

### KI-Ansatz

- Zuerst heuristische Ein-Zug-KI.
- Danach Minimax mit Alpha-Beta, Tiefe 2–4.
- Mobile-Schutz: Maximalzeit pro KI-Zug, z. B. 300–700 ms.

### Heuristik Escape

- Nähe des Core zum nächsten Sprungtor.
- Anzahl offener Fluchtlinien.
- Anzahl verbleibender Escorts.
- Vermeidung direkter Fangmuster.

### Heuristik Blockade

- Nähe der Drohnen zum Core.
- Anzahl blockierter Core-Nachbarfelder.
- Drohende Core-Flucht blockieren.
- Fänge priorisieren.

### Codex-Prompt

```text
Implementiere AiPlayer.gd für Escape Vector. Verwende die vorhandene RulesEngine, generiere alle legalen Züge für die aktive Seite und wähle einen Zug per Heuristik. Baue danach optional eine Minimax-Suche mit Alpha-Beta und einstellbarer Tiefe. Die KI darf GameState nicht mutieren, sondern arbeitet mit Kopien/Resultaten aus RulesEngine.apply_move. Schreibe Tests für: KI findet sofortigen Escape-Win, KI blockiert sichtbaren Escape-Win, KI nimmt einen sicheren Fang.
```

### Abnahmekriterien

- KI-Züge wirken nachvollziehbar.
- KI blockiert offensichtliche Fluchten.
- Keine UI-Freezes bei KI-Zug.

## Phase 6 – Kampagnenkarte und Leveldaten

### Ziel

Eine kleine vertikale Slice-Kampagne mit Sektoren.

### Deliverables

- `CampaignMapScreen.tscn`
- `data/levels/level_001_default.json` bis `level_010_*.json`
- SaveStore für Fortschritt.

### Codex-Prompt

```text
Erstelle eine einfache Kampagnenstruktur für Escape Vector. Leveldaten liegen in data/levels/*.json und enthalten Boardgröße, Startpositionen, Spielrolle, Schwierigkeitsgrad, Missionsziel und Freischaltbedingung. Implementiere CampaignMapScreen mit 10 Sektorknoten und SaveStore für freigeschaltete Level. Nutze JSON-Dateien, damit Level ohne Codeänderung angepasst werden können.
```

### Abnahmekriterien

- Level 1 ist immer offen.
- Nach Sieg wird nächstes Level freigeschaltet.
- Fortschritt bleibt nach App-Neustart erhalten.

## Phase 7 – Polish: VFX, Audio, Haptik, UX

### Ziel

Aus dem Prototyp wird ein präsentabler Vertical Slice.

### Deliverables

- EMP-Klammer-VFX bei Fang.
- Hover/Selection/Move-Preview-Animationen.
- Simple AudioManager-Hooks.
- Haptik-Hooks für mobile Geräte, optional deaktivierbar.
- Accessibility: reduzierte Effekte, klare Kontraste, Tutorial wiederholbar.

### Codex-Prompt

```text
Polishe den spielbaren Escape-Vector-Prototypen. Füge AnimationPlayer/Tween-basierte Bewegungs-, Auswahl- und Fanganimationen hinzu. Implementiere CaptureEffectView für EMP-Klammer-VFX. Erstelle AudioManager-Hooks für select, move, capture, win, lose. Effekte müssen optional abschaltbar sein. Die Regel-Engine darf nicht verändert werden.
```

## Phase 8 – Build, QA und Release-Vorbereitung

### Ziel

Testbarer Android-Build und klare Checklisten für spätere iOS-/Store-Releases.

### Deliverables

- Export-Preset Android.
- Debug-APK.
- QA-Matrix für Geräte und Auflösungen.
- Performance-Budget.

### QA-Checkliste

- 9:16 Phone, 19.5:9 Phone, 16:10 Tablet, 4:3 Tablet.
- 30/60 FPS stabil im Gameplay.
- Keine unlesbaren UI-Texte.
- Tutorial vollständig spielbar.
- KI-Zug dauert unter Zielbudget.
- App kann während Partie pausiert und wieder aufgenommen werden.

### Codex-Prompt

```text
Bereite Escape Vector für einen Android-Debugbuild vor. Prüfe project.godot, Export-Preset, Main-Szene, Autoloads und Asset-Pfade. Erstelle docs/qa_checklist.md mit Geräteliste, Smoke Tests und bekannten Risiken. Füge Makefile- oder Shell-Kommandos hinzu für: Tests ausführen, Projekt checken, Android-Debug exportieren. Keine Store-Metadaten und keine Monetarisierung implementieren.
```

## 6. AGENTS.md-Vorschlag

```markdown
# Escape Vector – Codex Project Instructions

## Project
Escape Vector is a Godot 4.6 mobile/tablet tactical board game inspired by Hnefatafl. The player either escorts a central AI Core to a corner jump gate or commands a blockade trying to immobilize the Core.

## Coding rules
- Use typed GDScript where practical.
- Keep domain/game rules independent from scenes and UI.
- Do not change rules unless docs/rules_spec.md is updated in the same commit.
- Prefer small scripts with clear responsibility.
- Avoid hard-coded pixel layouts in UI; use Control containers, anchors and responsive layout.
- All new rule behavior needs tests in tests/.
- Do not use C# unless explicitly requested.
- Do not add third-party addons without documenting why.

## Architecture
- scripts/domain: pure game logic.
- scripts/game: controllers, presenters, AI.
- scripts/ui: screens and overlays.
- scenes/game: reusable board and piece scenes.
- scenes/screens: full screens.
- data: JSON level/tutorial data.
- docs/reference_mockups: visual reference only.

## Validation
Before finishing a task, run or describe:
- `godot --headless --path . -s tests/run_tests.gd`
- If UI changed: open GameScreen.tscn and verify board interaction.
- If export changed: verify export preset and document manual steps.
```

## 7. Codex-Prompting-Regeln

### Gute Prompt-Struktur

1. Kontext: Projekt, Dateien, Regelquelle.
2. Aufgabe: exakt eine Phase oder ein Modul.
3. Grenzen: was Codex nicht anfassen soll.
4. Abnahmekriterien: konkrete Tests/Verhalten.
5. Ausgabe: kurze Zusammenfassung, geänderte Dateien, Teststatus.

### Beispiel-Masterprompt für längere Arbeit

```text
/goal
Ziel: Baue einen spielbaren Vertical Slice von Escape Vector in Godot 4.6.

Kontext:
- Escape Vector ist ein mobiles 2D-Taktikspiel auf einem 9×9-Gitter.
- Regeln stehen in docs/rules_spec.md und müssen exakt eingehalten werden.
- Domain-Logik liegt in scripts/domain und darf keine UI-Abhängigkeiten haben.
- UI und Szenen liegen in scenes/ und scripts/ui bzw. scripts/game.

Definition of done:
1. Startscreen -> Rollenwahl -> GameScreen funktioniert.
2. Eine lokale Partie ist mit Maus/Touch spielbar.
3. Legal Moves, Captures, Escape-Win und Blockade-Win funktionieren.
4. Tests laufen über `godot --headless --path . -s tests/run_tests.gd`.
5. Tutorial mit mindestens drei interaktiven Schritten existiert.
6. README enthält Setup, Testbefehl und bekannte Einschränkungen.

Arbeitsweise:
- Erst planen, dann Dateien ändern.
- Kleine, testbare Schritte.
- Nach jeder größeren Änderung Tests ausführen oder erklären, warum nicht.
- Keine Online-Multiplayer- oder Monetarisierungsfeatures.
```

## 8. Risiken und Gegenmaßnahmen

| Risiko | Gegenmaßnahme |
|---|---|
| Codex vermischt UI und Regeln | Domain/UI-Trennung in AGENTS.md und Prompts wiederholen |
| Regeln werden versehentlich geändert | rules_spec.md als Quelle der Wahrheit, Tests für Kernfälle |
| Mobile UI wird zu klein | Responsive Layout früh testen, Board als zentrales Element priorisieren |
| KI-Zug friert App ein | Zeitlimit, niedrige Tiefe, später Thread/inkrementelle Suche |
| PNG-Mockups verleiten zu starrer UI | Mockups nur als Referenz, echte UI modular bauen |
| Export-Probleme Android/iOS | Früh Debug-Export testen, Export-Presets versionieren |

## 9. Empfohlener Zeitplan für Vertical Slice

| Woche | Ergebnis |
|---|---|
| 1 | Projektstruktur, AGENTS.md, Regel-Engine, Tests |
| 2 | Spielbares Board, lokale Partie, Win/Lose |
| 3 | Sci-Fi-UI, Home/Role/Results, Responsive Layout |
| 4 | Tutorial, erste KI, VFX/Audio-Hooks |
| 5 | Kampagnenkarte mit 5–10 Leveln, SaveStore |
| 6 | Polish, QA, Android-Debugbuild, Pitch-fähiger Vertical Slice |

## 10. Nächster konkreter Schritt

Starte mit Phase 0 und Phase 1. Ohne getestete Regel-Engine wird jede spätere UI-Arbeit fragil. Der erste sinnvolle Codex-Run sollte ausschließlich Projektstruktur, Regel-Spezifikation, Domain-Klassen und Tests erzeugen.
