class_name GameRulesConfig
extends RefCounted

var close_battle_enabled: bool = true
var close_battle_start_move: int = 100
var anti_repeat_window: int = 2

func _init(
	p_close_battle_enabled: bool = true,
	p_close_battle_start_move: int = 100,
	p_anti_repeat_window: int = 2
) -> void:
	close_battle_enabled = p_close_battle_enabled
	close_battle_start_move = max(0, p_close_battle_start_move)
	anti_repeat_window = max(1, p_anti_repeat_window)

func copy():
	return get_script().new(close_battle_enabled, close_battle_start_move, anti_repeat_window)
