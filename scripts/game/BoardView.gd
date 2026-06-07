class_name BoardView
extends Control

signal cell_pressed(cell: Vector2i)

const PieceViewScene = preload("res://scenes/game/PieceView.tscn")
const MoveHintViewScene = preload("res://scenes/game/MoveHintView.tscn")
const CaptureEffectViewScene = preload("res://scenes/game/CaptureEffectView.tscn")
const AudioManager = preload("res://scripts/game/AudioManager.gd")
const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

var board_size := 9
var pieces: Array = []
var legal_targets: Array = []
var selected_piece_id := ""
var invalid_cell := Vector2i(-1, -1)
var last_move_cells: Array = []
var end_highlight_mode := ""
var end_highlight_piece_ids: Array = []
var end_highlight_cells: Array = []
var my_sandwich_hint_lines: Array = []
var opponent_sandwich_hint_lines: Array = []
var sandwich_hint_alpha := 1.0:
	set(value):
		sandwich_hint_alpha = value
		queue_redraw()
var capture_preview_cells: Array = []
var capture_preview_alpha := 1.0:
	set(value):
		capture_preview_alpha = value
		queue_redraw()

var _piece_nodes: Dictionary = {}
var _piece_cells: Dictionary = {}
var _piece_tweens: Dictionary = {}
var _hint_nodes: Array = []
var _invalid_tween
var _sandwich_hint_tween
var _capture_preview_tween
var _cell_textures: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	_cache_textures()

func set_board_model(model: Dictionary) -> void:
	board_size = int(model.get("board_size", 9))
	pieces = model.get("pieces", [])
	_sync_piece_nodes()
	_update_child_layout(true)
	queue_redraw()

func set_selection(piece_id: String, targets: Array) -> void:
	selected_piece_id = piece_id
	legal_targets = targets.duplicate()
	_sync_hint_nodes()
	_sync_piece_nodes()
	_update_child_layout(false)
	queue_redraw()

func set_last_move(from_cell: Vector2i, to_cell: Vector2i) -> void:
	last_move_cells = [from_cell, to_cell]
	queue_redraw()

func clear_last_move() -> void:
	last_move_cells.clear()
	queue_redraw()

func set_end_highlight(mode: String, piece_ids: Array, cells: Array) -> void:
	end_highlight_mode = mode
	end_highlight_piece_ids = piece_ids.duplicate()
	end_highlight_cells = cells.duplicate()
	_sync_piece_nodes()
	queue_redraw()

func clear_end_highlight() -> void:
	end_highlight_mode = ""
	end_highlight_piece_ids.clear()
	end_highlight_cells.clear()
	_sync_piece_nodes()
	queue_redraw()

func set_sandwich_hints(my_lines: Array, opponent_lines: Array) -> void:
	my_sandwich_hint_lines = _normalize_hint_lines(my_lines)
	opponent_sandwich_hint_lines = _normalize_hint_lines(opponent_lines)
	_restart_sandwich_hint_tween()
	queue_redraw()

func clear_sandwich_hints() -> void:
	if _sandwich_hint_tween != null:
		_sandwich_hint_tween.kill()
		_sandwich_hint_tween = null
	my_sandwich_hint_lines.clear()
	opponent_sandwich_hint_lines.clear()
	sandwich_hint_alpha = 1.0
	queue_redraw()

func show_capture_preview(capture_lines: Array) -> void:
	capture_preview_cells.clear()
	for line in capture_lines:
		var cells: Array = []
		if typeof(line) == TYPE_DICTIONARY:
			cells = line.get("cells", [])
		elif typeof(line) == TYPE_ARRAY:
			cells = line
		for cell in cells:
			if typeof(cell) == TYPE_VECTOR2I and _is_inside_board(cell) and not capture_preview_cells.has(cell):
				capture_preview_cells.append(cell)

	capture_preview_alpha = 1.0
	if _capture_preview_tween != null:
		_capture_preview_tween.kill()
		_capture_preview_tween = null
	if AudioManager.effects_enabled and is_inside_tree() and not capture_preview_cells.is_empty():
		_capture_preview_tween = create_tween()
		_capture_preview_tween.set_loops()
		_capture_preview_tween.tween_property(self, "capture_preview_alpha", 0.2, 0.24)
		_capture_preview_tween.tween_property(self, "capture_preview_alpha", 1.0, 0.24)
	queue_redraw()

func clear_capture_preview() -> void:
	if _capture_preview_tween != null:
		_capture_preview_tween.kill()
		_capture_preview_tween = null
	capture_preview_cells.clear()
	capture_preview_alpha = 1.0
	queue_redraw()

func play_capture_effects(captured_cells: Array, moved_to := Vector2i(-1, -1)) -> void:
	if not AudioManager.effects_enabled:
		return
	for cell in captured_cells:
		if typeof(cell) != TYPE_VECTOR2I or not _is_inside_board(cell):
			continue
		var effect = CaptureEffectViewScene.instantiate()
		add_child(effect)
		var effect_rect := _get_cell_rect(cell).grow(-_cell_size() * 0.02)
		effect.position = effect_rect.position
		effect.size = effect_rect.size
		effect.play(_is_horizontal_capture(cell, moved_to))

func flash_invalid_cell(cell: Vector2i) -> void:
	if not _is_inside_board(cell):
		return
	invalid_cell = cell
	queue_redraw()
	if not AudioManager.effects_enabled:
		return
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
		_update_child_layout(false)
		queue_redraw()

func _draw() -> void:
	if board_size <= 0:
		return

	var board_rect := _get_board_rect()
	draw_rect(board_rect.grow(_cell_size() * 0.05), Color(0.02, 0.055, 0.072, 0.96), true)
	draw_rect(board_rect.grow(_cell_size() * 0.025), Color(0.12, 0.5, 0.58, 0.48), false, 3.0)
	var selected_cell := _selected_cell()

	for y in range(board_size):
		for x in range(board_size):
			var cell := Vector2i(x, y)
			var rect := _get_cell_rect(cell)
			var base_id := "cell_neutral"
			if (x + y) % 2 != 0:
				base_id = "cell_dark"
			if _is_corner(cell):
				base_id = "cell_gate"
			_draw_cell_texture(base_id, rect.grow(-0.5))

			if _is_corner(cell):
				_draw_cell_texture("vfx_hypergate_swirl", rect.grow(-rect.size.x * 0.15), Color(1, 1, 1, 0.62))
			elif cell == Vector2i(board_size / 2, board_size / 2):
				draw_rect(rect.grow(-8.0), Color(1.0, 0.78, 0.22, 0.34), false, 3.0)

			if last_move_cells.has(cell):
				_draw_cell_texture("cell_last_move", rect.grow(-1.0), Color(1, 1, 1, 0.82))
			if _hint_lines_have_cell(my_sandwich_hint_lines, cell):
				_draw_sandwich_hint_cell(rect, Color(0.12, 0.58, 1.0, 1.0), 6.0)
			if _hint_lines_have_cell(opponent_sandwich_hint_lines, cell):
				_draw_sandwich_hint_cell(rect, Color(1.0, 0.84, 0.12, 1.0), 10.0)
			if capture_preview_cells.has(cell):
				_draw_capture_preview_cell(rect)
			if _is_end_highlight_cell(cell):
				_draw_end_highlight_cell(rect)
			if cell == selected_cell:
				_draw_cell_texture("cell_selected", rect.grow(-1.0))
			if legal_targets.has(cell):
				_draw_cell_texture("cell_legal_move", rect.grow(-1.0), Color(1, 1, 1, 0.74))
			if cell == invalid_cell:
				_draw_cell_texture("cell_danger", rect.grow(-1.0))

	if board_size == 9:
		_draw_cell_texture("board_frame_grid", board_rect, Color(1, 1, 1, 0.72))
	else:
		_draw_grid_lines(board_rect)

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
		node.configure(piece_data, id == selected_piece_id, _is_end_highlight_piece(id), end_highlight_mode)

	for id in _piece_nodes.keys():
		if not seen.has(id):
			if _piece_tweens.has(id):
				_piece_tweens[id].kill()
				_piece_tweens.erase(id)
			_animate_piece_removal(_piece_nodes[id])
			_piece_nodes.erase(id)
			_piece_cells.erase(id)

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

func _update_child_layout(animate_piece_moves: bool = false) -> void:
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
		_layout_piece_node(id, node, piece_rect, cell, animate_piece_moves)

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

func _cache_textures() -> void:
	for asset_id in [
		"cell_neutral",
		"cell_dark",
		"cell_gate",
		"cell_selected",
		"cell_legal_move",
		"cell_danger",
		"cell_last_move",
		"board_frame_grid",
		"vfx_hypergate_swirl",
	]:
		_cell_textures[asset_id] = UiAssets.texture(asset_id)

func _draw_cell_texture(asset_id: String, rect: Rect2, modulate := Color.WHITE) -> void:
	var texture = _cell_textures.get(asset_id, null)
	if texture == null:
		texture = UiAssets.texture(asset_id)
		_cell_textures[asset_id] = texture
	if texture != null:
		draw_texture_rect(texture, rect, false, modulate)

func _selected_cell() -> Vector2i:
	if selected_piece_id.is_empty():
		return Vector2i(-1, -1)
	for piece_data in pieces:
		if str(piece_data.get("id", "")) == selected_piece_id:
			return piece_data.get("position", Vector2i(-1, -1))
	return Vector2i(-1, -1)

func _draw_grid_lines(board_rect: Rect2) -> void:
	for index in range(board_size + 1):
		var offset := index * _cell_size()
		draw_line(
			Vector2(board_rect.position.x + offset, board_rect.position.y),
			Vector2(board_rect.position.x + offset, board_rect.end.y),
			Color(0.3, 0.72, 0.82, 0.34),
			1.0
		)
		draw_line(
			Vector2(board_rect.position.x, board_rect.position.y + offset),
			Vector2(board_rect.end.x, board_rect.position.y + offset),
			Color(0.3, 0.72, 0.82, 0.34),
			1.0
		)

func _is_end_highlight_cell(cell: Vector2i) -> bool:
	return end_highlight_cells.has(cell)

func _is_end_highlight_piece(piece_id: String) -> bool:
	return end_highlight_piece_ids.has(piece_id)

func _draw_end_highlight_cell(rect: Rect2) -> void:
	if end_highlight_mode == "blockade_win":
		_draw_cell_texture("cell_danger", rect.grow(-1.0), Color(1, 1, 1, 0.86))
	else:
		_draw_cell_texture("cell_selected", rect.grow(-1.0), Color(1, 1, 1, 0.9))

func _draw_capture_preview_cell(rect: Rect2) -> void:
	var alpha: float = clampf(capture_preview_alpha, 0.18, 1.0)
	var line_width: float = max(2.0, _cell_size() * 0.045)
	draw_rect(rect.grow(-2.0), Color(1.0, 0.08, 0.04, 0.16 * alpha), true)
	draw_rect(rect.grow(-3.0), Color(1.0, 0.12, 0.06, alpha), false, line_width)
	draw_rect(rect.grow(-8.0), Color(1.0, 0.42, 0.2, 0.62 * alpha), false, max(1.0, line_width * 0.42))

func _draw_sandwich_hint_cell(rect: Rect2, color: Color, inset: float) -> void:
	var alpha: float = clampf(sandwich_hint_alpha, 0.26, 1.0)
	var line_width: float = max(2.0, _cell_size() * 0.035)
	var fill := Color(color.r, color.g, color.b, 0.1 * alpha)
	var border := Color(color.r, color.g, color.b, 0.86 * alpha)
	draw_rect(rect.grow(-inset), fill, true)
	draw_rect(rect.grow(-inset - 1.0), border, false, line_width)

func _layout_piece_node(id: String, node: Control, piece_rect: Rect2, cell: Vector2i, animate_piece_moves: bool) -> void:
	var old_cell: Variant = _piece_cells.get(id, null)
	var should_animate: bool = (
		animate_piece_moves
		and AudioManager.effects_enabled
		and old_cell != null
		and old_cell != cell
		and node.is_inside_tree()
	)
	_piece_cells[id] = cell

	if _piece_tweens.has(id):
		_piece_tweens[id].kill()
		_piece_tweens.erase(id)

	if should_animate:
		node.pivot_offset = node.size * 0.5
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(node, "position", piece_rect.position, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(node, "size", piece_rect.size, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(node, "scale", Vector2(1.06, 1.06), 0.08)
		tween.chain().tween_property(node, "scale", Vector2.ONE, 0.1)
		tween.chain().tween_callback(Callable(self, "_clear_piece_tween").bind(id))
		_piece_tweens[id] = tween
		return

	node.position = piece_rect.position
	node.size = piece_rect.size
	node.scale = Vector2.ONE

func _clear_piece_tween(id: String) -> void:
	_piece_tweens.erase(id)

func _animate_piece_removal(node: Control) -> void:
	if not AudioManager.effects_enabled or not node.is_inside_tree():
		node.queue_free()
		return
	node.pivot_offset = node.size * 0.5
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "scale", Vector2(0.4, 0.4), 0.12)
	tween.tween_property(node, "modulate:a", 0.0, 0.12)
	tween.chain().tween_callback(node.queue_free)

func _is_horizontal_capture(cell: Vector2i, moved_to: Vector2i) -> bool:
	if moved_to.x < 0:
		return true
	return cell.y == moved_to.y

func _normalize_hint_lines(lines: Array) -> Array:
	var normalized: Array = []
	var seen := {}
	for line in lines:
		var cells: Array = _hint_cells_from_line(line)
		if cells.size() != 3:
			continue
		var key := _hint_line_key(cells)
		if seen.has(key):
			continue
		seen[key] = true
		normalized.append(cells)
	return normalized

func _hint_cells_from_line(line) -> Array:
	var source: Array = []
	if typeof(line) == TYPE_DICTIONARY:
		source = line.get("cells", [])
	elif typeof(line) == TYPE_ARRAY:
		source = line

	var cells: Array = []
	for cell in source:
		if typeof(cell) == TYPE_VECTOR2I and _is_inside_board(cell):
			cells.append(cell)
	return cells

func _hint_line_key(cells: Array) -> String:
	var parts: Array[String] = []
	for cell: Vector2i in cells:
		parts.append("%d,%d" % [cell.x, cell.y])
	return "|".join(parts)

func _hint_lines_have_cell(lines: Array, cell: Vector2i) -> bool:
	for line in lines:
		if typeof(line) == TYPE_ARRAY and line.has(cell):
			return true
	return false

func _restart_sandwich_hint_tween() -> void:
	if _sandwich_hint_tween != null:
		_sandwich_hint_tween.kill()
		_sandwich_hint_tween = null
	sandwich_hint_alpha = 1.0
	if not AudioManager.effects_enabled or not is_inside_tree():
		return
	if my_sandwich_hint_lines.is_empty() and opponent_sandwich_hint_lines.is_empty():
		return
	_sandwich_hint_tween = create_tween()
	_sandwich_hint_tween.set_loops()
	_sandwich_hint_tween.tween_property(self, "sandwich_hint_alpha", 0.28, 0.32)
	_sandwich_hint_tween.tween_property(self, "sandwich_hint_alpha", 1.0, 0.32)
