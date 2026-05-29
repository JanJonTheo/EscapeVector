class_name Main
extends Control

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const CampaignMapScene = preload("res://scenes/screens/CampaignMapScreen.tscn")
const GameScene = preload("res://scenes/screens/GameScreen.tscn")
const HomeScene = preload("res://scenes/screens/HomeScreen.tscn")
const LevelFactory = preload("res://scripts/domain/LevelFactory.gd")
const ResultsScene = preload("res://scenes/screens/ResultsScreen.tscn")
const RoleSelectScene = preload("res://scenes/screens/RoleSelectScreen.tscn")
const SaveStore = preload("res://scripts/autoload/SaveStore.gd")
const TutorialScene = preload("res://scenes/screens/TutorialScreen.tscn")

@onready var screen_root: Control = $ScreenRoot

var _current_screen: Node
var _selected_role := EVEnums.Side.ESCAPE
var _last_game_options: Dictionary = {}
var _save_store = SaveStore.new()

func _ready() -> void:
	_show_home()

func _show_home() -> void:
	var screen = _set_screen(HomeScene)
	screen.start_requested.connect(_show_role_select)
	screen.campaign_requested.connect(_show_campaign)
	screen.tutorial_requested.connect(_show_tutorial)

func _show_role_select() -> void:
	var screen = _set_screen(RoleSelectScene)
	screen.role_selected.connect(_start_game)
	screen.back_requested.connect(_show_home)

func _show_tutorial() -> void:
	var screen = _set_screen(TutorialScene)
	screen.tutorial_finished.connect(_start_game)
	screen.tutorial_skipped.connect(_show_home)

func _show_campaign() -> void:
	var screen = _set_screen(CampaignMapScene)
	screen.level_selected.connect(_start_campaign_level)
	screen.back_requested.connect(_show_home)

func _start_game(role: int = EVEnums.Side.ESCAPE) -> void:
	_start_game_with_options({"role": role, "campaign": false})

func _start_campaign_level(level_data: Dictionary) -> void:
	_start_game_with_options({
		"role": LevelFactory.role_from_level_data(level_data),
		"level_data": level_data,
		"campaign": true,
	})

func _start_game_with_options(options: Dictionary) -> void:
	_selected_role = int(options.get("role", EVEnums.Side.ESCAPE))
	_last_game_options = options.duplicate(true)
	var screen = _set_screen(GameScene)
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
	if _current_screen != null:
		_current_screen.queue_free()
		_current_screen = null
	var screen = scene.instantiate()
	screen_root.add_child(screen)
	_current_screen = screen
	return screen
