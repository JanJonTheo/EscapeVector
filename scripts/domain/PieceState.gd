class_name PieceState
extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")

var id: String
var side: int
var piece_type: int
var position: Vector2i
var captured: bool

func _init(
	p_id: String = "",
	p_side: int = EVEnums.Side.ESCAPE,
	p_piece_type: int = EVEnums.PieceType.ESCORT,
	p_position: Vector2i = Vector2i.ZERO,
	p_captured: bool = false
) -> void:
	id = p_id
	side = p_side
	piece_type = p_piece_type
	position = p_position
	captured = p_captured

func copy():
	return get_script().new(id, side, piece_type, position, captured)
