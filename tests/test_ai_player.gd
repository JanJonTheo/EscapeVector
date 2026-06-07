extends RefCounted

const AiPlayer = preload("res://scripts/game/AiPlayer.gd")
const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const Move = preload("res://scripts/domain/Move.gd")
const PieceState = preload("res://scripts/domain/PieceState.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")

func run(t) -> void:
	_test_ai_finds_immediate_escape_win(t)
	_test_ai_blocks_visible_escape_win(t)
	_test_ai_takes_safe_capture(t)
	_test_ai_avoids_direct_repeat_when_scores_match(t)
	_test_ai_respects_close_battle_filter(t)
	_test_ai_does_not_mutate_input_state(t)

func _test_ai_finds_immediate_escape_win(t) -> void:
	var state = GameState.new()
	state.active_side = EVEnums.Side.ESCAPE
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(0, 2)))
	state.add_piece(PieceState.new("escort", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(4, 4)))
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(8, 4)))

	var ai := AiPlayer.new(1)
	var move = ai.choose_move(state)
	t.assert_true(move != null, "escape AI returns an immediate winning move")
	var next_state = RulesEngine.apply_move(state, move)
	t.assert_eq(next_state.status, EVEnums.GameStatus.ESCAPE_WIN, "escape AI finds immediate core corner win")

func _test_ai_blocks_visible_escape_win(t) -> void:
	var state = GameState.new()
	state.active_side = EVEnums.Side.BLOCKADE
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(0, 2)))
	state.add_piece(PieceState.new("blocker", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 1)))
	state.add_piece(PieceState.new("lower_gate_guard", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(0, 3)))
	state.add_piece(PieceState.new("drone_far", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(8, 4)))
	state.add_piece(PieceState.new("escort", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(5, 5)))

	var ai := AiPlayer.new(2)
	var move = ai.choose_move(state)
	t.assert_true(move != null, "blockade AI returns a blocking move")
	t.assert_eq(move.piece_id, "blocker", "blockade AI uses the visible lane blocker")
	t.assert_eq(move.to, Vector2i(0, 1), "blockade AI blocks the core's corner lane")

	var next_state = RulesEngine.apply_move(state, move)
	var escape_ai := AiPlayer.new(1)
	var escape_reply = escape_ai.choose_move(next_state)
	if escape_reply != null:
		var reply_state = RulesEngine.apply_move(next_state, escape_reply)
		t.assert_false(reply_state.status == EVEnums.GameStatus.ESCAPE_WIN, "blockade AI prevents immediate escape reply")

func _test_ai_takes_safe_capture(t) -> void:
	var state = GameState.new()
	state.active_side = EVEnums.Side.ESCAPE
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(7, 7)))
	state.add_piece(PieceState.new("mover", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(2, 2)))
	state.add_piece(PieceState.new("anchor", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(4, 4)))
	state.add_piece(PieceState.new("target_drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 4)))
	state.add_piece(PieceState.new("drone_far", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(8, 0)))

	var ai := AiPlayer.new(1)
	var move = ai.choose_move(state)
	t.assert_true(move != null, "escape AI returns a capture move")
	var next_state = RulesEngine.apply_move(state, move)
	t.assert_true(next_state.get_piece("target_drone").captured, "escape AI takes the available safe capture")

func _test_ai_avoids_direct_repeat_when_scores_match(t) -> void:
	var state = GameState.new()
	state.active_side = EVEnums.Side.BLOCKADE
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(4, 4)))
	state.move_history.append(Move.new("drone", Vector2i(0, 4), Vector2i(4, 4)))

	var ai := AiPlayer.new(1)
	var move = ai.choose_move(state)
	t.assert_true(move != null, "AI can choose from an open repeated-position state")
	t.assert_false(move.to == Vector2i(0, 4), "AI avoids direct repeat when alternative scores match")

func _test_ai_respects_close_battle_filter(t) -> void:
	var state = GameState.new()
	state.active_side = EVEnums.Side.BLOCKADE
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(4, 4)))
	_seed_history(state, [Move.new("drone", Vector2i(0, 4), Vector2i(4, 4))], 100)

	var ai := AiPlayer.new(1)
	var move = ai.choose_move(state)
	t.assert_true(move != null, "AI can choose after Close Battle filters repeats")
	t.assert_false(move.to == Vector2i(0, 4), "AI cannot choose a Close Battle forbidden repeat")

func _test_ai_does_not_mutate_input_state(t) -> void:
	var state = GameState.new()
	state.active_side = EVEnums.Side.ESCAPE
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(0, 2)))
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(8, 4)))

	var ai := AiPlayer.new(2)
	var move = ai.choose_move(state)
	t.assert_true(move != null, "AI can choose while preserving input state")
	t.assert_eq(state.get_piece("core").position, Vector2i(0, 2), "AI does not move pieces on the input state")
	t.assert_eq(state.active_side, EVEnums.Side.ESCAPE, "AI does not advance the input turn")
	t.assert_eq(state.move_history.size(), 0, "AI does not append to input move history")

func _seed_history(state, recent_moves: Array, target_size: int) -> void:
	var filler_count: int = max(0, target_size - recent_moves.size())
	for index in range(filler_count):
		state.move_history.append(Move.new("filler_%d" % index, Vector2i.ZERO, Vector2i(0, 1)))
	for move in recent_moves:
		state.move_history.append(move)
