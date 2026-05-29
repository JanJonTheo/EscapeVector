class_name WinConditionResolver
extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")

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
	return false
