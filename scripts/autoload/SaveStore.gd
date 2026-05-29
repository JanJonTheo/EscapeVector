class_name SaveStore
extends RefCounted

const DEFAULT_SAVE_PATH := "user://escape_vector_save.json"

var save_path := DEFAULT_SAVE_PATH

func _init(p_save_path: String = DEFAULT_SAVE_PATH) -> void:
	save_path = p_save_path

func load_data() -> Dictionary:
	if not FileAccess.file_exists(save_path):
		return _default_data()

	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return _default_data()

	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return _default_data()

	var data: Dictionary = parsed
	_normalize_data(data)
	return data

func save_data(data: Dictionary) -> void:
	_normalize_data(data)
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not write save file: %s" % save_path)
		return
	file.store_string(JSON.stringify(data, "\t"))

func ensure_initialized(levels: Array) -> Dictionary:
	var data := load_data()
	var changed := false
	for level in levels:
		if _is_always_unlocked(level) and not data["unlocked_levels"].has(str(level.get("id", ""))):
			data["unlocked_levels"].append(str(level.get("id", "")))
			changed = true
	if changed or not FileAccess.file_exists(save_path):
		save_data(data)
	return data

func is_level_unlocked(level: Dictionary, levels: Array = []) -> bool:
	var data := ensure_initialized(levels)
	return data["unlocked_levels"].has(str(level.get("id", "")))

func is_level_completed(level: Dictionary) -> bool:
	var data := load_data()
	return data["completed_levels"].has(str(level.get("id", "")))

func mark_level_completed(level: Dictionary, levels: Array) -> Dictionary:
	var data := ensure_initialized(levels)
	var level_id := str(level.get("id", ""))
	if not data["completed_levels"].has(level_id):
		data["completed_levels"].append(level_id)
	if not data["unlocked_levels"].has(level_id):
		data["unlocked_levels"].append(level_id)

	for candidate in levels:
		if _unlock_condition_met(candidate, data):
			var candidate_id := str(candidate.get("id", ""))
			if not data["unlocked_levels"].has(candidate_id):
				data["unlocked_levels"].append(candidate_id)

	save_data(data)
	return data

func reset_progress(levels: Array = []) -> void:
	var data := _default_data()
	for level in levels:
		if _is_always_unlocked(level):
			data["unlocked_levels"].append(str(level.get("id", "")))
	save_data(data)

func _default_data() -> Dictionary:
	return {
		"version": 1,
		"unlocked_levels": [],
		"completed_levels": [],
	}

func _normalize_data(data: Dictionary) -> void:
	if not data.has("version"):
		data["version"] = 1
	if not data.has("unlocked_levels") or typeof(data["unlocked_levels"]) != TYPE_ARRAY:
		data["unlocked_levels"] = []
	if not data.has("completed_levels") or typeof(data["completed_levels"]) != TYPE_ARRAY:
		data["completed_levels"] = []

func _is_always_unlocked(level: Dictionary) -> bool:
	var condition: Dictionary = level.get("unlock_condition", {})
	return str(condition.get("type", "")) == "always" or int(level.get("index", 0)) == 1

func _unlock_condition_met(level: Dictionary, data: Dictionary) -> bool:
	if _is_always_unlocked(level):
		return true

	var condition: Dictionary = level.get("unlock_condition", {})
	if str(condition.get("type", "")) == "complete_previous":
		return data["completed_levels"].has(str(condition.get("level_id", "")))

	return false
