# Escape Vector

Escape Vector is a Godot 4.6 mobile/tablet tactical board game prototype.

The current implementation contains the Phase 1 pure domain rules engine for a 9x9 asymmetric escape-and-blockade board game. UI scenes are intentionally minimal until the rule layer is stable.

## Setup

- Open this folder in Godot 4.6 or newer.
- Main scene: `res://scenes/Main.tscn`

## Tests

Run the rule tests from the project root:

```powershell
godot --headless --path . -s tests/run_tests.gd
```

