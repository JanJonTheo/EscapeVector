class_name EvIconButton
extends Button

const AudioManager = preload("res://scripts/game/AudioManager.gd")
const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

@export var icon_asset_id := "icon_play":
	set(value):
		icon_asset_id = value
		if is_inside_tree():
			_apply_assets()

func _ready() -> void:
	custom_minimum_size = custom_minimum_size.max(Vector2(64, 64))
	text = ""
	tooltip_text = icon_asset_id.trim_prefix("icon_").capitalize()
	resized.connect(_apply_assets)
	mouse_entered.connect(_on_mouse_entered_audio)
	pressed.connect(_on_pressed_audio)
	_apply_assets()

func _apply_assets() -> void:
	var radius := int(round(max(max(size.y, custom_minimum_size.y), 64.0) * 0.5))
	add_theme_stylebox_override("normal", _icon_style(Color(0.07, 0.21, 0.27, 0.82), Color(0.16, 0.88, 1.0, 1.0), radius, 0.28))
	add_theme_stylebox_override("hover", _icon_style(Color(0.08, 0.30, 0.38, 0.92), Color(0.42, 0.96, 1.0, 1.0), radius, 0.42))
	add_theme_stylebox_override("pressed", _icon_style(Color(0.04, 0.15, 0.20, 0.96), Color(0.42, 0.96, 1.0, 1.0), radius, 0.18))
	add_theme_stylebox_override("focus", _icon_style(Color(0.08, 0.30, 0.38, 0.92), Color(0.42, 0.96, 1.0, 1.0), radius, 0.46))
	add_theme_stylebox_override("disabled", _icon_style(Color(0.06, 0.10, 0.12, 0.46), Color(0.18, 0.45, 0.52, 0.7), radius, 0.0))
	icon = UiAssets.texture(icon_asset_id)
	expand_icon = true

func _icon_style(background: Color, border: Color, radius: int, shadow_alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.shadow_color = Color(border.r, border.g, border.b, shadow_alpha)
	style.shadow_size = 6 if shadow_alpha > 0.0 else 0
	style.shadow_offset = Vector2.ZERO
	style.content_margin_left = 12
	style.content_margin_top = 12
	style.content_margin_right = 12
	style.content_margin_bottom = 12
	return style

func _on_mouse_entered_audio() -> void:
	if not disabled:
		AudioManager.play_ui_hover()

func _on_pressed_audio() -> void:
	AudioManager.play_ui_press()
