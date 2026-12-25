extends SceneTree

## Headless test for floor 8's props (docs/design/rooms/floor_08_accounts_checkpoint.md).
##
## Checks the counts the challenges rely on (one copy dial, four copy trays, twelve page
## stacks, one work order, one invoice board, no cardboard boxes), every piece's spot and the
## turned pieces' facing, the labels, the copy dial's digit size, the floor's own finishes,
## that the trays start empty, the cart in the west gap with its load hidden, the open side
## entrance, the exact interactive objects, and that no collision box leaves the usable floor,
## clips a pilaster foot or heater cover, or overlaps another.
##
## Usage:
##   godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_08_props.gd

const FLOOR_PATH := "res://features/gameplay/scenes/levels/floor_08_accounts_checkpoint.tscn"
const OBJECTS_DIR := "res://features/world/scenes/objects/"
const TOLERANCE := 0.01
const OVERLAP_TOLERANCE := 0.001
const COLOR_TOLERANCE := 0.002
## Usable floor between the side wainscots, the back wainscot and the open front edge.
const ROOM_MIN := Vector2(-6.85, -5.05)
const ROOM_MAX := Vector2(6.85, 4.45)
const LIFT_LANDING := Rect2(-6.85, 0.10, 1.40, 1.60)
## Heater covers (visible on this floor), as Rect2(x, z, width, depth) from the spec.
const HEATER_COVERS: Array[Rect2] = [
	Rect2(-6.85, -3.84, 0.25, 2.28),
	Rect2(-6.85, 2.48, 0.25, 0.96),
	Rect2(6.60, -3.79, 0.25, 1.08),
	Rect2(6.60, -1.54, 0.25, 2.68),
	Rect2(6.60, 2.31, 0.25, 1.08),
]
## The side entrance, the counter's open east gap (spec Routes).
const SIDE_ENTRANCE := Rect2(4.39, -1.20, 1.31, 1.11)
## The cart's turned footprint in the west gap, and the lanes it leaves.
const CART_FOOTPRINT := Rect2(-5.61, -1.36, 0.99, 1.31)
## Narrower than this, no one can pass the cart (the spec measures about 0.2 m each side).
const MAX_LANE := 0.4
const COPY_DIAL_PIXEL_SIZE := 0.0035

const COUNTS := {
	"office_desk.tscn": 6,
	"job_card.tscn": 1,
	"filing_cabinet.tscn": 4,
	"office_cart.tscn": 1,
	"numeric_counter.tscn": 1,
	"paper_tray.tscn": 4,
	"paper_stack.tscn": 12,
	"display_board.tscn": 1,
	"floor_planter.tscn": 4,
	"storage_shelf.tscn": 2,
	"file_folder.tscn": 3,
	"floor_lamp.tscn": 2,
	"rug.tscn": 1,
	"visitor_chair.tscn": 2,
	"side_table.tscn": 1,
	"cardboard_box.tscn": 0,
	"cardboard_box_open.tscn": 0,
	"number_token.tscn": 0,
	"office_chair.tscn": 0,
}

const POSITIONS := {
	"Props/Checkpoint/Desk1": Vector3(-3.3, 0, -0.7),
	"Props/Checkpoint/Desk2": Vector3(-1.1, 0, -0.7),
	"Props/Checkpoint/Desk3": Vector3(1.1, 0, -0.7),
	"Props/Checkpoint/Desk4": Vector3(3.3, 0, -0.7),
	"Props/Checkpoint/WorkOrder": Vector3(0, 1.348, -0.325),
	"Props/Checkpoint/GateCabinetWest": Vector3(-6.25, 0, -0.7),
	"Props/Checkpoint/GateCabinetEast": Vector3(6.15, 0, -0.7),
	"Props/Obstacle/Cart": Vector3(-5.1, 0, -0.65),
	"Props/Station/StationDeskLeft": Vector3(-1.1, 0, -2.65),
	"Props/Station/StationDeskRight": Vector3(1.1, 0, -2.65),
	"Props/Station/CopyDial": Vector3(0, 1.324, -3.025),
	"Props/Station/Tray1": Vector3(-1.0, 0.93, -2.5),
	"Props/Station/Tray2": Vector3(-0.35, 0.93, -2.5),
	"Props/Station/Tray3": Vector3(0.35, 0.93, -2.5),
	"Props/Station/Tray4": Vector3(1.0, 0.93, -2.5),
	"Props/Station/Tray1Label": Vector3(-1.0, 0.95, -2.23),
	"Props/Station/Tray2Label": Vector3(-0.35, 0.95, -2.23),
	"Props/Station/Tray3Label": Vector3(0.35, 0.95, -2.23),
	"Props/Station/Tray4Label": Vector3(1.0, 0.95, -2.23),
	"Props/InvoiceDisplay/InvoiceBoard": Vector3(0, 0, -3.85),
	"Props/Planters/PlanterBackLeft": Vector3(-3.1, 0, -4.55),
	"Props/Planters/PlanterBackRight": Vector3(3.1, 0, -4.55),
	"Props/Planters/PlanterFrontLeft": Vector3(-6.15, 0, 3.9),
	"Props/Planters/PlanterFrontRight": Vector3(6.15, 0, 3.9),
	"Props/RecordsWest/Shelf": Vector3(-4.85, 0, -4.65),
	"Props/RecordsWest/Cabinet": Vector3(-6.05, 0, -4.55),
	"Props/RecordsWest/Folder": Vector3(-5.2, 0.67, -4.65),
	"Props/RecordsEast/Shelf": Vector3(4.85, 0, -4.65),
	"Props/RecordsEast/Cabinet": Vector3(6.05, 0, -4.55),
	"Props/RecordsEast/Folder": Vector3(4.5, 1.17, -4.65),
	"Props/Arrival/FloorLamp": Vector3(-6.2, 0, 3.0),
	"Props/Waiting/Rug": Vector3(0, 0, 1.6),
	"Props/Waiting/ChairLeft": Vector3(-0.75, 0, 2.2),
	"Props/Waiting/ChairRight": Vector3(0.75, 0, 2.2),
	"Props/Waiting/SideTable": Vector3(0, 0, 2.2),
	"Props/Waiting/Folder": Vector3(0, 0.61, 2.2),
	"Props/Waiting/FloorLamp": Vector3(1.65, 0, 2.2),
}

## Turned pieces: the direction their +Z face points in the world.
const FACINGS := {
	"Props/Checkpoint/Desk1": Vector3(0, 0, 1),
	"Props/Checkpoint/WorkOrder": Vector3(0, 0.642788, 0.766044),
	"Props/Checkpoint/GateCabinetWest": Vector3(1, 0, 0),
	"Props/Checkpoint/GateCabinetEast": Vector3(-1, 0, 0),
	"Props/Obstacle/Cart": Vector3(0.207912, 0, 0.978148),
	"Props/Station/StationDeskLeft": Vector3(0, 0, -1),
	"Props/Station/StationDeskRight": Vector3(0, 0, -1),
	"Props/Station/CopyDial": Vector3(0, 0, 1),
	"Props/Waiting/ChairLeft": Vector3(0, 0, -1),
	"Props/Waiting/ChairRight": Vector3(0, 0, -1),
}

const TEXTS := {
	"Props/Checkpoint/WorkOrder/Title": "WORK ORDER",
	"Props/Checkpoint/WorkOrder/Text": "COPIES\n3",
	"Props/Station/CopyDial/Text": "0",
	"Props/Station/CopyDial/Caption": "COPIES",
	"Props/Station/Tray1Label": "1",
	"Props/Station/Tray2Label": "2",
	"Props/Station/Tray3Label": "3",
	"Props/Station/Tray4Label": "4",
	"Props/InvoiceDisplay/InvoiceBoard/Text": "INVOICE",
}

const COLORS := {
	"cloth_red": Color(0.71, 0.36, 0.31),
	"paper_warm": Color(0.957, 0.925, 0.847),
}

const FINISHES := {
	"Props/Arrival/FloorLamp/Model/floor_lamp_body": {2: "cloth_red"},
	"Props/Waiting/FloorLamp/Model/floor_lamp_body": {2: "paper_warm"},
	"Props/Waiting/ChairLeft/Model/visitor_chair_body": {3: "cloth_red"},
	"Props/Waiting/ChairRight/Model/visitor_chair_body": {3: "cloth_red"},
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
		_check_trays_empty(props, failures)
		_check_interactive(floor_scene, failures)
		_check_obstacle(props, failures)
		_check_collisions(floor_scene, props, failures)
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
	var order := props.get_node_or_null("Checkpoint/WorkOrder") as Node3D
	if order == null or not order.scale.is_equal_approx(Vector3.ONE * 2.0):
		failures.append("the work order should be a job_card at scale 2.0")
	for i in range(1, 13):
		var page := props.get_node_or_null("Station/Page%d" % i) as Node3D
		if page == null or not page.scale.is_equal_approx(Vector3.ONE):
			failures.append("Station/Page%d should be a paper_stack at scale 1" % i)


func _check_positions(floor_scene: Node, failures: Array[String]) -> void:
	var positions := POSITIONS.duplicate()
	# Page stacks: front row 1-3 and back row 4-6 from the centre outward, east block mirrored.
	var n := 1
	for side in [-1.0, 1.0]:
		for z in [-2.4, -2.65]:
			for x in [1.4, 1.7, 2.0]:
				positions["Props/Station/Page%d" % n] = Vector3(side * x, 0.93, z)
				n += 1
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
			failures.append("%s should read '%s'" % [path, TEXTS[path]])
	var digits := floor_scene.get_node_or_null("Props/Station/CopyDial/Text") as Label3D
	if digits != null and not is_equal_approx(digits.pixel_size, COPY_DIAL_PIXEL_SIZE):
		failures.append("the copy dial digits should use pixel_size %.4f" % COPY_DIAL_PIXEL_SIZE)


func _check_finishes(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in FINISHES:
		var mesh := floor_scene.get_node_or_null(path) as MeshInstance3D
		if mesh == null:
			failures.append("missing mesh " + path)
			continue
		for surface: int in FINISHES[path]:
			var name: String = FINISHES[path][surface]
			var material := mesh.get_surface_override_material(surface) as StandardMaterial3D
			if (
				material == null
				or material.resource_name != name
				or not _same_color(material.albedo_color, COLORS[name])
			):
				failures.append("%s surface %d should use %s" % [path, surface, name])


## The challenges start with every tray empty: no page stack stands inside a tray.
func _check_trays_empty(props: Node, failures: Array[String]) -> void:
	for t in range(1, 5):
		var tray := props.get_node_or_null("Station/Tray%d" % t) as Node3D
		if tray == null:
			continue
		var area := Rect2(tray.global_position.x - 0.25, tray.global_position.z - 0.2, 0.5, 0.4)
		for p in range(1, 13):
			var page := props.get_node_or_null("Station/Page%d" % p) as Node3D
			if (
				page != null
				and area.has_point(Vector2(page.global_position.x, page.global_position.z))
			):
				failures.append("Station/Page%d starts inside Tray%d" % [p, t])


func _check_interactive(floor_scene: Node, failures: Array[String]) -> void:
	var expected: Array[String] = ["Props/Checkpoint/WorkOrder", "Props/Station/CopyDial"]
	for i in range(1, 5):
		expected.append("Props/Station/Tray%d" % i)
	for i in range(1, 13):
		expected.append("Props/Station/Page%d" % i)
	expected.append("Props/InvoiceDisplay/InvoiceBoard")
	var paths: Array = floor_scene.get("interactive_objects")
	var actual: Array[String] = []
	for path: NodePath in paths:
		actual.append(str(path))
		if floor_scene.get_node_or_null(path) == null:
			failures.append("interactive object %s does not exist" % path)
	if actual != expected:
		failures.append("interactive_objects should be %s, found %s" % [expected, actual])


## The cart blocks the west gap (lanes too narrow to pass) and hides its load; the east
## gap, the side entrance, stays open.
func _check_obstacle(props: Node, failures: Array[String]) -> void:
	var load_mesh := props.get_node_or_null("Obstacle/Cart/Model/office_cart_load") as Node3D
	if load_mesh == null or load_mesh.visible:
		failures.append("the cart's office_cart_load should be hidden on this floor")
	var cart := _box(props, "Obstacle/Cart")
	var gate_west := _box(props, "Checkpoint/GateCabinetWest")
	var desk1 := _box(props, "Checkpoint/Desk1")
	var desk4 := _box(props, "Checkpoint/Desk4")
	var gate_east := _box(props, "Checkpoint/GateCabinetEast")
	if not (cart.has_volume() and gate_west.has_volume() and desk1.has_volume()):
		failures.append("the cart, west gate cabinet and Desk1 need collision boxes")
		return
	var footprint := _xz_rect(cart)
	if (
		footprint.position.distance_to(CART_FOOTPRINT.position) > TOLERANCE
		or footprint.end.distance_to(CART_FOOTPRINT.end) > TOLERANCE
	):
		failures.append("the cart covers %s, expected %s" % [footprint, CART_FOOTPRINT])
	var lanes := [cart.position.x - gate_west.end.x, desk1.position.x - cart.end.x]
	for lane: float in lanes:
		if lane <= 0.0 or lane >= MAX_LANE:
			failures.append("a west-gap lane is %.2f m, expected 0 to %.2f" % [lane, MAX_LANE])
	var entrance := gate_east.position.x - desk4.end.x
	if absf(entrance - SIDE_ENTRANCE.size.x) > TOLERANCE:
		failures.append(
			"the side entrance is %.2f m, expected %.2f" % [entrance, SIDE_ENTRANCE.size.x]
		)


func _check_collisions(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	var feet: Array[AABB] = []
	for node in _descendants(floor_scene.get_node("RoomShellArched")):
		var mesh := node as MeshInstance3D
		if mesh != null and mesh.name.ends_with("PilasterFoot"):
			feet.append(mesh.global_transform * mesh.mesh.get_aabb())
	if feet.is_empty():
		failures.append("no pilaster feet found in the room shell")
	var entrance := SIDE_ENTRANCE.grow(-TOLERANCE)
	var boxes: Array[AABB] = []
	var names: Array[String] = []
	for node in _descendants(props):
		var collision := node as CollisionShape3D
		if collision == null or collision.disabled or not collision.shape is BoxShape3D:
			continue
		var box := _world_box(collision)
		var rect := _xz_rect(box).grow(-OVERLAP_TOLERANCE)
		var label := str(props.get_path_to(collision))
		var inside := (
			box.position.x >= ROOM_MIN.x - OVERLAP_TOLERANCE
			and box.end.x <= ROOM_MAX.x + OVERLAP_TOLERANCE
			and box.position.z >= ROOM_MIN.y - OVERLAP_TOLERANCE
			and box.end.z <= ROOM_MAX.y + OVERLAP_TOLERANCE
		)
		if not inside:
			failures.append("%s leaves the room (%s)" % [label, box])
		if rect.intersects(LIFT_LANDING):
			failures.append("%s blocks the lift landing" % label)
		if rect.intersects(entrance):
			failures.append("%s blocks the side entrance" % label)
		for cover in HEATER_COVERS:
			if rect.intersects(cover):
				failures.append("%s clips a heater cover" % label)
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


func _box(props: Node, path: String) -> AABB:
	var collision := props.get_node_or_null(path + "/Body/Collision") as CollisionShape3D
	return _world_box(collision) if collision != null else AABB()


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
		print("Floor 8 props test: PASS")
		quit(0)
		return
	for failure in failures:
		push_error("Floor 8 props test: " + failure)
	print("Floor 8 props test: FAIL (%d issue(s))" % failures.size())
	quit(1)
