class_name EvPanel
extends PanelContainer

const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

enum Variant {
	HOLOGLASS,
	HOLOGLASS_SMALL,
	MODAL,
	MISSION_CARD,
	SIDE_DOCK,
	TOOLTIP,
	WARNING,
	HUD_TOP,
	HUD_BOTTOM,
}

@export var variant := Variant.HOLOGLASS:
	set(value):
		variant = value
		if is_inside_tree():
			_apply_assets()

func _ready() -> void:
	_apply_assets()

func _apply_assets() -> void:
	var asset_id := "panel_hologlass"
	match variant:
		Variant.HOLOGLASS_SMALL:
			asset_id = "panel_hologlass_small"
		Variant.MODAL:
			asset_id = "panel_modal"
		Variant.MISSION_CARD:
			asset_id = "panel_mission_card"
		Variant.SIDE_DOCK:
			asset_id = "panel_side_dock"
		Variant.TOOLTIP:
			asset_id = "panel_tooltip"
		Variant.WARNING:
			asset_id = "panel_warning"
		Variant.HUD_TOP:
			asset_id = "hud_top_bar"
		Variant.HUD_BOTTOM:
			asset_id = "hud_bottom_bar"
	add_theme_stylebox_override("panel", UiAssets.stylebox(asset_id))
