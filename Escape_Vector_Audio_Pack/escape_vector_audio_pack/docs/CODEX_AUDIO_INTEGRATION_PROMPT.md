/goal
Integriere das Escape Vector Audio Pack in das bestehende Godot-4-Projekt.

Kontext:
- Die OGG-Dateien sollen unter `res://assets/audio/ogg/` liegen.
- `audio_manifest.json` enthält IDs, Loop-Flags, empfohlene Busse und Startlautstärken.
- `godot/AudioCatalog.gd` enthält eine zentrale Pfad-Registry.
- Regeln/RulesEngine bleiben audiofrei. Audio wird in UI, Controller oder Presenter ausgelöst.

Aufgaben:
1. Kopiere `godot/AudioCatalog.gd` nach `res://assets/audio/godot/AudioCatalog.gd` oder passe den Preload-Pfad im AudioManager an.
2. Kopiere `godot/AudioManager_EscapeVector.gd` nach `res://scripts/autoload/AudioManager.gd` und registriere es als Autoload `AudioManager`.
3. Lege Audio-Busse an: `Music`, `SFX`, `UI`, `Ambience`.
4. Verbinde UI-Events:
   - Hover: `ui_button_hover`
   - Press: `ui_button_press`
   - Back: `ui_back`
   - Panel open/close: `ui_panel_open`, `ui_panel_close`
5. Verbinde Gameplay-Events:
   - Figur auswählen: `sfx_piece_select`
   - normaler Zug: `sfx_move_vector_slide`
   - Core-Zug: `sfx_move_core_glide`
   - Blockade-Zug: `sfx_move_blockade_thrust`
   - ungültiger Zug: `sfx_invalid_move`
   - EMP lädt: `sfx_emp_clamp_charge`
   - EMP-Fang: `sfx_capture_emp_clamp`, optional zusätzlich `sfx_capture_burst`
   - Sprungtor: `sfx_hypergate_open`
   - Core entkommt: `sfx_core_escape`
6. Verbinde Musik:
   - HomeScreen: `music_menu_orbital_drift_loop`
   - GameScreen: `music_gameplay_escape_grid_loop`
   - CampaignMapScreen: `music_campaign_starmap_loop`
   - kritische Bedrohung optional: `music_blockade_tension_loop`
   - Results Win: `music_victory_stinger`
   - Results Loss: `music_defeat_stinger`
7. Stelle sicher, dass alle Manifest-Assets mit `loop: true` in Godot als Loop laufen.

Definition of done:
- Projekt startet ohne fehlende Audio-Resource-Fehler.
- `AudioManager.play_music(...)`, `play_sfx(...)`, `play_ui(...)` funktionieren.
- HomeScreen, GameScreen und ResultsScreen lösen passende Musik/Stinger aus.
- Captures, Moves und UI-Buttons triggern SFX.
- Keine direkten absoluten Dateipfade außerhalb von `res://`.
