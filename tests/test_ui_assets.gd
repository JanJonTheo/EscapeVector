extends RefCounted

const EvButtonScript = preload("res://scripts/ui/components/EvButton.gd")
const EvIconButtonScript = preload("res://scripts/ui/components/EvIconButton.gd")
const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

func run(t) -> void:
	_test_manifest_loads(t)
	_test_core_asset_ids_exist(t)
	_test_stylebox_uses_manifest_margins(t)
	_test_ev_button_uses_geometric_styleboxes(t)
	_test_ev_icon_button_uses_geometric_styleboxes(t)
	_test_contact_sheets_are_reference_only(t)
	_test_component_scenes_load(t)

func _test_manifest_loads(t) -> void:
	var manifest := UiAssets.manifest()
	t.assert_false(manifest.is_empty(), "UI asset manifest loads")
	t.assert_true(manifest.has("assets"), "UI asset manifest exposes assets array")

func _test_core_asset_ids_exist(t) -> void:
	var required_ids: Array[String] = [
		"panel_hologlass",
		"button_primary_idle",
		"button_secondary_idle",
		"button_icon_idle",
		"badge_escape",
		"cell_gate",
		"cell_legal_move",
		"piece_core",
		"piece_blockade",
		"vfx_target_reticle_green",
		"campaign_node_available",
	]
	for asset_id: String in required_ids:
		t.assert_true(UiAssets.has_asset(asset_id), "UI asset id exists: %s" % asset_id)
		t.assert_true(load(UiAssets.asset_path(asset_id)) is Texture2D, "UI texture loads through ResourceLoader: %s" % asset_id)
		t.assert_true(UiAssets.texture(asset_id) != null, "UI texture loads: %s" % asset_id)

func _test_stylebox_uses_manifest_margins(t) -> void:
	var style := UiAssets.stylebox("button_primary_idle")
	t.assert_true(style != null, "StyleBoxTexture can be created from UI asset")
	t.assert_true(style.texture != null, "StyleBoxTexture has a texture")
	t.assert_eq(style.texture_margin_left, 64.0, "StyleBoxTexture reads left margin from manifest")
	t.assert_eq(style.texture_margin_top, 32.0, "StyleBoxTexture reads top margin from manifest")

func _test_ev_button_uses_geometric_styleboxes(t) -> void:
	var pill_button = EvButtonScript.new()
	pill_button.custom_minimum_size = Vector2(180, 56)
	pill_button._apply_assets()
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		t.assert_true(pill_button.get_theme_stylebox(state) is StyleBoxFlat, "EvButton %s style is StyleBoxFlat" % state)
	var pill_style := pill_button.get_theme_stylebox("normal") as StyleBoxFlat
	_assert_equal_radii(t, pill_style, 28, "Pill button")
	_assert_equal_borders(t, pill_style, 2, "Pill button")
	pill_button.free()

	var rounded_button = EvButtonScript.new()
	rounded_button.custom_minimum_size = Vector2(180, 56)
	rounded_button.shape = EvButtonScript.Shape.ROUNDED_RECT
	rounded_button._apply_assets()
	var rounded_style := rounded_button.get_theme_stylebox("normal") as StyleBoxFlat
	_assert_equal_radii(t, rounded_style, 18, "Rounded-rect button")
	_assert_equal_borders(t, rounded_style, 2, "Rounded-rect button")
	rounded_button.free()

func _test_ev_icon_button_uses_geometric_styleboxes(t) -> void:
	var icon_button = EvIconButtonScript.new()
	icon_button.custom_minimum_size = Vector2(64, 64)
	icon_button._apply_assets()
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		t.assert_true(icon_button.get_theme_stylebox(state) is StyleBoxFlat, "EvIconButton %s style is StyleBoxFlat" % state)
	var style := icon_button.get_theme_stylebox("normal") as StyleBoxFlat
	_assert_equal_radii(t, style, 32, "Icon button")
	_assert_equal_borders(t, style, 2, "Icon button")
	icon_button.free()

func _assert_equal_radii(t, style: StyleBoxFlat, expected: int, label: String) -> void:
	t.assert_eq(style.corner_radius_top_left, expected, "%s top-left radius" % label)
	t.assert_eq(style.corner_radius_top_right, expected, "%s top-right radius" % label)
	t.assert_eq(style.corner_radius_bottom_left, expected, "%s bottom-left radius" % label)
	t.assert_eq(style.corner_radius_bottom_right, expected, "%s bottom-right radius" % label)

func _assert_equal_borders(t, style: StyleBoxFlat, expected: int, label: String) -> void:
	t.assert_eq(style.border_width_left, expected, "%s left border width" % label)
	t.assert_eq(style.border_width_top, expected, "%s top border width" % label)
	t.assert_eq(style.border_width_right, expected, "%s right border width" % label)
	t.assert_eq(style.border_width_bottom, expected, "%s bottom border width" % label)

func _test_contact_sheets_are_reference_only(t) -> void:
	t.assert_false(UiAssets.has_asset("contact_sheet_all"), "Contact sheets are not runtime assets")

func _test_component_scenes_load(t) -> void:
	var scene_paths: Array[String] = [
		"res://scenes/ui/EvPanel.tscn",
		"res://scenes/ui/EvButton.tscn",
		"res://scenes/ui/EvIconButton.tscn",
		"res://scenes/ui/EvBadge.tscn",
		"res://scenes/ui/EvProgressBar.tscn",
		"res://scenes/ui/EvRoleCard.tscn",
	]
	for scene_path: String in scene_paths:
		var scene = load(scene_path)
		t.assert_true(scene != null, "%s loads" % scene_path)
		if scene == null:
			continue
		var instance = scene.instantiate()
		t.assert_true(instance != null, "%s instantiates" % scene_path)
		if instance != null:
			instance.free()
