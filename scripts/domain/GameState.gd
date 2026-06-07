class_name GameState
extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameRulesConfig = preload("res://scripts/domain/GameRulesConfig.gd")
const Move = preload("res://scripts/domain/Move.gd")
const PieceState = preload("res://scripts/domain/PieceState.gd")

const DEFAULT_BOARD_SIZE := 9

var board_size: int
var active_side: int = EVEnums.Side.ESCAPE
var pieces: Dictionary = {}
var move_history: Array = []
var status: int = EVEnums.GameStatus.RUNNING
var captured_last_move: Array[String] = []
var rules_config = GameRulesConfig.new()

func _init(p_board_size: int = DEFAULT_BOARD_SIZE) -> void:
	board_size = p_board_size

func copy():
	var cloned = get_script().new(board_size)
	cloned.active_side = active_side
	cloned.status = status
	cloned.rules_config = rules_config.copy()
	for piece_id: String in pieces.keys():
		var piece = pieces[piece_id]
		cloned.pieces[piece_id] = piece.copy()
	for move in move_history:
		cloned.move_history.append(move.copy())
	for piece_id: String in captured_last_move:
		cloned.captured_last_move.append(piece_id)
	return cloned

func add_piece(piece) -> void:
	pieces[piece.id] = piece

func get_piece(piece_id: String):
	return pieces.get(piece_id, null)

func get_piece_at(position: Vector2i):
	for piece in pieces.values():
		if not piece.captured and piece.position == position:
			return piece
	return null

func get_core():
	for piece in pieces.values():
		if not piece.captured and piece.piece_type == EVEnums.PieceType.CORE:
			return piece
	return null

func mark_captured(piece_id: String) -> void:
	var piece = get_piece(piece_id)
	if piece != null:
		piece.captured = true

func get_active_pieces() -> Array:
	var result: Array = []
	for piece in pieces.values():
		if not piece.captured:
			result.append(piece)
	return result

func get_pieces_for_side(side: int) -> Array:
	var result: Array = []
	for piece in pieces.values():
		if not piece.captured and piece.side == side:
			result.append(piece)
	return result

func get_active_piece_count(side: int) -> int:
	return get_pieces_for_side(side).size()

func get_active_piece_type_count(piece_type: int) -> int:
	var count := 0
	for piece in pieces.values():
		if not piece.captured and piece.piece_type == piece_type:
			count += 1
	return count

func is_inside_board(position: Vector2i) -> bool:
	return position.x >= 0 and position.y >= 0 and position.x < board_size and position.y < board_size

func is_corner(position: Vector2i) -> bool:
	if not is_inside_board(position):
		return false
	var max_index := board_size - 1
	return (
		(position.x == 0 and position.y == 0)
		or (position.x == max_index and position.y == 0)
		or (position.x == 0 and position.y == max_index)
		or (position.x == max_index and position.y == max_index)
	)
