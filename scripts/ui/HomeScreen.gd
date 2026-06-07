class_name HomeScreen
extends Control

const AudioManager = preload("res://scripts/game/AudioManager.gd")

signal start_requested
signal multiplayer_requested
signal tutorial_requested
signal campaign_requested
signal options_requested
signal exit_requested

@onready var start_button: Button = $RootMargin/Layout/MenuRow/StartButton
@onready var multiplayer_button: Button = $RootMargin/Layout/MenuRow/MultiplayerButton
@onready var campaign_button: Button = $RootMargin/Layout/MenuRow/CampaignButton
@onready var tutorial_button: Button = $RootMargin/Layout/MenuRow/TutorialButton
@onready var options_button: Button = $RootMargin/Layout/MenuRow/OptionsButton
@onready var exit_button: Button = $RootMargin/Layout/MenuRow/ExitButton

func _ready() -> void:
	call_deferred("_start_menu_audio")
	start_button.pressed.connect(func() -> void: start_requested.emit())
	multiplayer_button.pressed.connect(func() -> void: multiplayer_requested.emit())
	campaign_button.pressed.connect(func() -> void: campaign_requested.emit())
	tutorial_button.pressed.connect(func() -> void: tutorial_requested.emit())
	options_button.pressed.connect(func() -> void: options_requested.emit())
	exit_button.pressed.connect(func() -> void: exit_requested.emit())
	start_button.grab_focus()

func _start_menu_audio() -> void:
	AudioManager.play_menu_music()
