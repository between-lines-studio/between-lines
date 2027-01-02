class_name PaperDollWalker
extends Node3D

## Shared movement for the flat paper-doll characters built by the art pipeline
## (kept outside this repository). Every character .glb has the same rig and the
## same stepped "walk" and "idle" clips, so the player and the coworkers share
## this code and differ only in who decides where to walk. A subclass scene needs the
## character .glb instanced as a child named "Visual" (with its AnimationPlayer).

const WALK_ANIMATION := &"walk"
const IDLE_ANIMATION := &"idle"
const WALKER_GROUP := &"paper_doll_walkers"
const SEATED_LEG_DEGREES := 80.0
const TYPING_ARM_DEGREES := 78.0
const TYPING_TAP_DEGREES := 13.0
const TYPING_TAPS_PER_SECOND := 4.0
## Seconds of typing at the start of each idle loop; the hands rest for what is left.
const TYPING_BURST := 1.5

@export_range(0.1, 5.0, 0.05) var walk_speed := 1.1
@export_range(0.1, 3.0, 0.05) var walk_animation_speed := 1.3
## How far the flat cutout turns toward its sideways heading. Below 90 so it never goes edge-on.
@export_range(0.0, 80.0, 1.0) var side_turn_degrees := 24.0
## Face the actual heading instead of side_turn_degrees; for modelled 3D figures, not flat cards.
@export var turn_to_heading := false
@export_range(1.0, 30.0, 0.5) var turn_speed := 12.0
## Closest this character lets another character's feet come to its own, in metres
## at scale 1; it grows with the character.
@export_range(0.0, 1.0, 0.01) var personal_space := 0.4
## Turn back toward the camera when standing still.
@export var face_camera_when_idle := false
@export var collide_with_world := false
## Sits on its spot, legs forward, instead of standing. The rig has no knees, so seat it
## behind a desk that hides the legs. Set before the character enters the scene.
@export var seated := false
## Types on a computer in front of it while standing still or seated. Can be switched at any time.
@export var using_computer := false
@export_range(0.05, 1.0, 0.01) var body_radius := 0.22
@export_flags_3d_physics var collision_mask := 1

var _query: PhysicsShapeQueryParameters3D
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

@onready var _visual: Node3D = $Visual
@onready var _animation_player: AnimationPlayer = $Visual/AnimationPlayer


func _ready() -> void:
	add_to_group(WALKER_GROUP)
	CardboardThickness.thicken_visual(_visual)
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
	_animation_player.mixer_applied.connect(_pose_activity)
	if seated:
		for shadow_name: String in ["*_contact_shadow", "ContactShadow"]:
			for shadow: Node3D in _visual.find_children(shadow_name):
				shadow.hide()
	_animation_player.play(IDLE_ANIMATION)
	set_reduced_motion(_reduced_motion)
	# Tests and previews run without the autoload; the figure then follows only
	# set_reduced_motion().
	var settings := get_node_or_null(^"/root/UserSettings")
	if settings != null:
		_follow_user_settings(settings)
	if collide_with_world:
		var shape := SphereShape3D.new()
		shape.radius = body_radius
		_query = PhysicsShapeQueryParameters3D.new()
		_query.shape = shape
		_query.collision_mask = collision_mask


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


## Limits who this one keeps its personal space from; without it, everyone in the same world.
## It is ignored if listed.
func set_other_characters(others: Array[PaperDollWalker]) -> void:
	_others = others.filter(func(other: PaperDollWalker) -> bool: return other != self)


## Direction x is screen right; direction y is toward the camera.
func walk(direction: Vector2, delta: float) -> void:
	var previous_position := position
	var step := direction.limit_length() * walk_speed * delta
	# Only the character that is walking steps around others; standing ones hold their ground.
	if not step.is_zero_approx():
		var target := _keep_clear(position + Vector3(step.x, 0.0, step.y))
		var candidate: Vector3
		if collide_with_world:
			candidate = _sweep(position, target - position)
		else:
			candidate = _clamp_to_walk_area(target)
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
	if turn_to_heading:
		# The front faces +Z, so toward the camera (+y) is 0 and away is PI.
		_target_yaw = atan2(direction.x, direction.y)
		return
	var side_turn := signf(direction.x) * deg_to_rad(side_turn_degrees)
	_target_yaw = PI - side_turn if direction.y < 0.0 else side_turn


## The clips pose every part each frame, so sitting and typing go on top after each of them.
func _pose_activity() -> void:
	if _animation_player.current_animation == WALK_ANIMATION:
		return
	if seated:
		_turn_part("leg_l", -SEATED_LEG_DEGREES)
		_turn_part("leg_r", -SEATED_LEG_DEGREES)
	if using_computer:
		var time := TYPING_BURST
		if _animation_player.current_animation == IDLE_ANIMATION:
			time = minf(_animation_player.current_animation_position, TYPING_BURST)
		# The hands take turns, and every burst starts and ends with both on the keys.
		var beat := sin(time * TYPING_TAPS_PER_SECOND * PI)
		_turn_part("body", 3.0)
		_turn_part("head", 5.0 + absf(beat))
		_turn_part("arm_l", -TYPING_ARM_DEGREES - maxf(beat, 0.0) * TYPING_TAP_DEGREES)
		_turn_part("arm_r", -TYPING_ARM_DEGREES - maxf(-beat, 0.0) * TYPING_TAP_DEGREES)


## Tips a body part forward from its rest pose; negative swings a limb up in front. Works on
## both rigs: skeleton bones, and the coworker rig's nodes, named ArmL for arm_l.
func _turn_part(part: String, degrees: float) -> void:
	var turn := Basis(Vector3.RIGHT, deg_to_rad(degrees))
	var skeletons := _visual.find_children("*", "Skeleton3D")
	if skeletons.is_empty():
		(_visual.find_child(part.to_pascal_case()) as Node3D).basis = turn
		return
	var skeleton: Skeleton3D = skeletons[0]
	var bone := skeleton.find_bone(part)
	var parent := skeleton.get_bone_global_rest(skeleton.get_bone_parent(bone)).basis
	var rest := skeleton.get_bone_global_rest(bone).basis
	skeleton.set_bone_pose_rotation(
		bone, (parent.inverse() * turn * rest).get_rotation_quaternion()
	)


func _neighbours() -> Array[PaperDollWalker]:
	if not _others.is_empty():
		return _others
	var found: Array[PaperDollWalker] = []
	for node: Node in get_tree().get_nodes_in_group(WALKER_GROUP):
		var other := node as PaperDollWalker
		if other != self and other.get_world_3d() == get_world_3d():
			found.append(other)
	return found


func _gap_to(other: PaperDollWalker) -> float:
	return maxf(personal_space * scale.x, other.personal_space * other.scale.x)


## Where other stands on the floor, in this character's parent space.
func _feet_of(other: PaperDollWalker) -> Vector2:
	var feet := other.global_position
	var parent := get_parent_node_3d()
	if parent != null:
		feet = parent.to_local(feet)
	return Vector2(feet.x, feet.z)


func _keep_clear(target: Vector3) -> Vector3:
	for other: PaperDollWalker in _neighbours():
		var gap := _gap_to(other)
		var other_feet := _feet_of(other)
		var offset := Vector2(target.x, target.z) - other_feet
		if offset.length() >= gap:
			continue
		if offset.is_zero_approx():
			offset = Vector2.RIGHT
		var pushed := other_feet + offset.normalized() * gap
		target.x = pushed.x
		target.z = pushed.y
	return target


## True if moving to target would end inside someone's personal space, closer than now.
func _crowds_someone(target: Vector3) -> bool:
	for other: PaperDollWalker in _neighbours():
		var gap := _gap_to(other)
		var other_feet := _feet_of(other)
		var new_distance := Vector2(target.x, target.z).distance_to(other_feet)
		var old_distance := Vector2(position.x, position.z).distance_to(other_feet)
		if new_distance < gap - 0.001 and new_distance < old_distance:
			return true
	return false


## Moves along x, then z, stopping each part at the first wall or prop, so the walker slides.
func _sweep(from: Vector3, motion: Vector3) -> Vector3:
	var parent := get_parent_node_3d()
	var to_world := parent.global_transform if parent else Transform3D.IDENTITY
	var lift := Vector3.UP * (body_radius + 0.05)
	var space := get_world_3d().direct_space_state
	var result := from
	for part: Vector3 in [Vector3(motion.x, 0.0, 0.0), Vector3(0.0, 0.0, motion.z)]:
		if part.is_zero_approx():
			continue
		_query.transform = Transform3D(Basis.IDENTITY, to_world * (result + lift))
		_query.motion = to_world.basis * part
		var fractions := space.cast_motion(_query)
		result += part * fractions[0]
	return result


func _clamp_to_walk_area(target: Vector3) -> Vector3:
	target.z = clampf(target.z, _far_z, _near_z)
	if is_inf(_near_half_width):
		return target
	var half_width := remap(target.z, _far_z, _near_z, _far_half_width, _near_half_width)
	target.x = clampf(target.x, -half_width, half_width)
	return target
