class_name EndStatePresenter
extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")

const MODE_ESCAPE_WIN := "escape_win"
const MODE_BLOCKADE_WIN := "blockade_win"
const MODE_DRAW := "draw"

const DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]

static func build_highlight(state) -> Dictionary:
	if state == null:
		return _empty_highlight(MODE_DRAW)

	match state.status:
		EVEnums.GameStatus.ESCAPE_WIN:
			return _escape_highlight(state)
		EVEnums.GameStatus.BLOCKADE_WIN:
			return _blockade_highlight(state)
		_:
			return _empty_highlight(MODE_DRAW)

static func _escape_highlight(state) -> Dictionary:
	var core = state.get_core()
	var piece_ids: Array[String] = []
	var cells: Array[Vector2i] = []
	if core != null:
		piece_ids.append(core.id)
		cells.append(core.position)
	return {
		"mode": MODE_ESCAPE_WIN,
		"piece_ids": piece_ids,
		"cells": cells,
	}

static func _blockade_highlight(state) -> Dictionary:
	var core = state.get_core()
	var piece_ids: Array[String] = []
	var cells: Array[Vector2i] = []
	if core == null:
		return _empty_highlight(MODE_BLOCKADE_WIN)

	piece_ids.append(core.id)
	cells.append(core.position)
	for direction: Vector2i in DIRECTIONS:
		var blocker_position: Vector2i = core.position + direction
		if not state.is_inside_board(blocker_position):
			continue
		var blocker = state.get_piece_at(blocker_position)
		if blocker != null and blocker.side == EVEnums.Side.BLOCKADE:
			piece_ids.append(blocker.id)
			cells.append(blocker.position)

	return {
		"mode": MODE_BLOCKADE_WIN,
		"piece_ids": piece_ids,
		"cells": cells,
	}

static func _empty_highlight(mode: String) -> Dictionary:
	return {
		"mode": mode,
		"piece_ids": [],
		"cells": [],
	}
