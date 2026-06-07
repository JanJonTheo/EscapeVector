class_name RoleSelectScreen
extends Control

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const AudioManager = preload("res://scripts/game/AudioManager.gd")

signal role_selected(role: int)
signal back_requested

@onready var escape_button: Button = $RootMargin/Layout/RoleGrid/EscapeCard/CardMargin/CardLayout/SelectButton
@onready var blockade_button: Button = $RootMargin/Layout/RoleGrid/BlockadeCard/CardMargin/CardLayout/SelectButton
@onready var back_button: Button = $RootMargin/Layout/FooterRow/BackButton

func _ready() -> void:
	escape_button.pressed.connect(func() -> void: role_selected.emit(EVEnums.Side.ESCAPE))
	blockade_button.pressed.connect(func() -> void: role_selected.emit(EVEnums.Side.BLOCKADE))
	back_button.pressed.connect(func() -> void:
		AudioManager.play_back()
		back_requested.emit()
	)
	escape_button.grab_focus()
