class_name PredictionEntry
extends RefCounted

## Immutable snapshot of one player-recorded prediction for a PredictionTarget.

var target_id: StringName = &""
var object_id: StringName = &""
var step_index: int = PredictionTarget.FINAL_STEP_INDEX
var line_number: int = 0
var predicted_value: Variant = null
var revision_count: int = 1


func _init(
	p_target_id: StringName = &"",
	p_predicted_value: Variant = null,
	p_object_id: StringName = &"",
	p_step_index: int = PredictionTarget.FINAL_STEP_INDEX,
	p_line_number: int = 0,
	p_revision_count: int = 1
) -> void:
	target_id = p_target_id
	predicted_value = p_predicted_value
	object_id = p_object_id
	step_index = p_step_index
	line_number = p_line_number
	revision_count = maxi(p_revision_count, 1)


func duplicate_with_value(next_value: Variant) -> PredictionEntry:
	return PredictionEntry.new(
		target_id, next_value, object_id, step_index, line_number, revision_count + 1
	)
