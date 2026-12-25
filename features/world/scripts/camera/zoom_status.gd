class_name CameraZoomSnapshot
extends RefCounted

## Immutable snapshot of the world camera zoom state.
## Adapters (3D Camera3D rigs, HUD indicators, or headless tests) consume this
## value object so zoom rules stay decoupled from scene nodes.

enum ZoomMode {
	FOLLOW,
	OVERVIEW,
}

var zoom_mode: int = ZoomMode.FOLLOW
var distance_current: float = 11.5
var distance_target: float = 11.5
var distance_min: float = 5.5
var distance_max: float = 23.5


func _init(
	p_zoom_mode: int = ZoomMode.FOLLOW,
	p_distance_current: float = 11.5,
	p_distance_target: float = 11.5,
	p_distance_min: float = 5.5,
	p_distance_max: float = 23.5
) -> void:
	zoom_mode = p_zoom_mode
	distance_current = p_distance_current
	distance_target = p_distance_target
	distance_min = p_distance_min
	distance_max = p_distance_max


func get_zoom_ratio() -> float:
	var span := maxf(distance_max - distance_min, 0.0001)
	return clampf((distance_current - distance_min) / span, 0.0, 1.0)


func is_at_min_zoom() -> bool:
	return distance_target <= distance_min + 0.01


func is_at_max_zoom() -> bool:
	return distance_target >= distance_max - 0.01
