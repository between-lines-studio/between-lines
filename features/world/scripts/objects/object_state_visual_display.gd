class_name ObjectStateVisualDisplay
extends Node3D

## Visual state listener that attaches to an ObjectStateVisualSlot and displays
## live variable values or stored data above the office object during execution.
## Unaffected objects stay hidden and still so only changing objects draw focus.

const VISUAL_STATE := ObjectStateSnapshot.VisualState

const STATE_COLORS := {
	VISUAL_STATE.IDLE: Color(0.85, 0.80, 0.72, 0.0),
	VISUAL_STATE.READING: Color(1.0, 0.85, 0.28, 0.98),
	VISUAL_STATE.WRITING: Color(1.0, 0.78, 0.22, 0.98),
	VISUAL_STATE.ACTIVE: Color(0.26, 0.82, 0.76, 0.98),
	VISUAL_STATE.CHANGED: Color(0.36, 0.84, 0.44, 0.98),
	VISUAL_STATE.COMPLETE: Color(0.36, 0.84, 0.44, 0.95),
	VISUAL_STATE.ERROR: Color(0.95, 0.30, 0.28, 0.98),
}

@export var state_slot: ObjectStateVisualSlot
@export var badge_height: float = 1.9
@export var show_when_idle: bool = false

var _state_label: Label3D = null
var _pulse_remaining: float = 0.0
var _base_badge_scale: Vector3 = Vector3.ONE


func _ready() -> void:
	_build_badge()
	var slot_resolved := _resolve_slot()
	if slot_resolved == null:
		return
	if not slot_resolved.state_visual_updated.is_connected(_on_state_visual_updated):
		slot_resolved.state_visual_updated.connect(_on_state_visual_updated)
	var latest := slot_resolved.get_last_state_snapshot()
	if latest != null:
		_on_state_visual_updated(latest)


func _process(delta: float) -> void:
	if _pulse_remaining <= 0.0 or _state_label == null:
		return
	_pulse_remaining = maxf(_pulse_remaining - delta, 0.0)
	var scale_boost := 1.0 + 0.22 * (_pulse_remaining / 0.35)
	_state_label.scale = _base_badge_scale * scale_boost


func get_displayed_text() -> String:
	return _state_label.text if _state_label != null else ""


func is_badge_visible() -> bool:
	return _state_label.visible if _state_label != null else false


func _resolve_slot() -> ObjectStateVisualSlot:
	if state_slot != null:
		return state_slot
	if get_parent() is ObjectStateVisualSlot:
		state_slot = get_parent() as ObjectStateVisualSlot
	return state_slot


func _build_badge() -> void:
	if _state_label != null:
		return
	_state_label = Label3D.new()
	_state_label.name = "StateValueBadge"
	_state_label.position = Vector3(0.0, badge_height, 0.0)
	_state_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_state_label.font_size = 24
	_state_label.outline_size = 5
	_state_label.outline_modulate = Color(0.12, 0.10, 0.09, 0.95)
	_state_label.no_depth_test = true
	_state_label.visible = show_when_idle
	add_child(_state_label)
	_base_badge_scale = _state_label.scale


func _on_state_visual_updated(snapshot: ObjectStateSnapshot) -> void:
	if snapshot == null or _state_label == null:
		return

	var is_idle := snapshot.visual_state == VISUAL_STATE.IDLE
	var is_untouched_complete := (
		snapshot.visual_state == VISUAL_STATE.COMPLETE
		and not snapshot.has_changed
		and snapshot.state_label.is_empty()
	)
	var tint: Color = STATE_COLORS.get(snapshot.visual_state, Color.WHITE)
	_state_label.text = _format_badge_text(snapshot)
	_state_label.modulate = Color(1.0, 0.97, 0.90) if is_idle else tint
	_state_label.visible = show_when_idle or (not is_idle and not is_untouched_complete)

	if snapshot.has_changed or snapshot.visual_state == VISUAL_STATE.ERROR:
		_pulse_remaining = 0.35


func _format_badge_text(snapshot: ObjectStateSnapshot) -> String:
	var value_text := (
		snapshot.state_label if not snapshot.state_label.is_empty() else str(snapshot.state_value)
	)
	if snapshot.visual_state == VISUAL_STATE.ERROR:
		return "! %s" % value_text
	return value_text
