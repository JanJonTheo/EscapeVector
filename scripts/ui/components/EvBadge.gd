class_name EvBadge
extends PanelContainer

const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

enum Variant {
	ESCAPE,
	BLOCKADE,
	SUCCESS,
	DANGER,
}

@export var variant := Variant.ESCAPE:
	set(value):
		variant = value
		if is_inside_tree():
			_apply_assets()

@export var badge_text := "ESCAPE":
	set(value):
		badge_text = value
		if is_inside_tree():
			_apply_text()

@onready var label: Label = get_node_or_null("BadgeMargin/BadgeLabel") as Label

func _ready() -> void:
	custom_minimum_size = custom_minimum_size.max(Vector2(128, 44))
	_apply_assets()
	_apply_text()

func _apply_assets() -> void:
	var asset_id := "badge_escape"
	match variant:
		Variant.BLOCKADE:
			asset_id = "badge_blockade"
		Variant.SUCCESS:
			asset_id = "badge_success"
		Variant.DANGER:
			asset_id = "badge_danger"
	add_theme_stylebox_override("panel", UiAssets.stylebox(asset_id))

func _apply_text() -> void:
	if label == null:
		return
	label.text = badge_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color(0.92, 0.99, 1.0, 1.0))
	label.add_theme_font_size_override("font_size", 18)
