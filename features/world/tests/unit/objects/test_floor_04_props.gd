extends SceneTree

## Headless test for floor 4's props (docs/design/rooms/floor_04_supply_counter.md).
##
## Checks the counts the challenges rely on (seven bins, seven parcels, two visitor and
## three number tokens, one TOTAL counter), every puzzle prop's spot and label, the bin
## finishes, the piers wearing the shell's own pilaster materials, the obstacle pallet
## blocking the short aisle, and that every enabled collision box stays inside the room,
## clears the wall pilaster feet and the lift landing, and overlaps no other box.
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
## The short aisle is blocked when no gap beside the pallet is wider than this.
const MAX_AISLE_GAP := 0.2
const INTAKE_TABLE_WEST_X := -5.31

const COUNTS := {
	"storage_bin.tscn": 7,
	"parcel_token.tscn": 7,
	"visitor_token.tscn": 2,
	"number_token.tscn": 3,
	"numeric_counter.tscn": 1,
	"display_board.tscn": 1,
	"cardboard_box.tscn": 6,
	"pallet.tscn": 1,
	"office_pier.tscn": 2,
	"floor_planter.tscn": 3,
	"floor_lamp.tscn": 3,
	"side_table.tscn": 2,
	"file_folder.tscn": 4,
}

## World positions from the spec's Layout table.
const POSITIONS := {
	"Props/StockBoard/DisplayBoard": Vector3(-4.75, 0, -3.9),
	"Props/StockBoard/SideTable": Vector3(-6.2, 0, -3.9),
	"Props/StockBoard/StockBin": Vector3(-6.2, 0.6, -3.9),
	"Props/StockBoard/FloorLamp": Vector3(-3.4, 0, -4.3),
	## Centred under the board, between its feet (the front foot runner is x -4.19 to -4.05).
	"Props/StockBoard/FileFolder": Vector3(-4.75, 0, -3.65),
	"Props/SupplyCounter/FileFolder": Vector3(-1.65, 0.93, -2.45),
	"Props/IntakeTable/WorkTable": Vector3(-4.7, 0, -1.35),
	"Props/IntakeTable/ParcelToken1": Vector3(-5.075, 0.93, -2.25),
	"Props/IntakeTable/ParcelToken2": Vector3(-4.7, 0.93, -2.25),
	"Props/IntakeTable/ParcelToken3": Vector3(-4.325, 0.93, -2.25),
	"Props/IntakeTable/ParcelToken4": Vector3(-5.075, 0.93, -1.875),
	"Props/IntakeTable/ParcelToken5": Vector3(-4.7, 0.93, -1.875),
	"Props/IntakeTable/ParcelToken6": Vector3(-4.325, 0.93, -1.875),
	"Props/IntakeTable/ParcelToken7": Vector3(-4.7, 0.93, -1.5),
	"Props/IntakeTable/VisitorToken1": Vector3(-4.925, 0.93, -1.05),
	"Props/IntakeTable/VisitorToken2": Vector3(-4.475, 0.93, -1.05),
	"Props/IntakeTable/NumberToken1": Vector3(-5.075, 0.93, -0.6),
	"Props/IntakeTable/NumberToken2": Vector3(-4.7, 0.93, -0.6),
	"Props/IntakeTable/NumberToken3": Vector3(-4.325, 0.93, -0.6),
	"Props/Obstacle/Pallet": Vector3(-6.05, 0, -0.75),
	"Props/Obstacle/Box1": Vector3(-6.05, 0.195, -1.125),
	"Props/Obstacle/Box2": Vector3(-6.02, 0.195, -0.42),
	"Props/Obstacle/Box3": Vector3(-6.095, 0.732, -1.095),
	"Props/SupplyCounter/DeskLeft": Vector3(-1.11, 0, -2.0),
	"Props/SupplyCounter/DeskRight": Vector3(1.11, 0, -2.0),
	"Props/SupplyCounter/TotalCounter": Vector3(0, 1.32375, -1.625),
	"Props/SupplyCounter/FormsBin": Vector3(-1.95, 1.32375, -1.625),
	"Props/SupplyCounter/VisitorsBin": Vector3(-1.35, 1.32375, -1.625),
	"Props/SupplyCounter/ArrivalsBin": Vector3(-0.75, 1.32375, -1.625),
	"Props/SupplyCounter/TraysBin": Vector3(0.75, 1.32375, -1.625),
	"Props/SupplyCounter/PerTrayBin": Vector3(1.35, 1.32375, -1.625),
	"Props/SupplyCounter/ExtraBin": Vector3(1.95, 1.32375, -1.625),
	"Props/SupplyCounter/Rug": Vector3(0, 0, 0.025),
	"Props/Piers/PierLeft": Vector3(-3.0, 0, 1.4),
	"Props/Piers/PierRight": Vector3(3.0, 0, 1.4),
	"Props/BackStock/OpenRack": Vector3(4.9, 0, -4.65),
	"Props/BackStock/StockBox1": Vector3(4.45, 0.8655, -4.65),
	"Props/BackStock/StockBox2": Vector3(5.275, 0.8655, -4.65),
	"Props/BackStock/StockBox3": Vector3(5.275, 0.2355, -4.65),
	"Props/BackStock/FilingCabinet": Vector3(6.24, 0, -2.1),
	"Props/BackStock/FileFolder": Vector3(6.24, 1.677, -2.1),
	"Props/Planters/PlanterFrontLeft": Vector3(-6.2, 0, 3.85),
	"Props/Planters/PlanterFrontRight": Vector3(6.2, 0, 3.85),
	"Props/Planters/PlanterBackRight": Vector3(6.2, 0, -4.55),
	"Props/ArrivalCorner/FloorLamp": Vector3(-6.25, 0, 2.95),
	"Props/RightCorner/FloorLamp": Vector3(6.25, 0, 2.95),
	"Props/RightMiddle/SideTable": Vector3(6.2, 0, 0),
	"Props/RightMiddle/FileFolder": Vector3(6.2, 0.6, 0),
}

## Label3D text each puzzle prop shows at the start.
const TEXTS := {
	"Props/StockBoard/DisplayBoard/Text": "STOCK",
	"Props/SupplyCounter/TotalCounter/Text": "0",
	"Props/SupplyCounter/TotalCounter/Caption": "TOTAL",
	"Props/IntakeTable/NumberToken1/Text": "2",
	"Props/IntakeTable/NumberToken2/Text": "3",
	"Props/IntakeTable/NumberToken3/Text": "1",
}

## Each bin's flat caption sits here inside the bin, -90 degrees about X (fix round 1, R10).
const CAPTION_OFFSET := Vector3(0, 0.26, 0)
const CAPTION_INK := Color(0.353, 0.196, 0.09)
## Ink letters vanish on the dark bins, so those captions are cream with an ink outline.
const CAPTION_CREAM := Color(0.953, 0.918, 0.839)
const CREAM_CAPTIONS := ["Props/SupplyCounter/TraysBin", "Props/SupplyCounter/PerTrayBin"]
## Rack stock: decor boxes that must sit inside the rack's collision box, bodies off.
const RACK_BOXES := ["StockBox1", "StockBox2", "StockBox3"]
## Each bin: its letter and the bin material on its kraft_body surface.
const BINS := {
	"Props/StockBoard/StockBin": ["S", "bin_brass"],
	"Props/SupplyCounter/FormsBin": ["F", "bin_sky"],
	"Props/SupplyCounter/VisitorsBin": ["V", "bin_terracotta"],
	"Props/SupplyCounter/ArrivalsBin": ["A", "bin_plum"],
	"Props/SupplyCounter/TraysBin": ["T", "bin_charcoal"],
	"Props/SupplyCounter/PerTrayBin": ["P", "bin_navy"],
	"Props/SupplyCounter/ExtraBin": ["E", "bin_stone"],
}

## Pier surfaces and the shell material each must use, so .tres edits reach the piers.
const PIER_SURFACES := {0: "Office_Pilaster", 1: "Office_Trim", 2: "Office_ArchStone"}
const PIERS := ["Props/Piers/PierLeft", "Props/Piers/PierRight"]
const LAMP_SHADES := [
	"Props/StockBoard/FloorLamp/Model/floor_lamp_body",
	"Props/ArrivalCorner/FloorLamp/Model/floor_lamp_body",
	"Props/RightCorner/FloorLamp/Model/floor_lamp_body",
]
const PAPER_WARM := Color("#f4ecd8")
const COLOR_TOLERANCE := 0.002
## Turned pieces and the world direction of their local +Z.
const FACINGS := {
	"Props/IntakeTable/WorkTable": Vector3(1, 0, 0),
	"Props/Obstacle/Pallet": Vector3(1, 0, 0),
	"Props/BackStock/FilingCabinet": Vector3(-1, 0, 0),
}
const INTERACTIVE_COUNT := 21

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
		_check_bins(floor_scene, failures)
		_check_finishes(floor_scene, failures)
		_check_interactive(floor_scene, failures)
		_check_obstacle(floor_scene, failures)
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


func _check_texts(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in TEXTS:
		var label := floor_scene.get_node_or_null(path) as Label3D
		if label == null or label.text != TEXTS[path]:
			failures.append("%s should read %s" % [path, TEXTS[path]])
	for node in floor_scene.get_node("Props/IntakeTable").get_children():
		if node.scene_file_path == OBJECTS_DIR + "parcel_token.tscn":
			var label := node.get_node_or_null("Text") as Label3D
			if label == null or not label.text.is_empty():
				failures.append("%s should have an empty Text" % node.name)


func _check_bins(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in BINS:
		var letter: String = BINS[path][0]
		var label := floor_scene.get_node_or_null(path + "/Text") as Label3D
		if label == null or label.text != letter:
			failures.append("%s should be labelled %s" % [path, letter])
		var caption := floor_scene.get_node_or_null(path + "/Caption") as Label3D
		if caption == null or caption.text != letter:
			failures.append("%s should have a flat %s caption" % [path, letter])
		else:
			if not caption.position.is_equal_approx(CAPTION_OFFSET):
				failures.append("%s caption is at %s" % [path, caption.position])
			if not caption.basis.z.is_equal_approx(Vector3.UP) or caption.outline_size != 14:
				failures.append("%s caption should lie flat with an ink outline" % path)
			var fill := CAPTION_CREAM if path in CREAM_CAPTIONS else CAPTION_INK
			if (
				not _same_color(caption.modulate, fill)
				or not _same_color(caption.outline_modulate, CAPTION_INK)
			):
				failures.append("%s caption should be %s with an ink outline" % [path, fill])
		var mesh := floor_scene.get_node_or_null(path + "/Model/storage_bin_body") as MeshInstance3D
		var expected: String = MATERIALS_DIR + BINS[path][1] + ".tres"
		var material := mesh.get_surface_override_material(0) if mesh != null else null
		if material == null or material.resource_path != expected:
			failures.append("%s body should use %s" % [path, expected])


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
		var mesh := floor_scene.get_node_or_null(path) as MeshInstance3D
		var material := (
			mesh.get_surface_override_material(2) as StandardMaterial3D if mesh else null
		)
		if material == null or not _same_color(material.albedo_color, PAPER_WARM):
			failures.append("%s should have a paper_warm shade" % path)


func _check_interactive(floor_scene: Node, failures: Array[String]) -> void:
	var paths: Array = floor_scene.get("interactive_objects")
	if paths.size() != INTERACTIVE_COUNT:
		failures.append(
			"expected %d interactive objects, found %d" % [INTERACTIVE_COUNT, paths.size()]
		)
	for path: NodePath in paths:
		if floor_scene.get_node_or_null(path) == null:
			failures.append("interactive object %s does not exist" % path)


## The pallet must leave no gap a player could use between the wall and the intake table.
func _check_obstacle(floor_scene: Node, failures: Array[String]) -> void:
	var collision := floor_scene.get_node_or_null("Props/Obstacle/Pallet/Body/Collision")
	if collision == null:
		failures.append("the obstacle pallet has no collision")
		return
	var pallet := _world_box(collision as CollisionShape3D)
	var west_gap := pallet.position.x - ROOM_MIN.x
	var east_gap := INTAKE_TABLE_WEST_X - pallet.end.x
	if west_gap > MAX_AISLE_GAP or east_gap > MAX_AISLE_GAP:
		failures.append("the short aisle stays open (gaps %.2f and %.2f m)" % [west_gap, east_gap])
	for box in ["Box1", "Box2", "Box3"]:
		var body := floor_scene.get_node_or_null("Props/Obstacle/%s/Body/Collision" % box)
		if body == null or (body as CollisionShape3D).disabled:
			failures.append("obstacle %s should keep its collision" % box)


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
	var rack := props.get_node_or_null("BackStock/OpenRack/Body/Collision") as CollisionShape3D
	for stock_box: String in RACK_BOXES:
		var shape := props.get_node_or_null("BackStock/%s/Body/Collision" % stock_box)
		if shape == null or not (shape as CollisionShape3D).disabled:
			failures.append("%s should have its collision turned off" % stock_box)
		elif rack != null:
			var grown := _world_box(rack).grow(OVERLAP_TOLERANCE)
			if not grown.encloses(_world_box(shape as CollisionShape3D)):
				failures.append("%s should sit inside the rack's collision box" % stock_box)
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
			# The obstacle is a stack: boxes rest on the pallet and on each other.
			var stacked := names[i].begins_with("Obstacle/") and label.begins_with("Obstacle/")
			if not stacked and _overlaps(boxes[i], box):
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
		print("Floor 4 props test: PASS")
		quit(0)
		return
	for failure in failures:
		push_error("Floor 4 props test: " + failure)
	print("Floor 4 props test: FAIL (%d issue(s))" % failures.size())
	quit(1)
