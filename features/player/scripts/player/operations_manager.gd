class_name OperationsManager
extends Node3D

const WALK_ANIMATION := &"operations_manager_walk"
const IDLE_ANIMATION := &"operations_manager_idle"

@export_range(0.1, 5.0, 0.05) var walk_speed := 1.1
@export_range(0.1, 3.0, 0.05) var walk_animation_speed := 1.3
## How far the flat cutout turns toward its sideways heading. Below 90 so it never goes edge-on.
@export_range(0.0, 80.0, 1.0) var side_turn_degrees := 24.0
@export_range(1.0, 30.0, 0.5) var turn_speed := 12.0

var _far_z := -INF
var _near_z := INF
var _far_half_width := INF
var _near_half_width := INF
var _target_yaw := 0.0

@onready var _visual: Node3D = $Visual
@onready var _animation_player: AnimationPlayer = $Visual/AnimationPlayer


func _ready() -> void:
	# The GLB clips import as one-shots.
	for animation_name: StringName in [WALK_ANIMATION, IDLE_ANIMATION]:
		_animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	_animation_player.play(IDLE_ANIMATION)


func _process(delta: float) -> void:
	walk(_read_direction(), delta)


## Limits walking to a trapezoid of floor centered on x = 0, wider or narrower toward the camera.
func set_walk_area(
	far_z: float, near_z: float, far_half_width: float, near_half_width: float
) -> void:
	_far_z = far_z
	_near_z = near_z
	_far_half_width = far_half_width
	_near_half_width = near_half_width
	position = _clamp_to_walk_area(position)


## Direction x is screen right; direction y is toward the camera.
func walk(direction: Vector2, delta: float) -> void:
	var previous_position := position
	var step := direction.limit_length() * walk_speed * delta
	position = _clamp_to_walk_area(position + Vector3(step.x, 0.0, step.y))
	if not direction.is_zero_approx():
		_face(direction)
	_visual.rotation.y = lerp_angle(_visual.rotation.y, _target_yaw, 1.0 - exp(-turn_speed * delta))
	if position.is_equal_approx(previous_position):
		_animation_player.play(IDLE_ANIMATION)
	else:
		_animation_player.play(WALK_ANIMATION, -1.0, walk_animation_speed)


func _read_direction() -> Vector2:
	# WASD only: the arrow keys belong to menu focus navigation.
	return Vector2(
		_key_axis(KEY_A, KEY_D),
		_key_axis(KEY_W, KEY_S),
	)


func _key_axis(negative_key: Key, positive_key: Key) -> float:
	return (
		float(Input.is_physical_key_pressed(positive_key))
		- float(Input.is_physical_key_pressed(negative_key))
	)


func _face(direction: Vector2) -> void:
	var side_turn := signf(direction.x) * deg_to_rad(side_turn_degrees)
	_target_yaw = PI - side_turn if direction.y < 0.0 else side_turn


func _clamp_to_walk_area(target: Vector3) -> Vector3:
	target.z = clampf(target.z, _far_z, _near_z)
	if is_inf(_near_half_width):
		return target
	var half_width := remap(target.z, _far_z, _near_z, _far_half_width, _near_half_width)
	target.x = clampf(target.x, -half_width, half_width)
	return target
