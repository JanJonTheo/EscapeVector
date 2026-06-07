class_name CaptureEffectView
extends Control

const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

var _burst_rect: TextureRect
var _clamp_horizontal_rect: TextureRect
var _clamp_vertical_rect: TextureRect

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_nodes()
	_update_layout()

func play(horizontal := true) -> void:
	_ensure_nodes()
	_update_layout()
	modulate = Color(1, 1, 1, 0)
	scale = Vector2(0.82, 0.82)
	pivot_offset = size * 0.5
	_clamp_horizontal_rect.visible = horizontal
	_clamp_vertical_rect.visible = not horizontal

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.08)
	tween.tween_property(self, "scale", Vector2.ONE, 0.14)
	tween.tween_property(self, "rotation", 0.08 if horizontal else -0.08, 0.12)
	tween.chain().tween_property(self, "modulate:a", 0.0, 0.34)
	tween.parallel().tween_property(self, "scale", Vector2(1.12, 1.12), 0.34)
	tween.chain().tween_callback(queue_free)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_layout()

func _ensure_nodes() -> void:
	if _burst_rect != null:
		return
	_clamp_horizontal_rect = _make_texture_rect("EmpClampHorizontal")
	_clamp_vertical_rect = _make_texture_rect("EmpClampVertical")
	_burst_rect = _make_texture_rect("CaptureBurst")
	_clamp_horizontal_rect.texture = UiAssets.texture("vfx_emp_clamp_horizontal")
	_clamp_vertical_rect.texture = UiAssets.texture("vfx_emp_clamp_vertical")
	_burst_rect.texture = UiAssets.texture("vfx_capture_burst_emp")
	add_child(_clamp_horizontal_rect)
	add_child(_clamp_vertical_rect)
	add_child(_burst_rect)

func _make_texture_rect(node_name: String) -> TextureRect:
	var rect := TextureRect.new()
	rect.name = node_name
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.expand_mode = 1
	rect.stretch_mode = 5
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	return rect

func _update_layout() -> void:
	if _burst_rect == null:
		return
	var pad: float = -minf(size.x, size.y) * 0.12
	_set_offsets(_burst_rect, pad, pad, -pad, -pad)
	var clamp_pad_y := size.y * 0.34
	var clamp_pad_x := size.x * 0.34
	_set_offsets(_clamp_horizontal_rect, -size.x * 0.18, clamp_pad_y, size.x * 0.18, -clamp_pad_y)
	_set_offsets(_clamp_vertical_rect, clamp_pad_x, -size.y * 0.18, -clamp_pad_x, size.y * 0.18)

func _set_offsets(rect: Control, left: float, top: float, right: float, bottom: float) -> void:
	rect.offset_left = left
	rect.offset_top = top
	rect.offset_right = right
	rect.offset_bottom = bottom
