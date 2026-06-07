# Escape Vector - Codex Project Instructions

## Project

Escape Vector is a Godot 4.6 mobile/tablet tactical board game inspired by Hnefatafl. The player either escorts a central AI Core to a corner jump gate or commands a blockade trying to immobilize the Core.

## Coding Rules

- Use typed GDScript where practical.
- Keep domain and game rules independent from scenes and UI.
- Do not change rules unless `docs/rules_spec.md` is updated in the same change.
- Prefer small scripts with clear responsibility.
- Avoid hard-coded pixel layouts in UI; use Control containers, anchors, and responsive layout.
- All new rule behavior needs tests in `tests/`.
- Do not use C# unless explicitly requested.
- Do not add third-party addons without documenting why.

## Architecture

- `scripts/domain`: pure game logic.
- `scripts/game`: controllers, presenters, AI.
- `scripts/ui`: screens and overlays.
- `scenes/game`: reusable board and piece scenes.
- `scenes/screens`: full screens.
- `data`: JSON level/tutorial data.
- `docs/reference_mockups`: visual reference only.

## Escape Vector UI Asset Pack Rules

- Runtime UI assets live under `res://assets/ui/escape_vector/`.
- Use `scripts/ui/EscapeVectorUiAssets.gd` as the central registry for UI PNGs, icons, board cells, pieces, VFX, and 9-slice StyleBoxTexture creation.
- Do not runtime-load `contact_sheet_*.png`; they are reference-only.
- Keep UI text in real Godot `Label` or `Button` controls. Do not bake labels into full-screen PNGs.
- Prefer reusable components in `scripts/ui/components/` and `scenes/ui/` for panels, buttons, icon buttons, badges, progress bars, and role cards.
- Board visuals may use asset-pack textures, but rules stay in `scripts/domain`.

## Validation

Before finishing rule work, run or report why you could not run:

```powershell
godot --headless --path . -s tests/run_tests.gd
```
