extends SceneTree

## Headless unit tests for TraceStepRecord, TraceDivergence,
## TraceValidationResult, and TraceValidator.

const DIVERGENCE_KIND := TraceDivergence.DivergenceKind
const VALIDATION_STATUS := TraceValidationResult.ValidationStatus

var _failures: Array[String] = []


func _initialize() -> void:
	_test_exact_match_returns_approved()
	_test_first_error_only_when_multiple_steps_diverge()
	_test_divergence_priority_object_action_value()
	_test_missing_and_extra_prediction_steps()
	_test_empty_actual_trace_returns_invalid_input()
	_test_dictionary_bridge_for_prediction_integration()

	if _failures.is_empty():
		print("TraceValidator tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_exact_match_returns_approved() -> void:
	var validator := TraceValidator.new()
	var validated_results: Array[TraceValidationResult] = []
	var errors_emitted: Array[TraceDivergence] = []
	validator.trace_validated.connect(
		func(res: TraceValidationResult) -> void: validated_results.append(res)
	)
	validator.first_error_identified.connect(
		func(div: TraceDivergence) -> void: errors_emitted.append(div)
	)

	var predicted: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 1, &"card_set_sent", &"variable_board", &"variable", &"assign", {"sent": 0}
		),
		TraceStepRecord.new(
			1, 2, &"card_print", &"printer_station", &"output", &"deliver", {"destination": "hr"}
		),
	]
	var actual: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 1, &"card_set_sent", &"variable_board", &"variable", &"assign", {"sent": 0}
		),
		TraceStepRecord.new(
			1, 2, &"card_print", &"printer_station", &"output", &"deliver", {"destination": &"hr"}
		),
	]

	var result := validator.validate_trace(predicted, actual)
	_expect(result.validation_status == VALIDATION_STATUS.APPROVED, "matching trace must approve")
	_expect(result.is_valid, "is_valid must be true for approved trace")
	_expect(result.steps_matched_count == 2, "steps_matched_count must equal matched steps")
	_expect(not result.has_first_divergence(), "approved trace must have no divergence")
	_expect(result.get_first_error_step_index() == -1, "first error step index must be -1")
	_expect(validated_results.size() == 1, "trace_validated must emit once")
	_expect(errors_emitted.is_empty(), "first_error_identified must not emit on approval")


func _test_first_error_only_when_multiple_steps_diverge() -> void:
	var validator := TraceValidator.new()
	var errors_emitted: Array[TraceDivergence] = []
	validator.first_error_identified.connect(
		func(div: TraceDivergence) -> void: errors_emitted.append(div)
	)

	var predicted: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 1, &"card_init", &"variable_board", &"variable", &"assign", {"sent": 1}
		),
		TraceStepRecord.new(
			1, 2, &"card_inc", &"counter_stand", &"loop", &"increment", {"sent": 2}
		),
		TraceStepRecord.new(
			2, 3, &"card_print", &"printer_station", &"output", &"deliver", {"destination": "hr"}
		),
	]
	var actual: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 1, &"card_init", &"variable_board", &"variable", &"assign", {"sent": 1}
		),
		TraceStepRecord.new(
			1, 2, &"card_inc", &"counter_stand", &"loop", &"increment", {"sent": 3}
		),
		TraceStepRecord.new(
			2, 3, &"card_print", &"director_desk", &"output", &"deliver", {"destination": "legal"}
		),
	]

	var result := validator.validate_trace(predicted, actual)
	_expect(result.validation_status == VALIDATION_STATUS.DIVERGED, "mismatch must diverge")
	_expect(not result.is_valid, "is_valid must be false on divergence")
	_expect(result.steps_matched_count == 1, "step 0 matched before step 1 diverged")
	_expect(result.get_first_error_step_index() == 1, "must stop at earliest mismatch (step 1)")
	_expect(errors_emitted.size() == 1, "first_error_identified must emit exactly once")

	var divergence := result.first_divergence
	_expect(divergence.divergence_kind == DIVERGENCE_KIND.VALUE_MISMATCH, "must detect value diff")
	_expect(divergence.object_id == &"counter_stand", "must flag step 1 object_id")
	_expect(divergence.card_id == &"card_inc", "must carry responsible card_id")
	_expect(divergence.differing_keys == [&"sent"], "must list differing state key")


func _test_divergence_priority_object_action_value() -> void:
	var validator := TraceValidator.new()

	var pred_obj: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 2, &"card_branch", &"printer_station", &"branch", &"deliver", {"sent": 1}
		),
	]
	var act_obj: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 2, &"card_branch", &"shredder_bin", &"branch", &"shred", {"sent": 0}
		),
	]
	var obj_res := validator.validate_trace(pred_obj, act_obj)
	_expect(
		obj_res.first_divergence.divergence_kind == DIVERGENCE_KIND.OBJECT_MISMATCH,
		"OBJECT_MISMATCH must take priority over action and value differences"
	)

	var pred_act: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 3, &"card_gate", &"decision_gate", &"branch", &"branch_true", {"flag": true}
		),
	]
	var act_act: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 3, &"card_gate", &"decision_gate", &"branch", &"branch_false", {"flag": false}
		),
	]
	var act_res := validator.validate_trace(pred_act, act_act)
	_expect(
		act_res.first_divergence.divergence_kind == DIVERGENCE_KIND.ACTION_MISMATCH,
		"ACTION_MISMATCH must take priority over value differences"
	)


func _test_missing_and_extra_prediction_steps() -> void:
	var validator := TraceValidator.new()
	var step_0 := TraceStepRecord.new(
		0, 1, &"card_init", &"variable_board", &"variable", &"assign", {"count": 1}
	)
	var step_1 := TraceStepRecord.new(
		1, 2, &"card_print", &"printer_station", &"output", &"deliver", {"count": 1}
	)

	var short_result := validator.validate_trace([step_0], [step_0, step_1])
	_expect(
		short_result.first_divergence.divergence_kind == DIVERGENCE_KIND.MISSING_PREDICTION_STEP,
		"shorter prediction must report MISSING_PREDICTION_STEP"
	)
	_expect(
		short_result.first_divergence.step_index == 1,
		"missing step divergence must point to step index 1"
	)
	_expect(
		short_result.first_divergence.object_id == &"printer_station",
		"missing step divergence must carry actual step object_id"
	)

	var extra_result := validator.validate_trace([step_0, step_1], [step_0])
	_expect(
		extra_result.first_divergence.divergence_kind == DIVERGENCE_KIND.EXTRA_PREDICTION_STEP,
		"longer prediction must report EXTRA_PREDICTION_STEP"
	)
	_expect(
		extra_result.first_divergence.step_index == 1,
		"extra step divergence must point to step index 1"
	)
	_expect(
		extra_result.first_divergence.object_id == &"printer_station",
		"extra step divergence must carry predicted step object_id"
	)


func _test_empty_actual_trace_returns_invalid_input() -> void:
	var validator := TraceValidator.new()
	var empty_actual: Array[TraceStepRecord] = []
	var predicted: Array[TraceStepRecord] = [
		TraceStepRecord.new(0, 1, &"card_1", &"variable_board", &"variable", &"assign", {"x": 1})
	]

	var result := validator.validate_trace(predicted, empty_actual)
	_expect(
		result.validation_status == VALIDATION_STATUS.INVALID_INPUT,
		"empty actual trace must return INVALID_INPUT"
	)
	_expect(not result.is_valid, "INVALID_INPUT must not be valid")
	_expect(
		not result.validation_error_reason.is_empty(),
		"INVALID_INPUT must include a diagnostic reason"
	)


func _test_dictionary_bridge_for_prediction_integration() -> void:
	var validator := TraceValidator.new()
	var predicted_raw: Array = [
		{
			"step_index": 0,
			"line_number": 1,
			"card_id": "card_assign",
			"object_id": "variable_board",
			"concept_key": "variable",
			"action_kind": "assign",
			"state_values": {"sent": 2, "ready": true},
		},
	]
	var actual_raw: Array = [
		{
			"step_index": 0,
			"line_number": 1,
			"card_id": "card_assign",
			"object_id": "variable_board",
			"concept_key": "variable",
			"action_kind": "assign",
			"state_values": {"sent": 3, "ready": true},
		},
	]

	var result := validator.validate_trace_dictionaries(predicted_raw, actual_raw)
	_expect(
		result.validation_status == VALIDATION_STATUS.DIVERGED,
		"dictionary bridge must validate step values"
	)
	_expect(
		result.first_divergence.differing_keys == [&"sent"],
		"dictionary bridge must report differing state keys"
	)
