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
@export var clamp_to_room_bounds: bool = false
@export var room_center: Vector3 = Vector3.ZERO
@export var room_half_extents: Vector2 = Vector2(7.5, 5.2)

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
	var anchor := Vector3.ZERO
	if snapshot.zoom_mode == CameraZoomSnapshot.ZoomMode.INSPECT_OBJECT:
		anchor = snapshot.focus_target_position
	elif snapshot.zoom_mode == CameraZoomSnapshot.ZoomMode.OVERVIEW and not clamp_to_room_bounds:
		anchor = room_center
	elif follow_anchor != null and is_instance_valid(follow_anchor):
		anchor = follow_anchor.position
	if clamp_to_room_bounds:
		return _clamp_anchor_to_room(anchor, snapshot)
	return anchor


func _clamp_anchor_to_room(anchor: Vector3, snapshot: CameraZoomSnapshot) -> Vector3:
	var fov_degrees := camera.fov if camera != null and is_instance_valid(camera) else 40.0
	var aspect := 16.0 / 9.0
	var viewport := get_viewport()
	if viewport != null:
		var vp_size := viewport.get_visible_rect().size
		if vp_size.y > 1.0:
			aspect = vp_size.x / vp_size.y
	var min_visible_half_z := snapshot.distance_min * tan(deg_to_rad(fov_degrees) * 0.5)
	var min_visible_half_x := min_visible_half_z * aspect
	var max_offset_x := maxf(room_half_extents.x - min_visible_half_x, 0.0)
	var max_offset_z := maxf(room_half_extents.y - min_visible_half_z, 0.0)
	var closest_anchor := Vector3(
		clampf(anchor.x, room_center.x - max_offset_x, room_center.x + max_offset_x),
		anchor.y,
		clampf(anchor.z, room_center.z - max_offset_z, room_center.z + max_offset_z)
	)
	var overview_anchor := Vector3(room_center.x, anchor.y, room_center.z)
	return closest_anchor.lerp(overview_anchor, snapshot.get_zoom_ratio())
