class_name OptionScreen
extends Control

const AudioManager = preload("res://scripts/game/AudioManager.gd")
const EvButtonScript = preload("res://scripts/ui/components/EvButton.gd")
const GameplayOptions = preload("res://scripts/game/GameplayOptions.gd")

signal back_requested

@onready var audio_button: Button = $RootMargin/Layout/OptionsList/AudioButton
@onready var effects_button: Button = $RootMargin/Layout/OptionsList/EffectsButton
@onready var my_sandwich_button: Button = $RootMargin/Layout/OptionsList/MySandwichButton
@onready var opponent_sandwich_button: Button = $RootMargin/Layout/OptionsList/OpponentSandwichButton
@onready var back_button: Button = $RootMargin/Layout/FooterRow/BackButton

func _ready() -> void:
	audio_button.pressed.connect(_toggle_audio)
	effects_button.pressed.connect(_toggle_effects)
	my_sandwich_button.pressed.connect(_toggle_my_sandwich_hints)
	opponent_sandwich_button.pressed.connect(_toggle_opponent_sandwich_hints)
	back_button.pressed.connect(func() -> void:
		AudioManager.play_back()
		back_requested.emit()
	)
	_configure_toggle_buttons()
	_sync_toggle_buttons()
	audio_button.grab_focus()

func _toggle_audio() -> void:
	if AudioManager.toggle_audio():
		AudioManager.play_menu_music()
	_sync_toggle_buttons()

func _toggle_effects() -> void:
	AudioManager.toggle_effects()
	_sync_toggle_buttons()

func _toggle_my_sandwich_hints() -> void:
	GameplayOptions.toggle_show_my_sandwich_captures()
	_sync_toggle_buttons()

func _toggle_opponent_sandwich_hints() -> void:
	GameplayOptions.toggle_show_opponent_sandwich_captures()
	_sync_toggle_buttons()

func _configure_toggle_buttons() -> void:
	for button in _toggle_buttons():
		button.toggle_mode = true
		button.set("shape", EvButtonScript.Shape.ROUNDED_RECT)
		button.tooltip_text = ""
		_apply_toggle_text_colors(button)

func _sync_toggle_buttons() -> void:
	_update_toggle_button(audio_button, "Audio", AudioManager.audio_enabled)
	_update_toggle_button(effects_button, "Effects", AudioManager.effects_enabled)
	_update_toggle_button(my_sandwich_button, "Show my possible Sandwich-Captures", GameplayOptions.show_my_sandwich_captures)
	_update_toggle_button(opponent_sandwich_button, "Show possible Opponent Sandwich-Captures", GameplayOptions.show_opponent_sandwich_captures)

func _update_toggle_button(button: Button, label: String, enabled: bool) -> void:
	button.button_pressed = enabled
	button.text = "%s: %s" % [label, _enabled_text(enabled)]
	button.set("variant", 0 if enabled else 1)
	_apply_toggle_text_colors(button)

func _apply_toggle_text_colors(button: Button) -> void:
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_focus_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color(1.0, 1.0, 1.0, 0.45))

func _enabled_text(enabled: bool) -> String:
	if enabled:
		return "On"
	return "Off"

func _toggle_buttons() -> Array[Button]:
	return [
		audio_button,
		effects_button,
		my_sandwich_button,
		opponent_sandwich_button,
	]
