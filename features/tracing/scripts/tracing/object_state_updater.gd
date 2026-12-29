class_name ObjectStateVisualizer
extends RefCounted

## Owns live object-state visualization during line-by-line code execution,
## Picture-in-Picture (PIP) target tracking, step-history recording for replay,
## and dynamic visual-adapter dispatch.
##
## Seam contract for per-object visual adapters:
## Any Object implementing `apply_object_state_snapshot(snapshot: ObjectStateSnapshot)`
## can bind to an `object_id` via `bind_visual_adapter()`. Binding pushes the
## current snapshot immediately so late-loaded 3D assets stay synchronized.
##
## Seam contract for PIP observers:
## Any Object implementing `apply_pip_snapshot(snapshot: ObjectStateSnapshot)`
## can bind via `set_pip_observer()` to drive a PIP SubViewport or HUD panel.

signal object_registered(snapshot: ObjectStateSnapshot)
signal object_unregistered(object_id: StringName)
signal object_state_updated(snapshot: ObjectStateSnapshot)
signal step_visualized(
	step_index: int, line_number: int, changed_snapshots: Array[ObjectStateSnapshot]
)
signal pip_target_changed(previous_object_id: StringName, current_snapshot: ObjectStateSnapshot)

const ADAPTER_METHOD := &"apply_object_state_snapshot"
const PIP_OBSERVER_METHOD := &"apply_pip_snapshot"
const VISUAL_STATE := ObjectStateSnapshot.VisualState

var pip_auto_follow: bool = true
var pip_pinned: bool = false

var _objects_initial: Dictionary = {}
var _objects_current: Dictionary = {}
var _adapters_bound: Dictionary = {}
var _step_history: Array[Dictionary] = []
var _step_index_latest: int = ObjectStateSnapshot.STEP_INITIAL
var _pip_object_id: StringName = &""
var _pip_observer: Object = null


func register_object(
	object_id: StringName,
	object_label: String,
	concept_key: StringName = &"",
	initial_value: Variant = null,
	initial_state_label: String = ""
) -> bool:
	if object_id == &"" or _objects_current.has(object_id):
		return false

	var label_resolved := object_label if not object_label.is_empty() else String(object_id)
	var state_label_resolved := (
		initial_state_label
		if not initial_state_label.is_empty()
		else _format_initial_value(initial_value)
	)
	var snapshot := ObjectStateSnapshot.new(
		object_id,
		concept_key,
		label_resolved,
		initial_value,
		initial_value,
		state_label_resolved,
		VISUAL_STATE.IDLE,
		ObjectStateSnapshot.STEP_INITIAL,
		ObjectStateSnapshot.LINE_INITIAL,
		false
	)
	_objects_initial[object_id] = snapshot
	_objects_current[object_id] = snapshot
	object_registered.emit(snapshot)
	return true


func unregister_object(object_id: StringName) -> bool:
	if not _objects_current.has(object_id):
		return false

	_objects_initial.erase(object_id)
	_objects_current.erase(object_id)
	_adapters_bound.erase(object_id)

	if _pip_object_id == object_id:
		var previous_id := _pip_object_id
		_pip_object_id = &""
		pip_pinned = false
		_dispatch_to_pip_observer(null)
		pip_target_changed.emit(previous_id, null)

	object_unregistered.emit(object_id)
	return true


func has_object(object_id: StringName) -> bool:
	return _objects_current.has(object_id)


func get_object_ids() -> Array[StringName]:
	var object_ids: Array[StringName] = []
	for key in _objects_current.keys():
		object_ids.append(key as StringName)
	return object_ids


func get_state_snapshot(object_id: StringName) -> ObjectStateSnapshot:
	if not _objects_current.has(object_id):
		return null
	return _objects_current[object_id] as ObjectStateSnapshot


func begin_execution() -> void:
	_step_history.clear()
	_step_index_latest = ObjectStateSnapshot.STEP_INITIAL
	reset_to_initial_states()


func apply_step_update(
	object_id: StringName,
	next_value: Variant,
	line_number: int,
	visual_state: int = VISUAL_STATE.CHANGED,
	state_label: String = "",
	step_index: int = -1
) -> ObjectStateSnapshot:
	if not _objects_current.has(object_id):
		return null
	if not ObjectStateSnapshot.is_valid_visual_state(visual_state):
		return null

	var resolved_step := step_index if step_index >= 0 else _step_index_latest + 1
	var current_snapshot := get_state_snapshot(object_id)
	var updated_snapshot := current_snapshot.duplicate_with_update(
		next_value, visual_state, resolved_step, line_number, state_label
	)
	_commit_snapshot(object_id, updated_snapshot)
	_record_step_frame(resolved_step)

	if pip_auto_follow and not pip_pinned:
		_set_pip_target(object_id)
	elif _pip_object_id == object_id:
		_dispatch_to_pip_observer(updated_snapshot)

	var changed_snapshots: Array[ObjectStateSnapshot] = [updated_snapshot]
	step_visualized.emit(resolved_step, line_number, changed_snapshots)
	return updated_snapshot


func apply_step_batch(
	line_number: int, updates: Array[Dictionary], step_index: int = -1
) -> Array[ObjectStateSnapshot]:
	var updated_snapshots: Array[ObjectStateSnapshot] = []
	if updates.is_empty():
		return updated_snapshots

	var resolved_step := step_index if step_index >= 0 else _step_index_latest + 1
	var pip_candidate_id: StringName = &""

	for entry in updates:
		if not entry.has("object_id"):
			continue
		var object_id := StringName(entry["object_id"])
		if not _objects_current.has(object_id):
			continue

		var visual_state: int = int(entry.get("visual_state", VISUAL_STATE.CHANGED))
		if not ObjectStateSnapshot.is_valid_visual_state(visual_state):
			continue

		var current_snapshot := get_state_snapshot(object_id)
		var next_value: Variant = entry.get("value", current_snapshot.state_value)
		var state_label: String = str(entry.get("state_label", ""))
		var updated_snapshot := current_snapshot.duplicate_with_update(
			next_value, visual_state, resolved_step, line_number, state_label
		)
		_commit_snapshot(object_id, updated_snapshot)
		updated_snapshots.append(updated_snapshot)

		if pip_candidate_id == &"" or updated_snapshot.has_changed:
			pip_candidate_id = object_id

	if updated_snapshots.is_empty():
		return updated_snapshots

	_record_step_frame(resolved_step)

	if pip_auto_follow and not pip_pinned and pip_candidate_id != &"":
		_set_pip_target(pip_candidate_id)
	elif _pip_object_id != &"" and _objects_current.has(_pip_object_id):
		_dispatch_to_pip_observer(get_state_snapshot(_pip_object_id))

	step_visualized.emit(resolved_step, line_number, updated_snapshots)
	return updated_snapshots


func mark_object_error(
	object_id: StringName, error_label: String = "", line_number: int = -1
) -> ObjectStateSnapshot:
	if not _objects_current.has(object_id):
		return null

	var current_snapshot := get_state_snapshot(object_id)
	var resolved_line := line_number if line_number >= 0 else current_snapshot.line_number
	var resolved_label := (
		error_label if not error_label.is_empty() else current_snapshot.state_label
	)
	var error_snapshot := ObjectStateSnapshot.new(
		current_snapshot.object_id,
		current_snapshot.concept_key,
		current_snapshot.object_label,
		current_snapshot.state_value,
		current_snapshot.previous_value,
		resolved_label,
		VISUAL_STATE.ERROR,
		current_snapshot.step_index,
		resolved_line,
		false
	)
	_commit_snapshot(object_id, error_snapshot)

	if pip_auto_follow and not pip_pinned:
		_set_pip_target(object_id)
	elif _pip_object_id == object_id:
		_dispatch_to_pip_observer(error_snapshot)

	return error_snapshot


func complete_execution() -> void:
	for key in _objects_current.keys():
		var object_id := key as StringName
		var snapshot := get_state_snapshot(object_id)
		if snapshot.visual_state == VISUAL_STATE.ERROR:
			continue
		var completed := snapshot.duplicate_with_visual_state(VISUAL_STATE.COMPLETE)
		_commit_snapshot(object_id, completed)

	if _pip_object_id != &"" and _objects_current.has(_pip_object_id):
		_dispatch_to_pip_observer(get_state_snapshot(_pip_object_id))


func reset_to_initial_states() -> void:
	for key in _objects_initial.keys():
		var object_id := key as StringName
		var initial_snapshot := _objects_initial[object_id] as ObjectStateSnapshot
		_commit_snapshot(object_id, initial_snapshot)

	if _pip_object_id != &"" and _objects_current.has(_pip_object_id):
		_dispatch_to_pip_observer(get_state_snapshot(_pip_object_id))


func pin_pip_object(object_id: StringName) -> bool:
	if not _objects_current.has(object_id):
		return false
	pip_pinned = true
	_set_pip_target(object_id)
	return true


func unpin_pip_object() -> void:
	pip_pinned = false


func get_pip_snapshot() -> ObjectStateSnapshot:
	if _pip_object_id == &"" or not _objects_current.has(_pip_object_id):
		return null
	return get_state_snapshot(_pip_object_id)


func get_step_count() -> int:
	return _step_history.size()


func get_snapshots_at_step(step_index: int) -> Array[ObjectStateSnapshot]:
	var snapshots: Array[ObjectStateSnapshot] = []
	if step_index < 0 or step_index >= _step_history.size():
		return snapshots

	var frame: Dictionary = _step_history[step_index]
	for key in frame.keys():
		snapshots.append(frame[key] as ObjectStateSnapshot)
	return snapshots


func preview_step(step_index: int) -> bool:
	if step_index < 0 or step_index >= _step_history.size():
		return false

	var frame: Dictionary = _step_history[step_index]
	for key in frame.keys():
		var object_id := key as StringName
		if not _objects_current.has(object_id):
			continue
		var snapshot := frame[object_id] as ObjectStateSnapshot
		_commit_snapshot(object_id, snapshot)

	if _pip_object_id != &"" and _objects_current.has(_pip_object_id):
		_dispatch_to_pip_observer(get_state_snapshot(_pip_object_id))
	return true


func bind_visual_adapter(object_id: StringName, adapter: Object) -> bool:
	if not _objects_current.has(object_id):
		return false
	if adapter == null or not adapter.has_method(ADAPTER_METHOD):
		return false

	_adapters_bound[object_id] = adapter
	_dispatch_to_adapter(object_id, get_state_snapshot(object_id))
	return true


func unbind_visual_adapter(object_id: StringName) -> void:
	_adapters_bound.erase(object_id)


func set_pip_observer(observer: Object) -> bool:
	if observer == null:
		_pip_observer = null
		return true
	if not observer.has_method(PIP_OBSERVER_METHOD):
		return false
	_pip_observer = observer
	_dispatch_to_pip_observer(get_pip_snapshot())
	return true


func _commit_snapshot(object_id: StringName, snapshot: ObjectStateSnapshot) -> void:
	_objects_current[object_id] = snapshot
	_dispatch_to_adapter(object_id, snapshot)
	object_state_updated.emit(snapshot)


func _record_step_frame(step_index: int) -> void:
	_step_index_latest = maxi(_step_index_latest, step_index)
	var frame := _objects_current.duplicate()
	if step_index < _step_history.size():
		_step_history[step_index] = frame
		return
	while _step_history.size() < step_index:
		_step_history.append(_objects_current.duplicate())
	_step_history.append(frame)


func _set_pip_target(object_id: StringName) -> void:
	var previous_id := _pip_object_id
	_pip_object_id = object_id
	var snapshot := get_state_snapshot(object_id)
	_dispatch_to_pip_observer(snapshot)
	if previous_id != object_id:
		pip_target_changed.emit(previous_id, snapshot)


func _dispatch_to_adapter(object_id: StringName, snapshot: ObjectStateSnapshot) -> void:
	if not _adapters_bound.has(object_id):
		return
	var adapter: Object = _adapters_bound[object_id]
	if not is_instance_valid(adapter):
		_adapters_bound.erase(object_id)
		return
	adapter.call(ADAPTER_METHOD, snapshot)


func _dispatch_to_pip_observer(snapshot: ObjectStateSnapshot) -> void:
	if _pip_observer == null:
		return
	if not is_instance_valid(_pip_observer):
		_pip_observer = null
		return
	_pip_observer.call(PIP_OBSERVER_METHOD, snapshot)


static func _format_initial_value(value: Variant) -> String:
	if value == null:
		return "none"
	return str(value)
