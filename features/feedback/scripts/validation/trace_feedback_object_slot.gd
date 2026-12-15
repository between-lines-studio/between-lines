class_name TraceFeedbackObjectSlot
extends Node3D

## Drop-in Node3D adapter that connects any office prop or future Blender .glb
## scene to TraceFeedbackCoordinator by `object_id`.
##
## Usage for future 3D assets:
## 1. Place a TraceFeedbackObjectSlot on or beside an office station and set
##    `object_id` to match the trace step's `object_id`.
## 2. Attach any .glb error lamp, outline mesh, or marker as a child (optionally
##    assigning `visual_root`).
## 3. Connect visual highlight/marker scripts to `feedback_visual_updated`.
## 4. Call `bind_to_coordinator(coordinator)` from the level or gameplay controller.

signal feedback_visual_updated(snapshot: TraceFeedbackSnapshot, is_flagged: bool)

@export var object_id: StringName = &""
@export var visual_root: Node3D

var _coordinator_bound: TraceFeedbackCoordinator = null
var _snapshot_latest: TraceFeedbackSnapshot = null
var _is_flagged: bool = false


func _exit_tree() -> void:
	unbind_from_coordinator()


func bind_to_coordinator(coordinator: TraceFeedbackCoordinator) -> bool:
	if coordinator == null or object_id == &"":
		return false

	if _coordinator_bound != null and _coordinator_bound != coordinator:
		unbind_from_coordinator()

	_coordinator_bound = coordinator
	return coordinator.bind_object_feedback_adapter(object_id, self)


func unbind_from_coordinator() -> void:
	if _coordinator_bound != null and object_id != &"":
		_coordinator_bound.unbind_object_feedback_adapter(object_id)
	_coordinator_bound = null


func apply_trace_feedback(snapshot: TraceFeedbackSnapshot) -> void:
	_snapshot_latest = snapshot
	_is_flagged = snapshot != null and snapshot.is_flagged_for_object(object_id)
	feedback_visual_updated.emit(snapshot, _is_flagged)


func is_object_flagged() -> bool:
	return _is_flagged


func get_last_feedback_snapshot() -> TraceFeedbackSnapshot:
	return _snapshot_latest
