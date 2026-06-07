extends SceneTree

const AudioManager = preload("res://scripts/game/AudioManager.gd")

var failures := 0
var assertions := 0

func _init() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)

func _run() -> void:
	var suites: Array = [
		preload("res://tests/test_rules_engine.gd").new(),
		preload("res://tests/test_repetition_guard.gd").new(),
		preload("res://tests/test_capture_resolver.gd").new(),
		preload("res://tests/test_win_conditions.gd").new(),
		preload("res://tests/test_multiplayer.gd").new(),
		preload("res://tests/test_game_scene.gd").new(),
		preload("res://tests/test_tutorial.gd").new(),
		preload("res://tests/test_ai_player.gd").new(),
		preload("res://tests/test_campaign.gd").new(),
		preload("res://tests/test_ui_assets.gd").new(),
		preload("res://tests/test_audio_pack.gd").new(),
		preload("res://tests/test_phase7_polish.gd").new(),
		preload("res://tests/test_end_preview.gd").new(),
	]

	for suite in suites:
		suite.run(self)

	if failures == 0:
		print("All %d assertions passed." % assertions)
	else:
		printerr("%d of %d assertions failed." % [failures, assertions])

	AudioManager.shutdown()
	quit(failures)

func assert_true(condition: bool, message: String) -> void:
	assertions += 1
	if condition:
		print("PASS: %s" % message)
	else:
		failures += 1
		printerr("FAIL: %s" % message)

func assert_false(condition: bool, message: String) -> void:
	assert_true(not condition, message)

func assert_eq(actual: Variant, expected: Variant, message: String) -> void:
	assertions += 1
	if actual == expected:
		print("PASS: %s" % message)
	else:
		failures += 1
		printerr("FAIL: %s - expected %s, got %s" % [message, str(expected), str(actual)])
