extends GutTest

## Check 3c (docs/ux/level_map.md): focus every floor at 100% at both text sizes; its focus tag
## and every visible NEXT UP flag cover no floor disc, leaf, chapter tag or the START plate, the
## tag stays inside the camera safe area, and a tag far from its node gets a leader.

const LevelMapScript := preload("res://features/ui/scripts/ui/level_map.gd")

var _map: OfficeFloorMap


func before_each() -> void:
	_map = OfficeFloorMap.new()
	_map.size = Vector2(820.0, 584.0)
	_map.reduce_motion = true
	add_child_autofree(_map)


func _set_progress(approved: int, large: bool) -> void:
	var profile := PlayerProfile.create("T01", PlayerProfile.Language.PYTHON, 0)
	for floor_number: int in range(1, approved + 1):
		LevelProgress.mark_approved(profile, floor_number)
	var states: Dictionary[int, OfficeFloorTile.Progress] = {}
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		states[floor_number] = LevelMapScript.floor_state(profile, floor_number)
	_map.set_large_text(large)
	_map.set_states(states, approved)


func _focus_every_floor(approved: int, large: bool) -> void:
	_set_progress(approved, large)
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		_map.centre_on(Vector2i(floor_number, 0))
		await wait_process_frames(2)
		var overlaps := _map.label_overlaps()
		var label := "floor %d, large text %s" % [floor_number, large]
		assert_true(overlaps["tag_visible"], label + ": focus tag shows")
		assert_eq(overlaps["tag"], 0, label + ": focus tag overlaps")
		# Every NEXT UP flag shown (all but the focused floor's, whose tag replaces it).
		assert_eq(overlaps["flag"], 0, label + ": a NEXT UP flag overlaps")
		assert_false(overlaps["tag_outside_safe"], label + ": focus tag outside the safe area")


func test_no_overlap_at_standard_size() -> void:
	await _focus_every_floor(13, false)


func test_no_overlap_with_large_text() -> void:
	await _focus_every_floor(13, true)


func test_leader_only_when_the_tag_sits_far_from_the_rim() -> void:
	var centre := Vector2(100.0, 100.0)
	var near := Rect2(Vector2(156.0, 90.0), Vector2(120.0, 30.0))
	assert_eq(
		OfficeMapPlacement.leader(centre, 37.0, 44.0, near, 16.0).size(), 0, "19 px: no leader"
	)
	var far := Rect2(Vector2(170.0, 90.0), Vector2(120.0, 30.0))
	var points := OfficeMapPlacement.leader(centre, 37.0, 44.0, far, 16.0)
	assert_eq(points.size(), 2, "33 px: leader")
	assert_almost_eq(points[0].distance_to(centre), 44.0, 0.01, "starts at the focus ring")
	assert_eq(points[1], Vector2(170.0, 100.0), "ends on the tag's nearest point")


func test_map_draws_a_leader_whenever_a_tag_sits_far_out() -> void:
	_set_progress(13, true)
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		_map.centre_on(Vector2i(floor_number, 0))
		await wait_process_frames(2)
		var node := _map.floor_node(floor_number)
		var result := _map.label_overlaps()
		var tag_rect: Rect2 = result["tag_rect"]
		var rim := node.disc_reach()
		var centre := node.get_rect().get_center()
		var gap := centre.clamp(tag_rect.position, tag_rect.end).distance_to(centre) - rim
		var leader: PackedVector2Array = result["leader"]
		assert_eq(leader.size() == 2, gap > OfficeFloorMap.LEADER_REACH, "floor %d" % floor_number)


func test_a_leader_never_crosses_a_twig_or_connector() -> void:
	var obstacles := OfficeMapObstacles.new()
	obstacles.lines.append(PackedVector2Array([Vector2(0.0, -50.0), Vector2(0.0, 50.0)]))
	var crossing := PackedVector2Array([Vector2(-20.0, 0.0), Vector2(20.0, 0.0)])
	assert_true(obstacles.blocks(crossing, null), "crosses the line")
	var clear := PackedVector2Array([Vector2(10.0, 0.0), Vector2(40.0, 0.0)])
	assert_false(obstacles.blocks(clear, null), "beside the line")


func test_pointer_pan_stays_in_the_canvas_after_focusing_an_edge_tip() -> void:
	_set_progress(24, false)
	_map.centre_on(Vector2i(30, 0))
	await wait_process_frames(2)
	_map._pan_by(Vector2(0.0, -4000.0))
	var half := _map.size * 0.5
	assert_true(
		_map.camera().y - half.y >= OfficeFloorMap.PAN_BOUNDS.position.y - 0.5,
		"drag and wheel clamp to the canvas"
	)
