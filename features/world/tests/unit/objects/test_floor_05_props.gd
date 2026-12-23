extends SceneTree

## Headless test for floor 5's props (docs/design/rooms/floor_05_copy_prep.md).
##
## Checks the counts the challenges rely on (three boxes, twelve form bundles, five trays,
## ten items, one TOTAL counter) and that no other box, stack or tray is on the floor,
## every piece's spot and the turned pieces' facing, the box and counter labels, the ochre,
## rug, tray and folder finishes, the piers wearing the shell's own pilaster materials,
## the trolley's hidden load, that the trolley narrows the wall lane without closing it,
## the exact interactive objects, and that no collision box leaves the usable floor or
## overlaps another.
##
## Usage:
##   godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_05_props.gd

const FLOOR_PATH := "res://features/gameplay/scenes/levels/floor_05_copy_prep.tscn"
const OBJECTS_DIR := "res://features/world/scenes/objects/"
const MATERIALS_DIR := "res://features/world/resources/office/materials/"
const TOLERANCE := 0.01
const OVERLAP_TOLERANCE := 0.001

## The heater-cover line, the back wainscot and the open front edge.
const ROOM_MIN := Vector2(-6.6, -5.05)
const ROOM_MAX := Vector2(6.6, 4.44)
const LIFT_LANDING_MIN := Vector2(-6.85, 0.1)
const LIFT_LANDING_MAX := Vector2(-5.25, 1.7)
## The obstacle narrows the wall lane to about 0.5 m (to the Left07 pilaster face) but
## leaves the walkway east of it wide open (to box A's west side).
const LEFT_PILASTER_X := -6.72
const LANE_GAP_RANGE := Vector2(0.3, 0.6)
const BOX_A_WEST_X := -1.73
const MIN_WALKWAY := 1.8

## Zero counts are on purpose: no decor on this floor is a box, stack or tray.
const COUNTS := {
	"cardboard_box_open.tscn": 3,
	"paper_stack.tscn": 12,
	"paper_tray.tscn": 5,
	"parcel_token.tscn": 10,
	"numeric_counter.tscn": 1,
	"cardboard_box.tscn": 0,
	"work_table.tscn": 4,
	"office_pier.tscn": 2,
	"floor_planter.tscn": 4,
	"floor_lamp.tscn": 1,
	"rug.tscn": 1,
	"floor_arrow.tscn": 5,
	"office_trolley.tscn": 1,
	"storage_shelf.tscn": 1,
	"photocopier.tscn": 1,
	"file_folder.tscn": 3,
}

## World positions from the spec's Layout table; the rows of forms, items and trays are
## added in _expected_positions().
const POSITIONS := {
	"Props/PackingStation/TableLeft": Vector3(-1.215, 0, -2.1),
	"Props/PackingStation/TableRight": Vector3(1.215, 0, -2.1),
	"Props/PackingStation/TotalCounter": Vector3(0, 0.93, -2.4),
	"Props/PackingStation/BoxA": Vector3(-1.2, 0, -0.1),
	"Props/PackingStation/BoxB": Vector3(0, 0, -0.1),
	"Props/PackingStation/BoxC": Vector3(1.2, 0, -0.1),
	"Props/PackingStation/Rug": Vector3(0, 0, -0.45),
	"Props/Piers/PierLeft": Vector3(-3.15, 0, -2.1),
	"Props/Piers/PierRight": Vector3(3.15, 0, -2.1),
	"Props/FormsTable/WorkTable": Vector3(-5.9, 0, -2.7),
	"Props/FormsTable/FormsLamp": Vector3(-6.2, 0, -4.4),
	"Props/FormsTable/Photocopier": Vector3(-5.0, 0, -4.7),
	"Props/ItemsTable/WorkTable": Vector3(5.9, 0, -2.7),
	"Props/ItemsTable/StorageShelf": Vector3(5.0, 0, -4.645),
	"Props/ItemsTable/Folder1": Vector3(5.45, 0.67, -4.645),
	"Props/ItemsTable/Folder2": Vector3(4.85, 0.67, -4.645),
	"Props/ItemsTable/Folder3": Vector3(5.25, 1.17, -4.645),
	"Props/ItemsTable/PlanterBackRight": Vector3(6.2, 0, -4.55),
	"Props/Planters/PlanterFrontLeft": Vector3(-6.2, 0, 3.85),
	"Props/Planters/PlanterFrontRight": Vector3(6.2, 0, 3.85),
	"Props/Planters/PlanterMidRight": Vector3(6.2, 0, 1.75),
	"Props/Obstacle/Trolley": Vector3(-5.4, 0, -0.55),
	"Props/FloorMarkings/Arrow1": Vector3(-5.2, 0.0085, 0.9),
	"Props/FloorMarkings/Arrow2": Vector3(-4.2, 0.0085, 0.9),
	"Props/FloorMarkings/Arrow3": Vector3(-4.2, 0.0085, 0),
	"Props/FloorMarkings/Arrow4": Vector3(-4.2, 0.0085, -0.9),
	"Props/FloorMarkings/Arrow5": Vector3(-4.5, 0.0085, -2.1),
}

## Turned pieces and the world direction of their local +Z.
const FACINGS := {
	"Props/FormsTable/WorkTable": Vector3(1, 0, 0),
	"Props/ItemsTable/WorkTable": Vector3(1, 0, 0),
	## 98°: crosswise and 8° askew, handle (-Z) toward the wall.
	"Props/Obstacle/Trolley": Vector3(0.990268, 0, -0.139173),
	"Props/FloorMarkings/Arrow1": Vector3(-1, 0, 0),
	"Props/FloorMarkings/Arrow5": Vector3(1, 0, 0),
}

## Label3D text each puzzle prop shows at the start.
const TEXTS := {
	"Props/PackingStation/TotalCounter/Text": "0",
	"Props/PackingStation/BoxA/Text": "A",
	"Props/PackingStation/BoxB/Text": "B",
	"Props/PackingStation/BoxC/Text": "C",
}

const PIER_SURFACES := {0: "Office_Pilaster", 1: "Office_Trim", 2: "Office_ArchStone"}
const PIERS := ["Props/Piers/PierLeft", "Props/Piers/PierRight"]
## The ochre accents that keep the theme trim colour: mesh path and overridden surface.
const OCHRE_SURFACES := {
	"Props/FormsTable/FormsLamp/Model/floor_lamp_body": 2,
	"Props/FloorMarkings/Arrow1/Model/floor_arrow_body": 0,
	"Props/FloorMarkings/Arrow2/Model/floor_arrow_body": 0,
	"Props/FloorMarkings/Arrow3/Model/floor_arrow_body": 0,
	"Props/FloorMarkings/Arrow4/Model/floor_arrow_body": 0,
	"Props/FloorMarkings/Arrow5/Model/floor_arrow_body": 0,
}
const OCHRE := Color("#d5b75f")
const COLOR_TOLERANCE := 0.002
## Fix round 1 finishes: mesh path to {surface: material resource_name}; the trays and
## folders are added in _expected_finishes().
const FINISHES := {
	"Props/PackingStation/Rug/Model/rug_body": {0: "cloth_ochre_rug", 1: "kraft_body"},
}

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
		_check_finishes(floor_scene, failures)
		_check_interactive(floor_scene, failures)
		_check_obstacle(floor_scene, failures)
		_check_collisions(floor_scene, props, failures)
	floor_scene.queue_free()
	_finish(failures)


func _expected_positions() -> Dictionary:
	var positions := POSITIONS.duplicate()
	var form_z := [-3.7, -3.3, -2.9, -2.5, -2.1, -1.7]
	for i in 6:
		positions["Props/FormsTable/Form%d" % (i + 1)] = Vector3(-6.2, 0.93, form_z[i])
		positions["Props/FormsTable/Form%d" % (i + 7)] = Vector3(-5.6, 0.93, form_z[i])
	var item_z := [-3.5, -3.1, -2.7, -2.3, -1.9]
	for i in 5:
		positions["Props/ItemsTable/Item%d" % (i + 1)] = Vector3(5.65, 0.93, item_z[i])
		positions["Props/ItemsTable/Item%d" % (i + 6)] = Vector3(6.15, 0.93, item_z[i])
		positions["Props/PackingStation/Tray%d" % (i + 1)] = Vector3(-1.8 + 0.9 * i, 0.93, -1.8)
	return positions


func _check_counts(props: Node, failures: Array[String]) -> void:
	for scene_name: String in COUNTS:
		var count := 0
		for node in _descendants(props):
			if node.scene_file_path == OBJECTS_DIR + scene_name:
				count += 1
		if count != COUNTS[scene_name]:
			failures.append("expected %d %s, found %d" % [COUNTS[scene_name], scene_name, count])


func _check_positions(floor_scene: Node, failures: Array[String]) -> void:
	var positions := _expected_positions()
	for path: String in positions:
		var node := floor_scene.get_node_or_null(path) as Node3D
		if node == null:
			failures.append("missing " + path)
		elif node.global_position.distance_to(positions[path]) > TOLERANCE:
			failures.append(
				"%s is at %s, expected %s" % [path, node.global_position, positions[path]]
			)
	for path: String in FACINGS:
		var node := floor_scene.get_node_or_null(path) as Node3D
		if node == null:
			continue
		var facing := node.global_basis.z.normalized()
		if facing.distance_to(FACINGS[path]) > TOLERANCE:
			failures.append("%s faces %s, expected %s" % [path, facing, FACINGS[path]])


func _check_texts(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in TEXTS:
		var label := floor_scene.get_node_or_null(path) as Label3D
		if label == null or label.text != TEXTS[path]:
			failures.append("%s should read %s" % [path, TEXTS[path]])
	for node in floor_scene.get_node("Props/ItemsTable").get_children():
		if node.scene_file_path == OBJECTS_DIR + "parcel_token.tscn":
			var label := node.get_node_or_null("Text") as Label3D
			if label == null or not label.text.is_empty():
				failures.append("%s should have an empty Text" % node.name)


func _check_finishes(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in PIERS:
		var mesh := floor_scene.get_node_or_null(path + "/Model/office_pier_body") as MeshInstance3D
		if mesh == null:
			failures.append("missing pier mesh under " + path)
			continue
		for surface: int in PIER_SURFACES:
			var expected: String = MATERIALS_DIR + PIER_SURFACES[surface] + ".tres"
			var material := mesh.get_surface_override_material(surface)
			if material == null or material.resource_path != expected:
				failures.append("%s surface %d should use %s" % [path, surface, expected])
	for path: String in OCHRE_SURFACES:
		var mesh := floor_scene.get_node_or_null(path) as MeshInstance3D
		var material := (
			mesh.get_surface_override_material(OCHRE_SURFACES[path]) as StandardMaterial3D
			if mesh
			else null
		)
		if material == null or not _same_color(material.albedo_color, OCHRE):
			failures.append("%s should be ochre" % path)
	var finishes := _expected_finishes()
	for path: String in finishes:
		var mesh := floor_scene.get_node_or_null(path) as MeshInstance3D
		for surface: int in finishes[path]:
			var material := mesh.get_surface_override_material(surface) if mesh else null
			if material == null or material.resource_name != finishes[path][surface]:
				failures.append(
					"%s surface %d should use %s" % [path, surface, finishes[path][surface]]
				)
	var load_mesh := floor_scene.get_node_or_null(
		"Props/Obstacle/Trolley/Model/office_trolley_load"
	)
	if load_mesh == null or (load_mesh as Node3D).visible:
		failures.append("the trolley's box load should be hidden")


func _check_interactive(floor_scene: Node, failures: Array[String]) -> void:
	var paths: Array = floor_scene.get("interactive_objects")
	var actual: Array[String] = []
	for path: NodePath in paths:
		actual.append(str(path))
		if floor_scene.get_node_or_null(path) == null:
			failures.append("interactive object %s does not exist" % path)
	var expected := _expected_interactive()
	if actual != expected:
		failures.append("interactive_objects should be %s, found %s" % [expected, actual])


## The spec's list, in its order: the counter, BoxA-C, Tray1-5, Form1-12, Item1-10.
func _expected_interactive() -> Array[String]:
	var expected: Array[String] = ["Props/PackingStation/TotalCounter"]
	for letter in ["A", "B", "C"]:
		expected.append("Props/PackingStation/Box" + letter)
	for i in range(1, 6):
		expected.append("Props/PackingStation/Tray%d" % i)
	for i in range(1, 13):
		expected.append("Props/FormsTable/Form%d" % i)
	for i in range(1, 11):
		expected.append("Props/ItemsTable/Item%d" % i)
	return expected


func _expected_finishes() -> Dictionary:
	var finishes := FINISHES.duplicate()
	for i in range(1, 6):
		finishes["Props/PackingStation/Tray%d/Model/paper_tray_body" % i] = {0: "paper_warm"}
	for i in range(1, 4):
		finishes["Props/ItemsTable/Folder%d/Model/file_folder_body" % i] = {
			0: "paper_warm", 3: "paper_warm"
		}
	return finishes


## The trolley narrows the wall lane (it does not close it) and leaves the walkway open.
func _check_obstacle(floor_scene: Node, failures: Array[String]) -> void:
	var collision := floor_scene.get_node_or_null("Props/Obstacle/Trolley/Body/Collision")
	if collision == null:
		failures.append("the obstacle trolley has no collision")
		return
	var trolley := _world_box(collision as CollisionShape3D)
	var lane := trolley.position.x - LEFT_PILASTER_X
	if lane < LANE_GAP_RANGE.x or lane > LANE_GAP_RANGE.y:
		failures.append("the wall lane beside the trolley is %.2f m, expected about 0.5" % lane)
	var walkway := BOX_A_WEST_X - trolley.end.x
	if walkway < MIN_WALKWAY:
		failures.append("the walkway east of the trolley is only %.2f m" % walkway)


func _check_collisions(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	var feet: Array[AABB] = []
	for node in _descendants(floor_scene.get_node("RoomShellArched")):
		var mesh := node as MeshInstance3D
		if mesh != null and mesh.name.ends_with("PilasterFoot"):
			feet.append(mesh.global_transform * mesh.mesh.get_aabb())
	if feet.is_empty():
		failures.append("no pilaster feet found in the room shell")
	var landing := Rect2(LIFT_LANDING_MIN, LIFT_LANDING_MAX - LIFT_LANDING_MIN)
	var boxes: Array[AABB] = []
	var names: Array[String] = []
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
		if _xz_rect(box).intersects(landing):
			failures.append("%s blocks the lift landing" % label)
		for foot in feet:
			if _overlaps(foot, box):
				failures.append("%s clips a wall pilaster foot" % label)
		for i in boxes.size():
			if _overlaps(boxes[i], box):
				failures.append("%s overlaps %s" % [label, names[i]])
		boxes.append(box)
		names.append(label)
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


func _overlaps(a: AABB, b: AABB) -> bool:
	return (
		a.position.x < b.end.x - OVERLAP_TOLERANCE
		and b.position.x < a.end.x - OVERLAP_TOLERANCE
		and a.position.y < b.end.y - OVERLAP_TOLERANCE
		and b.position.y < a.end.y - OVERLAP_TOLERANCE
		and a.position.z < b.end.z - OVERLAP_TOLERANCE
		and b.position.z < a.end.z - OVERLAP_TOLERANCE
	)


func _same_color(a: Color, b: Color) -> bool:
	return (
		absf(a.r - b.r) <= COLOR_TOLERANCE
		and absf(a.g - b.g) <= COLOR_TOLERANCE
		and absf(a.b - b.b) <= COLOR_TOLERANCE
	)


func _finish(failures: Array[String]) -> void:
	if failures.is_empty():
		print("Floor 5 props test: PASS")
		quit(0)
		return
	for failure in failures:
		push_error("Floor 5 props test: " + failure)
	print("Floor 5 props test: FAIL (%d issue(s))" % failures.size())
	quit(1)
