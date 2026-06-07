class_name MoveCodec
extends RefCounted

const Move = preload("res://scripts/domain/Move.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")
const StateHasher = preload("res://scripts/domain/StateHasher.gd")

static func move_to_packet(state, move) -> Dictionary:
	return {
		"turn_index": state.move_history.size(),
		"piece_id": move.piece_id,
		"from": _vector_to_array(move.from),
		"to": _vector_to_array(move.to),
		"previous_state_hash": StateHasher.hash_state(state),
	}

static func packet_to_move(packet: Dictionary):
	return Move.new(
		str(packet.get("piece_id", "")),
		_vector_from_array(packet.get("from", [])),
		_vector_from_array(packet.get("to", []))
	)

static func validate_move_packet(state, packet: Dictionary) -> Dictionary:
	if int(packet.get("turn_index", -1)) != state.move_history.size():
		return _invalid("turn_index")
	if str(packet.get("previous_state_hash", "")) != StateHasher.hash_state(state):
		return _invalid("previous_state_hash")

	var move = packet_to_move(packet)
	if not RulesEngine.is_move_legal(state, move):
		return _invalid("illegal_move")
	return {"valid": true, "reason": ""}

static func apply_move_packet(state, packet: Dictionary) -> Dictionary:
	var validation := validate_move_packet(state, packet)
	if not bool(validation.get("valid", false)):
		return {
			"accepted": false,
			"reason": str(validation.get("reason", "")),
			"state": state.copy(),
			"resulting_state_hash": StateHasher.hash_state(state),
		}

	var next_state = RulesEngine.apply_move(state, packet_to_move(packet))
	return {
		"accepted": true,
		"reason": "",
		"state": next_state,
		"resulting_state_hash": StateHasher.hash_state(next_state),
	}

static func ack_matches(state, ack: Dictionary) -> bool:
	return str(ack.get("resulting_state_hash", "")) == StateHasher.hash_state(state)

static func _invalid(reason: String) -> Dictionary:
	return {"valid": false, "reason": reason}

static func _vector_to_array(value: Vector2i) -> Array[int]:
	return [value.x, value.y]

static func _vector_from_array(value) -> Vector2i:
	if typeof(value) == TYPE_ARRAY and value.size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	return Vector2i.ZERO
