class_name MultiplayerSelectScreen
extends Control

const AudioManager = preload("res://scripts/game/AudioManager.gd")

signal local_pvp_requested
signal online_pvp_requested
signal back_requested

@onready var local_button: Button = $RootMargin/Layout/ModeList/LocalButton
@onready var online_button: Button = $RootMargin/Layout/ModeList/OnlineButton
@onready var back_button: Button = $RootMargin/Layout/FooterRow/BackButton

func _ready() -> void:
	local_button.pressed.connect(func() -> void: local_pvp_requested.emit())
	online_button.pressed.connect(func() -> void: online_pvp_requested.emit())
	back_button.pressed.connect(func() -> void:
		AudioManager.play_back()
		back_requested.emit()
	)
	local_button.grab_focus()
