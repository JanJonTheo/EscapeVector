class_name Main
extends Control

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const AudioManager = preload("res://scripts/game/AudioManager.gd")
const CampaignMapScene = preload("res://scenes/screens/CampaignMapScreen.tscn")
const GameScene = preload("res://scenes/screens/GameScreen.tscn")
const HomeScene = preload("res://scenes/screens/HomeScreen.tscn")
const LevelFactory = preload("res://scripts/domain/LevelFactory.gd")
const MultiplayerSelectScene = preload("res://scenes/screens/MultiplayerSelectScreen.tscn")
const OnlineMatchScene = preload("res://scenes/screens/OnlineMatchScreen.tscn")
const OnlineRelayClient = preload("res://scripts/game/OnlineRelayClient.gd")
const OptionScene = preload("res://scenes/screens/OptionScreen.tscn")
const ResultsScene = preload("res://scenes/screens/ResultsScreen.tscn")
const RoleSelectScene = preload("res://scenes/screens/RoleSelectScreen.tscn")
const SaveStore = preload("res://scripts/autoload/SaveStore.gd")
const TutorialScene = preload("res://scenes/screens/TutorialScreen.tscn")

@onready var screen_root: Control = $ScreenRoot

var _current_screen: Node
var _selected_role := EVEnums.Side.ESCAPE
var _last_game_options: Dictionary = {}
var _save_store = SaveStore.new()
var _online_relay_client: OnlineRelayClient

func _ready() -> void:
	_show_home()

func _show_home() -> void:
	var screen = _set_screen(HomeScene)
	screen.start_requested.connect(_show_role_select)
	screen.multiplayer_requested.connect(_show_multiplayer_select)
	screen.campaign_requested.connect(_show_campaign)
	screen.tutorial_requested.connect(_show_tutorial)
	screen.options_requested.connect(_show_options)
	screen.exit_requested.connect(_exit_game)

func _exit_game() -> void:
	AudioManager.shutdown()
	get_tree().quit()

func _show_role_select() -> void:
	var screen = _set_screen(RoleSelectScene)
	screen.role_selected.connect(_start_game)
	screen.back_requested.connect(_show_home)

func _show_multiplayer_select() -> void:
	var screen = _set_screen(MultiplayerSelectScene)
	screen.local_pvp_requested.connect(_start_local_pvp)
	screen.online_pvp_requested.connect(_show_online_match)
	screen.back_requested.connect(_show_home)

func _show_online_match() -> void:
	var screen = OnlineMatchScene.instantiate()
	screen.set_relay_client(_get_online_relay_client())
	_set_screen_instance(screen)
	screen.online_match_ready.connect(_start_online_pvp)
	screen.back_requested.connect(_show_multiplayer_select)

func _show_tutorial() -> void:
	var screen = _set_screen(TutorialScene)
	screen.tutorial_finished.connect(_start_game)
	screen.tutorial_skipped.connect(_show_home)

func _show_campaign() -> void:
	var screen = _set_screen(CampaignMapScene)
	screen.level_selected.connect(_start_campaign_level)
	screen.back_requested.connect(_show_home)

func _show_options() -> void:
	var screen = _set_screen(OptionScene)
	screen.back_requested.connect(_show_home)

func _start_game(role: int = EVEnums.Side.ESCAPE) -> void:
	_start_game_with_options({"role": role, "campaign": false, "mode": EVEnums.GameMode.VS_AI})

func _start_local_pvp() -> void:
	_start_game_with_options({
		"role": EVEnums.Side.ESCAPE,
		"campaign": false,
		"mode": EVEnums.GameMode.LOCAL_PVP,
	})

func _start_online_pvp(online_options: Dictionary) -> void:
	_start_game_with_options({
		"role": int(online_options.get("role", EVEnums.Side.ESCAPE)),
		"campaign": false,
		"mode": EVEnums.GameMode.ONLINE_PVP,
		"match_code": str(online_options.get("match_code", "")),
		"is_host": bool(online_options.get("is_host", false)),
		"relay_url": str(online_options.get("relay_url", "")),
		"match_ready": bool(online_options.get("match_ready", false)),
	})

func _start_campaign_level(level_data: Dictionary) -> void:
	_start_game_with_options({
		"role": LevelFactory.role_from_level_data(level_data),
		"level_data": level_data,
		"campaign": true,
		"mode": EVEnums.GameMode.VS_AI,
	})

func _start_game_with_options(options: Dictionary) -> void:
	_selected_role = int(options.get("role", EVEnums.Side.ESCAPE))
	_last_game_options = options.duplicate(true)
	var screen = _set_screen(GameScene)
	if int(options.get("mode", EVEnums.GameMode.VS_AI)) == EVEnums.GameMode.ONLINE_PVP:
		screen.set_online_relay_client(_get_online_relay_client())
	screen.configure(_last_game_options)
	screen.request_home.connect(_show_home)
	screen.game_finished.connect(_show_results)

func _show_results(result: Dictionary) -> void:
	if bool(result.get("campaign", false)) and bool(result.get("player_won", false)):
		var levels := LevelFactory.load_campaign_levels()
		for level in levels:
			if str(level.get("id", "")) == str(result.get("level_id", "")):
				_save_store.mark_level_completed(level, levels)
				break

	var screen = _set_screen(ResultsScene)
	screen.set_result(result)
	screen.replay_requested.connect(func() -> void: _start_game_with_options(_last_game_options))
	screen.home_requested.connect(_show_home)

func _set_screen(scene: PackedScene):
	return _set_screen_instance(scene.instantiate())

func _set_screen_instance(screen):
	if _current_screen != null:
		_current_screen.queue_free()
		_current_screen = null
	screen_root.add_child(screen)
	_current_screen = screen
	return screen

func _get_online_relay_client() -> OnlineRelayClient:
	if _online_relay_client == null:
		_online_relay_client = OnlineRelayClient.new()
		_online_relay_client.name = "OnlineRelayClient"
		add_child(_online_relay_client)
	return _online_relay_client
