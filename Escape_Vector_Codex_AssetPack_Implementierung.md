# Escape Vector – Codex-Anweisung zur Implementierung des Godot UI Asset Packs

Kopiere den folgenden Prompt in Codex, idealerweise als `/goal`, nachdem das Asset Pack in deinem Godot-Projekt liegt.

---

## Codex-Prompt

```text
/goal
Implementiere das Escape-Vector-Godot-UI-Asset-Pack sauber in dieses Godot-4.x-Projekt.

Ziel:
Die vorhandenen photorealistischen PNG-Assets sollen nicht als starre Screen-Mockups eingebaut werden, sondern als wiederverwendbares, responsives UI-System für Godot: Theme, Komponenten, Board-Visuals, Spielfiguren, HUD, Tutorial-Overlays und VFX. Die Tafl-/Escape-Vector-Regellogik darf dabei nicht verändert werden.

Kontext:
- Projekt: Escape Vector, mobiles/tabletoptimiertes 2D-/2.5D-Taktikspiel in Godot 4.x.
- Asset-Pack enthält PNGs mit transparentem Hintergrund, `manifest.json` und `README_Godot_Import.md`.
- Erwartete Asset-Struktur, bevorzugt:
  - `res://assets/ui/escape_vector/png/*.png`
  - `res://assets/ui/escape_vector/manifest.json`
  - `res://docs/ui/README_Godot_Import.md` oder `res://docs/ui_asset_pack_import.md`
- Falls die Assets aktuell woanders liegen, suche nach `manifest.json`, `contact_sheet_all.png` und Dateien wie `button_primary_idle_9slice_560x128.png`. Verschiebe/kopiere die Assets nur innerhalb des Godot-Projekts. Erzeuge keine Fake-Assets.
- Die Kontaktblätter `contact_sheet_*.png` sind nur Referenzen und dürfen nicht als Runtime-UI verwendet werden.

Wichtige Architekturregeln:
- `scripts/domain/` und die Spielregeln bleiben unverändert.
- UI darf Regelzustände visualisieren, aber keine Spielregeln berechnen.
- Text bleibt in Godot-Labels/Buttons, nicht in PNGs, damit Lokalisierung und Responsive Layout möglich bleiben.
- Keine harte Vollbild-UI als einzelne PNG-Datei.
- Nutze Control-Nodes, Container, Anchors und Theme-/StyleBox-Ressourcen.
- Verwende typed GDScript, wo es praktikabel ist.
- Keine externen Add-ons ohne Rückfrage.
- Alle Pfade müssen `res://`-kompatibel sein.

Asset-Kategorien und Verwendung:
1. Panels / HUD / Cards / Badges / Bars
   - Dateien mit `_9slice_` als `StyleBoxTexture` verwenden.
   - Slice-Margins aus `manifest.json` lesen.
   - Beispiele:
     - `panel_hologlass_9slice_1024x512.png` → große PanelContainer-Flächen
     - `panel_modal_frame_9slice_960x640.png` → Dialoge / Results
     - `panel_tooltip_9slice_560x260.png` → Tutorial-Hinweise
     - `hud_top_bar_9slice_1600x220.png` → Game-HUD oben
     - `hud_bottom_action_bar_9slice_1600x260.png` → Game-HUD unten
     - `role_card_escape_9slice_640x860.png` → Rollenkarte Escape
     - `role_card_blockade_9slice_640x860.png` → Rollenkarte Blockade

2. Buttons
   - Für Textbuttons bevorzugt normale Godot-`Button`-Controls mit StyleBoxTexture-Overrides verwenden.
   - Button-Sets:
     - Primary: `button_primary_idle/hover/pressed/disabled_9slice_560x128.png`
     - Secondary: `button_secondary_idle/hover/pressed/disabled_9slice_560x128.png`
     - Danger: `button_danger_idle/hover/pressed_9slice_560x128.png`
   - Für reine Icon-Buttons kann `TextureButton` genutzt werden:
     - `button_icon_idle/hover/pressed/disabled_9slice_160x160.png`
     - Icons liegen als `icon_*.png` vor.

3. Board-Zellen
   - `cell_neutral_160.png`
   - `cell_dark_160.png`
   - `cell_gate_hyperjump_160.png`
   - `cell_selected_160.png`
   - `cell_legal_move_160.png`
   - `cell_danger_160.png`
   - `cell_last_move_160.png`
   - Optional: `board_frame_grid_9x9_1440.png` nur als dekorativer Rahmen, nicht als alleinige Spiellogik-Fläche.

4. Spielfiguren
   - Core: `piece_core_ai_orb_256.png`, selected: `piece_core_ai_orb_selected_256.png`
   - Escort: `piece_escape_escort_drone_256.png`, selected: `piece_escape_escort_drone_selected_256.png`
   - Blockade: `piece_blockade_hunter_drone_256.png`, selected: `piece_blockade_hunter_drone_selected_256.png`
   - Schatten: `piece_shadow_soft_256.png`

5. VFX / Tutorial / Campaign
   - Auswahlringe: `vfx_selection_ring_cyan_320.png`, `vfx_selection_ring_orange_320.png`
   - Legal move: `vfx_target_reticle_green_320.png`
   - Capture: `vfx_capture_burst_emp_512.png`, `vfx_emp_clamp_horizontal_640x160.png`, `vfx_emp_clamp_vertical_160x640.png`
   - Zugpfad: `vfx_move_path_line_640x96.png`
   - Gates: `vfx_hypergate_swirl_320.png`
   - Tutorial: `tutorial_arrow_right_320x220.png`, `tutorial_tap_hand_256.png`
   - Campaign: `campaign_node_available_220.png`, `campaign_node_completed_220.png`, `campaign_node_locked_220.png`, `campaign_route_line_640x96.png`

Aufgaben:

A) Asset-Struktur normalisieren
1. Prüfe, ob `assets/ui/escape_vector/png/` existiert und die PNGs enthält.
2. Stelle sicher, dass `manifest.json` unter `assets/ui/escape_vector/manifest.json` liegt.
3. Verschiebe `README_Godot_Import.md` nach `docs/ui_asset_pack_import.md`, falls noch nicht vorhanden.
4. Belasse `contact_sheet_*.png` im Asset-Ordner oder verschiebe sie nach `docs/reference_mockups/`, markiere sie aber im Code als `reference_only` und lade sie nicht zur Laufzeit.

B) UI-Asset-Registry erstellen
Erstelle `scripts/ui/EscapeVectorUiAssets.gd` mit `class_name EscapeVectorUiAssets`.

Die Registry soll:
- zentrale Pfade zu allen relevanten Assets bereitstellen,
- `manifest.json` laden können,
- 9-Slice-Margins aus dem Manifest nutzen,
- StyleBoxTexture für 9-Slice-Assets erzeugen,
- Texturen über stabile IDs laden,
- Kontaktblätter aus Runtime-Lookups ausschließen,
- verständliche Fehler ausgeben, wenn Assets fehlen.

Mindest-API:
```gdscript
class_name EscapeVectorUiAssets
extends RefCounted

const ASSET_ROOT := "res://assets/ui/escape_vector"
const PNG_ROOT := "res://assets/ui/escape_vector/png"
const MANIFEST_PATH := "res://assets/ui/escape_vector/manifest.json"

static func texture(asset_id: String) -> Texture2D:
    # asset_id z.B. "button_primary_idle", "piece_core", "cell_gate"
    # gibt Texture2D zurück oder push_error + null

static func stylebox(asset_id: String) -> StyleBoxTexture:
    # asset_id für 9-Slice-Assets
    # nutzt Margins aus Manifest oder hinterlegte Fallbacks

static func has_asset(asset_id: String) -> bool:
    # true, wenn Pfad existiert
```

Wichtige IDs:
- `panel_hologlass`, `panel_hologlass_small`, `panel_modal`, `panel_mission_card`, `panel_side_dock`, `panel_tooltip`, `panel_warning`, `hud_top_bar`, `hud_bottom_bar`
- `button_primary_idle`, `button_primary_hover`, `button_primary_pressed`, `button_primary_disabled`
- `button_secondary_idle`, `button_secondary_hover`, `button_secondary_pressed`, `button_secondary_disabled`
- `button_danger_idle`, `button_danger_hover`, `button_danger_pressed`
- `button_icon_idle`, `button_icon_hover`, `button_icon_pressed`, `button_icon_disabled`
- `cell_neutral`, `cell_dark`, `cell_gate`, `cell_selected`, `cell_legal_move`, `cell_danger`, `cell_last_move`, `board_frame_grid`
- `piece_core`, `piece_core_selected`, `piece_escape`, `piece_escape_selected`, `piece_blockade`, `piece_blockade_selected`, `piece_shadow`
- `icon_play`, `icon_tutorial`, `icon_settings`, `icon_back`, `icon_close`, `icon_audio_on`, `icon_role_escape`, `icon_role_blockade`, `icon_campaign`, `icon_retry`, `icon_home`, `icon_pause`, `icon_confirm`, `icon_cancel`, `icon_ai_core`
- `vfx_selection_ring_cyan`, `vfx_selection_ring_orange`, `vfx_target_reticle_green`, `vfx_capture_burst_emp`, `vfx_emp_clamp_horizontal`, `vfx_emp_clamp_vertical`, `vfx_move_path_line`, `vfx_hypergate_swirl`
- `tutorial_arrow_right`, `tutorial_tap_hand`
- `campaign_node_available`, `campaign_node_completed`, `campaign_node_locked`, `campaign_route_line`
- `role_card_escape`, `role_card_blockade`, `divider_hologram_line`

C) Godot-Theme und wiederverwendbare UI-Komponenten erstellen
Erstelle, falls nicht vorhanden:
- `themes/escape_vector_theme.tres`
- `scenes/ui/EvPanel.tscn`
- `scenes/ui/EvButton.tscn`
- `scenes/ui/EvIconButton.tscn`
- `scenes/ui/EvBadge.tscn`
- `scenes/ui/EvProgressBar.tscn`
- `scenes/ui/EvRoleCard.tscn`
- passende Scripts in `scripts/ui/components/`

Komponentenverhalten:
1. `EvButton`
   - basiert auf `Button`, nicht auf einer Text-im-Bild-Lösung.
   - Export-Enum `variant`: `PRIMARY`, `SECONDARY`, `DANGER`.
   - Setzt StyleBoxTexture für normal/hover/pressed/disabled.
   - Mindesthöhe etwa 56–72 dp/px im mobilen Layout, aber skalierbar.

2. `EvIconButton`
   - entweder `TextureButton` oder `Button` + Icon-TextureRect.
   - Nutzt Icon-Button-Rahmen und separates Icon.
   - Export-Property `icon_id`.

3. `EvPanel`
   - basiert auf `PanelContainer`.
   - Export-Enum `variant`: `HOLOGLASS`, `MODAL`, `MISSION_CARD`, `SIDE_DOCK`, `TOOLTIP`, `WARNING`, `HUD_TOP`, `HUD_BOTTOM`.
   - Wendet passende StyleBoxTexture an.

4. `EvBadge`
   - Panel/Label-Kombination für Statusanzeigen wie Escape, Blockade, Erfolg, Gefahr.

5. `EvProgressBar`
   - nutzt Empty-Bar und Fill-Texturen.
   - Export-Enum `fill_variant`: `CYAN`, `AMBER`, `ORANGE`.
   - Keine Logik für Spielerwerte; nur visuelle Anzeige über `value`/`max_value`.

6. `EvRoleCard`
   - Rollenkarte für Escape oder Blockade.
   - Verwendet Card-Background, Role-Icon und Textlabels.
   - Muss responsive bleiben.

D) Board-Visuals anbinden
Passe vorhandene Board-/Game-Szenen an, ohne Spielregeln zu ändern:
- `BoardView.tscn` / `BoardView.gd`
- `CellView.tscn` / `CellView.gd`
- `PieceView.tscn` / `PieceView.gd`
- `MoveHintView.tscn` / `MoveHintView.gd`
- `CaptureEffectView.tscn` / `CaptureEffectView.gd`

Anforderungen:
1. `CellView` verwendet die passenden Cell-Texturen für Zustände:
   - neutral, dark, gate, selected, legal_move, danger, last_move.
2. Eckfelder/Sprungtore bekommen zusätzlich `vfx_hypergate_swirl`; optional leicht rotieren.
3. `PieceView` bildet Piece-Typen auf Texturen ab:
   - Core, Escort, Blockade, jeweils normal/selected.
4. `piece_shadow` wird unter Figuren als optionaler Schatten angezeigt.
5. Auswahlring und Legal-Move-Reticle werden als Overlay visualisiert, nicht als Regelzustand.
6. Capture-Effekt:
   - bei horizontaler Klammer `vfx_emp_clamp_horizontal`, bei vertikaler Klammer `vfx_emp_clamp_vertical`.
   - zusätzlich kurzer Burst mit `vfx_capture_burst_emp`.
   - Effekt darf nicht blockieren, wenn keine Animation verfügbar ist.

E) Bestehende Screens visuell aktualisieren
Binde die Assets ein in:
- `HomeScreen.tscn`
- `RoleSelectScreen.tscn`
- `GameScreen.tscn` / HUD
- `TutorialScreen.tscn` / Overlay
- `ResultsScreen.tscn`
- optional `CampaignMapScreen.tscn`

Vorgaben:
1. HomeScreen
   - großes holografisches Panel,
   - Primary Button für „Start“,
   - Secondary Button für „Tutorial“,
   - Icon-Buttons für Settings/Audio.
2. RoleSelectScreen
   - zwei `EvRoleCard`s: Escape und Blockade,
   - Rolle wird per Button/Card gewählt,
   - keine harten Pixelpositionen.
3. GameScreen
   - HUD top/bottom mit `hud_top_bar` und `hud_bottom_bar`,
   - Board bleibt quadratisch und touchfreundlich,
   - Side-Dock nur auf Tablet/landscape anzeigen, sonst einklappen oder unten platzieren.
4. TutorialScreen
   - Tooltip-Panel,
   - Tap-Hand und Pfeil als Overlay,
   - Buttons/Labels bleiben echte Godot Controls.
5. ResultsScreen
   - Modal-Panel,
   - Success/Danger Badge,
   - Retry/Home/Continue Buttons.
6. CampaignMapScreen
   - Campaign Nodes als TextureButtons oder Sprite2D + Button-Hitbox,
   - Route-Line zwischen Nodes, skalierbar/rotierbar.

F) Responsive Layout
Implementiere Layout so, dass mindestens diese Größen funktionieren:
- Phone Portrait: 1080×1920
- Phone Landscape: 1920×1080
- Tablet Landscape: 2560×1600
- Tablet Portrait: 1600×2560

Regeln:
- Board immer quadratisch halten.
- Keine UI außerhalb Safe Margins.
- Buttons ausreichend groß für Touch.
- Keine Texte in PNGs.
- Verwende Container (`VBoxContainer`, `HBoxContainer`, `GridContainer`, `MarginContainer`, `PanelContainer`, `AspectRatioContainer`), Anchors und Size Flags.

G) Validierung und Tests
Füge mindestens einen leichten Asset-Test hinzu:
- `tests/test_ui_assets.gd`

Der Test soll prüfen:
- Manifest kann gelesen werden.
- Wichtige Asset-IDs existieren.
- StyleBoxTexture wird für 9-Slice-Assets erzeugt.
- Kontaktblätter werden nicht als Runtime Asset registriert.

Füge den Test in `tests/run_tests.gd` ein, falls ein Testsystem existiert. Falls kein Testsystem existiert, erstelle ein minimales headless ausführbares Testskript, ohne bestehende Tests zu zerstören.

Führe aus oder dokumentiere, warum nicht ausführbar:
```bash
godot --headless --path . -s tests/run_tests.gd
```

H) Dokumentation
Erstelle oder aktualisiere:
- `docs/ui_asset_implementation.md`

Inhalt:
- Asset-Struktur
- Registry-IDs
- 9-Slice-Regeln
- Wie man `EvButton`, `EvPanel`, `EvIconButton`, `EvRoleCard` verwendet
- Welche Dateien nur Referenz sind
- Kurzer QA-Abschnitt für Phone/Tablet

Definition of Done:
- Godot-Projekt startet ohne fehlende Asset-Fehler.
- UI-Assets liegen unter `res://assets/ui/escape_vector/`.
- `EscapeVectorUiAssets.gd` existiert und lädt Texturen/StyleBoxes zentral.
- 9-Slice-Assets nutzen Margins aus `manifest.json` oder dokumentierte Fallbacks.
- Wiederverwendbare UI-Komponenten existieren und werden in mindestens HomeScreen, RoleSelectScreen, GameScreen/HUD und ResultsScreen genutzt.
- Board-Zellen, Piece-Texturen und wichtige VFX sind an BoardView/PieceView/CaptureEffectView angebunden.
- Keine Spielregel-Dateien in `scripts/domain/` wurden geändert, außer es gab bereits vorher einen zwingenden Compile-Fehler durch Imports.
- Tests laufen oder die Gründe für nicht ausführbare Tests sind klar dokumentiert.
- `docs/ui_asset_implementation.md` beschreibt die Nutzung.

Arbeitsweise:
1. Zuerst Projekt- und Asset-Struktur inspizieren.
2. Kurzen Plan mit betroffenen Dateien ausgeben.
3. Kleine, nachvollziehbare Änderungen machen.
4. Danach Tests/Validierung ausführen.
5. Am Ende Zusammenfassung mit geänderten Dateien, offenen Punkten und manueller QA-Checkliste liefern.
```

---

## Optionale Ergänzung für `AGENTS.md`

Füge diesen Block in die vorhandene `AGENTS.md` ein, damit Codex die Asset-Regeln dauerhaft beachtet:

```markdown
## Escape Vector UI Asset Pack Rules

- Runtime UI assets live under `res://assets/ui/escape_vector/png/`.
- `res://assets/ui/escape_vector/manifest.json` is the source of truth for 9-slice margins.
- Do not bake text into PNGs. Use Godot Label/Button text for localization and responsiveness.
- Use normal Godot `Button` controls plus `StyleBoxTexture` for text buttons.
- Use `TextureButton` only for icon-only buttons or campaign nodes.
- Files named `contact_sheet_*.png` are reference-only and must not be used as runtime UI.
- Keep game rules in `scripts/domain/` independent from UI assets.
- Board visuals may read game state but must not compute rules.
- Prefer reusable scenes/components over duplicating asset setup in each screen.
- Phone portrait, phone landscape, tablet portrait, and tablet landscape must remain usable.
```

---

## Kürzerer Prompt für einzelne Codex-Runs

Wenn du Codex nicht im Goal-Modus nutzt, verwende diesen kompakten Prompt:

```text
Implementiere das Escape-Vector-UI-Asset-Pack in Godot. Suche das Asset-Pack mit `manifest.json` und den PNGs, normalisiere es nach `res://assets/ui/escape_vector/png/`, erstelle `scripts/ui/EscapeVectorUiAssets.gd`, nutze 9-Slice-Margins aus dem Manifest für `StyleBoxTexture`, erstelle wiederverwendbare UI-Komponenten (`EvButton`, `EvPanel`, `EvIconButton`, `EvBadge`, `EvProgressBar`, `EvRoleCard`) und binde die Assets in HomeScreen, RoleSelectScreen, GameScreen/HUD, TutorialScreen, ResultsScreen sowie BoardView/PieceView/CaptureEffectView ein. Keine Änderungen an `scripts/domain/`. Kontaktblätter sind reference-only. Texte bleiben echte Godot Controls. Erstelle `docs/ui_asset_implementation.md` und einen Test `tests/test_ui_assets.gd`, der Manifest, zentrale Asset-IDs und StyleBox-Erzeugung prüft. Danach `godot --headless --path . -s tests/run_tests.gd` ausführen oder dokumentieren, warum das nicht möglich ist.
```
