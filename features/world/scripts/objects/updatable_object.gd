class_name ObjectStateVisualSlot
extends Node3D

## Drop-in Node3D adapter that connects any office prop or future Blender .glb
## scene to ObjectStateVisualizer by `object_id`.
##
## Usage for future 3D assets:
## 1. Place an ObjectStateVisualSlot in the office scene and set `object_id`,
##    `concept_key`, and `object_label`.
## 2. Attach any .glb mesh instance as a child (optionally assigning `visual_root`).
## 3. Optionally assign `pip_camera_anchor` to frame this object in a PIP camera.
## 4. Connect visual state/material/label scripts to `state_visual_updated`.
## 5. Call `bind_to_visualizer(visualizer)` from the level or tracing controller.

signal state_visual_updated(snapshot: ObjectStateSnapshot)

@export var object_id: StringName = &""
@export var concept_key: StringName = &""
@export var object_label: String = ""
@export var initial_value_text: String = ""
@export var visual_root: Node3D
@export var pip_camera_anchor: Node3D

var _visualizer_bound: ObjectStateVisualizer = null
var _snapshot_latest: ObjectStateSnapshot = null


func _exit_tree() -> void:
	unbind_from_visualizer()


func bind_to_visualizer(visualizer: ObjectStateVisualizer) -> bool:
	if visualizer == null or object_id == &"":
		return false

	if _visualizer_bound != null and _visualizer_bound != visualizer:
		unbind_from_visualizer()

	if not visualizer.has_object(object_id):
		var label_resolved := object_label if not object_label.is_empty() else String(object_id)
		var registered := visualizer.register_object(
			object_id, label_resolved, concept_key, initial_value_text, initial_value_text
		)
		if not registered:
			return false

	_visualizer_bound = visualizer
	return visualizer.bind_visual_adapter(object_id, self)


func unbind_from_visualizer() -> void:
	if _visualizer_bound != null and object_id != &"":
		_visualizer_bound.unbind_visual_adapter(object_id)
	_visualizer_bound = null


func apply_object_state_snapshot(snapshot: ObjectStateSnapshot) -> void:
	_snapshot_latest = snapshot
	state_visual_updated.emit(snapshot)


func get_last_state_snapshot() -> ObjectStateSnapshot:
	return _snapshot_latest


func get_pip_focus_transform() -> Transform3D:
	if pip_camera_anchor != null:
		return (
			pip_camera_anchor.global_transform
			if pip_camera_anchor.is_inside_tree()
			else pip_camera_anchor.transform
		)
	return global_transform if is_inside_tree() else transform
