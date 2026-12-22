class_name WorldCameraZoomRig
extends Node3D

## Drop-in Node3D adapter that connects a Camera3D to WorldCameraZoomController.
##
## Usage for 3D office scenes:
## 1. Place a WorldCameraZoomRig in the scene and assign `camera` (Camera3D)
##    and optionally `follow_anchor` (player or room center).
## 2. Call `bind_to_controller(controller)` from the world/level script.
## 3. Set `enable_input_handling = true` if this rig should listen directly
##    for mouse wheel zoom and the `C` overview toggle key.

signal camera_zoom_applied(snapshot: CameraZoomSnapshot)

@export var camera: Camera3D
@export var camera_axis_direction: Vector3 = Vector3(0.0, 0.72, 0.69)
@export var follow_anchor: Node3D
@export var enable_input_handling: bool = false

var _controller_bound: WorldCameraZoomController = null
var _snapshot_latest: CameraZoomSnapshot = null


func _process(delta: float) -> void:
	if _controller_bound != null:
		_controller_bound.step_zoom(delta)


func _unhandled_input(event: InputEvent) -> void:
	if not enable_input_handling or _controller_bound == null:
		return
	if event is InputEventMouseButton and event.pressed:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_controller_bound.zoom_by_steps(-1.0)
			return
		if mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_controller_bound.zoom_by_steps(1.0)
			return
	if event is InputEventKey and event.pressed and not event.echo:
		var key_event := event as InputEventKey
		if key_event.keycode == KEY_C:
			_controller_bound.toggle_overview_mode()


func _exit_tree() -> void:
	unbind_from_controller()


func bind_to_controller(controller: WorldCameraZoomController) -> bool:
	if controller == null:
		return false
	if _controller_bound != null and _controller_bound != controller:
		unbind_from_controller()
	_controller_bound = controller
	return controller.bind_camera_adapter(self)


func unbind_from_controller() -> void:
	if _controller_bound != null:
		_controller_bound.unbind_camera_adapter()
	_controller_bound = null


func apply_camera_zoom_snapshot(snapshot: CameraZoomSnapshot) -> void:
	_snapshot_latest = snapshot
	if camera != null and is_instance_valid(camera):
		var axis := (
			camera_axis_direction.normalized()
			if camera_axis_direction.length_squared() > 0.0001
			else Vector3(0.0, 0.72, 0.69).normalized()
		)
		var anchor_position := _resolve_anchor_position(snapshot)
		camera.position = anchor_position + axis * snapshot.distance_current
	camera_zoom_applied.emit(snapshot)


func get_last_zoom_snapshot() -> CameraZoomSnapshot:
	return _snapshot_latest


func _resolve_anchor_position(snapshot: CameraZoomSnapshot) -> Vector3:
	if snapshot.zoom_mode == CameraZoomSnapshot.ZoomMode.INSPECT_OBJECT:
		return snapshot.focus_target_position
	if follow_anchor != null and is_instance_valid(follow_anchor):
		return follow_anchor.position
	return Vector3.ZERO
