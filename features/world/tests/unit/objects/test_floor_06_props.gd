extends SceneTree

## Headless test for floor 6's props (docs/design/rooms/floor_06_invoice_corner.md).
##
## Checks the counts the challenges rely on (three fee tokens, one base tile, one TOTAL
## counter, one invoice board), every piece's spot and the turned pieces' facing, the
## board, counter and token labels, the floor's own finishes, the emergency-lit route
## (three steady lights with their glow, six arrows, none of it in Flicker), the exact
## interactive objects, and that no collision box leaves the usable floor or overlaps
## another.
##
## Usage:
##   godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_06_props.gd

const FLOOR_PATH := "res://features/gameplay/scenes/levels/floor_06_invoice_corner.tscn"
const OBJECTS_DIR := "res://features/world/scenes/objects/"
const TOLERANCE := 0.01
const OVERLAP_TOLERANCE := 0.001
const COLOR_TOLERANCE := 0.002

## The heater-cover line, the back wainscot and the open front edge.
const ROOM_MIN := Vector2(-6.6, -5.05)
const ROOM_MAX := Vector2(6.6, 4.44)
const LIFT_LANDING_MIN := Vector2(-6.85, 0.1)
const LIFT_LANDING_MAX := Vector2(-5.2, 1.7)
const MIN_GLOW_RANGE := 4.0
const GLOW_COLOR := Color(0.96, 0.65, 0.24)
## The direct route from the lift to the desk front (spec Routes): no collision box on it.
const DIRECT_ROUTE := Rect2(-5.2, 0.0, 7.39, 1.0)

## How many of each object scene sit under Props.
const COUNTS := {
	"display_board.tscn": 1,
	"numeric_counter.tscn": 1,
	"number_token.tscn": 4,
	"office_desk.tscn": 2,
	"office_chair.tscn": 1,
	"visitor_chair.tscn": 4,
	"side_table.tscn": 4,
	"paper_stack.tscn": 6,
	"file_folder.tscn": 4,
	"filing_cabinet.tscn": 2,
	"rug.tscn": 2,
	"floor_lamp.tscn": 2,
	"storage_shelf.tscn": 1,
	"floor_planter.tscn": 3,
	"emergency_light.tscn": 3,
	"floor_arrow.tscn": 6,
}

## World positions from the spec's Layout table.
const POSITIONS := {
	"Props/InvoiceBoard/Board": Vector3(0, 0, -3.85),
	"Props/InvoiceBoard/SideTableLeft": Vector3(-1.55, 0, -3.9),
	"Props/InvoiceBoard/SideTableRight": Vector3(1.55, 0, -3.9),
	"Props/InvoiceBoard/InvoicesIn": Vector3(-1.55, 0.6, -3.9),
	"Props/InvoiceBoard/InvoicesOut": Vector3(1.55, 0.6, -3.9),
	"Props/CheckingDesk/DeskLeft": Vector3(-1.1, 0, -1.3),
	"Props/CheckingDesk/DeskRight": Vector3(1.1, 0, -1.3),
	"Props/CheckingDesk/TotalCounter": Vector3(0, 1.32, -0.925),
	"Props/CheckingDesk/FeeToken1": Vector3(-1.6, 0.93, -1.4),
	"Props/CheckingDesk/FeeToken2": Vector3(-1.2, 0.93, -1.4),
	"Props/CheckingDesk/FeeToken3": Vector3(-0.8, 0.93, -1.4),
	"Props/CheckingDesk/BaseTile": Vector3(0.8, 0.93, -1.4),
	"Props/CheckingDesk/DeskFolder": Vector3(1.8, 0.93, -1.45),
	"Props/CheckingDesk/ClerkChair": Vector3(1.2, 0, -2.2),
	"Props/InvoiceFiles/CabinetLeft": Vector3(-5.4, 0, -4.55),
	"Props/InvoiceFiles/CabinetRight": Vector3(-4.6, 0, -4.55),
	"Props/InvoiceFiles/CabinetPapers": Vector3(-5.4, 1.66, -4.5),
	"Props/InvoiceFiles/CabinetFolder": Vector3(-4.6, 1.66, -4.5),
	"Props/ClientCorner/Rug": Vector3(4.6, 0, -2.1),
	"Props/ClientCorner/ChairBack": Vector3(4.4, 0, -2.85),
	"Props/ClientCorner/ChairFront": Vector3(4.4, 0, -1.35),
	"Props/ClientCorner/SideTable": Vector3(4.4, 0, -2.1),
	"Props/ClientCorner/SidePapers": Vector3(4.4, 0.6, -2.1),
	"Props/ClientCorner/FloorLamp": Vector3(4.4, 0, -0.4),
	"Props/ClientCorner/Shelf": Vector3(4.6, 0, -4.65),
	"Props/ClientCorner/ShelfFolder1": Vector3(4.3, 1.17, -4.65),
	"Props/ClientCorner/ShelfFolder2": Vector3(4.9, 1.17, -4.65),
	"Props/ClientCorner/ShelfPapers": Vector3(4.6, 0.67, -4.65),
	"Props/Planters/PlanterLift": Vector3(-6.15, 0, -0.55),
	"Props/Planters/FrontLamp": Vector3(5.2, 0, 3.9),
	"Props/ClientQueue/QueueRug": Vector3(0, 0, 2.3),
	"Props/ClientQueue/QueueChairLeft": Vector3(-0.76, 0, 2.2),
	"Props/ClientQueue/QueueChairRight": Vector3(0.76, 0, 2.2),
	"Props/ClientQueue/QueueTable": Vector3(0, 0, 2.2),
	"Props/ClientQueue/QueuePapers": Vector3(0, 0.6, 2.2),
	"Props/Planters/PlanterFrontLeft": Vector3(-6.1, 0, 3.9),
	"Props/Planters/PlanterFrontRight": Vector3(6.1, 0, 3.9),
	"Props/Obstacle/EmergencyLight1": Vector3(-6.76, 2.0, -0.85),
	"Props/Obstacle/EmergencyLight2": Vector3(-6.76, 2.0, -4.5),
	"Props/Obstacle/EmergencyLight3": Vector3(-3.1, 2.0, -4.96),
	"Props/Obstacle/RouteArrow1": Vector3(-5.4, 0.01, -0.2),
	"Props/Obstacle/RouteArrow2": Vector3(-5.4, 0.01, -1.2),
	"Props/Obstacle/RouteArrow3": Vector3(-5.4, 0.01, -2.2),
	"Props/Obstacle/RouteArrow4": Vector3(-4.6, 0.01, -3.0),
	"Props/Obstacle/RouteArrow5": Vector3(-3.7, 0.01, -3.0),
	"Props/Obstacle/RouteArrow6": Vector3(-2.8, 0.01, -3.0),
}

## +Z of each turned piece; arrows point along their -Z.
const FACINGS := {
	"Props/ClientQueue/QueueChairLeft": Vector3(0, 0, -1),
	"Props/ClientQueue/QueueChairRight": Vector3(0, 0, -1),
	"Props/ClientCorner/Rug": Vector3(1, 0, 0),
	"Props/ClientCorner/ChairBack": Vector3(-1, 0, 0),
	"Props/ClientCorner/ChairFront": Vector3(-1, 0, 0),
	"Props/Obstacle/EmergencyLight1": Vector3(1, 0, 0),
	"Props/Obstacle/EmergencyLight2": Vector3(1, 0, 0),
	"Props/Obstacle/EmergencyLight3": Vector3(0, 0, 1),
	"Props/Obstacle/RouteArrow1": Vector3(0, 0, 1),
	"Props/Obstacle/RouteArrow4": Vector3(-1, 0, 0),
	"Props/Obstacle/RouteArrow6": Vector3(-1, 0, 0),
}

## The counter screen is 0.184 m tall in the model; a Fredoka digit is about 0.7 em.
const SCREEN_HEIGHT := 0.184
const DIGIT_EM := 0.7
const TEXTS := {
	"Props/InvoiceBoard/Board/Text": "INVOICE",
	"Props/CheckingDesk/TotalCounter/Text": "0",
	"Props/CheckingDesk/FeeToken1/Text": "",
	"Props/CheckingDesk/FeeToken2/Text": "",
	"Props/CheckingDesk/FeeToken3/Text": "",
	"Props/CheckingDesk/BaseTile/Text": "",
}

## Spec Finishes: material name to colour.
const COLORS := {
	"wood_walnut": Color("#6b4630"),
	"kraft_walnut": Color("#7a5638"),
	"board_navy": Color("#2c3a4e"),
	"paint_navy": Color("#3f4f66"),
	"paint_navy_dark": Color("#2f3b4d"),
	"cloth_slate": Color(0.31, 0.46, 0.61),
	"cloth_charcoal": Color("#4c535c"),
	"arrow_amber": Color("#e0b04a"),
	"paper_warm": Color("#f4ecd8"),
}

## Stock materials the spec replaces on every mesh of an instance (a missed sub-mesh
## would still show one). Frames and legs the spec keeps in wood_warm are not listed.
const STOCK_SWEEP := {
	"Props/InvoiceBoard/Board": ["board_green"],
	"Props/CheckingDesk/DeskLeft": ["wood_warm", "kraft_body"],
	"Props/CheckingDesk/DeskRight": ["wood_warm", "kraft_body"],
	"Props/CheckingDesk/BaseTile": ["kraft_body"],
	"Props/CheckingDesk/ClerkChair": ["cloth_teal"],
	"Props/InvoiceFiles/CabinetLeft": ["paint_sage", "paint_sage_dark"],
	"Props/InvoiceFiles/CabinetRight": ["paint_sage", "paint_sage_dark"],
	"Props/ClientCorner/Rug": ["cloth_sage"],
	"Props/ClientCorner/ChairBack": ["cloth_terracotta"],
	"Props/ClientCorner/ChairFront": ["cloth_terracotta"],
	"Props/ClientCorner/FloorLamp": ["cloth_sage"],
	"Props/Planters/FrontLamp": ["cloth_sage"],
	"Props/ClientQueue/QueueRug": ["cloth_sage"],
	"Props/ClientQueue/QueueChairLeft": ["cloth_terracotta"],
	"Props/ClientQueue/QueueChairRight": ["cloth_terracotta"],
}
const INTERACTIVE: Array[String] = [
	"Props/InvoiceBoard/Board",
	"Props/CheckingDesk/TotalCounter",
	"Props/CheckingDesk/FeeToken1",
	"Props/CheckingDesk/FeeToken2",
	"Props/CheckingDesk/FeeToken3",
	"Props/CheckingDesk/BaseTile",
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
	var tile := props.get_node_or_null("CheckingDesk/BaseTile") as Node3D
	if tile == null or not tile.scale.is_equal_approx(Vector3.ONE * 2.0):
		failures.append("the base tile should be a number_token at scale 2.0")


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
			failures.append("%s should read '%s'" % [path, TEXTS[path]])
	# R10: TOTAL's digit fills about 70% of the 0.184 m screen and reads as a lit digit.
	var total := floor_scene.get_node_or_null("Props/CheckingDesk/TotalCounter/Text") as Label3D
	if total != null:
		var digit_height := total.font_size * total.pixel_size * DIGIT_EM
		if digit_height < SCREEN_HEIGHT * 0.65 or digit_height > SCREEN_HEIGHT * 0.8:
			failures.append("TOTAL digit is %.3f m, not about 70%% of the screen" % digit_height)
		if total.modulate.v < 0.95 or total.outline_size <= 0:
			failures.append("TOTAL digit should be bright with a light outline")


func _expected_finishes() -> Dictionary:
	var finishes := {
		"Props/InvoiceBoard/Board/Model/display_board_frame/display_board_face": {0: "board_navy"},
		"Props/CheckingDesk/BaseTile/Model/number_token_body": {0: "board_navy"},
		"Props/CheckingDesk/ClerkChair/Model/office_chair_base/office_chair_seat":
		{2: "cloth_slate"},
		"Props/ClientCorner/Rug/Model/rug_body": {0: "cloth_slate"},
		"Props/ClientCorner/FloorLamp/Model/floor_lamp_body": {2: "cloth_slate"},
		"Props/Planters/FrontLamp/Model/floor_lamp_body": {2: "cloth_slate"},
		"Props/ClientQueue/QueueRug/Model/rug_body": {0: "cloth_charcoal"},
		"Props/ClientQueue/QueueTable/Model/side_table_body": {0: "wood_walnut"},
		"Props/ClientCorner/SideTable/Model/side_table_body": {0: "wood_walnut"},
	}
	for side in ["Left", "Right"]:
		var desk := "Props/CheckingDesk/Desk%s/Model/" % side
		finishes[desk + "office_desk_body"] = {0: "wood_walnut", 3: "kraft_walnut"}
		finishes[desk + "office_desk_counter"] = {0: "wood_walnut", 2: "kraft_walnut"}
		for drawer in range(1, 4):
			finishes[desk + "office_desk_body/office_desk_drawer_%d" % drawer] = {0: "kraft_walnut"}
		finishes["Props/InvoiceBoard/SideTable%s/Model/side_table_body" % side] = {0: "wood_walnut"}
		var cabinet := "Props/InvoiceFiles/Cabinet%s/Model/filing_cabinet_body" % side
		finishes[cabinet] = {2: "paint_navy", 3: "paint_navy_dark"}
		for drawer in range(1, 4):
			finishes[cabinet + "/filing_cabinet_drawer_%d" % drawer] = {
				0: "paint_navy", 2: "paint_navy_dark"
			}
	for chair in [
		"ClientCorner/ChairBack",
		"ClientCorner/ChairFront",
		"ClientQueue/QueueChairLeft",
		"ClientQueue/QueueChairRight"
	]:
		finishes["Props/%s/Model/visitor_chair_body" % chair] = {3: "cloth_charcoal"}
	for folder in [
		"CheckingDesk/DeskFolder",
		"InvoiceFiles/CabinetFolder",
		"ClientCorner/ShelfFolder1",
		"ClientCorner/ShelfFolder2",
	]:
		finishes["Props/%s/Model/file_folder_body" % folder] = {0: "paper_warm", 3: "paper_warm"}
	for i in range(1, 7):
		finishes["Props/Obstacle/RouteArrow%d/Model/floor_arrow_body" % i] = {0: "arrow_amber"}
	return finishes


func _check_finishes(floor_scene: Node, failures: Array[String]) -> void:
	var finishes := _expected_finishes()
	for path: String in finishes:
		var mesh := floor_scene.get_node_or_null(path) as MeshInstance3D
		if mesh == null:
			failures.append("missing mesh " + path)
			continue
		for surface: int in finishes[path]:
			var name: String = finishes[path][surface]
			var material := mesh.get_surface_override_material(surface) as StandardMaterial3D
			if (
				material == null
				or material.resource_name != name
				or not _same_color(material.albedo_color, COLORS[name])
			):
				failures.append("%s surface %d should use %s" % [path, surface, name])
	# Catch a missed sub-mesh: no overridden instance may still show a replaced stock material.
	for instance: String in STOCK_SWEEP:
		for node in _descendants(floor_scene.get_node(instance)):
			var mesh := node as MeshInstance3D
			if mesh == null:
				continue
			for surface in mesh.get_surface_override_material_count():
				var material := mesh.get_active_material(surface)
				if material != null and material.resource_name in STOCK_SWEEP[instance]:
					failures.append(
						"%s surface %d still uses %s" % [mesh.name, surface, material.resource_name]
					)


func _check_interactive(floor_scene: Node, failures: Array[String]) -> void:
	var paths: Array = floor_scene.get("interactive_objects")
	var actual: Array[String] = []
	for path: NodePath in paths:
		actual.append(str(path))
		if floor_scene.get_node_or_null(path) == null:
			failures.append("interactive object %s does not exist" % path)
	if actual != INTERACTIVE:
		failures.append("interactive_objects should be %s, found %s" % [INTERACTIVE, actual])


## The lit route: each light has a steady glow that reaches the floor, and Flicker
## animates only the lamp and the picture light, never the obstacle.
func _check_obstacle(floor_scene: Node, failures: Array[String]) -> void:
	for i in range(1, 4):
		var path := "Props/Obstacle/EmergencyLight%d/Glow" % i
		var glow := floor_scene.get_node_or_null(path) as OmniLight3D
		if glow == null:
			failures.append("missing " + path)
		elif not _same_color(glow.light_color, GLOW_COLOR):
			failures.append("%s should be amber #f5a53c" % path)
		elif glow.omni_range < MIN_GLOW_RANGE or glow.light_energy <= 0.0:
			failures.append("%s should be lit with a range of at least 4.0" % path)
	var player := floor_scene.get_node_or_null("Flicker") as AnimationPlayer
	if player == null:
		failures.append("the Flicker AnimationPlayer is missing")
		return
	var animation := player.get_animation(&"flicker")
	for track in animation.get_track_count():
		var target := str(animation.track_get_path(track))
		if target.begins_with("Props"):
			failures.append("Flicker should not animate %s" % target)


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
		if _xz_rect(box).intersects(DIRECT_ROUTE):
			failures.append("%s blocks the direct lift-to-desk route" % label)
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
		print("Floor 6 props test: PASS")
		quit(0)
		return
	for failure in failures:
		push_error("Floor 6 props test: " + failure)
	print("Floor 6 props test: FAIL (%d issue(s))" % failures.size())
	quit(1)
