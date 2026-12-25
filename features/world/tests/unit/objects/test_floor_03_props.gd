extends SceneTree

## Headless test for floor 3's props (docs/design/rooms/floor_03_visitor_log_nook.md, revision 3).
## Checks:
##   1. exactly two numeric counters, LIVE and COPY, at their spots, both starting at "0"
##   2. exactly three blank sign-in cards, face up, each resting on the SignInTable model,
##      centred over its top, and no tokens or trays in the room
##   3. one desk, clerk chair, spill, wet-floor sign, sign-in table and side table at their spots
##   4. the required sets: two filing cabinets, two floor lamps, two rugs, four visitor chairs,
##      two planters, each at its spot, and no extra copies
##   5. every straight line from the lift landing to the LIVE counter's front crosses the
##      spill's or the wet-floor sign's collision
##   6. the sign-in chairs stand 0.45 m or more behind the sign-in table
##   7. the five chairs carry the floor's cream seat override
##   8. every collision box stays inside the usable area, overlaps no other box
##      (except the wet-floor sign standing in the spill), and keeps the lift landing clear
##   9. the floor lists exactly its five puzzle props as interactive objects
##
## Usage:
##   godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_03_props.gd

const FLOOR_PATH := "res://features/gameplay/scenes/levels/floor_03_visitor_log_nook.tscn"
const OBJECTS_DIR := "res://features/world/scenes/objects/"
const TOLERANCE := 0.01
const OVERLAP_TOLERANCE := 0.001

const USABLE_MIN := Vector2(-6.6, -5.0)
const USABLE_MAX := Vector2(6.6, 4.45)
const LIFT_LANDING_MIN := Vector2(-6.6, 0.1)
const LIFT_LANDING_MAX := Vector2(-5.45, 1.7)
## The LIVE counter's front, where a player stands to read it: x -1.0 to -0.2 at z -0.25.
const LIVE_FRONT_FROM := Vector2(-1.0, -0.25)
const LIVE_FRONT_TO := Vector2(-0.2, -0.25)
## Sample points per axis on the landing and on the LIVE front for the blocked-line check.
const LINE_SAMPLES := 9
const CHAIR_LEG_ROOM := 0.45

const COUNTERS := {
	"Props/LogDesk/LiveCounter": {"position": Vector3(-0.6, 1.323, -0.875), "caption": "LIVE"},
	"Props/LogDesk/IntakeCounter": {"position": Vector3(0.6, 1.323, -0.875), "caption": "COPY"},
}
const CAPTION_LOCAL := Vector3(0, 0.40, -0.02)
const SIGN_IN_TABLE := "Props/SignIn/SignInTable"
const SIGN_IN_CARDS := ["SignInCard1", "SignInCard2", "SignInCard3"]
const SIGN_IN_CHAIRS := ["Props/SignIn/ChairLeft", "Props/SignIn/ChairRight"]
const FORBIDDEN_SCENES := [
	"guest_token.tscn",
	"badge_token.tscn",
	"visitor_token.tscn",
	"number_token.tscn",
	"paper_tray.tscn",
]
## Each scene listed here must appear exactly as often as it has entries, at these spots.
const PLACED_SETS := {
	"office_desk.tscn": {"Props/LogDesk/Desk": Vector3(0, 0, -1.25)},
	"office_chair.tscn": {"Props/LogDesk/ClerkChair": Vector3(0, 0, -2.45)},
	"floor_spill.tscn": {"Props/Spill/FloorSpill": Vector3(-1.75, 0.007, -0.4)},
	"wet_floor_sign.tscn": {"Props/Spill/WetFloorSign": Vector3(-1.75, 0, 0.2)},
	"low_table.tscn": {SIGN_IN_TABLE: Vector3(-4.5, 0, -1.25)},
	"side_table.tscn": {"Props/Waiting/SideTable": Vector3(5.6, 0, 2.4)},
	"filing_cabinet.tscn":
	{
		"Props/Records/CabinetLeft": Vector3(4.51, 0, -4.55),
		"Props/Records/CabinetRight": Vector3(5.29, 0, -4.55),
	},
	"floor_lamp.tscn":
	{
		"Props/SignIn/FloorLamp": Vector3(-5.85, 0, -2.75),
		"Props/Waiting/FloorLamp": Vector3(5.6, 0, 0.75),
	},
	"floor_planter.tscn":
	{
		"Props/Planters/CornerBushLeft": Vector3(-6.2, 0, -4.55),
		"Props/Planters/CornerFrontLeft": Vector3(-6.2, 0, 3.85),
	},
	"rug.tscn":
	{
		"Props/SignIn/Rug": Vector3(-4.5, 0, -1.775),
		"Props/Waiting/Rug": Vector3(5.6, 0, 2.4),
	},
	"visitor_chair.tscn":
	{
		"Props/SignIn/ChairLeft": Vector3(-4.95, 0, -2.45),
		"Props/SignIn/ChairRight": Vector3(-4.05, 0, -2.45),
		"Props/Waiting/ChairBack": Vector3(5.6, 0, 1.65),
		"Props/Waiting/ChairFront": Vector3(5.6, 0, 3.15),
	},
}
const INTERACTIVE_OBJECTS: Array[String] = [
	"Props/LogDesk/LiveCounter",
	"Props/LogDesk/IntakeCounter",
	"Props/SignIn/SignInCard1",
	"Props/SignIn/SignInCard2",
	"Props/SignIn/SignInCard3",
]
const CREAM_SEATS := {
	"Props/LogDesk/ClerkChair/Model/office_chair_base/office_chair_seat": 2,
	"Props/SignIn/ChairLeft/Model/visitor_chair_body": 3,
	"Props/SignIn/ChairRight/Model/visitor_chair_body": 3,
	"Props/Waiting/ChairBack/Model/visitor_chair_body": 3,
	"Props/Waiting/ChairFront/Model/visitor_chair_body": 3,
}
const CREAM_LINEN := Color("#e6dbc0")
const COLOR_TOLERANCE := 0.002
## The wet-floor sign stands in the spill's front edge, so their boxes meet on purpose.
const ALLOWED_OVERLAPS := [["Spill/FloorSpill/Body/Collision", "Spill/WetFloorSign/Body/Collision"]]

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
	root.add_child(floor_scene)
	var props := floor_scene.get_node_or_null("Props") as Node3D
	if props == null:
		failures.append("floor has no Props node")
	else:
		_check_counters(floor_scene, props, failures)
		_check_cards(floor_scene, props, failures)
		_check_placed_sets(floor_scene, props, failures)
		_check_spill_blocks_direct_lines(floor_scene, failures)
		_check_chair_leg_room(floor_scene, failures)
		_check_cream_seats(floor_scene, failures)
		_check_collisions(props, failures)
		_check_interactive_objects(floor_scene, failures)
	floor_scene.queue_free()
	_finish(failures)


## Kept separate so a mutation check can remove pieces in memory before the checks run.
func _load_floor() -> Node3D:
	var packed := load(FLOOR_PATH) as PackedScene
	return packed.instantiate() as Node3D if packed != null else null


func _check_counters(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	var count := _scenes_named(props, "numeric_counter.tscn").size()
	if count != 2:
		failures.append("expected 2 numeric counters, found %d" % count)
	for path: String in COUNTERS:
		var counter := floor_scene.get_node_or_null(path) as Node3D
		if counter == null:
			failures.append("missing " + path)
			continue
		var spec: Dictionary = COUNTERS[path]
		_expect_position(counter, spec["position"], path, failures)
		var text := counter.get_node_or_null("Text") as Label3D
		if text == null or text.text != "0":
			failures.append('%s does not start at "0"' % path)
		var caption := counter.get_node_or_null("Caption") as Label3D
		if caption == null or caption.text != spec["caption"]:
			failures.append("%s caption is not %s" % [path, spec["caption"]])
		elif caption.position.distance_to(CAPTION_LOCAL) > TOLERANCE:
			failures.append(
				"%s caption is at %s, expected %s" % [path, caption.position, CAPTION_LOCAL]
			)


func _check_cards(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	var cards := _scenes_named(props, "record_card.tscn")
	if cards.size() != 3:
		failures.append("expected 3 record cards, found %d" % cards.size())
	for scene_name: String in FORBIDDEN_SCENES:
		var found := _scenes_named(props, scene_name).size()
		if found > 0:
			failures.append("floor 3 must have no %s, found %d" % [scene_name, found])
	var table := floor_scene.get_node_or_null(SIGN_IN_TABLE) as Node3D
	if table == null:
		failures.append("the sign-in cards have no table: %s is missing" % SIGN_IN_TABLE)
		return
	## The cards must lie over the table model and on its top surface (the model's top
	## anchor, y 0.45); the mesh's rim and the rounded collision box stand a little higher.
	var table_top := _xz_rect(_mesh_box(table))
	var top_anchor := table.get_node_or_null("Model/low_table_top_anchor") as Node3D
	if top_anchor == null:
		failures.append("%s has no top anchor" % SIGN_IN_TABLE)
		return
	var top_y := top_anchor.global_position.y
	for card_name: String in SIGN_IN_CARDS:
		var card := floor_scene.get_node_or_null("Props/SignIn/" + card_name) as Node3D
		if card == null:
			failures.append("missing sign-in card " + card_name)
			continue
		var card_box := _mesh_box(card)
		var centre := card_box.get_center()
		if not table_top.has_point(Vector2(centre.x, centre.z)):
			failures.append("%s (centre %s) is not over the sign-in table" % [card_name, centre])
		if absf(card_box.position.y - top_y) > TOLERANCE:
			failures.append(
				(
					"%s bottom y %.3f does not rest on the table top y %.3f"
					% [card_name, card_box.position.y, top_y]
				)
			)
		if card.global_basis.z.normalized().dot(Vector3.UP) < 0.99:
			failures.append("%s is not face up" % card_name)
		var text := card.get_node_or_null("Text") as Label3D
		if text != null and not text.text.is_empty():
			failures.append("%s is not blank" % card_name)


func _check_placed_sets(floor_scene: Node, props: Node, failures: Array[String]) -> void:
	for scene_name: String in PLACED_SETS:
		var spots: Dictionary = PLACED_SETS[scene_name]
		var count := _scenes_named(props, scene_name).size()
		if count != spots.size():
			failures.append("expected %d %s, found %d" % [spots.size(), scene_name, count])
		for path: String in spots:
			var piece := floor_scene.get_node_or_null(path) as Node3D
			if piece == null or piece.scene_file_path != OBJECTS_DIR + scene_name:
				failures.append("missing %s (%s)" % [path, scene_name])
				continue
			_expect_position(piece, spots[path], path, failures)


func _check_spill_blocks_direct_lines(floor_scene: Node, failures: Array[String]) -> void:
	var rects: Array[Rect2] = []
	for path in [
		"Props/Spill/FloorSpill/Body/Collision", "Props/Spill/WetFloorSign/Body/Collision"
	]:
		var collision := floor_scene.get_node_or_null(path) as CollisionShape3D
		if collision == null:
			failures.append("missing obstacle collision " + path)
			return
		rects.append(_xz_rect(_world_box(collision)))
	var steps := LINE_SAMPLES - 1
	for ix in LINE_SAMPLES:
		for iz in LINE_SAMPLES:
			var from := Vector2(
				lerpf(LIFT_LANDING_MIN.x, LIFT_LANDING_MAX.x, float(ix) / steps),
				lerpf(LIFT_LANDING_MIN.y, LIFT_LANDING_MAX.y, float(iz) / steps)
			)
			for it in LINE_SAMPLES:
				var to := LIVE_FRONT_FROM.lerp(LIVE_FRONT_TO, float(it) / steps)
				if not (
					_segment_hits_rect(from, to, rects[0]) or _segment_hits_rect(from, to, rects[1])
				):
					failures.append(
						"the line %s -> %s from the lift to LIVE misses the spill" % [from, to]
					)
					return


func _check_chair_leg_room(floor_scene: Node, failures: Array[String]) -> void:
	var table := floor_scene.get_node_or_null(SIGN_IN_TABLE + "/Body/Collision") as CollisionShape3D
	if table == null:
		return
	var table_back := _world_box(table).position.z
	for path: String in SIGN_IN_CHAIRS:
		var chair := floor_scene.get_node_or_null(path + "/Body/Collision") as CollisionShape3D
		if chair == null:
			failures.append("missing collision on " + path)
			continue
		var gap := table_back - _world_box(chair).end.z
		if gap < CHAIR_LEG_ROOM - TOLERANCE:
			failures.append(
				"%s is %.2f m behind the table, needs %.2f" % [path, gap, CHAIR_LEG_ROOM]
			)


func _check_cream_seats(floor_scene: Node, failures: Array[String]) -> void:
	for path: String in CREAM_SEATS:
		var mesh := floor_scene.get_node_or_null(path) as MeshInstance3D
		if mesh == null:
			failures.append("missing seat mesh " + path)
			continue
		var material := mesh.get_surface_override_material(CREAM_SEATS[path]) as StandardMaterial3D
		if material == null or not _same_color(material.albedo_color, CREAM_LINEN):
			failures.append("%s has no cream linen seat override" % path)


func _check_collisions(props: Node, failures: Array[String]) -> void:
	var boxes: Array[AABB] = []
	var names: Array[String] = []
	var landing := Rect2(LIFT_LANDING_MIN, LIFT_LANDING_MAX - LIFT_LANDING_MIN)
	for node in _descendants(props):
		var collision := node as CollisionShape3D
		if collision == null or not collision.shape is BoxShape3D:
			continue
		var box := _world_box(collision)
		var label := str(props.get_path_to(collision))
		var inside := (
			box.position.x >= USABLE_MIN.x - OVERLAP_TOLERANCE
			and box.end.x <= USABLE_MAX.x + OVERLAP_TOLERANCE
			and box.position.z >= USABLE_MIN.y - OVERLAP_TOLERANCE
			and box.end.z <= USABLE_MAX.y + OVERLAP_TOLERANCE
		)
		if not inside:
			failures.append("%s leaves the usable area (%s)" % [label, box])
		if _xz_rect(box).intersects(landing):
			failures.append("%s blocks the lift landing" % label)
		for i in boxes.size():
			if _overlaps(boxes[i], box) and not _overlap_allowed(names[i], label):
				failures.append("%s overlaps %s" % [label, names[i]])
		boxes.append(box)
		names.append(label)
	if boxes.is_empty():
		failures.append("no collision boxes found under Props")


func _check_interactive_objects(floor_scene: Node, failures: Array[String]) -> void:
	var paths: Array = floor_scene.get("interactive_objects")
	var actual: Array[String] = []
	for path: NodePath in paths:
		actual.append(str(path))
		if floor_scene.get_node_or_null(path) == null:
			failures.append("interactive object %s does not exist" % path)
	if actual != INTERACTIVE_OBJECTS:
		failures.append(
			"interactive_objects should be %s, found %s" % [INTERACTIVE_OBJECTS, actual]
		)


func _expect_position(node: Node3D, expected: Vector3, label: String, failures: Array) -> void:
	if node.global_position.distance_to(expected) > TOLERANCE:
		failures.append("%s is at %s, expected %s" % [label, node.global_position, expected])


func _scenes_named(parent: Node, scene_name: String) -> Array[Node]:
	var found: Array[Node] = []
	for node in _descendants(parent):
		if node.scene_file_path == OBJECTS_DIR + scene_name:
			found.append(node)
	return found


func _descendants(parent: Node) -> Array[Node]:
	var nodes: Array[Node] = []
	for child in parent.get_children():
		nodes.append(child)
		nodes.append_array(_descendants(child))
	return nodes


func _world_box(collision: CollisionShape3D) -> AABB:
	var size := (collision.shape as BoxShape3D).size
	return collision.global_transform * AABB(-size * 0.5, size)


## World bounds of every mesh under a piece, so a check uses the model, not its origin.
func _mesh_box(piece: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for node in _descendants(piece):
		var mesh := node as MeshInstance3D
		if mesh == null or mesh.mesh == null:
			continue
		var part := mesh.global_transform * mesh.mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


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


func _overlap_allowed(a: String, b: String) -> bool:
	for pair: Array in ALLOWED_OVERLAPS:
		if (pair[0] == a and pair[1] == b) or (pair[0] == b and pair[1] == a):
			return true
	return false


func _same_color(a: Color, b: Color) -> bool:
	return (
		absf(a.r - b.r) <= COLOR_TOLERANCE
		and absf(a.g - b.g) <= COLOR_TOLERANCE
		and absf(a.b - b.b) <= COLOR_TOLERANCE
	)


## True when the segment from -> to touches the rectangle (Liang-Barsky clipping).
func _segment_hits_rect(from: Vector2, to: Vector2, rect: Rect2) -> bool:
	var delta := to - from
	var t_min := 0.0
	var t_max := 1.0
	var checks := [
		[-delta.x, from.x - rect.position.x],
		[delta.x, rect.end.x - from.x],
		[-delta.y, from.y - rect.position.y],
		[delta.y, rect.end.y - from.y],
	]
	for check: Array in checks:
		var p: float = check[0]
		var q: float = check[1]
		if is_zero_approx(p):
			if q < 0.0:
				return false
			continue
		var t := q / p
		if p < 0.0:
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
