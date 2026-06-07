class_name OnlineMatchScreen
extends Control

const AudioManager = preload("res://scripts/game/AudioManager.gd")
const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const OnlineRelayClient = preload("res://scripts/game/OnlineRelayClient.gd")
const DEFAULT_RELAY_URL := "wss://167.235.65.113:8787/ws"

signal online_match_ready(options: Dictionary)
signal back_requested

@onready var code_label: Label = $RootMargin/Layout/OnlinePanel/PanelMargin/PanelLayout/CodeLabel
@onready var status_label: Label = $RootMargin/Layout/OnlinePanel/PanelMargin/PanelLayout/StatusLabel
@onready var code_edit: LineEdit = $RootMargin/Layout/OnlinePanel/PanelMargin/PanelLayout/JoinRow/CodeEdit
@onready var host_escape_button: Button = $RootMargin/Layout/OnlinePanel/PanelMargin/PanelLayout/HostRow/HostEscapeButton
@onready var host_blockade_button: Button = $RootMargin/Layout/OnlinePanel/PanelMargin/PanelLayout/HostRow/HostBlockadeButton
@onready var host_random_button: Button = $RootMargin/Layout/OnlinePanel/PanelMargin/PanelLayout/HostRow/HostRandomButton
@onready var join_button: Button = $RootMargin/Layout/OnlinePanel/PanelMargin/PanelLayout/JoinRow/JoinButton
@onready var back_button: Button = $RootMargin/Layout/FooterRow/BackButton

var _relay_client: OnlineRelayClient
var _pending_action := ""
var _pending_role := EVEnums.Side.ESCAPE
var _pending_code := ""

func _ready() -> void:
	if _relay_client == null:
		set_relay_client(OnlineRelayClient.new())
		add_child(_relay_client)
	host_escape_button.pressed.connect(func() -> void: _create_match(EVEnums.Side.ESCAPE))
	host_blockade_button.pressed.connect(func() -> void: _create_match(EVEnums.Side.BLOCKADE))
	host_random_button.pressed.connect(_create_random_match)
	join_button.pressed.connect(_join_match)
	back_button.pressed.connect(func() -> void:
		AudioManager.play_back()
		back_requested.emit()
	)
	_refresh_code("")
	host_escape_button.grab_focus()

func set_relay_client(relay_client: OnlineRelayClient) -> void:
	_relay_client = relay_client
	_connect_relay_signals()

func _connect_relay_signals() -> void:
	if _relay_client == null:
		return
	var connected_callable := Callable(self, "_on_relay_connected")
	if not _relay_client.connected.is_connected(connected_callable):
		_relay_client.connected.connect(connected_callable)
	var room_created_callable := Callable(self, "_on_room_created")
	if not _relay_client.room_created.is_connected(room_created_callable):
		_relay_client.room_created.connect(room_created_callable)
	var match_ready_callable := Callable(self, "_on_match_ready")
	if not _relay_client.match_ready.is_connected(match_ready_callable):
		_relay_client.match_ready.connect(match_ready_callable)
	var error_callable := Callable(self, "_on_relay_error")
	if not _relay_client.relay_error.is_connected(error_callable):
		_relay_client.relay_error.connect(error_callable)
	var failed_callable := Callable(self, "_on_connection_failed")
	if not _relay_client.connection_failed.is_connected(failed_callable):
		_relay_client.connection_failed.connect(failed_callable)

func _create_random_match() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	if rng.randi_range(0, 1) == 0:
		_create_match(EVEnums.Side.ESCAPE)
	else:
		_create_match(EVEnums.Side.BLOCKADE)

func _create_match(role: int) -> void:
	_pending_action = "create"
	_pending_role = role
	_pending_code = ""
	_set_match_buttons_enabled(false)
	status_label.text = "Status: Connecting to relay"
	_relay_client.connect_to_relay(_relay_url())

func _join_match() -> void:
	var code := code_edit.text.strip_edges().to_upper()
	if code.is_empty():
		status_label.text = "Status: Enter a match code"
		AudioManager.play_invalid()
		return
	_pending_action = "join"
	_pending_code = code
	_set_match_buttons_enabled(false)
	_refresh_code(code)
	status_label.text = "Status: Connecting to relay"
	_relay_client.connect_to_relay(_relay_url())

func _on_relay_connected() -> void:
	if _pending_action == "create":
		status_label.text = "Status: Creating match"
		_relay_client.create_room(_pending_role)
	elif _pending_action == "join":
		status_label.text = "Status: Joining match"
		_relay_client.join_room(_pending_code)

func _on_room_created(match_code: String, assigned_role: int) -> void:
	_pending_role = assigned_role
	_refresh_code(match_code)
	status_label.text = "Status: Waiting for linked player"

func _on_match_ready(options: Dictionary) -> void:
	status_label.text = "Status: Connected"
	online_match_ready.emit({
		"role": int(options.get("role", EVEnums.Side.ESCAPE)),
		"match_code": str(options.get("match_code", "")),
		"is_host": bool(options.get("is_host", false)),
		"relay_url": _relay_url(),
		"match_ready": true,
	})

func _on_relay_error(code: String, message: String) -> void:
	status_label.text = "Status: %s" % message
	_set_match_buttons_enabled(true)
	if code == "room_not_found" or code == "room_full":
		AudioManager.play_invalid()

func _on_connection_failed() -> void:
	status_label.text = "Status: Relay connection failed"
	_set_match_buttons_enabled(true)

func _refresh_code(code: String) -> void:
	if code.is_empty():
		code_label.text = "Match Code: --"
		status_label.text = "Status: Private online match"
	else:
		code_label.text = "Match Code: %s" % code
		status_label.text = "Status: Waiting for linked player"

func _set_match_buttons_enabled(enabled: bool) -> void:
	host_escape_button.disabled = not enabled
	host_blockade_button.disabled = not enabled
	host_random_button.disabled = not enabled
	join_button.disabled = not enabled
	code_edit.editable = enabled

func _relay_url() -> String:
	return str(ProjectSettings.get_setting(
		"escape_vector/online/relay_url",
		DEFAULT_RELAY_URL
	))
