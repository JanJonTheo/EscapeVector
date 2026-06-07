extends RefCounted

const AudioManager = preload("res://scripts/game/AudioManager.gd")

func run(t) -> void:
	_test_audio_hooks_record_cues(t)
	_test_audio_and_effect_toggles(t)
	_test_capture_effect_scene_loads(t)
	_test_disabled_effects_skip_capture_nodes(t)

func _test_audio_hooks_record_cues(t) -> void:
	AudioManager.set_audio_enabled(false)
	AudioManager.clear_history()
	AudioManager.play_select()
	AudioManager.play_move()
	AudioManager.play_capture()
	AudioManager.play_win()
	AudioManager.play_lose()
	t.assert_eq(AudioManager.last_cue(), AudioManager.CUE_LOSE, "AudioManager records last cue")
	t.assert_eq(AudioManager.cue_history(), [
		AudioManager.CUE_SELECT,
		AudioManager.CUE_MOVE,
		AudioManager.CUE_CAPTURE,
		AudioManager.CUE_WIN,
		AudioManager.CUE_LOSE,
	], "AudioManager records cue history")
	AudioManager.set_audio_enabled(true)

func _test_audio_and_effect_toggles(t) -> void:
	AudioManager.set_audio_enabled(true)
	AudioManager.set_effects_enabled(true)
	t.assert_false(AudioManager.toggle_audio(), "Audio toggle can disable audio")
	t.assert_false(AudioManager.toggle_effects(), "Effects toggle can disable visual effects")
	t.assert_true(AudioManager.toggle_audio(), "Audio toggle can enable audio")
	t.assert_true(AudioManager.toggle_effects(), "Effects toggle can enable visual effects")

func _test_capture_effect_scene_loads(t) -> void:
	var scene = load("res://scenes/game/CaptureEffectView.tscn")
	t.assert_true(scene != null, "CaptureEffectView scene loads")
	if scene == null:
		return
	var instance = scene.instantiate()
	t.assert_true(instance != null, "CaptureEffectView scene instantiates")
	if instance != null:
		t.assert_true(instance.has_method("play"), "CaptureEffectView exposes play hook")
		instance.free()

func _test_disabled_effects_skip_capture_nodes(t) -> void:
	var scene = load("res://scenes/game/BoardView.tscn")
	t.assert_true(scene != null, "BoardView scene loads for disabled effects test")
	if scene == null:
		return
	var board = scene.instantiate()
	board.size = Vector2(720, 720)
	AudioManager.set_effects_enabled(false)
	board.play_capture_effects([Vector2i(4, 4)], Vector2i(4, 3))
	t.assert_eq(board.get_child_count(), 0, "Disabled effects skip capture effect nodes")
	AudioManager.set_effects_enabled(true)
	board.free()
