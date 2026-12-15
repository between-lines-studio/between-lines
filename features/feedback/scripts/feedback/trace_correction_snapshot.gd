class_name TraceCorrectionSnapshot
extends RefCounted

## Immutable snapshot describing the current state of a player's trace
## correction session. UI panels, 3D feedback props, and headless tests consume
## this value object without coupling to TraceCorrectionSession internals.

enum CorrectionStatus {
	NEEDS_CORRECTION,
	PARTIALLY_CORRECTED,
	RESOLVED,
}

var correction_status: int = CorrectionStatus.NEEDS_CORRECTION
var first_error_step_index: int = -1
var first_error_object_id: StringName = &""
var expected_value: Variant = null
var predicted_value: Variant = null
var corrections_applied: Dictionary = {}
var attempt_count: int = 0
var feedback_message: String = ""


func _init(
	p_correction_status: int = CorrectionStatus.NEEDS_CORRECTION,
	p_first_error_step_index: int = -1,
	p_first_error_object_id: StringName = &"",
	p_expected_value: Variant = null,
	p_predicted_value: Variant = null,
	p_corrections_applied: Dictionary = {},
	p_attempt_count: int = 0,
	p_feedback_message: String = ""
) -> void:
	correction_status = p_correction_status
	first_error_step_index = p_first_error_step_index
	first_error_object_id = p_first_error_object_id
	expected_value = p_expected_value
	predicted_value = p_predicted_value
	corrections_applied = p_corrections_applied.duplicate(true)
	attempt_count = p_attempt_count
	feedback_message = p_feedback_message


func is_resolved() -> bool:
	return correction_status == CorrectionStatus.RESOLVED and first_error_step_index == -1


func get_corrections_applied_copy() -> Dictionary:
	return corrections_applied.duplicate(true)


func format_feedback_text() -> String:
	if not feedback_message.is_empty():
		return feedback_message
	if is_resolved():
		return "Trace corrected. All steps match execution."
	var object_label := (
		String(first_error_object_id) if first_error_object_id != &"" else "step target"
	)
	return (
		"Step %d (%s): predicted %s, actual %s."
		% [first_error_step_index + 1, object_label, str(predicted_value), str(expected_value)]
	)
