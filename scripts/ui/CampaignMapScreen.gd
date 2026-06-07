class_name CampaignMapScreen
extends Control

signal level_selected(level_data: Dictionary)
signal back_requested

const LevelFactory = preload("res://scripts/domain/LevelFactory.gd")
const SaveStore = preload("res://scripts/autoload/SaveStore.gd")
const AudioManager = preload("res://scripts/game/AudioManager.gd")
const EvButtonScript = preload("res://scripts/ui/components/EvButton.gd")
const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

@onready var sector_grid: GridContainer = $RootMargin/Layout/ContentRow/MapPanel/MapMargin/SectorGrid
@onready var title_label: Label = $RootMargin/Layout/ContentRow/DetailsPanel/DetailsMargin/DetailsLayout/TitleLabel
@onready var status_label: Label = $RootMargin/Layout/ContentRow/DetailsPanel/DetailsMargin/DetailsLayout/StatusLabel
@onready var goal_label: Label = $RootMargin/Layout/ContentRow/DetailsPanel/DetailsMargin/DetailsLayout/GoalLabel
@onready var role_label: Label = $RootMargin/Layout/ContentRow/DetailsPanel/DetailsMargin/DetailsLayout/RoleLabel
@onready var difficulty_label: Label = $RootMargin/Layout/ContentRow/DetailsPanel/DetailsMargin/DetailsLayout/DifficultyLabel
@onready var back_button: Button = $RootMargin/Layout/FooterRow/BackButton

var save_store = SaveStore.new()
var levels: Array = []

func _ready() -> void:
	call_deferred("_start_campaign_audio")
	back_button.pressed.connect(func() -> void:
		AudioManager.play_back()
		back_requested.emit()
	)
	levels = LevelFactory.load_campaign_levels()
	save_store.ensure_initialized(levels)
	_build_sector_nodes()
	if not levels.is_empty():
		_show_level_details(levels[0])

func _start_campaign_audio() -> void:
	AudioManager.play_campaign_music()

func refresh() -> void:
	levels = LevelFactory.load_campaign_levels()
	save_store.ensure_initialized(levels)
	_build_sector_nodes()

func _build_sector_nodes() -> void:
	for child in sector_grid.get_children():
		child.queue_free()

	for level in levels:
		var button := Button.new()
		button.set_script(EvButtonScript)
		button.custom_minimum_size = Vector2(150, 92)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL

		var unlocked := save_store.is_level_unlocked(level, levels)
		var completed := save_store.is_level_completed(level)
		button.disabled = not unlocked
		button.text = _sector_label(level, unlocked, completed)
		button.set("variant", _sector_button_variant(unlocked, completed))
		button.icon = UiAssets.texture(_sector_icon_id(unlocked, completed))
		button.expand_icon = true
		button.focus_entered.connect(Callable(self, "_show_level_details").bind(level))
		button.mouse_entered.connect(Callable(self, "_show_level_details").bind(level))
		button.pressed.connect(Callable(self, "_on_level_pressed").bind(level))
		sector_grid.add_child(button)

func _on_level_pressed(level: Dictionary) -> void:
	if not save_store.is_level_unlocked(level, levels):
		AudioManager.play_invalid()
		_show_level_details(level)
		return
	level_selected.emit(level)

func _show_level_details(level: Dictionary) -> void:
	var unlocked := save_store.is_level_unlocked(level, levels)
	var completed := save_store.is_level_completed(level)
	title_label.text = "Sector %02d - %s" % [int(level.get("index", 0)), str(level.get("name", "Unknown"))]
	status_label.text = _status_text(unlocked, completed)
	goal_label.text = "Goal: %s" % str(level.get("mission_goal", "No mission data"))
	role_label.text = "Role: %s" % _role_text(str(level.get("play_role", "escape")))
	difficulty_label.text = "Difficulty: %s" % _difficulty_text(int(level.get("difficulty", 1)))

func _sector_label(level: Dictionary, unlocked: bool, completed: bool) -> String:
	var prefix := "%02d" % int(level.get("index", 0))
	if completed:
		return "%s\nCLEARED" % prefix
	if unlocked:
		return "%s\nOPEN" % prefix
	return "%s\nLOCKED" % prefix

func _sector_button_variant(unlocked: bool, completed: bool) -> int:
	if completed:
		return 0
	if unlocked:
		return 1
	return 2

func _sector_icon_id(unlocked: bool, completed: bool) -> String:
	if completed:
		return "campaign_node_completed"
	if unlocked:
		return "campaign_node_available"
	return "campaign_node_locked"

func _status_text(unlocked: bool, completed: bool) -> String:
	if completed:
		return "Status: Cleared"
	if unlocked:
		return "Status: Available"
	return "Status: Locked"

func _role_text(role: String) -> String:
	if role.to_lower() == "blockade":
		return "Blockade"
	return "Escape"

func _difficulty_text(difficulty: int) -> String:
	var ticks := ""
	for index in range(max(1, difficulty)):
		ticks += "I"
	return ticks
