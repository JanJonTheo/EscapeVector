class_name Move
extends RefCounted

var piece_id: String
var from: Vector2i
var to: Vector2i

func _init(
	p_piece_id: String = "",
	p_from: Vector2i = Vector2i.ZERO,
	p_to: Vector2i = Vector2i.ZERO
) -> void:
	piece_id = p_piece_id
	from = p_from
	to = p_to

func copy():
	return get_script().new(piece_id, from, to)

func same_cells(other) -> bool:
	return piece_id == other.piece_id and from == other.from and to == other.to
