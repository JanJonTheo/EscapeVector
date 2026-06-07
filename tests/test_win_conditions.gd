extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const Move = preload("res://scripts/domain/Move.gd")
const PieceState = preload("res://scripts/domain/PieceState.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")

func run(t) -> void:
	_test_escape_win_on_corner(t)
	_test_blockade_win_on_core_capture(t)
	_test_board_edge_counts_as_core_capture_blocker(t)
	_test_blockade_wins_when_escape_has_no_legal_moves(t)
	_test_escape_wins_when_blockade_has_no_legal_moves(t)

func _test_escape_win_on_corner(t) -> void:
	var state = GameState.new()
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(0, 1)))

	var next_state = RulesEngine.apply_move(state, Move.new("core", Vector2i(0, 1), Vector2i(0, 0)))
	t.assert_eq(next_state.status, EVEnums.GameStatus.ESCAPE_WIN, "core reaching a corner wins immediately")
	t.assert_eq(next_state.active_side, EVEnums.Side.ESCAPE, "winning move does not advance the turn")

func _test_blockade_win_on_core_capture(t) -> void:
	var state = GameState.new()
	state.active_side = EVEnums.Side.BLOCKADE
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(4, 4)))
	state.add_piece(PieceState.new("left", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 4)))
	state.add_piece(PieceState.new("right", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(5, 4)))
	state.add_piece(PieceState.new("up", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(4, 3)))
	state.add_piece(PieceState.new("mover", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(4, 7)))

	var next_state = RulesEngine.apply_move(state, Move.new("mover", Vector2i(4, 7), Vector2i(4, 5)))
	t.assert_eq(next_state.status, EVEnums.GameStatus.BLOCKADE_WIN, "blockade wins when core has four blockers and no legal moves")
	t.assert_eq(next_state.active_side, EVEnums.Side.BLOCKADE, "winning blockade move does not advance the turn")

func _test_board_edge_counts_as_core_capture_blocker(t) -> void:
	var state = GameState.new()
	state.active_side = EVEnums.Side.BLOCKADE
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(0, 4)))
	state.add_piece(PieceState.new("right", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(1, 4)))
	state.add_piece(PieceState.new("up", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(0, 3)))
	state.add_piece(PieceState.new("mover", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(0, 7)))

	var next_state = RulesEngine.apply_move(state, Move.new("mover", Vector2i(0, 7), Vector2i(0, 5)))
	t.assert_eq(next_state.status, EVEnums.GameStatus.BLOCKADE_WIN, "board edge can complete core capture")

func _test_blockade_wins_when_escape_has_no_legal_moves(t) -> void:
	var state = GameState.new()
	state.active_side = EVEnums.Side.BLOCKADE
	state.add_piece(PieceState.new("escort", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(0, 4)))
	state.add_piece(PieceState.new("up", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(0, 3)))
	state.add_piece(PieceState.new("down", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(0, 5)))
	state.add_piece(PieceState.new("mover", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(1, 7)))

	var next_state = RulesEngine.apply_move(state, Move.new("mover", Vector2i(1, 7), Vector2i(1, 4)))
	t.assert_eq(next_state.status, EVEnums.GameStatus.BLOCKADE_WIN, "blockade wins when escape has no legal moves")
	t.assert_eq(next_state.active_side, EVEnums.Side.ESCAPE, "trapped escape side is active in no-move terminal state")

func _test_escape_wins_when_blockade_has_no_legal_moves(t) -> void:
	var state = GameState.new()
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(0, 4)))
	state.add_piece(PieceState.new("up", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(0, 3)))
	state.add_piece(PieceState.new("down", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(0, 5)))
	state.add_piece(PieceState.new("mover", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(1, 7)))

	var next_state = RulesEngine.apply_move(state, Move.new("mover", Vector2i(1, 7), Vector2i(1, 4)))
	t.assert_eq(next_state.status, EVEnums.GameStatus.ESCAPE_WIN, "escape wins when blockade has no legal moves")
	t.assert_eq(next_state.active_side, EVEnums.Side.BLOCKADE, "trapped blockade side is active in no-move terminal state")
