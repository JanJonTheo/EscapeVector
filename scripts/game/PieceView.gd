class_name PieceView
extends Control

const EVEnums = preload("res://scripts/domain/EVEnums.gd")
const AudioManager = preload("res://scripts/game/AudioManager.gd")
const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

var piece_id := ""
var side := EVEnums.Side.ESCAPE
var piece_type := EVEnums.PieceType.ESCORT
var selected := false
var end_highlighted := false
var end_highlight_mode := ""

var _shadow_rect: TextureRect
var _piece_rect: TextureRect
var _selection_rect: TextureRect
var _selection_tween

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_texture_nodes()
	_update_textures()
	_update_layout()

func configure(piece_data: Dictionary, is_selected: bool, is_end_highlighted: bool = false, highlight_mode: String = "") -> void:
	var was_active := _has_active_ring()
	piece_id = str(piece_data.get("id", ""))
	side = int(piece_data.get("side", EVEnums.Side.ESCAPE))
	piece_type = int(piece_data.get("piece_type", EVEnums.PieceType.ESCORT))
	selected = is_selected
	end_highlighted = is_end_highlighted
	end_highlight_mode = highlight_mode
	_ensure_texture_nodes()
	_update_textures()
	_update_layout()
	_update_selection_animation(was_active)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_layout()

func _ensure_texture_nodes() -> void:
	if _piece_rect != null:
		return
	_shadow_rect = _make_texture_rect("Shadow")
	_piece_rect = _make_texture_rect("Piece")
	_selection_rect = _make_texture_rect("SelectionRing")
	add_child(_shadow_rect)
	add_child(_piece_rect)
	add_child(_selection_rect)

func _make_texture_rect(node_name: String) -> TextureRect:
	var rect := TextureRect.new()
	rect.name = node_name
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.expand_mode = 1
	rect.stretch_mode = 5
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	return rect

func _update_textures() -> void:
	if _piece_rect == null:
		return
	_shadow_rect.texture = UiAssets.texture("piece_shadow")
	_piece_rect.texture = UiAssets.texture(_piece_asset_id())
	_selection_rect.texture = UiAssets.texture(_selection_asset_id())
	_selection_rect.visible = _has_active_ring()

func _piece_asset_id() -> String:
	if piece_type == EVEnums.PieceType.CORE:
		if selected:
			return "piece_core_selected"
		return "piece_core"
	if side == EVEnums.Side.BLOCKADE:
		if selected:
			return "piece_blockade_selected"
		return "piece_blockade"
	if selected:
		return "piece_escape_selected"
	return "piece_escape"

func _selection_asset_id() -> String:
	if end_highlighted and end_highlight_mode == "blockade_win":
		return "vfx_selection_ring_orange"
	if side == EVEnums.Side.BLOCKADE:
		return "vfx_selection_ring_orange"
	return "vfx_selection_ring_cyan"

func _update_layout() -> void:
	if _piece_rect == null:
		return
	var min_side: float = max(1.0, min(size.x, size.y))
	var ring_pad := -min_side * 0.12
	var shadow_pad := min_side * 0.06
	pivot_offset = size * 0.5
	_selection_rect.pivot_offset = size * 0.5
	_set_offsets(_selection_rect, ring_pad, ring_pad, -ring_pad, -ring_pad)
	_set_offsets(_piece_rect, 0.0, 0.0, 0.0, 0.0)
	_set_offsets(_shadow_rect, -shadow_pad, shadow_pad, shadow_pad, -shadow_pad)

func _set_offsets(rect: Control, left: float, top: float, right: float, bottom: float) -> void:
	rect.offset_left = left
	rect.offset_top = top
	rect.offset_right = right
	rect.offset_bottom = bottom

func _has_active_ring() -> bool:
	return selected or end_highlighted

func _update_selection_animation(was_active: bool) -> void:
	if _selection_rect == null:
		return
	if _selection_tween != null:
		_selection_tween.kill()
		_selection_tween = null
	var is_active := _has_active_ring()
	_selection_rect.visible = is_active
	_selection_rect.scale = Vector2.ONE
	_selection_rect.modulate = Color.WHITE
	if not is_active or not AudioManager.effects_enabled:
		return

	if not was_active:
		scale = Vector2(0.94, 0.94)
		var pop := create_tween()
		pop.tween_property(self, "scale", Vector2.ONE, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_selection_tween = create_tween()
	_selection_tween.set_loops()
	_selection_tween.tween_property(_selection_rect, "scale", Vector2(1.08, 1.08), 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_selection_tween.parallel().tween_property(_selection_rect, "modulate:a", 0.62, 0.55)
	_selection_tween.tween_property(_selection_rect, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_selection_tween.parallel().tween_property(_selection_rect, "modulate:a", 1.0, 0.55)
