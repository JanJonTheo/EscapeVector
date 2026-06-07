extends RefCounted

const BoardViewScene = preload("res://scenes/game/BoardView.tscn")
const AudioManager = preload("res://scripts/game/AudioManager.gd")
const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const EndStatePresenter = preload("res://scripts/game/EndStatePresenter.gd")
const GameController = preload("res://scripts/game/GameController.gd")
const GameState = preload("res://scripts/domain/GameState.gd")
const PieceState = preload("res://scripts/domain/PieceState.gd")

func run(t) -> void:
	_test_game_screen_has_end_preview_overlay(t)
	_test_escape_win_highlight(t)
	_test_blockade_win_highlight(t)
	_test_controller_shows_preview_before_emitting(t)
	_test_next_and_statistics_emit_same_payload(t)
	_test_escape_preview_plays_escape_cue_for_blockade_player(t)
	_test_no_move_payload_status_text(t)
	_test_no_move_escape_win_does_not_play_escape_cue(t)

func _test_game_screen_has_end_preview_overlay(t) -> void:
	var scene = load("res://scenes/screens/GameScreen.tscn")
	t.assert_true(scene != null, "GameScreen loads for end preview structure")
	if scene == null:
		return
	var instance = scene.instantiate()
	var layer = instance.get_node_or_null("EndPreviewLayer")
	t.assert_true(layer != null, "GameScreen has EndPreviewLayer")
	t.assert_true(layer != null and not layer.visible, "EndPreviewLayer starts hidden")
	t.assert_true(instance.get_node_or_null("EndPreviewLayer/CenterContainer/EndPreviewPanel/PreviewMargin/PreviewLayout/ButtonRow/NextButton") != null, "EndPreview has Next button")
	t.assert_true(instance.get_node_or_null("EndPreviewLayer/CenterContainer/EndPreviewPanel/PreviewMargin/PreviewLayout/ButtonRow/StatisticsButton") != null, "EndPreview has Statistics button")
	instance.free()

func _test_escape_win_highlight(t) -> void:
	var state := GameState.new(9)
	state.status = EVEnums.GameStatus.ESCAPE_WIN
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(0, 0)))
	var highlight := EndStatePresenter.build_highlight(state)
	t.assert_eq(str(highlight.get("mode", "")), EndStatePresenter.MODE_ESCAPE_WIN, "Escape win highlight uses escape mode")
	t.assert_true(highlight.get("piece_ids", []).has("core"), "Escape win highlights core piece")
	t.assert_true(highlight.get("cells", []).has(Vector2i(0, 0)), "Escape win highlights corner gate cell")

func _test_blockade_win_highlight(t) -> void:
	var state := GameState.new(9)
	state.status = EVEnums.GameStatus.BLOCKADE_WIN
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(4, 4)))
	state.add_piece(PieceState.new("drone_n", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(4, 3)))
	state.add_piece(PieceState.new("drone_s", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(4, 5)))
	state.add_piece(PieceState.new("drone_w", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 4)))
	state.add_piece(PieceState.new("drone_e", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(5, 4)))
	var highlight := EndStatePresenter.build_highlight(state)
	t.assert_eq(str(highlight.get("mode", "")), EndStatePresenter.MODE_BLOCKADE_WIN, "Blockade win highlight uses blockade mode")
	t.assert_true(highlight.get("piece_ids", []).has("core"), "Blockade win highlights core")
	t.assert_true(highlight.get("piece_ids", []).has("drone_n"), "Blockade win highlights adjacent blockade piece")
	t.assert_true(highlight.get("cells", []).has(Vector2i(4, 4)), "Blockade win highlights core cell")
	t.assert_true(highlight.get("cells", []).has(Vector2i(4, 3)), "Blockade win highlights blockade cell")

func _test_controller_shows_preview_before_emitting(t) -> void:
	var controller = _make_controller_for_preview(_blockade_win_state(), EVEnums.Side.ESCAPE)
	var emitted: Array = []
	controller.game_finished.connect(func(result: Dictionary) -> void: emitted.append(result))
	controller._show_end_preview()
	t.assert_eq(emitted.size(), 0, "GameController does not emit result when preview appears")
	t.assert_true(controller.end_preview_layer.visible, "GameController shows end preview layer")
	t.assert_eq(controller.end_preview_title_label.text, "Defeat", "GameController labels player loss as Defeat")
	t.assert_eq(controller.board_view.end_highlight_mode, EndStatePresenter.MODE_BLOCKADE_WIN, "GameController applies blockade end highlight")
	t.assert_false(controller.reset_button.visible, "GameController hides Reset during end preview")
	controller._on_next_button_pressed()
	t.assert_eq(emitted.size(), 1, "GameController emits result after Next")
	t.assert_eq(str(emitted[0].get("winner", "")), "Blockade wins", "Next emits existing result payload")
	_free_controller(controller)

func _test_next_and_statistics_emit_same_payload(t) -> void:
	var next_payload := _payload_from_button("_on_next_button_pressed")
	var statistics_payload := _payload_from_button("_on_statistics_button_pressed")
	t.assert_eq(next_payload, statistics_payload, "Next and Statistics emit the same result payload")

func _test_escape_preview_plays_escape_cue_for_blockade_player(t) -> void:
	AudioManager.set_audio_enabled(false)
	AudioManager.clear_history()
	var controller = _make_controller_for_preview(_escape_win_state(), EVEnums.Side.BLOCKADE)
	controller._show_end_preview()
	t.assert_eq(AudioManager.cue_history(), [
		AudioManager.CUE_ESCAPE,
		AudioManager.CUE_LOSE,
	], "Escape preview plays hypergate cue even when player loses")
	_free_controller(controller)
	AudioManager.set_audio_enabled(true)

func _test_no_move_payload_status_text(t) -> void:
	var controller = _make_controller_for_preview(_escape_no_moves_state(), EVEnums.Side.BLOCKADE)
	var result: Dictionary = controller._build_result_payload()
	t.assert_eq(str(result.get("winner", "")), "Blockade wins", "no-move payload keeps winning side")
	t.assert_eq(str(result.get("status", "")), "Escape has no legal moves", "no-move payload explains trapped side")
	_free_controller(controller)

func _test_no_move_escape_win_does_not_play_escape_cue(t) -> void:
	AudioManager.set_audio_enabled(false)
	AudioManager.clear_history()
	var controller = _make_controller_for_preview(_blockade_no_moves_state(), EVEnums.Side.ESCAPE)
	controller._show_end_preview()
	t.assert_eq(AudioManager.cue_history(), [
		AudioManager.CUE_WIN,
	], "no-move escape win does not play hypergate escape cue")
	_free_controller(controller)
	AudioManager.set_audio_enabled(true)

func _payload_from_button(method_name: String) -> Dictionary:
	var controller = _make_controller_for_preview(_escape_win_state(), EVEnums.Side.ESCAPE)
	var emitted: Array = []
	controller.game_finished.connect(func(result: Dictionary) -> void: emitted.append(result))
	controller._show_end_preview()
	controller.call(method_name)
	_free_controller(controller)
	if emitted.is_empty():
		return {}
	return emitted[0]

func _make_controller_for_preview(source_state, role: int):
	var controller = GameController.new()
	controller.board_view = BoardViewScene.instantiate()
	controller.end_preview_layer = Control.new()
	controller.end_preview_title_label = Label.new()
	controller.end_preview_status_label = Label.new()
	controller.end_preview_hint_label = Label.new()
	controller.reset_button = Button.new()
	controller.home_button = Button.new()
	controller.next_button = Button.new()
	controller.statistics_button = Button.new()
	controller.state = source_state
	controller.selected_role = role
	return controller

func _free_controller(controller) -> void:
	controller.board_view.free()
	controller.end_preview_layer.free()
	controller.end_preview_title_label.free()
	controller.end_preview_status_label.free()
	controller.end_preview_hint_label.free()
	controller.reset_button.free()
	controller.home_button.free()
	controller.next_button.free()
	controller.statistics_button.free()
	controller.free()

func _escape_win_state():
	var state := GameState.new(9)
	state.status = EVEnums.GameStatus.ESCAPE_WIN
	state.active_side = EVEnums.Side.ESCAPE
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(0, 0)))
	return state

func _blockade_win_state():
	var state := GameState.new(9)
	state.status = EVEnums.GameStatus.BLOCKADE_WIN
	state.active_side = EVEnums.Side.BLOCKADE
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(4, 4)))
	state.add_piece(PieceState.new("drone_n", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(4, 3)))
	state.add_piece(PieceState.new("drone_s", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(4, 5)))
	state.add_piece(PieceState.new("drone_w", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(3, 4)))
	state.add_piece(PieceState.new("drone_e", EVEnums.Side.BLOCKADE, EVEnums.PieceType.DRONE, Vector2i(5, 4)))
	return state

func _escape_no_moves_state():
	var state := GameState.new(9)
	state.status = EVEnums.GameStatus.BLOCKADE_WIN
	state.active_side = EVEnums.Side.ESCAPE
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(4, 4)))
	return state

func _blockade_no_moves_state():
	var state := GameState.new(9)
	state.status = EVEnums.GameStatus.ESCAPE_WIN
	state.active_side = EVEnums.Side.BLOCKADE
	state.add_piece(PieceState.new("core", EVEnums.Side.ESCAPE, EVEnums.PieceType.CORE, Vector2i(4, 4)))
	return state
