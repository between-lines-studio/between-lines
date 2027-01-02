extends SceneTree

## Headless test for floor 9's props (docs/design/rooms/floor_09_badge_gate.md).
##
## Checks the counts the challenges rely on (three badges valued 0, 1 and 2, one reader, one
## GATE indicator, one gate), the labels, the gate lane width, that the barrier closes the gate
## line wall to wall so the shut gate is the only way through, that Lamp03 is off, the six lit
## arrows and the emergency light with its glow, the exact interactive objects, that nothing
## stands on the lift landing, that the barrier and door keep their baked theme trim, and that
## no collision box leaves the usable floor, clips a pilaster foot or overlaps another.
##
## Usage:
##   godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_09_props.gd

const FLOOR_PATH := "res://features/gameplay/scenes/levels/floor_09_badge_gate.tscn"
const OBJECTS_DIR := "res://features/world/scenes/objects/"
const TOLERANCE := 0.01
const OVERLAP_TOLERANCE := 0.001
## Usable floor between the side wainscots, the back wall face and the open front edge.
const ROOM_MIN := Vector2(-6.86, -5.07)
const ROOM_MAX := Vector2(6.86, 4.45)
const LIFT_LANDING := Rect2(-6.88, 0.10, 1.48, 1.60)
## Low pilaster feet of the security shell (measured from WallsSecurity_ColumnBasesCaps).
const FEET: Array[AABB] = [
	AABB(Vector3(-6.88, 0, -5.07), Vector3(0.34, 0.26, 0.12)),
	AABB(Vector3(-3.31, 0, -5.07), Vector3(0.42, 0.26, 0.12)),
	AABB(Vector3(2.89, 0, -5.07), Vector3(0.42, 0.26, 0.12)),
	AABB(Vector3(6.54, 0, -5.07), Vector3(0.34, 0.26, 0.12)),
	AABB(Vector3(-6.88, 0, -1.81), Vector3(0.12, 0.26, 0.42)),
	AABB(Vector3(6.76, 0, -3.81), Vector3(0.12, 0.26, 0.42)),
]
## Only 5.695 m lie between the Left00 foot (x -6.76) and the gate post (x -1.065) for 5.70 m of
## panels, so BarrierL1-L3 touch the post and BarrierL3 still sits 5 mm into the foot.
const FOOT_TOLERANCE := 0.006
## The GATE digit is enlarged like floor 8's copy dial so it reads at camera distance.
const GATE_DIGIT_PIXEL_SIZE := 0.0035
const GATE_Z := -1.50
const WALL_X := 6.86
## Largest gap a person cannot pass; every other gap in the gate line must be smaller.
const MAX_SEAM := 0.1
const LANE_WIDTH := 1.455

const COUNTS := {
	"badge_token.tscn": 3,
	"badge_reader.tscn": 1,
	"numeric_counter.tscn": 1,
	"gate_section.tscn": 1,
	"gate_end_post.tscn": 1,
	"barrier_panel.tscn": 6,
	"security_door.tscn": 1,
	"floor_arrow.tscn": 6,
	"emergency_light.tscn": 1,
}

const TEXTS := {
	"Props/BadgeCheck/BadgeToken0/Text": "0",
	"Props/BadgeCheck/BadgeToken1/Text": "1",
	"Props/BadgeCheck/BadgeToken2/Text": "2",
	"Props/BadgeCheck/BadgeToken0/Caption": "0",
	"Props/BadgeCheck/BadgeToken1/Caption": "1",
	"Props/BadgeCheck/BadgeToken2/Caption": "2",
	"Props/GuardDesk/GateIndicator/Text": "0",
	"Props/GuardDesk/GateIndicator/Caption": "GATE",
}

const INTERACTIVE: Array[NodePath] = [
	^"Props/GateLine/Gate",
	^"Props/BadgeCheck/BadgeToken0",
	^"Props/BadgeCheck/BadgeToken1",
	^"Props/BadgeCheck/BadgeToken2",
	^"Props/BadgeCheck/BadgeReader",
	^"Props/GuardDesk/GateIndicator",
]

## Spec positions of the puzzle props and the obstacle, in world space.
const POSITIONS := {
	"Props/GateLine/Gate": Vector3(0, 0, -1.50),
	"Props/GateLine/GateEnd": Vector3(0.90, 0, -1.50),
	"Props/BadgeCheck/BadgeToken0": Vector3(-2.90, 0.45, -0.75),
	"Props/BadgeCheck/BadgeToken1": Vector3(-2.45, 0.45, -0.75),
	"Props/BadgeCheck/BadgeToken2": Vector3(-2.00, 0.45, -0.75),
	"Props/BadgeCheck/BadgeReader": Vector3(-1.30, 0, -0.75),
	"Props/GuardDesk/GateIndicator": Vector3(1.50, 1.32, -2.125),
	"Props/Obstacle/RouteArrow1": Vector3(-5.00, 0.01, 0.90),
	"Props/Obstacle/RouteArrow2": Vector3(-3.75, 0.01, 0.90),
	"Props/Obstacle/RouteArrow3": Vector3(-2.50, 0.01, 0.90),
	"Props/Obstacle/RouteArrow4": Vector3(-1.25, 0.01, 0.90),
	"Props/Obstacle/RouteArrow5": Vector3(0, 0.01, 0.90),
	"Props/Obstacle/RouteArrow6": Vector3(0, 0.01, -0.35),
	"Props/Obstacle/EmergencyLight1": Vector3(-6.82, 2.00, -1.60),
}

## Arrow tips (-Z of the arrow model) and the light's lamp face (+Z).
const ARROW_TIPS := {
	"RouteArrow1": Vector3.RIGHT,
	"RouteArrow2": Vector3.RIGHT,
	"RouteArrow3": Vector3.RIGHT,
	"RouteArrow4": Vector3.RIGHT,
	"RouteArrow5": Vector3.FORWARD,
	"RouteArrow6": Vector3.FORWARD,
}

const GLOW_COLOR := Color(0.96, 0.65, 0.24)
const THEME_TRIM_PIECES: Array[String] = [
	"Props/GateLine/BarrierL1/Model/barrier_panel_body",
	"Props/GateLine/BarrierL2/Model/barrier_panel_body",
	"Props/GateLine/BarrierL3/Model/barrier_panel_body",
	"Props/GateLine/BarrierR1/Model/barrier_panel_body",
	"Props/GateLine/BarrierR2/Model/barrier_panel_body",
	"Props/GateLine/BarrierR3/Model/barrier_panel_body",
	"Props/SecureSide/SecurityDoor/Model/security_door_body",
]

var _ran := false


func _process(_delta: float) -> bool:
	if not _ran:
		_ran = true
		_run_test()
	return false


func _run_test() -> void:
	var failures: Array[String] = []
	var packed := load(FLOOR_PATH) as PackedScene
	var floor_scene := packed.instantiate() as Node3D if packed != null else null
	if floor_scene == null:
		failures.append("floor scene does not load")
		_finish(failures)
		return
	root.add_child(floor_scene)
	var props := floor_scene.get_node_or_null("Props") as Node3D
	if props == null:
		failures.append("floor has no Props node")
	else:
		_check_counts(props, failures)
		_check_positions(floor_scene, failures)
		_check_texts(floor_scene, failures)
		_check_interactive(floor_scene, failures)
		_check_obstacle(floor_scene, props, failures)
		_check_theme_trim(floor_scene, failures)
		_check_gate_line(props, failures)
		_check_collisions(props, failures)
	floor_scene.queue_free()
	_finish(failures)


func _check_counts(props: Node, failures: Array[String]) -> void:
	for scene_name: String in COUNTS:
		var count := 0
		for node in _descendants(props):
			if node.scene_file_path == OBJECTS_DIR + scene_name:
				count += 1
		if count != COUNTS[scene_name]:
			failures.append("expected %d %s, found %d" % [COUNTS[scene_name], scene_name, count])


func _check_positions(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in POSITIONS:
		var node := floor_scene.get_node_or_null(path) as Node3D
		if node == null:
			failures.append("%s is missing" % path)
		elif node.global_position.distance_to(POSITIONS[path]) > TOLERANCE:
			failures.append(
				"%s is at %s, expected %s" % [path, node.global_position, POSITIONS[path]]
			)


func _check_texts(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in TEXTS:
		var label := floor_scene.get_node_or_null(path) as Label3D
		if label == null:
			failures.append("%s is missing" % path)
		elif label.text != TEXTS[path]:
			failures.append("%s reads '%s', expected '%s'" % [path, label.text, TEXTS[path]])
	var digit := floor_scene.get_node_or_null("Props/GuardDesk/GateIndicator/Text") as Label3D
	if digit != null and not is_equal_approx(digit.pixel_size, GATE_DIGIT_PIXEL_SIZE):
		failures.append("the GATE digit pixel_size is %s" % digit.pixel_size)


func _check_interactive(floor_scene: Node, failures: Array[String]) -> void:
	var config := floor_scene as FloorObjectConfig
	if config == null:
		failures.append("floor root has no FloorObjectConfig")
		return
	if config.interactive_objects != INTERACTIVE:
		failures.append("interactive_objects is %s" % [config.interactive_objects])
	for path in config.interactive_objects:
		if floor_scene.get_node_or_null(path) == null:
			failures.append("interactive object %s is missing" % path)


func _check_obstacle(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	var lamp := floor_scene.get_node_or_null("LightingNight/Lamps/Lamp03") as Light3D
	if lamp == null or lamp.visible:
		failures.append("LightingNight/Lamps/Lamp03 should be switched off")
	for other in ["Lamp00", "Lamp01", "Lamp02", "Lamp04"]:
		var lit := floor_scene.get_node_or_null("LightingNight/Lamps/" + other) as Light3D
		if lit == null or not lit.visible:
			failures.append("LightingNight/Lamps/%s should stay on" % other)
	for arrow_name: String in ARROW_TIPS:
		var arrow := props.get_node_or_null("Obstacle/" + arrow_name) as Node3D
		if arrow == null:
			continue
		var tip := -arrow.global_basis.z.normalized()
		if tip.distance_to(ARROW_TIPS[arrow_name]) > TOLERANCE:
			failures.append("%s points %s, expected %s" % [arrow_name, tip, ARROW_TIPS[arrow_name]])
		var mesh := arrow.get_node_or_null("Model/floor_arrow_body") as MeshInstance3D
		var fill := mesh.get_surface_override_material(0) as StandardMaterial3D if mesh else null
		if fill == null or fill.resource_name != "arrow_amber_lit" or not fill.emission_enabled:
			failures.append("%s should use the lit arrow_amber_lit fill" % arrow_name)
	var first := props.get_node_or_null("Obstacle/RouteArrow1") as Node3D
	if first != null and first.global_position.x - 0.25 < LIFT_LANDING.end.x:
		failures.append("RouteArrow1 sits on the lift landing")
	var light := props.get_node_or_null("Obstacle/EmergencyLight1") as Node3D
	if light != null and light.global_basis.z.normalized().distance_to(Vector3.RIGHT) > TOLERANCE:
		failures.append("EmergencyLight1 should face +X")
	var glow := props.get_node_or_null("Obstacle/EmergencyLight1/Glow") as OmniLight3D
	if glow == null or not glow.light_color.is_equal_approx(GLOW_COLOR) or glow.omni_range != 4.0:
		failures.append("EmergencyLight1 needs its steady amber Glow (range 4.0)")


func _check_theme_trim(floor_scene: Node, failures: Array[String]) -> void:
	for path in THEME_TRIM_PIECES:
		var mesh := floor_scene.get_node_or_null(path) as MeshInstance3D
		if mesh == null:
			failures.append("%s is missing" % path)
			continue
		for surface in mesh.mesh.get_surface_count():
			if mesh.get_surface_override_material(surface) != null:
				failures.append("%s overrides surface %d (keep the baked trim)" % [path, surface])


## The gate line at z -1.50: with the arm shut it has no gap anyone fits through; with the arm
## open the only gap is the lane between the gate post and the end post.
func _check_gate_line(props: Node, failures: Array[String]) -> void:
	var line := props.get_node_or_null("GateLine")
	if line == null:
		failures.append("Props/GateLine is missing")
		return
	var shut: Array[Vector2] = []
	var open: Array[Vector2] = []
	for node in _descendants(line):
		var collision := node as CollisionShape3D
		if collision == null or not collision.shape is BoxShape3D:
			continue
		var box := _world_box(collision)
		if box.position.z > GATE_Z or box.end.z < GATE_Z:
			failures.append("%s does not cross the gate line" % props.get_path_to(collision))
			continue
		shut.append(Vector2(box.position.x, box.end.x))
		if collision.name != "ArmCollision":
			open.append(Vector2(box.position.x, box.end.x))
	var shut_gaps := _gaps(shut)
	if not shut_gaps.is_empty():
		failures.append("the shut gate line has gaps %s" % [shut_gaps])
	var open_gaps := _gaps(open)
	if open_gaps.size() != 1 or absf(open_gaps[0].y - open_gaps[0].x - LANE_WIDTH) > TOLERANCE:
		failures.append(
			(
				"with the arm open the only gap should be the %.3f m lane, found %s"
				% [LANE_WIDTH, open_gaps]
			)
		)
	elif open_gaps[0].x > 0 or open_gaps[0].y < 0:
		failures.append("the gate lane %s should span the centre line" % [open_gaps[0]])


## Gaps wider than MAX_SEAM between wall and wall along the line.
func _gaps(spans: Array[Vector2]) -> Array[Vector2]:
	spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var gaps: Array[Vector2] = []
	var reach := -WALL_X
	for span in spans:
		if span.x - reach > MAX_SEAM:
			gaps.append(Vector2(reach, span.x))
		reach = maxf(reach, span.y)
	if WALL_X - reach > MAX_SEAM:
		gaps.append(Vector2(reach, WALL_X))
	return gaps


func _check_collisions(props: Node, failures: Array[String]) -> void:
	var boxes: Array[AABB] = []
	var names: Array[String] = []
	var bodies: Array[Node] = []
	for node in _descendants(props):
		var collision := node as CollisionShape3D
		if collision == null or collision.disabled or not collision.shape is BoxShape3D:
			continue
		var box := _world_box(collision)
		var label := str(props.get_path_to(collision))
		var inside := (
			box.position.x >= ROOM_MIN.x - OVERLAP_TOLERANCE
			and box.end.x <= ROOM_MAX.x + OVERLAP_TOLERANCE
			and box.position.z >= ROOM_MIN.y - OVERLAP_TOLERANCE
			and box.end.z <= ROOM_MAX.y + OVERLAP_TOLERANCE
		)
		if not inside:
			failures.append("%s leaves the room (%s)" % [label, box])
		if _xz_rect(box).grow(-OVERLAP_TOLERANCE).intersects(LIFT_LANDING):
			failures.append("%s blocks the lift landing" % label)
		for foot in FEET:
			if _overlaps(foot, box, FOOT_TOLERANCE):
				failures.append("%s clips a pilaster foot" % label)
		for i in boxes.size():
			# The gate's post and arm boxes share one body and overlap at the hinge by design.
			if bodies[i] != collision.get_parent() and _overlaps(boxes[i], box, OVERLAP_TOLERANCE):
				failures.append("%s overlaps %s" % [label, names[i]])
		boxes.append(box)
		names.append(label)
		bodies.append(collision.get_parent())
	if boxes.is_empty():
		failures.append("no collision boxes found under Props")


func _descendants(parent: Node) -> Array[Node]:
	var nodes: Array[Node] = []
	for child in parent.get_children():
		nodes.append(child)
		nodes.append_array(_descendants(child))
	return nodes


func _world_box(collision: CollisionShape3D) -> AABB:
	var size := (collision.shape as BoxShape3D).size
	return collision.global_transform * AABB(-size * 0.5, size)


func _xz_rect(box: AABB) -> Rect2:
	return Rect2(Vector2(box.position.x, box.position.z), Vector2(box.size.x, box.size.z))


func _overlaps(a: AABB, b: AABB, tolerance: float) -> bool:
	return (
		a.position.x < b.end.x - tolerance
		and b.position.x < a.end.x - tolerance
		and a.position.y < b.end.y - tolerance
		and b.position.y < a.end.y - tolerance
		and a.position.z < b.end.z - tolerance
		and b.position.z < a.end.z - tolerance
	)


func _finish(failures: Array[String]) -> void:
	if failures.is_empty():
		print("Floor 9 props test: PASS")
		quit(0)
		return
	for failure in failures:
		push_error("Floor 9 props test: " + failure)
	print("Floor 9 props test: FAIL (%d issue(s))" % failures.size())
	quit(1)
