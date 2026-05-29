class_name HomeScreen
extends Control

signal start_requested
signal tutorial_requested
signal campaign_requested

@onready var start_button: Button = $RootMargin/Layout/MenuRow/StartButton
@onready var campaign_button: Button = $RootMargin/Layout/MenuRow/CampaignButton
@onready var tutorial_button: Button = $RootMargin/Layout/MenuRow/TutorialButton

func _ready() -> void:
	start_button.pressed.connect(func() -> void: start_requested.emit())
	campaign_button.pressed.connect(func() -> void: campaign_requested.emit())
	tutorial_button.pressed.connect(func() -> void: tutorial_requested.emit())
	start_button.grab_focus()
