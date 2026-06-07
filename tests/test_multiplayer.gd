extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const LevelFactory = preload("res://scripts/domain/LevelFactory.gd")
const Move = preload("res://scripts/domain/Move.gd")
const MoveCodec = preload("res://scripts/domain/MoveCodec.gd")
const MultiplayerSession = preload("res://scripts/game/MultiplayerSession.gd")
const OnlineRelayClient = preload("res://scripts/game/OnlineRelayClient.gd")
const StateHasher = preload("res://scripts/domain/StateHasher.gd")

func run(t) -> void:
	_test_move_packet_and_state_hash_are_deterministic(t)
	_test_illegal_remote_move_is_rejected(t)
	_test_online_desync_sets_session_status(t)
	_test_local_pvp_does_not_schedule_ai(t)
	_test_online_relay_client_parses_messages(t)
	_test_online_match_screen_waits_for_match_ready(t)
	_test_game_controller_sends_online_move(t)
	_test_game_controller_applies_remote_move_and_sends_ack(t)

func _test_move_packet_and_state_hash_are_deterministic(t) -> void:
	var state = LevelFactory.create_default_state()
	var move := Move.new("escort_00", Vector2i(4, 3), Vector2i(4, 2))

	var first_packet := MoveCodec.move_to_packet(state, move)
	var second_packet := MoveCodec.move_to_packet(state.copy(), move)
	t.assert_eq(first_packet, second_packet, "move packets are deterministic across equivalent states")

	var result := MoveCodec.apply_move_packet(state, first_packet)
	t.assert_true(bool(result.get("accepted", false)), "valid remote move packet is accepted")
	var next_state = result.get("state")
	t.assert_eq(str(result.get("resulting_state_hash", "")), StateHasher.hash_state(next_state), "accepted packet reports resulting state hash")

func _test_illegal_remote_move_is_rejected(t) -> void:
	var state = LevelFactory.create_default_state()
	var packet := MoveCodec.move_to_packet(state, Move.new("drone_00", Vector2i(3, 0), Vector2i(3, 1)))

	var result := MoveCodec.apply_move_packet(state, packet)
	t.assert_false(bool(result.get("accepted", false)), "inactive-side remote move is rejected")
	t.assert_eq(str(result.get("reason", "")), "illegal_move", "rejection reason identifies illegal move")

func _test_online_desync_sets_session_status(t) -> void:
	var state = LevelFactory.create_default_state()
	var packet := MoveCodec.move_to_packet(state, Move.new("escort_00", Vector2i(4, 3), Vector2i(4, 2)))
	packet["previous_state_hash"] = "wrong-hash"

	var session := MultiplayerSession.new()
	session.configure_online(EVEnums.Side.ESCAPE, "ABC123")
	var result := session.apply_remote_move_packet(state, packet)
	t.assert_false(bool(result.get("accepted", false)), "bad previous hash packet is rejected")
	t.assert_eq(session.network_status, EVEnums.NetworkStatus.DESYNC, "bad previous hash marks online session as desynced")

func _test_local_pvp_does_not_schedule_ai(t) -> void:
	var scene = load("res://scenes/screens/GameScreen.tscn")
	t.assert_true(scene != null, "GameScreen loads for Local PvP controller test")
	if scene == null:
		return
	var controller = scene.instantiate()
	controller.configure({
		"mode": EVEnums.GameMode.LOCAL_PVP,
		"role": EVEnums.Side.ESCAPE,
		"campaign": false,
	})
	controller.state = LevelFactory.create_default_state()
	controller.state.active_side = EVEnums.Side.BLOCKADE
	t.assert_false(controller._is_ai_turn(), "Local PvP never treats the opposing side as AI")
	controller.free()

func _test_online_relay_client_parses_messages(t) -> void:
	var client := OnlineRelayClient.new()
	var created: Array = []
	var ready: Array = []
	var moves: Array = []
	var acks: Array = []
	var errors: Array = []
	client.room_created.connect(func(match_code: String, assigned_role: int) -> void:
		created.append({"match_code": match_code, "role": assigned_role})
	)
	client.match_ready.connect(func(options: Dictionary) -> void:
		ready.append(options)
	)
	client.remote_move.connect(func(packet: Dictionary) -> void:
		moves.append(packet)
	)
	client.remote_ack.connect(func(ack: Dictionary) -> void:
		acks.append(ack)
	)
	client.relay_error.connect(func(code: String, message: String) -> void:
		errors.append({"code": code, "message": message})
	)

	client._handle_message({"type": "room_created", "match_code": "ABC123", "assigned_role": "blockade"})
	client._handle_message({"type": "match_ready", "match_code": "ABC123", "assigned_role": "escape", "is_host": true})
	client._handle_message({"type": "move", "packet": {"turn_index": 3}})
	client._handle_message({"type": "ack", "resulting_state_hash": "hash"})
	client._handle_message({"type": "error", "code": "room_full", "message": "Match already has two players"})

	t.assert_eq(created[0]["match_code"], "ABC123", "relay client parses room_created code")
	t.assert_eq(created[0]["role"], EVEnums.Side.BLOCKADE, "relay client parses room_created role")
	t.assert_eq(ready[0]["role"], EVEnums.Side.ESCAPE, "relay client parses match_ready role")
	t.assert_eq(moves[0]["turn_index"], 3, "relay client emits move packet")
	t.assert_eq(acks[0]["resulting_state_hash"], "hash", "relay client emits ack")
	t.assert_eq(errors[0]["code"], "room_full", "relay client emits relay errors")

func _test_online_match_screen_waits_for_match_ready(t) -> void:
	var scene = load("res://scenes/screens/OnlineMatchScreen.tscn")
	t.assert_true(scene != null, "OnlineMatchScreen loads for relay lifecycle test")
	if scene == null:
		return
	var relay := OnlineRelayClient.new()
	var screen = scene.instantiate()
	screen.set_relay_client(relay)
	Engine.get_main_loop().root.add_child(screen)
	var ready: Array = []
	screen.online_match_ready.connect(func(options: Dictionary) -> void:
		ready.append(options)
	)

	screen._on_room_created("ABC123", EVEnums.Side.ESCAPE)
	t.assert_true(ready.is_empty(), "OnlineMatchScreen does not start before match_ready")
	screen._on_match_ready({
		"role": EVEnums.Side.ESCAPE,
		"match_code": "ABC123",
		"is_host": true,
	})
	t.assert_eq(ready.size(), 1, "OnlineMatchScreen starts after match_ready")
	t.assert_eq(ready[0]["match_code"], "ABC123", "OnlineMatchScreen forwards match code")
	screen.queue_free()

func _test_game_controller_sends_online_move(t) -> void:
	var scene = load("res://scenes/screens/GameScreen.tscn")
	t.assert_true(scene != null, "GameScreen loads for online send test")
	if scene == null:
		return
	var relay := OnlineRelayClient.new()
	var controller = scene.instantiate()
	controller.set_online_relay_client(relay)
	Engine.get_main_loop().root.add_child(controller)
	controller.configure({
		"mode": EVEnums.GameMode.ONLINE_PVP,
		"role": EVEnums.Side.ESCAPE,
		"match_code": "ABC123",
		"match_ready": true,
		"campaign": false,
	})
	controller.capture_preview_duration = 0.0
	var piece = controller.state.get_piece("escort_00")
	var move := Move.new("escort_00", piece.position, Vector2i(4, 2))
	var packet = controller._build_outgoing_move_packet(move)
	controller._finish_outgoing_move_packet(packet)

	t.assert_false(relay.sent_messages.is_empty(), "GameController sends an online move message")
	var sent_move: Dictionary = relay.sent_messages[relay.sent_messages.size() - 1]
	t.assert_eq(sent_move["type"], "move", "online move message has move type")
	t.assert_eq(sent_move["packet"]["piece_id"], "escort_00", "online move message includes piece id")
	controller.queue_free()

func _test_game_controller_applies_remote_move_and_sends_ack(t) -> void:
	var scene = load("res://scenes/screens/GameScreen.tscn")
	t.assert_true(scene != null, "GameScreen loads for remote move test")
	if scene == null:
		return
	var relay := OnlineRelayClient.new()
	var controller = scene.instantiate()
	controller.set_online_relay_client(relay)
	Engine.get_main_loop().root.add_child(controller)
	controller.configure({
		"mode": EVEnums.GameMode.ONLINE_PVP,
		"role": EVEnums.Side.BLOCKADE,
		"match_code": "ABC123",
		"match_ready": true,
		"campaign": false,
	})
	controller.capture_preview_duration = 0.0
	var packet := MoveCodec.move_to_packet(
		controller.state,
		Move.new("escort_00", Vector2i(4, 3), Vector2i(4, 2))
	)

	t.assert_true(controller.apply_remote_move_packet(packet), "GameController applies valid remote move")
	t.assert_eq(controller.state.get_piece("escort_00").position, Vector2i(4, 2), "remote move updates state")
	var sent_ack: Dictionary = relay.sent_messages[relay.sent_messages.size() - 1]
	t.assert_eq(sent_ack["type"], "ack", "remote move sends ack")
	relay._handle_message({"type": "ack", "resulting_state_hash": "wrong"})
	t.assert_eq(controller._multiplayer_session.network_status, EVEnums.NetworkStatus.DESYNC, "bad ack sets Desync")
	controller.queue_free()
