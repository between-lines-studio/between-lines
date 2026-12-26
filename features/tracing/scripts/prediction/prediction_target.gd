class_name PredictionTarget
extends RefCounted

## Immutable specification of one outcome the player must predict before running code.
## Consumed by OutcomePredictionSession, 3D adapters, and future trace validation.

enum TargetKind {
	VARIABLE_VALUE,
	BRANCH_OUTCOME,
	LOOP_COUNT,
	OUTPUT_VALUE,
	OBJECT_STATE,
}

const FINAL_STEP_INDEX := -1

var target_id: StringName = &""
var object_id: StringName = &""
var target_label: String = ""
var target_kind: int = TargetKind.VARIABLE_VALUE
var step_index: int = FINAL_STEP_INDEX
var line_number: int = 0
var value_type_hint: String = ""
var is_required: bool = true


func _init(
	p_target_id: StringName = &"",
	p_target_label: String = "",
	p_target_kind: int = TargetKind.VARIABLE_VALUE,
	p_object_id: StringName = &"",
	p_step_index: int = FINAL_STEP_INDEX,
	p_line_number: int = 0,
	p_value_type_hint: String = "",
	p_is_required: bool = true
) -> void:
	target_id = p_target_id
	target_label = p_target_label if not p_target_label.is_empty() else String(p_target_id)
	target_kind = p_target_kind
	object_id = p_object_id
	step_index = p_step_index
	line_number = p_line_number
	value_type_hint = p_value_type_hint
	is_required = p_is_required


static func is_valid_kind(kind: int) -> bool:
	return kind >= TargetKind.VARIABLE_VALUE and kind <= TargetKind.OBJECT_STATE
