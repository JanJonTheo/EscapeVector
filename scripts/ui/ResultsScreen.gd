class_name ResultsScreen
extends Control

const AudioManager = preload("res://scripts/game/AudioManager.gd")

signal replay_requested
signal home_requested

@onready var winner_label: Label = $RootMargin/Layout/ResultPanel/PanelMargin/PanelLayout/WinnerLabel
@onready var status_label: Label = $RootMargin/Layout/ResultPanel/PanelMargin/PanelLayout/StatusLabel
@onready var result_badge: PanelContainer = $RootMargin/Layout/ResultPanel/PanelMargin/PanelLayout/ResultBadge
@onready var moves_label: Label = $RootMargin/Layout/ResultPanel/PanelMargin/PanelLayout/StatsGrid/MovesValue
@onready var captures_label: Label = $RootMargin/Layout/ResultPanel/PanelMargin/PanelLayout/StatsGrid/CapturesValue
@onready var role_label: Label = $RootMargin/Layout/ResultPanel/PanelMargin/PanelLayout/StatsGrid/RoleValue
@onready var replay_button: Button = $RootMargin/Layout/ActionRow/ReplayButton
@onready var home_button: Button = $RootMargin/Layout/ActionRow/HomeButton

var _pending_result := {}

func _ready() -> void:
	AudioManager.play_panel_open()
	replay_button.pressed.connect(func() -> void: replay_requested.emit())
	home_button.pressed.connect(func() -> void:
		AudioManager.play_back()
		home_requested.emit()
	)
	replay_button.grab_focus()
	if not _pending_result.is_empty():
		set_result(_pending_result)

func set_result(result: Dictionary) -> void:
	_pending_result = result.duplicate()
	if winner_label == null:
		return
	winner_label.text = str(result.get("winner", "Result"))
	status_label.text = str(result.get("status", "Mission complete"))
	_update_result_badge(str(result.get("winner", "Result")))
	moves_label.text = str(result.get("moves", 0))
	captures_label.text = str(result.get("captures", 0))
	role_label.text = str(result.get("role", "Local"))

func _update_result_badge(winner: String) -> void:
	if result_badge == null:
		return
	if winner.findn("escape") >= 0:
		result_badge.set("variant", 0)
		result_badge.set("badge_text", "ESCAPE")
	elif winner.findn("blockade") >= 0:
		result_badge.set("variant", 1)
		result_badge.set("badge_text", "BLOCKADE")
	else:
		result_badge.set("variant", 2)
		result_badge.set("badge_text", "RESULT")
