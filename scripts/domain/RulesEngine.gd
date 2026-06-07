class_name RulesEngine
extends RefCounted

const CaptureResolver = preload("res://scripts/domain/CaptureResolver.gd")
const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const Move = preload("res://scripts/domain/Move.gd")
const RepetitionGuard = preload("res://scripts/domain/RepetitionGuard.gd")
const WinConditionResolver = preload("res://scripts/domain/WinConditionResolver.gd")

const DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]

static func get_legal_moves(state, piece_id: String) -> Array:
	return _get_legal_moves(state, piece_id, true)

static func get_legal_moves_ignoring_turn(state, piece_id: String) -> Array:
	return _get_legal_moves(state, piece_id, false)

static func is_move_legal(state, move) -> bool:
	for legal_move in get_legal_moves(state, move.piece_id):
		if legal_move.same_cells(move):
			return true
	return false

static func apply_move(state, move):
	if not is_move_legal(state, move):
		return state.copy()

	var next_state = state.copy()
	var piece = next_state.get_piece(move.piece_id)
	piece.position = move.to
	next_state.move_history.append(Move.new(move.piece_id, move.from, move.to))

	var captured_ids: Array[String] = CaptureResolver.resolve_captures(next_state, piece.id)
	next_state.captured_last_move = captured_ids
	for captured_id: String in captured_ids:
		next_state.mark_captured(captured_id)

	next_state.status = WinConditionResolver.resolve_status(next_state, piece.id)
	if next_state.status == EVEnums.GameStatus.RUNNING:
		next_state.active_side = EVEnums.other_side(next_state.active_side)
		next_state.status = WinConditionResolver.resolve_no_legal_moves_status(next_state)

	return next_state

static func _get_legal_moves(state, piece_id: String, enforce_turn: bool) -> Array:
	var result: Array = []
	var piece = state.get_piece(piece_id)
	if piece == null or piece.captured:
		return result
	if state.status != EVEnums.GameStatus.RUNNING:
		return result
	if enforce_turn and piece.side != state.active_side:
		return result

	for direction: Vector2i in DIRECTIONS:
		var target: Vector2i = piece.position + direction
		while state.is_inside_board(target):
			if state.get_piece_at(target) != null:
				break
			if state.is_corner(target) and piece.piece_type != EVEnums.PieceType.CORE:
				break
			var move := Move.new(piece.id, piece.position, target)
			if not RepetitionGuard.is_move_forbidden(state, move):
				result.append(move)
			target += direction

	return result
