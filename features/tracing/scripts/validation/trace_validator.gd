class_name TraceValidator
extends RefCounted

## Compares a player's predicted trace against the actual execution trace and
## identifies the first observable divergence.
##
## Comparison rules:
## - Empty actual execution traces return `INVALID_INPUT`.
## - Overlapping steps are compared from index 0 in strict priority order:
##   OBJECT_MISMATCH -> ACTION_MISMATCH -> VALUE_MISMATCH.
## - Comparison stops at the first divergence so feedback focuses on the root
##   cause rather than cascading downstream differences.
## - When all overlapping steps match, differing lengths report
##   MISSING_PREDICTION_STEP or EXTRA_PREDICTION_STEP.

signal trace_validated(result: TraceValidationResult)
signal first_error_identified(divergence: TraceDivergence)

const EMPTY_ACTUAL_TRACE_REASON := "Actual execution trace is empty"


func validate_trace(
	predicted_steps: Array[TraceStepRecord], actual_steps: Array[TraceStepRecord]
) -> TraceValidationResult:
	if actual_steps.is_empty():
		var invalid_result := TraceValidationResult.new(
			TraceValidationResult.ValidationStatus.INVALID_INPUT,
			0,
			predicted_steps.size(),
			0,
			null,
			EMPTY_ACTUAL_TRACE_REASON
		)
		trace_validated.emit(invalid_result)
		return invalid_result

	var overlap_count: int = mini(predicted_steps.size(), actual_steps.size())
	var steps_matched_count: int = 0

	for index in range(overlap_count):
		var predicted_step: TraceStepRecord = predicted_steps[index]
		var actual_step: TraceStepRecord = actual_steps[index]
		var divergence := _compare_step_pair(index, predicted_step, actual_step)
		if divergence != null:
			return _emit_diverged_result(
				steps_matched_count, predicted_steps.size(), actual_steps.size(), divergence
			)
		steps_matched_count += 1

	if predicted_steps.size() < actual_steps.size():
		var missing_actual_step: TraceStepRecord = actual_steps[overlap_count]
		var missing_divergence := _build_step_divergence(
			TraceDivergence.DivergenceKind.MISSING_PREDICTION_STEP,
			overlap_count,
			null,
			missing_actual_step,
			[]
		)
		return _emit_diverged_result(
			steps_matched_count, predicted_steps.size(), actual_steps.size(), missing_divergence
		)

	if predicted_steps.size() > actual_steps.size():
		var extra_predicted_step: TraceStepRecord = predicted_steps[overlap_count]
		var extra_divergence := _build_step_divergence(
			TraceDivergence.DivergenceKind.EXTRA_PREDICTION_STEP,
			overlap_count,
			extra_predicted_step,
			null,
			[]
		)
		return _emit_diverged_result(
			steps_matched_count, predicted_steps.size(), actual_steps.size(), extra_divergence
		)

	var approved_result := TraceValidationResult.new(
		TraceValidationResult.ValidationStatus.APPROVED,
		steps_matched_count,
		predicted_steps.size(),
		actual_steps.size(),
		null,
		""
	)
	trace_validated.emit(approved_result)
	return approved_result


func validate_trace_dictionaries(predicted_raw: Array, actual_raw: Array) -> TraceValidationResult:
	var predicted_steps := _convert_raw_steps(predicted_raw)
	var actual_steps := _convert_raw_steps(actual_raw)
	return validate_trace(predicted_steps, actual_steps)


func _compare_step_pair(
	index: int, predicted_step: TraceStepRecord, actual_step: TraceStepRecord
) -> TraceDivergence:
	if predicted_step == null or actual_step == null:
		return _compare_null_step_pair(index, predicted_step, actual_step)

	var kind: int = TraceDivergence.DivergenceKind.NONE
	var differing_keys: Array[StringName] = []

	if predicted_step.object_id != actual_step.object_id:
		kind = TraceDivergence.DivergenceKind.OBJECT_MISMATCH
	elif predicted_step.action_kind != actual_step.action_kind:
		kind = TraceDivergence.DivergenceKind.ACTION_MISMATCH
	else:
		differing_keys = predicted_step.get_differing_keys(actual_step)
		if not differing_keys.is_empty():
			kind = TraceDivergence.DivergenceKind.VALUE_MISMATCH

	if kind == TraceDivergence.DivergenceKind.NONE:
		return null
	return _build_step_divergence(kind, index, predicted_step, actual_step, differing_keys)


func _compare_null_step_pair(
	index: int, predicted_step: TraceStepRecord, actual_step: TraceStepRecord
) -> TraceDivergence:
	if predicted_step == null and actual_step != null:
		return _build_step_divergence(
			TraceDivergence.DivergenceKind.MISSING_PREDICTION_STEP, index, null, actual_step, []
		)
	if predicted_step != null and actual_step == null:
		return _build_step_divergence(
			TraceDivergence.DivergenceKind.EXTRA_PREDICTION_STEP, index, predicted_step, null, []
		)
	return null


func _build_step_divergence(
	kind: int,
	fallback_index: int,
	predicted_step: TraceStepRecord,
	actual_step: TraceStepRecord,
	differing_keys: Array[StringName]
) -> TraceDivergence:
	var primary_step: TraceStepRecord = actual_step if actual_step != null else predicted_step
	var resolved_step_index: int = fallback_index
	var resolved_line_number: int = 0
	var resolved_card_id: StringName = &""
	var resolved_object_id: StringName = &""
	var resolved_concept_key: StringName = &""

	if primary_step != null:
		resolved_step_index = primary_step.step_index
		resolved_line_number = primary_step.line_number
		resolved_card_id = primary_step.card_id
		resolved_object_id = primary_step.object_id
		resolved_concept_key = primary_step.concept_key

	if resolved_card_id == &"" and predicted_step != null:
		resolved_card_id = predicted_step.card_id
	if resolved_object_id == &"" and predicted_step != null:
		resolved_object_id = predicted_step.object_id
	if resolved_concept_key == &"" and predicted_step != null:
		resolved_concept_key = predicted_step.concept_key

	return TraceDivergence.new(
		kind,
		resolved_step_index,
		resolved_line_number,
		resolved_card_id,
		resolved_object_id,
		resolved_concept_key,
		predicted_step,
		actual_step,
		differing_keys
	)


func _emit_diverged_result(
	steps_matched_count: int, predicted_count: int, actual_count: int, divergence: TraceDivergence
) -> TraceValidationResult:
	var result := TraceValidationResult.new(
		TraceValidationResult.ValidationStatus.DIVERGED,
		steps_matched_count,
		predicted_count,
		actual_count,
		divergence,
		""
	)
	first_error_identified.emit(divergence)
	trace_validated.emit(result)
	return result


func _convert_raw_steps(raw_steps: Array) -> Array[TraceStepRecord]:
	var converted: Array[TraceStepRecord] = []
	for index in range(raw_steps.size()):
		var item: Variant = raw_steps[index]
		if item is TraceStepRecord:
			converted.append(item as TraceStepRecord)
		elif item is Dictionary:
			converted.append(TraceStepRecord.from_dictionary(item as Dictionary, index))
	return converted
