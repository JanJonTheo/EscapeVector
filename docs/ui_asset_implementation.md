# Escape Vector UI Asset Implementation

## Asset-Struktur

Das Asset-Pack wurde in die Godot-Runtime-Struktur normalisiert:

- Runtime-PNGs: `res://assets/ui/escape_vector/png/*.png`
- Manifest: `res://assets/ui/escape_vector/manifest.json`
- Importhinweise: `res://docs/ui_asset_pack_import.md`

Kontaktbögen (`contact_sheet_*.png`) bleiben Referenzmaterial. Sie werden zwar mit den PNGs abgelegt, aber nicht von der Runtime-Registry als Asset-ID freigegeben.

## Registry

`res://scripts/ui/EscapeVectorUiAssets.gd` ist die zentrale Zugriffsschicht.

- `has_asset(id)` prüft registrierte Runtime-IDs.
- `texture(id)` lädt eine `Texture2D`.
- `stylebox(id)` erzeugt eine `StyleBoxTexture` und liest die 9-Slice-Ränder aus dem Manifest.
- `asset_path(id)` liefert den Godot-Pfad für Debugging oder Spezialfälle.

Wichtige ID-Gruppen:

- Panels: `panel_hologlass`, `panel_modal`, `panel_mission_card`, `panel_side_dock`, `panel_tooltip`, `hud_top_bar`, `hud_bottom_bar`
- Buttons: `button_primary_*`, `button_secondary_*`, `button_danger_*`, `button_icon_*`
- Badges/Bars: `badge_escape`, `badge_blockade`, `badge_success`, `badge_danger`, `progress_empty`, `progress_fill_*`
- Board: `cell_neutral`, `cell_dark`, `cell_gate`, `cell_selected`, `cell_legal_move`, `cell_danger`, `cell_last_move`, `board_frame_grid`
- Pieces/VFX: `piece_core`, `piece_escape`, `piece_blockade`, `piece_shadow`, `vfx_selection_ring_*`, `vfx_target_reticle_green`, `vfx_capture_burst_emp`
- Screens: `icon_*`, `role_card_*`, `campaign_node_*`, `tutorial_*`

## UI-Komponenten

Reusable Components liegen unter `res://scripts/ui/components/` und `res://scenes/ui/`:

- `EvPanel` fuer 9-Slice Panel-Varianten.
- `EvButton` fuer Primary, Secondary und Danger Buttons.
- `EvIconButton` fuer quadratische Icon Buttons.
- `EvBadge` fuer Rollen- und Ergebnis-Badges.
- `EvProgressBar` fuer HUD- oder Missionsfortschritt.
- `EvRoleCard` fuer die Rollenwahl.

Texte bleiben echte Godot-Labels oder Button-Text. Die PNGs dienen als skalierbare Hintergruende, Icons, Boardzellen, Figuren und Effekte.

## Eingebundene Szenen

- `HomeScreen`: Asset-Buttons und IconButtons.
- `RoleSelectScreen`: responsive RoleCards mit echten Buttons.
- `GameScreen`: HUD/Footer als 9-Slice Panels, Buttons als Asset-Komponenten.
- `TutorialScreen`: Header/Buttons und Tooltip-Panel nutzen Pack-Assets.
- `ResultsScreen`: Modal-Panel, Buttons und Ergebnis-Badge.
- `CampaignMapScreen`: Panel-Varianten und Sektorknoten-Icons.
- `BoardView`, `PieceView`, `MoveHintView`, `CaptureEffectView`: Boardzellen, Gate-/Move-/Selection-/Capture-Grafiken.

## Layout-Regeln

Screens behalten Container, Anchors und expandierende Controls. Die PNGs werden nicht als starre Fullscreen-UI verwendet. Boards bleiben in `BoardView` zentriert und quadratisch; Figuren und Zielmarker skalieren ueber die Zellgroesse.

## Validierung

`tests/test_ui_assets.gd` prueft Manifest-Laden, zentrale IDs, Texture-Laden, 9-Slice-Margins und dass Kontaktboegen nicht als Runtime-Assets registriert sind.
