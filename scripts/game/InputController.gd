class_name InputController
extends RefCounted

static func get_selectable_piece_id(state, cell: Vector2i) -> String:
	var piece = state.get_piece_at(cell)
	if piece == null:
		return ""
	if piece.side != state.active_side:
		return ""
	return piece.id

static func is_legal_target(targets: Array, cell: Vector2i) -> bool:
	for target in targets:
		if target == cell:
			return true
	return false

