class_name EvRoleCard
extends PanelContainer

const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

enum RoleVariant {
	ESCAPE,
	BLOCKADE,
}

@export var role_variant := RoleVariant.ESCAPE:
	set(value):
		role_variant = value
		if is_inside_tree():
			_apply_assets()

@export var title := "Escape":
	set(value):
		title = value
		if is_inside_tree():
			_apply_text()

@export var subtitle := "Escort the AI Core to a gate.":
	set(value):
		subtitle = value
		if is_inside_tree():
			_apply_text()

@onready var icon_rect: TextureRect = get_node_or_null("CardMargin/CardLayout/Icon") as TextureRect
@onready var title_label: Label = get_node_or_null("CardMargin/CardLayout/TitleLabel") as Label
@onready var subtitle_label: Label = get_node_or_null("CardMargin/CardLayout/SubtitleLabel") as Label

func _ready() -> void:
	custom_minimum_size = custom_minimum_size.max(Vector2(280, 360))
	_apply_assets()
	_apply_text()

func _apply_assets() -> void:
	var card_id := "role_card_escape"
	var icon_id := "icon_role_escape"
	if role_variant == RoleVariant.BLOCKADE:
		card_id = "role_card_blockade"
		icon_id = "icon_role_blockade"
	add_theme_stylebox_override("panel", UiAssets.stylebox(card_id))
	if icon_rect != null:
		icon_rect.texture = UiAssets.texture(icon_id)

func _apply_text() -> void:
	if title_label != null:
		title_label.text = title
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_label.add_theme_font_size_override("font_size", 28)
	if subtitle_label != null:
		subtitle_label.text = subtitle
		subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		subtitle_label.add_theme_font_size_override("font_size", 17)
