class_name ExecutionReplaySlot
extends Node3D

## Drop-in Node3D adapter that binds a world object or future Blender .glb
## scene to ExecutionReplayController by `object_id`.
##
## Usage for future 3D assets:
## 1. Place an ExecutionReplaySlot in the office scene and set `object_id`.
## 2. Attach any .glb mesh instance as a child (optionally assigning `visual_root`).
## 3. Connect visual state / PIP animation scripts to `replay_step_visual_updated`.
## 4. Call `bind_to_controller(controller)` from the level or replay coordinator.

signal replay_step_visual_updated(
	step: ExecutionReplayStep, object_state: Variant, is_active_object: bool
)

@export var object_id: StringName = &""
@export var visual_root: Node3D

var _controller_bound: ExecutionReplayController = null
var _step_latest: ExecutionReplayStep = null
var _object_state_latest: Variant = null
var _is_active_latest: bool = false


func _exit_tree() -> void:
	unbind_from_controller()


func bind_to_controller(controller: ExecutionReplayController) -> bool:
	if controller == null or object_id == &"":
		return false

	if _controller_bound != null and _controller_bound != controller:
		unbind_from_controller()

	_controller_bound = controller
	return controller.bind_visual_adapter(object_id, self)


func unbind_from_controller() -> void:
	if _controller_bound != null and object_id != &"":
		_controller_bound.unbind_visual_adapter(object_id)
	_controller_bound = null


func apply_replay_step(step: ExecutionReplayStep) -> void:
	if step == null:
		return

	_step_latest = step
	_is_active_latest = step.active_object_id == object_id
	if step.has_object_state(object_id):
		_object_state_latest = step.get_object_state(object_id)

	replay_step_visual_updated.emit(step, _object_state_latest, _is_active_latest)


func get_last_replay_step() -> ExecutionReplayStep:
	return _step_latest


func get_last_object_state() -> Variant:
	return _object_state_latest


func is_active_in_last_step() -> bool:
	return _is_active_latest
