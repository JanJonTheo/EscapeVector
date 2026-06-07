class_name OnlineRelayClient
extends Node

signal connected
signal disconnected
signal message_received(message: Dictionary)
signal connection_failed
signal room_created(match_code: String, assigned_role: int)
signal match_ready(options: Dictionary)
signal remote_move(packet: Dictionary)
signal remote_ack(ack: Dictionary)
signal peer_left
signal relay_error(code: String, message: String)

const EVEnums = preload("res://scripts/domain/EVEnums.gd")

var relay_url := ""
var status: int = EVEnums.NetworkStatus.OFFLINE
var sent_messages: Array[Dictionary] = []
var _socket := WebSocketPeer.new()

func connect_to_relay(url: String) -> void:
	relay_url = url
	status = EVEnums.NetworkStatus.WAITING
	var error := _socket.connect_to_url(relay_url)
	if error != OK:
		status = EVEnums.NetworkStatus.OFFLINE
		connection_failed.emit()

func disconnect_from_relay() -> void:
	_socket.close()
	status = EVEnums.NetworkStatus.OFFLINE
	disconnected.emit()

func create_room(role) -> void:
	send_message({
		"type": "create_room",
		"role": _role_to_string(role),
	})

func join_room(match_code: String) -> void:
	send_message({
		"type": "join_room",
		"match_code": match_code.strip_edges().to_upper(),
	})

func send_move(packet: Dictionary) -> void:
	send_message({
		"type": "move",
		"packet": packet.duplicate(true),
	})

func send_ack(resulting_state_hash: String) -> void:
	send_message({
		"type": "ack",
		"resulting_state_hash": resulting_state_hash,
	})

func send_desync(reason: String) -> void:
	send_message({
		"type": "desync",
		"reason": reason,
	})

func send_message(message: Dictionary) -> void:
	sent_messages.append(message.duplicate(true))
	if _socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	_socket.send_text(JSON.stringify(message))

func _process(_delta: float) -> void:
	if status == EVEnums.NetworkStatus.OFFLINE:
		return
	_socket.poll()
	match _socket.get_ready_state():
		WebSocketPeer.STATE_OPEN:
			if status != EVEnums.NetworkStatus.CONNECTED:
				status = EVEnums.NetworkStatus.CONNECTED
				connected.emit()
			_read_packets()
		WebSocketPeer.STATE_CLOSING:
			status = EVEnums.NetworkStatus.RECONNECTING
		WebSocketPeer.STATE_CLOSED:
			var was_waiting := status == EVEnums.NetworkStatus.WAITING
			status = EVEnums.NetworkStatus.OFFLINE
			if was_waiting:
				connection_failed.emit()
			else:
				disconnected.emit()

func _read_packets() -> void:
	while _socket.get_available_packet_count() > 0:
		var text := _socket.get_packet().get_string_from_utf8()
		var parsed = JSON.parse_string(text)
		if typeof(parsed) == TYPE_DICTIONARY:
			_handle_message(parsed)

func _handle_message(message: Dictionary) -> void:
	message_received.emit(message)
	var message_type := str(message.get("type", ""))
	match message_type:
		"room_created":
			room_created.emit(
				str(message.get("match_code", "")),
				_side_from_string(str(message.get("assigned_role", "escape")))
			)
		"match_ready":
			var options := message.duplicate(true)
			options["role"] = _side_from_string(str(message.get("assigned_role", "escape")))
			options["match_code"] = str(message.get("match_code", ""))
			options["is_host"] = bool(message.get("is_host", false))
			match_ready.emit(options)
		"move":
			var packet = message.get("packet", {})
			if typeof(packet) == TYPE_DICTIONARY:
				remote_move.emit(packet)
			else:
				relay_error.emit("invalid_message", "Move message has no packet")
		"ack":
			remote_ack.emit(message.duplicate(true))
		"peer_left":
			status = EVEnums.NetworkStatus.RECONNECTING
			peer_left.emit()
		"error":
			relay_error.emit(
				str(message.get("code", "relay_error")),
				str(message.get("message", "Relay error"))
			)
		"desync":
			status = EVEnums.NetworkStatus.DESYNC
			relay_error.emit("desync", str(message.get("reason", "Remote desync")))
		_:
			relay_error.emit("invalid_message", "Unknown relay message")

func _role_to_string(role) -> String:
	if typeof(role) == TYPE_INT:
		if int(role) == EVEnums.Side.BLOCKADE:
			return "blockade"
		return "escape"
	var text := str(role).strip_edges().to_lower()
	if text == "blockade" or text == "random":
		return text
	return "escape"

func _side_from_string(value: String) -> int:
	if value.to_lower() == "blockade":
		return EVEnums.Side.BLOCKADE
	return EVEnums.Side.ESCAPE
