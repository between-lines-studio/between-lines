extends SceneTree

## Headless test for floor 5's props, revision 2 "The Copy Line" with fix round 1 and the
## decor round (docs/design/rooms/floor_05_copy_prep.md).
##
## Checks the counts the challenges rely on (five pads and the printed pad, three boxes,
## five trays with five spares in the stack, twelve parcels, no counter, and decor boxes and
## reams only in their storage pieces, unlabelled, not interactive and far from the box line),
## every piece's spot and the turned trays' facing, the 30 interactive objects in the spec's
## order with their hover labels and the one endless supply, that the boxes start stowed
## with their collision off and the trays hidden with no hit shape, the back-left lamp's
## spot, scale and cream shade, the dark sample and pad stand tops, that no caption shows,
## that the stocks show their spares, that ochre appears only on the sample tray, the rug
## and the arrows and no sage or teal is left, that no pier is placed, the trolley's hidden load
## and its narrowed wall lane, the coworkers, Pip and the player's start, that every
## walkthrough stand spot is free and in reach (by the forward ray where the spec says so),
## that each stock's spares are more than 0.8 m from its stand spots, and that no
## collision box leaves the usable floor, blocks the lift landing, clips a pilaster foot or
## overlaps another.
##
## Usage:
##   godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_05_props.gd

const FLOOR_PATH := "res://features/gameplay/scenes/levels/floor_05_copy_prep.tscn"
const OBJECTS_DIR := "res://features/world/scenes/objects/"
const TOLERANCE := 0.01
const OVERLAP_TOLERANCE := 0.001

## The left wainscot (the rear-left heater cover is not checked; see the spec's Decisions),
## the right heater-cover line, the back wainscot and the open front edge.
const ROOM_MIN := Vector2(-6.85, -5.05)
const ROOM_MAX := Vector2(6.6, 4.45)
const LIFT_LANDING_MIN := Vector2(-6.85, 0.1)
const LIFT_LANDING_MAX := Vector2(-5.45, 1.7)
## The trolley narrows the wall lane to about 0.5 m but leaves the walkway to the rug open.
const LEFT_PILASTER_X := -6.72
const LANE_GAP_RANGE := Vector2(0.3, 0.7)
const RUG_WEST_X := -2.04
const MIN_WALKWAY := 1.8

const COUNTS := {
	"paper_stack.tscn": 6,
	"paper_tray.tscn": 11,
	"cardboard_box_open.tscn": 3,
	"parcel_token.tscn": 12,
	"side_table.tscn": 5,
	"work_table.tscn": 2,
	"registration_desk.tscn": 0,
	"office_chair.tscn": 1,
	"laptop.tscn": 1,
	"table_plant.tscn": 3,
	"storage_shelf.tscn": 1,
	"file_folder.tscn": 3,
	"floor_planter.tscn": 4,
	"office_pier.tscn": 0,
	"photocopier.tscn": 1,
	"flat_pack_stock.tscn": 1,
	"numeric_counter.tscn": 0,
	"floor_lamp.tscn": 2,
	"cardboard_box.tscn": 27,
	"rug.tscn": 1,
	"floor_arrow.tscn": 5,
	"office_trolley.tscn": 1,
	"pallet.tscn": 1,
	"stock_shelving.tscn": 1,
	"paper_ream.tscn": 24,
	"storage_bin.tscn": 2,
	"display_board.tscn": 1,
	"job_card.tscn": 8,
}

## Decor look-alikes: each scene only under its storage group, far from the box line.
const DECOR_HOMES := {
	"cardboard_box.tscn": "Props/OutgoingPallet",
	"paper_ream.tscn": "Props/PaperStore",
}
const DECOR_GROUPS := ["OutgoingPallet", "PaperStore", "OrderBoard"]
const SEALED_BOX_MIN_GAP := 5.0
## The shrink-wrapped load: a 3 × 3 × 3 block of small cartons.
const SEALED_BOX_X := [-6.19, -5.7, -5.21]
const SEALED_BOX_Y := [0.22, 0.58, 0.94]
const SEALED_BOX_Z := [2.31, 2.7, 3.09]
## The film, its ink outline and the straps: plain meshes, material and box size.
const WRAP_PIECES := {
	"Props/OutgoingPallet/Wrap": ["wrap_film", Vector3(1.48, 1.1, 1.18)],
	"Props/OutgoingPallet/WrapOutline": ["wrap_outline", Vector3(1.51, 1.13, 1.21)],
	"Props/OutgoingPallet/Strap1": ["wood_ink_trim", Vector3(0.05, 1.11, 1.19)],
	"Props/OutgoingPallet/Strap2": ["wood_ink_trim", Vector3(0.05, 1.11, 1.19)],
}
const WRAP_ALPHA := 0.7
const JOB_CARD_X := [3.035, 3.345, 3.655, 3.965]
const JOB_CARD_Y := [1.42, 1.04]
const JOB_CARD_Z := -3.869

const BOXES := ["Props/BoxLine/BoxA", "Props/BoxLine/BoxB", "Props/BoxLine/BoxC"]
const TRAY_X := [-5.96, -5.48, -5.0, -4.52, -4.04]
## Built closer to the stand front than the spec's grid (x -3.475/-3.225, z -4.16/-3.94),
## whose back parcels sat 0.63 m from every free spot. Layers are listed top first.
const PARCEL_X := [-3.54, -3.32]
const PARCEL_Z := [-4.035, -3.86]
const PARCEL_Y := [0.925, 0.765, 0.605]

## World positions from the spec's Layout table; the pads, trays, parcels and the stack's
## spares are added in _expected_positions().
const POSITIONS := {
	"CopierGlow": Vector3(0, 0, -4.65),
	"Props/CopyPoint/Photocopier": Vector3(0, 0, -4.65),
	"Props/CopyPoint/PrintedPad": Vector3(-0.15, 0.69, -4.35),
	"Props/CopyPoint/SampleStand": Vector3(-1.1, 0, -4.6),
	"Props/CopyPoint/SampleTray": Vector3(-1.1, 0.72, -4.5),
	"Props/CopyPoint/PadStand": Vector3(1.1, 0, -4.6),
	"Props/BoxLine/Rug": Vector3(0, 0, -2.85),
	"Props/BoxLine/BoxA": Vector3(-1.2, 0, -2.85),
	"Props/BoxLine/BoxB": Vector3(0, 0, -2.85),
	"Props/BoxLine/BoxC": Vector3(1.2, 0, -2.85),
	"Props/BoxLine/BoxStock": Vector3(2.3, 0, -4.75),
	"Props/Dispatch/DispatchTable": Vector3(-5.0, 0, -4.35),
	"Props/Dispatch/DispatchPlant": Vector3(-5.0, 0.93, -4.7),
	"Props/Dispatch/BackLeftLamp": Vector3(-6.5, 0, -3.95),
	"Props/Dispatch/ParcelStand": Vector3(-3.35, 0, -4.05),
	"Props/Dispatch/TrayStack": Vector3(-6.45, 0, -2.4),
	"Props/Dispatch/TrayStack/Stand": Vector3(-6.45, 0, -2.4),
	"Props/OrdersDesk/Desk": Vector3(5.25, 0, -2.8),
	"Props/OrdersDesk/Laptop": Vector3(5.25, 0.93, -3.15),
	"Props/OrdersDesk/DeskPlant": Vector3(6.1, 0.93, -2.8),
	"Props/OrdersDesk/Chair": Vector3(5.25, 0, -3.8),
	"Props/OrdersDesk/StorageShelf": Vector3(5.0, 0, -4.645),
	"Props/OrdersDesk/Folder1": Vector3(5.45, 0.67, -4.645),
	"Props/OrdersDesk/Folder2": Vector3(4.85, 0.67, -4.645),
	"Props/OrdersDesk/Folder3": Vector3(5.25, 1.17, -4.645),
	"Props/Planters/PlanterFrontLeft": Vector3(-6.2, 0, 3.85),
	"Props/Planters/PlanterFrontRight": Vector3(6.2, 0, 3.85),
	"Props/Planters/PlanterPallet": Vector3(-4.3, 0, 2.7),
	"Props/Planters/PlanterBackRight": Vector3(6.2, 0, -4.55),
	"Props/Obstacle/Trolley": Vector3(-5.4, 0, -0.55),
	"Props/FloorMarkings/Arrow1": Vector3(-5.2, 0.0085, 0.9),
	"Props/FloorMarkings/Arrow2": Vector3(-4.2, 0.0085, 0.9),
	"Props/FloorMarkings/Arrow3": Vector3(-4.2, 0.0085, 0),
	"Props/FloorMarkings/Arrow4": Vector3(-4.2, 0.0085, -0.9),
	"Props/FloorMarkings/Arrow5": Vector3(-4.2, 0.0085, -1.8),
	"Props/OutgoingPallet/Pallet": Vector3(-5.7, 0, 2.7),
	"Props/OutgoingPallet/Wrap": Vector3(-5.7, 0.75, 2.7),
	"Props/OutgoingPallet/WrapOutline": Vector3(-5.7, 0.75, 2.7),
	"Props/OutgoingPallet/Strap1": Vector3(-5.95, 0.75, 2.7),
	"Props/OutgoingPallet/Strap2": Vector3(-5.45, 0.75, 2.7),
	"Props/PaperStore/Shelving": Vector3(6.25, 0, 1.75),
	"Props/PaperStore/Bin1": Vector3(6.17, 1.5, 1.35),
	"Props/PaperStore/Bin2": Vector3(6.17, 1.5, 2.15),
	"Props/PaperStore/StockStand": Vector3(6.2, 0, 3.0),
	"Props/PaperStore/StandPlant": Vector3(6.2, 0.6, 3.0),
	"Props/OrderBoard/Board": Vector3(3.5, 0, -3.9),
	"Props/OrderBoard/BoardLamp": Vector3(4.56, 0, -4.0),
	"Pip": Vector3(0.75, 0, 2.6),
	"Coworkers/OrdersClerk": Vector3(5.25, 0.12, -3.75),
	"Coworkers/WindowCoworker": Vector3(5.3, 0, 0.3),
	"OperationsManager": Vector3(-6.2, 0, 0.5),
}

## Turned pieces and the world direction of their local +Z; the trays are added in
## _expected_facings().
const FACINGS := {
	## 98°: crosswise and 8° askew, handle (-Z) toward the wall.
	"Props/Obstacle/Trolley": Vector3(0.990268, 0, -0.139173),
	"Props/FloorMarkings/Arrow1": Vector3(-1, 0, 0),
	"Props/FloorMarkings/Arrow5": Vector3(0, 0, 1),
	"Coworkers/WindowCoworker": Vector3(0, 0, 1),
	"Props/PaperStore/Shelving": Vector3(-1, 0, 0),
	"Props/OrderBoard/Board": Vector3(0, 0, 1),
}

## Interactive path suffix (under Props) to its hover label; the pads, trays and parcels
## are added in _expected_labels().
const LABELS := {
	"BoxLine/BoxStock": "Flat-Pack Boxes",
	"BoxLine/BoxA": "Box A",
	"BoxLine/BoxB": "Box B",
	"BoxLine/BoxC": "Box C",
	"CopyPoint/SampleTray": "Sample Tray",
	"CopyPoint/Photocopier": "Photocopier",
	"CopyPoint/PrintedPad": "Printed Pad",
	"Dispatch/TrayStack": "Tray Stack",
}
const ENDLESS := ["Props/CopyPoint/PrintedPad"]

const OCHRE := Color("#d5b75f")
const COLOR_TOLERANCE := 0.002
## The only pieces that may wear ochre: the sample tray, the rug and the five arrows.
const OCHRE_PIECES := [
	"CopyPoint/SampleTray",
	"BoxLine/Rug",
	"FloorMarkings/Arrow1",
	"FloorMarkings/Arrow2",
	"FloorMarkings/Arrow3",
	"FloorMarkings/Arrow4",
	"FloorMarkings/Arrow5",
]
## No sage or teal, and no plum (the reams' band is refinished in kraft).
const BANNED_MATERIALS := ["paint_sage_accent", "cloth_sage", "cloth_teal", "bin_plum"]
## Mesh path to {surface: material resource_name}; the trays, spares, stands and folders
## are added in _expected_finishes().
const FINISHES := {
	"Props/CopyPoint/SampleTray/Model/paper_tray_body": {0: "paint_ochre"},
	"Props/BoxLine/Rug/Model/rug_body": {0: "cloth_ochre_rug", 1: "kraft_body"},
	"Props/OrdersDesk/Chair/Model/office_chair_base/office_chair_seat": {2: "paper_warm"},
	"Props/Dispatch/BackLeftLamp/Model/floor_lamp_body": {2: "paper_warm"},
	"Props/OrderBoard/BoardLamp/Model/floor_lamp_body": {2: "paper_warm"},
	"Props/OrderBoard/Board/Model/display_board_frame/display_board_face": {0: "kraft_body"},
	"Props/PaperStore/Bin1/Model/storage_bin_body": {0: "bin_stone"},
	"Props/PaperStore/Bin2/Model/storage_bin_body": {0: "bin_stone"},
}
## Side-table tops: dark under the sample and pads, warm under the parcels and spares.
const STAND_TOPS := {
	"CopyPoint/SampleStand": "wood_ink_trim",
	"CopyPoint/PadStand": "wood_ink_trim",
	"Dispatch/ParcelStand": "wood_warm",
	"Dispatch/TrayStack/Stand": "wood_warm",
	"PaperStore/StockStand": "wood_warm",
}
const LAMP := "Props/Dispatch/BackLeftLamp"
## Uniform scales; the job cards are added in _check_stocks().
const SCALES := {LAMP: 1.3, "Props/OrderBoard/Board": 1.3}
const JOB_CARD_SCALE := 0.8

## The walkthrough's stand spots and what each must reach (paths under Props).
const STANDS := {
	Vector2(2.30, -4.20): ["BoxLine/BoxStock"],
	Vector2(1.10, -3.95): ["CopyPoint/Pad1", "CopyPoint/Pad5"],
	Vector2(-1.10, -3.95): ["CopyPoint/SampleTray"],
	Vector2(0, -3.90): ["CopyPoint/Photocopier", "CopyPoint/PrintedPad"],
	Vector2(-1.20, -3.80): ["BoxLine/BoxA"],
	Vector2(0, -3.80): ["BoxLine/BoxB"],
	Vector2(1.20, -3.80): ["BoxLine/BoxC"],
	Vector2(-5.85, -2.40): ["Dispatch/TrayStack"],
	Vector2(-6.45, -2.95): ["Dispatch/TrayStack"],
	Vector2(-5.96, -3.45): ["Dispatch/Tray1"],
	Vector2(-5.48, -3.45): ["Dispatch/Tray2"],
	Vector2(-5.00, -3.45): ["Dispatch/Tray3"],
	Vector2(-4.52, -3.45): ["Dispatch/Tray4"],
	Vector2(-3.50, -3.50):
	["Dispatch/Parcel1", "Dispatch/Parcel2", "Dispatch/Parcel4", "Dispatch/Tray5"],
}
const REACH := 0.5
## Spots that reach a prop only by facing its collider (the forward ray reaches 0.85 m).
const RAY_STANDS := {
	Vector2(0, -3.90): "BoxLine/BoxB",
	Vector2(0, -3.80): "CopyPoint/Photocopier",
}
const RAY_REACH := 0.85
const PLAYER_RADIUS := 0.22
## Each stock's stand spots and the spares it sets out (RoomChairSupply.PLAYER_CLEARANCE).
const SPARE_CLEARANCE := 0.8
const STOCK_STANDS := {
	"BoxLine": [Vector2(2.30, -4.20)],
	"Dispatch": [Vector2(-5.85, -2.40), Vector2(-6.45, -2.95)],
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
		_check_interactive(floor_scene, failures)
		_check_stowed(floor_scene, props, failures)
		_check_stocks(floor_scene, failures)
		_check_finishes(floor_scene, props, failures)
		_check_obstacle(floor_scene, failures)
		_check_people(floor_scene, failures)
		_check_collisions(floor_scene, props, failures)
		_check_stands(props, failures)
		_check_spare_clearance(props, failures)
		_check_decor(floor_scene, props, failures)
	floor_scene.queue_free()
	_finish(failures)


func _expected_positions() -> Dictionary:
	var positions := POSITIONS.duplicate()
	for n in 5:
		positions["Props/CopyPoint/Pad%d" % (n + 1)] = Vector3(1.1, 1.007 - 0.0705 * n, -4.5)
		positions["Props/Dispatch/Tray%d" % (n + 1)] = Vector3(TRAY_X[n], 0.93, -4.035)
		positions["Props/Dispatch/TrayStack/Load%d" % (n + 1)] = Vector3(
			-6.45, 0.6 + 0.125 * n, -2.4
		)
	var index := 1
	for y: float in PARCEL_Y:
		for z: float in PARCEL_Z:
			for x: float in PARCEL_X:
				positions["Props/Dispatch/Parcel%d" % index] = Vector3(x, y, z)
				index += 1
	var sealed := _sealed_boxes()
	for box: String in sealed:
		positions["Props/OutgoingPallet/" + box] = sealed[box]
	index = 1
	for y: float in JOB_CARD_Y:
		for x: float in JOB_CARD_X:
			positions["Props/OrderBoard/JobCard%d" % index] = Vector3(x, y, JOB_CARD_Z)
			index += 1
	return positions


func _expected_facings() -> Dictionary:
	var facings := FACINGS.duplicate()
	for i in range(1, 6):
		facings["Props/Dispatch/Tray%d" % i] = Vector3(1, 0, 0)
	return facings


## The spec's list, in its order: the box stock and boxes, the sample and pads, the copier
## and its printed pad, the tray stack and trays, then the parcels.
func _expected_interactive() -> Array[String]:
	var expected: Array[String] = ["Props/BoxLine/BoxStock"]
	expected.append_array(BOXES)
	expected.append("Props/CopyPoint/SampleTray")
	for i in range(1, 6):
		expected.append("Props/CopyPoint/Pad%d" % i)
	expected.append_array(["Props/CopyPoint/Photocopier", "Props/CopyPoint/PrintedPad"])
	expected.append("Props/Dispatch/TrayStack")
	for i in range(1, 6):
		expected.append("Props/Dispatch/Tray%d" % i)
	for i in range(1, 13):
		expected.append("Props/Dispatch/Parcel%d" % i)
	return expected


func _expected_labels() -> Dictionary:
	var labels := LABELS.duplicate()
	for i in range(1, 6):
		labels["CopyPoint/Pad%d" % i] = "Form Pad"
		labels["Dispatch/Tray%d" % i] = "Tray %d" % i
	for i in range(1, 13):
		labels["Dispatch/Parcel%d" % i] = "Parcel"
	return labels


func _expected_finishes() -> Dictionary:
	var finishes := FINISHES.duplicate()
	for i in range(1, 6):
		finishes["Props/Dispatch/Tray%d/Model/paper_tray_body" % i] = {0: "paper_warm"}
		finishes["Props/Dispatch/TrayStack/Load%d/Model/paper_tray_body" % i] = {0: "paper_warm"}
	for stand: String in STAND_TOPS:
		finishes["Props/%s/Model/side_table_body" % stand] = {0: STAND_TOPS[stand]}
	for i in range(1, 4):
		finishes["Props/OrdersDesk/Folder%d/Model/file_folder_body" % i] = {
			0: "paper_warm", 3: "paper_warm"
		}
	for box: String in _sealed_boxes():
		finishes["Props/OutgoingPallet/%s/Model/cardboard_box_body" % box] = {
			2: "kraft_dark", 3: "kraft_body"
		}
	for i in range(1, 9):
		finishes["Props/OrderBoard/JobCard%d/Model/job_card_body" % i] = {5: "paper_warm"}
	for i in range(1, 25):
		finishes["Props/PaperStore/Ream%d/Model/paper_ream_body" % i] = {1: "kraft_body"}
	return finishes


## Name to world position for the 27 cartons, tier by tier, back row first, west to east.
func _sealed_boxes() -> Dictionary:
	var boxes := {}
	for y: float in SEALED_BOX_Y:
		for z: float in SEALED_BOX_Z:
			for x: float in SEALED_BOX_X:
				boxes["SealedBox%d" % (boxes.size() + 1)] = Vector3(x, y, z)
	return boxes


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
	var facings := _expected_facings()
	for path: String in facings:
		var node := floor_scene.get_node_or_null(path) as Node3D
		if node == null:
			continue
		var facing := node.global_basis.z.normalized()
		if facing.distance_to(facings[path]) > TOLERANCE:
			failures.append("%s faces %s, expected %s" % [path, facing, facings[path]])


func _check_interactive(floor_scene: Node, failures: Array[String]) -> void:
	var paths: Array = floor_scene.get("interactive_objects")
	var actual: Array[String] = []
	for path: NodePath in paths:
		actual.append(str(path))
		var node := floor_scene.get_node_or_null(path)
		if node == null:
			failures.append("interactive object %s does not exist" % path)
			continue
		var endless := bool(node.get_meta(&"endless_supply", false))
		if endless != (str(path) in ENDLESS):
			failures.append("%s should be %s" % [path, "endless" if not endless else "finite"])
	var expected := _expected_interactive()
	if actual != expected:
		failures.append("interactive_objects should be %s, found %s" % [expected, actual])
		return
	# Within a pile the top item must come first, so the nearest-prop tie picks it.
	for i in expected.size():
		for j in range(i + 1, expected.size()):
			var a := floor_scene.get_node(expected[i]) as Node3D
			var b := floor_scene.get_node(expected[j]) as Node3D
			var offset := a.global_position - b.global_position
			if Vector2(offset.x, offset.z).length() < TOLERANCE and offset.y < 0:
				failures.append("%s is listed before %s but lies under it" % [a.name, b.name])
	var labels := _expected_labels()
	for path: String in labels:
		var node := floor_scene.get_node_or_null("Props/" + path)
		if node == null or str(node.get_meta(&"object_label", "")) != labels[path]:
			failures.append("Props/%s should be labelled %s" % [path, labels[path]])


## Boxes and trays start stowed: hidden, and the boxes' bodies off. No caption shows, and
## every box and parcel label is blank.
func _check_stowed(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	for path: String in BOXES:
		var box := floor_scene.get_node_or_null(path) as Node3D
		if box == null:
			continue
		if box.visible:
			failures.append("%s should start stowed (hidden)" % path)
		var shape := box.get_node_or_null("Body/Collision") as CollisionShape3D
		if shape == null or not shape.disabled:
			failures.append("%s should start with its collision off" % path)
		var text := box.get_node_or_null("Text") as Label3D
		if text == null or not text.text.is_empty():
			failures.append("%s should have a blank Text" % path)
		if box.get_meta(TokenAndTrayActions.COPIES_ONLY_META, false) != true:
			failures.append("%s should take only copier bundles" % path)
	for i in range(1, 6):
		var tray := floor_scene.get_node_or_null("Props/Dispatch/Tray%d" % i) as Node3D
		if tray != null and tray.get_meta(TokenAndTrayActions.COPIES_ONLY_META, {}) != {3: true}:
			failures.append("Tray%d should take only copier bundles, and only in C3" % i)
		if tray != null and tray.visible:
			failures.append("Tray%d should start stowed (hidden)" % i)
		if tray != null and not tray.find_children("*", "CollisionShape3D", true, false).is_empty():
			failures.append("Tray%d should have no hit shape" % i)
	for i in range(1, 13):
		var text := floor_scene.get_node_or_null("Props/Dispatch/Parcel%d/Text" % i) as Label3D
		if text == null or not text.text.is_empty():
			failures.append("Parcel%d should have a blank Text" % i)
	for node in _descendants(props):
		var label := node as Label3D
		if label != null and label.is_visible_in_tree() and not label.text.strip_edges().is_empty():
			failures.append("%s shows the caption '%s'" % [props.get_path_to(label), label.text])


## Both stocks show what is left: three flat blanks in the rack, five spare trays stacked.
func _check_stocks(floor_scene: Node, failures: Array[String]) -> void:
	var stock := floor_scene.get_node_or_null("Props/BoxLine/BoxStock") as Node3D
	var trays := floor_scene.get_node_or_null("Props/Dispatch/TrayStack") as Node3D
	for pair in [[stock, 3], [trays, 5]]:
		var store := pair[0] as Node3D
		if store == null:
			continue
		var loads := store.find_children("Load*", "Node3D", true, false)
		var shown := 0
		for load_node: Node3D in loads:
			shown += 1 if load_node.is_visible_in_tree() else 0
		if loads.size() != pair[1] or shown != pair[1]:
			failures.append(
				(
					"%s should show %d spares, has %d (%d shown)"
					% [store.name, pair[1], loads.size(), shown]
				)
			)
	var scales := SCALES.duplicate()
	for i in range(1, 9):
		scales["Props/OrderBoard/JobCard%d" % i] = JOB_CARD_SCALE
	for box: String in _sealed_boxes():
		scales["Props/OutgoingPallet/" + box] = 1.0
	for path: String in scales:
		var piece := floor_scene.get_node_or_null(path) as Node3D
		var expected := Vector3.ONE * float(scales[path])
		if piece == null or piece.global_basis.get_scale().distance_to(expected) > TOLERANCE:
			failures.append("%s should be at scale %.1f" % [path, scales[path]])
	var load_mesh := floor_scene.get_node_or_null(
		"Props/Obstacle/Trolley/Model/office_trolley_load"
	)
	if load_mesh == null or (load_mesh as Node3D).visible:
		failures.append("the trolley's box load should be hidden")


func _check_finishes(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	if props.get_node_or_null("Piers") != null:
		failures.append("Props/Piers was removed in fix round 2")
	var finishes := _expected_finishes()
	for path: String in finishes:
		var mesh := floor_scene.get_node_or_null(path) as MeshInstance3D
		for surface: int in finishes[path]:
			var material := mesh.get_surface_override_material(surface) if mesh else null
			if material == null or material.resource_name != finishes[path][surface]:
				failures.append(
					"%s surface %d should use %s" % [path, surface, finishes[path][surface]]
				)
	_check_wrap(floor_scene, failures)
	for path: String in OCHRE_PIECES:
		if not _shows_ochre(props.get_node_or_null(path)):
			failures.append("Props/%s should be ochre" % path)
	for node in _descendants(props):
		var mesh := node as MeshInstance3D
		# A mesh hidden on its own (the trolley load) is never seen; stowed props hide their root.
		if mesh == null or mesh.mesh == null or not mesh.visible:
			continue
		var owner_path := str(props.get_path_to(mesh))
		for surface in mesh.mesh.get_surface_count():
			var material := mesh.get_active_material(surface)
			if material == null:
				continue
			if material.resource_name in BANNED_MATERIALS:
				failures.append("%s still wears %s" % [owner_path, material.resource_name])
			if _is_ochre(material) and not _under_any(owner_path, OCHRE_PIECES):
				failures.append("%s adds an ochre accent" % owner_path)


## The shrink-wrap: a translucent cream film, an inverted-hull ink outline and two straps,
## each a plain box mesh.
func _check_wrap(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in WRAP_PIECES:
		var mesh := floor_scene.get_node_or_null(path) as MeshInstance3D
		var box := mesh.mesh as BoxMesh if mesh else null
		var material := mesh.material_override as StandardMaterial3D if mesh else null
		if box == null or box.size.distance_to(WRAP_PIECES[path][1]) > TOLERANCE:
			failures.append("%s should be a box mesh of %s" % [path, WRAP_PIECES[path][1]])
		if material == null or material.resource_name != WRAP_PIECES[path][0]:
			failures.append("%s should use %s" % [path, WRAP_PIECES[path][0]])
	var film := floor_scene.get_node_or_null("Props/OutgoingPallet/Wrap") as MeshInstance3D
	var film_material := film.material_override as StandardMaterial3D if film else null
	if (
		film_material == null
		or film_material.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA
		or absf(film_material.albedo_color.a - WRAP_ALPHA) > COLOR_TOLERANCE
	):
		failures.append("the wrap film should be alpha-transparent at %.1f" % WRAP_ALPHA)
	var outline := floor_scene.get_node_or_null("Props/OutgoingPallet/WrapOutline")
	var outline_material := (
		(outline as MeshInstance3D).material_override as StandardMaterial3D if outline else null
	)
	if outline_material == null or outline_material.cull_mode != BaseMaterial3D.CULL_FRONT:
		failures.append("the wrap outline should cull its front faces")


func _shows_ochre(node: Node) -> bool:
	if node == null:
		return false
	for child in _descendants(node):
		var mesh := child as MeshInstance3D
		if mesh == null or mesh.mesh == null:
			continue
		for surface in mesh.mesh.get_surface_count():
			if _is_ochre(mesh.get_active_material(surface)):
				return true
	return false


func _is_ochre(material: Material) -> bool:
	if material == null:
		return false
	if material.resource_name.contains("ochre"):
		return true
	var standard := material as StandardMaterial3D
	return standard != null and _same_color(standard.albedo_color, OCHRE)


func _under_any(path: String, prefixes: Array) -> bool:
	for prefix: String in prefixes:
		if path.begins_with(prefix + "/"):
			return true
	return false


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
	var walkway := RUG_WEST_X - trolley.end.x
	if walkway < MIN_WALKWAY:
		failures.append("the walkway east of the trolley is only %.2f m" % walkway)
	if _xz_rect(trolley).intersects(Rect2(LIFT_LANDING_MIN, LIFT_LANDING_MAX - LIFT_LANDING_MIN)):
		failures.append("the trolley should stop short of the lift landing")


func _check_people(floor_scene: Node, failures: Array[String]) -> void:
	var clerk := floor_scene.get_node_or_null("Coworkers/OrdersClerk")
	var window := floor_scene.get_node_or_null("Coworkers/WindowCoworker")
	if clerk == null or window == null or floor_scene.get_node_or_null("Pip") == null:
		failures.append("floor 5 needs Pip, OrdersClerk and WindowCoworker")
		return
	if int(clerk.get(&"gender")) != 2 or int(clerk.get(&"look_seed")) != 5507:
		failures.append("OrdersClerk should be gender 2, look_seed 5507")
	if not clerk.get(&"seated") or not clerk.get(&"using_computer"):
		failures.append("OrdersClerk should sit at the laptop")
	if int(window.get(&"gender")) != 1 or int(window.get(&"look_seed")) != 5512:
		failures.append("WindowCoworker should be gender 1, look_seed 5512")
	if window.get(&"seated"):
		failures.append("WindowCoworker should stand")
	for person in [clerk, window]:
		if float(person.get(&"stroll_distance")) != 0.0:
			failures.append("%s should not stroll" % person.name)
	var player := floor_scene.get_node_or_null("OperationsManager")
	if player == null or not player.get(&"collide_with_world"):
		failures.append("floor 5 needs a colliding OperationsManager at the lift")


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
	# The stowed boxes count too: they must fit once set out.
	for node in _descendants(props):
		var collision := node as CollisionShape3D
		if collision == null or not collision.shape is BoxShape3D:
			continue
		var label := str(props.get_path_to(collision))
		if collision.disabled and not _under_any(label, BOXES.map(_under_props)):
			continue
		var box := _world_box(collision)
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


func _under_props(path: String) -> String:
	return path.trim_prefix("Props/")


## Every stand spot leaves room for the player's body, with the boxes set out, and reaches
## what it is for.
func _check_stands(props: Node, failures: Array[String]) -> void:
	var floor_boxes: Array[Rect2] = []
	for node in _descendants(props):
		var collision := node as CollisionShape3D
		if collision == null or not collision.shape is BoxShape3D:
			continue
		var stowed_box := _under_any(str(props.get_path_to(collision)), BOXES.map(_under_props))
		if collision.disabled and not stowed_box:
			continue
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
	for spot: Vector2 in RAY_STANDS:
		var shape := (
			props.get_node_or_null(RAY_STANDS[spot] + "/Body/Collision") as CollisionShape3D
		)
		if shape == null or _rect_distance(_xz_rect(_world_box(shape)), spot) > RAY_REACH:
			failures.append("%s is out of ray reach from %s" % [RAY_STANDS[spot], spot])


## RoomChairSupply skips a spare within 0.8 m of the player, so none may be that close to
## its stock's stand spots.
func _check_spare_clearance(props: Node, failures: Array[String]) -> void:
	var spares := {"BoxLine": [], "Dispatch": []}
	for path: String in BOXES:
		spares["BoxLine"].append(props.get_node_or_null(_under_props(path)))
	for i in range(1, 6):
		spares["Dispatch"].append(props.get_node_or_null("Dispatch/Tray%d" % i))
	for group: String in STOCK_STANDS:
		for spot: Vector2 in STOCK_STANDS[group]:
			for spare: Node3D in spares[group]:
				if spare == null:
					continue
				var at := Vector2(spare.global_position.x, spare.global_position.z)
				if at.distance_to(spot) <= SPARE_CLEARANCE:
					failures.append("%s is within 0.8 m of the stand spot %s" % [spare.name, spot])


## Sealed boxes and reams stay in their storage pieces, and no decor-round piece has a hover
## label or takes focus. The sealed boxes stand well away from the box line.
func _check_decor(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	for node in _descendants(props):
		var scene_name := node.scene_file_path.get_file()
		var path := str(floor_scene.get_path_to(node))
		if scene_name in DECOR_HOMES and not path.begins_with(DECOR_HOMES[scene_name] + "/"):
			failures.append("%s is a decor look-alike outside its store" % props.get_path_to(node))
	for group: String in DECOR_GROUPS:
		var store := props.get_node_or_null(group)
		if store == null:
			failures.append("missing Props/" + group)
			continue
		for node in [store] + _descendants(store):
			if node.has_meta(&"object_label"):
				failures.append("Props/%s should have no hover label" % props.get_path_to(node))
	for path: NodePath in floor_scene.get("interactive_objects"):
		for group: String in DECOR_GROUPS:
			if str(path).begins_with("Props/%s/" % group):
				failures.append("%s is decor and should not be interactive" % path)
	var line_boxes: Array[Rect2] = []
	for path: String in BOXES:
		var shape := floor_scene.get_node_or_null(path + "/Body/Collision") as CollisionShape3D
		if shape != null:
			line_boxes.append(_xz_rect(_world_box(shape)))
	for box: String in _sealed_boxes():
		var path := "Props/OutgoingPallet/%s/Body/Collision" % box
		var shape := floor_scene.get_node_or_null(path) as CollisionShape3D
		if shape == null:
			failures.append("%s has no collision" % box)
			continue
		var sealed := _xz_rect(_world_box(shape))
		for rect in line_boxes:
			if _rect_gap(sealed, rect) < SEALED_BOX_MIN_GAP:
				failures.append("%s is within %.0f m of the box line" % [box, SEALED_BOX_MIN_GAP])


func _rect_gap(a: Rect2, b: Rect2) -> float:
	var dx := maxf(0.0, maxf(a.position.x - b.end.x, b.position.x - a.end.x))
	var dz := maxf(0.0, maxf(a.position.y - b.end.y, b.position.y - a.end.y))
	return Vector2(dx, dz).length()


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
