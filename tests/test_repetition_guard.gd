extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const Move = preload("res://scripts/domain/Move.gd")
const PieceState = preload("res://scripts/domain/PieceState.gd")
const RepetitionGuard = preload("res://scripts/domain/RepetitionGuard.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")
const WinConditionResolver = preload("res://scripts/domain/WinConditionResolver.gd")

func run(t) -> void:
	_test_close_battle_inactive_before_move_100(t)
	_test_close_battle_blocks_direct_reverse(t)
	_test_close_battle_blocks_recent_exact_repeat(t)
	_test_close_battle_keeps_other_moves_legal(t)
	_test_close_battle_no_legal_moves_loses_turn(t)

func _test_close_battle_inactive_before_move_100(t) -> void:
	var state = _single_piece_state(Vector2i(4, 4))
	_seed_history(state, [
		Move.new("drone", Vector2i(4, 3), Vector2i(4, 4)),
	], 99)

	t.assert_false(RepetitionGuard.is_close_battle_active(state), "Close Battle is inactive before move 100")
	var moves := RulesEngine.get_legal_moves(state, "drone")
	t.assert_true(_contains_move_to(moves, Vector2i(4, 3)), "direct reverse stays legal before Close Battle")

func _test_close_battle_blocks_direct_reverse(t) -> void:
	var state = _single_piece_state(Vector2i(4, 4))
	_seed_history(state, [
		Move.new("drone", Vector2i(4, 3), Vector2i(4, 4)),
	], 100)

	t.assert_true(RepetitionGuard.is_close_battle_active(state), "Close Battle starts at move 100")
	var moves := RulesEngine.get_legal_moves(state, "drone")
	t.assert_false(_contains_move_to(moves, Vector2i(4, 3)), "Close Battle blocks direct reverse moves")

func _test_close_battle_blocks_recent_exact_repeat(t) -> void:
	var state = _single_piece_state(Vector2i(4, 3))
	_seed_history(state, [
		Move.new("drone", Vector2i(4, 3), Vector2i(4, 4)),
		Move.new("drone", Vector2i(2, 2), Vector2i(2, 3)),
	], 100)

	var moves := RulesEngine.get_legal_moves(state, "drone")
	t.assert_false(_contains_move_to(moves, Vector2i(4, 4)), "Close Battle blocks exact repeats from the last two piece moves")

func _test_close_battle_keeps_other_moves_legal(t) -> void:
	var state = _single_piece_state(Vector2i(4, 4))
	_seed_history(state, [
		Move.new("drone", Vector2i(4, 3), Vector2i(4, 4)),
	], 100)

	var moves := RulesEngine.get_legal_moves(state, "drone")
	t.assert_true(_contains_move_to(moves, Vector2i(4, 5)), "Close Battle keeps non-repeating moves legal")

func _test_close_battle_no_legal_moves_loses_turn(t) -> void:
	var state := GameState.new(3)
	state.active_side = EVEnums.Side.BLOCKADE
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(1, 1)))
	state.add_piece(PieceState.new("block_w", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(0, 1)))
	state.add_piece(PieceState.new("block_e", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(2, 1)))
	state.add_piece(PieceState.new("block_s", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(1, 2)))
	_seed_history(state, [
		Move.new("drone", Vector2i(1, 0), Vector2i(1, 1)),
	], 100)

	t.assert_eq(RulesEngine.get_legal_moves(state, "drone").size(), 0, "Close Battle can remove the only repeat move")
	t.assert_eq(
		WinConditionResolver.resolve_no_legal_moves_status(state),
		EVEnums.GameStatus.ESCAPE_WIN,
		"active side loses when Close Battle leaves no legal moves"
	)

func _single_piece_state(position: Vector2i):
	var state := GameState.new()
	state.active_side = EVEnums.Side.BLOCKADE
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, position))
	return state

func _seed_history(state, recent_moves: Array, target_size: int) -> void:
	var filler_count: int = max(0, target_size - recent_moves.size())
	for index in range(filler_count):
		state.move_history.append(Move.new("filler_%d" % index, Vector2i.ZERO, Vector2i(0, 1)))
	for move in recent_moves:
		state.move_history.append(move)

func _contains_move_to(moves: Array, target: Vector2i) -> bool:
	for move in moves:
		if move.to == target:
			return true
	return false
