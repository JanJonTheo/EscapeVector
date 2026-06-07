class_name GameplayOptions
extends RefCounted

static var show_my_sandwich_captures := false
static var show_opponent_sandwich_captures := false

static func set_show_my_sandwich_captures(enabled: bool) -> void:
	show_my_sandwich_captures = enabled

static func toggle_show_my_sandwich_captures() -> bool:
	show_my_sandwich_captures = not show_my_sandwich_captures
	return show_my_sandwich_captures

static func set_show_opponent_sandwich_captures(enabled: bool) -> void:
	show_opponent_sandwich_captures = enabled

static func toggle_show_opponent_sandwich_captures() -> bool:
	show_opponent_sandwich_captures = not show_opponent_sandwich_captures
	return show_opponent_sandwich_captures
