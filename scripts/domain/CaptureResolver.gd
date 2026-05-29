class_name CaptureResolver
extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")

const DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]

static func resolve_captures(state, moved_piece_id: String) -> Array[String]:
	var captured_ids: Array[String] = []
	var moved_piece = state.get_piece(moved_piece_id)
	if moved_piece == null or moved_piece.captured:
		return captured_ids

	for direction: Vector2i in DIRECTIONS:
		var adjacent_position: Vector2i = moved_piece.position + direction
		var anchor_position: Vector2i = moved_piece.position + (direction * 2)
		if not state.is_inside_board(adjacent_position) or not state.is_inside_board(anchor_position):
			continue

		var candidate = state.get_piece_at(adjacent_position)
		if candidate == null:
			continue
		if candidate.side == moved_piece.side or candidate.piece_type == EVEnums.PieceType.CORE:
			continue

		var anchor = state.get_piece_at(anchor_position)
		if anchor != null and anchor.side == moved_piece.side:
			captured_ids.append(candidate.id)

	return captured_ids
