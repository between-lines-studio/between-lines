class_name ExecutionReplayStep
extends RefCounted

## Immutable snapshot of one executed code step during execution replay.
##
## Visual adapters (3D ExecutionReplaySlot nodes, future BLS-31 PIP visualizers,
## code highlighters, and headless tests) consume this value object so replay
## logic stays decoupled from scene paths and 3D assets.

var step_index: int = 0
var line_number: int = 0
var active_object_id: StringName = &""
var object_states: Dictionary = {}
var action_summary: String = ""
var expected_value: Variant = null
var predicted_value: Variant = null
var is_error_step: bool = false


func _init(
	p_step_index: int = 0,
	p_line_number: int = 0,
	p_active_object_id: StringName = &"",
	p_object_states: Dictionary = {},
	p_action_summary: String = "",
	p_expected_value: Variant = null,
	p_predicted_value: Variant = null,
	p_is_error_step: bool = false
) -> void:
	step_index = p_step_index
	line_number = p_line_number
	active_object_id = p_active_object_id
	object_states = p_object_states.duplicate(true)
	action_summary = p_action_summary
	expected_value = p_expected_value
	predicted_value = p_predicted_value
	is_error_step = p_is_error_step


func has_object_state(object_id: StringName) -> bool:
	return object_states.has(object_id)


func get_object_state(object_id: StringName, default_value: Variant = null) -> Variant:
	if not object_states.has(object_id):
		return default_value
	return object_states[object_id]


func get_object_states_copy() -> Dictionary:
	return object_states.duplicate(true)


func duplicate_with_prediction(
	next_predicted_value: Variant, next_is_error_step: bool
) -> ExecutionReplayStep:
	return ExecutionReplayStep.new(
		step_index,
		line_number,
		active_object_id,
		object_states,
		action_summary,
		expected_value,
		next_predicted_value,
		next_is_error_step
	)
