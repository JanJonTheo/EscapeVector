class_name TutorialScreen
extends Control

signal tutorial_finished(role: int)
signal tutorial_skipped

const BoardPresenter = preload("res://scripts/game/BoardPresenter.gd")
const AudioManager = preload("res://scripts/game/AudioManager.gd")
const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const InputController = preload("res://scripts/game/InputController.gd")
const Move = preload("res://scripts/domain/Move.gd")
const PieceState = preload("res://scripts/domain/PieceState.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")

const STEPS_PATH := "res://data/tutorial/tutorial_steps.json"

@onready var board_view: Control = $RootMargin/Layout/BoardSlot/BoardView
@onready var overlay: PanelContainer = $RootMargin/Layout/TutorialOverlay

var steps: Array = []
var current_step_index := 0
var state
var selected_piece_id := ""
var legal_moves: Array = []
var _advancing := false

func _ready() -> void:
	call_deferred("_start_tutorial_audio")
	board_view.cell_pressed.connect(_on_board_cell_pressed)
	overlay.role_selected.connect(_on_role_selected)
	overlay.skip_requested.connect(func() -> void:
		AudioManager.play_back()
		tutorial_skipped.emit()
	)
	_load_steps()
	_load_step(0)

func _start_tutorial_audio() -> void:
	AudioManager.play_gameplay_music()

func _load_steps() -> void:
	var file := FileAccess.open(STEPS_PATH, FileAccess.READ)
	if file == null:
		push_error("Missing tutorial steps: %s" % STEPS_PATH)
		steps = []
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Invalid tutorial JSON: %s" % STEPS_PATH)
		steps = []
		return
	steps = parsed.get("steps", [])

func _load_step(index: int) -> void:
	if index >= steps.size():
		tutorial_finished.emit(EVEnums.Side.ESCAPE)
		return

	current_step_index = index
	_advancing = false
	selected_piece_id = ""
	legal_moves.clear()

	var step := _current_step()
	state = _build_state(step.get("board", {}))
	overlay.set_step(step, current_step_index, steps.size())
	_refresh_view()

func _on_board_cell_pressed(cell: Vector2i) -> void:
	if state == null or _advancing:
		return

	var step := _current_step()
	var mode := str(step.get("mode", ""))
	if mode == "role_choice":
		AudioManager.play_invalid()
		board_view.flash_invalid_cell(cell)
		return

	if mode == "select_piece":
		_handle_select_piece_step(cell, step)
		return

	if mode == "move":
		_handle_move_step(cell, step)
		return

	AudioManager.play_invalid()
	board_view.flash_invalid_cell(cell)

func _handle_select_piece_step(cell: Vector2i, step: Dictionary) -> void:
	var allowed_piece_id := _allowed_piece_id(step)
	var selectable_piece_id := InputController.get_selectable_piece_id(state, cell)
	if selectable_piece_id == allowed_piece_id:
		selected_piece_id = selectable_piece_id
		legal_moves.clear()
		AudioManager.play_select()
		_refresh_view()
		_complete_current_step()
		return
	AudioManager.play_invalid()
	board_view.flash_invalid_cell(cell)

func _handle_move_step(cell: Vector2i, step: Dictionary) -> void:
	var targets := BoardPresenter.move_targets(legal_moves)
	if not selected_piece_id.is_empty() and InputController.is_legal_target(targets, cell):
		_apply_selected_move(cell, step)
		return

	var allowed_piece_id := _allowed_piece_id(step)
	var selectable_piece_id := InputController.get_selectable_piece_id(state, cell)
	if selectable_piece_id == allowed_piece_id:
		_select_piece(selectable_piece_id, step)
		return

	AudioManager.play_invalid()
	board_view.flash_invalid_cell(cell)

func _select_piece(piece_id: String, step: Dictionary) -> void:
	selected_piece_id = piece_id
	legal_moves = _filter_allowed_moves(RulesEngine.get_legal_moves(state, piece_id), step)
	AudioManager.play_select()
	_refresh_view()

func _apply_selected_move(target: Vector2i, step: Dictionary) -> void:
	var piece = state.get_piece(selected_piece_id)
	if piece == null:
		AudioManager.play_invalid()
		board_view.flash_invalid_cell(target)
		return

	var move := Move.new(selected_piece_id, piece.position, target)
	state = RulesEngine.apply_move(state, move)
	var captured_cells := _captured_positions_from_state(state)
	selected_piece_id = ""
	legal_moves.clear()
	_refresh_view()
	AudioManager.play_move(piece.piece_type, piece.side)
	if not captured_cells.is_empty():
		AudioManager.play_capture()
	board_view.set_last_move(move.from, move.to)
	board_view.play_capture_effects(captured_cells, move.to)

	if _is_success(step):
		if state.status != EVEnums.GameStatus.RUNNING:
			if state.status == EVEnums.GameStatus.ESCAPE_WIN:
				AudioManager.play_escape()
			AudioManager.play_win()
		_complete_current_step()
	else:
		AudioManager.play_invalid()
		board_view.flash_invalid_cell(target)

func _on_role_selected(role: int) -> void:
	if _advancing:
		return
	tutorial_finished.emit(role)

func _complete_current_step() -> void:
	_advancing = true
	var tween := create_tween()
	tween.tween_interval(0.45)
	tween.tween_callback(Callable(self, "_advance_step"))

func _advance_step() -> void:
	_load_step(current_step_index + 1)

func _refresh_view() -> void:
	board_view.set_board_model(BoardPresenter.build_board_model(state))
	board_view.set_selection(selected_piece_id, BoardPresenter.move_targets(legal_moves))

func _filter_allowed_moves(moves: Array, step: Dictionary) -> Array:
	var result: Array = []
	var allowed_targets := _allowed_targets(step)
	for move in moves:
		if InputController.is_legal_target(allowed_targets, move.to):
			result.append(move)
	return result

func _is_success(step: Dictionary) -> bool:
	var success: Dictionary = step.get("success", {})
	match str(success.get("type", "")):
		"move_to":
			var piece = state.get_piece(str(success.get("piece_id", "")))
			return piece != null and piece.position == _vector_from_array(success.get("to", [0, 0]))
		"capture":
			var captured_piece = state.get_piece(str(success.get("captured_piece_id", "")))
			return captured_piece != null and captured_piece.captured
		"status":
			return state.status == _status_from_string(str(success.get("status", "")))
		_:
			return false

func _build_state(board_data: Dictionary):
	var board_size := int(board_data.get("board_size", 9))
	var built_state = GameState.new(board_size)
	built_state.active_side = _side_from_string(str(board_data.get("active_side", "escape")))
	built_state.status = EVEnums.GameStatus.RUNNING

	for piece_data in board_data.get("pieces", []):
		built_state.add_piece(PieceState.new(
			str(piece_data.get("id", "")),
			_side_from_string(str(piece_data.get("side", "escape"))),
			_piece_type_from_string(str(piece_data.get("type", "escort"))),
			_vector_from_array(piece_data.get("position", [0, 0]))
		))

	return built_state

func _current_step() -> Dictionary:
	if current_step_index < 0 or current_step_index >= steps.size():
		return {}
	return steps[current_step_index]

func _allowed_piece_id(step: Dictionary) -> String:
	var allowed: Dictionary = step.get("allowed", {})
	return str(allowed.get("piece_id", ""))

func _allowed_targets(step: Dictionary) -> Array:
	var allowed: Dictionary = step.get("allowed", {})
	var result: Array = []
	for target in allowed.get("targets", []):
		result.append(_vector_from_array(target))
	return result

func _vector_from_array(value) -> Vector2i:
	if typeof(value) == TYPE_ARRAY and value.size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	return Vector2i.ZERO

func _side_from_string(value: String) -> int:
	match value.to_lower():
		"blockade":
			return EVEnums.Side.BLOCKADE
		_:
			return EVEnums.Side.ESCAPE

func _piece_type_from_string(value: String) -> int:
	match value.to_lower():
		"core":
			return EVEnums.PieceType.CORE
		"drone":
			return EVEnums.PieceType.DRONE
		_:
			return EVEnums.PieceType.ESCORT

func _status_from_string(value: String) -> int:
	match value.to_lower():
		"escape_win":
			return EVEnums.GameStatus.ESCAPE_WIN
		"blockade_win":
			return EVEnums.GameStatus.BLOCKADE_WIN
		"draw":
			return EVEnums.GameStatus.DRAW
		_:
			return EVEnums.GameStatus.RUNNING

func _captured_positions_from_state(source_state) -> Array:
	var captured_cells: Array = []
	for captured_id: String in source_state.captured_last_move:
		var captured_piece = source_state.get_piece(captured_id)
		if captured_piece != null:
			captured_cells.append(captured_piece.position)
	return captured_cells
