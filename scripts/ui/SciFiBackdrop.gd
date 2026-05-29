class_name SciFiBackdrop
extends Control

@export var accent_color := Color(0.24, 0.82, 0.92, 1.0)
@export var warning_color := Color(1.0, 0.68, 0.22, 1.0)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.035, 0.04, 1.0), true)

	var step: float = max(44.0, min(size.x, size.y) / 14.0)
	var columns: int = int(size.x / step) + 2
	var rows: int = int(size.y / step) + 2

	for column in range(columns):
		var x: float = column * step
		var alpha := 0.08
		if column % 4 == 0:
			alpha = 0.16
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), Color(accent_color.r, accent_color.g, accent_color.b, alpha), 1.0)

	for row in range(rows):
		var y: float = row * step
		var alpha := 0.07
		if row % 4 == 0:
			alpha = 0.14
		draw_line(Vector2(0.0, y), Vector2(size.x, y), Color(accent_color.r, accent_color.g, accent_color.b, alpha), 1.0)

	var diagonal_color := Color(warning_color.r, warning_color.g, warning_color.b, 0.16)
	draw_line(Vector2(size.x * 0.08, size.y * 0.18), Vector2(size.x * 0.92, size.y * 0.08), diagonal_color, 2.0)
	draw_line(Vector2(size.x * 0.12, size.y * 0.88), Vector2(size.x * 0.86, size.y * 0.72), Color(0.9, 0.22, 0.28, 0.13), 2.0)

	var center := size * 0.5
	var ring_radius: float = min(size.x, size.y) * 0.28
	draw_arc(center, ring_radius, PI * 0.08, PI * 1.25, 96, Color(accent_color.r, accent_color.g, accent_color.b, 0.18), 3.0, true)
	draw_arc(center, ring_radius * 0.72, PI * 1.35, TAU * 0.95, 96, Color(warning_color.r, warning_color.g, warning_color.b, 0.16), 2.0, true)
