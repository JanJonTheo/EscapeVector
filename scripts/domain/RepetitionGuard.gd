class_name RepetitionGuard
extends RefCounted

const GameRulesConfig = preload("res://scripts/domain/GameRulesConfig.gd")

static func is_close_battle_active(state) -> bool:
	var config = _rules_config(state)
	return (
		config.close_battle_enabled
		and state.move_history.size() >= config.close_battle_start_move
	)

static func is_move_forbidden(state, move) -> bool:
	if not is_close_battle_active(state):
		return false
	var config = _rules_config(state)
	return is_recent_piece_repetition(state, move, config.anti_repeat_window)

static func is_recent_piece_repetition(state, move, window: int = 2) -> bool:
	var checked := 0
	var max_checked: int = max(1, window)
	for index in range(state.move_history.size() - 1, -1, -1):
		var previous_move = state.move_history[index]
		if previous_move.piece_id != move.piece_id:
			continue
		checked += 1
		if _same_move(previous_move, move) or _reverse_move(previous_move, move):
			return true
		if checked >= max_checked:
			break
	return false

static func _same_move(previous_move, move) -> bool:
	return previous_move.from == move.from and previous_move.to == move.to

static func _reverse_move(previous_move, move) -> bool:
	return previous_move.from == move.to and previous_move.to == move.from

static func _rules_config(state):
	if state != null and state.get("rules_config") != null:
		return state.rules_config
	return GameRulesConfig.new()
