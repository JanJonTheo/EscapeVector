class_name MultiplayerSession
extends RefCounted

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const MoveCodec = preload("res://scripts/domain/MoveCodec.gd")
const StateHasher = preload("res://scripts/domain/StateHasher.gd")

var game_mode: int = EVEnums.GameMode.VS_AI
var local_side: int = EVEnums.Side.ESCAPE
var remote_side: int = EVEnums.Side.BLOCKADE
var match_code := ""
var network_status: int = EVEnums.NetworkStatus.OFFLINE

func configure_local_pvp() -> void:
	game_mode = EVEnums.GameMode.LOCAL_PVP
	match_code = ""
	network_status = EVEnums.NetworkStatus.OFFLINE

func configure_online(p_local_side: int, p_match_code: String = "") -> void:
	game_mode = EVEnums.GameMode.ONLINE_PVP
	local_side = p_local_side
	remote_side = EVEnums.other_side(local_side)
	match_code = p_match_code
	if match_code.is_empty():
		match_code = generate_match_code()
	network_status = EVEnums.NetworkStatus.WAITING

func generate_match_code() -> String:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var alphabet := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var code := ""
	for _index in range(6):
		code += alphabet[rng.randi_range(0, alphabet.length() - 1)]
	return code

func is_local_human_side(side: int) -> bool:
	if game_mode == EVEnums.GameMode.LOCAL_PVP:
		return true
	if game_mode == EVEnums.GameMode.ONLINE_PVP:
		return side == local_side and network_status != EVEnums.NetworkStatus.DESYNC
	return side == local_side

func build_local_move_packet(state, move) -> Dictionary:
	return MoveCodec.move_to_packet(state, move)

func apply_remote_move_packet(state, packet: Dictionary) -> Dictionary:
	var result := MoveCodec.apply_move_packet(state, packet)
	if bool(result.get("accepted", false)):
		network_status = EVEnums.NetworkStatus.CONNECTED
	else:
		network_status = EVEnums.NetworkStatus.DESYNC
	return result

func confirm_ack(state, ack: Dictionary) -> bool:
	var matches := MoveCodec.ack_matches(state, ack)
	if matches:
		network_status = EVEnums.NetworkStatus.CONNECTED
	else:
		network_status = EVEnums.NetworkStatus.DESYNC
	return matches

func status_text() -> String:
	match network_status:
		EVEnums.NetworkStatus.WAITING:
			return "Waiting"
		EVEnums.NetworkStatus.CONNECTED:
			return "Connected"
		EVEnums.NetworkStatus.RECONNECTING:
			return "Reconnecting"
		EVEnums.NetworkStatus.DESYNC:
			return "Desync"
		_:
			return "Offline"

func current_state_hash(state) -> String:
	return StateHasher.hash_state(state)
