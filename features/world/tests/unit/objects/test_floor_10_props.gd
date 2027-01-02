extends SceneTree

## Headless test for floor 10's props (docs/design/rooms/floor_10_two_lane_entry.md).
##
## Usage:
##   godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_10_props.gd

const FLOOR_PATH := "res://features/gameplay/scenes/levels/floor_10_two_lane_entry.tscn"
const OBJECTS_DIR := "res://features/world/scenes/objects/"
const TOLERANCE := 0.01
const OVERLAP_TOLERANCE := 0.001
const ROOM_MIN := Vector2(-6.88, -5.07)
const ROOM_MAX := Vector2(6.88, 4.45)
const LIFT_LANDING := Rect2(-6.88, 0.10, 1.48, 1.60)
const FEET: Array[AABB] = [
	AABB(Vector3(-6.88, 0, -5.07), Vector3(0.34, 0.26, 0.12)),
	AABB(Vector3(-3.31, 0, -5.07), Vector3(0.42, 0.26, 0.12)),
	AABB(Vector3(2.89, 0, -5.07), Vector3(0.42, 0.26, 0.12)),
	AABB(Vector3(6.54, 0, -5.07), Vector3(0.34, 0.26, 0.12)),
	AABB(Vector3(-6.88, 0, -1.81), Vector3(0.12, 0.26, 0.42)),
	AABB(Vector3(6.76, 0, -3.81), Vector3(0.12, 0.26, 0.42)),
	AABB(Vector3(6.76, 0, -0.76), Vector3(0.12, 0.26, 0.42)),
	AABB(Vector3(6.76, 0, 1.36), Vector3(0.12, 0.26, 0.40)),
]
# Off the -2.00 centre line so it also crosses BarrierCentre, which sits at -2.05.
const GATE_Z := -2.02
const PLAYER_RADIUS := 0.22
const LANE_WIDTH := 1.45
const MIN_SPILL_CLEARANCE := 0.9
const GRID_STEP := 0.05
const LIFT_EXIT := Vector2(-5.8, 0.9)

const COUNTS := {
	"scanner_gate.tscn": 2,
	"badge_reader.tscn": 1,
	"badge_token.tscn": 3,
	"barrier_panel.tscn": 8,
	"display_board.tscn": 0,
	"floor_spill.tscn": 1,
	"wet_floor_sign.tscn": 1,
}

## Path: [position, turn in degrees, scale].
const TRANSFORMS := {
	"Checkpoint/ScannerGate1": [Vector3(-1.80, 0, -2.00), 0, 1.0],
	"Checkpoint/ScannerGate2": [Vector3(1.80, 0, -2.00), 0, 1.0],
	"Checkpoint/ScannerGate1/LaneWord":
	[Vector3(-1.803, 2.3382, -1.8004), 0, Vector3(0.83, 0.83, 1)],
	"Checkpoint/ScannerGate2/LaneWord":
	[Vector3(1.797, 2.3382, -1.8004), 0, Vector3(0.83, 0.83, 1)],
	"Checkpoint/ScannerGate1/Text": [Vector3(-1.80, 2.1173, -1.5709), 0, Vector3(0.65, 0.65, 1)],
	"Checkpoint/ScannerGate2/Text": [Vector3(1.80, 2.1173, -1.5709), 0, Vector3(0.65, 0.65, 1)],
	"Checkpoint/BarrierCentre": [Vector3(0, 0, -2.05), 0, 0.75],
	"Checkpoint/BarrierL1": [Vector3(-3.85, 0, -2.00), 0, 1.0],
	"Checkpoint/BarrierL2": [Vector3(-5.80, 0, -2.00), 0, 1.0],
	"Checkpoint/BarrierR1": [Vector3(3.85, 0, -2.00), 0, 1.0],
	"Checkpoint/BarrierR2": [Vector3(5.80, 0, -2.00), 0, 1.0],
	"Checkpoint/RailLeft": [Vector3(-2.95, 0, -0.95), 90, 1.0],
	"Checkpoint/RailRight": [Vector3(2.95, 0, -0.95), 90, 1.0],
	"Checkpoint/Runner1": [Vector3(-1.80, 0, -1.60), 90, 0.75],
	"Checkpoint/Runner2": [Vector3(1.80, 0, -1.60), 90, 0.75],
	"Checkpoint/BadgeTable": [Vector3(0, 0, 0.30), 0, 1.5],
	"Checkpoint/BadgeToken0": [Vector3(-0.45, 0.45, 0.30), 0, 1.5],
	"Checkpoint/BadgeToken1": [Vector3(0, 0.45, 0.30), 0, 1.5],
	"Checkpoint/BadgeToken2": [Vector3(0.45, 0.45, 0.30), 0, 1.5],
	"Checkpoint/BadgeReader": [Vector3(0, 0, -1.30), 0, 1.5],
	"Checkpoint/LaneNumber1": [Vector3(-1.80, 0.03, -1.10), 0, 1.0],
	"Checkpoint/LaneNumber2": [Vector3(1.80, 0.03, -1.10), 0, 1.0],
	"Checkpoint/BadgeCaption0": [Vector3(-0.45, 0.456, 0.57), 0, 1.0],
	"Checkpoint/BadgeCaption1": [Vector3(0, 0.456, 0.57), 0, 1.0],
	"Checkpoint/BadgeCaption2": [Vector3(0.45, 0.456, 0.57), 0, 1.0],
	"Obstacle/FloorSpill": [Vector3(-2.40, 0.007, 0.30), 90, 1.5],
	"Obstacle/WetFloorSign": [Vector3(-2.40, 0, 1.40), 0, 1.5],
	"SecureSide/Divider": [Vector3(0, 0, -3.55), 90, Vector3(1.2, 1, 1)],
}

const FLAT_LABELS: Array[String] = [
	"Checkpoint/LaneNumber1",
	"Checkpoint/LaneNumber2",
	"Checkpoint/BadgeCaption0",
	"Checkpoint/BadgeCaption1",
	"Checkpoint/BadgeCaption2",
]

const TEXTS := {
	"Checkpoint/BadgeToken0/Text": "0",
	"Checkpoint/BadgeToken1/Text": "1",
	"Checkpoint/BadgeToken2/Text": "2",
	"Checkpoint/BadgeCaption0": "0",
	"Checkpoint/BadgeCaption1": "1",
	"Checkpoint/BadgeCaption2": "2",
	"Checkpoint/LaneNumber1": "1",
	"Checkpoint/LaneNumber2": "2",
	"Checkpoint/ScannerGate1/LaneWord": "IF",
	"Checkpoint/ScannerGate2/LaneWord": "ELSE",
	"Checkpoint/ScannerGate1/Text": "0",
	"Checkpoint/ScannerGate2/Text": "0",
}

## Labels on the gates' signs, tilted 45 degrees up to the camera: finish of the letters.
const SIGN_LABELS := {
	"Checkpoint/ScannerGate1/LaneWord": "lane_navy",
	"Checkpoint/ScannerGate2/LaneWord": "lane_cream",
	"Checkpoint/ScannerGate1/Text": "count_yellow",
	"Checkpoint/ScannerGate2/Text": "count_yellow",
}
## Mesh path: {surface: material resource_name}.
const FINISHES := {
	"Checkpoint/ScannerGate1/Model/scanner_gate_body": {2: "lane_cream"},
	"Checkpoint/ScannerGate1/Model/scanner_gate_lights": {0: "no_red"},
	"Checkpoint/ScannerGate2/Model/scanner_gate_body": {2: "lane_navy"},
	"Checkpoint/ScannerGate2/Model/scanner_gate_lights": {0: "no_red"},
	"Checkpoint/Runner1/Model/rug_body": {0: "runner_cream", 1: "lane_navy"},
	"Checkpoint/Runner2/Model/rug_body": {0: "lane_navy", 1: "runner_cream"},
}

const FINISH_COLORS := {
	"lane_cream": Color(0.957, 0.925, 0.847),
	"lane_navy": Color(0.173, 0.227, 0.306),
	"runner_cream": Color(0.78, 0.74, 0.66),
	"count_yellow": Color(0.961, 0.784, 0.259),
	"no_red": Color(0.8157, 0.3373, 0.2941),
}

const INTERACTIVE: Array[NodePath] = [
	^"Props/Checkpoint/ScannerGate1",
	^"Props/Checkpoint/ScannerGate2",
	^"Props/Checkpoint/BadgeToken0",
	^"Props/Checkpoint/BadgeToken1",
	^"Props/Checkpoint/BadgeToken2",
	^"Props/Checkpoint/BadgeReader",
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
	var player := floor_scene.get_node_or_null("OperationsManager") as PaperDollWalker
	if player == null or not player.collide_with_world:
		failures.append("the floor has no OperationsManager with collide_with_world on")
	var props := floor_scene.get_node_or_null("Props") as Node3D
	if props == null:
		failures.append("floor has no Props node")
	else:
		var boxes := _collision_boxes(floor_scene, props, failures)
		_check_counts(props, failures)
		_check_transforms(props, failures)
		_check_texts(props, failures)
		_check_finishes(props, failures)
		_check_interactive(floor_scene, failures)
		_check_gate_line(boxes, failures)
		_check_collisions(boxes, failures)
		_check_obstacle(boxes, failures)
	floor_scene.queue_free()
	_finish(failures)


func _check_counts(props: Node, failures: Array[String]) -> void:
	for scene_name: String in COUNTS:
		var count := 0
		for node in props.find_children("*", "Node3D", true, false):
			if node.scene_file_path == OBJECTS_DIR + scene_name:
				count += 1
		if count != COUNTS[scene_name]:
			failures.append("expected %d %s, found %d" % [COUNTS[scene_name], scene_name, count])


func _check_transforms(props: Node, failures: Array[String]) -> void:
	for path: String in TRANSFORMS:
		var node := props.get_node_or_null(path) as Node3D
		if node == null:
			failures.append("%s is missing" % path)
			continue
		var spec: Array = TRANSFORMS[path]
		var tilt := -PI / 2 if path in FLAT_LABELS else 0.0
		if path in SIGN_LABELS:
			tilt = -PI / 4
		var turned := Basis.from_euler(Vector3(tilt, deg_to_rad(spec[1]), 0))
		var expected := Transform3D(turned * Basis.from_scale(Vector3.ONE * spec[2]), spec[0])
		var actual := node.global_transform
		var matches := actual.origin.distance_to(expected.origin) <= TOLERANCE
		for axis in 3:
			matches = matches and actual.basis[axis].distance_to(expected.basis[axis]) <= TOLERANCE
		if not matches:
			failures.append("%s is at %s, expected %s" % [path, actual, expected])


func _check_texts(props: Node, failures: Array[String]) -> void:
	for path: String in TEXTS:
		var label := props.get_node_or_null(path) as Label3D
		if label == null:
			failures.append("%s is missing" % path)
		elif label.text != TEXTS[path]:
			failures.append("%s reads '%s', expected '%s'" % [path, label.text, TEXTS[path]])
		elif path in SIGN_LABELS and label.modulate != FINISH_COLORS[SIGN_LABELS[path]]:
			failures.append("%s is coloured %s" % [path, label.modulate])


func _check_finishes(props: Node, failures: Array[String]) -> void:
	for path: String in FINISHES:
		var mesh := props.get_node_or_null(path) as MeshInstance3D
		if mesh == null:
			failures.append("%s is missing" % path)
			continue
		for surface: int in FINISHES[path]:
			var material := mesh.get_surface_override_material(surface) as StandardMaterial3D
			var finish := material.resource_name if material != null else "no override"
			if finish != FINISHES[path][surface]:
				failures.append(
					(
						"%s surface %d is %s, expected %s"
						% [path, surface, finish, FINISHES[path][surface]]
					)
				)
			elif not material.albedo_color.is_equal_approx(FINISH_COLORS[finish]):
				failures.append(
					"%s surface %d has albedo %s" % [path, surface, material.albedo_color]
				)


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


func _check_gate_line(boxes: Dictionary, failures: Array[String]) -> void:
	var centre: AABB = boxes.get("Checkpoint/BarrierCentre/Body/Collision", AABB())
	var divider: AABB = boxes.get("SecureSide/Divider/Body/Collision", AABB())
	var front_gap := centre.position.z - divider.end.z
	if front_gap >= PLAYER_RADIUS * 2:
		failures.append("%.3f m between BarrierCentre and Divider" % front_gap)
	var back_gap := divider.position.z - ROOM_MIN.y
	if back_gap >= PLAYER_RADIUS * 2:
		failures.append("%.3f m between Divider and the back wall" % back_gap)
	var shut := _gate_line_gaps(boxes, "")
	if not shut.is_empty():
		failures.append("the shut gate line has gaps %s" % [shut])
	for gate: String in ["ScannerGate1", "ScannerGate2"]:
		var arm: AABB = boxes.get("Checkpoint/%s/Body/ArmCollision" % gate, AABB())
		if arm.position.y > TOLERANCE or arm.end.y < PLAYER_RADIUS * 2:
			failures.append("the player fits under or over the arm of %s" % gate)
		var gaps := _gate_line_gaps(boxes, "Checkpoint/%s/Body/ArmCollision" % gate)
		var lane_x := -1.8 if gate == "ScannerGate1" else 1.8
		if gaps.size() != 1 or absf(gaps[0].y - gaps[0].x - LANE_WIDTH) > TOLERANCE:
			failures.append("%s open should leave one %.3f m gap: %s" % [gate, LANE_WIDTH, gaps])
		elif gaps[0].x > lane_x or gaps[0].y < lane_x:
			failures.append("%s opens the wrong lane %s" % [gate, gaps[0]])


func _gate_line_gaps(boxes: Dictionary, open_arm: String) -> Array[Vector2]:
	var spans: Array[Vector2] = [Vector2(ROOM_MAX.x, ROOM_MAX.x)]
	for path: String in boxes:
		var box: AABB = boxes[path]
		if path != open_arm and box.position.z <= GATE_Z and box.end.z >= GATE_Z:
			spans.append(Vector2(box.position.x, box.end.x))
	spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var gaps: Array[Vector2] = []
	var reach := ROOM_MIN.x
	for span in spans:
		if span.x - reach >= PLAYER_RADIUS * 2:
			gaps.append(Vector2(reach, span.x))
		reach = maxf(reach, span.y)
	return gaps


func _check_collisions(boxes: Dictionary, failures: Array[String]) -> void:
	var room := Rect2(ROOM_MIN, ROOM_MAX - ROOM_MIN).grow(OVERLAP_TOLERANCE)
	var paths := boxes.keys()
	for i in paths.size():
		var path: String = paths[i]
		var box: AABB = boxes[path]
		if not room.encloses(_xz_rect(box)):
			failures.append("%s leaves the room (%s)" % [path, box])
		if _xz_rect(box).grow(-OVERLAP_TOLERANCE).intersects(LIFT_LANDING):
			failures.append("%s blocks the lift landing" % path)
		for foot in FEET:
			if foot.intersects(box.grow(-OVERLAP_TOLERANCE)):
				failures.append("%s clips a pilaster foot" % path)
		for j in i:
			var other: String = paths[j]
			# A gate's side and arm boxes share one body.
			if other.get_base_dir() == path.get_base_dir():
				continue
			if box.grow(-OVERLAP_TOLERANCE).intersects(boxes[other]):
				failures.append("%s overlaps %s" % [path, other])


func _check_obstacle(boxes: Dictionary, failures: Array[String]) -> void:
	var spill: AABB = boxes.get("Obstacle/FloorSpill/Body/Collision", AABB())
	var table: AABB = boxes.get("Checkpoint/BadgeTable/Body/Collision", AABB())
	if not spill.has_volume() or not table.has_volume():
		failures.append("the spill or the badge table has no collision box")
	elif table.position.x - spill.end.x < MIN_SPILL_CLEARANCE:
		failures.append("only %.2f m beside the spill" % (table.position.x - spill.end.x))
	var reached := _walkable_cells(boxes)
	for lane: Vector2 in [Vector2(-1.8, -1.4), Vector2(1.8, -1.4)]:
		if not reached.has(Vector2i((lane / GRID_STEP).round())):
			failures.append("the lane mouth at %s cannot be reached from the lift" % lane)


func _walkable_cells(boxes: Dictionary) -> Dictionary:
	var room := Rect2(ROOM_MIN, ROOM_MAX - ROOM_MIN).grow(-PLAYER_RADIUS)
	var blocked: Array[Rect2] = []
	for box: AABB in boxes.values():
		blocked.append(_xz_rect(box).grow(PLAYER_RADIUS))
	var start := Vector2i((LIFT_EXIT / GRID_STEP).round())
	var reached := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			var point := Vector2(next) * GRID_STEP
			var is_blocked := func(rect: Rect2) -> bool: return rect.has_point(point)
			if reached.has(next) or not room.has_point(point) or blocked.any(is_blocked):
				continue
			reached[next] = true
			queue.append(next)
	return reached


## World boxes by path under Props, plus the shell's Run console.
func _collision_boxes(floor_scene: Node, props: Node, failures: Array[String]) -> Dictionary:
	var boxes := {}
	for node in props.find_children("*", "CollisionShape3D", true, false):
		boxes[str(props.get_path_to(node))] = _world_box(node as CollisionShape3D)
	if boxes.is_empty():
		failures.append("no collision boxes found under Props")
	var console := floor_scene.get_node_or_null("RoomShellSecurity/RunConsole/Body/Collision")
	if console == null:
		failures.append("the shell's Run console has no collision")
	else:
		boxes["RunConsole/Body/Collision"] = _world_box(console as CollisionShape3D)
	return boxes


func _world_box(collision: CollisionShape3D) -> AABB:
	var size := (collision.shape as BoxShape3D).size
	return collision.global_transform * AABB(-size * 0.5, size)


func _xz_rect(box: AABB) -> Rect2:
	return Rect2(Vector2(box.position.x, box.position.z), Vector2(box.size.x, box.size.z))


func _finish(failures: Array[String]) -> void:
	if failures.is_empty():
		print("Floor 10 props test: PASS")
		quit(0)
		return
	for failure in failures:
		push_error("Floor 10 props test: " + failure)
	print("Floor 10 props test: FAIL (%d issue(s))" % failures.size())
	quit(1)
