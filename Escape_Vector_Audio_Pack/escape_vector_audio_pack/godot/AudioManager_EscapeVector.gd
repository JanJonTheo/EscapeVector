extends Node
# Escape Vector AudioManager autoload template for Godot 4.x.
# Copy to res://scripts/autoload/AudioManager.gd and register as Autoload.

const AUDIO_CATALOG := preload("res://assets/audio/godot/AudioCatalog.gd")

var _music_player: AudioStreamPlayer
var _ambience_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _ui_pool: Array[AudioStreamPlayer] = []
var _current_music_id := ""

func _ready() -> void:
    _music_player = AudioStreamPlayer.new()
    _music_player.bus = "Music"
    add_child(_music_player)

    _ambience_player = AudioStreamPlayer.new()
    _ambience_player.bus = "Ambience"
    add_child(_ambience_player)

    for i in range(12):
        var p := AudioStreamPlayer.new()
        p.bus = "SFX"
        add_child(p)
        _sfx_pool.append(p)

    for i in range(8):
        var p := AudioStreamPlayer.new()
        p.bus = "UI"
        add_child(p)
        _ui_pool.append(p)

func play_music(id: String) -> void:
    var asset := AUDIO_CATALOG.get_asset(id)
    if asset.is_empty():
        push_warning("Unknown music id: " + id)
        return
    if _current_music_id == id and _music_player.playing:
        return
    var stream := load(asset.path)
    if stream == null:
        push_warning("Missing audio stream: " + asset.path)
        return
    if "loop" in stream:
        stream.loop = asset.loop
    _music_player.stream = stream
    _music_player.bus = asset.bus
    _music_player.volume_db = asset.volume_db
    _music_player.play()
    _current_music_id = id

func stop_music() -> void:
    _music_player.stop()
    _current_music_id = ""

func play_ambience(id: String = "ambience_station_hum_loop") -> void:
    var asset := AUDIO_CATALOG.get_asset(id)
    if asset.is_empty():
        return
    var stream := load(asset.path)
    if stream == null:
        return
    if "loop" in stream:
        stream.loop = asset.loop
    _ambience_player.stream = stream
    _ambience_player.bus = asset.bus
    _ambience_player.volume_db = asset.volume_db
    _ambience_player.play()

func stop_ambience() -> void:
    _ambience_player.stop()

func play_sfx(id: String, volume_offset_db: float = 0.0, pitch_scale: float = 1.0) -> void:
    _play_from_pool(id, _sfx_pool, volume_offset_db, pitch_scale)

func play_ui(id: String, volume_offset_db: float = 0.0, pitch_scale: float = 1.0) -> void:
    _play_from_pool(id, _ui_pool, volume_offset_db, pitch_scale)

func _play_from_pool(id: String, pool: Array[AudioStreamPlayer], volume_offset_db: float, pitch_scale: float) -> void:
    var asset := AUDIO_CATALOG.get_asset(id)
    if asset.is_empty():
        push_warning("Unknown audio id: " + id)
        return
    var stream := load(asset.path)
    if stream == null:
        push_warning("Missing audio stream: " + asset.path)
        return
    var player := _get_free_player(pool)
    player.bus = asset.bus
    player.stream = stream
    player.volume_db = asset.volume_db + volume_offset_db
    player.pitch_scale = pitch_scale
    player.play()

func _get_free_player(pool: Array[AudioStreamPlayer]) -> AudioStreamPlayer:
    for player in pool:
        if not player.playing:
            return player
    return pool[0]
