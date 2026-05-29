extends RefCounted

func run(t) -> void:
	_test_game_screen_loads(t)
	_test_ui_screens_load(t)

func _test_game_screen_loads(t) -> void:
	var scene = load("res://scenes/screens/GameScreen.tscn")
	t.assert_true(scene != null, "GameScreen scene loads")
	if scene == null:
		return
	var instance = scene.instantiate()
	t.assert_true(instance != null, "GameScreen scene instantiates")
	if instance != null:
		instance.queue_free()

func _test_ui_screens_load(t) -> void:
	var scene_paths: Array[String] = [
		"res://scenes/Main.tscn",
		"res://scenes/screens/HomeScreen.tscn",
		"res://scenes/screens/CampaignMapScreen.tscn",
		"res://scenes/screens/RoleSelectScreen.tscn",
		"res://scenes/screens/TutorialScreen.tscn",
		"res://scenes/screens/ResultsScreen.tscn",
	]
	for scene_path: String in scene_paths:
		var scene = load(scene_path)
		t.assert_true(scene != null, "%s loads" % scene_path)
		if scene == null:
			continue
		var instance = scene.instantiate()
		t.assert_true(instance != null, "%s instantiates" % scene_path)
		if instance != null:
			instance.queue_free()
