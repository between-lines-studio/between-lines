extends SceneTree

## Headless test for floor 1's props (docs/design/rooms/floor_01_guest_area.md, revision 14).
##
## Usage:
##   godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_01_props.gd

const FLOOR_PATH := "res://features/gameplay/scenes/levels/floor_01_guest_area.tscn"
const OBJECTS_DIR := "res://features/world/scenes/objects/"
const TOLERANCE := 0.01
const OVERLAP_TOLERANCE := 0.001
const ROOM_MIN := Vector2(-6.7, -4.95)
const ROOM_MAX := Vector2(6.7, 4.45)
## Room-side edge of the right lift jamb, whose trim reaches z 0.17.
const LIFT_JAMB_Z := 0.17
const MIN_DOOR_GAP := 0.80
## The seam between the two lift door leaves, and the left jamb.
const LEFT_DOOR := Vector2(0.90, 1.64)

const COUNTS := {
	"visitor_chair.tscn": 0,
	"guest_armchair.tscn": 8,
	"guest_token.tscn": 0,
	"badge_token.tscn": 1,
	"visitor_token.tscn": 1,
	"paper_tray.tscn": 0,
	"badge_stand.tscn": 1,
	"visitor_sheet.tscn": 1,
	"registration_desk.tscn": 2,
	"registration_monitor.tscn": 1,
	"registration_counter.tscn": 3,
	"display_board.tscn": 0,
	"office_trolley.tscn": 1,
	"low_table.tscn": 1,
	"floor_lamp.tscn": 4,
	"side_table.tscn": 3,
	"refreshment_station.tscn": 1,
	"welcome_sign.tscn": 0,
	"welcome_mat.tscn": 1,
	"tower_model.tscn": 1,
	"table_plant.tscn": 2,
	"storage_shelf.tscn": 1,
	"rug.tscn": 2,
	"office_desk.tscn": 0,
	"office_chair.tscn": 0,
	"cubicle_partition.tscn": 0,
	"coat_stand.tscn": 1,
	"brochure_stand.tscn": 1,
}

const TEXTS := {
	"Props/Register/GuestCounter/Title": "REGISTRATION",
	"Props/Register/GuestCounter/Caption": "COUNT",
	"Props/Register/NumericCounter/Text": "--",
	"Props/Welcome/WelcomeMat/Title": "WELCOME",
}

## Chairs 1-8 in the order they are set out: the two sides, then the back.
const CHAIR_FACINGS: Array[Vector3] = [
	Vector3.RIGHT,
	Vector3.RIGHT,
	Vector3.LEFT,
	Vector3.LEFT,
	Vector3.RIGHT,
	Vector3.LEFT,
	Vector3.BACK,
	Vector3.BACK,
]

const PROMPT_LABELS := {
	"Props/Seating/VisitorChair1": "Visitor Chairs",
	"Props/Register/GuestCounter": "Registration",
	"Props/Reception/BadgeTray": "Badge Stand",
	"Props/Reception/VisitorTray": "Sign-in Sheet",
}

const POSITIONS := {
	"Props/Register/GuestCounter": Vector3(-4.2, 0.90, -0.95),
	"Props/Register/NumericCounter": Vector3(-3.75, 1.284, -0.884),
	"Props/Reception/BadgeTray": Vector3(-2.4975, 0.903, -0.95),
	"Props/Reception/VisitorTray": Vector3(-1.7025, 0.900, -0.95),
	"Props/TokenSupply/BadgeToken": Vector3(-3.0975, 0.903, -0.77),
	"Props/TokenSupply/VisitorToken": Vector3(-1.1025, 0.900, -0.77),
	"Props/Obstacle/OfficeTrolley": Vector3(-5.9, 0, 1.40),
	"RoomShellLounge/RunConsole": Vector3(-0.5, 0, 2.9),
	"Pip": Vector3(0.72, 0, 3.4),
	"Props/Welcome/WelcomeMat": Vector3(-4.75, 0, 0.55),
	"Props/Cloakroom/CoatStand": Vector3(-5.35, 0, -3.1),
	"Props/Cloakroom/BrochureStand": Vector3(-3.955, 0, -3.1),
}

## Boxes that touch by design: panels set 5 mm into the desk they belong to.
const ALLOWED_OVERLAPS: Array[String] = [
	"Register/RegistrationDesk+Register/GuestCounter",
	"Reception/OfficeDesk+Reception/BadgeTray",
	"Reception/OfficeDesk+Reception/VisitorTray",
	"Reception/OfficeDesk+TokenSupply/BadgeToken",
	"Reception/OfficeDesk+TokenSupply/VisitorToken",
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
	var props := floor_scene.get_node("Props") as Node3D
	_check_counts(props, failures)
	_check_nodes(floor_scene, failures)
	_check_chairs(props, failures)
	_check_trolley(props, failures)
	_check_collisions(props, failures)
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


func _check_nodes(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in POSITIONS:
		var node := floor_scene.get_node_or_null(path) as Node3D
		if node == null:
			failures.append("%s is missing" % path)
		elif node.global_position.distance_to(POSITIONS[path]) > TOLERANCE:
			failures.append("%s is at %s" % [path, node.global_position])
	for path: String in TEXTS:
		var label := floor_scene.get_node_or_null(path) as Label3D
		if label == null or label.text != TEXTS[path]:
			failures.append("%s should read '%s'" % [path, TEXTS[path]])
	for path: String in PROMPT_LABELS:
		var node := floor_scene.get_node_or_null(path)
		if node == null or node.get_meta(&"object_label", "") != PROMPT_LABELS[path]:
			failures.append("%s should be labelled '%s'" % [path, PROMPT_LABELS[path]])
	if floor_scene.has_node("Props/Register/GuestCounter/Text"):
		failures.append("the registration screen must have no Text child, or the count starts at 0")
	for path: String in ["BadgeTray", "VisitorTray"]:
		for index in range(1, 4):
			if not floor_scene.has_node("Props/Reception/%s/DropSpot%d" % [path, index]):
				failures.append("%s has no DropSpot%d" % [path, index])
		if not floor_scene.has_node("Props/Reception/%s/CountPlate/Text" % path):
			failures.append("%s has no count plate" % path)
	for path: String in ["BadgeToken", "VisitorToken"]:
		var supply := floor_scene.get_node_or_null("Props/TokenSupply/" + path)
		if supply == null or not supply.get_meta(&"endless_supply", false):
			failures.append("%s should be an endless supply" % path)
	for path: NodePath in floor_scene.get(&"interactive_objects"):
		if floor_scene.get_node_or_null(path) == null:
			failures.append("interactive object %s is missing" % path)


func _check_chairs(props: Node, failures: Array[String]) -> void:
	for index in range(1, 9):
		var chair := props.get_node_or_null("Seating/VisitorChair%d" % index) as Node3D
		var facing: Vector3 = CHAIR_FACINGS[index - 1]
		if chair == null or chair.global_basis.z.normalized().distance_to(facing) > TOLERANCE:
			failures.append("VisitorChair%d should face into the group" % index)
		elif chair.visible != (index == 1):
			failures.append("only VisitorChair1 should show at the start")


func _check_trolley(props: Node, failures: Array[String]) -> void:
	var box := _world_box(
		props.get_node("Obstacle/OfficeTrolley/Body/Collision") as CollisionShape3D
	)
	var gap := box.position.z - LIFT_JAMB_Z
	if gap < MIN_DOOR_GAP:
		failures.append("the right lift door leaves only %.2f m" % gap)
	if box.position.z > LEFT_DOOR.x + 0.1 or box.end.z < LEFT_DOOR.y:
		failures.append("the trolley should cover the left lift door (%s)" % box)


func _check_collisions(props: Node, failures: Array[String]) -> void:
	var boxes: Array[AABB] = []
	var names: Array[String] = []
	for node in props.find_children("*", "CollisionShape3D", true, false):
		var box := _world_box(node as CollisionShape3D)
		var prop := str(props.get_path_to(node.get_parent().get_parent()))
		if (
			box.position.x < ROOM_MIN.x
			or box.position.z < ROOM_MIN.y
			or box.end.x > ROOM_MAX.x
			or box.end.z > ROOM_MAX.y
		):
			failures.append("%s leaves the usable area (%s)" % [prop, box])
		for i in boxes.size():
			if (
				boxes[i].grow(-OVERLAP_TOLERANCE).intersects(box)
				and not ALLOWED_OVERLAPS.has(names[i] + "+" + prop)
			):
				failures.append("%s overlaps %s" % [prop, names[i]])
		boxes.append(box)
		names.append(prop)
	if boxes.is_empty():
		failures.append("no collision boxes found under Props")


func _world_box(collision: CollisionShape3D) -> AABB:
	var size := (collision.shape as BoxShape3D).size
	return collision.global_transform * AABB(-size * 0.5, size)


func _finish(failures: Array[String]) -> void:
	if failures.is_empty():
		print("Floor 1 props test: PASS")
		quit(0)
		return
	for failure in failures:
		push_error("Floor 1 props test: " + failure)
	print("Floor 1 props test: FAIL (%d issue(s))" % failures.size())
	quit(1)
