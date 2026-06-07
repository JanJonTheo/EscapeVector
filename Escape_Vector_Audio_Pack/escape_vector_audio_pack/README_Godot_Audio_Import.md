# Escape Vector – Procedural Sci‑Fi Audio Pack

Dieses Pack enthält ein vollständiges Audio-Set für den Godot-Prototyp von **Escape Vector**: Hintergrundmusik, UI-Sounds, Move-Sounds, EMP-Klammer, Fang, Hypergate, Sieg/Niederlage und Ambience.

## Inhalt

- **29 Audio-Assets** als OGG für Godot-Runtime und WAV als Source/Backup.
- **5 loopbare Hintergrund-/Ambience-Tracks**.
- **Gameplay-SFX** für Move, Core, Blockade, EMP-Klammer, Capture und Hypergate.
- **UI-SFX** für Buttons, Panels, Back, Tutorial und Warnungen.
- **Godot-Hilfen**: `AudioCatalog.gd`, `AudioManager_EscapeVector.gd`, Codex-Prompt und Manifest.

## Empfohlene Godot-Struktur

Kopiere die OGG-Dateien so, dass sie im Projekt hier liegen:

```text
res://assets/audio/ogg/music/*.ogg
res://assets/audio/ogg/sfx/*.ogg
res://assets/audio/ogg/ui/*.ogg
```

Die WAV-Dateien in `audio/wav_source` sind Masterdateien und müssen nicht in den finalen Mobile-Build.

## Empfohlene Audio-Busse

| Bus | Verwendung | Startwert |
|---|---|---:|
| Music | Hintergrundmusik und Result-Stinger | ca. -8 dB |
| SFX | Gameplay-Sounds, Bewegung, Fang, Hypergate | ca. -3 dB |
| UI | Buttons, Tutorial, Panels, Warnungen | ca. -5 dB |
| Ambience | leise Loops wie Stationsbrummen | ca. -14 dB |

## Loop-Assets

Setze in Godot Looping für diese IDs aktiv:

- `music_menu_orbital_drift_loop`
- `music_gameplay_escape_grid_loop`
- `music_blockade_tension_loop`
- `music_campaign_starmap_loop`
- `ambience_station_hum_loop`

## Event-Zuordnung

| Spiel-Event | Audio-ID |
|---|---|
| Home/Menu | `music_menu_orbital_drift_loop` |
| Gameplay | `music_gameplay_escape_grid_loop` |
| Kampagnenkarte | `music_campaign_starmap_loop` |
| Bedrohung / fast gefangener Core | `music_blockade_tension_loop` |
| Sieg-Screen | `music_victory_stinger` |
| Niederlage-Screen | `music_defeat_stinger` |
| Button Hover | `ui_button_hover` |
| Button Press | `ui_button_press` |
| Panel öffnen/schließen | `ui_panel_open`, `ui_panel_close` |
| Figur auswählen | `sfx_piece_select` |
| Standardzug | `sfx_move_vector_slide` |
| Core-Zug | `sfx_move_core_glide` |
| Blockade-Zug | `sfx_move_blockade_thrust` |
| Ungültiger Zug | `sfx_invalid_move` |
| EMP lädt | `sfx_emp_clamp_charge` |
| EMP-Klammer schließt | `sfx_capture_emp_clamp` |
| Einheit entfernt | `sfx_capture_burst` |
| Sprungtor öffnet | `sfx_hypergate_open` |
| Core entkommt | `sfx_core_escape` |
| Kurzer Sieg/Niederlage | `sfx_victory_short`, `sfx_defeat_short` |
| Tutorial-Hinweis | `sfx_tutorial_ping` |
| Mission freigeschaltet | `sfx_mission_unlock` |

## Ursprung

Alle Audios in diesem Pack wurden prozedural synthetisiert und speziell für dieses Projekt erzeugt. Es wurden keine externen Samples, Soundbibliotheken oder Musikstücke verwendet.
