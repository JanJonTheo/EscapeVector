extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const LevelFactory = preload("res://scripts/domain/LevelFactory.gd")
const Move = preload("res://scripts/domain/Move.gd")
const PieceState = preload("res://scripts/domain/PieceState.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")

func run(t) -> void:
	_test_default_setup_counts(t)
	_test_default_escort_moves_like_rook_without_jumping(t)
	_test_non_core_cannot_enter_corners(t)
	_test_turn_restriction(t)
	_test_apply_move_returns_new_state(t)

func _test_default_setup_counts(t) -> void:
	var state = LevelFactory.create_default_state()
	t.assert_eq(state.get_active_piece_type_count(EVEnums.PieceType.CORE), 1, "default setup has one core")
	t.assert_eq(state.get_active_piece_type_count(EVEnums.PieceType.ESCORT), 8, "default setup has eight escorts")
	t.assert_eq(state.get_active_piece_type_count(EVEnums.PieceType.DRONE), 16, "default setup has sixteen drones")
	t.assert_eq(state.get_active_piece_count(EVEnums.Side.ESCAPE), 9, "default setup has nine escape pieces")
	t.assert_eq(state.get_active_piece_count(EVEnums.Side.BLOCKADE), 16, "default setup has sixteen blockade pieces")

func _test_default_escort_moves_like_rook_without_jumping(t) -> void:
	var state = LevelFactory.create_default_state()
	var moves = RulesEngine.get_legal_moves(state, "escort_00")
	t.assert_true(_contains_move_to(moves, Vector2i(4, 2)), "escort can move through empty orthogonal cells")
	t.assert_false(_contains_move_to(moves, Vector2i(4, 0)), "escort cannot move onto an occupied drone cell")
	t.assert_false(_contains_move_to(moves, Vector2i(4, 5)), "escort cannot jump over the core")

	var open_state = GameState.new()
	open_state.add_piece(PieceState.new("escort", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(4, 4)))
	var open_moves = RulesEngine.get_legal_moves(open_state, "escort")
	t.assert_true(_contains_move_to(open_moves, Vector2i(4, 1)), "escort can move multiple empty cells")

func _test_non_core_cannot_enter_corners(t) -> void:
	var state = GameState.new()
	state.add_piece(PieceState.new("escort", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(0, 1)))

	var moves = RulesEngine.get_legal_moves(state, "escort")
	t.assert_false(_contains_move_to(moves, Vector2i(0, 0)), "escort cannot enter near corner")
	t.assert_false(_contains_move_to(moves, Vector2i(0, 8)), "escort cannot enter far corner")

func _test_turn_restriction(t) -> void:
	var state = LevelFactory.create_default_state()
	var moves = RulesEngine.get_legal_moves(state, "drone_00")
	t.assert_eq(moves.size(), 0, "inactive side has no legal moves")

func _test_apply_move_returns_new_state(t) -> void:
	var state = LevelFactory.create_default_state()
	var move = Move.new("escort_00", Vector2i(4, 3), Vector2i(4, 2))
	var next_state = RulesEngine.apply_move(state, move)

	t.assert_eq(state.get_piece("escort_00").position, Vector2i(4, 3), "apply_move leaves original state unchanged")
	t.assert_eq(next_state.get_piece("escort_00").position, Vector2i(4, 2), "apply_move moves piece in new state")
	t.assert_eq(next_state.active_side, EVEnums.Side.BLOCKADE, "apply_move advances active side after running move")

func _contains_move_to(moves: Array, target: Vector2i) -> bool:
	for move in moves:
		if move.to == target:
			return true
	return false
