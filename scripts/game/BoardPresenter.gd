class_name BoardPresenter
extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const RepetitionGuard = preload("res://scripts/domain/RepetitionGuard.gd")

static func build_board_model(state, visible_captured_piece_ids: Array = []) -> Dictionary:
	var piece_views: Array = []
	for piece in state.get_active_pieces():
		_add_piece_view(piece_views, piece)

	for piece_id: String in visible_captured_piece_ids:
		var captured_piece = state.get_piece(piece_id)
		if captured_piece != null and captured_piece.captured:
			_add_piece_view(piece_views, captured_piece)

	return {
		"board_size": state.board_size,
		"pieces": piece_views,
	}

static func _add_piece_view(piece_views: Array, piece) -> void:
	piece_views.append({
		"id": piece.id,
		"position": piece.position,
		"side": piece.side,
		"piece_type": piece.piece_type,
		"label": _piece_label(piece.piece_type),
		"fill_color": _piece_fill_color(piece.side, piece.piece_type),
		"outline_color": _piece_outline_color(piece.side, piece.piece_type),
	})

static func move_targets(moves: Array) -> Array:
	var result: Array = []
	for move in moves:
		result.append(move.to)
	return result

static func active_side_text(state) -> String:
	if state.active_side == EVEnums.Side.ESCAPE:
		return "Turn: Escape"
	return "Turn: Blockade"

static func status_text(state) -> String:
	match state.status:
		EVEnums.GameStatus.ESCAPE_WIN:
			return "Status: Escape wins"
		EVEnums.GameStatus.BLOCKADE_WIN:
			return "Status: Blockade wins"
		EVEnums.GameStatus.DRAW:
			return "Status: Draw"
		_:
			return "Status: Running"

static func move_count_text(state) -> String:
	if RepetitionGuard.is_close_battle_active(state):
		return "Moves: %d - Close Battle" % state.move_history.size()
	return "Moves: %d" % state.move_history.size()

static func captured_text(state) -> String:
	return "Captured last move: %d" % state.captured_last_move.size()

static func selection_text(selected_piece_id: String, legal_moves: Array) -> String:
	if selected_piece_id.is_empty():
		return "Selected: none"
	return "Selected: %s (%d moves)" % [selected_piece_id, legal_moves.size()]

static func _piece_label(piece_type: int) -> String:
	match piece_type:
		EVEnums.PieceType.CORE:
			return "C"
		EVEnums.PieceType.ESCORT:
			return "E"
		EVEnums.PieceType.DRONE:
			return "D"
		_:
			return "?"

static func _piece_fill_color(side: int, piece_type: int) -> Color:
	if piece_type == EVEnums.PieceType.CORE:
		return Color(1.0, 0.76, 0.22, 1.0)
	if side == EVEnums.Side.ESCAPE:
		return Color(0.18, 0.74, 0.93, 1.0)
	return Color(0.93, 0.26, 0.33, 1.0)

static func _piece_outline_color(side: int, piece_type: int) -> Color:
	if piece_type == EVEnums.PieceType.CORE:
		return Color(1.0, 0.96, 0.64, 1.0)
	if side == EVEnums.Side.ESCAPE:
		return Color(0.62, 0.92, 1.0, 1.0)
	return Color(1.0, 0.64, 0.68, 1.0)
