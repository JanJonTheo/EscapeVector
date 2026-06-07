class_name SandwichCaptureHintPresenter
extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameplayOptions = preload("res://scripts/game/GameplayOptions.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")

static func build_hints(state, selected_piece_id: String, legal_moves: Array) -> Dictionary:
	var result := {
		"my": [],
		"opponent": [],
	}
	if state == null or selected_piece_id.is_empty():
		return result
	if not GameplayOptions.show_my_sandwich_captures and not GameplayOptions.show_opponent_sandwich_captures:
		return result

	var selected_piece = state.get_piece(selected_piece_id)
	if selected_piece == null or selected_piece.piece_type == EVEnums.PieceType.CORE:
		return result

	for move in legal_moves:
		var next_state = RulesEngine.apply_move(state, move)
		for captured_id: String in next_state.captured_last_move:
			var captured_piece = next_state.get_piece(captured_id)
			if captured_piece == null:
				continue
			if captured_id == selected_piece_id:
				if GameplayOptions.show_opponent_sandwich_captures:
					var opponent_line: Array = _self_capture_line(next_state, captured_piece)
					if not opponent_line.is_empty():
						result["opponent"].append({"cells": opponent_line})
				continue
			if GameplayOptions.show_my_sandwich_captures:
				var my_line: Array = _capture_line_for_move(state, move, captured_piece)
				if not my_line.is_empty():
					result["my"].append({"cells": my_line})

	return result

static func _capture_line_for_move(previous_state, move, captured_piece) -> Array:
	var direction: Vector2i = captured_piece.position - move.to
	if abs(direction.x) + abs(direction.y) != 1:
		return []
	var anchor_cell: Vector2i = captured_piece.position + direction
	if not previous_state.is_inside_board(anchor_cell):
		return []
	return [move.to, captured_piece.position, anchor_cell]

static func _self_capture_line(source_state, captured_piece) -> Array:
	var axes: Array[Vector2i] = [
		Vector2i(1, 0),
		Vector2i(0, 1),
	]
	for axis: Vector2i in axes:
		var first = source_state.get_piece_at(captured_piece.position + axis)
		var second = source_state.get_piece_at(captured_piece.position - axis)
		if _is_hostile_capture_side(first, captured_piece.side) and _is_hostile_capture_side(second, captured_piece.side):
			return [first.position, captured_piece.position, second.position]
	return []

static func _is_hostile_capture_side(piece, side: int) -> bool:
	return piece != null and piece.side != side and piece.piece_type != EVEnums.PieceType.CORE
