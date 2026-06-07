extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const Move = preload("res://scripts/domain/Move.gd")
const PieceState = preload("res://scripts/domain/PieceState.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")

const STEPS_PATH := "res://data/tutorial/tutorial_steps.json"

func run(t) -> void:
	var steps := _load_steps()
	t.assert_eq(steps.size(), 5, "tutorial has five steps")
	if steps.size() != 5:
		return

	t.assert_eq(str(steps[0].get("mode", "")), "select_piece", "tutorial starts with goal selection")
	t.assert_eq(str(steps[0].get("title", "")), "Goal", "tutorial goal title is English")
	t.assert_eq(str(steps[1].get("title", "")), "Movement", "tutorial movement title is English")
	t.assert_eq(str(steps[2].get("title", "")), "Capture", "tutorial capture title is English")
	t.assert_eq(str(steps[3].get("title", "")), "Escape", "tutorial escape title is English")
	t.assert_eq(str(steps[4].get("title", "")), "Role Choice", "tutorial role title is English")
	t.assert_eq(str(steps[1].get("mode", "")), "move", "tutorial movement step is a move")
	t.assert_eq(str(steps[2].get("mode", "")), "move", "tutorial capture step is a move")
	t.assert_eq(str(steps[3].get("mode", "")), "move", "tutorial escape step is a move")
	t.assert_eq(str(steps[4].get("mode", "")), "role_choice", "tutorial ends with role choice")

	_test_goal_step(t, steps[0])
	_test_move_step(t, steps[1])
	_test_capture_step(t, steps[2])
	_test_escape_step(t, steps[3])
	_test_role_step(t, steps[4])

func _test_goal_step(t, step: Dictionary) -> void:
	var state = _build_state(step.get("board", {}))
	var core = state.get_piece(str(step.get("allowed", {}).get("piece_id", "")))
	t.assert_true(core != null, "goal tutorial has an allowed core piece")
	t.assert_eq(core.piece_type, EVEnums.PieceType.CORE, "goal tutorial points at the core")

func _test_move_step(t, step: Dictionary) -> void:
	var state = _build_state(step.get("board", {}))
	var move = _first_allowed_move(step, state)
	t.assert_true(RulesEngine.is_move_legal(state, move), "movement tutorial allowed move is legal")
	var next_state = RulesEngine.apply_move(state, move)
	t.assert_eq(next_state.get_piece(move.piece_id).position, move.to, "movement tutorial reaches target")

func _test_capture_step(t, step: Dictionary) -> void:
	var state = _build_state(step.get("board", {}))
	var move = _first_allowed_move(step, state)
	t.assert_true(RulesEngine.is_move_legal(state, move), "capture tutorial allowed move is legal")
	var next_state = RulesEngine.apply_move(state, move)
	var captured_id := str(step.get("success", {}).get("captured_piece_id", ""))
	t.assert_true(next_state.get_piece(captured_id).captured, "capture tutorial captures expected piece")

func _test_escape_step(t, step: Dictionary) -> void:
	var state = _build_state(step.get("board", {}))
	var move = _first_allowed_move(step, state)
	t.assert_true(RulesEngine.is_move_legal(state, move), "escape tutorial allowed move is legal")
	var next_state = RulesEngine.apply_move(state, move)
	t.assert_eq(next_state.status, EVEnums.GameStatus.ESCAPE_WIN, "escape tutorial move wins")

func _test_role_step(t, step: Dictionary) -> void:
	var roles: Array = step.get("allowed", {}).get("roles", [])
	t.assert_true(roles.has("escape"), "role tutorial offers Escape")
	t.assert_true(roles.has("blockade"), "role tutorial offers Blockade")

func _load_steps() -> Array:
	var file := FileAccess.open(STEPS_PATH, FileAccess.READ)
	if file == null:
		return []
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return []
	return parsed.get("steps", [])

func _first_allowed_move(step: Dictionary, state):
	var allowed: Dictionary = step.get("allowed", {})
	var piece_id := str(allowed.get("piece_id", ""))
	var targets: Array = allowed.get("targets", [])
	var target := _vector_from_array(targets[0])
	var piece = state.get_piece(piece_id)
	return Move.new(piece_id, piece.position, target)

func _build_state(board_data: Dictionary):
	var state = GameState.new(int(board_data.get("board_size", 9)))
	state.active_side = _side_from_string(str(board_data.get("active_side", "escape")))
	state.status = EVEnums.GameStatus.RUNNING
	for piece_data in board_data.get("pieces", []):
		state.add_piece(PieceState.new(
			str(piece_data.get("id", "")),
			_side_from_string(str(piece_data.get("side", "escape"))),
			_piece_type_from_string(str(piece_data.get("type", "escort"))),
			_vector_from_array(piece_data.get("position", [0, 0]))
		))
	return state

func _vector_from_array(value) -> Vector2i:
	if typeof(value) == TYPE_ARRAY and value.size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	return Vector2i.ZERO

func _side_from_string(value: String) -> int:
	if value.to_lower() == "blockade":
		return EVEnums.Side.BLOCKADE
	return EVEnums.Side.ESCAPE

func _piece_type_from_string(value: String) -> int:
	match value.to_lower():
		"core":
			return EVEnums.PieceType.CORE
		"drone":
			return EVEnums.PieceType.DRONE
		_:
			return EVEnums.PieceType.ESCORT
