extends SceneTree

## Headless test for floor 4's props, revision 5 (docs/design/rooms/floor_04_supply_counter.md).
##
## Checks the six containers (variable keys, kinds, drop spots, hidden numbers, no captions),
## that the three shelf rows bind from inside the instanced supply shelf, that every supply
## is finite and exact except the endless empty box, that stacked supplies have no colliders
## and are listed top item first, the interactive list, the finishes that keep sage at three,
## the obstacle pallet shutting the short aisle, the working forms clerk, that every enabled
## collision box stays inside the room, clears the pilaster feet and the lift landing and
## overlaps no other box, that each walkthrough stand spot is free and in reach, and that a
## colliding OperationsManager starts at the lift.
##
## Usage:
##   godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_04_props.gd

const FLOOR_PATH := "res://features/gameplay/scenes/levels/floor_04_supply_counter.tscn"
const OBJECTS_DIR := "res://features/world/scenes/objects/"
const MATERIALS_DIR := "res://features/world/resources/office/materials/"
const TOLERANCE := 0.01
const OVERLAP_TOLERANCE := 0.001

## The wainscot faces. The floor hides the heater covers, so the spec's x ±6.60 is not
## a wall here; the pilaster feet are checked separately.
const ROOM_MIN := Vector2(-6.85, -5.05)
const ROOM_MAX := Vector2(6.85, 4.45)
const LIFT_LANDING_MIN := Vector2(-6.85, 0.1)
const LIFT_LANDING_MAX := Vector2(-5.45, 1.7)
## The player's body is 0.44 m wide; a narrower gap beside the pallet is shut.
const PLAYER_WIDTH := 0.44

const COUNTS := {
	"open_rack.tscn": 2,
	"supply_shelf.tscn": 1,
	"side_table.tscn": 2,
	"floor_lamp.tscn": 3,
	"office_trolley.tscn": 1,
	"cardboard_box_open.tscn": 1,
	"file_folder.tscn": 6,
	"paper_ream.tscn": 5,
	"pen_box.tscn": 2,
	"staple_box.tscn": 3,
	"form_tray.tscn": 1,
	"form_token.tscn": 7,
	"parcel_token.tscn": 1,
	"paper_tray.tscn": 1,
	"job_card.tscn": 1,
	"laptop.tscn": 2,
	"table_plant.tscn": 6,
	"cardboard_box.tscn": 9,
	"pallet.tscn": 1,
	"office_desk.tscn": 4,
	"work_table.tscn": 1,
	"rug.tscn": 1,
	"office_pier.tscn": 2,
	"floor_planter.tscn": 3,
	"filing_cabinet.tscn": 1,
	"cubicle_workstation.tscn": 2,
	"cubicle_partition.tscn": 4,
	"office_chair.tscn": 2,
	"paper_stack.tscn": 0,
	"welcome_mat.tscn": 0,
	"storage_shelf.tscn": 0,
	"office_cart.tscn": 0,
	"storage_bin.tscn": 0,
	"numeric_counter.tscn": 0,
	"display_board.tscn": 0,
}

const SHELF := "Props/DeliveryBay/SupplyShelf"
## Container: variable_key, object_label, drop spots, expected answer.
const CONTAINERS := {
	"Props/DeliveryBay/SupplyShelf/ReamTray": ["paper_reams", "Paper Shelf", 5, 5],
	"Props/FormsDesk/FormTray": ["visitor_forms", "Forms Tray", 7, 7],
	"Props/DeliveryBay/SupplyShelf/PenBoxTray": ["pen_boxes", "Pen Shelf", 2, 2],
	"Props/DeliveryBay/SupplyShelf/StapleBoxTray": ["staple_boxes", "Staple Shelf", 3, 3],
	"Props/SupplyCounter/BoxTray": ["boxes_delivered", "Received Tray", 7, 5],
	"Props/DeliveryBay/FolderTray": ["manila_folders", "Folder Shelf", 7, 6],
}
## Shelf row, the GLB mesh it shows, and the item scene that belongs on it.
const ROWS := {
	"ReamTray": ["supply_shelf_row_1", "paper_ream.tscn"],
	"PenBoxTray": ["supply_shelf_row_2", "pen_box.tscn"],
	"StapleBoxTray": ["supply_shelf_row_3", "staple_box.tscn"],
}

## World y of the first and last drop spot, and the world scale items land at.
const SPOT_SPANS := {
	"Props/DeliveryBay/SupplyShelf/ReamTray": [1.24, 1.52, 1.0],
	"Props/DeliveryBay/SupplyShelf/PenBoxTray": [0.70, 0.70, 1.0],
	"Props/DeliveryBay/SupplyShelf/StapleBoxTray": [0.16, 0.16, 1.0],
	"Props/SupplyCounter/BoxTray": [1.357, 1.885, 1.1],
	"Props/DeliveryBay/FolderTray": [1.26, 1.374, 0.85],
}

## Supply label to the number of items: "what's left", "what came in", "found".
const SUPPLY_LABELS := {
	"Leftover Ream": 3,
	"Delivered Ream": 2,
	"Leftover Form": 4,
	"New Form": 3,
	"Pen Box": 2,
	"Staple Box": 3,
	"Empty Box": 1,
	"Leftover Folder": 2,
	"Delivered Folder": 3,
	"Found Folder": 1,
}
const ENDLESS := ["Props/SupplyCounter/BoxToken"]
const SUPPLY_SCENES := [
	"paper_ream.tscn",
	"pen_box.tscn",
	"staple_box.tscn",
	"form_token.tscn",
	"file_folder.tscn",
	"parcel_token.tscn",
]

## The spec's FloorObjectConfig.interactive_objects, in order (top of each stack first).
const INTERACTIVE := [
	"Props/DeliveryBay/SupplyShelf/ReamTray",
	"Props/DeliveryBay/ReamToken3",
	"Props/DeliveryBay/ReamToken2",
	"Props/DeliveryBay/ReamToken",
	"Props/DeliveryBay/ReamToken4",
	"Props/DeliveryBay/ReamToken5",
	"Props/FormsDesk/FormTray",
	"Props/FormsDesk/FormToken4",
	"Props/FormsDesk/FormToken3",
	"Props/FormsDesk/FormToken2",
	"Props/FormsDesk/FormToken",
	"Props/FormsDesk/FormToken7",
	"Props/FormsDesk/FormToken6",
	"Props/FormsDesk/FormToken5",
	"Props/DeliveryBay/SupplyShelf/PenBoxTray",
	"Props/DeliveryBay/PenBoxToken2",
	"Props/DeliveryBay/PenBoxToken",
	"Props/DeliveryBay/SupplyShelf/StapleBoxTray",
	"Props/DeliveryBay/StapleBoxToken3",
	"Props/DeliveryBay/StapleBoxToken2",
	"Props/DeliveryBay/StapleBoxToken",
	"Props/SupplyCounter/BoxTray",
	"Props/SupplyCounter/BoxToken",
	"Props/DeliveryBay/FolderTray",
	"Props/DeliveryBay/FolderToken2",
	"Props/DeliveryBay/FolderToken",
	"Props/DeliveryBay/FolderToken3",
	"Props/DeliveryBay/FolderToken4",
	"Props/DeliveryBay/FolderToken5",
	"Props/DeliveryBay/FolderToken6",
]
const FORBIDDEN_IDS := ["dolly", "counter", "gate", "reader", "board"]

## World positions from the spec's Layout table.
const POSITIONS := {
	"Props/IntakeTable/WorkTable": Vector3(-4.4, 0, -0.75),
	"Props/IntakeTable/TablePlant": Vector3(-4.7, 0.93, -1.65),
	"Props/IntakeTable/LogLaptop": Vector3(-4.25, 0.93, -0.45),
	"Props/Obstacle/Pallet": Vector3(-6.05, 0, -0.75),
	"Props/DeliveryBay/BayLamp": Vector3(-6.3, 0, -4.55),
	"Props/DeliveryBay/FolderStand": Vector3(-5.75, 0, -4.66),
	"Props/DeliveryBay/FolderToken": Vector3(-5.75, 0.42, -4.547),
	"Props/DeliveryBay/FolderTray": Vector3(-4.9, 0, -4.66),
	"Props/DeliveryBay/Trolley": Vector3(-3.5, 0, -4.1),
	"Props/DeliveryBay/FolderBox": Vector3(-3.58, 0.31, -4.085),
	"Props/DeliveryBay/FolderToken3": Vector3(-3.58, 0.42, -3.9765),
	"Props/DeliveryBay/FolderToken6": Vector3(-4.135, 0.03, -4.62),
	"Props/DeliveryBay/ReamToken4": Vector3(-3.3, 0.38, -4.54),
	"Props/DeliveryBay/ReamToken5": Vector3(-3.3, 0.31, -4.54),
	"Props/DeliveryBay/PenBoxToken": Vector3(-3.19, 0.31, -4.1),
	"Props/DeliveryBay/PenBoxToken2": Vector3(-3.19, 0.37, -4.1),
	"Props/DeliveryBay/StapleBoxToken": Vector3(-3.21, 0.31, -3.74),
	"Props/DeliveryBay/StapleBoxToken3": Vector3(-3.21, 0.55, -3.74),
	"Props/DeliveryBay/SupplyShelf": Vector3(-2.1, 0, -4.66),
	"Props/DeliveryBay/SupplyShelf/ReamTray": Vector3(-2.1, 1.24, -4.66),
	"Props/DeliveryBay/SupplyShelf/PenBoxTray": Vector3(-2.1, 0.7, -4.66),
	"Props/DeliveryBay/SupplyShelf/StapleBoxTray": Vector3(-2.1, 0.16, -4.66),
	"Props/DeliveryBay/ReamStand": Vector3(-1.25, 0, -4.66),
	"Props/DeliveryBay/ReamToken": Vector3(-1.25, 0.4, -4.66),
	"Props/DeliveryBay/ReamToken3": Vector3(-1.25, 0.54, -4.66),
	"Props/SupplyCounter/DeskLeft": Vector3(-1.11, 0, -2.0),
	"Props/SupplyCounter/DeskRight": Vector3(1.11, 0, -2.0),
	"Props/SupplyCounter/BoxTray": Vector3(0, 1.32375, -1.625),
	"Props/SupplyCounter/DeliveryNote": Vector3(-0.6, 1.32375, -1.45),
	"Props/SupplyCounter/BoxToken": Vector3(0.6, 1.32375, -1.55),
	"Props/SupplyCounter/DeskPlantLeft": Vector3(-1.65, 0.93, -2.15),
	"Props/SupplyCounter/DeskPlantRight": Vector3(1.65, 0.93, -2.15),
	"Props/Piers/PierLeft": Vector3(-3.0, 0, 1.4),
	"Props/Piers/PierRight": Vector3(3.0, 0, 1.4),
	"Props/BackStock/OpenRack": Vector3(4.9, 0, -4.65),
	"Props/BackStock/FilingCabinet": Vector3(6.24, 0, -2.1),
	"Props/CubicleRear/Workstation": Vector3(4.3, 0, -2.1),
	"Props/CubicleFront/Workstation": Vector3(4.3, 0, 0.05),
	"Props/FormsDesk/FormTray": Vector3(4.55, 1.324, 0.425),
	"Props/FormsDesk/FormToken": Vector3(3.95, 1.324, 0.425),
	"Props/FormsDesk/FormToken4": Vector3(3.95, 1.36, 0.425),
	"Props/FormsDesk/FormToken5": Vector3(5.15, 1.324, 0.425),
	"Props/FormsDesk/FormsLaptop": Vector3(4.3, 0.93, -0.1),
	"Props/Planters/PlanterFrontLeft": Vector3(-6.2, 0, 3.85),
	"Props/Planters/PlanterFrontRight": Vector3(6.2, 0, 3.85),
	"Props/Planters/PlanterBackRight": Vector3(6.2, 0, -4.55),
	"Props/ArrivalCorner/FloorLamp": Vector3(-6.25, 0, 2.95),
	"Props/RightCorner/FloorLamp": Vector3(6.25, 0, 2.95),
	"Coworkers/RearClerk": Vector3(4.3, 0.12, -2.9),
	"Coworkers/FrontClerk": Vector3(4.3, 0.12, -0.75),
}

## Turned pieces and the world direction of their local +Z.
const FACINGS := {
	"Props/IntakeTable/WorkTable": Vector3(1, 0, 0),
	"Props/IntakeTable/LogLaptop": Vector3(-1, 0, 0),
	"Props/Obstacle/Pallet": Vector3(1, 0, 0),
	"Props/BackStock/FilingCabinet": Vector3(-1, 0, 0),
	"Props/DeliveryBay/ReamToken4": Vector3(0, 0, 1),
	"Props/DeliveryBay/Trolley": Vector3(0, 0, 1),
	"Props/DeliveryBay/PenBoxToken": Vector3(1, 0, 0),
	"Props/SupplyCounter/DeliveryNote": Vector3(0, 0.642788, 0.766044),
	"Props/FormsDesk/FormsLaptop": Vector3(0, 0, 1),
}

const PIER_SURFACES := {0: "Office_Pilaster", 1: "Office_Trim", 2: "Office_ArchStone"}
const PIERS := ["Props/Piers/PierLeft", "Props/Piers/PierRight"]
const LAMP_SHADES := [
	"Props/DeliveryBay/BayLamp/Model/floor_lamp_body",
	"Props/ArrivalCorner/FloorLamp/Model/floor_lamp_body",
	"Props/RightCorner/FloorLamp/Model/floor_lamp_body",
]
const PAPER_WARM := Color("#f4ecd8")
const WOOD_WARM := Color("#a86e3c")
const WOOD_INK_TRIM := Color("#5a3a22")
const COLOR_TOLERANCE := 0.002
const RACK_BOXES := ["StockBox1", "StockBox2", "StockBox3", "StockBox4", "StockBox5", "StockBox6"]

## The walkthrough's stand spots and what each must reach (paths under Props).
const STANDS := {
	Vector2(-1.50, -4.20): ["DeliveryBay/SupplyShelf/ReamTray", "DeliveryBay/ReamToken3"],
	Vector2(-2.85, -4.10):
	[
		"DeliveryBay/SupplyShelf/ReamTray",
		"DeliveryBay/SupplyShelf/PenBoxTray",
		"DeliveryBay/SupplyShelf/StapleBoxTray",
		"DeliveryBay/ReamToken4",
		"DeliveryBay/ReamToken5",
		"DeliveryBay/PenBoxToken2",
		"DeliveryBay/StapleBoxToken3",
	],
	# The spec's (0.30, -1.17) is 0.215 m from the desk front; the body stops 5 mm south.
	Vector2(0.30, -1.16): ["SupplyCounter/BoxTray", "SupplyCounter/BoxToken"],
	Vector2(4.00, 0.95): ["FormsDesk/FormTray", "FormsDesk/FormToken4"],
	Vector2(5.10, 0.95): ["FormsDesk/FormTray", "FormsDesk/FormToken7"],
	Vector2(-5.49, -4.23): ["DeliveryBay/FolderTray", "DeliveryBay/FolderToken2"],
	Vector2(-4.14, -4.23):
	["DeliveryBay/FolderTray", "DeliveryBay/FolderToken3", "DeliveryBay/FolderToken6"],
}
const REACH := 0.5
const PLAYER_RADIUS := 0.22
const PLAYER_SPAWN := Vector3(-6.2, 0, 0.5)
## The pier hides anything on the forms desk ledge west of this x from the camera.
const PIER_SIGHT_X := 3.80
## The bay stand where the body stops beside the trolley, and the trolley lots top first.
const BAY_STAND := Vector3(-2.85, 0, -4.10)
const LEFTOVER_REAMS: Array[StringName] = [&"ream_token_3", &"ream_token_2", &"ream_token"]
const TROLLEY_LOTS := {
	&"ream": [&"ream_token_4", &"ream_token_5"],
	&"pen_box": [&"pen_box_token_2", &"pen_box_token"],
	&"staple_box": [&"staple_box_token_3", &"staple_box_token_2", &"staple_box_token"],
}
## C4 stands (where the body stops) and the folder lots, top first.
const C4_BOX_STAND := Vector3(-4.14, 0, -4.23)
const C4_LEFTOVER_STAND := Vector3(-5.49, 0, -4.23)
const FOLDER_LOTS := {
	&"box": [&"folder_token_3", &"folder_token_4", &"folder_token_5"],
	&"found": [&"folder_token_6"],
	&"stand": [&"folder_token_2", &"folder_token"],
}
const FACINGS_8: Array[Vector2] = [
	Vector2(0, -1),
	Vector2(0.7071, -0.7071),
	Vector2(1, 0),
	Vector2(0.7071, 0.7071),
	Vector2(0, 1),
	Vector2(-0.7071, 0.7071),
	Vector2(-1, 0),
	Vector2(-0.7071, -0.7071),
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
		_check_containers(floor_scene, props, failures)
		_check_shelf(floor_scene, failures)
		_check_supplies(floor_scene, props, failures)
		_check_interactive(floor_scene, failures)
		_check_finishes(floor_scene, failures)
		_check_obstacle(floor_scene, failures)
		_check_clerks(floor_scene, failures)
		_check_collisions(floor_scene, props, failures)
		_check_stands(props, failures)
	_check_player(floor_scene, failures)
	_check_binding(floor_scene, failures)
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
			failures.append("missing " + path)
		elif node.global_position.distance_to(POSITIONS[path]) > TOLERANCE:
			failures.append(
				"%s is at %s, expected %s" % [path, node.global_position, POSITIONS[path]]
			)
	for path: String in FACINGS:
		var node := floor_scene.get_node_or_null(path) as Node3D
		if node == null:
			continue
		var facing := node.global_basis.z.normalized()
		if facing.distance_to(FACINGS[path]) > TOLERANCE:
			failures.append("%s faces %s, expected %s" % [path, facing, FACINGS[path]])


func _check_containers(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	var kinds: Array[String] = []
	for path: String in CONTAINERS:
		var spec: Array = CONTAINERS[path]
		var node := floor_scene.get_node_or_null(path) as Node3D
		if node == null:
			failures.append("missing container " + path)
			continue
		var kind := _kind(node, "_tray")
		if kind.is_empty() or kind in kinds:
			failures.append("%s needs its own tray kind, got '%s'" % [path, kind])
		kinds.append(kind)
		if str(node.get_meta(&"variable_key", "")) != spec[0]:
			failures.append("%s should have variable_key %s" % [path, spec[0]])
		if str(node.get_meta(&"object_label", "")) != spec[1]:
			failures.append("%s should be labelled %s" % [path, spec[1]])
		if not node.get_meta(&"hide_value_readout", false):
			failures.append("%s should hide its hover number; the pile is the number" % path)
		if node.get_meta(&"endless_supply", false):
			failures.append("%s is a container, not a supply" % path)
		var plate := node.get_node_or_null("CountPlate") as Node3D
		if plate != null and plate.visible:
			failures.append("%s shows its count plate; the pile is the number" % path)
		_check_drop_spots(node, path, spec[2], spec[3], failures)
	# User decision 1: no floating captions anywhere; the hover name is the fallback.
	for node in _descendants(props):
		var label := node as Label3D
		if label != null and label.is_visible_in_tree() and not label.text.strip_edges().is_empty():
			failures.append("%s shows the caption '%s'" % [props.get_path_to(label), label.text])


func _check_drop_spots(
	node: Node3D, path: String, expected: int, answer: int, failures: Array[String]
) -> void:
	var spots: Array[Node3D] = []
	while node.has_node("DropSpot%d" % (spots.size() + 1)):
		spots.append(node.get_node("DropSpot%d" % (spots.size() + 1)) as Node3D)
	if spots.size() != expected or spots.size() < answer:
		failures.append("%s has %d drop spots, expected %d" % [path, spots.size(), expected])
		return
	if not SPOT_SPANS.has(path):
		return
	var span: Array = SPOT_SPANS[path]
	var first := spots[0].global_position.y
	var last := spots[spots.size() - 1].global_position.y
	if absf(first - span[0]) > TOLERANCE or absf(last - span[1]) > TOLERANCE:
		failures.append("%s pile spans y %.3f to %.3f, expected %s" % [path, first, last, span])
	for spot in spots:
		if absf(spot.global_basis.get_scale().x - span[2]) > TOLERANCE:
			failures.append("%s drop spots should land items at scale %.2f" % [path, span[2]])
			break


## Each row shows only its own board, the frame shows only the posts and back, the one
## collider sits on the shelf root, and an item on a row's spots fits under the row above.
func _check_shelf(floor_scene: Node, failures: Array[String]) -> void:
	var shelf := floor_scene.get_node_or_null(SHELF) as Node3D
	if shelf == null:
		failures.append("missing " + SHELF)
		return
	var frame_meshes := _visible_meshes(shelf.get_node("Model"))
	if frame_meshes != ["supply_shelf_frame"]:
		failures.append("the shelf Model should show only the frame, shows %s" % [frame_meshes])
	var row_tops: Array[float] = []
	for row: String in ROWS:
		var tray := shelf.get_node_or_null(row) as Node3D
		if tray == null:
			continue
		row_tops.append(tray.global_position.y)
		var shown := _visible_meshes(tray)
		if shown != [ROWS[row][0]]:
			failures.append("%s should show only %s, shows %s" % [row, ROWS[row][0], shown])
		for node in _descendants(tray):
			if node is CollisionObject3D or node is CollisionShape3D:
				failures.append("%s has a collider; only the shelf root may" % row)
				break
	# The rows' keys live in supply_shelf.tscn, so a floor re-save cannot drop them.
	var own := (load(OBJECTS_DIR + "supply_shelf.tscn") as PackedScene).instantiate()
	for row: String in ROWS:
		var spec: Array = CONTAINERS[SHELF + "/" + row]
		var node := own.get_node(row)
		if (
			node.get_meta(&"variable_key", "") != spec[0]
			or node.get_meta(&"object_label", "") != spec[1]
		):
			failures.append("supply_shelf.tscn should set %s's variable_key and label" % row)
	own.free()
	var bodies := 0
	for node in _descendants(shelf):
		if node is CollisionShape3D:
			bodies += 1
	if bodies != 1 or shelf.get_node_or_null("Body/Collision") == null:
		failures.append("the supply shelf needs exactly one collider, on its root Body")
	# Rows are listed top first: an item on row i+1 must clear the board of row i.
	for index in range(1, row_tops.size()):
		var row: String = ROWS.keys()[index]
		var scene := load(OBJECTS_DIR + ROWS[row][1]) as PackedScene
		var item := scene.instantiate() as Node3D
		root.add_child(item)
		var height := _mesh_box(item).size.y
		item.free()
		if row_tops[index] + height > row_tops[index - 1] - 0.06:
			failures.append("a %s does not fit under the row above" % ROWS[row][1])


func _check_supplies(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	var counts := {}
	var fed := {}
	for path: String in INTERACTIVE:
		var node := floor_scene.get_node_or_null(path) as Node3D
		if node == null or not String(node.name).contains("Token"):
			continue
		var label := str(node.get_meta(&"object_label", ""))
		counts[label] = int(counts.get(label, 0)) + 1
		var kind := _kind(node, "_token")
		fed[kind] = int(fed.get(kind, 0)) + 1
		var endless := bool(node.get_meta(&"endless_supply", false))
		if endless != (path in ENDLESS):
			failures.append("%s should be %s" % [path, "endless" if not endless else "finite"])
		for child in _descendants(node):
			if child is CollisionObject3D or child is CollisionShape3D:
				failures.append("%s should have no collider of its own" % path)
				break
	for label: String in SUPPLY_LABELS:
		if int(counts.get(label, 0)) != SUPPLY_LABELS[label]:
			failures.append(
				"expected %d '%s', found %s" % [SUPPLY_LABELS[label], label, counts.get(label, 0)]
			)
	# Finite supplies are exact: every container's kind is fed by exactly its answer.
	for path: String in CONTAINERS:
		var node := floor_scene.get_node_or_null(path)
		if node == null or path == "Props/SupplyCounter/BoxTray":
			continue
		var kind := _kind(node, "_tray")
		if int(fed.get(kind, 0)) != CONTAINERS[path][3]:
			failures.append(
				"%s is fed %s items, expected %d" % [path, fed.get(kind, 0), CONTAINERS[path][3]]
			)
	# The packaging is the label: each row's kind uses its own model.
	for row: String in ROWS:
		var kind := row.to_snake_case().trim_suffix("_tray")
		for path: String in INTERACTIVE:
			var node := floor_scene.get_node_or_null(path)
			if node != null and _kind(node, "_token") == kind:
				if node.scene_file_path.get_file() != ROWS[row][1]:
					failures.append("%s should be a %s" % [path, ROWS[row][1]])
	# R7: every ream, form, folder and small box in the room is a counted supply.
	for node in _descendants(props):
		if node.scene_file_path.get_file() in SUPPLY_SCENES:
			if not str(floor_scene.get_path_to(node)) in INTERACTIVE:
				failures.append("%s would read as a counted item" % node.name)
	var load_mesh := floor_scene.get_node_or_null(
		"Props/DeliveryBay/Trolley/Model/office_trolley_load"
	)
	if load_mesh == null or (load_mesh as Node3D).visible:
		failures.append("the trolley's built-in load should be hidden")
	var box_body := floor_scene.get_node_or_null("Props/DeliveryBay/FolderBox/Body/Collision")
	if box_body == null or not (box_body as CollisionShape3D).disabled:
		failures.append("the folder box on the trolley should have its collision off")
	# Every forms-desk ledge item starts east of the pier's sight line.
	for path in ["Props/FormsDesk/FormTray", "Props/FormsDesk/FormToken"]:
		var node := floor_scene.get_node_or_null(path)
		if node != null and _mesh_box(node).position.x < PIER_SIGHT_X:
			failures.append("%s hides behind the right pier" % path)


func _check_interactive(floor_scene: Node, failures: Array[String]) -> void:
	var paths: Array = floor_scene.get("interactive_objects")
	var names: Array[String] = []
	for path: NodePath in paths:
		names.append(str(path))
		var node := floor_scene.get_node_or_null(path) as Node3D
		if node == null:
			failures.append("interactive object %s does not exist" % path)
			continue
		var id := String(node.name).to_snake_case()
		for word: String in FORBIDDEN_IDS:
			if id.contains(word):
				failures.append("%s would be classified as a %s" % [path, word])
	if names != INTERACTIVE:
		failures.append("interactive_objects should be the spec's %d paths" % INTERACTIVE.size())
		return
	# Within a stack the top item must come first, so the nearest-prop tie picks it.
	for i in INTERACTIVE.size():
		for j in range(i + 1, INTERACTIVE.size()):
			var a := floor_scene.get_node(INTERACTIVE[i]) as Node3D
			var b := floor_scene.get_node(INTERACTIVE[j]) as Node3D
			var same_column := (
				Vector2(a.global_position.x, a.global_position.z).distance_to(
					Vector2(b.global_position.x, b.global_position.z)
				)
				< TOLERANCE
			)
			if same_column and a.global_position.y < b.global_position.y:
				failures.append("%s is listed before %s but lies under it" % [a.name, b.name])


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
	for path: String in LAMP_SHADES:
		_check_surface(floor_scene, path, 2, PAPER_WARM, failures)
	# Sage stays at three (rug, back rack, cabinet): the bay's rack and stands are wood.
	var rack := "Props/DeliveryBay/FolderTray/Model/open_rack_body"
	_check_surface(floor_scene, rack, 0, WOOD_WARM, failures)
	_check_surface(floor_scene, rack, 3, WOOD_INK_TRIM, failures)
	for stand in ["FolderStand", "ReamStand"]:
		var body := "Props/DeliveryBay/%s/Model/side_table_body" % stand
		_check_surface(floor_scene, body, 0, WOOD_INK_TRIM, failures)
	for path in [SHELF, "Props/DeliveryBay/PenBoxToken", "Props/DeliveryBay/StapleBoxToken"]:
		var node := floor_scene.get_node_or_null(path)
		if node == null:
			failures.append("missing " + path)
			continue
		for child in _descendants(node):
			var mesh := child as MeshInstance3D
			if mesh == null or mesh.mesh == null:
				continue
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_active_material(surface)
				if material != null and material.resource_name.contains("sage"):
					failures.append("%s adds a fourth sage accent" % path)


func _check_surface(
	floor_scene: Node, path: String, surface: int, color: Color, failures: Array[String]
) -> void:
	var mesh := floor_scene.get_node_or_null(path) as MeshInstance3D
	var material := (
		mesh.get_surface_override_material(surface) as StandardMaterial3D if mesh else null
	)
	if material == null or not _same_color(material.albedo_color, color):
		failures.append("%s surface %d should be #%s" % [path, surface, color.to_html(false)])


## The pallet must leave no gap a player fits through, between the wall and the intake table.
func _check_obstacle(floor_scene: Node, failures: Array[String]) -> void:
	var collision := floor_scene.get_node_or_null("Props/Obstacle/Pallet/Body/Collision")
	var table := floor_scene.get_node_or_null("Props/IntakeTable/WorkTable/Body/Collision")
	if collision == null or table == null:
		failures.append("the obstacle pallet or the intake table has no collision")
		return
	var pallet := _world_box(collision as CollisionShape3D)
	var table_box := _world_box(table as CollisionShape3D)
	var west_gap := pallet.position.x - ROOM_MIN.x
	var east_gap := table_box.position.x - pallet.end.x
	if west_gap >= PLAYER_WIDTH or east_gap >= PLAYER_WIDTH:
		failures.append("the short aisle stays open (gaps %.2f and %.2f m)" % [west_gap, east_gap])
	if table_box.position.z > pallet.position.z or table_box.end.z < pallet.end.z:
		failures.append("the intake table should cover the pallet's whole length")
	for box in ["Box1", "Box2", "Box3"]:
		var body := floor_scene.get_node_or_null("Props/Obstacle/%s/Body/Collision" % box)
		if body == null or (body as CollisionShape3D).disabled:
			failures.append("obstacle %s should keep its collision" % box)


func _check_clerks(floor_scene: Node, failures: Array[String]) -> void:
	var front := floor_scene.get_node_or_null("Coworkers/FrontClerk")
	var rear := floor_scene.get_node_or_null("Coworkers/RearClerk")
	if front == null or rear == null:
		failures.append("missing a clerk under Coworkers")
		return
	for clerk in [front, rear]:
		if not clerk.get(&"seated") or float(clerk.get(&"stroll_distance")) != 0.0:
			failures.append("%s should sit still at the cubicle desk" % clerk.name)
	if not front.get(&"using_computer"):
		failures.append("the forms clerk should be working at her laptop")
	if int(front.get(&"look_seed")) != 23 or int(rear.get(&"look_seed")) != 11:
		failures.append("the clerks should keep look_seed 23 (front) and 11 (rear)")
	if rear.get(&"using_computer"):
		failures.append("the rear clerk should stay as built")


## Every stand spot leaves room for the player's body and reaches what it is for.
func _check_stands(props: Node, failures: Array[String]) -> void:
	var floor_boxes: Array[Rect2] = []
	for node in _descendants(props):
		var collision := node as CollisionShape3D
		if collision != null and not collision.disabled and collision.shape is BoxShape3D:
			var box := _world_box(collision)
			if box.position.y < 0.75:
				floor_boxes.append(_xz_rect(box))
	for spot: Vector2 in STANDS:
		for rect in floor_boxes:
			if _rect_distance(rect, spot) < PLAYER_RADIUS - OVERLAP_TOLERANCE:
				failures.append("the player cannot stand at %s" % spot)
				break
		for path: String in STANDS[spot]:
			var node := props.get_node_or_null(path)
			if node == null:
				failures.append("missing %s" % path)
			elif _rect_distance(_xz_rect(_mesh_box(node)), spot) > REACH:
				failures.append("%s is out of reach from %s" % [node.name, spot])


func _check_player(floor_scene: Node, failures: Array[String]) -> void:
	var player := floor_scene.get_node_or_null("OperationsManager") as Node3D
	if player == null:
		failures.append("floor 4 needs an OperationsManager, or a non-colliding default spawns")
		return
	if not player.get(&"collide_with_world"):
		failures.append("the OperationsManager must collide with the world")
	if player.global_position.distance_to(PLAYER_SPAWN) > TOLERANCE:
		failures.append("the OperationsManager should start at the lift %s" % PLAYER_SPAWN)


## FloorObjectConfig binds the rows nested inside the instanced shelf, and a pen box lands
## on its row's first spot.
func _check_binding(floor_scene: Node3D, failures: Array[String]) -> void:
	var runtime := FloorSessionRuntime.new()
	runtime.setup(floor_scene, 4)
	floor_scene.add_child(runtime)
	var actions := runtime.get_concept_actions()
	var keys: Dictionary = actions._tray_variable_keys_by_id
	for id: StringName in [&"ream_tray", &"pen_box_tray", &"staple_box_tray"]:
		if not keys.has(id):
			failures.append("%s inside the supply shelf is not bound" % id)
	actions.use_object(&"pen_box_token_2")
	actions.use_object(&"pen_box_tray")
	var token := floor_scene.get_node("Props/DeliveryBay/PenBoxToken2") as Node3D
	var spot := floor_scene.get_node(SHELF + "/PenBoxTray/DropSpot1") as Node3D
	if actions.get_tray_token_count(&"pen_box_tray") != 1:
		failures.append("the pen row does not take a pen box")
	elif token.global_position.distance_to(spot.global_position) > TOLERANCE:
		failures.append("a placed pen box should sit on the pen row's first spot")
	_check_facings(runtime, actions, failures)
	_check_folder_facings(runtime, actions, failures)
	runtime.free()


## From the bay stand, in every state of unloading, the top item of each lot still on the
## trolley must be the picked target in at least one of the eight keyboard facings.
func _check_facings(runtime: FloorSessionRuntime, actions: RoomConceptActions, failures) -> void:
	for leftovers_shelved in [false, true]:
		for reams in 3:
			for pens in 3:
				for staples in 4:
					actions.reset_room_objects()
					var left := {&"ream": reams, &"pen_box": pens, &"staple_box": staples}
					if leftovers_shelved:
						_shelve(actions, LEFTOVER_REAMS, &"ream_tray", 3)
					for kind: StringName in TROLLEY_LOTS:
						var lot: Array = TROLLEY_LOTS[kind]
						_shelve(actions, lot, StringName("%s_tray" % kind), lot.size() - left[kind])
					var seen := {}
					for facing: Vector2 in FACINGS_8:
						runtime._player_facing_direction = facing
						seen[_focus_at(runtime, BAY_STAND)] = true
					for kind: StringName in TROLLEY_LOTS:
						var lot: Array = TROLLEY_LOTS[kind]
						if left[kind] > 0 and not seen.has(lot[lot.size() - left[kind]]):
							failures.append(
								(
									"no facing at the bay stand picks %s (left: %s)"
									% [lot[lot.size() - left[kind]], left]
								)
							)
	actions.reset_room_objects()


## C4: at the box spot the delivered box stack and the found folder, at the stand spot the
## leftover stack, must each win a keyboard facing whatever has been shelved.
func _check_folder_facings(
	runtime: FloorSessionRuntime, actions: RoomConceptActions, failures
) -> void:
	for bay_cleared in [false, true]:
		for box in 4:
			for found in 2:
				for stand in 3:
					actions.reset_room_objects()
					if bay_cleared:
						_shelve(actions, LEFTOVER_REAMS, &"ream_tray", 3)
						for kind: StringName in TROLLEY_LOTS:
							var lot: Array = TROLLEY_LOTS[kind]
							_shelve(actions, lot, StringName("%s_tray" % kind), lot.size())
					var left := {&"box": box, &"found": found, &"stand": stand}
					for lot_name: StringName in FOLDER_LOTS:
						var lot: Array = FOLDER_LOTS[lot_name]
						_shelve(actions, lot, &"folder_tray", lot.size() - left[lot_name])
					var at_box := _picked(runtime, C4_BOX_STAND)
					var at_stand := _picked(runtime, C4_LEFTOVER_STAND)
					for lot_name: StringName in FOLDER_LOTS:
						var lot: Array = FOLDER_LOTS[lot_name]
						var seen := at_stand if lot_name == &"stand" else at_box
						if left[lot_name] > 0 and not seen.has(lot[lot.size() - left[lot_name]]):
							failures.append(
								(
									"no C4 facing picks %s (left: %s)"
									% [lot[lot.size() - left[lot_name]], left]
								)
							)
	actions.reset_room_objects()


func _picked(runtime: FloorSessionRuntime, origin: Vector3) -> Dictionary:
	var seen := {}
	for facing: Vector2 in FACINGS_8:
		runtime._player_facing_direction = facing
		seen[_focus_at(runtime, origin)] = true
	return seen


func _shelve(actions: RoomConceptActions, tokens: Array, tray: StringName, count: int) -> void:
	for index in count:
		actions.use_object(tokens[index])
		actions.use_object(tray)


func _visible_meshes(node: Node) -> Array[String]:
	var names: Array[String] = []
	for child in _descendants(node):
		var mesh := child as MeshInstance3D
		if mesh != null and mesh.is_visible_in_tree():
			names.append(String(mesh.name))
	return names


func _rect_distance(rect: Rect2, point: Vector2) -> float:
	return point.distance_to(point.clamp(rect.position, rect.end))


func _mesh_box(node: Node) -> AABB:
	var box := AABB()
	for child in _descendants(node):
		var mesh := child as VisualInstance3D
		if mesh != null and not mesh is Label3D:
			var world := mesh.global_transform * mesh.get_aabb()
			box = world if box.size == Vector3.ZERO else box.merge(world)
	return box


func _check_collisions(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	var feet: Array[AABB] = []
	for node in _descendants(floor_scene.get_node("RoomShellArched")):
		var mesh := node as MeshInstance3D
		if mesh != null and mesh.name.ends_with("PilasterFoot"):
			feet.append(mesh.global_transform * mesh.mesh.get_aabb())
	if feet.is_empty():
		failures.append("no pilaster feet found in the room shell")
	var landing := Rect2(LIFT_LANDING_MIN, LIFT_LANDING_MAX - LIFT_LANDING_MIN)
	_check_boxes_off(props, failures)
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
			if not _same_assembly(names[i], label) and _overlaps(boxes[i], box):
				failures.append("%s overlaps %s" % [label, names[i]])
		boxes.append(box)
		names.append(label)
	if boxes.is_empty():
		failures.append("no collision boxes found under Props")


## The obstacle is a stack (boxes rest on the pallet), and a cubicle's chair tucks under
## its desk between its partitions; pieces of one assembly may touch.
func _same_assembly(a: String, b: String) -> bool:
	for group in ["Obstacle/", "CubicleRear/", "CubicleFront/"]:
		if a.begins_with(group) and b.begins_with(group):
			return true
	return false


## Decor cartons on the back rack have their bodies off and sit inside the rack's box.
func _check_boxes_off(props: Node, failures: Array[String]) -> void:
	var rack := props.get_node_or_null("BackStock/OpenRack/Body/Collision") as CollisionShape3D
	for box: String in RACK_BOXES:
		var shape := props.get_node_or_null("BackStock/%s/Body/Collision" % box) as CollisionShape3D
		if shape == null or not shape.disabled:
			failures.append("%s should have its collision turned off" % box)
		elif (
			rack != null
			and not _world_box(rack).grow(OVERLAP_TOLERANCE).encloses(_world_box(shape))
		):
			failures.append("%s should sit inside the rack's collision box" % box)


## The room's object id is the node name in snake case; the kind is the part before the suffix.
func _kind(node: Node, suffix: String) -> String:
	var id := String(node.name).to_snake_case()
	var at := id.find(suffix)
	return id.substr(0, at) if at > 0 else ""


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
		print("Floor 4 props test: PASS")
		quit(0)
		return
	for failure in failures:
		push_error("Floor 4 props test: " + failure)
	print("Floor 4 props test: FAIL (%d issue(s))" % failures.size())
	quit(1)


func _focus_at(runtime: FloorSessionRuntime, origin: Vector3) -> StringName:
	return PlayerFocusFinder.find_nearest_slot_id(
		runtime.get_world_3d(),
		origin,
		runtime._player_facing_direction,
		runtime._slots_bound,
		runtime.get_concept_actions()
	)
