class_name EvButton
extends Button

const AudioManager = preload("res://scripts/game/AudioManager.gd")

const BORDER_WIDTH := 2
const PILL_MIN_HEIGHT := 56.0
const ROUNDED_RECT_RADIUS := 18
const CONTENT_MARGIN_X := 24.0
const CONTENT_MARGIN_Y := 10.0

enum Variant {
	PRIMARY,
	SECONDARY,
	DANGER,
}

enum Shape {
	PILL,
	ROUNDED_RECT,
}

@export var variant := Variant.PRIMARY:
	set(value):
		variant = value
		if is_inside_tree():
			_apply_assets()

@export var shape := Shape.PILL:
	set(value):
		shape = value
		if is_inside_tree():
			_apply_assets()

func _ready() -> void:
	custom_minimum_size = custom_minimum_size.max(Vector2(132, 56))
	resized.connect(_apply_assets)
	mouse_entered.connect(_on_mouse_entered_audio)
	pressed.connect(_on_pressed_audio)
	_apply_assets()

func _apply_assets() -> void:
	var colors := _variant_colors()
	var radius := _corner_radius()
	add_theme_stylebox_override("normal", _button_style(colors["normal"], colors["border"], radius, 0.28))
	add_theme_stylebox_override("hover", _button_style(colors["hover"], colors["border_hover"], radius, 0.42))
	add_theme_stylebox_override("pressed", _button_style(colors["pressed"], colors["border_hover"], radius, 0.18))
	add_theme_stylebox_override("focus", _button_style(colors["hover"], colors["border_hover"], radius, 0.46))
	add_theme_stylebox_override("disabled", _button_style(colors["disabled"], colors["border_disabled"], radius, 0.0))

	add_theme_color_override("font_color", Color(0.95, 0.99, 1.0, 1.0))
	add_theme_color_override("font_hover_color", Color.WHITE)
	add_theme_color_override("font_pressed_color", Color.WHITE)
	add_theme_color_override("font_focus_color", Color.WHITE)
	add_theme_color_override("font_disabled_color", Color(0.56, 0.68, 0.72, 0.86))
	add_theme_font_size_override("font_size", 20)

func _variant_colors() -> Dictionary:
	match variant:
		Variant.SECONDARY:
			return {
				"normal": Color(0.19, 0.16, 0.11, 0.82),
				"hover": Color(0.26, 0.20, 0.12, 0.92),
				"pressed": Color(0.12, 0.10, 0.08, 0.96),
				"disabled": Color(0.10, 0.10, 0.09, 0.46),
				"border": Color(1.0, 0.62, 0.18, 1.0),
				"border_hover": Color(1.0, 0.73, 0.30, 1.0),
				"border_disabled": Color(0.44, 0.34, 0.18, 0.7),
			}
		Variant.DANGER:
			return {
				"normal": Color(0.24, 0.08, 0.08, 0.82),
				"hover": Color(0.34, 0.10, 0.10, 0.92),
				"pressed": Color(0.15, 0.05, 0.05, 0.96),
				"disabled": Color(0.11, 0.08, 0.08, 0.46),
				"border": Color(1.0, 0.28, 0.24, 1.0),
				"border_hover": Color(1.0, 0.44, 0.38, 1.0),
				"border_disabled": Color(0.42, 0.16, 0.14, 0.7),
			}
	return {
		"normal": Color(0.07, 0.21, 0.27, 0.82),
		"hover": Color(0.08, 0.30, 0.38, 0.92),
		"pressed": Color(0.04, 0.15, 0.20, 0.96),
		"disabled": Color(0.06, 0.10, 0.12, 0.46),
		"border": Color(0.16, 0.88, 1.0, 1.0),
		"border_hover": Color(0.42, 0.96, 1.0, 1.0),
		"border_disabled": Color(0.18, 0.45, 0.52, 0.7),
	}

func _button_style(background: Color, border: Color, radius: int, shadow_alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.border_width_left = BORDER_WIDTH
	style.border_width_top = BORDER_WIDTH
	style.border_width_right = BORDER_WIDTH
	style.border_width_bottom = BORDER_WIDTH
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.shadow_color = Color(border.r, border.g, border.b, shadow_alpha)
	style.shadow_size = 6 if shadow_alpha > 0.0 else 0
	style.shadow_offset = Vector2.ZERO
	style.content_margin_left = CONTENT_MARGIN_X
	style.content_margin_top = CONTENT_MARGIN_Y
	style.content_margin_right = CONTENT_MARGIN_X
	style.content_margin_bottom = CONTENT_MARGIN_Y
	return style

func _corner_radius() -> int:
	if shape == Shape.ROUNDED_RECT:
		return ROUNDED_RECT_RADIUS
	return int(round(max(max(size.y, custom_minimum_size.y), PILL_MIN_HEIGHT) * 0.5))

func _on_mouse_entered_audio() -> void:
	if not disabled:
		AudioManager.play_ui_hover()

func _on_pressed_audio() -> void:
	AudioManager.play_ui_press()
