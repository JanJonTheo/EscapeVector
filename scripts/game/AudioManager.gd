class_name AudioManager
extends Node

const AudioCatalog = preload("res://scripts/game/AudioCatalog.gd")
const EVEnums = preload("res://scripts/domain/EVEnums.gd")

const CUE_SELECT := "select"
const CUE_MOVE := "move"
const CUE_CAPTURE := "capture"
const CUE_WIN := "win"
const CUE_LOSE := "lose"
const CUE_INVALID := "invalid"
const CUE_ESCAPE := "escape"
const CUE_UI_PRESS := "ui_press"
const CUE_UI_HOVER := "ui_hover"
const CUE_BACK := "back"
const CUE_PANEL_OPEN := "panel_open"
const CUE_PANEL_CLOSE := "panel_close"

const MUSIC_GAIN_DB := 6.0
const SFX_GAIN_DB := 0.0
const UI_GAIN_DB := 4.0
const UI_BUTTON_VOLUME_OFFSET_DB := -12.0
const AMBIENCE_GAIN_DB := 8.0

static var audio_enabled := true
static var effects_enabled := true
static var _last_cue := ""
static var _cue_history: Array[String] = []
static var _asset_history: Array[String] = []
static var _runtime: Node
static var _music_player: AudioStreamPlayer
static var _ambience_player: AudioStreamPlayer
static var _sfx_pool: Array[AudioStreamPlayer] = []
static var _ui_pool: Array[AudioStreamPlayer] = []
static var _current_music_id := ""

static func bootstrap() -> void:
	_ensure_runtime()

static func set_audio_enabled(enabled: bool) -> void:
	audio_enabled = enabled
	if not audio_enabled:
		stop_all()
	else:
		_ensure_runtime()

static func toggle_audio() -> bool:
	audio_enabled = not audio_enabled
	if audio_enabled:
		_ensure_runtime()
	else:
		stop_all()
	return audio_enabled

static func set_effects_enabled(enabled: bool) -> void:
	effects_enabled = enabled

static func toggle_effects() -> bool:
	effects_enabled = not effects_enabled
	return effects_enabled

static func play_select() -> void:
	_play_cue(CUE_SELECT)
	play_sfx("sfx_piece_select")

static func play_move(piece_type: int = -1, side: int = -1) -> void:
	_play_cue(CUE_MOVE)
	if piece_type == EVEnums.PieceType.CORE:
		play_sfx("sfx_move_core_glide")
	elif side == EVEnums.Side.BLOCKADE:
		play_sfx("sfx_move_blockade_thrust")
	else:
		play_sfx("sfx_move_vector_slide")

static func play_capture() -> void:
	_play_cue(CUE_CAPTURE)
	play_sfx("sfx_emp_clamp_charge")
	play_sfx("sfx_capture_emp_clamp")
	play_sfx("sfx_capture_burst")

static func play_win() -> void:
	_play_cue(CUE_WIN)
	play_sfx("sfx_victory_short")
	play_music("music_victory_stinger")

static func play_lose() -> void:
	_play_cue(CUE_LOSE)
	play_sfx("sfx_defeat_short")
	play_music("music_defeat_stinger")

static func play_invalid() -> void:
	_play_cue(CUE_INVALID)
	play_sfx("sfx_invalid_move")

static func play_escape() -> void:
	_play_cue(CUE_ESCAPE)
	play_sfx("sfx_hypergate_open")
	play_sfx("sfx_core_escape")

static func play_ui_press() -> void:
	_play_cue(CUE_UI_PRESS)
	play_ui("ui_button_press", UI_BUTTON_VOLUME_OFFSET_DB)

static func play_ui_hover() -> void:
	_play_cue(CUE_UI_HOVER)
	play_ui("ui_button_hover", UI_BUTTON_VOLUME_OFFSET_DB)

static func play_back() -> void:
	_play_cue(CUE_BACK)
	play_ui("ui_back")

static func play_panel_open() -> void:
	_play_cue(CUE_PANEL_OPEN)
	play_ui("ui_panel_open")

static func play_panel_close() -> void:
	_play_cue(CUE_PANEL_CLOSE)
	play_ui("ui_panel_close")

static func play_menu_music() -> void:
	play_music("music_menu_orbital_drift_loop")
	play_ambience()

static func play_gameplay_music() -> void:
	play_music("music_gameplay_escape_grid_loop")
	play_ambience()

static func play_campaign_music() -> void:
	play_music("music_campaign_starmap_loop")
	play_ambience()

static func play_threat_music() -> void:
	play_music("music_blockade_tension_loop")

static func play_music(id: String) -> void:
	_record_asset(id)
	if not audio_enabled or not _ensure_runtime():
		return
	var asset := AudioCatalog.get_asset(id)
	if asset.is_empty():
		push_warning("Unknown music id: %s" % id)
		return
	if _current_music_id == id and _music_player.playing:
		return
	var stream := _load_stream(id)
	if stream == null:
		return
	_apply_loop(stream, bool(asset.get("loop", false)))
	_music_player.stream = stream
	_music_player.bus = str(asset.get("bus", "Music"))
	_music_player.volume_db = _asset_volume_db(asset, MUSIC_GAIN_DB)
	_music_player.play()
	_current_music_id = id

static func stop_music() -> void:
	if _music_player != null and is_instance_valid(_music_player):
		_music_player.stop()
	_current_music_id = ""

static func play_ambience(id: String = "ambience_station_hum_loop") -> void:
	_record_asset(id)
	if not audio_enabled or not _ensure_runtime():
		return
	var asset := AudioCatalog.get_asset(id)
	if asset.is_empty():
		push_warning("Unknown ambience id: %s" % id)
		return
	var stream := _load_stream(id)
	if stream == null:
		return
	_apply_loop(stream, bool(asset.get("loop", false)))
	_ambience_player.stream = stream
	_ambience_player.bus = str(asset.get("bus", "Ambience"))
	_ambience_player.volume_db = _asset_volume_db(asset, AMBIENCE_GAIN_DB)
	_ambience_player.play()

static func stop_ambience() -> void:
	if _ambience_player != null and is_instance_valid(_ambience_player):
		_ambience_player.stop()

static func play_sfx(id: String, volume_offset_db: float = 0.0, pitch_scale: float = 1.0) -> void:
	_play_from_pool(id, _sfx_pool, volume_offset_db, pitch_scale)

static func play_ui(id: String, volume_offset_db: float = 0.0, pitch_scale: float = 1.0) -> void:
	_play_from_pool(id, _ui_pool, volume_offset_db, pitch_scale)

static func stop_all() -> void:
	stop_music()
	stop_ambience()
	for player in _sfx_pool:
		if is_instance_valid(player):
			player.stop()
	for player in _ui_pool:
		if is_instance_valid(player):
			player.stop()

static func shutdown() -> void:
	stop_all()
	if _runtime != null and is_instance_valid(_runtime):
		if _runtime.is_inside_tree():
			_runtime.queue_free()
		else:
			_runtime.free()
	_runtime = null
	_music_player = null
	_ambience_player = null
	_sfx_pool.clear()
	_ui_pool.clear()
	_current_music_id = ""

static func last_cue() -> String:
	return _last_cue

static func cue_history() -> Array[String]:
	return _cue_history.duplicate()

static func asset_history() -> Array[String]:
	return _asset_history.duplicate()

static func current_music_id() -> String:
	return _current_music_id

static func is_music_playing() -> bool:
	return _music_player != null and is_instance_valid(_music_player) and _music_player.playing

static func is_ambience_playing() -> bool:
	return _ambience_player != null and is_instance_valid(_ambience_player) and _ambience_player.playing

static func is_runtime_ready() -> bool:
	return (
		_runtime != null
		and is_instance_valid(_runtime)
		and _runtime.is_inside_tree()
		and _music_player != null
		and is_instance_valid(_music_player)
		and _music_player.is_inside_tree()
		and _ambience_player != null
		and is_instance_valid(_ambience_player)
		and _ambience_player.is_inside_tree()
		and not _sfx_pool.is_empty()
		and not _ui_pool.is_empty()
	)

static func debug_snapshot() -> Dictionary:
	return {
		"audio_enabled": audio_enabled,
		"runtime_ready": is_runtime_ready(),
		"current_music_id": _current_music_id,
		"music_playing": is_music_playing(),
		"ambience_playing": is_ambience_playing(),
		"music_bus": AudioServer.get_bus_index("Music"),
		"sfx_bus": AudioServer.get_bus_index("SFX"),
		"ui_bus": AudioServer.get_bus_index("UI"),
		"ambience_bus": AudioServer.get_bus_index("Ambience"),
	}

static func has_asset(id: String) -> bool:
	return AudioCatalog.has_asset(id) and FileAccess.file_exists(AudioCatalog.get_asset_path(id))

static func asset_path(id: String) -> String:
	return AudioCatalog.get_asset_path(id)

static func clear_history() -> void:
	_last_cue = ""
	_cue_history.clear()
	_asset_history.clear()

static func _play_cue(cue: String) -> void:
	_last_cue = cue
	_cue_history.append(cue)

static func _play_from_pool(id: String, pool: Array[AudioStreamPlayer], volume_offset_db: float, pitch_scale: float) -> void:
	_record_asset(id)
	if not audio_enabled or not _ensure_runtime():
		return
	var asset := AudioCatalog.get_asset(id)
	if asset.is_empty():
		push_warning("Unknown audio id: %s" % id)
		return
	var stream := _load_stream(id)
	if stream == null:
		return
	var player := _get_free_player(pool)
	var bus := str(asset.get("bus", "SFX"))
	player.bus = bus
	player.stream = stream
	player.volume_db = _asset_volume_db(asset, _gain_for_bus(bus)) + volume_offset_db
	player.pitch_scale = pitch_scale
	player.play()

static func _ensure_runtime() -> bool:
	if is_runtime_ready():
		return true
	_ensure_buses()
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return false
	if _runtime != null and is_instance_valid(_runtime):
		_runtime.free()
	_runtime = Node.new()
	_runtime.name = "EscapeVectorAudioRuntime"
	_runtime.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child(_runtime)
	if not _runtime.is_inside_tree():
		_runtime.free()
		_runtime = null
		return false

	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.bus = "Music"
	_music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_runtime.add_child(_music_player)

	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.name = "AmbiencePlayer"
	_ambience_player.bus = "Ambience"
	_ambience_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_runtime.add_child(_ambience_player)

	_sfx_pool.clear()
	for index in range(12):
		var player := AudioStreamPlayer.new()
		player.name = "SfxPlayer%02d" % index
		player.bus = "SFX"
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		_runtime.add_child(player)
		_sfx_pool.append(player)

	_ui_pool.clear()
	for index in range(8):
		var player := AudioStreamPlayer.new()
		player.name = "UiPlayer%02d" % index
		player.bus = "UI"
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		_runtime.add_child(player)
		_ui_pool.append(player)
	return true

static func _ensure_buses() -> void:
	_ensure_master_bus()
	_ensure_bus("Music", 0.0)
	_ensure_bus("SFX", 0.0)
	_ensure_bus("UI", 0.0)
	_ensure_bus("Ambience", -8.0)

static func _ensure_master_bus() -> void:
	var master_index := AudioServer.get_bus_index("Master")
	if master_index == -1:
		return
	AudioServer.set_bus_mute(master_index, false)
	AudioServer.set_bus_volume_db(master_index, 0.0)
	if "output_device" in AudioServer and str(AudioServer.output_device).is_empty():
		AudioServer.output_device = "Default"

static func _ensure_bus(bus_name: String, volume_db: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index == -1:
		bus_index = AudioServer.bus_count
		AudioServer.add_bus(bus_index)
		AudioServer.set_bus_name(bus_index, bus_name)
	AudioServer.set_bus_send(bus_index, "Master")
	AudioServer.set_bus_volume_db(bus_index, volume_db)
	AudioServer.set_bus_mute(bus_index, false)

static func _load_stream(id: String) -> AudioStream:
	var asset := AudioCatalog.get_asset(id)
	var path := str(asset.get("path", ""))
	if path.is_empty():
		push_warning("Unknown audio id: %s" % id)
		return null
	var stream := load(path) as AudioStream
	if stream == null:
		push_warning("Missing audio stream: %s" % path)
	return stream

static func _asset_volume_db(asset: Dictionary, gain_db: float) -> float:
	return float(asset.get("volume_db", 0.0)) + gain_db

static func _gain_for_bus(bus: String) -> float:
	match bus:
		"UI":
			return UI_GAIN_DB
		"Ambience":
			return AMBIENCE_GAIN_DB
		"Music":
			return MUSIC_GAIN_DB
		_:
			return SFX_GAIN_DB

static func _apply_loop(stream: AudioStream, loop: bool) -> void:
	if "loop" in stream:
		stream.loop = loop

static func _get_free_player(pool: Array[AudioStreamPlayer]) -> AudioStreamPlayer:
	for player in pool:
		if not player.playing:
			return player
	return pool[0]

static func _record_asset(id: String) -> void:
	if not id.is_empty():
		_asset_history.append(id)
