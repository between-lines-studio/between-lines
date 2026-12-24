class_name WorldCameraZoomController
extends RefCounted

## Owns camera zoom distances, mode transitions (FOLLOW, OVERVIEW), smooth
## interpolation, and dynamic camera-adapter dispatch.
##
## Seam contract for camera adapters:
## Any Object implementing `apply_camera_zoom_snapshot(snapshot: CameraZoomSnapshot)`
## can bind via `bind_camera_adapter()`. Binding pushes the current snapshot
## immediately so late-loaded 3D cameras stay synchronized.

signal zoom_snapshot_changed(snapshot: CameraZoomSnapshot)
signal zoom_mode_changed(previous_mode: int, current_mode: int)

const ADAPTER_METHOD := &"apply_camera_zoom_snapshot"
const DEFAULT_DISTANCE_MIN := 5.5
const DEFAULT_DISTANCE_FOLLOW := 11.5
const DEFAULT_DISTANCE_OVERVIEW := 23.5
const DEFAULT_ZOOM_STEP := 1.5
const DEFAULT_SMOOTH_SPEED := 8.0
const SNAP_EPSILON := 0.005

var _distance_min: float = DEFAULT_DISTANCE_MIN
var _distance_max: float = DEFAULT_DISTANCE_OVERVIEW
var _distance_follow_default: float = DEFAULT_DISTANCE_FOLLOW
var _distance_follow: float = DEFAULT_DISTANCE_FOLLOW
var _distance_overview: float = DEFAULT_DISTANCE_OVERVIEW
var _zoom_step: float = DEFAULT_ZOOM_STEP
var _smooth_speed: float = DEFAULT_SMOOTH_SPEED

var _zoom_mode: int = CameraZoomSnapshot.ZoomMode.FOLLOW
var _distance_current: float = DEFAULT_DISTANCE_FOLLOW
var _distance_target: float = DEFAULT_DISTANCE_FOLLOW

var _adapter_bound: Object = null


func _init(
	p_distance_min: float = DEFAULT_DISTANCE_MIN,
	p_distance_max: float = DEFAULT_DISTANCE_OVERVIEW,
	p_distance_follow: float = DEFAULT_DISTANCE_FOLLOW,
	p_zoom_step: float = DEFAULT_ZOOM_STEP,
	p_smooth_speed: float = DEFAULT_SMOOTH_SPEED
) -> void:
	_distance_min = maxf(p_distance_min, 0.5)
	_distance_max = maxf(p_distance_max, _distance_min + 0.5)
	_distance_overview = _distance_max
	_distance_follow_default = clampf(p_distance_follow, _distance_min, _distance_max)
	_distance_follow = _distance_follow_default
	_zoom_step = maxf(p_zoom_step, 0.1)
	_smooth_speed = maxf(p_smooth_speed, 0.1)
	_distance_current = _distance_follow
	_distance_target = _distance_follow


func get_zoom_snapshot() -> CameraZoomSnapshot:
	return CameraZoomSnapshot.new(
		_zoom_mode, _distance_current, _distance_target, _distance_min, _distance_max
	)


func zoom_by_steps(step_delta: float) -> CameraZoomSnapshot:
	if absf(step_delta) <= 0.0001:
		return get_zoom_snapshot()

	var previous_mode := _zoom_mode
	var base_distance := (
		_distance_follow if _zoom_mode == CameraZoomSnapshot.ZoomMode.FOLLOW else _distance_target
	)
	var next_distance := clampf(
		base_distance + step_delta * _zoom_step, _distance_min, _distance_max
	)

	# Reaching max zoom-out automatically enters OVERVIEW while keeping a usable
	# follow distance so pressing C zooms back into FOLLOW.
	if next_distance >= _distance_overview - SNAP_EPSILON:
		if _distance_follow >= _distance_overview - _zoom_step:
			_distance_follow = _distance_follow_default
		_zoom_mode = CameraZoomSnapshot.ZoomMode.OVERVIEW
		_distance_target = _distance_overview
		return _publish_snapshot(previous_mode)

	_distance_follow = next_distance
	_zoom_mode = CameraZoomSnapshot.ZoomMode.FOLLOW
	_distance_target = _distance_follow
	return _publish_snapshot(previous_mode)


func set_follow_distance(distance: float) -> CameraZoomSnapshot:
	var previous_mode := _zoom_mode
	var clamped := clampf(distance, _distance_min, _distance_max)
	if clamped >= _distance_overview - SNAP_EPSILON:
		if _distance_follow >= _distance_overview - _zoom_step:
			_distance_follow = _distance_follow_default
		_zoom_mode = CameraZoomSnapshot.ZoomMode.OVERVIEW
		_distance_target = _distance_overview
		return _publish_snapshot(previous_mode)
	_distance_follow = clamped
	if _zoom_mode == CameraZoomSnapshot.ZoomMode.FOLLOW:
		_distance_target = _distance_follow
	return _publish_snapshot(previous_mode)


func toggle_overview_mode() -> CameraZoomSnapshot:
	var is_overview := _zoom_mode == CameraZoomSnapshot.ZoomMode.OVERVIEW
	return set_overview_mode(not is_overview)


func set_overview_mode(enabled: bool) -> CameraZoomSnapshot:
	var previous_mode := _zoom_mode
	if enabled:
		_zoom_mode = CameraZoomSnapshot.ZoomMode.OVERVIEW
		_distance_target = _distance_overview
		return _publish_snapshot(previous_mode)

	if _zoom_mode != CameraZoomSnapshot.ZoomMode.OVERVIEW:
		return get_zoom_snapshot()

	if _distance_follow >= _distance_overview - SNAP_EPSILON:
		_distance_follow = _distance_follow_default
	_zoom_mode = CameraZoomSnapshot.ZoomMode.FOLLOW
	_distance_target = _distance_follow
	return _publish_snapshot(previous_mode)


func step_zoom(delta: float) -> CameraZoomSnapshot:
	if delta <= 0.0:
		return get_zoom_snapshot()

	var diff := absf(_distance_target - _distance_current)
	if diff <= SNAP_EPSILON:
		if _distance_current != _distance_target:
			_distance_current = _distance_target
			return _publish_snapshot(_zoom_mode)
		return get_zoom_snapshot()

	var weight := clampf(1.0 - exp(-_smooth_speed * delta), 0.0, 1.0)
	_distance_current = lerpf(_distance_current, _distance_target, weight)
	if absf(_distance_target - _distance_current) <= SNAP_EPSILON:
		_distance_current = _distance_target
	return _publish_snapshot(_zoom_mode)


func snap_to_target() -> CameraZoomSnapshot:
	if _distance_current == _distance_target:
		return get_zoom_snapshot()
	_distance_current = _distance_target
	return _publish_snapshot(_zoom_mode)


func bind_camera_adapter(adapter: Object) -> bool:
	if adapter == null or not adapter.has_method(ADAPTER_METHOD):
		return false
	_adapter_bound = adapter
	_dispatch_to_adapter(get_zoom_snapshot())
	return true


func unbind_camera_adapter() -> void:
	_adapter_bound = null


func _publish_snapshot(previous_mode: int) -> CameraZoomSnapshot:
	var snapshot := get_zoom_snapshot()
	if previous_mode != _zoom_mode:
		zoom_mode_changed.emit(previous_mode, _zoom_mode)
	_dispatch_to_adapter(snapshot)
	zoom_snapshot_changed.emit(snapshot)
	return snapshot


func _dispatch_to_adapter(snapshot: CameraZoomSnapshot) -> void:
	if _adapter_bound == null:
		return
	if not is_instance_valid(_adapter_bound):
		_adapter_bound = null
		return
	_adapter_bound.call(ADAPTER_METHOD, snapshot)
