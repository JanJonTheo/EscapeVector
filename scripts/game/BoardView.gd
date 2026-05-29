class_name BoardView
extends Control

signal cell_pressed(cell: Vector2i)

const PieceViewScene = preload("res://scenes/game/PieceView.tscn")
const MoveHintViewScene = preload("res://scenes/game/MoveHintView.tscn")

var board_size := 9
var pieces: Array = []
var legal_targets: Array = []
var selected_piece_id := ""
var invalid_cell := Vector2i(-1, -1)

var _piece_nodes: Dictionary = {}
var _hint_nodes: Array = []
var _invalid_tween

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true

func set_board_model(model: Dictionary) -> void:
	board_size = int(model.get("board_size", 9))
	pieces = model.get("pieces", [])
	_sync_piece_nodes()
	_update_child_layout()
	queue_redraw()

func set_selection(piece_id: String, targets: Array) -> void:
	selected_piece_id = piece_id
	legal_targets = targets.duplicate()
	_sync_hint_nodes()
	_sync_piece_nodes()
	_update_child_layout()
	queue_redraw()

func flash_invalid_cell(cell: Vector2i) -> void:
	if not _is_inside_board(cell):
		return
	invalid_cell = cell
	queue_redraw()
	if _invalid_tween != null:
		_invalid_tween.kill()
	_invalid_tween = create_tween()
	_invalid_tween.tween_interval(0.18)
	_invalid_tween.tween_callback(Callable(self, "_clear_invalid_cell"))

func _clear_invalid_cell() -> void:
	invalid_cell = Vector2i(-1, -1)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_emit_cell_from_point(event.position)
			accept_event()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_emit_cell_from_point(event.position)
			accept_event()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_child_layout()
		queue_redraw()

func _draw() -> void:
	if board_size <= 0:
		return

	var board_rect := _get_board_rect()
	draw_rect(board_rect.grow(8.0), Color(0.03, 0.08, 0.12, 1.0), true)
	draw_rect(board_rect.grow(4.0), Color(0.08, 0.22, 0.28, 1.0), false, 4.0)

	for y in range(board_size):
		for x in range(board_size):
			var cell := Vector2i(x, y)
			var rect := _get_cell_rect(cell)
			var cell_color := Color(0.09, 0.14, 0.18, 1.0)
			if (x + y) % 2 == 0:
				cell_color = Color(0.11, 0.18, 0.22, 1.0)
			draw_rect(rect.grow(-1.0), cell_color, true)

			if _is_corner(cell):
				draw_rect(rect.grow(-7.0), Color(0.15, 0.48, 0.58, 0.72), false, 3.0)
				draw_circle(rect.get_center(), rect.size.x * 0.12, Color(0.48, 0.96, 1.0, 0.72))
			elif cell == Vector2i(board_size / 2, board_size / 2):
				draw_rect(rect.grow(-8.0), Color(1.0, 0.78, 0.22, 0.34), false, 3.0)

			if cell == invalid_cell:
				draw_rect(rect.grow(-4.0), Color(1.0, 0.15, 0.16, 0.62), false, 5.0)

	for index in range(board_size + 1):
		var offset := index * _cell_size()
		draw_line(
			Vector2(board_rect.position.x + offset, board_rect.position.y),
			Vector2(board_rect.position.x + offset, board_rect.end.y),
			Color(0.3, 0.55, 0.62, 0.34),
			1.0
		)
		draw_line(
			Vector2(board_rect.position.x, board_rect.position.y + offset),
			Vector2(board_rect.end.x, board_rect.position.y + offset),
			Color(0.3, 0.55, 0.62, 0.34),
			1.0
		)

func _sync_piece_nodes() -> void:
	var seen := {}
	for piece_data in pieces:
		var id := str(piece_data.get("id", ""))
		if id.is_empty():
			continue
		seen[id] = true
		var node = _piece_nodes.get(id, null)
		if node == null:
			node = PieceViewScene.instantiate()
			add_child(node)
			_piece_nodes[id] = node
		node.configure(piece_data, id == selected_piece_id)

	for id in _piece_nodes.keys():
		if not seen.has(id):
			_piece_nodes[id].queue_free()
			_piece_nodes.erase(id)

func _sync_hint_nodes() -> void:
	for node in _hint_nodes:
		node.queue_free()
	_hint_nodes.clear()

	for target in legal_targets:
		var hint = MoveHintViewScene.instantiate()
		hint.configure(target)
		add_child(hint)
		move_child(hint, 0)
		_hint_nodes.append(hint)

func _update_child_layout() -> void:
	for hint in _hint_nodes:
		var hint_rect := _get_cell_rect(hint.cell).grow(-_cell_size() * 0.12)
		hint.position = hint_rect.position
		hint.size = hint_rect.size

	for piece_data in pieces:
		var id := str(piece_data.get("id", ""))
		var node = _piece_nodes.get(id, null)
		if node == null:
			continue
		var cell: Vector2i = piece_data.get("position", Vector2i.ZERO)
		var piece_rect := _get_cell_rect(cell).grow(-_cell_size() * 0.1)
		node.position = piece_rect.position
		node.size = piece_rect.size

func _emit_cell_from_point(point: Vector2) -> void:
	var cell := _point_to_cell(point)
	if _is_inside_board(cell):
		cell_pressed.emit(cell)

func _point_to_cell(point: Vector2) -> Vector2i:
	var board_rect := _get_board_rect()
	if not board_rect.has_point(point):
		return Vector2i(-1, -1)
	var local_point := point - board_rect.position
	var cell_size := _cell_size()
	return Vector2i(int(local_point.x / cell_size), int(local_point.y / cell_size))

func _get_board_rect() -> Rect2:
	var side: float = max(1.0, min(size.x, size.y) - 16.0)
	var board_size_vector := Vector2(side, side)
	var origin := (size - board_size_vector) * 0.5
	return Rect2(origin, board_size_vector)

func _get_cell_rect(cell: Vector2i) -> Rect2:
	var board_rect := _get_board_rect()
	var cell_size := _cell_size()
	return Rect2(
		board_rect.position + Vector2(cell.x * cell_size, cell.y * cell_size),
		Vector2(cell_size, cell_size)
	)

func _cell_size() -> float:
	return _get_board_rect().size.x / float(max(1, board_size))

func _is_inside_board(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < board_size and cell.y < board_size

func _is_corner(cell: Vector2i) -> bool:
	var max_index := board_size - 1
	return (
		(cell.x == 0 and cell.y == 0)
		or (cell.x == max_index and cell.y == 0)
		or (cell.x == 0 and cell.y == max_index)
		or (cell.x == max_index and cell.y == max_index)
	)

