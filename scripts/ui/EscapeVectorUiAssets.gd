class_name EscapeVectorUiAssets
extends RefCounted

const MANIFEST_PATH := "res://assets/ui/escape_vector/manifest.json"
const ASSET_ROOT := "res://assets/ui/escape_vector/"
const CONTACT_SHEET_PREFIX := "contact_sheet_"

const ASSET_PATHS := {
	"panel_hologlass": "png/panel_hologlass_9slice_1024x512.png",
	"panel_hologlass_small": "png/panel_hologlass_small_9slice_640x320.png",
	"panel_modal": "png/panel_modal_frame_9slice_960x640.png",
	"panel_mission_card": "png/panel_mission_card_9slice_720x420.png",
	"panel_side_dock": "png/panel_side_dock_9slice_420x960.png",
	"panel_tooltip": "png/panel_tooltip_9slice_560x260.png",
	"panel_warning": "png/panel_warning_9slice_720x280.png",
	"hud_top_bar": "png/hud_top_bar_9slice_1600x220.png",
	"hud_bottom_bar": "png/hud_bottom_action_bar_9slice_1600x260.png",
	"button_primary_idle": "png/button_primary_idle_9slice_560x128.png",
	"button_primary_hover": "png/button_primary_hover_9slice_560x128.png",
	"button_primary_pressed": "png/button_primary_pressed_9slice_560x128.png",
	"button_primary_disabled": "png/button_primary_disabled_9slice_560x128.png",
	"button_secondary_idle": "png/button_secondary_idle_9slice_560x128.png",
	"button_secondary_hover": "png/button_secondary_hover_9slice_560x128.png",
	"button_secondary_pressed": "png/button_secondary_pressed_9slice_560x128.png",
	"button_secondary_disabled": "png/button_secondary_disabled_9slice_560x128.png",
	"button_danger_idle": "png/button_danger_idle_9slice_560x128.png",
	"button_danger_hover": "png/button_danger_hover_9slice_560x128.png",
	"button_danger_pressed": "png/button_danger_pressed_9slice_560x128.png",
	"button_icon_idle": "png/button_icon_idle_9slice_160x160.png",
	"button_icon_hover": "png/button_icon_hover_9slice_160x160.png",
	"button_icon_pressed": "png/button_icon_pressed_9slice_160x160.png",
	"button_icon_disabled": "png/button_icon_disabled_9slice_160x160.png",
	"progress_empty": "png/bar_progress_empty_9slice_720x64.png",
	"progress_fill_cyan": "png/bar_progress_fill_cyan_9slice_720x48.png",
	"progress_fill_amber": "png/bar_progress_fill_amber_9slice_720x48.png",
	"progress_fill_orange": "png/bar_progress_fill_orange_9slice_720x48.png",
	"badge_escape": "png/badge_escape_9slice_360x96.png",
	"badge_blockade": "png/badge_blockade_9slice_360x96.png",
	"badge_success": "png/badge_success_9slice_360x96.png",
	"badge_danger": "png/badge_danger_9slice_360x96.png",
	"cell_neutral": "png/cell_neutral_160.png",
	"cell_dark": "png/cell_dark_160.png",
	"cell_gate": "png/cell_gate_hyperjump_160.png",
	"cell_selected": "png/cell_selected_160.png",
	"cell_legal_move": "png/cell_legal_move_160.png",
	"cell_danger": "png/cell_danger_160.png",
	"cell_last_move": "png/cell_last_move_160.png",
	"board_frame_grid": "png/board_frame_grid_9x9_1440.png",
	"piece_core": "png/piece_core_ai_orb_256.png",
	"piece_core_selected": "png/piece_core_ai_orb_selected_256.png",
	"piece_escape": "png/piece_escape_escort_drone_256.png",
	"piece_escape_selected": "png/piece_escape_escort_drone_selected_256.png",
	"piece_blockade": "png/piece_blockade_hunter_drone_256.png",
	"piece_blockade_selected": "png/piece_blockade_hunter_drone_selected_256.png",
	"piece_shadow": "png/piece_shadow_soft_256.png",
	"icon_play": "png/icon_play_256.png",
	"icon_tutorial": "png/icon_tutorial_256.png",
	"icon_settings": "png/icon_settings_256.png",
	"icon_back": "png/icon_back_256.png",
	"icon_close": "png/icon_close_256.png",
	"icon_audio_on": "png/icon_audio_on_256.png",
	"icon_role_escape": "png/icon_role_escape_256.png",
	"icon_role_blockade": "png/icon_role_blockade_256.png",
	"icon_campaign": "png/icon_campaign_256.png",
	"icon_retry": "png/icon_retry_256.png",
	"icon_home": "png/icon_home_256.png",
	"icon_pause": "png/icon_pause_256.png",
	"icon_confirm": "png/icon_confirm_256.png",
	"icon_cancel": "png/icon_cancel_256.png",
	"icon_ai_core": "png/icon_ai_core_256.png",
	"vfx_selection_ring_cyan": "png/vfx_selection_ring_cyan_320.png",
	"vfx_selection_ring_orange": "png/vfx_selection_ring_orange_320.png",
	"vfx_target_reticle_green": "png/vfx_target_reticle_green_320.png",
	"vfx_capture_burst_emp": "png/vfx_capture_burst_emp_512.png",
	"vfx_emp_clamp_horizontal": "png/vfx_emp_clamp_horizontal_640x160.png",
	"vfx_emp_clamp_vertical": "png/vfx_emp_clamp_vertical_160x640.png",
	"vfx_move_path_line": "png/vfx_move_path_line_640x96.png",
	"vfx_hypergate_swirl": "png/vfx_hypergate_swirl_320.png",
	"tutorial_arrow_right": "png/tutorial_arrow_right_320x220.png",
	"tutorial_tap_hand": "png/tutorial_tap_hand_256.png",
	"campaign_node_available": "png/campaign_node_available_220.png",
	"campaign_node_completed": "png/campaign_node_completed_220.png",
	"campaign_node_locked": "png/campaign_node_locked_220.png",
	"campaign_route_line": "png/campaign_route_line_640x96.png",
	"role_card_escape": "png/role_card_escape_9slice_640x860.png",
	"role_card_blockade": "png/role_card_blockade_9slice_640x860.png",
	"divider_hologram_line": "png/divider_hologram_line_1024x48.png",
}

static var _manifest_cache: Dictionary = {}
static var _texture_cache: Dictionary = {}

static func manifest() -> Dictionary:
	if not _manifest_cache.is_empty():
		return _manifest_cache

	if not FileAccess.file_exists(MANIFEST_PATH):
		push_error("Escape Vector UI manifest missing: %s" % MANIFEST_PATH)
		return {}

	var json_text := FileAccess.get_file_as_string(MANIFEST_PATH)
	var parsed = JSON.parse_string(json_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Escape Vector UI manifest is not a dictionary.")
		return {}

	_manifest_cache = parsed
	return _manifest_cache

static func has_asset(asset_id: String) -> bool:
	if asset_id.begins_with(CONTACT_SHEET_PREFIX):
		return false
	return ASSET_PATHS.has(asset_id)

static func texture(asset_id: String) -> Texture2D:
	if _texture_cache.has(asset_id):
		return _texture_cache[asset_id]
	if not has_asset(asset_id):
		push_error("Unknown Escape Vector UI asset: %s" % asset_id)
		return null
	var resource_path := _resource_path(asset_id)
	var imported_texture := load(resource_path) as Texture2D
	if imported_texture != null:
		_texture_cache[asset_id] = imported_texture
		return imported_texture
	if OS.has_feature("template"):
		push_error("Could not load exported Escape Vector UI texture: %s" % resource_path)
		return null
	var image := Image.new()
	var error := image.load(resource_path)
	if error != OK:
		push_error("Could not load Escape Vector UI image %s: error %d" % [asset_id, error])
		return null
	var loaded_texture := ImageTexture.create_from_image(image)
	_texture_cache[asset_id] = loaded_texture
	return loaded_texture

static func stylebox(asset_id: String) -> StyleBoxTexture:
	var asset_texture := texture(asset_id)
	var style := StyleBoxTexture.new()
	if asset_texture == null:
		return style

	var margins := _nine_slice_margins(asset_id)
	style.texture = asset_texture
	style.texture_margin_left = margins.x
	style.texture_margin_top = margins.y
	style.texture_margin_right = margins.z
	style.texture_margin_bottom = margins.w
	style.content_margin_left = max(12.0, margins.x * 0.45)
	style.content_margin_top = max(8.0, margins.y * 0.45)
	style.content_margin_right = max(12.0, margins.z * 0.45)
	style.content_margin_bottom = max(8.0, margins.w * 0.45)
	return style

static func asset_path(asset_id: String) -> String:
	if not ASSET_PATHS.has(asset_id):
		return ""
	return _resource_path(asset_id)

static func _resource_path(asset_id: String) -> String:
	return ASSET_ROOT + str(ASSET_PATHS.get(asset_id, ""))

static func _nine_slice_margins(asset_id: String) -> Vector4:
	var relative_path := str(ASSET_PATHS.get(asset_id, ""))
	var data := manifest()
	var entries: Array = data.get("assets", [])
	for entry in entries:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		if str(entry.get("file", "")) != relative_path:
			continue
		var margins: Dictionary = entry.get("nine_slice_margins_px", {})
		if margins.is_empty():
			return Vector4.ZERO
		return Vector4(
			float(margins.get("left", 0)),
			float(margins.get("top", 0)),
			float(margins.get("right", 0)),
			float(margins.get("bottom", 0))
		)
	return Vector4.ZERO
