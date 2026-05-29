extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const Move = preload("res://scripts/domain/Move.gd")
const PieceState = preload("res://scripts/domain/PieceState.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")

func run(t) -> void:
	_test_capture_in_all_directions(t)
	_test_multiple_capture(t)
	_test_core_is_not_normal_sandwich_captured(t)

func _test_capture_in_all_directions(t) -> void:
	_assert_single_capture(t, Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4), Vector2i(2, 2), "rightward capture")
	_assert_single_capture(t, Vector2i(6, 4), Vector2i(5, 4), Vector2i(4, 4), Vector2i(6, 2), "leftward capture")
	_assert_single_capture(t, Vector2i(4, 2), Vector2i(4, 3), Vector2i(4, 4), Vector2i(2, 2), "downward capture")
	_assert_single_capture(t, Vector2i(4, 6), Vector2i(4, 5), Vector2i(4, 4), Vector2i(2, 6), "upward capture")

func _test_multiple_capture(t) -> void:
	var state = GameState.new()
	state.add_piece(PieceState.new("mover", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(4, 2)))
	state.add_piece(PieceState.new("enemy_a", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(5, 4)))
	state.add_piece(PieceState.new("enemy_b", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(4, 5)))
	state.add_piece(PieceState.new("anchor_a", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(6, 4)))
	state.add_piece(PieceState.new("anchor_b", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(4, 6)))

	var next_state = RulesEngine.apply_move(state, Move.new("mover", Vector2i(4, 2), Vector2i(4, 4)))
	t.assert_true(next_state.get_piece("enemy_a").captured, "multiple capture removes first enemy")
	t.assert_true(next_state.get_piece("enemy_b").captured, "multiple capture removes second enemy")
	t.assert_eq(next_state.captured_last_move.size(), 2, "multiple capture records both captured pieces")

func _test_core_is_not_normal_sandwich_captured(t) -> void:
	var state = GameState.new()
	state.active_side = EVEnums.Side.BLOCKADE
	state.add_piece(PieceState.new("mover", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(2, 2)))
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(3, 4)))
	state.add_piece(PieceState.new("anchor", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(4, 4)))

	var next_state = RulesEngine.apply_move(state, Move.new("mover", Vector2i(2, 2), Vector2i(2, 4)))
	t.assert_false(next_state.get_piece("core").captured, "core is not captured by normal sandwich rules")
	t.assert_eq(next_state.status, EVEnums.GameStatus.RUNNING, "core sandwich alone does not end the game")

func _assert_single_capture(
	t,
	mover_to: Vector2i,
	enemy_position: Vector2i,
	anchor_position: Vector2i,
	mover_from: Vector2i,
	message: String
) -> void:
	var state = GameState.new()
	state.add_piece(PieceState.new("mover", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, mover_from))
	state.add_piece(PieceState.new("enemy", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, enemy_position))
	state.add_piece(PieceState.new("anchor", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, anchor_position))

	var next_state = RulesEngine.apply_move(state, Move.new("mover", mover_from, mover_to))
	t.assert_true(next_state.get_piece("enemy").captured, "%s captures enemy" % message)
	t.assert_eq(next_state.captured_last_move, ["enemy"], "%s records captured piece" % message)
