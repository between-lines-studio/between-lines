extends SceneTree

## Headless test for floor 3's props (docs/design/rooms/floor_03_visitor_log_nook.md, revision 6).
##
## Usage:
##   godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_03_props.gd

const FLOOR_PATH := "res://features/gameplay/scenes/levels/floor_03_visitor_log_nook.tscn"
const OBJECTS_DIR := "res://features/world/scenes/objects/"
const ROLE := RoomConceptActions.PropRole
const TOLERANCE := 0.01
const OVERLAP_TOLERANCE := 0.001
const USABLE_MIN := Vector2(-6.6, -5.0)
const USABLE_MAX := Vector2(6.6, 4.45)
const LIFT_LANDING := Rect2(-6.6, 0.1, 1.15, 1.6)
const BACK_WALL_Z := -5.05
const BOARD_LEDGE_FRONT_Z := -4.87
const COPIER_SCALE := 1.875
const COPIER_FRONT_Z := -3.606
## Where a player stands to use the kiosk: its width along the sign-in desk front.
const KIOSK_FRONT_FROM := Vector2(-0.945, -0.43)
const KIOSK_FRONT_TO := Vector2(-0.495, -0.43)
const LINE_SAMPLES := 9
const PLAYER_WIDTH := 0.44
const PLATE_SCALE := 1.0
const CHAIR_GAP := 0.05
const CHARACTER_SCALE := 1.34
const CLERK_OFFSET := Vector3(0, 0.12, 0.05)
const RUG_SCALE := Vector3(0.75, 1, 0.8)
const CHAIR_LOCAL := Vector3(0.12, 0, -0.5667)
const LAPTOP_LOCAL := Vector3(0.12, 0.602, -0.1)
const STATION_GROUPS: Array[String] = ["LogDesk", "Queue", "Stock"]
const DESK_TOPS: Array[String] = ["LogDesk/SignInDesk", "Queue/QueueDesk", "Stock/StockDesk"]
const PAINT_SAGE_DARK := Color("#66755a")
const COWORKER_SCENE := "res://features/world/scenes/npcs/random_coworker.tscn"
## Clerks in tree order: name, station group, gender (1 woman, 2 man), look seed.
const STAFF := [
	["SignInClerk", "LogDesk", 1, 6465],
	["QueueClerk", "Queue", 2, 6466],
	["StockClerk", "Stock", 1, 6467],
]

const COUNTS := {
	"copier_sorter.tscn": 1,
	"copy_sheet.tscn": 3,
	"sign_in_kiosk.tscn": 2,
	"guest_pass.tscn": 1,
	"registration_desk.tscn": 4,
	"form_tray.tscn": 1,
	"form_token.tscn": 1,
	"badge_stand_4.tscn": 1,
	"badge_token.tscn": 1,
	"visitor_chair.tscn": 2,
	"floor_spill.tscn": 1,
	"wet_floor_sign.tscn": 1,
	"rug.tscn": 4,
	"floor_lamp.tscn": 3,
	"floor_planter.tscn": 5,
	"office_chair.tscn": 3,
	"laptop.tscn": 3,
	"filing_cabinet.tscn": 2,
	"paper_stack.tscn": 3,
	"file_folder.tscn": 2,
	"cardboard_box.tscn": 1,
	"storage_shelf.tscn": 1,
	"coat_stand.tscn": 1,
	"snapshot_camera.tscn": 0,
	"office_desk.tscn": 0,
	"visitor_sheet.tscn": 0,
	"visitor_token.tscn": 1,
	"numeric_counter.tscn": 0,
	"record_card.tscn": 0,
	"guest_monitor.tscn": 0,
	"guest_token.tscn": 0,
}

const REMOVED: Array[String] = [
	"Props/LogDesk/Desk",
	"Props/LogDesk/PaperStack",
	"Props/Queue/ChairLeft",
	"Props/Queue/ChairRight",
	"Props/LogDesk/VisitorCounter",
	"Props/Queue/GuestCounter",
	"Props/Stock/CardCounter",
	"Props/LogDesk/VisitorTray",
	"Props/LogDesk/VisitorToken",
]

const POSITIONS := {
	"Pip": Vector3(0.75, 0, 2.6),
	"RoomShellArched/RunConsole": Vector3(0, 0, 2.1),
	"Props/CopyPoint/Copier": Vector3(0, 0, -4.3),
	"Props/CopyPoint/GuestCounter": Vector3(-0.675, 1.1625, -4.094),
	"Props/CopyPoint/VisitorCounter": Vector3(0, 1.1625, -4.094),
	"Props/CopyPoint/CardCounter": Vector3(0.675, 1.1625, -4.094),
	"Props/CopyPoint/CopyPaper": Vector3(-0.656, 1.6125, -4.525),
	"Props/LogDesk/Rug": Vector3(0, 0, -1.1125),
	"Props/LogDesk/SignInDesk": Vector3(0, 0, -0.85),
	"Props/LogDesk/SignInTray": Vector3(-0.72, 0.9, -0.775),
	"Props/LogDesk/SignInToken": Vector3(0.72, 0.9, -0.7),
	"Props/Visitors": Vector3(-4.25, 0, 2.6),
	"Props/Visitors/Rug": Vector3(-4.25, 0, 2.92),
	"Props/Visitors/VisitorDesk": Vector3(-4.25, 0, 2.6),
	"Props/Visitors/VisitorTray": Vector3(-4.73, 0.7275, 2.75),
	"Props/Visitors/VisitorToken": Vector3(-3.68, 0.7275, 2.7),
	"Props/LogDesk/ClerkChair": Vector3(0.18, 0, -1.7),
	"Props/LogDesk/ClerkLaptop": Vector3(0.18, 0.903, -1.0),
	"Props/Spill/FloorSpill": Vector3(-1.95, 0.007, 0),
	"Props/Spill/WetFloorSign": Vector3(-1.95, 0, 0.6),
	"Props/Queue/Rug": Vector3(-4.5, 0, -1.5125),
	"Props/Queue/QueueDesk": Vector3(-4.5, 0, -1.25),
	"Props/Queue/GuestTray": Vector3(-5.22, 0.9, -1.175),
	"Props/Queue/GuestToken": Vector3(-3.78, 0.9, -1.1),
	"Props/Queue/ClerkChair": Vector3(-4.32, 0, -2.1),
	"Props/Queue/ClerkLaptop": Vector3(-4.32, 0.903, -1.4),
	"Props/Queue/FloorLamp": Vector3(-5.7, 0, -2.0),
	"Props/Stock/Rug": Vector3(4.9, 0, -2.9625),
	"Props/Stock/StockDesk": Vector3(4.9, 0, -2.7),
	"Props/Stock/CardTray": Vector3(4.18, 0.9, -2.625),
	"Props/Stock/CardToken": Vector3(5.62, 0.9, -2.55),
	"Props/Stock/ClerkChair": Vector3(5.08, 0, -3.55),
	"Props/Stock/ClerkLaptop": Vector3(5.08, 0.903, -2.85),
	"Props/Stock/FloorLamp": Vector3(6.1, 0, -3.7),
	"Props/Staff/SignInClerk": Vector3(0.18, 0.12, -1.65),
	"Props/Staff/QueueClerk": Vector3(-4.32, 0.12, -2.05),
	"Props/Staff/StockClerk": Vector3(5.08, 0.12, -3.5),
	"Props/Archive/Shelf": Vector3(-4.9, 0, -4.7),
	"Props/Archive/Folder": Vector3(-5.15, 0.97125, -4.7),
	"Props/Archive/Papers": Vector3(-4.65, 0.55875, -4.7),
	"Props/Arrival/CoatStand": Vector3(-6.35, 0, -0.25),
	"Props/Waiting/ChairLeft": Vector3(-6.15, 0, 2.25),
	"Props/Waiting/ChairRight": Vector3(-6.15, 0, 3.05),
	"Props/Planters/SignInRight": Vector3(1.95, 0, -0.85),
	"Props/RightWall/Planter": Vector3(6.2, 0, -1.0),
	"Props/Records/CabinetLeft": Vector3(4.51, 0, -4.55),
	"Props/Records/CabinetRight": Vector3(5.29, 0, -4.55),
	"Props/FrontRight/FloorLamp": Vector3(6.1, 0, 0.75),
	"Props/FrontRight/CornerFrontRight": Vector3(6.2, 0, 3.85),
	"Props/Planters/CornerBushLeft": Vector3(-6.2, 0, -4.55),
	"Props/Planters/CornerFrontLeft": Vector3(-6.2, 0, 3.85),
}

## Each station: its desk, then the holder (with its drop spots) and the supply.
const STATIONS := {
	"LogDesk/SignInDesk": ["LogDesk/SignInTray:3", "LogDesk/SignInToken"],
	"Stock/StockDesk": ["Stock/CardTray:5", "Stock/CardToken"],
	"Queue/QueueDesk": ["Queue/GuestTray:4", "Queue/GuestToken"],
}

## Sorter bins from left to right: caption, label, and the holder whose count each copies.
const BINS := [
	["CopyPoint/GuestCounter", "QUEUE", "Queue Copy", "Queue/GuestTray"],
	["CopyPoint/VisitorCounter", "LOG", "Log Copy", "Visitors/VisitorTray"],
	["CopyPoint/CardCounter", "CARDS", "Cards Copy", "Stock/CardTray"],
]

const BIN_MIRRORS := [
	[&"guest_counter", &"guests"], [&"visitor_counter", &"visitors"], [&"card_counter", &"cards"]
]
## Challenge, token, tray, bin, live count before the copy, live count after, values RUN reads.
const COPY_RUNS := [
	[1, &"sign_in_token", &"sign_in_tray", &"visitor_counter", 4, 6, {"signed": 6, "copy": 4}],
	[2, &"card_token", &"card_tray", &"card_counter", 3, 5, {"stock": 5, "saved": 3}],
	[3, &"guest_token", &"guest_tray", &"guest_counter", 2, 1, {"queue": 1, "snapshot": 2}],
	[4, &"visitor_token", &"visitor_tray", &"visitor_counter", 7, 9, {"visitors": 9, "intake": 7}],
]

const LABELS := {
	"LogDesk/SignInTray": "Sign-in Kiosk",
	"LogDesk/SignInToken": "Guest Passes",
	"Visitors/VisitorTray": "Visitor Kiosk",
	"Visitors/VisitorToken": "Visitor Stickers",
	"Stock/CardTray": "Card Stock",
	"Stock/CardToken": "Fresh Pack",
	"Queue/GuestTray": "Waiting Hooks",
	"Queue/GuestToken": "Waiting Badges",
}

## The only labels that may show a number: two kiosk screens, two plates and three sheets.
const DISPLAY_TEXTS: Array[String] = [
	"LogDesk/SignInTray/CountPlate/Text",
	"Visitors/VisitorTray/CountPlate/Text",
	"Stock/CardTray/CountPlate/Text",
	"Queue/GuestTray/CountPlate/Text",
	"CopyPoint/GuestCounter/Text",
	"CopyPoint/VisitorCounter/Text",
	"CopyPoint/CardCounter/Text",
]

const INTERACTIVE_OBJECTS: Array[String] = [
	"Props/LogDesk/SignInTray",
	"Props/LogDesk/SignInToken",
	"Props/Visitors/VisitorTray",
	"Props/Visitors/VisitorToken",
	"Props/Stock/CardTray",
	"Props/Stock/CardToken",
	"Props/Queue/GuestTray",
	"Props/Queue/GuestToken",
	"Props/CopyPoint/GuestCounter",
	"Props/CopyPoint/VisitorCounter",
	"Props/CopyPoint/CardCounter",
	"Props/CopyPoint/CopyPaper",
]

const CABLE_RUNS: Array[String] = [
	"KioskRun",
	"DeskRun",
	"Drop",
	"FloorRun",
	"VisitorKioskRun",
	"VisitorDeskRun",
	"VisitorDrop",
	"VisitorFloorRun",
	"VisitorBackRun",
]
## Visitor cable runs: world centre and size, from the spec's layout table.
const VISITOR_CABLE := {
	"VisitorKioskRun": [Vector3(-4.73, 0.735, 2.43), Vector3(0.04, 0.015, 0.28)],
	"VisitorDeskRun": [Vector3(-4.065, 0.735, 2.29), Vector3(1.37, 0.015, 0.04)],
	"VisitorDrop": [Vector3(-3.4, 0.36, 2.25), Vector3(0.04, 0.72, 0.02)],
	"VisitorFloorRun": [Vector3(-3.4, 0.018, -0.75), Vector3(0.04, 0.015, 6.0)],
	"VisitorBackRun": [Vector3(-1.71, 0.018, -3.75), Vector3(3.42, 0.015, 0.04)],
}
const VISITOR_SCALE := 1.5
const VISITOR_DESK_SCALE := 1.2
const VISITOR_PANEL_FRONT_Z := 2.96
const VISITOR_TITLE := "VISITORS"
const VISITOR_TITLE_PIXEL := 0.00168
const LANDING_FRONT_Z := 1.85
const FRAME := Vector2(1600, 900)
const WOOD_INK_TRIM := Color("#5a3a22")

## The sign stands in the spill's front edge; each front panel touches its desk or the copier.
const ALLOWED_OVERLAPS: Array[String] = [
	"Spill/FloorSpill+Spill/WetFloorSign",
	"LogDesk/SignInDesk+LogDesk/SignInTray",
	"LogDesk/SignInDesk+LogDesk/SignInToken",
	"Visitors/VisitorDesk+Visitors/VisitorTray",
	"Visitors/VisitorDesk+Visitors/VisitorToken",
	"Queue/QueueDesk+Queue/GuestTray",
	"Queue/QueueDesk+Queue/GuestToken",
	"Stock/StockDesk+Stock/CardTray",
	"Stock/StockDesk+Stock/CardToken",
	"CopyPoint/Copier+CopyPoint/GuestCounter",
	"CopyPoint/Copier+CopyPoint/VisitorCounter",
	"CopyPoint/Copier+CopyPoint/CardCounter",
]

## The mesh and surface each piece recolours to the floor's cream linen.
const CREAM_LINEN_OVERRIDES := {
	"Waiting/ChairLeft/Model/visitor_chair_body": 3,
	"Waiting/ChairRight/Model/visitor_chair_body": 3,
	"Arrival/CoatStand/Model/coat_stand_body": 4,
	"LogDesk/Rug/Model/rug_body": 0,
	"Stock/Rug/Model/rug_body": 0,
	"Visitors/Rug/Model/rug_body": 0,
	"LogDesk/ClerkChair/Model/office_chair_base/office_chair_seat": 2,
	"Queue/ClerkChair/Model/office_chair_base/office_chair_seat": 2,
	"Stock/ClerkChair/Model/office_chair_base/office_chair_seat": 2,
}
const CREAM_LINEN := Color("#e6dbc0")

var _ran := false


func _process(_delta: float) -> bool:
	if not _ran:
		_ran = true
		_run_test()
	return false


func _run_test() -> void:
	var failures: Array[String] = []
	var floor_scene := _load_floor()
	if floor_scene == null:
		failures.append("floor scene does not load")
		_finish(failures)
		return
	var props := floor_scene.get_node("Props") as Node3D
	_check_counts(props, failures)
	_check_removed(floor_scene, failures)
	_check_positions(floor_scene, failures)
	_check_pip(floor_scene, failures)
	_check_cream_linen(props, failures)
	_check_stations(props, failures)
	_check_visitor_corner(floor_scene, failures)
	_check_workstations(props, failures)
	_check_staff(props, failures)
	_check_bins(props, failures)
	_check_texts(props, failures)
	_check_cable(props, failures)
	_check_wiring(floor_scene, failures)
	_check_spill_blocks_direct_lines(props, failures)
	_check_collisions(props, failures)
	_check_copier_fits(props, failures)
	floor_scene.free()
	_check_concept_roles(failures)
	_finish(failures)


func _load_floor() -> Node3D:
	var packed := load(FLOOR_PATH) as PackedScene
	var floor_scene := packed.instantiate() as Node3D if packed != null else null
	if floor_scene != null:
		root.add_child(floor_scene)
	return floor_scene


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


func _check_positions(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in POSITIONS:
		var node := floor_scene.get_node_or_null(path) as Node3D
		if node == null:
			failures.append("%s is missing" % path)
		elif node.global_position.distance_to(POSITIONS[path]) > TOLERANCE:
			failures.append("%s is at %s" % [path, node.global_position])
	var copier := floor_scene.get_node_or_null("Props/CopyPoint/Copier") as Node3D
	if copier != null and absf(copier.global_basis.get_scale().x - COPIER_SCALE) > TOLERANCE:
		failures.append("the copier should be placed at scale %s" % COPIER_SCALE)
	for chair in ["Props/Waiting/ChairLeft", "Props/Waiting/ChairRight"]:
		var node := floor_scene.get_node_or_null(chair) as Node3D
		if node != null and node.global_basis.z.normalized().distance_to(Vector3.RIGHT) > TOLERANCE:
			failures.append("%s should face +X" % chair)


func _check_pip(floor_scene: Node, failures: Array[String]) -> void:
	var pip := floor_scene.get_node_or_null("Pip") as Node3D
	if pip == null or not pip.scene_file_path.ends_with("/npcs/pip.tscn"):
		failures.append("Pip should instance pip.tscn")
		return
	if absf(pip.global_basis.get_scale().x - 1.34) > TOLERANCE:
		failures.append("Pip should be scaled 1.34")
	if pip.global_basis.z.normalized().distance_to(Vector3.BACK) > TOLERANCE:
		failures.append("Pip should face +Z")


func _check_cream_linen(props: Node, failures: Array[String]) -> void:
	for path: String in CREAM_LINEN_OVERRIDES:
		var mesh := props.get_node_or_null(path) as MeshInstance3D
		var material := (
			mesh.get_surface_override_material(CREAM_LINEN_OVERRIDES[path]) as StandardMaterial3D
			if mesh != null
			else null
		)
		if material == null or not material.albedo_color.is_equal_approx(CREAM_LINEN):
			failures.append("%s has no cream linen override" % path)


## Three identical desks; holder left and supply right at local x -0.48 / 0.48, each with
## a front panel, on its own desk top, sharing one kind; supplies are endless.
func _check_stations(props: Node, failures: Array[String]) -> void:
	for desk_path: String in STATIONS:
		var desk := props.get_node_or_null(desk_path) as Node3D
		if desk == null:
			failures.append("%s is missing" % desk_path)
			continue
		if absf(desk.global_basis.get_scale().x - 1.5) > TOLERANCE:
			failures.append("%s should be placed at scale 1.5" % desk_path)
		var surface := _mesh_bounds(desk)
		var pieces: Array = STATIONS[desk_path]
		var previous_end := -INF
		for index in pieces.size():
			var parts := str(pieces[index]).split(":")
			var piece := props.get_node_or_null(parts[0]) as Node3D
			if piece == null:
				failures.append("%s is missing" % parts[0])
				continue
			if absf(piece.position.x - (-0.48 if index == 0 else 0.48)) > TOLERANCE:
				failures.append(
					"%s should sit at local x %s0.48" % [parts[0], "-" if index == 0 else ""]
				)
			if not piece.has_node("Body/FrontCollision"):
				failures.append("%s has no Body/FrontCollision" % parts[0])
			if piece.get_meta(&"object_label", "") != LABELS[parts[0]]:
				failures.append("%s should be labelled '%s'" % [parts[0], LABELS[parts[0]]])
			var bounds := _mesh_bounds(piece)
			if bounds.position.x <= previous_end:
				failures.append("%s overlaps the piece to its left" % parts[0])
			previous_end = bounds.end.x
			if (
				bounds.position.x < surface.position.x - TOLERANCE
				or bounds.end.x > surface.end.x + TOLERANCE
				or bounds.position.z < surface.position.z - TOLERANCE
				or bounds.end.z > surface.end.z + TOLERANCE
			):
				failures.append("%s overhangs %s" % [parts[0], desk_path])
			if parts.size() == 2:
				_check_holder(piece, parts[0], int(parts[1]), failures)
		var holder := str(pieces[0]).split(":")[0].get_file().trim_suffix("Tray")
		var supply := str(pieces[1]).get_file().trim_suffix("Token")
		if holder != supply:
			failures.append("%s pieces should share one kind" % desk_path)
		var token := props.get_node_or_null(str(pieces[1])) as Node
		if token == null or not token.get_meta(&"endless_supply", false):
			failures.append("%s should be an endless supply" % pieces[1])
	var kiosk := props.get_node_or_null("LogDesk/SignInTray") as Node
	if kiosk == null or kiosk.scene_file_path != OBJECTS_DIR + "sign_in_kiosk.tscn":
		failures.append("LogDesk/SignInTray should be the sign-in kiosk")
	elif kiosk.get_meta(&"code_variable", {}) != {1: "signed"}:
		failures.append("LogDesk/SignInTray should own signed in C1")
	for tray in ["Queue/GuestTray", "Stock/CardTray"]:
		var plate := props.get_node_or_null(tray + "/CountPlate") as Node3D
		if plate == null or absf(plate.scale.x - PLATE_SCALE) > 0.001:
			failures.append("%s/CountPlate should be scaled %s" % [tray, PLATE_SCALE])


## The self-service visitor corner: rug, smaller desk, VISITORS kiosk and endless stickers,
## clear of the landing and the waiting chairs, both visible with the LOG sheet in one view.
func _check_visitor_corner(floor_scene: Node, failures: Array[String]) -> void:
	var group := floor_scene.get_node_or_null("Props/Visitors") as Node3D
	var desk := floor_scene.get_node_or_null("Props/Visitors/VisitorDesk") as Node3D
	var kiosk := floor_scene.get_node_or_null("Props/Visitors/VisitorTray") as Node3D
	var token := floor_scene.get_node_or_null("Props/Visitors/VisitorToken") as Node3D
	var rug := floor_scene.get_node_or_null("Props/Visitors/Rug") as Node3D
	if group == null or desk == null or kiosk == null or token == null or rug == null:
		failures.append("Props/Visitors should hold Rug, VisitorDesk, VisitorTray, VisitorToken")
		return
	if absf(group.scale.x - VISITOR_SCALE) > TOLERANCE or group.rotation != Vector3.ZERO:
		failures.append("Props/Visitors should be scaled %s, unturned" % VISITOR_SCALE)
	if absf(desk.global_basis.get_scale().x - VISITOR_DESK_SCALE) > TOLERANCE:
		failures.append("VisitorDesk should be placed at scale %s" % VISITOR_DESK_SCALE)
	if group.get_node_or_null("Staff") != null or group.find_children("*Chair*").size() > 0:
		failures.append("the visitor corner is self-service: no clerk or chair")
	if kiosk.scene_file_path != OBJECTS_DIR + "sign_in_kiosk.tscn":
		failures.append("Visitors/VisitorTray should be a sign-in kiosk")
	if kiosk.get_meta(&"code_variable", {}) != {4: "visitors"}:
		failures.append("Visitors/VisitorTray should own visitors in C4")
	var title := kiosk.get_node_or_null("Title") as Label3D
	if (
		title == null
		or title.text != VISITOR_TITLE
		or absf(title.pixel_size - VISITOR_TITLE_PIXEL) > 0.00001
	):
		failures.append("the visitor kiosk Title should read '%s'" % VISITOR_TITLE)
	if token.scene_file_path != OBJECTS_DIR + "visitor_token.tscn":
		failures.append("Visitors/VisitorToken should be the visitor sticker")
	if not token.get_meta(&"endless_supply", false):
		failures.append("Visitors/VisitorToken should be an endless supply")
	_check_holder(kiosk, "Visitors/VisitorTray", 3, failures)
	var top := _mesh_bounds(desk)
	for piece: Node3D in [kiosk, token]:
		var path := "Visitors/" + str(piece.name)
		if piece.get_meta(&"object_label", "") != LABELS[path]:
			failures.append("%s should be labelled '%s'" % [path, LABELS[path]])
		var bounds := _mesh_bounds(piece)
		if (
			bounds.position.x < top.position.x - TOLERANCE
			or bounds.end.x > top.end.x + TOLERANCE
			or bounds.position.z < top.position.z - TOLERANCE
			or bounds.end.z > top.end.z + TOLERANCE
		):
			failures.append("%s overhangs the visitor desk" % path)
		var panel := piece.get_node_or_null("Body/FrontCollision") as CollisionShape3D
		if panel == null or absf(_world_box(panel).end.z - VISITOR_PANEL_FRONT_Z) > TOLERANCE:
			failures.append("%s front panel should face z %s" % [path, VISITOR_PANEL_FRONT_Z])
	if _mesh_bounds(kiosk).end.x >= _mesh_bounds(token).position.x:
		failures.append("the visitor kiosk should sit left of the stickers")
	var mat := (
		(
			(desk.get_node("Model/registration_desk_body") as MeshInstance3D)
			. get_surface_override_material(2)
		)
		as StandardMaterial3D
	)
	if mat == null or not mat.albedo_color.is_equal_approx(PAINT_SAGE_DARK):
		failures.append("VisitorDesk should have a paint_sage_dark top")
	var rug_plan := _plan(_mesh_bounds(rug))
	if rug_plan.position.y <= LANDING_FRONT_Z:
		failures.append("the visitor rug reaches the lift landing (z %.3f)" % rug_plan.position.y)
	for chair in ["Props/Waiting/ChairLeft", "Props/Waiting/ChairRight"]:
		var body := floor_scene.get_node_or_null(chair + "/Body/Collision") as CollisionShape3D
		if body != null and _plan(_world_box(body)).intersects(rug_plan):
			failures.append("the visitor rug runs under %s" % chair)
	var camera := floor_scene.get_node_or_null("PreviewCamera") as Camera3D
	var sheet := floor_scene.get_node_or_null("Props/CopyPoint/VisitorCounter/Text") as Node3D
	var digit := kiosk.get_node_or_null("CountPlate/Text") as Node3D
	if camera != null and sheet != null and digit != null:
		for label: Node3D in [digit, sheet]:
			if not _in_frame(camera, label.global_position):
				failures.append("%s is outside the camera frame" % label.get_path())


func _in_frame(camera: Camera3D, point: Vector3) -> bool:
	var projection := Projection.create_perspective(
		camera.fov, FRAME.x / FRAME.y, camera.near, camera.far
	)
	var view := camera.global_transform.affine_inverse() * point
	var clip := projection * Vector4(view.x, view.y, view.z, 1.0)
	if clip.w <= 0.0:
		return false
	return absf(clip.x / clip.w) <= 1.0 and absf(clip.y / clip.w) <= 1.0


## Each station: a rug at the shared size, a dark sage desk top, and the clerk's chair and
## laptop in the gap between holder and supply.
func _check_workstations(props: Node, failures: Array[String]) -> void:
	for index in STATION_GROUPS.size():
		var group := STATION_GROUPS[index]
		var rug := props.get_node_or_null(group + "/Rug") as Node3D
		if rug == null or not rug.scale.is_equal_approx(RUG_SCALE):
			failures.append("%s/Rug should be scaled %s" % [group, RUG_SCALE])
		var body := props.get_node_or_null(DESK_TOPS[index] + "/Model/registration_desk_body")
		var top := (
			(body as MeshInstance3D).get_surface_override_material(2) as StandardMaterial3D
			if body is MeshInstance3D
			else null
		)
		if top == null or not top.albedo_color.is_equal_approx(PAINT_SAGE_DARK):
			failures.append("%s should have a paint_sage_dark top" % DESK_TOPS[index])
		var chair := props.get_node_or_null(group + "/ClerkChair") as Node3D
		if chair == null or chair.scene_file_path != OBJECTS_DIR + "office_chair.tscn":
			failures.append("%s/ClerkChair should be an office chair" % group)
		elif not chair.position.is_equal_approx(CHAIR_LOCAL) or chair.rotation != Vector3.ZERO:
			failures.append("%s/ClerkChair should sit at local %s, unturned" % [group, CHAIR_LOCAL])
		var laptop := props.get_node_or_null(group + "/ClerkLaptop") as Node3D
		if laptop == null or laptop.scene_file_path != OBJECTS_DIR + "laptop.tscn":
			failures.append("%s/ClerkLaptop should be a laptop" % group)
			continue
		if not laptop.position.is_equal_approx(LAPTOP_LOCAL) or laptop.rotation != Vector3.ZERO:
			failures.append(
				"%s/ClerkLaptop should sit at local %s, unturned" % [group, LAPTOP_LOCAL]
			)
		if not laptop.find_children("*", "Label3D", true, false).is_empty():
			failures.append("%s/ClerkLaptop should show no text" % group)
		var pieces: Array = STATIONS[DESK_TOPS[index]]
		var holder := _mesh_bounds(props.get_node(str(pieces[0]).split(":")[0]) as Node3D)
		var supply := _mesh_bounds(props.get_node(str(pieces[1])) as Node3D)
		var own := _mesh_bounds(laptop)
		if own.position.x <= holder.end.x or own.end.x >= supply.position.x:
			failures.append("%s/ClerkLaptop should sit between holder and supply" % group)


## Three seated, typing clerks in tree order, each at its chair, with the spec's looks.
func _check_staff(props: Node, failures: Array[String]) -> void:
	var staff := props.get_node_or_null("Staff")
	if staff == null or staff.get_child_count() != STAFF.size():
		failures.append("Props/Staff should hold exactly %d clerks" % STAFF.size())
		return
	for index in STAFF.size():
		var spec: Array = STAFF[index]
		var clerk := staff.get_child(index) as Node3D
		if clerk.name != spec[0] or clerk.scene_file_path != COWORKER_SCENE:
			failures.append("Staff child %d should be the random coworker %s" % [index, spec[0]])
			continue
		if clerk.get(&"gender") != spec[2] or clerk.get(&"look_seed") != spec[3]:
			failures.append("%s should be gender %d, seed %d" % [spec[0], spec[2], spec[3]])
		if not clerk.get(&"seated") or not clerk.get(&"using_computer"):
			failures.append("%s should be seated and using the computer" % spec[0])
		if absf(clerk.global_basis.get_scale().x - CHARACTER_SCALE) > TOLERANCE:
			failures.append("%s should be scaled %s" % [spec[0], CHARACTER_SCALE])
		var chair := props.get_node_or_null(str(spec[1]) + "/ClerkChair") as Node3D
		if (
			chair != null
			and (
				clerk.global_position.distance_to(chair.global_position + CLERK_OFFSET) > TOLERANCE
			)
		):
			failures.append("%s should sit at its chair + %s" % [spec[0], CLERK_OFFSET])
	if staff.get_child(0).get(&"accessory_1") != "None":
		failures.append("SignInClerk should wear no accessory_1")


func _check_holder(tray: Node, path: String, spots: int, failures: Array[String]) -> void:
	if not tray.get_node_or_null("CountPlate/Text") is Label3D:
		failures.append("%s needs a CountPlate/Text" % path)
	for index in range(1, spots + 2):
		if tray.has_node("DropSpot%d" % index) != (index <= spots):
			failures.append("%s should have exactly %d drop spots" % [path, spots])


## Three copy sheets, QUEUE, LOG, CARDS left to right, each on its bin anchor with a front
## panel, its kind matching the holder it copies.
func _check_bins(props: Node, failures: Array[String]) -> void:
	var copier := props.get_node_or_null("CopyPoint/Copier/Model") as Node3D
	var previous_x := -INF
	for index in BINS.size():
		var spec: Array = BINS[index]
		var sheet := props.get_node_or_null(str(spec[0])) as Node3D
		if sheet == null or sheet.scene_file_path != OBJECTS_DIR + "copy_sheet.tscn":
			failures.append("%s should be a copy sheet" % spec[0])
			continue
		var anchor := (
			copier.get_node_or_null("copier_sorter_bin_%d_anchor" % (index + 1)) as Node3D
			if copier != null
			else null
		)
		if anchor == null or sheet.global_position.distance_to(anchor.global_position) > TOLERANCE:
			failures.append("%s should sit on bin %d's anchor" % [spec[0], index + 1])
		if sheet.global_position.x <= previous_x:
			failures.append("%s should be right of the previous bin" % spec[0])
		previous_x = sheet.global_position.x
		var caption := sheet.get_node_or_null("Caption") as Label3D
		if caption == null or caption.text != spec[1]:
			failures.append("%s/Caption should read '%s'" % [spec[0], spec[1]])
		var plate := (
			copier.get_node_or_null("copier_sorter_caption_%d_anchor" % (index + 1)) as Node3D
			if copier != null
			else null
		)
		if (
			caption != null
			and (
				plate == null
				or caption.global_position.distance_to(plate.global_position) > TOLERANCE
			)
		):
			failures.append("%s/Caption should sit on caption plate %d" % [spec[0], index + 1])
		if sheet.get_meta(&"object_label", "") != spec[2]:
			failures.append("%s should be labelled '%s'" % [spec[0], spec[2]])
		if not sheet.has_node("Body/FrontCollision"):
			failures.append("%s has no Body/FrontCollision" % spec[0])
		var kind := str(spec[0]).get_file().trim_suffix("Counter")
		if str(spec[3]).get_file().trim_suffix("Tray") != kind:
			failures.append("%s should copy %s" % [spec[0], spec[3]])


func _check_texts(props: Node, failures: Array[String]) -> void:
	for path in DISPLAY_TEXTS:
		var label := props.get_node_or_null(path) as Label3D
		if label == null or label.text != "0":
			failures.append("%s should read '0'" % path)
	var digit := RegEx.create_from_string("\\d")
	for label in props.find_children("*", "Label3D", true, false):
		var path := str(props.get_path_to(label))
		if not DISPLAY_TEXTS.has(path) and digit.search((label as Label3D).text) != null:
			failures.append("%s shows a number" % path)


func _check_cable(props: Node, failures: Array[String]) -> void:
	for run in CABLE_RUNS:
		var mesh := props.get_node_or_null("Cable/" + run) as MeshInstance3D
		var box := mesh.mesh as BoxMesh if mesh != null else null
		var material := box.material as StandardMaterial3D if box != null else null
		if material == null or not material.albedo_color.is_equal_approx(WOOD_INK_TRIM):
			failures.append("Cable/%s should be a wood_ink_trim BoxMesh" % run)
	var floor_run := props.get_node_or_null("Cable/FloorRun") as MeshInstance3D
	if floor_run != null:
		var box := floor_run.global_transform * floor_run.get_aabb()
		if absf(box.get_center().x) > TOLERANCE:
			failures.append("the floor cable should run on the centre line")
	for run: String in VISITOR_CABLE:
		var mesh := props.get_node_or_null("Cable/" + run) as MeshInstance3D
		if mesh == null:
			continue
		var box := mesh.global_transform * mesh.get_aabb()
		var spec: Array = VISITOR_CABLE[run]
		if (
			box.get_center().distance_to(spec[0]) > TOLERANCE
			or not box.size.is_equal_approx(spec[1])
		):
			failures.append("Cable/%s should be %s at %s" % [run, spec[1], spec[0]])


func _check_wiring(floor_scene: Node, failures: Array[String]) -> void:
	var paths: Array[String] = []
	for path: NodePath in floor_scene.get(&"interactive_objects"):
		paths.append(str(path))
		if floor_scene.get_node_or_null(path) == null:
			failures.append("interactive object %s is missing" % path)
	if paths != INTERACTIVE_OBJECTS:
		failures.append("interactive_objects should be exactly %s" % [INTERACTIVE_OBJECTS])


## Every straight line from the lift landing to the kiosk front crosses the spill or its sign.
func _check_spill_blocks_direct_lines(props: Node, failures: Array[String]) -> void:
	var rects: Array[Rect2] = []
	for path in ["Spill/FloorSpill/Body/Collision", "Spill/WetFloorSign/Body/Collision"]:
		var collision := props.get_node_or_null(path) as CollisionShape3D
		if collision == null:
			failures.append("missing obstacle collision " + path)
			return
		rects.append(_plan(_world_box(collision)))
	var steps := float(LINE_SAMPLES - 1)
	for ix in LINE_SAMPLES:
		for iz in LINE_SAMPLES:
			var from := LIFT_LANDING.position + LIFT_LANDING.size * Vector2(ix / steps, iz / steps)
			for it in LINE_SAMPLES:
				var to := KIOSK_FRONT_FROM.lerp(KIOSK_FRONT_TO, it / steps)
				if not (_segment_hits(from, to, rects[0]) or _segment_hits(from, to, rects[1])):
					failures.append("the line %s -> %s to the kiosk misses the spill" % [from, to])
					return


func _check_collisions(props: Node, failures: Array[String]) -> void:
	var boxes: Array[AABB] = []
	var names: Array[String] = []
	for node in props.find_children("*", "CollisionShape3D", true, false):
		var box := _world_box(node as CollisionShape3D)
		var prop := str(props.get_path_to(node.get_parent().get_parent()))
		var plan := _plan(box)
		if (
			box.position.x < USABLE_MIN.x - OVERLAP_TOLERANCE
			or box.position.z < USABLE_MIN.y - OVERLAP_TOLERANCE
			or box.end.x > USABLE_MAX.x + OVERLAP_TOLERANCE
			or box.end.z > USABLE_MAX.y + OVERLAP_TOLERANCE
		):
			failures.append("%s leaves the usable area (%s)" % [prop, box])
		if LIFT_LANDING.intersects(plan):
			failures.append("%s blocks the lift landing" % prop)
		for i in boxes.size():
			if (
				boxes[i].grow(-OVERLAP_TOLERANCE).intersects(box)
				and not ALLOWED_OVERLAPS.has(names[i] + "+" + prop)
				and not ALLOWED_OVERLAPS.has(prop + "+" + names[i])
			):
				failures.append("%s overlaps %s" % [prop, names[i]])
		boxes.append(box)
		names.append(prop)
	if boxes.is_empty():
		failures.append("no collision boxes found under Props")
		return
	for index in STATION_GROUPS.size():
		var gap := (
			boxes[names.find(DESK_TOPS[index])].position.z
			- boxes[names.find(STATION_GROUPS[index] + "/ClerkChair")].end.z
		)
		if gap < CHAIR_GAP:
			failures.append(
				"%s/ClerkChair is %.3f m behind its desk" % [STATION_GROUPS[index], gap]
			)
	var sign_in := boxes[names.find("LogDesk/SignInDesk")]
	var spill := boxes[names.find("Spill/FloorSpill")]
	if sign_in.position.x - spill.end.x >= PLAYER_WIDTH:
		failures.append("the spill leaves a walkable gap at the sign-in desk's end")
	for i in boxes.size():
		if not names[i].get_file().contains("Chair") or names[i] == "LogDesk/ClerkChair":
			continue
		var chair := boxes[i]
		if (
			chair.end.x > sign_in.position.x
			and chair.position.x < sign_in.end.x
			and chair.end.z <= sign_in.position.z
			and chair.end.z > COPIER_FRONT_Z
		):
			failures.append("%s stands behind the sign-in desk" % names[i])


## The whole copier stays in front of the board ledge and off the back wainscot.
func _check_copier_fits(props: Node, failures: Array[String]) -> void:
	var copier := props.get_node_or_null("CopyPoint/Copier") as Node3D
	if copier == null:
		failures.append("the copier is missing")
		return
	var box := _mesh_bounds(copier)
	if box.position.z <= BOARD_LEDGE_FRONT_Z:
		failures.append("the copier back %.3f reaches under the board ledge" % box.position.z)
	if box.position.z < BACK_WALL_Z + 0.05 - OVERLAP_TOLERANCE:
		failures.append("the copier back is %.3f m off the wall" % (box.position.z - BACK_WALL_Z))


## Real-scene wiring: kiosk and holders are trays, supplies are tokens, and each bin is a
## mirror COUNTER_DISPLAY whose key a holder owns, so pressing it copies that count.
func _check_concept_roles(failures: Array[String]) -> void:
	var floor_scene := _load_floor()
	var registry := WorldInteractionRegistry.new()
	var concepts := ConceptInteractionRegistry.new(registry)
	var actions := RoomConceptActions.new(concepts, registry)
	actions.bind_room_slots(
		WorldFloorInteractableBinder.new().bind_floor_root(floor_scene, registry)
	)
	for id: StringName in [&"sign_in_tray", &"visitor_tray", &"card_tray", &"guest_tray"]:
		if actions.get_prop_role(id) != ROLE.TRAY:
			failures.append("%s should classify as TRAY" % id)
	for id: StringName in [&"sign_in_token", &"visitor_token", &"card_token", &"guest_token"]:
		if actions.get_prop_role(id) != ROLE.TOKEN:
			failures.append("%s should classify as TOKEN" % id)
	for pair: Array in BIN_MIRRORS:
		if actions.get_prop_role(pair[0]) != ROLE.COUNTER_DISPLAY:
			failures.append("%s should classify as COUNTER_DISPLAY" % pair[0])
		if not concepts.has_concept_key(pair[1]):
			failures.append("%s mirrors %s, which no holder owns" % pair)
	actions.challenge_id = 4
	actions.use_object(&"visitor_token")
	actions.use_object(&"visitor_tray")
	actions.use_object(&"visitor_counter")
	var sheet := floor_scene.get_node("Props/CopyPoint/VisitorCounter/Text") as Label3D
	var screen := floor_scene.get_node("Props/Visitors/VisitorTray/CountPlate/Text") as Label3D
	if sheet.text != "1" or screen.text != "1":
		failures.append("one sticker should show 1 on the visitor kiosk and the LOG sheet")
	_check_copies_hold(actions, failures)
	floor_scene.free()


## Each challenge acted out: set the live count, press its bin, change the live count.
## The bin keeps the old number and RUN reads both under the challenge's names.
func _check_copies_hold(actions: RoomConceptActions, failures: Array[String]) -> void:
	for run: Array in COPY_RUNS:
		var challenge_id := run[0] as int
		actions.challenge_id = challenge_id
		actions.reset_room_objects()
		_set_tray_count(actions, run[1], run[2], run[4])
		actions.use_object(run[3])
		_set_tray_count(actions, run[1], run[2], run[5])
		var values := RoomCodeValues.read(actions, challenge_id)
		if values != run[6]:
			failures.append("C%d should read %s, got %s" % [challenge_id, run[6], values])


func _set_tray_count(
	actions: RoomConceptActions, token: StringName, tray: StringName, count: int
) -> void:
	while actions.get_tray_token_count(tray) < count:
		actions.use_object(token)
		actions.use_object(tray)
	while actions.get_tray_token_count(tray) > count:
		actions.use_object(tray)
		actions.return_held_items()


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


func _plan(box: AABB) -> Rect2:
	return Rect2(box.position.x, box.position.z, box.size.x, box.size.z)


## True when the segment from -> to touches the rectangle (Liang-Barsky clipping).
func _segment_hits(from: Vector2, to: Vector2, rect: Rect2) -> bool:
	var delta := to - from
	var t_min := 0.0
	var t_max := 1.0
	for check: Vector2 in [
		Vector2(-delta.x, from.x - rect.position.x),
		Vector2(delta.x, rect.end.x - from.x),
		Vector2(-delta.y, from.y - rect.position.y),
		Vector2(delta.y, rect.end.y - from.y),
	]:
		if is_zero_approx(check.x):
			if check.y < 0.0:
				return false
			continue
		var t := check.y / check.x
		if check.x < 0.0:
			t_min = maxf(t_min, t)
		else:
			t_max = minf(t_max, t)
		if t_min > t_max:
			return false
	return true


func _finish(failures: Array[String]) -> void:
	if failures.is_empty():
		print("Floor 3 props test: PASS")
		quit(0)
		return
	for failure in failures:
		push_error("Floor 3 props test: " + failure)
	print("Floor 3 props test: FAIL (%d issue(s))" % failures.size())
	quit(1)
