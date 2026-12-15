class_name TraceDivergence
extends RefCounted

## Immutable record of the first mismatch between a player's predicted trace
## and the actual execution trace.
##
## Consumed by TraceFeedbackCoordinator (BLS-44) to narrate what happened and
## flag the affected world object, and by Execution Replay (BLS-45) to jump
## directly to the first incorrect step.

enum DivergenceKind {
	NONE,
	OBJECT_MISMATCH,
	ACTION_MISMATCH,
	VALUE_MISMATCH,
	MISSING_PREDICTION_STEP,
	EXTRA_PREDICTION_STEP,
}

var divergence_kind: int = DivergenceKind.NONE
var step_index: int = -1
var line_number: int = 0
var card_id: StringName = &""
var object_id: StringName = &""
var concept_key: StringName = &""
var predicted_step: TraceStepRecord = null
var actual_step: TraceStepRecord = null
var differing_keys: Array[StringName] = []


func _init(
	p_divergence_kind: int = DivergenceKind.NONE,
	p_step_index: int = -1,
	p_line_number: int = 0,
	p_card_id: StringName = &"",
	p_object_id: StringName = &"",
	p_concept_key: StringName = &"",
	p_predicted_step: TraceStepRecord = null,
	p_actual_step: TraceStepRecord = null,
	p_differing_keys: Array[StringName] = []
) -> void:
	divergence_kind = p_divergence_kind
	step_index = p_step_index
	line_number = p_line_number
	card_id = p_card_id
	object_id = p_object_id
	concept_key = p_concept_key
	predicted_step = p_predicted_step
	actual_step = p_actual_step
	differing_keys = p_differing_keys.duplicate()


func has_divergence() -> bool:
	return divergence_kind != DivergenceKind.NONE


static func is_valid_kind(kind: int) -> bool:
	return kind >= DivergenceKind.NONE and kind <= DivergenceKind.EXTRA_PREDICTION_STEP
