extends RefCounted

const AudioCatalog = preload("res://scripts/game/AudioCatalog.gd")
const AudioManager = preload("res://scripts/game/AudioManager.gd")
const EVEnums = preload("res://scripts/domain/EVEnums.gd")

func run(t) -> void:
	_test_required_audio_assets_are_registered(t)
	_test_project_audio_bus_layout_is_registered(t)
	_test_gameplay_cues_select_audio_assets(t)
	_test_music_helpers_select_loops(t)
	_test_loop_imports_match_audio_manifest(t)
	_test_sfx_gain_is_restrained(t)
	_test_button_audio_is_halved(t)
	_test_audio_buses_are_ready_for_playback(t)
	_test_ui_button_audio_hooks(t)

func _test_required_audio_assets_are_registered(t) -> void:
	var required_ids: Array[String] = [
		"music_menu_orbital_drift_loop",
		"music_gameplay_escape_grid_loop",
		"music_campaign_starmap_loop",
		"music_victory_stinger",
		"music_defeat_stinger",
		"ambience_station_hum_loop",
		"sfx_piece_select",
		"sfx_move_vector_slide",
		"sfx_move_core_glide",
		"sfx_move_blockade_thrust",
		"sfx_invalid_move",
		"sfx_emp_clamp_charge",
		"sfx_capture_emp_clamp",
		"sfx_capture_burst",
		"sfx_hypergate_open",
		"sfx_core_escape",
		"sfx_victory_short",
		"sfx_defeat_short",
		"ui_button_hover",
		"ui_button_press",
		"ui_back",
		"ui_panel_open",
		"ui_panel_close",
	]
	for asset_id: String in required_ids:
		var path := AudioManager.asset_path(asset_id)
		t.assert_true(AudioCatalog.has_asset(asset_id), "AudioCatalog registers %s" % asset_id)
		t.assert_true(path.begins_with("res://assets/audio/ogg/"), "Audio asset path is in runtime OGG folder: %s" % asset_id)
		t.assert_true(FileAccess.file_exists(path), "Audio OGG exists for %s" % asset_id)

func _test_project_audio_bus_layout_is_registered(t) -> void:
	var layout_path := str(ProjectSettings.get_setting("audio/buses/default_bus_layout", ""))
	t.assert_eq(layout_path, "res://default_bus_layout.tres", "Project uses explicit audio bus layout")
	t.assert_true(ResourceLoader.exists(layout_path, "AudioBusLayout"), "Audio bus layout resource exists")
	var layout = load(layout_path)
	t.assert_true(layout is AudioBusLayout, "Audio bus layout loads as AudioBusLayout")
	if layout == null:
		return
	t.assert_eq(str(layout.get("bus/1/name")), "Music", "Audio bus layout has Music bus")
	t.assert_eq(str(layout.get("bus/2/name")), "SFX", "Audio bus layout has SFX bus")
	t.assert_eq(str(layout.get("bus/3/name")), "UI", "Audio bus layout has UI bus")
	t.assert_eq(str(layout.get("bus/4/name")), "Ambience", "Audio bus layout has Ambience bus")

func _test_gameplay_cues_select_audio_assets(t) -> void:
	AudioManager.set_audio_enabled(false)
	AudioManager.clear_history()
	AudioManager.play_select()
	AudioManager.play_move(EVEnums.PieceType.CORE, EVEnums.Side.ESCAPE)
	AudioManager.play_move(EVEnums.PieceType.DRONE, EVEnums.Side.BLOCKADE)
	AudioManager.play_move(EVEnums.PieceType.ESCORT, EVEnums.Side.ESCAPE)
	AudioManager.play_invalid()
	AudioManager.play_capture()
	AudioManager.play_escape()
	t.assert_eq(AudioManager.cue_history(), [
		AudioManager.CUE_SELECT,
		AudioManager.CUE_MOVE,
		AudioManager.CUE_MOVE,
		AudioManager.CUE_MOVE,
		AudioManager.CUE_INVALID,
		AudioManager.CUE_CAPTURE,
		AudioManager.CUE_ESCAPE,
	], "AudioManager records gameplay cue order")
	var assets := AudioManager.asset_history()
	t.assert_true(assets.has("sfx_piece_select"), "Select cue uses piece-select SFX")
	t.assert_true(assets.has("sfx_move_core_glide"), "Core move uses core glide SFX")
	t.assert_true(assets.has("sfx_move_blockade_thrust"), "Blockade move uses blockade thrust SFX")
	t.assert_true(assets.has("sfx_move_vector_slide"), "Escort move uses vector slide SFX")
	t.assert_true(assets.has("sfx_invalid_move"), "Invalid cue uses invalid-move SFX")
	t.assert_true(assets.has("sfx_emp_clamp_charge"), "Capture cue uses EMP charge SFX")
	t.assert_true(assets.has("sfx_capture_emp_clamp"), "Capture cue uses EMP clamp SFX")
	t.assert_true(assets.has("sfx_capture_burst"), "Capture cue uses burst SFX")
	t.assert_true(assets.has("sfx_hypergate_open"), "Escape cue opens hypergate")
	t.assert_true(assets.has("sfx_core_escape"), "Escape cue uses core escape SFX")
	AudioManager.set_audio_enabled(true)

func _test_music_helpers_select_loops(t) -> void:
	AudioManager.set_audio_enabled(false)
	AudioManager.clear_history()
	AudioManager.play_menu_music()
	AudioManager.play_gameplay_music()
	AudioManager.play_campaign_music()
	var assets := AudioManager.asset_history()
	t.assert_true(assets.has("music_menu_orbital_drift_loop"), "Home music helper selects menu loop")
	t.assert_true(assets.has("music_gameplay_escape_grid_loop"), "Game music helper selects gameplay loop")
	t.assert_true(assets.has("music_campaign_starmap_loop"), "Campaign music helper selects campaign loop")
	t.assert_true(assets.has("ambience_station_hum_loop"), "Music helpers include station ambience")
	t.assert_true(bool(AudioCatalog.get_asset("music_menu_orbital_drift_loop").get("loop", false)), "Menu music is marked as loop")
	t.assert_false(bool(AudioCatalog.get_asset("music_victory_stinger").get("loop", true)), "Victory stinger is not marked as loop")
	AudioManager.set_audio_enabled(true)

func _test_loop_imports_match_audio_manifest(t) -> void:
	for asset_id: String in [
		"music_menu_orbital_drift_loop",
		"music_gameplay_escape_grid_loop",
		"music_blockade_tension_loop",
		"music_campaign_starmap_loop",
		"ambience_station_hum_loop",
	]:
		var import_text := FileAccess.get_file_as_string("%s.import" % AudioManager.asset_path(asset_id))
		t.assert_true(import_text.contains("loop=true"), "%s import has looping enabled" % asset_id)

func _test_sfx_gain_is_restrained(t) -> void:
	t.assert_eq(AudioManager.SFX_GAIN_DB, 0.0, "Gameplay SFX gain is lowered below previous boost")

func _test_button_audio_is_halved(t) -> void:
	t.assert_eq(AudioManager.UI_BUTTON_VOLUME_OFFSET_DB, -12.0, "Button audio is reduced by another 50 percent")

func _test_audio_buses_are_ready_for_playback(t) -> void:
	AudioManager.set_audio_enabled(true)
	AudioManager.stop_all()
	AudioManager.bootstrap()
	AudioManager.play_menu_music()
	var snapshot := AudioManager.debug_snapshot()
	var music_bus := AudioServer.get_bus_index("Music")
	var sfx_bus := AudioServer.get_bus_index("SFX")
	var ui_bus := AudioServer.get_bus_index("UI")
	t.assert_true(bool(snapshot.get("audio_enabled", false)), "AudioManager debug snapshot reports audio enabled")
	t.assert_true(bool(snapshot.get("runtime_ready", false)), "AudioManager runtime is attached to the scene tree")
	t.assert_eq(str(snapshot.get("current_music_id", "")), "music_menu_orbital_drift_loop", "Menu music is the active music cue")
	t.assert_true(bool(snapshot.get("music_playing", false)), "Menu music player is actively playing")
	t.assert_true(bool(snapshot.get("ambience_playing", false)), "Ambience player is actively playing")
	t.assert_true(int(snapshot.get("music_bus", -1)) >= 0, "AudioManager debug snapshot exposes Music bus")
	t.assert_true(int(snapshot.get("sfx_bus", -1)) >= 0, "AudioManager debug snapshot exposes SFX bus")
	t.assert_true(music_bus >= 0, "Music bus exists")
	t.assert_true(sfx_bus >= 0, "SFX bus exists")
	t.assert_true(ui_bus >= 0, "UI bus exists")
	if music_bus >= 0:
		t.assert_false(AudioServer.is_bus_mute(music_bus), "Music bus is not muted")
	if sfx_bus >= 0:
		t.assert_false(AudioServer.is_bus_mute(sfx_bus), "SFX bus is not muted")
	if ui_bus >= 0:
		t.assert_false(AudioServer.is_bus_mute(ui_bus), "UI bus is not muted")

func _test_ui_button_audio_hooks(t) -> void:
	AudioManager.set_audio_enabled(false)
	AudioManager.clear_history()
	AudioManager.play_ui_hover()
	AudioManager.play_ui_press()
	AudioManager.play_back()
	AudioManager.play_panel_open()
	AudioManager.play_panel_close()
	t.assert_eq(AudioManager.cue_history(), [
		AudioManager.CUE_UI_HOVER,
		AudioManager.CUE_UI_PRESS,
		AudioManager.CUE_BACK,
		AudioManager.CUE_PANEL_OPEN,
		AudioManager.CUE_PANEL_CLOSE,
	], "AudioManager records UI cue order")
	var assets := AudioManager.asset_history()
	t.assert_true(assets.has("ui_button_hover"), "Hover hook uses UI hover asset")
	t.assert_true(assets.has("ui_button_press"), "Press hook uses UI press asset")
	t.assert_true(assets.has("ui_back"), "Back hook uses UI back asset")
	t.assert_true(assets.has("ui_panel_open"), "Panel open hook uses UI panel-open asset")
	t.assert_true(assets.has("ui_panel_close"), "Panel close hook uses UI panel-close asset")
	AudioManager.set_audio_enabled(true)
