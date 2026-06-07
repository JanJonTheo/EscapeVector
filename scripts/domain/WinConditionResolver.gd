class_name WinConditionResolver
extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const Move = preload("res://scripts/domain/Move.gd")
const RepetitionGuard = preload("res://scripts/domain/RepetitionGuard.gd")

const DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]

static func resolve_status(state, moved_piece_id: String) -> int:
	var moved_piece = state.get_piece(moved_piece_id)
	if (
		moved_piece != null
		and moved_piece.piece_type == EVEnums.PieceType.CORE
		and state.is_corner(moved_piece.position)
	):
		return EVEnums.GameStatus.ESCAPE_WIN

	if is_core_captured(state):
		return EVEnums.GameStatus.BLOCKADE_WIN

	return EVEnums.GameStatus.RUNNING

static func resolve_no_legal_moves_status(state) -> int:
	if _side_has_legal_move(state, state.active_side):
		return EVEnums.GameStatus.RUNNING
	if state.active_side == EVEnums.Side.ESCAPE:
		return EVEnums.GameStatus.BLOCKADE_WIN
	return EVEnums.GameStatus.ESCAPE_WIN

static func is_core_captured(state) -> bool:
	var core = state.get_core()
	if core == null:
		return false

	for direction: Vector2i in DIRECTIONS:
		var neighbor_position: Vector2i = core.position + direction
		if not state.is_inside_board(neighbor_position):
			continue

		var blocker = state.get_piece_at(neighbor_position)
		if blocker == null:
			return false
		if blocker.side != EVEnums.Side.BLOCKADE:
			return false

	return not _core_has_legal_move(state, core)

static func _core_has_legal_move(state, core) -> bool:
	for direction: Vector2i in DIRECTIONS:
		var target: Vector2i = core.position + direction
		while state.is_inside_board(target):
			if state.get_piece_at(target) != null:
				break
			return true
			target += direction
	return false

static func _side_has_legal_move(state, side: int) -> bool:
	for piece in state.get_pieces_for_side(side):
		if _piece_has_legal_move(state, piece):
			return true
	return false

static func _piece_has_legal_move(state, piece) -> bool:
	for direction: Vector2i in DIRECTIONS:
		var target: Vector2i = piece.position + direction
		while state.is_inside_board(target):
			if state.get_piece_at(target) != null:
				break
			if state.is_corner(target) and piece.piece_type != EVEnums.PieceType.CORE:
				break
			if not RepetitionGuard.is_move_forbidden(state, Move.new(piece.id, piece.position, target)):
				return true
			target += direction
	return false
