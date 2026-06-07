class_name GameController
extends Control

signal game_finished(result: Dictionary)
signal request_home

const AiPlayer = preload("res://scripts/game/AiPlayer.gd")
const AudioManager = preload("res://scripts/game/AudioManager.gd")
const BoardPresenter = preload("res://scripts/game/BoardPresenter.gd")
const EndStatePresenter = preload("res://scripts/game/EndStatePresenter.gd")
const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const InputController = preload("res://scripts/game/InputController.gd")
const LevelFactory = preload("res://scripts/domain/LevelFactory.gd")
const Move = preload("res://scripts/domain/Move.gd")
const MoveCodec = preload("res://scripts/domain/MoveCodec.gd")
const MultiplayerSession = preload("res://scripts/game/MultiplayerSession.gd")
const OnlineRelayClient = preload("res://scripts/game/OnlineRelayClient.gd")
const RulesEngine = preload("res://scripts/domain/RulesEngine.gd")
const SandwichCaptureHintPresenter = preload("res://scripts/game/SandwichCaptureHintPresenter.gd")

@onready var board_view: Control = $RootMargin/Layout/BoardSlot/BoardView
@onready var turn_label: Label = $RootMargin/Layout/Hud/HudMargin/HudRow/TurnLabel
@onready var status_label: Label = $RootMargin/Layout/Hud/HudMargin/HudRow/StatusLabel
@onready var move_count_label: Label = $RootMargin/Layout/Hud/HudMargin/HudRow/MoveCountLabel
@onready var role_label: Label = $RootMargin/Layout/Hud/HudMargin/HudRow/RoleLabel
@onready var selection_label: Label = $RootMargin/Layout/Footer/FooterMargin/FooterRow/SelectionLabel
@onready var captured_label: Label = $RootMargin/Layout/Footer/FooterMargin/FooterRow/CapturedLabel
@onready var reset_button: Button = $RootMargin/Layout/Footer/FooterMargin/FooterRow/ResetButton
@onready var home_button: Button = $RootMargin/Layout/Footer/FooterMargin/FooterRow/HomeButton
@onready var end_preview_layer: Control = $EndPreviewLayer
@onready var end_preview_title_label: Label = $EndPreviewLayer/CenterContainer/EndPreviewPanel/PreviewMargin/PreviewLayout/TitleLabel
@onready var end_preview_status_label: Label = $EndPreviewLayer/CenterContainer/EndPreviewPanel/PreviewMargin/PreviewLayout/StatusLabel
@onready var end_preview_hint_label: Label = $EndPreviewLayer/CenterContainer/EndPreviewPanel/PreviewMargin/PreviewLayout/HintLabel
@onready var next_button: Button = $EndPreviewLayer/CenterContainer/EndPreviewPanel/PreviewMargin/PreviewLayout/ButtonRow/NextButton
@onready var statistics_button: Button = $EndPreviewLayer/CenterContainer/EndPreviewPanel/PreviewMargin/PreviewLayout/ButtonRow/StatisticsButton

var state
var selected_piece_id := ""
var legal_moves: Array = []
var selected_role := EVEnums.Side.ESCAPE
var _result_emitted := false
var _ai_player := AiPlayer.new(2)
var _ai_turn_pending := false
var _level_data: Dictionary = {}
var _campaign_mode := false
var game_mode: int = EVEnums.GameMode.VS_AI
var _multiplayer_session := MultiplayerSession.new()
var _online_relay_client: OnlineRelayClient
var _last_online_move_packet: Dictionary = {}
var _pending_result := {}
var _end_preview_visible := false
var _capture_preview_pending := false
var _capture_preview_token := 0
var capture_preview_duration := 3.0

func _ready() -> void:
	board_view.cell_pressed.connect(_on_board_cell_pressed)
	reset_button.pressed.connect(_on_reset_pressed)
	home_button.pressed.connect(func() -> void:
		AudioManager.play_back()
		request_home.emit()
	)
	next_button.pressed.connect(_on_next_button_pressed)
	statistics_button.pressed.connect(_on_statistics_button_pressed)
	_connect_online_relay_client()
	_start_new_game()

func set_online_relay_client(relay_client: OnlineRelayClient) -> void:
	_online_relay_client = relay_client
	_connect_online_relay_client()

func configure(options: Dictionary) -> void:
	_campaign_mode = bool(options.get("campaign", false))
	game_mode = int(options.get("mode", EVEnums.GameMode.VS_AI))
	if options.has("level_data") and typeof(options["level_data"]) == TYPE_DICTIONARY:
		_level_data = options["level_data"].duplicate(true)
		selected_role = LevelFactory.role_from_level_data(_level_data)
		_ai_player.search_depth = clampi(int(_level_data.get("difficulty", 2)), 1, 3)
	else:
		_level_data = {}

	if options.has("role"):
		selected_role = int(options.get("role", selected_role))
	_configure_multiplayer_session(options)
	if is_inside_tree():
		_start_new_game()

func _configure_multiplayer_session(options: Dictionary) -> void:
	_multiplayer_session = MultiplayerSession.new()
	match game_mode:
		EVEnums.GameMode.LOCAL_PVP:
			_multiplayer_session.configure_local_pvp()
		EVEnums.GameMode.ONLINE_PVP:
			_multiplayer_session.configure_online(
				selected_role,
				str(options.get("match_code", ""))
			)
			if bool(options.get("match_ready", false)):
				_multiplayer_session.network_status = EVEnums.NetworkStatus.CONNECTED
		_:
			_multiplayer_session.local_side = selected_role
			_multiplayer_session.remote_side = EVEnums.other_side(selected_role)

func _start_new_game() -> void:
	call_deferred("_start_gameplay_audio")
	if _level_data.is_empty():
		state = LevelFactory.create_default_state()
	else:
		state = LevelFactory.create_state_from_level_data(_level_data)
	selected_piece_id = ""
	legal_moves.clear()
	_result_emitted = false
	_last_online_move_packet = {}
	_pending_result = {}
	_end_preview_visible = false
	_capture_preview_pending = false
	_capture_preview_token += 1
	_ai_turn_pending = false
	_set_end_preview_visible(false)
	_set_footer_actions_enabled(true)
	_refresh_view()
	board_view.clear_last_move()
	board_view.clear_end_highlight()
	board_view.clear_sandwich_hints()
	board_view.clear_capture_preview()
	_maybe_schedule_ai_turn()

func _start_gameplay_audio() -> void:
	AudioManager.play_gameplay_music()

func _on_board_cell_pressed(cell: Vector2i) -> void:
	if state == null:
		return

	if _capture_preview_pending:
		return

	if not _is_local_human_turn():
		AudioManager.play_invalid()
		board_view.flash_invalid_cell(cell)
		return

	if state.status != EVEnums.GameStatus.RUNNING:
		AudioManager.play_invalid()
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
	AudioManager.play_invalid()
	board_view.flash_invalid_cell(cell)

func _select_piece(piece_id: String) -> void:
	selected_piece_id = piece_id
	legal_moves = RulesEngine.get_legal_moves(state, piece_id)
	AudioManager.play_select()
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

	var move := Move.new(selected_piece_id, piece.position, target)
	var outgoing_packet := _build_outgoing_move_packet(move)
	var previous_state = state
	board_view.clear_sandwich_hints()
	state = RulesEngine.apply_move(state, move)
	_finish_outgoing_move_packet(outgoing_packet)
	var captured_ids: Array = state.captured_last_move.duplicate()
	var captured_cells := _captured_positions_from_state(state)
	var capture_lines := _capture_lines_from_move(previous_state, state, move)
	selected_piece_id = ""
	legal_moves.clear()
	_refresh_view(captured_ids)
	AudioManager.play_move(piece.piece_type, piece.side)
	if not captured_cells.is_empty():
		AudioManager.play_capture()
	board_view.set_last_move(move.from, move.to)
	board_view.play_capture_effects(captured_cells, move.to)
	if not captured_ids.is_empty():
		_start_capture_preview(captured_ids, capture_lines)
	else:
		_continue_after_move()

func _on_reset_pressed() -> void:
	_start_new_game()

func _refresh_view(visible_captured_piece_ids: Array = []) -> void:
	board_view.set_board_model(BoardPresenter.build_board_model(state, visible_captured_piece_ids))
	board_view.set_selection(selected_piece_id, BoardPresenter.move_targets(legal_moves))
	if visible_captured_piece_ids.is_empty() and not _capture_preview_pending and not selected_piece_id.is_empty():
		_sync_sandwich_hints()
	else:
		board_view.clear_sandwich_hints()
	turn_label.text = BoardPresenter.active_side_text(state)
	status_label.text = BoardPresenter.status_text(state)
	move_count_label.text = BoardPresenter.move_count_text(state)
	role_label.text = _role_status_text()
	selection_label.text = BoardPresenter.selection_text(selected_piece_id, legal_moves)
	captured_label.text = BoardPresenter.captured_text(state)

func _maybe_schedule_ai_turn() -> void:
	if state == null or state.status != EVEnums.GameStatus.RUNNING:
		return
	if not _is_ai_turn() or _ai_turn_pending or _capture_preview_pending:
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

	var moving_piece = state.get_piece(move.piece_id)
	var previous_state = state
	board_view.clear_sandwich_hints()
	state = RulesEngine.apply_move(state, move)
	var captured_ids: Array = state.captured_last_move.duplicate()
	var captured_cells := _captured_positions_from_state(state)
	var capture_lines := _capture_lines_from_move(previous_state, state, move)
	selected_piece_id = ""
	legal_moves.clear()
	_refresh_view(captured_ids)
	if moving_piece != null:
		AudioManager.play_move(moving_piece.piece_type, moving_piece.side)
	else:
		AudioManager.play_move()
	if not captured_cells.is_empty():
		AudioManager.play_capture()
	board_view.set_last_move(move.from, move.to)
	board_view.play_capture_effects(captured_cells, move.to)
	if not captured_ids.is_empty():
		_start_capture_preview(captured_ids, capture_lines)
	else:
		_continue_after_move()

func _is_ai_turn() -> bool:
	return (
		game_mode == EVEnums.GameMode.VS_AI
		and state != null
		and state.active_side != selected_role
	)

func _is_local_human_turn() -> bool:
	if state == null or state.status != EVEnums.GameStatus.RUNNING:
		return false
	if game_mode == EVEnums.GameMode.VS_AI:
		return state.active_side == selected_role
	return _multiplayer_session.is_local_human_side(state.active_side)

func _build_outgoing_move_packet(move) -> Dictionary:
	if game_mode != EVEnums.GameMode.ONLINE_PVP:
		return {}
	if state == null or state.active_side != selected_role:
		return {}
	return _multiplayer_session.build_local_move_packet(state, move)

func _finish_outgoing_move_packet(packet: Dictionary) -> void:
	if packet.is_empty() or state == null:
		return
	packet["resulting_state_hash"] = _multiplayer_session.current_state_hash(state)
	_last_online_move_packet = packet.duplicate(true)
	if _online_relay_client != null:
		_online_relay_client.send_move(packet)

func apply_remote_move_packet(packet: Dictionary) -> bool:
	if state == null or game_mode != EVEnums.GameMode.ONLINE_PVP:
		return false
	var move = MoveCodec.packet_to_move(packet)
	var previous_state = state
	var result := _multiplayer_session.apply_remote_move_packet(state, packet)
	if not bool(result.get("accepted", false)):
		_refresh_view()
		if _online_relay_client != null:
			_online_relay_client.send_desync(str(result.get("reason", "invalid_remote_move")))
		return false
	state = result.get("state", state)
	var captured_ids: Array = state.captured_last_move.duplicate()
	var captured_cells := _captured_positions_from_state(state)
	var capture_lines := _capture_lines_from_move(previous_state, state, move)
	selected_piece_id = ""
	legal_moves.clear()
	_refresh_view(captured_ids)
	board_view.set_last_move(move.from, move.to)
	board_view.play_capture_effects(captured_cells, move.to)
	if not captured_ids.is_empty():
		_start_capture_preview(captured_ids, capture_lines)
	else:
		_continue_after_move()
	if _online_relay_client != null:
		_online_relay_client.send_ack(_multiplayer_session.current_state_hash(state))
	return true

func _connect_online_relay_client() -> void:
	if _online_relay_client == null:
		return
	var move_callable := Callable(self, "_on_remote_move")
	if not _online_relay_client.remote_move.is_connected(move_callable):
		_online_relay_client.remote_move.connect(move_callable)
	var ack_callable := Callable(self, "_on_remote_ack")
	if not _online_relay_client.remote_ack.is_connected(ack_callable):
		_online_relay_client.remote_ack.connect(ack_callable)
	var peer_left_callable := Callable(self, "_on_online_peer_left")
	if not _online_relay_client.peer_left.is_connected(peer_left_callable):
		_online_relay_client.peer_left.connect(peer_left_callable)
	var error_callable := Callable(self, "_on_online_relay_error")
	if not _online_relay_client.relay_error.is_connected(error_callable):
		_online_relay_client.relay_error.connect(error_callable)

func _on_remote_move(packet: Dictionary) -> void:
	apply_remote_move_packet(packet)

func _on_remote_ack(ack: Dictionary) -> void:
	if state == null:
		return
	if not _multiplayer_session.confirm_ack(state, ack):
		if _online_relay_client != null:
			_online_relay_client.send_desync("ack_hash_mismatch")
	_refresh_view()

func _on_online_peer_left() -> void:
	_multiplayer_session.network_status = EVEnums.NetworkStatus.RECONNECTING
	selected_piece_id = ""
	legal_moves.clear()
	_refresh_view()

func _on_online_relay_error(code: String, _message: String) -> void:
	if code == "desync":
		_multiplayer_session.network_status = EVEnums.NetworkStatus.DESYNC
	elif game_mode == EVEnums.GameMode.ONLINE_PVP:
		_multiplayer_session.network_status = EVEnums.NetworkStatus.RECONNECTING
	selected_piece_id = ""
	legal_moves.clear()
	_refresh_view()

func _sync_sandwich_hints() -> void:
	var hints: Dictionary = SandwichCaptureHintPresenter.build_hints(state, selected_piece_id, legal_moves)
	board_view.set_sandwich_hints(hints.get("my", []), hints.get("opponent", []))

func _captured_positions_from_state(source_state) -> Array:
	var captured_cells: Array = []
	for captured_id: String in source_state.captured_last_move:
		var captured_piece = source_state.get_piece(captured_id)
		if captured_piece != null:
			captured_cells.append(captured_piece.position)
	return captured_cells

func _start_capture_preview(captured_ids: Array, capture_lines: Array) -> void:
	_capture_preview_pending = true
	_capture_preview_token += 1
	var token := _capture_preview_token
	board_view.clear_sandwich_hints()
	if capture_lines.is_empty():
		capture_lines = _fallback_capture_lines(captured_ids)
	board_view.show_capture_preview(capture_lines)
	if capture_preview_duration > 0.0:
		await get_tree().create_timer(capture_preview_duration).timeout
	else:
		await get_tree().process_frame
	if token != _capture_preview_token or state == null:
		return
	_capture_preview_pending = false
	board_view.clear_capture_preview()
	_refresh_view()
	_continue_after_move()

func _continue_after_move() -> void:
	if state.status != EVEnums.GameStatus.RUNNING and not _end_preview_visible:
		call_deferred("_show_end_preview")
	else:
		_maybe_schedule_ai_turn()

func _capture_lines_from_move(previous_state, next_state, move) -> Array:
	var lines: Array = []
	for captured_id: String in next_state.captured_last_move:
		var captured_piece = next_state.get_piece(captured_id)
		if captured_piece == null:
			continue
		if captured_id == move.piece_id:
			var self_capture_line: Array = _self_capture_line(next_state, captured_piece)
			if not self_capture_line.is_empty():
				lines.append({"cells": self_capture_line})
			continue

		var direction: Vector2i = captured_piece.position - move.to
		if abs(direction.x) + abs(direction.y) != 1:
			continue
		var anchor_cell: Vector2i = captured_piece.position + direction
		if previous_state.is_inside_board(anchor_cell):
			lines.append({"cells": [move.to, captured_piece.position, anchor_cell]})
	return lines

func _self_capture_line(source_state, captured_piece) -> Array:
	var axes: Array[Vector2i] = [
		Vector2i(1, 0),
		Vector2i(0, 1),
	]
	for axis: Vector2i in axes:
		var first = source_state.get_piece_at(captured_piece.position + axis)
		var second = source_state.get_piece_at(captured_piece.position - axis)
		if _is_hostile_capture_side(first, captured_piece.side) and _is_hostile_capture_side(second, captured_piece.side):
			return [first.position, captured_piece.position, second.position]
	return []

func _is_hostile_capture_side(piece, side: int) -> bool:
	return piece != null and piece.side != side and piece.piece_type != EVEnums.PieceType.CORE

func _fallback_capture_lines(captured_ids: Array) -> Array:
	var lines: Array = []
	for captured_id: String in captured_ids:
		var captured_piece = state.get_piece(captured_id)
		if captured_piece != null:
			lines.append({"cells": [captured_piece.position]})
	return lines

func _show_end_preview() -> void:
	if state == null or state.status == EVEnums.GameStatus.RUNNING or _end_preview_visible:
		return
	board_view.clear_sandwich_hints()
	_pending_result = _build_result_payload()
	_end_preview_visible = true
	_set_end_preview_visible(true)
	_set_footer_actions_enabled(false)
	_apply_end_highlight()
	end_preview_title_label.text = _end_preview_title_text()
	end_preview_status_label.text = str(_pending_result.get("status", "Transmission ended"))
	end_preview_hint_label.text = "Review the final board before opening the mission statistics."
	if state.status == EVEnums.GameStatus.DRAW:
		return
	if _is_core_escape_win():
		AudioManager.play_escape()
	if _player_won():
		AudioManager.play_win()
	else:
		AudioManager.play_lose()

func _on_next_button_pressed() -> void:
	_confirm_end_preview()

func _on_statistics_button_pressed() -> void:
	_confirm_end_preview()

func _confirm_end_preview() -> void:
	if _pending_result.is_empty() or _result_emitted:
		return
	_result_emitted = true
	game_finished.emit(_pending_result.duplicate(true))

func _set_end_preview_visible(visible: bool) -> void:
	if end_preview_layer != null:
		end_preview_layer.visible = visible

func _set_footer_actions_enabled(enabled: bool) -> void:
	if reset_button != null:
		reset_button.disabled = not enabled
		reset_button.visible = enabled
	if home_button != null:
		home_button.disabled = not enabled
		home_button.visible = enabled

func _apply_end_highlight() -> void:
	var highlight := EndStatePresenter.build_highlight(state)
	board_view.set_end_highlight(
		str(highlight.get("mode", "")),
		highlight.get("piece_ids", []),
		highlight.get("cells", [])
	)

func _end_preview_title_text() -> String:
	if state.status == EVEnums.GameStatus.DRAW:
		return "Draw"
	if game_mode == EVEnums.GameMode.LOCAL_PVP:
		return "%s Wins" % _winner_side_name()
	if _player_won():
		return "Victory"
	return "Defeat"

func _build_result_payload() -> Dictionary:
	var captured_count := 0
	for piece in state.pieces.values():
		if piece.captured:
			captured_count += 1

	var winner := "Draw"
	var status := "Transmission ended"
	if state.status == EVEnums.GameStatus.ESCAPE_WIN:
		winner = "Escape wins"
		status = _escape_win_status_text()
	elif state.status == EVEnums.GameStatus.BLOCKADE_WIN:
		winner = "Blockade wins"
		status = _blockade_win_status_text()

	return {
		"winner": winner,
		"status": status,
		"moves": state.move_history.size(),
		"captures": captured_count,
		"role": _result_role_text(),
		"campaign": _campaign_mode,
		"level_id": str(_level_data.get("id", "")),
		"level_index": int(_level_data.get("index", 0)),
		"level_name": str(_level_data.get("name", "Local Match")),
		"player_won": _player_won(),
	}

func _player_won() -> bool:
	if game_mode == EVEnums.GameMode.LOCAL_PVP:
		return false
	return (
		(selected_role == EVEnums.Side.ESCAPE and state.status == EVEnums.GameStatus.ESCAPE_WIN)
		or (selected_role == EVEnums.Side.BLOCKADE and state.status == EVEnums.GameStatus.BLOCKADE_WIN)
	)

func _escape_win_status_text() -> String:
	if _is_core_escape_win():
		return "Core reached a jump gate"
	if state.active_side == EVEnums.Side.BLOCKADE:
		return "Blockade has no legal moves"
	return "Escape victory secured"

func _blockade_win_status_text() -> String:
	if state.active_side == EVEnums.Side.ESCAPE:
		return "Escape has no legal moves"
	return "Core containment complete"

func _is_core_escape_win() -> bool:
	if state == null or state.status != EVEnums.GameStatus.ESCAPE_WIN:
		return false
	var core = state.get_core()
	return core != null and state.is_corner(core.position)

func _side_name(side: int) -> String:
	if side == EVEnums.Side.ESCAPE:
		return "Escape"
	return "Blockade"

func _role_status_text() -> String:
	match game_mode:
		EVEnums.GameMode.LOCAL_PVP:
			return "Mode: Local PvP"
		EVEnums.GameMode.ONLINE_PVP:
			return "Online: %s - %s" % [_side_name(selected_role), _multiplayer_session.status_text()]
		_:
			return "Perspective: %s" % _side_name(selected_role)

func _result_role_text() -> String:
	match game_mode:
		EVEnums.GameMode.LOCAL_PVP:
			return "Local PvP"
		EVEnums.GameMode.ONLINE_PVP:
			return "Online %s" % _side_name(selected_role)
		_:
			return _side_name(selected_role)

func _winner_side_name() -> String:
	if state.status == EVEnums.GameStatus.ESCAPE_WIN:
		return "Escape"
	if state.status == EVEnums.GameStatus.BLOCKADE_WIN:
		return "Blockade"
	return "Draw"
