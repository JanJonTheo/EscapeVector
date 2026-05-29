class_name MoveHintView
extends Control

var cell := Vector2i.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func configure(target_cell: Vector2i) -> void:
	cell = target_cell
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _draw() -> void:
	var min_side: float = min(size.x, size.y)
	if min_side <= 0.0:
		return
	var center := size * 0.5
	var radius := min_side * 0.22
	draw_circle(center, radius, Color(0.35, 0.92, 1.0, 0.42))
	draw_arc(center, radius + 4.0, 0.0, TAU, 48, Color(0.74, 1.0, 1.0, 0.82), 2.0, true)

