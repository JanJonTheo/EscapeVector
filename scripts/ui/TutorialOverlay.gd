class_name TutorialOverlay
extends PanelContainer

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

signal role_selected(role: int)
signal skip_requested

@onready var progress_label: Label = $OverlayMargin/OverlayLayout/ProgressLabel
@onready var title_label: Label = $OverlayMargin/OverlayLayout/TitleLabel
@onready var body_label: Label = $OverlayMargin/OverlayLayout/BodyLabel
@onready var instruction_label: Label = $OverlayMargin/OverlayLayout/InstructionLabel
@onready var role_row: HBoxContainer = $OverlayMargin/OverlayLayout/RoleRow
@onready var escape_button: Button = $OverlayMargin/OverlayLayout/RoleRow/EscapeButton
@onready var blockade_button: Button = $OverlayMargin/OverlayLayout/RoleRow/BlockadeButton
@onready var skip_button: Button = $OverlayMargin/OverlayLayout/ActionRow/SkipButton

func _ready() -> void:
	add_theme_stylebox_override("panel", UiAssets.stylebox("panel_tooltip"))
	escape_button.pressed.connect(func() -> void: role_selected.emit(EVEnums.Side.ESCAPE))
	blockade_button.pressed.connect(func() -> void: role_selected.emit(EVEnums.Side.BLOCKADE))
	skip_button.pressed.connect(func() -> void: skip_requested.emit())

func set_step(step: Dictionary, index: int, total: int) -> void:
	progress_label.text = "Tutorial %d/%d" % [index + 1, total]
	title_label.text = str(step.get("title", "Tutorial"))
	body_label.text = str(step.get("body", ""))
	instruction_label.text = str(step.get("instruction", ""))
	role_row.visible = str(step.get("mode", "")) == "role_choice"
