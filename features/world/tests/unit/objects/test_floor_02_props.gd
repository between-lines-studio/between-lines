extends SceneTree

## Headless test for floor 2's props (docs/design/rooms/floor_02_reception_desk.md, revision 4).
##
## Usage:
##   godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_02_props.gd

const FLOOR_PATH := "res://features/gameplay/scenes/levels/floor_02_reception_desk.tscn"
const OBJECTS_DIR := "res://features/world/scenes/objects/"
const TOLERANCE := 0.01
const OVERLAP_TOLERANCE := 0.001
const ROOM_MIN := Vector2(-6.7, -4.95)
const ROOM_MAX := Vector2(6.7, 4.45)
const LEG_ROOM := 0.45
## The waiting rug's front edge, and the open floor the dolly keeps from it.
const RUG_FRONT_Z := 1.04
const DOLLY_RUG_GAP := 0.45

const COUNTS := {
	"office_desk.tscn": 0,
	"registration_desk.tscn": 0,
	"reception_counter.tscn": 1,
	"paper_tray.tscn": 0,
	"badge_stand.tscn": 0,
	"badge_stand_4.tscn": 1,
	"badge_token.tscn": 1,
	"form_token.tscn": 1,
	"form_tray.tscn": 1,
	"numeric_counter.tscn": 0,
	"table_plant.tscn": 1,
	"visitor_chair.tscn": 6,
	"chair_dolly.tscn": 1,
	"low_table.tscn": 1,
	"welcome_sign.tscn": 0,
	"coat_stand.tscn": 1,
	"guest_monitor.tscn": 1,
	"badge_reader.tscn": 1,
	"display_board.tscn": 1,
	"office_chair.tscn": 1,
	"laptop.tscn": 1,
	"rug.tscn": 1,
	"floor_lamp.tscn": 2,
	"floor_arrow.tscn": 10,
	"refreshment_station.tscn": 1,
	"filing_cabinet.tscn": 1,
	"toolbox.tscn": 1,
	"step_ladder.tscn": 1,
	"guest_armchair.tscn": 0,
	"guest_token.tscn": 0,
	"visitor_token.tscn": 0,
	"paper_stack.tscn": 0,
	"file_folder.tscn": 0,
	"visitor_sheet.tscn": 0,
	"brochure_stand.tscn": 0,
	"cubicle_partition.tscn": 0,
	"cardboard_box.tscn": 0,
}

const REMOVED: Array[String] = [
	"Hana",
	"Props/ManagerCubicle",
	"Props/Reception/FormCounter",
	"Props/Reception/BadgeTrayLabel",
	"Props/Reception/BadgeReader",
	"Props/CheckIn/BadgeTable",
	"Props/CheckIn/BadgeToken1",
	"Props/CheckIn/BadgeToken5",
	"Props/Waiting/LoanNotice",
	"Props/Waiting/ChairCounter",
	"Props/Waiting/FloorLamp",
	"Props/TourPoint",
	"RoomShellLounge/WallCollision2",
]

const POSITIONS := {
	"Ana": Vector3(0, 0.12, -2.8),
	"OperationsManager": Vector3(-6.2, 0, 0.5),
	"Props/Reception/ReceptionChair": Vector3(0, 0, -2.85),
	"Props/Reception/ReceptionLaptop": Vector3(0, 0.903, -2.2625),
	"Props/Reception/BadgeTray": Vector3(-1.8, 0.9, -1.8125),
	"Props/Reception/BadgeToken": Vector3(-0.9, 0.9, -1.745),
	"Props/Reception/GuestCounter": Vector3(0, 0.9, -1.82),
	"Props/Reception/FormToken": Vector3(0.9, 0.9, -1.745),
	"Props/Reception/FormTray": Vector3(1.8, 0.9, -1.8125),
	"Props/CheckIn/DisplayBoard": Vector3(-4.65, 0, -2.0),
	"Props/CheckIn/BadgeReader": Vector3(-3.45, 0, -1.85),
	"Props/Waiting/TablePlant": Vector3(4.25, 0.45, -2.65),
	"Props/Waiting/VisitorChair1": Vector3(5.0, 0, -1.6),
	"Props/Waiting/VisitorChair2": Vector3(5.0, 0, -0.7),
	"Props/Waiting/VisitorChair3": Vector3(5.0, 0, 0.2),
	"Props/Waiting/VisitorChair4": Vector3(3.8, 0, -1.6),
	"Props/Waiting/VisitorChair5": Vector3(3.8, 0, -0.7),
	"Props/Waiting/VisitorChair6": Vector3(3.8, 0, 0.2),
	"Props/Reception/LampLeft": Vector3(-2.55, 0, -2.9),
	"Props/Reception/LampRight": Vector3(2.55, 0, -2.9),
	"Props/Waiting/ChairDolly": Vector3(4.25, 0, 2.1),
	"Props/Arrivals/CoatStand": Vector3(-4.75, 0, 2.1),
	"Props/Refreshments/RefreshmentStation": Vector3(4.15, 0, -4.7),
	"Props/BackOffice/FormsCabinet": Vector3(1.8, 0, -4.545),
	"Props/SignRepair/Toolbox": Vector3(-1.25, 0, -4.75),
	"Props/SignRepair/StepLadder": Vector3(-2.0, 0, -4.57),
	"RoomShellLounge/RunConsole": Vector3(0, 0, 2.1),
}

## Left to right along the counter front.
const FRONT_PIECES: Array[String] = [
	"BadgeTray", "BadgeToken", "GuestCounter", "FormToken", "FormTray"
]

const TEXTS := {
	"Props/CheckIn/DisplayBoard/Text": "VISITOR\nCHECK-IN",
	"Props/Waiting/ChairDolly/CountPlate/Text": "0",
	"Props/Waiting/ChairDolly/Caption": "SET OUT",
	"Props/Reception/GuestCounter/Title": "GUESTS",
	"Props/Reception/GuestCounter/Text": "0",
	"Props/Reception/BadgeTray/CountPlate/Text": "0",
	"Props/Reception/FormTray/CountPlate/Text": "0",
}

## The only labels that may show a number: the four homes of the four variables.
const DISPLAY_TEXTS: Array[String] = [
	"Reception/GuestCounter/Text",
	"Reception/BadgeTray/CountPlate/Text",
	"Reception/FormTray/CountPlate/Text",
	"Waiting/ChairDolly/CountPlate/Text",
]

const INTERACTIVE_OBJECTS: Array[String] = [
	"Props/Reception/GuestCounter",
	"Props/Reception/BadgeTray",
	"Props/Reception/BadgeToken",
	"Props/Reception/FormTray",
	"Props/Reception/FormToken",
	"Props/CheckIn/BadgeReader",
	"Props/Waiting/ChairDolly",
	"Props/Waiting/VisitorChair1",
	"Props/Waiting/VisitorChair2",
	"Props/Waiting/VisitorChair3",
	"Props/Waiting/VisitorChair4",
	"Props/Waiting/VisitorChair5",
	"Props/Waiting/VisitorChair6",
]

## Each front panel touches the counter front it sits on.
const ALLOWED_OVERLAPS: Array[String] = [
	"Reception/Counter+Reception/BadgeTray",
	"Reception/Counter+Reception/BadgeToken",
	"Reception/Counter+Reception/GuestCounter",
	"Reception/Counter+Reception/FormToken",
	"Reception/Counter+Reception/FormTray",
]

## Shell planters, pilaster feet, the living wall and the lift landing (x, z, width, depth).
const SHELL_AREAS: Array[Rect2] = [
	Rect2(-6.84, -4.94, 0.89, 0.89),
	Rect2(-5.23, -4.94, 0.87, 0.89),
	Rect2(-3.56, -4.94, 1.15, 0.89),
	Rect2(2.67, -4.94, 0.54, 0.51),
	Rect2(5.04, -4.94, 0.91, 0.89),
	Rect2(5.66, -4.94, 1.03, 0.95),
	Rect2(5.65, -4.06, 1.07, 8.09),
	Rect2(-6.78, -0.48, 0.36, 0.36),
	Rect2(-6.84, 2.50, 1.66, 1.69),
	Rect2(-6.87, -5.02, 0.25, 2.22),
	Rect2(-3.35, -5.05, 0.50, 0.12),
	Rect2(2.85, -5.05, 0.50, 0.12),
	Rect2(-6.7, 0.1, 1.5, 1.6),
]

## The floor arrows: out of the lift along z 0.9, then up the centre line.
const ARROW_BANDS: Array[Rect2] = [Rect2(-6.0, 0.65, 6.25, 0.5), Rect2(-0.3, -0.9, 0.6, 2.05)]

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
	_check_removed(floor_scene, failures)
	_check_ana(floor_scene, failures)
	_check_positions(floor_scene, failures)
	_check_counter_run(props, failures)
	_check_holders_and_chairs(props, failures)
	_check_texts(floor_scene, props, failures)
	_check_wiring(floor_scene, failures)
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


func _check_removed(floor_scene: Node, failures: Array[String]) -> void:
	for path in REMOVED:
		if floor_scene.has_node(path):
			failures.append("%s should be gone" % path)
	for node in floor_scene.find_children("*", "", true, false):
		if node.scene_file_path.ends_with("/hana.tscn"):
			failures.append("%s instances hana.tscn" % floor_scene.get_path_to(node))


func _check_ana(floor_scene: Node, failures: Array[String]) -> void:
	var ana := floor_scene.get_node_or_null("Ana") as Node3D
	if ana == null:
		failures.append("Ana is missing")
		return
	if absf(ana.global_basis.get_scale().x - 1.34) > TOLERANCE:
		failures.append("Ana should be scaled 1.34")
	if not ana.get(&"seated") or not ana.get(&"using_computer"):
		failures.append("Ana should sit and type")
	if ana.global_basis.z.normalized().distance_to(Vector3.BACK) > TOLERANCE:
		failures.append("Ana should face +Z")


func _check_positions(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in POSITIONS:
		var node := floor_scene.get_node_or_null(path) as Node3D
		if node == null:
			failures.append("%s is missing" % path)
		elif node.global_position.distance_to(POSITIONS[path]) > TOLERANCE:
			failures.append("%s is at %s" % [path, node.global_position])
	for index in range(1, 11):
		var arrow := floor_scene.get_node_or_null("Props/FloorMarkings/Arrow%d" % index) as Node3D
		var expected := Vector3(-5.8 + 0.8 * (index - 1), 0.0085, 0.9)
		if index > 7:
			expected = Vector3(0, 0.0085, 0.9 - 0.8 * (index - 8))
		if arrow == null or arrow.global_position.distance_to(expected) > TOLERANCE:
			failures.append("Arrow%d should be at %s" % [index, expected])
	var lamp_left := floor_scene.get_node_or_null("Props/Reception/LampLeft") as Node3D
	var lamp_right := floor_scene.get_node_or_null("Props/Reception/LampRight") as Node3D
	if (
		lamp_left == null
		or lamp_right == null
		or absf(lamp_left.global_position.x + lamp_right.global_position.x) > TOLERANCE
		or absf(lamp_left.global_position.z - lamp_right.global_position.z) > TOLERANCE
	):
		failures.append("the counter lamps should mirror each other about x 0")
	for index in range(1, 7):
		var chair := floor_scene.get_node_or_null("Props/Waiting/VisitorChair%d" % index) as Node3D
		if (
			chair != null
			and chair.global_basis.z.normalized().distance_to(Vector3.LEFT) > TOLERANCE
		):
			failures.append("VisitorChair%d should face -X" % index)


## The five front pieces stand side by side, each with its own front panel.
func _check_counter_run(props: Node, failures: Array[String]) -> void:
	var previous_end := -INF
	for piece_name in FRONT_PIECES:
		var piece := props.get_node_or_null("Reception/" + piece_name) as Node3D
		if piece == null:
			failures.append("%s is missing" % piece_name)
			continue
		if not piece.has_node("Body/FrontCollision"):
			failures.append("%s has no Body/FrontCollision" % piece_name)
		var bounds := _mesh_bounds(piece)
		if bounds.position.x <= previous_end:
			failures.append("%s overlaps the piece to its left" % piece_name)
		previous_end = bounds.end.x


func _check_holders_and_chairs(props: Node, failures: Array[String]) -> void:
	for holder: String in ["BadgeTray:4", "FormTray:5"]:
		var parts := holder.split(":")
		var tray := props.get_node_or_null("Reception/" + parts[0])
		if tray == null or not tray.has_node("CountPlate"):
			failures.append("%s needs a CountPlate" % parts[0])
			continue
		for index in range(1, int(parts[1]) + 2):
			if tray.has_node("DropSpot%d" % index) != (index <= int(parts[1])):
				failures.append("%s should have exactly %s drop spots" % [parts[0], parts[1]])
	for supply: String in ["BadgeToken", "FormToken"]:
		var node := props.get_node_or_null("Reception/" + supply)
		if node == null or not node.get_meta(&"endless_supply", false):
			failures.append("%s should be an endless supply" % supply)
	for index in range(1, 7):
		var chair := props.get_node_or_null("Waiting/VisitorChair%d" % index) as Node3D
		if chair == null or not chair.get_meta(&"spare_prop", false) or chair.visible:
			failures.append("VisitorChair%d should be a hidden spare" % index)
	var dolly := props.get_node_or_null("Waiting/ChairDolly")
	if dolly == null or dolly.find_children("Load*", "Node3D", true, false).size() != 6:
		failures.append("ChairDolly should carry Load1-Load6")
	if dolly == null or not dolly.get_node_or_null("CountPlate/Text") is Label3D:
		failures.append("ChairDolly needs a CountPlate/Text, the chairs home")


func _check_texts(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	for path: String in TEXTS:
		var label := floor_scene.get_node_or_null(path) as Label3D
		if label == null or label.text != TEXTS[path]:
			failures.append("%s should read '%s'" % [path, TEXTS[path].c_escape()])
	var digit := RegEx.create_from_string("\\d")
	for label in props.find_children("*", "Label3D", true, false):
		var path := str(props.get_path_to(label))
		if not DISPLAY_TEXTS.has(path) and digit.search((label as Label3D).text) != null:
			failures.append("%s shows a number" % path)


func _check_wiring(floor_scene: Node, failures: Array[String]) -> void:
	var paths: Array[String] = []
	for path: NodePath in floor_scene.get(&"interactive_objects"):
		paths.append(str(path))
		if floor_scene.get_node_or_null(path) == null:
			failures.append("interactive object %s is missing" % path)
	if paths != INTERACTIVE_OBJECTS:
		failures.append("interactive_objects should be exactly %s" % [INTERACTIVE_OBJECTS])
	var flicker := floor_scene.get_node_or_null("Flicker") as AnimationPlayer
	if flicker == null or flicker.autoplay != &"flicker" or not flicker.has_animation(&"flicker"):
		failures.append("Flicker should autoplay 'flicker'")
		return
	var track := flicker.get_animation(&"flicker").track_get_path(0)
	if floor_scene.get_node_and_resource(track)[0] == null:
		failures.append("the flicker track %s does not resolve" % track)


func _check_collisions(props: Node, failures: Array[String]) -> void:
	var boxes: Array[AABB] = []
	var names: Array[String] = []
	for node in props.find_children("*", "CollisionShape3D", true, false):
		var box := _world_box(node as CollisionShape3D)
		var prop := str(props.get_path_to(node.get_parent().get_parent()))
		var plan := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
		if (
			box.position.x < ROOM_MIN.x
			or box.position.z < ROOM_MIN.y
			or box.end.x > ROOM_MAX.x
			or box.end.z > ROOM_MAX.y
		):
			failures.append("%s leaves the usable area (%s)" % [prop, box])
		for area in SHELL_AREAS:
			if area.grow(-OVERLAP_TOLERANCE).intersects(plan):
				failures.append("%s overlaps the shell at %s" % [prop, area])
		for band in ARROW_BANDS:
			if band.intersects(plan):
				failures.append("%s stands on the arrow path" % prop)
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
		return
	_check_leg_room(boxes, names, failures)
	var dolly := boxes[names.find("Waiting/ChairDolly")]
	if dolly.position.z - RUG_FRONT_Z < DOLLY_RUG_GAP:
		failures.append("the dolly is only %.2f m from the rug" % (dolly.position.z - RUG_FRONT_Z))


## Each chair faces -X: nothing may stand within LEG_ROOM in front of it.
func _check_leg_room(boxes: Array[AABB], names: Array[String], failures: Array[String]) -> void:
	for index in range(1, 7):
		var chair := boxes[names.find("Waiting/VisitorChair%d" % index)]
		var space := AABB(
			Vector3(chair.position.x - LEG_ROOM, 0, chair.position.z),
			Vector3(LEG_ROOM, 1, chair.size.z)
		)
		for i in boxes.size():
			if boxes[i] != chair and boxes[i].grow(-OVERLAP_TOLERANCE).intersects(space):
				failures.append("VisitorChair%d has no leg room (%s)" % [index, names[i]])


func _mesh_bounds(piece: Node3D) -> AABB:
	var bounds := AABB()
	var first := true
	for mesh: MeshInstance3D in piece.find_children("*", "MeshInstance3D", true, false):
		var box := mesh.global_transform * mesh.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	return bounds


func _world_box(collision: CollisionShape3D) -> AABB:
	var size := (collision.shape as BoxShape3D).size
	return collision.global_transform * AABB(-size * 0.5, size)


func _finish(failures: Array[String]) -> void:
	if failures.is_empty():
		print("Floor 2 props test: PASS")
		quit(0)
		return
	for failure in failures:
		push_error("Floor 2 props test: " + failure)
	print("Floor 2 props test: FAIL (%d issue(s))" % failures.size())
	quit(1)
