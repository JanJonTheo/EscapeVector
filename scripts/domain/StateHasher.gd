class_name StateHasher
extends RefCounted

static func hash_state(state) -> String:
	return canonical_state(state).sha256_text()

static func canonical_state(state) -> String:
	var parts: Array[String] = []
	parts.append("board=%d" % state.board_size)
	parts.append("active=%d" % state.active_side)
	parts.append("status=%d" % state.status)
	if state.get("rules_config") != null:
		parts.append("close=%s" % str(state.rules_config.close_battle_enabled))
		parts.append("close_start=%d" % state.rules_config.close_battle_start_move)
		parts.append("repeat_window=%d" % state.rules_config.anti_repeat_window)

	var piece_ids: Array[String] = []
	for piece_id: String in state.pieces.keys():
		piece_ids.append(piece_id)
	piece_ids.sort()
	for piece_id: String in piece_ids:
		var piece = state.pieces[piece_id]
		parts.append("piece=%s,%d,%d,%d,%d,%s" % [
			piece.id,
			piece.side,
			piece.piece_type,
			piece.position.x,
			piece.position.y,
			str(piece.captured),
		])

	for move in state.move_history:
		parts.append("move=%s,%d,%d,%d,%d" % [
			move.piece_id,
			move.from.x,
			move.from.y,
			move.to.x,
			move.to.y,
		])

	var captured_ids: Array[String] = []
	for piece_id: String in state.captured_last_move:
		captured_ids.append(piece_id)
	captured_ids.sort()
	for piece_id: String in captured_ids:
		parts.append("captured=%s" % piece_id)

	return "|".join(parts)
