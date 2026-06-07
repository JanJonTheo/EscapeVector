extends RefCounted

const AudioManager = preload("res://scripts/game/AudioManager.gd")
const BoardPresenter = preload("res://scripts/game/BoardPresenter.gd")
const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const GameplayOptions = preload("res://scripts/game/GameplayOptions.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const Move = preload("res://scripts/domain/Move.gd")
const PieceState = preload("res://scripts/domain/PieceState.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")
const SandwichCaptureHintPresenter = preload("res://scripts/game/SandwichCaptureHintPresenter.gd")

func run(t) -> void:
	_test_game_screen_loads(t)
	_test_ui_screens_load(t)
	_test_home_screen_credit_and_toggles(t)
	_test_option_screen_toggles(t)
	_test_main_options_navigation(t)
	_test_board_presenter_keeps_capture_preview_piece(t)
	_test_board_view_capture_preview_cells(t)
	_test_sandwich_hint_presenter_my_capture(t)
	_test_sandwich_hint_presenter_opponent_capture(t)
	_test_sandwich_hint_presenter_disabled_options(t)
	_test_sandwich_hint_presenter_ignores_core(t)
	_test_game_controller_capture_line_cells(t)
	_test_game_controller_sets_sandwich_hints(t)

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
		"res://scenes/screens/OptionScreen.tscn",
		"res://scenes/screens/CampaignMapScreen.tscn",
		"res://scenes/screens/RoleSelectScreen.tscn",
		"res://scenes/screens/MultiplayerSelectScreen.tscn",
		"res://scenes/screens/OnlineMatchScreen.tscn",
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

func _test_home_screen_credit_and_toggles(t) -> void:
	var scene = load("res://scenes/screens/HomeScreen.tscn")
	t.assert_true(scene != null, "HomeScreen loads for credit and toggle structure")
	if scene == null:
		return
	var instance = scene.instantiate()
	var license_label = instance.get_node_or_null("RootMargin/Layout/Hero/LicenseLabel")
	var options_button = instance.get_node_or_null("RootMargin/Layout/MenuRow/OptionsButton")
	var exit_button = instance.get_node_or_null("RootMargin/Layout/MenuRow/ExitButton")
	t.assert_true(license_label != null, "HomeScreen has license label")
	t.assert_eq(license_label.text, "All Rights reserved - Propiertary Licencse", "HomeScreen shows proprietary license text")
	t.assert_true(options_button != null, "HomeScreen has an Options button")
	t.assert_eq(options_button.text, "Options", "Options button has clear label")
	t.assert_true(exit_button != null, "HomeScreen has an Exit button")
	t.assert_eq(exit_button.text, "Exit", "Exit button has clear label")
	t.assert_true(instance.get_node_or_null("RootMargin/Layout/TopBand/SettingsButton") == null, "HomeScreen no longer has direct Effects toggle")
	t.assert_true(instance.get_node_or_null("RootMargin/Layout/TopBand/AudioButton") == null, "HomeScreen no longer has direct Audio toggle")
	instance.free()

func _test_option_screen_toggles(t) -> void:
	var scene = load("res://scenes/screens/OptionScreen.tscn")
	t.assert_true(scene != null, "OptionScreen loads for toggles")
	if scene == null:
		return
	var instance = scene.instantiate()
	Engine.get_main_loop().root.add_child(instance)
	var audio_button = instance.get_node_or_null("RootMargin/Layout/OptionsList/AudioButton")
	var effects_button = instance.get_node_or_null("RootMargin/Layout/OptionsList/EffectsButton")
	var my_button = instance.get_node_or_null("RootMargin/Layout/OptionsList/MySandwichButton")
	var opponent_button = instance.get_node_or_null("RootMargin/Layout/OptionsList/OpponentSandwichButton")
	var back_button = instance.get_node_or_null("RootMargin/Layout/FooterRow/BackButton")
	t.assert_true(audio_button != null and audio_button.toggle_mode, "OptionScreen has Audio toggle")
	t.assert_true(effects_button != null and effects_button.toggle_mode, "OptionScreen has Effects toggle")
	t.assert_true(my_button != null and my_button.toggle_mode, "OptionScreen has my sandwich toggle")
	t.assert_true(opponent_button != null and opponent_button.toggle_mode, "OptionScreen has opponent sandwich toggle")
	t.assert_true(back_button != null, "OptionScreen has Back button")
	for button in [audio_button, effects_button, my_button, opponent_button]:
		t.assert_eq(button.get("shape"), 1, "%s uses rounded-rect shape" % button.name)
		t.assert_eq(button.tooltip_text, "", "%s tooltip stays empty" % button.name)
		instance._apply_toggle_text_colors(button)
		_assert_toggle_text_colors(t, button, button.name)

	AudioManager.set_audio_enabled(false)
	AudioManager.set_effects_enabled(false)
	GameplayOptions.set_show_my_sandwich_captures(false)
	GameplayOptions.set_show_opponent_sandwich_captures(false)
	instance._sync_toggle_buttons()
	t.assert_eq(audio_button.text, "Audio: Off", "Audio toggle text reflects disabled state")
	t.assert_eq(effects_button.text, "Effects: Off", "Effects toggle text reflects disabled state")
	t.assert_eq(my_button.text, "Show my possible Sandwich-Captures: Off", "My sandwich toggle text reflects disabled state")
	t.assert_eq(opponent_button.text, "Show possible Opponent Sandwich-Captures: Off", "Opponent sandwich toggle text reflects disabled state")

	audio_button.pressed.emit()
	effects_button.pressed.emit()
	my_button.pressed.emit()
	opponent_button.pressed.emit()
	t.assert_true(AudioManager.audio_enabled, "OptionScreen Audio toggle enables audio")
	t.assert_true(AudioManager.effects_enabled, "OptionScreen Effects toggle enables effects")
	t.assert_true(GameplayOptions.show_my_sandwich_captures, "OptionScreen enables my sandwich hints")
	t.assert_true(GameplayOptions.show_opponent_sandwich_captures, "OptionScreen enables opponent sandwich hints")

	GameplayOptions.set_show_my_sandwich_captures(false)
	GameplayOptions.set_show_opponent_sandwich_captures(false)
	instance.queue_free()

func _test_main_options_navigation(t) -> void:
	var scene = load("res://scenes/Main.tscn")
	t.assert_true(scene != null, "Main scene loads for options navigation")
	if scene == null:
		return
	var main = scene.instantiate()
	Engine.get_main_loop().root.add_child(main)
	main._show_options()
	t.assert_eq(main._current_screen.get_script().resource_path, "res://scripts/ui/OptionScreen.gd", "Main opens OptionScreen")
	main._current_screen.back_requested.emit()
	t.assert_eq(main._current_screen.get_script().resource_path, "res://scripts/ui/HomeScreen.gd", "OptionScreen Back returns Home")
	main.queue_free()

func _test_board_presenter_keeps_capture_preview_piece(t) -> void:
	var state = GameState.new()
	state.add_piece(PieceState.new("escort", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(2, 4)))
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 4), true))

	var model := BoardPresenter.build_board_model(state, ["drone"])
	t.assert_eq(model.get("pieces", []).size(), 2, "BoardPresenter can keep captured piece visible for preview")
	t.assert_true(_piece_model_contains(model, "drone"), "capture preview model includes captured middle piece")

func _test_board_view_capture_preview_cells(t) -> void:
	var scene = load("res://scenes/game/BoardView.tscn")
	t.assert_true(scene != null, "BoardView scene loads for capture preview")
	if scene == null:
		return
	var board = scene.instantiate()
	board.size = Vector2(720, 720)
	AudioManager.set_effects_enabled(false)
	board.show_capture_preview([{"cells": [Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4)]}])
	t.assert_eq(board.capture_preview_cells.size(), 3, "capture preview stores three highlighted cells")
	t.assert_true(board.capture_preview_cells.has(Vector2i(3, 4)), "capture preview highlights middle cell")
	board.set_sandwich_hints(
		[{"cells": [Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4)]}],
		[{"cells": [Vector2i(5, 4), Vector2i(4, 4), Vector2i(3, 4)]}]
	)
	t.assert_eq(board.my_sandwich_hint_lines.size(), 1, "BoardView stores my sandwich hint lines")
	t.assert_eq(board.opponent_sandwich_hint_lines.size(), 1, "BoardView stores opponent sandwich hint lines")
	board.clear_sandwich_hints()
	t.assert_true(board.my_sandwich_hint_lines.is_empty(), "BoardView clears my sandwich hint lines")
	t.assert_true(board.opponent_sandwich_hint_lines.is_empty(), "BoardView clears opponent sandwich hint lines")
	board.clear_capture_preview()
	t.assert_true(board.capture_preview_cells.is_empty(), "capture preview can be cleared")
	AudioManager.set_effects_enabled(true)
	board.free()

func _test_sandwich_hint_presenter_my_capture(t) -> void:
	var state = GameState.new()
	state.add_piece(PieceState.new("escort", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(2, 2)))
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 4)))
	state.add_piece(PieceState.new("anchor", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(4, 4)))
	GameplayOptions.set_show_my_sandwich_captures(true)
	GameplayOptions.set_show_opponent_sandwich_captures(false)

	var hints := SandwichCaptureHintPresenter.build_hints(state, "escort", RulesEngine.get_legal_moves(state, "escort"))
	t.assert_eq(hints["my"].size(), 1, "Presenter returns my sandwich capture hint")
	t.assert_eq(hints["my"][0].get("cells", []), [Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4)], "My sandwich hint contains mover, captured piece, and anchor")
	t.assert_true(hints["opponent"].is_empty(), "Opponent hints stay empty when disabled")
	GameplayOptions.set_show_my_sandwich_captures(false)

func _test_sandwich_hint_presenter_opponent_capture(t) -> void:
	var state = GameState.new()
	state.add_piece(PieceState.new("escort", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(4, 1)))
	state.add_piece(PieceState.new("drone_w", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 4)))
	state.add_piece(PieceState.new("drone_e", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(5, 4)))
	GameplayOptions.set_show_my_sandwich_captures(false)
	GameplayOptions.set_show_opponent_sandwich_captures(true)

	var hints := SandwichCaptureHintPresenter.build_hints(state, "escort", RulesEngine.get_legal_moves(state, "escort"))
	t.assert_true(hints["my"].is_empty(), "My hints stay empty when disabled")
	t.assert_eq(hints["opponent"].size(), 1, "Presenter returns opponent sandwich capture hint")
	var cells: Array = hints["opponent"][0].get("cells", [])
	t.assert_true(cells.has(Vector2i(3, 4)) and cells.has(Vector2i(4, 4)) and cells.has(Vector2i(5, 4)), "Opponent sandwich hint contains both blockers and target")
	GameplayOptions.set_show_opponent_sandwich_captures(false)

func _test_sandwich_hint_presenter_disabled_options(t) -> void:
	var state = GameState.new()
	state.add_piece(PieceState.new("escort", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(2, 2)))
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 4)))
	state.add_piece(PieceState.new("anchor", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(4, 4)))
	GameplayOptions.set_show_my_sandwich_captures(false)
	GameplayOptions.set_show_opponent_sandwich_captures(false)

	var hints := SandwichCaptureHintPresenter.build_hints(state, "escort", RulesEngine.get_legal_moves(state, "escort"))
	t.assert_true(hints["my"].is_empty(), "Presenter returns no my hints when disabled")
	t.assert_true(hints["opponent"].is_empty(), "Presenter returns no opponent hints when disabled")

func _test_sandwich_hint_presenter_ignores_core(t) -> void:
	var state = GameState.new()
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(4, 1)))
	state.add_piece(PieceState.new("drone_w", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 4)))
	state.add_piece(PieceState.new("drone_e", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(5, 4)))
	GameplayOptions.set_show_my_sandwich_captures(true)
	GameplayOptions.set_show_opponent_sandwich_captures(true)

	var hints := SandwichCaptureHintPresenter.build_hints(state, "core", RulesEngine.get_legal_moves(state, "core"))
	t.assert_true(hints["my"].is_empty(), "Core produces no my sandwich hints")
	t.assert_true(hints["opponent"].is_empty(), "Core produces no opponent sandwich hints")
	GameplayOptions.set_show_my_sandwich_captures(false)
	GameplayOptions.set_show_opponent_sandwich_captures(false)

func _test_game_controller_capture_line_cells(t) -> void:
	var scene = load("res://scenes/screens/GameScreen.tscn")
	t.assert_true(scene != null, "GameScreen scene loads for capture line derivation")
	if scene == null:
		return
	var controller = scene.instantiate()
	var state = GameState.new()
	state.add_piece(PieceState.new("escort", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(2, 2)))
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 4)))
	state.add_piece(PieceState.new("anchor", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(4, 4)))
	var move := Move.new("escort", Vector2i(2, 2), Vector2i(2, 4))
	var next_state = RulesEngine.apply_move(state, move)

	var lines: Array = controller._capture_lines_from_move(state, next_state, move)
	t.assert_eq(lines.size(), 1, "GameController derives one sandwich preview line")
	t.assert_eq(lines[0].get("cells", []), [Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4)], "sandwich preview line contains mover, captured piece, and anchor")
	controller.free()

func _test_game_controller_sets_sandwich_hints(t) -> void:
	var scene = load("res://scenes/screens/GameScreen.tscn")
	t.assert_true(scene != null, "GameScreen scene loads for sandwich hint integration")
	if scene == null:
		return
	var controller = scene.instantiate()
	Engine.get_main_loop().root.add_child(controller)
	var state = GameState.new()
	state.add_piece(PieceState.new("escort", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(2, 2)))
	state.add_piece(PieceState.new("drone", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 4)))
	state.add_piece(PieceState.new("anchor", EVEnums.Side.ESCAPE, EVEnums.PieceType.ESCORT, Vector2i(4, 4)))
	controller.state = state
	controller.selected_role = EVEnums.Side.ESCAPE
	GameplayOptions.set_show_my_sandwich_captures(true)
	GameplayOptions.set_show_opponent_sandwich_captures(false)

	controller._select_piece("escort")
	t.assert_eq(controller.board_view.my_sandwich_hint_lines.size(), 1, "GameController sends my sandwich hints to BoardView")
	t.assert_true(controller.board_view.opponent_sandwich_hint_lines.is_empty(), "GameController leaves opponent hints empty when disabled")
	controller._clear_selection()
	t.assert_true(controller.board_view.my_sandwich_hint_lines.is_empty(), "GameController clears sandwich hints with selection")

	GameplayOptions.set_show_my_sandwich_captures(false)
	controller.queue_free()

func _assert_toggle_text_colors(t, button: Button, label: String) -> void:
	t.assert_eq(button.get_theme_color("font_color"), Color.WHITE, "%s font color is white" % label)
	t.assert_eq(button.get_theme_color("font_hover_color"), Color.WHITE, "%s hover font color is white" % label)
	t.assert_eq(button.get_theme_color("font_pressed_color"), Color.WHITE, "%s pressed font color is white" % label)
	t.assert_eq(button.get_theme_color("font_focus_color"), Color.WHITE, "%s focus font color is white" % label)
	t.assert_eq(button.get_theme_color("font_disabled_color"), Color(1.0, 1.0, 1.0, 0.45), "%s disabled font color is translucent white" % label)

func _piece_model_contains(model: Dictionary, piece_id: String) -> bool:
	for piece in model.get("pieces", []):
		if str(piece.get("id", "")) == piece_id:
			return true
	return false
