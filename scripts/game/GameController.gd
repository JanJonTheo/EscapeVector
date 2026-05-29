class_name GameController
extends Control

signal game_finished(result: Dictionary)
signal request_home

const AiPlayer = preload("res://scripts/game/AiPlayer.gd")
const BoardPresenter = preload("res://scripts/game/BoardPresenter.gd")
const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const InputController = preload("res://scripts/game/InputController.gd")
const LevelFactory = preload("res://scripts/domain/LevelFactory.gd")
const Move = preload("res://scripts/domain/Move.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")

@onready var board_view: Control = $RootMargin/Layout/BoardSlot/BoardView
@onready var turn_label: Label = $RootMargin/Layout/Hud/HudMargin/HudRow/TurnLabel
@onready var status_label: Label = $RootMargin/Layout/Hud/HudMargin/HudRow/StatusLabel
@onready var move_count_label: Label = $RootMargin/Layout/Hud/HudMargin/HudRow/MoveCountLabel
@onready var role_label: Label = $RootMargin/Layout/Hud/HudMargin/HudRow/RoleLabel
@onready var selection_label: Label = $RootMargin/Layout/Footer/FooterMargin/FooterRow/SelectionLabel
@onready var captured_label: Label = $RootMargin/Layout/Footer/FooterMargin/FooterRow/CapturedLabel
@onready var reset_button: Button = $RootMargin/Layout/Footer/FooterMargin/FooterRow/ResetButton
@onready var home_button: Button = $RootMargin/Layout/Footer/FooterMargin/FooterRow/HomeButton

var state
var selected_piece_id := ""
var legal_moves: Array = []
var selected_role := EVEnums.Side.ESCAPE
var _result_emitted := false
var _ai_player := AiPlayer.new(2)
var _ai_turn_pending := false
var _level_data: Dictionary = {}
var _campaign_mode := false

func _ready() -> void:
	board_view.cell_pressed.connect(_on_board_cell_pressed)
	reset_button.pressed.connect(_on_reset_pressed)
	home_button.pressed.connect(func() -> void: request_home.emit())
	_start_new_game()

func configure(options: Dictionary) -> void:
	_campaign_mode = bool(options.get("campaign", false))
	if options.has("level_data") and typeof(options["level_data"]) == TYPE_DICTIONARY:
		_level_data = options["level_data"].duplicate(true)
		selected_role = LevelFactory.role_from_level_data(_level_data)
		_ai_player.search_depth = clampi(int(_level_data.get("difficulty", 2)), 1, 3)
	else:
		_level_data = {}

	if options.has("role"):
		selected_role = int(options.get("role", selected_role))
	if is_inside_tree():
		_start_new_game()

func _start_new_game() -> void:
	if _level_data.is_empty():
		state = LevelFactory.create_default_state()
	else:
		state = LevelFactory.create_state_from_level_data(_level_data)
	selected_piece_id = ""
	legal_moves.clear()
	_result_emitted = false
	_ai_turn_pending = false
	_refresh_view()
	_maybe_schedule_ai_turn()

func _on_board_cell_pressed(cell: Vector2i) -> void:
	if state == null:
		return

	if _is_ai_turn():
		board_view.flash_invalid_cell(cell)
		return

	if state.status != EVEnums.GameStatus.RUNNING:
		board_view.flash_invalid_cell(cell)
		return

	var targets := BoardPresenter.move_targets(legal_moves)
	if not selected_piece_id.is_empty() and InputController.is_legal_target(targets, cell):
		_apply_selected_move(cell)
		return

	var selectable_piece_id := InputController.get_selectable_piece_id(state, cell)
	if not selectable_piece_id.is_empty():
		_select_piece(selectable_piece_id)
		return

	_clear_selection()
	board_view.flash_invalid_cell(cell)

func _select_piece(piece_id: String) -> void:
	selected_piece_id = piece_id
	legal_moves = RulesEngine.get_legal_moves(state, piece_id)
	_refresh_view()

func _clear_selection() -> void:
	selected_piece_id = ""
	legal_moves.clear()
	_refresh_view()

func _apply_selected_move(target: Vector2i) -> void:
	var piece = state.get_piece(selected_piece_id)
	if piece == null:
		_clear_selection()
		return

	state = RulesEngine.apply_move(state, Move.new(selected_piece_id, piece.position, target))
	selected_piece_id = ""
	legal_moves.clear()
	_refresh_view()
	if state.status != EVEnums.GameStatus.RUNNING and not _result_emitted:
		_result_emitted = true
		call_deferred("_emit_game_finished")
	else:
		_maybe_schedule_ai_turn()

func _on_reset_pressed() -> void:
	_start_new_game()

func _refresh_view() -> void:
	board_view.set_board_model(BoardPresenter.build_board_model(state))
	board_view.set_selection(selected_piece_id, BoardPresenter.move_targets(legal_moves))
	turn_label.text = BoardPresenter.active_side_text(state)
	status_label.text = BoardPresenter.status_text(state)
	move_count_label.text = BoardPresenter.move_count_text(state)
	role_label.text = "Perspective: %s" % _side_name(selected_role)
	selection_label.text = BoardPresenter.selection_text(selected_piece_id, legal_moves)
	captured_label.text = BoardPresenter.captured_text(state)

func _maybe_schedule_ai_turn() -> void:
	if state == null or state.status != EVEnums.GameStatus.RUNNING:
		return
	if not _is_ai_turn() or _ai_turn_pending:
		return

	_ai_turn_pending = true
	selected_piece_id = ""
	legal_moves.clear()
	_refresh_view()
	var tween := create_tween()
	tween.tween_interval(0.28)
	tween.tween_callback(Callable(self, "_play_ai_turn"))

func _play_ai_turn() -> void:
	_ai_turn_pending = false
	if state == null or state.status != EVEnums.GameStatus.RUNNING or not _is_ai_turn():
		return

	var move = _ai_player.choose_move(state)
	if move == null:
		return

	state = RulesEngine.apply_move(state, move)
	selected_piece_id = ""
	legal_moves.clear()
	_refresh_view()
	if state.status != EVEnums.GameStatus.RUNNING and not _result_emitted:
		_result_emitted = true
		call_deferred("_emit_game_finished")

func _is_ai_turn() -> bool:
	return state != null and state.active_side != selected_role

func _emit_game_finished() -> void:
	game_finished.emit(_build_result_payload())

func _build_result_payload() -> Dictionary:
	var captured_count := 0
	for piece in state.pieces.values():
		if piece.captured:
			captured_count += 1

	var winner := "Draw"
	var status := "Transmission ended"
	if state.status == EVEnums.GameStatus.ESCAPE_WIN:
		winner = "Escape wins"
		status = "Core reached a jump gate"
	elif state.status == EVEnums.GameStatus.BLOCKADE_WIN:
		winner = "Blockade wins"
		status = "Core containment complete"

	return {
		"winner": winner,
		"status": status,
		"moves": state.move_history.size(),
		"captures": captured_count,
		"role": _side_name(selected_role),
		"campaign": _campaign_mode,
		"level_id": str(_level_data.get("id", "")),
		"level_index": int(_level_data.get("index", 0)),
		"level_name": str(_level_data.get("name", "Local Match")),
		"player_won": _player_won(),
	}

func _player_won() -> bool:
	return (
		(selected_role == EVEnums.Side.ESCAPE and state.status == EVEnums.GameStatus.ESCAPE_WIN)
		or (selected_role == EVEnums.Side.BLOCKADE and state.status == EVEnums.GameStatus.BLOCKADE_WIN)
	)

func _side_name(side: int) -> String:
	if side == EVEnums.Side.ESCAPE:
		return "Escape"
	return "Blockade"
