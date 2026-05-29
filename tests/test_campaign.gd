extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const LevelFactory = preload("res://scripts/domain/LevelFactory.gd")
const SaveStore = preload("res://scripts/autoload/SaveStore.gd")

const TEST_SAVE_PATH := "user://escape_vector_campaign_test_save.json"

func run(t) -> void:
	_test_level_data_loads(t)
	_test_save_store_unlock_flow(t)

func _test_level_data_loads(t) -> void:
	var levels := LevelFactory.load_campaign_levels()
	t.assert_eq(levels.size(), 10, "campaign has ten JSON levels")

	for level in levels:
		t.assert_true(str(level.get("id", "")) != "", "campaign level has id")
		t.assert_true(int(level.get("board_size", 0)) == 9, "campaign level has 9x9 board")
		t.assert_true(str(level.get("play_role", "")) != "", "campaign level has play role")
		t.assert_true(int(level.get("difficulty", 0)) >= 1, "campaign level has difficulty")
		t.assert_true(str(level.get("mission_goal", "")) != "", "campaign level has mission goal")
		t.assert_true(typeof(level.get("unlock_condition", {})) == TYPE_DICTIONARY, "campaign level has unlock condition")
		t.assert_true(level.get("start_positions", []).size() > 0, "campaign level has start positions")

		var state = LevelFactory.create_state_from_level_data(level)
		t.assert_eq(state.board_size, 9, "campaign state keeps board size")
		t.assert_eq(state.get_active_piece_type_count(EVEnums.PieceType.CORE), 1, "campaign state has one core")

func _test_save_store_unlock_flow(t) -> void:
	var levels := LevelFactory.load_campaign_levels()
	var store = SaveStore.new(TEST_SAVE_PATH)
	store.reset_progress(levels)

	t.assert_true(store.is_level_unlocked(levels[0], levels), "campaign level 1 is unlocked by default")
	t.assert_false(store.is_level_unlocked(levels[1], levels), "campaign level 2 starts locked")
	t.assert_false(store.is_level_completed(levels[0]), "campaign level 1 starts incomplete")

	store.mark_level_completed(levels[0], levels)
	t.assert_true(store.is_level_completed(levels[0]), "campaign level 1 completion persists")
	t.assert_true(store.is_level_unlocked(levels[1], levels), "campaign level 2 unlocks after level 1 completion")

	var reloaded_store = SaveStore.new(TEST_SAVE_PATH)
	t.assert_true(reloaded_store.is_level_completed(levels[0]), "campaign completion survives reload")
	t.assert_true(reloaded_store.is_level_unlocked(levels[1], levels), "campaign unlock survives reload")

