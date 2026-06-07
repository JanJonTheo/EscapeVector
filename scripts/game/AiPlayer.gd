class_name AiPlayer
extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const RepetitionGuard = preload("res://scripts/domain/RepetitionGuard.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")

const WIN_SCORE := 1000000.0
const LOSS_SCORE := -1000000.0
const DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]

var search_depth := 2

func _init(p_search_depth: int = 2) -> void:
	search_depth = max(1, p_search_depth)

func choose_move(state, depth: int = -1):
	var legal_moves := get_all_legal_moves(state)
	if legal_moves.is_empty():
		return null

	var root_side: int = state.active_side
	var depth_to_use: int = search_depth
	if depth > 0:
		depth_to_use = depth

	var best_move = null
	var best_score := -INF
	for move in legal_moves:
		var next_state = RulesEngine.apply_move(state, move)
		var score := _minimax(next_state, depth_to_use - 1, root_side, -INF, INF)
		score += _repetition_adjustment(state, move, root_side)
		if best_move == null or score > best_score:
			best_score = score
			best_move = move

	return best_move

func get_all_legal_moves(state) -> Array:
	var moves: Array = []
	if state.status != EVEnums.GameStatus.RUNNING:
		return moves

	for piece in state.get_pieces_for_side(state.active_side):
		for move in RulesEngine.get_legal_moves(state, piece.id):
			moves.append(move)
	moves.sort_custom(Callable(AiPlayer, "_compare_moves"))
	return moves

static func _compare_moves(a, b) -> bool:
	return _move_key(a) < _move_key(b)

static func _move_key(move) -> String:
	return "%s:%02d,%02d>%02d,%02d" % [
		move.piece_id,
		move.from.x,
		move.from.y,
		move.to.x,
		move.to.y,
	]

func _minimax(state, depth: int, root_side: int, alpha: float, beta: float) -> float:
	if depth <= 0 or state.status != EVEnums.GameStatus.RUNNING:
		return _evaluate_state(state, root_side)

	var legal_moves := get_all_legal_moves(state)
	if legal_moves.is_empty():
		return _evaluate_state(state, root_side)

	if state.active_side == root_side:
		var best_score := -INF
		for move in legal_moves:
			var next_state = RulesEngine.apply_move(state, move)
			var score := _minimax(next_state, depth - 1, root_side, alpha, beta)
			score += _repetition_adjustment(state, move, root_side)
			best_score = max(best_score, score)
			alpha = max(alpha, best_score)
			if beta <= alpha:
				break
		return best_score

	var best_reply_score := INF
	for move in legal_moves:
		var next_state = RulesEngine.apply_move(state, move)
		var score := _minimax(next_state, depth - 1, root_side, alpha, beta)
		score += _repetition_adjustment(state, move, root_side)
		best_reply_score = min(best_reply_score, score)
		beta = min(beta, best_reply_score)
		if beta <= alpha:
			break
	return best_reply_score

func _repetition_adjustment(state, move, root_side: int) -> float:
	if not RepetitionGuard.is_recent_piece_repetition(state, move, 2):
		return 0.0
	if state.active_side == root_side:
		return -5000.0
	return 5000.0

func _evaluate_state(state, root_side: int) -> float:
	if state.status == EVEnums.GameStatus.ESCAPE_WIN:
		if root_side == EVEnums.Side.ESCAPE:
			return WIN_SCORE
		return LOSS_SCORE
	if state.status == EVEnums.GameStatus.BLOCKADE_WIN:
		if root_side == EVEnums.Side.BLOCKADE:
			return WIN_SCORE
		return LOSS_SCORE
	if state.status == EVEnums.GameStatus.DRAW:
		return 0.0

	var escape_score := _evaluate_escape(state)
	var blockade_score := _evaluate_blockade(state)
	if root_side == EVEnums.Side.ESCAPE:
		return escape_score - blockade_score
	return blockade_score - escape_score

func _evaluate_escape(state) -> float:
	var core = state.get_core()
	if core == null:
		return LOSS_SCORE

	var score := 0.0
	score += float(state.get_active_piece_type_count(EVEnums.PieceType.ESCORT)) * 42.0
	score += float(_count_captures_of_side(state, EVEnums.Side.ESCAPE)) * 1000.0
	score += float(_core_mobility(state)) * 12.0
	score += float(_open_core_gate_lines(state)) * 180.0
	score += float((state.board_size - 1) * 2 - _nearest_corner_distance(state, core.position)) * 28.0
	return score

func _evaluate_blockade(state) -> float:
	var core = state.get_core()
	if core == null:
		return WIN_SCORE

	var score := 0.0
	score += float(state.get_active_piece_type_count(EVEnums.PieceType.DRONE)) * 28.0
	score += float(_count_captures_of_side(state, EVEnums.Side.BLOCKADE)) * 1000.0
	score += float(_blocked_core_neighbors(state)) * 90.0
	score += float(max(0, 12 - _core_mobility(state))) * 14.0
	score += float(_nearest_blockade_distance_to_core(state, core.position)) * -10.0
	score += float(_open_core_gate_lines(state)) * -210.0
	return score

func _count_captures_of_side(state, side: int) -> int:
	var count := 0
	for piece_id: String in state.captured_last_move:
		var piece = state.get_piece(piece_id)
		if piece != null and piece.side != side:
			count += 1
	return count

func _nearest_corner_distance(state, position: Vector2i) -> int:
	var max_index: int = state.board_size - 1
	var corners: Array[Vector2i] = [
		Vector2i(0, 0),
		Vector2i(max_index, 0),
		Vector2i(0, max_index),
		Vector2i(max_index, max_index),
	]
	var best := 999
	for corner: Vector2i in corners:
		best = min(best, abs(position.x - corner.x) + abs(position.y - corner.y))
	return best

func _core_mobility(state) -> int:
	var core = state.get_core()
	if core == null:
		return 0
	return RulesEngine.get_legal_moves_ignoring_turn(state, core.id).size()

func _open_core_gate_lines(state) -> int:
	var core = state.get_core()
	if core == null:
		return 0

	var max_index: int = state.board_size - 1
	var open_lines := 0
	if core.position.x == 0:
		if _is_path_clear(state, core.position, Vector2i(0, 0)):
			open_lines += 1
		if _is_path_clear(state, core.position, Vector2i(0, max_index)):
			open_lines += 1
	if core.position.x == max_index:
		if _is_path_clear(state, core.position, Vector2i(max_index, 0)):
			open_lines += 1
		if _is_path_clear(state, core.position, Vector2i(max_index, max_index)):
			open_lines += 1
	if core.position.y == 0:
		if _is_path_clear(state, core.position, Vector2i(0, 0)):
			open_lines += 1
		if _is_path_clear(state, core.position, Vector2i(max_index, 0)):
			open_lines += 1
	if core.position.y == max_index:
		if _is_path_clear(state, core.position, Vector2i(0, max_index)):
			open_lines += 1
		if _is_path_clear(state, core.position, Vector2i(max_index, max_index)):
			open_lines += 1
	return open_lines

func _is_path_clear(state, start: Vector2i, target: Vector2i) -> bool:
	if start == target:
		return true
	var delta := target - start
	var direction := Vector2i(signi(delta.x), signi(delta.y))
	if direction.x != 0 and direction.y != 0:
		return false

	var cursor := start + direction
	while cursor != target:
		if state.get_piece_at(cursor) != null:
			return false
		cursor += direction
	return state.get_piece_at(target) == null

func _blocked_core_neighbors(state) -> int:
	var core = state.get_core()
	if core == null:
		return 4

	var count := 0
	for direction: Vector2i in DIRECTIONS:
		var neighbor: Vector2i = core.position + direction
		if not state.is_inside_board(neighbor):
			count += 1
			continue
		var blocker = state.get_piece_at(neighbor)
		if blocker != null and blocker.side == EVEnums.Side.BLOCKADE:
			count += 1
	return count

func _nearest_blockade_distance_to_core(state, core_position: Vector2i) -> int:
	var best := 999
	for piece in state.get_pieces_for_side(EVEnums.Side.BLOCKADE):
		best = min(best, abs(piece.position.x - core_position.x) + abs(piece.position.y - core_position.y))
	if best == 999:
		return state.board_size * 2
	return best

func signi(value: int) -> int:
	if value > 0:
		return 1
	if value < 0:
		return -1
	return 0
