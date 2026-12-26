class_name OutcomePredictionSession
extends RefCounted

## Owns the prediction drafting, submission locking, revision reopening, and
## dynamic adapter dispatch lifecycle for a single puzzle session.
##
## Seam contract for visual/3D adapters:
## Any Object implementing
## `apply_prediction_state(target: PredictionTarget, entry: PredictionEntry, is_locked: bool)`
## can bind to a `target_id` via `bind_prediction_adapter()`. Binding pushes
## the current state immediately so late-loaded 3D assets stay synchronized.

signal session_started(puzzle_id: StringName, targets: Array[PredictionTarget])
signal prediction_recorded(entry: PredictionEntry)
signal prediction_cleared(target_id: StringName)
signal prediction_submitted(submission: PredictionSubmission)
signal submission_rejected(missing_target_ids: Array[StringName])
signal session_reopened(attempt_number: int)

enum SessionState {
	UNINITIALIZED,
	DRAFTING,
	SUBMITTED,
}

const ADAPTER_METHOD := &"apply_prediction_state"

var _session_state: int = SessionState.UNINITIALIZED
var _puzzle_id: StringName = &""
var _attempt_number: int = 0
var _target_order: Array[StringName] = []
var _targets_by_id: Dictionary = {}
var _target_id_by_object_id: Dictionary = {}
var _entries_by_target_id: Dictionary = {}
var _adapters_bound: Dictionary = {}
var _submission_latest: PredictionSubmission = null


func begin_session(puzzle_id: StringName, targets: Array[PredictionTarget]) -> bool:
	if puzzle_id == &"" or targets.is_empty():
		return false

	var next_order: Array[StringName] = []
	var next_targets: Dictionary = {}
	var next_object_map: Dictionary = {}

	for target in targets:
		if target == null or target.target_id == &"":
			return false
		if not PredictionTarget.is_valid_kind(target.target_kind):
			return false
		if next_targets.has(target.target_id):
			return false
		if target.object_id != &"":
			if next_object_map.has(target.object_id):
				return false
			next_object_map[target.object_id] = target.target_id

		next_order.append(target.target_id)
		next_targets[target.target_id] = target

	_puzzle_id = puzzle_id
	_attempt_number = 1
	_session_state = SessionState.DRAFTING
	_target_order = next_order
	_targets_by_id = next_targets
	_target_id_by_object_id = next_object_map
	_entries_by_target_id.clear()
	_adapters_bound.clear()
	_submission_latest = null

	session_started.emit(_puzzle_id, get_targets())
	return true


func reset_session() -> void:
	_session_state = SessionState.UNINITIALIZED
	_puzzle_id = &""
	_attempt_number = 0
	_target_order.clear()
	_targets_by_id.clear()
	_target_id_by_object_id.clear()
	_entries_by_target_id.clear()
	_adapters_bound.clear()
	_submission_latest = null


func get_session_state() -> int:
	return _session_state


func get_puzzle_id() -> StringName:
	return _puzzle_id


func get_attempt_number() -> int:
	return _attempt_number


func is_locked() -> bool:
	return _session_state != SessionState.DRAFTING


func get_target(target_id: StringName) -> PredictionTarget:
	if not _targets_by_id.has(target_id):
		return null
	return _targets_by_id[target_id] as PredictionTarget


func get_targets() -> Array[PredictionTarget]:
	var ordered_targets: Array[PredictionTarget] = []
	for target_id in _target_order:
		ordered_targets.append(_targets_by_id[target_id] as PredictionTarget)
	return ordered_targets


func resolve_target_id_for_object(object_id: StringName) -> StringName:
	if object_id == &"" or not _target_id_by_object_id.has(object_id):
		return &""
	return _target_id_by_object_id[object_id] as StringName


func get_entry(target_id: StringName) -> PredictionEntry:
	if not _entries_by_target_id.has(target_id):
		return null
	return _entries_by_target_id[target_id] as PredictionEntry


func get_last_submission() -> PredictionSubmission:
	return _submission_latest


func record_prediction(target_id: StringName, predicted_value: Variant) -> bool:
	if _session_state != SessionState.DRAFTING:
		return false
	if not _targets_by_id.has(target_id):
		return false

	var target := _targets_by_id[target_id] as PredictionTarget
	var updated_entry: PredictionEntry
	if _entries_by_target_id.has(target_id):
		var existing_entry := _entries_by_target_id[target_id] as PredictionEntry
		updated_entry = existing_entry.duplicate_with_value(predicted_value)
	else:
		updated_entry = PredictionEntry.new(
			target.target_id,
			predicted_value,
			target.object_id,
			target.step_index,
			target.line_number,
			1
		)

	_entries_by_target_id[target_id] = updated_entry
	_dispatch_to_adapter(target_id)
	prediction_recorded.emit(updated_entry)
	return true


func record_prediction_by_object(object_id: StringName, predicted_value: Variant) -> bool:
	var target_id := resolve_target_id_for_object(object_id)
	if target_id == &"":
		return false
	return record_prediction(target_id, predicted_value)


func clear_prediction(target_id: StringName) -> bool:
	if _session_state != SessionState.DRAFTING:
		return false
	if not _entries_by_target_id.has(target_id):
		return false

	_entries_by_target_id.erase(target_id)
	_dispatch_to_adapter(target_id)
	prediction_cleared.emit(target_id)
	return true


func get_missing_required_target_ids() -> Array[StringName]:
	var missing_ids: Array[StringName] = []
	for target_id in _target_order:
		var target := _targets_by_id[target_id] as PredictionTarget
		if target.is_required and not _entries_by_target_id.has(target_id):
			missing_ids.append(target_id)
	return missing_ids


func can_submit() -> bool:
	if _session_state != SessionState.DRAFTING:
		return false
	return get_missing_required_target_ids().is_empty()


func submit_prediction() -> PredictionSubmission:
	if _session_state != SessionState.DRAFTING:
		return null

	var missing_ids := get_missing_required_target_ids()
	if not missing_ids.is_empty():
		submission_rejected.emit(missing_ids)
		return null

	var ordered_entries: Array[PredictionEntry] = []
	for target_id in _target_order:
		if _entries_by_target_id.has(target_id):
			ordered_entries.append(_entries_by_target_id[target_id] as PredictionEntry)

	var submission := PredictionSubmission.new(_puzzle_id, _attempt_number, ordered_entries)
	_session_state = SessionState.SUBMITTED
	_submission_latest = submission
	_dispatch_all_adapters()
	prediction_submitted.emit(submission)
	return submission


func reopen_for_revision() -> bool:
	if _session_state != SessionState.SUBMITTED:
		return false

	_session_state = SessionState.DRAFTING
	_attempt_number += 1
	_dispatch_all_adapters()
	session_reopened.emit(_attempt_number)
	return true


func bind_prediction_adapter(target_id: StringName, adapter: Object) -> bool:
	if not _targets_by_id.has(target_id):
		return false
	if adapter == null or not adapter.has_method(ADAPTER_METHOD):
		return false

	_adapters_bound[target_id] = adapter
	_dispatch_to_adapter(target_id)
	return true


func unbind_prediction_adapter(target_id: StringName) -> void:
	_adapters_bound.erase(target_id)


func _dispatch_all_adapters() -> void:
	for target_id in _target_order:
		_dispatch_to_adapter(target_id)


func _dispatch_to_adapter(target_id: StringName) -> void:
	if not _adapters_bound.has(target_id):
		return
	var adapter: Object = _adapters_bound[target_id]
	if not is_instance_valid(adapter):
		_adapters_bound.erase(target_id)
		return
	var target := _targets_by_id[target_id] as PredictionTarget
	var entry := get_entry(target_id)
	adapter.call(ADAPTER_METHOD, target, entry, is_locked())
