# Escape Vector UI Styleguide

## Reference Status

`docs/reference_mockups/` is reserved for the PNG mockups described in the implementation plan. No mockup PNGs were present during this phase, so the current UI translates the documented art direction into a reusable Godot theme and procedural screen backdrop. Future PNGs should be treated as reference or temporary backgrounds, not as flattened full-screen UI.

## Layout Rules

- Screens are `Control` roots with full-viewport anchors.
- Use `MarginContainer`, `VBoxContainer`, `HBoxContainer`, `GridContainer`, and expandable spacers instead of fixed pixel positions.
- Keep touch targets at least 56 px tall; primary role/menu buttons use larger minimums.
- The gameplay board sits in an expanding `Control` slot. `BoardView` fills that slot and draws the square board centered inside the available area, so phone, landscape, and tablet layouts keep the board large without stretching cells.
- HUD and footer are shallow full-width panels, not nested card stacks.
- Text uses fixed theme sizes and truncation where needed; do not scale font size from viewport width.

## Visual Direction

- Base surface: near-black graphite, not pure blue.
- Primary accent: cyan for system/grid/escape signals.
- Secondary accent: amber for core, warnings, and current action.
- Threat accent: red for blockade and invalid actions.
- Corners/jump gates should read as active cyan hardware.
- The center/core should remain visually warm and easy to locate.

## Screen Roles

- `HomeScreen.tscn`: brand-first entry screen with a single primary start action.
- `CampaignMapScreen.tscn`: ten sector buttons generated from `data/levels/*.json`, plus a details panel for role, mission, difficulty, and unlock state.
- `RoleSelectScreen.tscn`: two large touch-friendly role buttons.
- `GameScreen.tscn`: compact HUD, large centered board, compact action footer.
- `TutorialScreen.tscn`: guided board slot plus bottom overlay; step content and allowed interactions come from `data/tutorial/tutorial_steps.json`.
- `ResultsScreen.tscn`: winner, move count, captured unit count, selected perspective, replay/home actions.

## Asset Rules

- Put reference PNGs in `docs/reference_mockups/`.
- Put reusable UI resources in `assets/ui/`.
- Put campaign level data in `data/levels/*.json`; do not hard-code sector content in UI scripts.
- Do not implement screens as static screenshot backgrounds.
- When a PNG is used temporarily as a background, keep all buttons, labels, board, and interaction layers as real Godot UI nodes.
