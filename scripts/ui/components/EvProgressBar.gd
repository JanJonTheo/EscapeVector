class_name EvProgressBar
extends TextureProgressBar

const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

enum FillVariant {
	CYAN,
	AMBER,
	ORANGE,
}

@export var fill_variant := FillVariant.CYAN:
	set(value):
		fill_variant = value
		if is_inside_tree():
			_apply_assets()

func _ready() -> void:
	custom_minimum_size = custom_minimum_size.max(Vector2(180, 24))
	nine_patch_stretch = true
	_apply_assets()

func _apply_assets() -> void:
	texture_under = UiAssets.texture("progress_empty")
	match fill_variant:
		FillVariant.AMBER:
			texture_progress = UiAssets.texture("progress_fill_amber")
		FillVariant.ORANGE:
			texture_progress = UiAssets.texture("progress_fill_orange")
		_:
			texture_progress = UiAssets.texture("progress_fill_cyan")
