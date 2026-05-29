class_name PieceView
extends Control

var piece_id := ""
var fill_color := Color.WHITE
var outline_color := Color.WHITE
var selected := false

var _label: Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.add_theme_color_override("font_color", Color(0.04, 0.06, 0.08, 1.0))
	add_child(_label)
	_update_label_size()

func configure(piece_data: Dictionary, is_selected: bool) -> void:
	piece_id = str(piece_data.get("id", ""))
	fill_color = piece_data.get("fill_color", Color.WHITE)
	outline_color = piece_data.get("outline_color", Color.WHITE)
	selected = is_selected
	if _label != null:
		_label.text = str(piece_data.get("label", "?"))
	_update_label_size()
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_label_size()
		queue_redraw()

func _draw() -> void:
	var min_side: float = min(size.x, size.y)
	if min_side <= 0.0:
		return

	var center := size * 0.5
	var radius := min_side * 0.38
	draw_circle(center, radius + 4.0, outline_color)
	draw_circle(center, radius, fill_color)
	if selected:
		draw_arc(center, radius + 8.0, 0.0, TAU, 72, Color(1.0, 0.9, 0.28, 1.0), 4.0, true)

func _update_label_size() -> void:
	if _label == null:
		return
	var min_side: float = max(1.0, min(size.x, size.y))
	_label.add_theme_font_size_override("font_size", int(clamp(min_side * 0.34, 16.0, 34.0)))

