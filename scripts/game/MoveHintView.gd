class_name MoveHintView
extends Control

const AudioManager = preload("res://scripts/game/AudioManager.gd")
const UiAssets = preload("res://scripts/ui/EscapeVectorUiAssets.gd")

var cell := Vector2i.ZERO
var _reticle: TextureRect
var _pulse_tween

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_reticle()
	_update_layout()
	_start_pulse()

func configure(target_cell: Vector2i) -> void:
	cell = target_cell
	_ensure_reticle()
	_update_layout()
	_start_pulse()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_layout()

func _ensure_reticle() -> void:
	if _reticle != null:
		return
	_reticle = TextureRect.new()
	_reticle.name = "Reticle"
	_reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reticle.texture = UiAssets.texture("vfx_target_reticle_green")
	_reticle.expand_mode = 1
	_reticle.stretch_mode = 5
	_reticle.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_reticle)

func _update_layout() -> void:
	if _reticle == null:
		return
	var pad: float = maxf(2.0, minf(size.x, size.y) * 0.04)
	_reticle.pivot_offset = size * 0.5
	_reticle.offset_left = pad
	_reticle.offset_top = pad
	_reticle.offset_right = -pad
	_reticle.offset_bottom = -pad

func _start_pulse() -> void:
	if _reticle == null:
		return
	if _pulse_tween != null:
		_pulse_tween.kill()
		_pulse_tween = null
	_reticle.scale = Vector2.ONE
	_reticle.modulate = Color.WHITE
	if not AudioManager.effects_enabled:
		return
	_pulse_tween = create_tween()
	_pulse_tween.set_loops()
	_pulse_tween.tween_property(_reticle, "scale", Vector2(1.08, 1.08), 0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.parallel().tween_property(_reticle, "modulate:a", 0.55, 0.48)
	_pulse_tween.tween_property(_reticle, "scale", Vector2.ONE, 0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.parallel().tween_property(_reticle, "modulate:a", 1.0, 0.48)
