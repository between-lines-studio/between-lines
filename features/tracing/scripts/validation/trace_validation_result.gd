class_name TraceValidationResult
extends RefCounted

## Immutable outcome of comparing a player's predicted trace against the actual
## execution trace.

enum ValidationStatus {
	APPROVED,
	DIVERGED,
	INVALID_INPUT,
}

var validation_status: int = ValidationStatus.INVALID_INPUT
var is_valid: bool = false
var steps_matched_count: int = 0
var predicted_step_count: int = 0
var actual_step_count: int = 0
var first_divergence: TraceDivergence = null
var validation_error_reason: String = ""


func _init(
	p_validation_status: int = ValidationStatus.INVALID_INPUT,
	p_steps_matched_count: int = 0,
	p_predicted_step_count: int = 0,
	p_actual_step_count: int = 0,
	p_first_divergence: TraceDivergence = null,
	p_validation_error_reason: String = ""
) -> void:
	validation_status = p_validation_status
	is_valid = p_validation_status == ValidationStatus.APPROVED
	steps_matched_count = p_steps_matched_count
	predicted_step_count = p_predicted_step_count
	actual_step_count = p_actual_step_count
	first_divergence = p_first_divergence
	validation_error_reason = p_validation_error_reason


func has_first_divergence() -> bool:
	return first_divergence != null and first_divergence.has_divergence()


func get_first_error_step_index() -> int:
	if not has_first_divergence():
		return -1
	return first_divergence.step_index
