class_name ObjectStateSnapshot
extends RefCounted

## Immutable snapshot of an office object's live runtime state during code execution.
## Visual adapters (3D Node3D slots, PIP viewport/HUD observers, and headless tests)
## consume this value object so tracing logic stays decoupled from meshes and scenes.

enum VisualState {
	IDLE,
	READING,
	WRITING,
	ACTIVE,
	CHANGED,
	COMPLETE,
	ERROR,
}

const STEP_INITIAL := -1
const LINE_INITIAL := 0

var object_id: StringName = &""
var concept_key: StringName = &""
var object_label: String = ""
var state_value: Variant = null
var previous_value: Variant = null
var state_label: String = ""
var visual_state: int = VisualState.IDLE
var step_index: int = STEP_INITIAL
var line_number: int = LINE_INITIAL
var has_changed: bool = false


func _init(
	p_object_id: StringName = &"",
	p_concept_key: StringName = &"",
	p_object_label: String = "",
	p_state_value: Variant = null,
	p_previous_value: Variant = null,
	p_state_label: String = "",
	p_visual_state: int = VisualState.IDLE,
	p_step_index: int = STEP_INITIAL,
	p_line_number: int = LINE_INITIAL,
	p_has_changed: bool = false
) -> void:
	object_id = p_object_id
	concept_key = p_concept_key
	object_label = p_object_label
	state_value = p_state_value
	previous_value = p_previous_value
	state_label = p_state_label
	visual_state = p_visual_state
	step_index = p_step_index
	line_number = p_line_number
	has_changed = p_has_changed


func duplicate_with_update(
	next_value: Variant,
	next_visual_state: int,
	next_step_index: int,
	next_line_number: int,
	next_state_label: String = ""
) -> ObjectStateSnapshot:
	var value_changed := not _values_equal(state_value, next_value)
	var resolved_label := (
		next_state_label if not next_state_label.is_empty() else _format_value_text(next_value)
	)
	return ObjectStateSnapshot.new(
		object_id,
		concept_key,
		object_label,
		next_value,
		state_value,
		resolved_label,
		next_visual_state,
		next_step_index,
		next_line_number,
		value_changed
	)


func duplicate_with_visual_state(
	next_visual_state: int, next_state_label: String = ""
) -> ObjectStateSnapshot:
	var resolved_label := next_state_label if not next_state_label.is_empty() else state_label
	return ObjectStateSnapshot.new(
		object_id,
		concept_key,
		object_label,
		state_value,
		previous_value,
		resolved_label,
		next_visual_state,
		step_index,
		line_number,
		false
	)


func format_pip_summary() -> String:
	var label_display := object_label if not object_label.is_empty() else String(object_id)
	var value_display := (
		state_label if not state_label.is_empty() else _format_value_text(state_value)
	)
	if line_number > LINE_INITIAL:
		return "L%d | %s: %s" % [line_number, label_display, value_display]
	return "%s: %s" % [label_display, value_display]


static func is_valid_visual_state(state: int) -> bool:
	return state >= VisualState.IDLE and state <= VisualState.ERROR


static func _values_equal(left: Variant, right: Variant) -> bool:
	if typeof(left) != typeof(right):
		return false
	return left == right


static func _format_value_text(value: Variant) -> String:
	if value == null:
		return "none"
	return str(value)
