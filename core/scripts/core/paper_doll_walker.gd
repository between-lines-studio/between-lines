class_name PaperDollWalker
extends Node3D

## Shared movement for the flat paper-doll characters built by the art pipeline
## (kept outside this repository). Every character .glb has the same rig and the
## same stepped "walk" and "idle" clips, so the player and the coworkers share
## this code and differ only in who decides where to walk. A subclass scene needs the
## character .glb instanced as a child named "Visual" (with its AnimationPlayer).

const WALK_ANIMATION := &"walk"
const IDLE_ANIMATION := &"idle"

@export_range(0.1, 5.0, 0.05) var walk_speed := 1.1
@export_range(0.1, 3.0, 0.05) var walk_animation_speed := 1.3
## How far the flat cutout turns toward its sideways heading. Below 90 so it never goes edge-on.
@export_range(0.0, 80.0, 1.0) var side_turn_degrees := 24.0
@export_range(1.0, 30.0, 0.5) var turn_speed := 12.0
## Closest this character lets another character's feet come to its own, in metres.
@export_range(0.0, 1.0, 0.01) var personal_space := 0.4
## Turn back toward the camera when standing still.
@export var face_camera_when_idle := false
## When true, walking checks 3D physics bodies (StaticBody3D furniture/props) and slides along them.
@export var collide_with_world_obstacles := false
@export_range(0.1, 1.0, 0.02) var collision_radius := 0.32
@export_range(0.5, 2.5, 0.05) var collision_height := 1.1
@export_range(0.05, 0.5, 0.01) var collision_floor_clearance := 0.15

var _far_z := -INF
var _near_z := INF
var _far_half_width := INF
var _near_half_width := INF
var _target_yaw := 0.0
var _others: Array[PaperDollWalker] = []
var _reduced_motion := false
var _holding_rest_pose := false
## False until _ready finds the walk and idle clips.
var _animated := false
var _obstacle_shape: CylinderShape3D = null

@onready var _visual: Node3D = $Visual
@onready var _animation_player: AnimationPlayer = $Visual/AnimationPlayer


func _ready() -> void:
	# The GLB clips import as one-shots.
	for animation_name: StringName in [WALK_ANIMATION, IDLE_ANIMATION]:
		if not _animation_player.has_animation(animation_name):
			push_error(
				(
					"%s: Visual has no '%s' clip; re-export the character with that clip"
					% [name, animation_name]
				)
			)
			set_process(false)
			return
		_animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	_animated = true
	_animation_player.play(IDLE_ANIMATION)
	set_reduced_motion(_reduced_motion)
	# Tests and previews run without the autoload; the figure then follows only
	# set_reduced_motion().
	var settings := get_node_or_null(^"/root/UserSettings")
	if settings != null:
		_follow_user_settings(settings)


## With reduced motion the figure holds its rest pose instead of looping the idle clip and
## finishes any turn in progress at once. Walking that the player starts still animates.
## Safe to call before the node is ready; it then applies on ready.
func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	if not _animated:
		return
	if enabled:
		if face_camera_when_idle:
			_target_yaw = 0.0
		_visual.rotation.y = _target_yaw
		_hold_rest_pose()
	elif _holding_rest_pose:
		_holding_rest_pose = false
		_animation_player.play(IDLE_ANIMATION)


func is_reduced_motion() -> bool:
	return _reduced_motion


## Limits walking to a trapezoid of floor centered on x = 0, wider or narrower toward the camera.
func set_walk_area(
	far_z: float, near_z: float, far_half_width: float, near_half_width: float
) -> void:
	_far_z = far_z
	_near_z = near_z
	_far_half_width = far_half_width
	_near_half_width = near_half_width
	position = _clamp_to_walk_area(position)


## Characters this one keeps its personal space from. It is ignored if listed.
func set_other_characters(others: Array[PaperDollWalker]) -> void:
	_others = others.filter(func(other: PaperDollWalker) -> bool: return other != self)


## Direction x is screen right; direction y is toward the camera.
func walk(direction: Vector2, delta: float) -> void:
	var previous_position := position
	var step := direction.limit_length() * walk_speed * delta
	# Only the character that is walking steps around others; standing ones hold their ground.
	if not step.is_zero_approx():
		var candidate := _clamp_to_walk_area(_keep_clear(position + Vector3(step.x, 0.0, step.y)))
		if collide_with_world_obstacles:
			candidate = _resolve_world_collision(position, candidate)
		# Clamping to the floor edge can undo the side-step, so check the final spot again.
		if not _crowds_someone(candidate):
			position = candidate
	if not direction.is_zero_approx():
		_face(direction)
	elif face_camera_when_idle:
		_target_yaw = 0.0
	_visual.rotation.y = lerp_angle(_visual.rotation.y, _target_yaw, 1.0 - exp(-turn_speed * delta))
	if not position.is_equal_approx(previous_position):
		_holding_rest_pose = false
		_animation_player.play(WALK_ANIMATION, -1.0, walk_animation_speed)
	elif _reduced_motion:
		_hold_rest_pose()
	else:
		_animation_player.play(IDLE_ANIMATION)


## Follows the reduce_motion setting of a UserSettings node, now and whenever it changes.
func _follow_user_settings(settings: Node) -> void:
	var enabled: bool = settings.get(&"reduce_motion")
	set_reduced_motion(enabled)
	settings.connect(&"setting_changed", _on_setting_changed.bind(settings))


func _on_setting_changed(key: StringName, settings: Node) -> void:
	if key == &"reduce_motion":
		var enabled: bool = settings.get(&"reduce_motion")
		set_reduced_motion(enabled)


## The first frame of the idle clip, paused.
func _hold_rest_pose() -> void:
	if _holding_rest_pose:
		return
	_holding_rest_pose = true
	_animation_player.play(IDLE_ANIMATION)
	_animation_player.seek(0.0, true)
	_animation_player.pause()


func _face(direction: Vector2) -> void:
	var side_turn := signf(direction.x) * deg_to_rad(side_turn_degrees)
	_target_yaw = PI - side_turn if direction.y < 0.0 else side_turn


func _keep_clear(target: Vector3) -> Vector3:
	for other: PaperDollWalker in _others:
		var gap := maxf(personal_space, other.personal_space)
		var offset := Vector2(target.x - other.position.x, target.z - other.position.z)
		if offset.length() >= gap:
			continue
		if offset.is_zero_approx():
			offset = Vector2.RIGHT
		var pushed := Vector2(other.position.x, other.position.z) + offset.normalized() * gap
		target.x = pushed.x
		target.z = pushed.y
	return target


## True if moving to target would end inside someone's personal space, closer than now.
func _crowds_someone(target: Vector3) -> bool:
	for other: PaperDollWalker in _others:
		var gap := maxf(personal_space, other.personal_space)
		var other_feet := Vector2(other.position.x, other.position.z)
		var new_distance := Vector2(target.x, target.z).distance_to(other_feet)
		var old_distance := Vector2(position.x, position.z).distance_to(other_feet)
		if new_distance < gap - 0.001 and new_distance < old_distance:
			return true
	return false


func _clamp_to_walk_area(target: Vector3) -> Vector3:
	target.z = clampf(target.z, _far_z, _near_z)
	if is_inf(_near_half_width):
		return target
	var half_width := remap(target.z, _far_z, _near_z, _far_half_width, _near_half_width)
	target.x = clampf(target.x, -half_width, half_width)
	return target


func _resolve_world_collision(current_pos: Vector3, desired_pos: Vector3) -> Vector3:
	if not _hits_world_obstacle(desired_pos):
		return desired_pos

	var slide_x := Vector3(desired_pos.x, current_pos.y, current_pos.z)
	if not is_equal_approx(slide_x.x, current_pos.x) and not _hits_world_obstacle(slide_x):
		return slide_x

	var slide_z := Vector3(current_pos.x, current_pos.y, desired_pos.z)
	if not is_equal_approx(slide_z.z, current_pos.z) and not _hits_world_obstacle(slide_z):
		return slide_z

	return current_pos


func _hits_world_obstacle(local_pos: Vector3) -> bool:
	var world_3d := get_world_3d()
	if world_3d == null:
		return false
	if _obstacle_shape == null:
		_obstacle_shape = CylinderShape3D.new()
	_obstacle_shape.radius = collision_radius
	_obstacle_shape.height = collision_height

	var world_pos := local_pos
	var parent_node := get_parent()
	if parent_node is Node3D:
		world_pos = (parent_node as Node3D).to_global(local_pos)

	var center_y := collision_floor_clearance + collision_height * 0.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _obstacle_shape
	query.transform = Transform3D(Basis.IDENTITY, world_pos + Vector3(0.0, center_y, 0.0))
	query.collide_with_bodies = true
	query.collide_with_areas = false

	return not world_3d.direct_space_state.intersect_shape(query, 1).is_empty()
