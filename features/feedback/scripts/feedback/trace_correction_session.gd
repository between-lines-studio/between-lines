class_name TraceCorrectionSession
extends RefCounted

## Owns player trace correction attempts, re-validation against actual execution
## steps, and feedback adapter dispatch.
##
## Seam contracts:
## - Feedback adapters: any Object implementing
##   `apply_correction_snapshot(snapshot: TraceCorrectionSnapshot)` can bind via
##   `bind_feedback_adapter()`. Late-bound adapters receive the active snapshot
##   immediately.
## - External trace validator (BLS-44 handoff): optional Object passed to
##   `start_session()` implementing `find_first_error_step(actual_steps, predictions)`
##   and returning `-1` when all steps match.

signal correction_submitted(step_index: int, corrected_value: Variant)
signal correction_feedback_updated(snapshot: TraceCorrectionSnapshot)
signal trace_resolved(snapshot: TraceCorrectionSnapshot)

const ADAPTER_METHOD := &"apply_correction_snapshot"
const VALIDATOR_METHOD := &"find_first_error_step"

var _actual_steps: Array[ExecutionReplayStep] = []
var _initial_predictions: Dictionary = {}
var _current_predictions: Dictionary = {}
var _corrections_applied: Dictionary = {}
var _initial_first_error_step_index: int = -1
var _attempt_count: int = 0
var _validator: Object = null
var _snapshot_current: TraceCorrectionSnapshot = null
var _adapters_bound: Dictionary = {}


func start_session(
	actual_steps: Array[ExecutionReplayStep],
	initial_predictions: Dictionary,
	validator: Object = null
) -> bool:
	if actual_steps.is_empty():
		return false
	if validator != null and not validator.has_method(VALIDATOR_METHOD):
		return false

	var validated_steps: Array[ExecutionReplayStep] = []
	for step in actual_steps:
		if step == null:
			return false
		validated_steps.append(step)

	_actual_steps = validated_steps
	_initial_predictions = initial_predictions.duplicate(true)
	_current_predictions = initial_predictions.duplicate(true)
	_corrections_applied.clear()
	_attempt_count = 0
	_validator = validator

	_initial_first_error_step_index = _evaluate_first_error_step()
	_refresh_snapshot(false)
	return true


func submit_step_correction(step_index: int, corrected_value: Variant) -> TraceCorrectionSnapshot:
	if not _is_valid_step_index(step_index):
		return _snapshot_current

	_attempt_count += 1
	_current_predictions[step_index] = corrected_value
	_corrections_applied[step_index] = corrected_value
	correction_submitted.emit(step_index, corrected_value)
	return _refresh_snapshot(true)


func revert_step_correction(step_index: int) -> TraceCorrectionSnapshot:
	if not _is_valid_step_index(step_index) or not _corrections_applied.has(step_index):
		return _snapshot_current

	_corrections_applied.erase(step_index)
	if _initial_predictions.has(step_index):
		_current_predictions[step_index] = _initial_predictions[step_index]
	else:
		_current_predictions.erase(step_index)
	return _refresh_snapshot(false)


func reset_corrections() -> TraceCorrectionSnapshot:
	if _actual_steps.is_empty():
		return _snapshot_current

	_corrections_applied.clear()
	_current_predictions = _initial_predictions.duplicate(true)
	return _refresh_snapshot(false)


func build_replay_steps() -> Array[ExecutionReplayStep]:
	var replay_steps: Array[ExecutionReplayStep] = []
	var first_error_index := get_first_error_step_index()
	for i in range(_actual_steps.size()):
		var base_step := _actual_steps[i]
		var predicted_value: Variant = _current_predictions.get(i, null)
		var is_error := i == first_error_index
		replay_steps.append(base_step.duplicate_with_prediction(predicted_value, is_error))
	return replay_steps


func bind_feedback_adapter(adapter_id: StringName, adapter: Object) -> bool:
	if adapter_id == &"" or adapter == null or not adapter.has_method(ADAPTER_METHOD):
		return false

	_adapters_bound[adapter_id] = adapter
	if _snapshot_current != null:
		_dispatch_to_adapter(adapter_id, _snapshot_current)
	return true


func unbind_feedback_adapter(adapter_id: StringName) -> void:
	_adapters_bound.erase(adapter_id)


func get_current_snapshot() -> TraceCorrectionSnapshot:
	return _snapshot_current


func get_predicted_value(step_index: int) -> Variant:
	return _current_predictions.get(step_index, null)


func get_first_error_step_index() -> int:
	if _snapshot_current == null:
		return -1
	return _snapshot_current.first_error_step_index


func is_resolved() -> bool:
	return _snapshot_current != null and _snapshot_current.is_resolved()


func get_attempt_count() -> int:
	return _attempt_count


func _is_valid_step_index(step_index: int) -> bool:
	return step_index >= 0 and step_index < _actual_steps.size()


func _refresh_snapshot(emit_resolved_if_solved: bool) -> TraceCorrectionSnapshot:
	var first_error_index := _evaluate_first_error_step()
	var status := TraceCorrectionSnapshot.CorrectionStatus.NEEDS_CORRECTION
	var error_object_id := &""
	var expected_val: Variant = null
	var predicted_val: Variant = null
	var message := ""

	if first_error_index == -1:
		status = TraceCorrectionSnapshot.CorrectionStatus.RESOLVED
		message = "Trace corrected. All steps match execution."
	else:
		var error_step := _actual_steps[first_error_index]
		error_object_id = error_step.active_object_id
		expected_val = error_step.expected_value
		predicted_val = _current_predictions.get(first_error_index, null)
		if (
			not _corrections_applied.is_empty()
			and _initial_first_error_step_index >= 0
			and first_error_index > _initial_first_error_step_index
		):
			status = TraceCorrectionSnapshot.CorrectionStatus.PARTIALLY_CORRECTED
		message = (
			"Step %d (%s): predicted %s, actual %s."
			% [
				first_error_index + 1,
				String(error_object_id) if error_object_id != &"" else "step target",
				str(predicted_val),
				str(expected_val),
			]
		)

	_snapshot_current = TraceCorrectionSnapshot.new(
		status,
		first_error_index,
		error_object_id,
		expected_val,
		predicted_val,
		_corrections_applied,
		_attempt_count,
		message
	)
	_dispatch_to_all_adapters(_snapshot_current)
	correction_feedback_updated.emit(_snapshot_current)
	if emit_resolved_if_solved and _snapshot_current.is_resolved():
		trace_resolved.emit(_snapshot_current)
	return _snapshot_current


func _evaluate_first_error_step() -> int:
	if _validator != null and is_instance_valid(_validator):
		return int(_validator.call(VALIDATOR_METHOD, _actual_steps, _current_predictions))

	for i in range(_actual_steps.size()):
		if not _current_predictions.has(i):
			return i
		var expected_val: Variant = _actual_steps[i].expected_value
		var predicted_val: Variant = _current_predictions[i]
		if not _values_match(predicted_val, expected_val):
			return i
	return -1


func _values_match(predicted_val: Variant, expected_val: Variant) -> bool:
	if typeof(predicted_val) != typeof(expected_val):
		return false
	return predicted_val == expected_val


func _dispatch_to_all_adapters(snapshot: TraceCorrectionSnapshot) -> void:
	var adapter_ids := _adapters_bound.keys()
	for key in adapter_ids:
		_dispatch_to_adapter(key as StringName, snapshot)


func _dispatch_to_adapter(adapter_id: StringName, snapshot: TraceCorrectionSnapshot) -> void:
	if not _adapters_bound.has(adapter_id):
		return
	var adapter: Object = _adapters_bound[adapter_id]
	if not is_instance_valid(adapter):
		_adapters_bound.erase(adapter_id)
		return
	adapter.call(ADAPTER_METHOD, snapshot)
