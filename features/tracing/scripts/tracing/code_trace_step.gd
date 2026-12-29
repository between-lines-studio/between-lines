class_name TraceExecutionStep
extends RefCounted

## Immutable instruction step consumed by TraceExecutionRunner to synchronize
## active code-line highlighting, live office object updates, and Pip's actions.

const VISUAL_STATE := ObjectStateSnapshot.VisualState

var step_index: int = 0
var line_number: int = 0
var object_id: StringName = &""
var expected_value: Variant = null
var expected_state_label: String = ""
var visual_state: int = VISUAL_STATE.CHANGED
var action_description: String = ""


func _init(
	p_step_index: int = 0,
	p_line_number: int = 0,
	p_object_id: StringName = &"",
	p_expected_value: Variant = null,
	p_expected_state_label: String = "",
	p_visual_state: int = VISUAL_STATE.CHANGED,
	p_action_description: String = ""
) -> void:
	step_index = p_step_index
	line_number = p_line_number
	object_id = p_object_id
	expected_value = p_expected_value
	expected_state_label = p_expected_state_label
	visual_state = p_visual_state
	action_description = p_action_description
