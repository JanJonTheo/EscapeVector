class_name LevelFactory
extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const PieceState = preload("res://scripts/domain/PieceState.gd")

const LEVELS_DIR := "res://data/levels"

static func create_default_state():
	var data := load_level_data("res://data/levels/level_001_default.json")
	if not data.is_empty():
		return create_state_from_level_data(data)
	return GameState.new(GameState.DEFAULT_BOARD_SIZE)

static func create_state_from_level_data(level_data: Dictionary):
	var state = GameState.new(int(level_data.get("board_size", GameState.DEFAULT_BOARD_SIZE)))
	state.active_side = _side_from_string(str(level_data.get("active_side", "escape")))
	state.status = EVEnums.GameStatus.RUNNING

	for piece_data in level_data.get("start_positions", []):
		state.add_piece(PieceState.new(
			str(piece_data.get("id", "")),
			_side_from_string(str(piece_data.get("side", "escape"))),
			_piece_type_from_string(str(piece_data.get("type", "escort"))),
			_vector_from_array(piece_data.get("position", [0, 0]))
		))
	return state

static func load_level_data(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}

	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}

	var data: Dictionary = parsed
	data["path"] = path
	return data

static func load_campaign_levels() -> Array:
	var levels: Array = []
	var dir := DirAccess.open(LEVELS_DIR)
	if dir == null:
		return levels

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while not file_name.is_empty():
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var level_data := load_level_data("%s/%s" % [LEVELS_DIR, file_name])
			if not level_data.is_empty():
				levels.append(level_data)
		file_name = dir.get_next()
	dir.list_dir_end()

	levels.sort_custom(Callable(LevelFactory, "_sort_levels_by_index"))
	return levels

static func role_from_level_data(level_data: Dictionary) -> int:
	return _side_from_string(str(level_data.get("play_role", "escape")))

static func _sort_levels_by_index(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("index", 0)) < int(b.get("index", 0))

static func _side_from_string(value: String) -> int:
	if value.to_lower() == "blockade":
		return EVEnums.Side.BLOCKADE
	return EVEnums.Side.ESCAPE

static func _piece_type_from_string(value: String) -> int:
	match value.to_lower():
		"core":
			return EVEnums.PieceType.CORE
		"drone":
			return EVEnums.PieceType.DRONE
		_:
			return EVEnums.PieceType.ESCORT

static func _vector_from_array(value) -> Vector2i:
	if typeof(value) == TYPE_ARRAY and value.size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	return Vector2i.ZERO
