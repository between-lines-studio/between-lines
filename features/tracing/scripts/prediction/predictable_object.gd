class_name PredictionObjectSlot
extends Node3D

## Drop-in Node3D adapter that connects any world prop or future Blender .glb
## scene to OutcomePredictionSession by `target_id` or `object_id`.
##
## Usage for future 3D assets:
## 1. Place a PredictionObjectSlot in the office scene and set `target_id`
##    (or `object_id` when bound via concept object ID).
## 2. Attach any .glb mesh instance as a child (optionally assigning `visual_root`).
## 3. Connect visual display/highlight scripts to `prediction_visual_updated`.
## 4. Call `bind_to_session(session)` from the level or puzzle controller.

signal prediction_visual_updated(target: PredictionTarget, entry: PredictionEntry, is_locked: bool)

@export var target_id: StringName = &""
@export var object_id: StringName = &""
@export var visual_root: Node3D

var _session_bound: OutcomePredictionSession = null
var _resolved_target_id: StringName = &""
var _target_latest: PredictionTarget = null
var _entry_latest: PredictionEntry = null
var _is_locked: bool = true


func _exit_tree() -> void:
	unbind_from_session()


func bind_to_session(session: OutcomePredictionSession) -> bool:
	if session == null:
		return false

	var resolved_id := _resolve_target_id(session)
	if resolved_id == &"":
		return false

	if _session_bound != null:
		unbind_from_session()

	if not session.bind_prediction_adapter(resolved_id, self):
		return false

	_session_bound = session
	_resolved_target_id = resolved_id
	return true


func unbind_from_session() -> void:
	if _session_bound != null and _resolved_target_id != &"":
		_session_bound.unbind_prediction_adapter(_resolved_target_id)
	_session_bound = null
	_resolved_target_id = &""


func submit_value(predicted_value: Variant) -> bool:
	if _session_bound == null or _resolved_target_id == &"":
		return false
	return _session_bound.record_prediction(_resolved_target_id, predicted_value)


func apply_prediction_state(
	target: PredictionTarget, entry: PredictionEntry, is_locked: bool
) -> void:
	_target_latest = target
	_entry_latest = entry
	_is_locked = is_locked
	prediction_visual_updated.emit(target, entry, is_locked)


func get_resolved_target_id() -> StringName:
	return _resolved_target_id


func get_last_target() -> PredictionTarget:
	return _target_latest


func get_last_entry() -> PredictionEntry:
	return _entry_latest


func is_prediction_locked() -> bool:
	return _is_locked


func _resolve_target_id(session: OutcomePredictionSession) -> StringName:
	if target_id != &"" and session.get_target(target_id) != null:
		return target_id
	if object_id != &"":
		return session.resolve_target_id_for_object(object_id)
	return &""
