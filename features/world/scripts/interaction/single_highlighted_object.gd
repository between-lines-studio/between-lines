class_name WorldInteractionRegistry
extends RefCounted

## Owns registration, single-focus tracking, execution locking, and dynamic
## visual-adapter dispatch for interactable world objects.
##
## Seam contract for visual adapters:
## Any Object implementing `apply_indicator_snapshot(snapshot: InteractionIndicatorSnapshot)`
## can bind to an `object_id` via `bind_indicator_adapter()`. Binding pushes
## the current snapshot immediately so late-loaded 3D assets stay synchronized.

signal object_registered(snapshot: InteractionIndicatorSnapshot)
signal object_unregistered(object_id: StringName)
signal indicator_state_changed(snapshot: InteractionIndicatorSnapshot)
signal focus_changed(previous_object_id: StringName, current_snapshot: InteractionIndicatorSnapshot)
signal interaction_triggered(snapshot: InteractionIndicatorSnapshot)
signal interaction_blocked(snapshot: InteractionIndicatorSnapshot, reason: String)

const ADAPTER_METHOD := &"apply_indicator_snapshot"
const DEFAULT_EXECUTION_LOCK_REASON := "Execution in progress"
const DEFAULT_IN_USE_REASON := "Object is currently in use"
const DEFAULT_LOCKED_REASON := "Object is locked"

var _objects_registered: Dictionary = {}
var _adapters_bound: Dictionary = {}
var _object_focused_id: StringName = &""
var _execution_lock_active: bool = false
var _execution_lock_reason: String = ""
var _states_before_execution_lock: Dictionary = {}


func register_object(
	object_id: StringName,
	object_label: String,
	prompt_action_verb: String = "Interact",
	prompt_input_hint: String = "E"
) -> bool:
	if object_id == &"" or _objects_registered.has(object_id):
		return false

	var initial_state := InteractionIndicatorSnapshot.IndicatorState.IDLE
	var initial_lock_reason := ""
	if _execution_lock_active:
		_states_before_execution_lock[object_id] = initial_state
		initial_state = InteractionIndicatorSnapshot.IndicatorState.LOCKED
		initial_lock_reason = _execution_lock_reason

	var snapshot := InteractionIndicatorSnapshot.new(
		object_id,
		object_label,
		prompt_action_verb,
		prompt_input_hint,
		initial_state,
		initial_lock_reason
	)
	_objects_registered[object_id] = snapshot
	object_registered.emit(snapshot)
	return true


func unregister_object(object_id: StringName) -> bool:
	if not _objects_registered.has(object_id):
		return false

	if _object_focused_id == object_id:
		_object_focused_id = &""
		focus_changed.emit(object_id, null)

	_objects_registered.erase(object_id)
	_adapters_bound.erase(object_id)
	_states_before_execution_lock.erase(object_id)
	object_unregistered.emit(object_id)
	return true


func has_object(object_id: StringName) -> bool:
	return _objects_registered.has(object_id)


func get_object_ids() -> Array[StringName]:
	var object_ids: Array[StringName] = []
	for key in _objects_registered.keys():
		object_ids.append(key as StringName)
	return object_ids


func get_indicator_snapshot(object_id: StringName) -> InteractionIndicatorSnapshot:
	if not _objects_registered.has(object_id):
		return null
	return _objects_registered[object_id] as InteractionIndicatorSnapshot


func get_focused_object_id() -> StringName:
	return _object_focused_id


func focus_object(object_id: StringName) -> bool:
	if not _objects_registered.has(object_id):
		return false
	if _object_focused_id == object_id:
		return true

	var previous_object_id := _object_focused_id
	_restore_previous_focus_if_focused(previous_object_id)

	_object_focused_id = object_id
	var target_snapshot := get_indicator_snapshot(object_id)
	if target_snapshot.indicator_state == InteractionIndicatorSnapshot.IndicatorState.IDLE:
		target_snapshot = _apply_state_change(
			object_id, InteractionIndicatorSnapshot.IndicatorState.FOCUSED, ""
		)

	focus_changed.emit(previous_object_id, target_snapshot)
	return true


func clear_focus() -> void:
	if _object_focused_id == &"":
		return
	var previous_object_id := _object_focused_id
	_object_focused_id = &""
	_restore_previous_focus_if_focused(previous_object_id)
	focus_changed.emit(previous_object_id, null)


func select_focused_object() -> InteractionIndicatorSnapshot:
	if _object_focused_id == &"":
		return null

	var snapshot := get_indicator_snapshot(_object_focused_id)
	if snapshot == null:
		return null

	if snapshot.indicator_state == InteractionIndicatorSnapshot.IndicatorState.LOCKED:
		var reason := (
			snapshot.lock_reason if not snapshot.lock_reason.is_empty() else DEFAULT_LOCKED_REASON
		)
		interaction_blocked.emit(snapshot, reason)
		return snapshot

	if snapshot.indicator_state == InteractionIndicatorSnapshot.IndicatorState.IN_USE:
		interaction_blocked.emit(snapshot, DEFAULT_IN_USE_REASON)
		return snapshot

	var selected_snapshot := _apply_state_change(
		_object_focused_id, InteractionIndicatorSnapshot.IndicatorState.SELECTED, ""
	)
	interaction_triggered.emit(selected_snapshot)
	return selected_snapshot


func set_object_state(object_id: StringName, state: int, lock_reason: String = "") -> bool:
	if not _objects_registered.has(object_id):
		return false
	if not InteractionIndicatorSnapshot.is_valid_state(state):
		return false

	_apply_state_change(object_id, state, lock_reason)
	return true


func set_execution_lock(
	is_locked: bool, lock_reason: String = DEFAULT_EXECUTION_LOCK_REASON
) -> void:
	if is_locked:
		_enable_execution_lock(lock_reason)
		return
	_disable_execution_lock()


func bind_indicator_adapter(object_id: StringName, adapter: Object) -> bool:
	if not _objects_registered.has(object_id):
		return false
	if adapter == null or not adapter.has_method(ADAPTER_METHOD):
		return false

	_adapters_bound[object_id] = adapter
	_dispatch_to_adapter(object_id, get_indicator_snapshot(object_id))
	return true


func unbind_indicator_adapter(object_id: StringName) -> void:
	_adapters_bound.erase(object_id)


func _restore_previous_focus_if_focused(previous_object_id: StringName) -> void:
	if previous_object_id == &"" or not _objects_registered.has(previous_object_id):
		return
	var previous_snapshot := get_indicator_snapshot(previous_object_id)
	if (
		previous_snapshot.indicator_state == InteractionIndicatorSnapshot.IndicatorState.FOCUSED
		or previous_snapshot.indicator_state == InteractionIndicatorSnapshot.IndicatorState.SELECTED
	):
		_apply_state_change(previous_object_id, InteractionIndicatorSnapshot.IndicatorState.IDLE)


func _enable_execution_lock(lock_reason: String) -> void:
	var reason := lock_reason if not lock_reason.is_empty() else DEFAULT_EXECUTION_LOCK_REASON
	if _execution_lock_active and _execution_lock_reason == reason:
		return

	_execution_lock_active = true
	_execution_lock_reason = reason
	for key in _objects_registered.keys():
		var object_id := key as StringName
		var snapshot := get_indicator_snapshot(object_id)
		# Objects already individually locked before execution keep their own lock.
		if snapshot.indicator_state == InteractionIndicatorSnapshot.IndicatorState.LOCKED:
			continue
		_states_before_execution_lock[object_id] = snapshot.indicator_state
		_apply_state_change(object_id, InteractionIndicatorSnapshot.IndicatorState.LOCKED, reason)


func _disable_execution_lock() -> void:
	if not _execution_lock_active:
		return

	_execution_lock_active = false
	_execution_lock_reason = ""
	var saved_states := _states_before_execution_lock.duplicate()
	_states_before_execution_lock.clear()

	for key in saved_states.keys():
		var object_id := key as StringName
		if not _objects_registered.has(object_id):
			continue
		var prior_state: int = int(saved_states[object_id])
		if (
			object_id == _object_focused_id
			and prior_state == InteractionIndicatorSnapshot.IndicatorState.IDLE
		):
			prior_state = InteractionIndicatorSnapshot.IndicatorState.FOCUSED
		_apply_state_change(object_id, prior_state, "")


func _apply_state_change(
	object_id: StringName, next_state: int, next_lock_reason: String = ""
) -> InteractionIndicatorSnapshot:
	var current_snapshot := get_indicator_snapshot(object_id)
	var updated_snapshot := current_snapshot.duplicate_with_state(next_state, next_lock_reason)
	_objects_registered[object_id] = updated_snapshot
	_dispatch_to_adapter(object_id, updated_snapshot)
	indicator_state_changed.emit(updated_snapshot)
	return updated_snapshot


func _dispatch_to_adapter(object_id: StringName, snapshot: InteractionIndicatorSnapshot) -> void:
	if not _adapters_bound.has(object_id):
		return
	var adapter: Object = _adapters_bound[object_id]
	if not is_instance_valid(adapter):
		_adapters_bound.erase(object_id)
		return
	adapter.call(ADAPTER_METHOD, snapshot)
