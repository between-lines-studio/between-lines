extends GutTest

## Floor access rules. AC: an unlocked floor can be entered, a locked floor is refused in
## logic, and approving a floor opens the next one. Reading progress never creates records.

const PYTHON := PlayerProfile.Language.PYTHON

var _profile: PlayerProfile


func before_each() -> void:
	_profile = PlayerProfile.create("T01", PYTHON, 0)


func test_new_profile_has_only_floor_one_open() -> void:
	assert_true(LevelProgress.is_unlocked(_profile, 1))
	for floor_number: int in range(2, FloorDirectory.count() + 1):
		assert_false(LevelProgress.is_unlocked(_profile, floor_number), str(floor_number))
	assert_eq(LevelProgress.next_floor(_profile), 1)
	assert_eq(LevelProgress.approved_count(_profile), 0)


func test_unlocked_floor_passes_the_entry_check_with_its_scene() -> void:
	assert_eq(LevelProgress.check_entry(_profile, 1), OK)
	assert_eq(LevelProgress.check_entry(null, 1), OK)
	assert_eq(
		FloorDirectory.scene_for(1),
		"res://features/gameplay/scenes/levels/floor_01_guest_area.tscn"
	)


func test_locked_floor_is_refused_without_changing_scene_or_records() -> void:
	var scene_before := get_tree().current_scene
	assert_eq(LevelProgress.check_entry(_profile, 4), ERR_UNAUTHORIZED)
	assert_eq(LevelProgress.try_enter(get_tree(), _profile, 4), ERR_UNAUTHORIZED)
	assert_eq(get_tree().current_scene, scene_before)
	assert_true(_profile.floor_records.is_empty(), "reading progress created records")


func test_reading_progress_creates_no_records() -> void:
	for floor_number: int in range(0, FloorDirectory.count() + 2):
		LevelProgress.is_unlocked(_profile, floor_number)
		LevelProgress.is_approved(_profile, floor_number)
		LevelProgress.blocking_floor(_profile, floor_number)
		LevelProgress.check_entry(_profile, floor_number)
	LevelProgress.next_floor(_profile)
	LevelProgress.approved_count(_profile)
	assert_true(_profile.floor_records.is_empty())


func test_approving_floor_n_opens_n_plus_one_only() -> void:
	assert_true(LevelProgress.mark_approved(_profile, 3))
	assert_true(LevelProgress.mark_approved(_profile, 1))
	assert_true(LevelProgress.mark_approved(_profile, 2))
	assert_true(LevelProgress.is_approved(_profile, 2))
	assert_true(LevelProgress.is_unlocked(_profile, 3))
	assert_true(LevelProgress.is_unlocked(_profile, 4))
	assert_false(LevelProgress.is_unlocked(_profile, 5))
	assert_eq(LevelProgress.check_entry(_profile, 4), OK)
	assert_eq(LevelProgress.check_entry(_profile, 5), ERR_UNAUTHORIZED)
	assert_eq(LevelProgress.next_floor(_profile), 4)
	assert_eq(LevelProgress.approved_count(_profile), 3)


func test_completing_floor_one_opens_floor_two_but_not_three() -> void:
	LevelProgress.mark_approved(_profile, 1)
	assert_true(LevelProgress.is_unlocked(_profile, 2))
	assert_false(LevelProgress.is_unlocked(_profile, 3))
	assert_eq(LevelProgress.next_floor(_profile), 2)


func test_approval_record_uses_directory_id_and_title() -> void:
	LevelProgress.mark_approved(_profile, 3)
	var record: ProfileFloorRecord = _profile.floor_records[&"floor_03_visitor_log_nook"]
	assert_true(record.approved)
	assert_eq(record.title, "Visitor Log Nook")


func test_unapproved_record_does_not_open_the_next_floor() -> void:
	_profile.record_for(FloorDirectory.id_for(1)).attempts = 2
	assert_false(LevelProgress.is_approved(_profile, 1))
	assert_false(LevelProgress.is_unlocked(_profile, 2))
	assert_eq(LevelProgress.next_floor(_profile), 1)


func test_out_of_order_save_gives_next_up_as_lowest_open_floor() -> void:
	LevelProgress.mark_approved(_profile, 3)
	assert_true(LevelProgress.is_unlocked(_profile, 4))
	assert_false(LevelProgress.is_unlocked(_profile, 3))
	assert_eq(LevelProgress.next_floor(_profile), 1)


func test_blocking_floor_names_the_previous_floor_when_locked() -> void:
	assert_eq(LevelProgress.blocking_floor(_profile, 1), 0)
	assert_eq(LevelProgress.blocking_floor(_profile, 4), 3)
	LevelProgress.mark_approved(_profile, 3)
	assert_eq(LevelProgress.blocking_floor(_profile, 4), 0)
	assert_eq(LevelProgress.blocking_floor(_profile, 0), 0)
	assert_eq(LevelProgress.blocking_floor(_profile, 31), 0)


func test_all_approved_has_no_next_floor() -> void:
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		LevelProgress.mark_approved(_profile, floor_number)
	assert_eq(LevelProgress.next_floor(_profile), 0)
	assert_eq(LevelProgress.approved_count(_profile), FloorDirectory.count())


func test_null_profile_opens_only_floor_one() -> void:
	assert_true(LevelProgress.is_unlocked(null, 1))
	assert_false(LevelProgress.is_unlocked(null, 2))
	assert_false(LevelProgress.is_approved(null, 1))
	assert_eq(LevelProgress.next_floor(null), 1)
	assert_eq(LevelProgress.blocking_floor(null, 2), 1)
	assert_eq(LevelProgress.approved_count(null), 0)
	assert_eq(LevelProgress.try_enter(get_tree(), null, 2), ERR_UNAUTHORIZED)
	assert_false(LevelProgress.mark_approved(null, 1))


func test_invalid_floor_numbers_are_refused() -> void:
	for floor_number: int in [-1, 0, 31]:
		assert_false(LevelProgress.is_unlocked(_profile, floor_number))
		assert_false(LevelProgress.is_approved(_profile, floor_number))
		assert_eq(LevelProgress.check_entry(_profile, floor_number), ERR_INVALID_PARAMETER)
		assert_eq(
			LevelProgress.try_enter(get_tree(), _profile, floor_number), ERR_INVALID_PARAMETER
		)
		assert_false(LevelProgress.mark_approved(_profile, floor_number))
	assert_true(_profile.floor_records.is_empty())


func test_records_for_unknown_ids_do_not_count() -> void:
	_profile.record_for(&"floor_99_nowhere").approved = true
	assert_eq(LevelProgress.approved_count(_profile), 0)
	assert_eq(LevelProgress.next_floor(_profile), 1)
