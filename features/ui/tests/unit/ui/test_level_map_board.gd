extends GutTest

## The floor directory board (docs/ux/level_map.md): 30 floors on a bottom-to-top tree with 7
## chapters, four C1-C4 leaves per floor, chapter ends, each floor's state word and glyph, the
## START note and first focus, and reduce_motion.

const PYTHON := PlayerProfile.Language.PYTHON
const LevelMapScript := preload("res://features/ui/scripts/ui/level_map.gd")

var _profile: PlayerProfile
var _map: OfficeFloorMap


func before_each() -> void:
	_profile = PlayerProfile.create("T01", PYTHON, 0)
	_map = OfficeFloorMap.new()
	_map.size = Vector2(820.0, 584.0)
	add_child_autofree(_map)


func _approve_through(last: int) -> void:
	for floor_number: int in range(1, last + 1):
		LevelProgress.mark_approved(_profile, floor_number)


func test_board_has_30_floors_on_7_branches_with_4_requests_each() -> void:
	assert_eq(_map.layout_counts(), Vector3i(30, 120, 7))
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		assert_not_null(_map.floor_node(floor_number), "floor %d" % floor_number)
		for index: int in range(1, OfficeMapLayout.REQUEST_COUNT + 1):
			var request := _map.request_node(floor_number, index)
			assert_not_null(request, "floor %d C%d" % [floor_number, index])
			assert_eq(request.floor_number, floor_number)
			assert_eq(request.request_index, index)
	assert_not_null(_map.control_for(OfficeMapLayout.START))


func test_trunk_climbs_from_start_and_branches_end_in_tips() -> void:
	assert_eq(OfficeMapLayout.TRUNK, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 14, 18, 25, 26, 28, 29, 30])
	var last_y := INF
	for floor_number: int in OfficeMapLayout.TRUNK:
		if floor_number == 0:
			continue
		var y := OfficeMapLayout.floor_position(floor_number).y
		assert_lt(y, last_y, "Floor %d sits above the trunk floor before it" % floor_number)
		last_y = y
	for tip: int in [13, 17, 24, 27]:
		assert_true(OfficeMapLayout.is_branch_tip(tip), "%d ends its branch" % tip)
	assert_false(OfficeMapLayout.is_branch_tip(30), "30 is the trunk's top, not a branch tip")


func test_chapter_ends_are_the_spec_floors() -> void:
	var ends: Array[int] = []
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		if OfficeMapLayout.is_chapter_end(floor_number):
			ends.append(floor_number)
	assert_eq(ends, [8, 13, 17, 24, 25, 27, 30])
	assert_eq(OfficeMapLayout.chapter_end_line(13), "End of Chapter 2")
	assert_true(_map.floor_node(13).chapter_end)
	assert_false(_map.floor_node(12).chapter_end)
	assert_gt(_map.floor_node(13).diameter(), _map.floor_node(12).diameter())


func test_new_profile_states() -> void:
	assert_eq(LevelMapScript.floor_state(_profile, 1), OfficeFloorTile.Progress.NEXT_UP)
	assert_eq(LevelMapScript.floor_state(_profile, 2), OfficeFloorTile.Progress.LOCKED)
	assert_eq(LevelMapScript.floor_state(_profile, 25), OfficeFloorTile.Progress.LOCKED)


func test_floors_unlock_one_after_another() -> void:
	_approve_through(3)
	assert_eq(LevelMapScript.floor_state(_profile, 1), OfficeFloorTile.Progress.APPROVED)
	assert_eq(LevelMapScript.floor_state(_profile, 3), OfficeFloorTile.Progress.APPROVED)
	assert_eq(LevelMapScript.floor_state(_profile, 4), OfficeFloorTile.Progress.NEXT_UP)
	assert_eq(LevelMapScript.floor_state(_profile, 5), OfficeFloorTile.Progress.LOCKED)


func test_floors_26_to_30_are_not_ready_whatever_the_progress() -> void:
	for floor_number: int in range(26, 31):
		assert_eq(
			LevelMapScript.floor_state(_profile, floor_number), OfficeFloorTile.Progress.NOT_READY
		)
	_approve_through(25)
	for floor_number: int in range(26, 31):
		assert_eq(
			LevelMapScript.floor_state(_profile, floor_number), OfficeFloorTile.Progress.NOT_READY
		)


func test_no_next_up_once_every_playable_floor_is_approved() -> void:
	_approve_through(25)
	assert_eq(LevelProgress.next_floor(_profile), 0)
	for floor_number: int in range(1, 26):
		assert_eq(
			LevelMapScript.floor_state(_profile, floor_number), OfficeFloorTile.Progress.APPROVED
		)
	# Floors 26-30 are NOT READY, so this is not "every floor approved".
	assert_eq(
		LevelMapScript.hub_note(_profile), "Floors 1-25 approved. The rest are not ready yet."
	)
	assert_eq(LevelMapScript.first_focus_floor(_profile, 0), 0, "0 means START")
	assert_eq(LevelMapScript.first_focus_floor(_profile, 25), 0)


func test_start_note_names_the_next_floor() -> void:
	assert_eq(LevelMapScript.hub_note(_profile), "Your next floor is Floor 1.")
	assert_eq(LevelMapScript.hub_note(null), LevelMapScript.NOBODY_TEXT)


func test_first_focus_follows_the_spec_rule() -> void:
	assert_eq(LevelMapScript.first_focus_floor(_profile, 27), 1, "never a not-ready floor")
	_approve_through(3)
	assert_eq(LevelMapScript.first_focus_floor(_profile, 3), 4, "just approved: next floor")
	assert_eq(LevelMapScript.first_focus_floor(_profile, 9), 4, "never a locked floor")
	assert_eq(LevelMapScript.first_focus_floor(_profile, 4), 4, "left unapproved: that floor")
	assert_eq(LevelMapScript.first_focus_floor(_profile, 0), 4)


func test_each_state_has_its_own_word_and_glyph() -> void:
	var words := {}
	var glyphs := {}
	for state: Progress in OfficeFloorTile.Progress.values():
		words[OfficeFloorTile.tag_word(state)] = true
		glyphs[OfficeFloorTile.glyph_for(state)] = true
	assert_eq(
		words.size(), OfficeFloorTile.Progress.size(), "every state reads differently in words"
	)
	assert_eq(glyphs.size(), OfficeFloorTile.Progress.size(), "every state has its own glyph")
	# A non-breaking space keeps the two-word tags on one line.
	assert_eq(OfficeFloorTile.tag_word(OfficeFloorTile.Progress.NOT_READY), "NOT\u00a0READY")
	assert_eq(OfficeFloorTile.tag_word(OfficeFloorTile.Progress.NEXT_UP), "NEXT\u00a0UP")
	assert_eq(
		OfficeFloorTile.glyph_for(OfficeFloorTile.Progress.NOT_READY), OfficeIcons.OUT_OF_ORDER
	)


func test_refusals_show_the_matching_line() -> void:
	assert_eq(LevelMapScript.refusal_text(ERR_UNAVAILABLE, 26, 25), LevelMapScript.NOT_READY_TEXT)
	assert_eq(
		LevelMapScript.refusal_text(ERR_UNAUTHORIZED, 4, 3), "Locked until Floor 3 is approved."
	)
	assert_eq(LevelMapScript.refusal_text(ERR_FILE_NOT_FOUND, 4, 3), LevelMapScript.LOAD_ERROR_TEXT)
	assert_eq(LevelProgress.check_entry(_profile, 26), ERR_UNAVAILABLE)


func test_accessible_names_carry_the_state_word() -> void:
	assert_eq(
		OfficeFloorNode.floor_accessible_name(4, OfficeFloorTile.Progress.NEXT_UP),
		"Floor 4, Supply Counter. Next up."
	)
	assert_string_contains(
		LevelMapScript.floor_description(26, OfficeFloorTile.Progress.NOT_READY, 0),
		LevelMapScript.NOT_READY_TEXT
	)
	assert_string_contains(
		LevelMapScript.floor_description(4, OfficeFloorTile.Progress.LOCKED, 3),
		"Locked until Floor 3"
	)


func test_chapter_end_description_and_trunk_return() -> void:
	var approved := OfficeFloorTile.Progress.APPROVED
	var text := LevelMapScript.floor_description(13, approved, 0)
	assert_string_contains(text, "Last floor of Chapter 2.")
	assert_string_contains(
		text, "Next up: Floor 14, back on the trunk. PG DN or CH \u2192 goes there."
	)
	assert_string_contains(
		LevelMapScript.floor_description(13, approved, 0, true), "RB goes there."
	)
	var open_tip := LevelMapScript.floor_description(13, OfficeFloorTile.Progress.OPEN, 0)
	assert_string_contains(open_tip, "Last floor of Chapter 2.")
	assert_false(open_tip.contains("Next up"), "only an approved tip points back")
	assert_false(LevelMapScript.floor_description(8, approved, 0).contains("Next up"))


func test_request_line_breaks_only_after_the_separators() -> void:
	var card := OfficeFloorCard.new()
	add_child_autofree(card)
	card.show_floor(25, OfficeFloorTile.Progress.OPEN, 0)
	var line := card.request_text()
	var segments := line.split("\u00a0\u00b7 ")
	assert_eq(segments.size(), OfficeMapLayout.REQUEST_COUNT, line)
	for segment: String in segments:
		assert_false(segment.contains(" "), "segment kept whole: %s" % segment)


func test_card_note_adds_the_chapter_end_lines() -> void:
	var card := OfficeFloorCard.new()
	add_child_autofree(card)
	var extra := "End of Chapter 2\nNext up: Floor 14, back on the trunk. RB goes there."
	card.show_floor(13, OfficeFloorTile.Progress.APPROVED, 0, "", 0, extra)
	assert_string_ends_with(card.note_text(), extra)
	var height := card.custom_minimum_size.y
	card.show_floor(4, OfficeFloorTile.Progress.OPEN, 0)
	assert_eq(card.custom_minimum_size.y, height, "the card keeps its height")


func test_count_line() -> void:
	assert_eq(LevelMapScript.count_text(_profile), "0 of 30 approved")
	_approve_through(3)
	assert_eq(LevelMapScript.count_text(_profile), "3 of 30 approved")
	assert_eq(LevelMapScript.count_text(null), "")


func test_reduce_motion_moves_the_camera_without_a_tween() -> void:
	_map.reduce_motion = true
	_map.centre_on(Vector2i(1, 0))
	await wait_process_frames(2)
	var before := _map.camera()
	_map.focus_target(Vector2i(14, 0))
	assert_ne(_map.camera(), before, "the camera moved at once, in the same frame")
	_map.set_overview(true)
	assert_true(_map.is_overview())
	assert_almost_eq(_map.view_scale(), OfficeMapLayout.OVERVIEW_SCALE, 0.001)
	_map.set_large_text(true)
	assert_almost_eq(_map.view_scale(), OfficeMapLayout.LARGE_TEXT_OVERVIEW_SCALE, 0.001)


func test_overview_pans_vertically_only() -> void:
	_map.reduce_motion = true
	_map.set_overview(true)
	var x := _map.camera().x
	_map._pan_by(Vector2(300.0, 200.0))
	assert_eq(_map.camera().x, x, "no sideways pan in overview")


func test_overview_hides_request_stops() -> void:
	_map.reduce_motion = true
	_map.set_overview(true)
	assert_false(_map.request_node(4, 1).visible)
	_map.set_overview(false)
	assert_true(_map.request_node(4, 1).visible)
