extends Node

# Generated path catalog for Escape Vector audio assets.
const ASSETS := {
    "music_menu_orbital_drift_loop": {"path": "res://assets/audio/ogg/music/music_menu_orbital_drift_loop.ogg", "bus": "Music", "loop": true, "volume_db": -8 },
    "music_gameplay_escape_grid_loop": {"path": "res://assets/audio/ogg/music/music_gameplay_escape_grid_loop.ogg", "bus": "Music", "loop": true, "volume_db": -8 },
    "music_blockade_tension_loop": {"path": "res://assets/audio/ogg/music/music_blockade_tension_loop.ogg", "bus": "Music", "loop": true, "volume_db": -8.5 },
    "music_campaign_starmap_loop": {"path": "res://assets/audio/ogg/music/music_campaign_starmap_loop.ogg", "bus": "Music", "loop": true, "volume_db": -7.5 },
    "ambience_station_hum_loop": {"path": "res://assets/audio/ogg/sfx/ambience_station_hum_loop.ogg", "bus": "Ambience", "loop": true, "volume_db": -14 },
    "music_victory_stinger": {"path": "res://assets/audio/ogg/music/music_victory_stinger.ogg", "bus": "Music", "loop": false, "volume_db": -5 },
    "music_defeat_stinger": {"path": "res://assets/audio/ogg/music/music_defeat_stinger.ogg", "bus": "Music", "loop": false, "volume_db": -5 },
    "sfx_piece_select": {"path": "res://assets/audio/ogg/sfx/sfx_piece_select.ogg", "bus": "SFX", "loop": false, "volume_db": -3.5 },
    "sfx_move_vector_slide": {"path": "res://assets/audio/ogg/sfx/sfx_move_vector_slide.ogg", "bus": "SFX", "loop": false, "volume_db": -3.5 },
    "sfx_move_core_glide": {"path": "res://assets/audio/ogg/sfx/sfx_move_core_glide.ogg", "bus": "SFX", "loop": false, "volume_db": -3.5 },
    "sfx_move_blockade_thrust": {"path": "res://assets/audio/ogg/sfx/sfx_move_blockade_thrust.ogg", "bus": "SFX", "loop": false, "volume_db": -3.5 },
    "sfx_invalid_move": {"path": "res://assets/audio/ogg/sfx/sfx_invalid_move.ogg", "bus": "SFX", "loop": false, "volume_db": -4 },
    "sfx_turn_change_escape": {"path": "res://assets/audio/ogg/sfx/sfx_turn_change_escape.ogg", "bus": "SFX", "loop": false, "volume_db": -5 },
    "sfx_turn_change_blockade": {"path": "res://assets/audio/ogg/sfx/sfx_turn_change_blockade.ogg", "bus": "SFX", "loop": false, "volume_db": -5 },
    "sfx_emp_clamp_charge": {"path": "res://assets/audio/ogg/sfx/sfx_emp_clamp_charge.ogg", "bus": "SFX", "loop": false, "volume_db": -3 },
    "sfx_capture_emp_clamp": {"path": "res://assets/audio/ogg/sfx/sfx_capture_emp_clamp.ogg", "bus": "SFX", "loop": false, "volume_db": -2 },
    "sfx_capture_burst": {"path": "res://assets/audio/ogg/sfx/sfx_capture_burst.ogg", "bus": "SFX", "loop": false, "volume_db": -2.5 },
    "sfx_hypergate_open": {"path": "res://assets/audio/ogg/sfx/sfx_hypergate_open.ogg", "bus": "SFX", "loop": false, "volume_db": -3 },
    "sfx_core_escape": {"path": "res://assets/audio/ogg/sfx/sfx_core_escape.ogg", "bus": "SFX", "loop": false, "volume_db": -2.5 },
    "sfx_victory_short": {"path": "res://assets/audio/ogg/sfx/sfx_victory_short.ogg", "bus": "SFX", "loop": false, "volume_db": -3 },
    "sfx_defeat_short": {"path": "res://assets/audio/ogg/sfx/sfx_defeat_short.ogg", "bus": "SFX", "loop": false, "volume_db": -3 },
    "sfx_warning_countdown": {"path": "res://assets/audio/ogg/sfx/sfx_warning_countdown.ogg", "bus": "SFX", "loop": false, "volume_db": -5 },
    "sfx_tutorial_ping": {"path": "res://assets/audio/ogg/sfx/sfx_tutorial_ping.ogg", "bus": "SFX", "loop": false, "volume_db": -5 },
    "sfx_mission_unlock": {"path": "res://assets/audio/ogg/sfx/sfx_mission_unlock.ogg", "bus": "SFX", "loop": false, "volume_db": -4 },
    "ui_button_hover": {"path": "res://assets/audio/ogg/ui/ui_button_hover.ogg", "bus": "UI", "loop": false, "volume_db": -5 },
    "ui_button_press": {"path": "res://assets/audio/ogg/ui/ui_button_press.ogg", "bus": "UI", "loop": false, "volume_db": -4 },
    "ui_back": {"path": "res://assets/audio/ogg/ui/ui_back.ogg", "bus": "UI", "loop": false, "volume_db": -5 },
    "ui_panel_open": {"path": "res://assets/audio/ogg/ui/ui_panel_open.ogg", "bus": "UI", "loop": false, "volume_db": -5 },
    "ui_panel_close": {"path": "res://assets/audio/ogg/ui/ui_panel_close.ogg", "bus": "UI", "loop": false, "volume_db": -5 },
}

static func get_asset(id: String) -> Dictionary:
    return ASSETS.get(id, {})

static func get_path(id: String) -> String:
    return get_asset(id).get("path", "")