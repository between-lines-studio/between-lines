extends GutTest

## The directory must list every floor scene once, in number order, with the chapter table
## from docs/design/floor-challenge-guide.md.

const LEVELS_FOLDER := "res://features/gameplay/scenes/levels"


func test_lists_thirty_floors() -> void:
	assert_eq(FloorDirectory.count(), 30)
	assert_eq(FloorDirectory.TITLES.size(), FloorDirectory.count())


func test_every_floor_has_an_existing_scene_named_after_its_id() -> void:
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		var scene_path := FloorDirectory.scene_for(floor_number)
		assert_true(ResourceLoader.exists(scene_path), "missing scene " + scene_path)
		assert_eq(scene_path.get_file().get_basename(), String(FloorDirectory.id_for(floor_number)))


func test_floor_ids_are_numbered_in_order_and_unique() -> void:
	var seen: Dictionary[StringName, bool] = {}
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		var floor_id := FloorDirectory.id_for(floor_number)
		assert_true(String(floor_id).begins_with("floor_%02d_" % floor_number), String(floor_id))
		assert_false(seen.has(floor_id), "duplicate id " + String(floor_id))
		seen[floor_id] = true
		assert_eq(FloorDirectory.number_for(floor_id), floor_number)


func test_every_level_scene_is_in_the_directory() -> void:
	for file_name: String in DirAccess.get_files_at(LEVELS_FOLDER):
		if file_name.get_extension() != "tscn":
			continue
		var floor_id := StringName(file_name.get_basename())
		assert_ne(FloorDirectory.number_for(floor_id), 0, "not in directory: " + file_name)


func test_titles_match_the_floor_challenge_guide() -> void:
	assert_eq(FloorDirectory.title_for(1), "Guest Area")
	assert_eq(FloorDirectory.title_for(3), "Visitor Log Nook")
	assert_eq(FloorDirectory.title_for(10), "Two-Lane Entry")
	assert_eq(FloorDirectory.title_for(25), "B1 Core Systems")
	assert_eq(FloorDirectory.title_for(30), "Recursive Records Vault")


func test_chapters_follow_the_chapter_table() -> void:
	var expected_last_floors: Array[int] = [8, 13, 17, 24, 25, 27, 30]
	assert_eq(FloorDirectory.chapter_count(), expected_last_floors.size())
	var first := 1
	for chapter: int in range(1, FloorDirectory.chapter_count() + 1):
		var last: int = expected_last_floors[chapter - 1]
		assert_eq(FloorDirectory.chapter_first_floor(chapter), first)
		assert_eq(FloorDirectory.chapter_last_floor(chapter), last)
		for floor_number: int in range(first, last + 1):
			assert_eq(FloorDirectory.chapter_for(floor_number), chapter)
		first = last + 1


func test_floor_25_is_its_own_chapter_in_number_order() -> void:
	assert_eq(FloorDirectory.chapter_for(24), 4)
	assert_eq(FloorDirectory.chapter_for(25), 5)
	assert_eq(FloorDirectory.chapter_for(26), 6)
	assert_eq(FloorDirectory.chapter_title(5), "B1 Core Systems")
	assert_eq(FloorDirectory.chapter_short(5), "CORE SYSTEMS")


func test_chapter_names() -> void:
	assert_eq(FloorDirectory.chapter_title(1), "Lobby and Administration")
	assert_eq(FloorDirectory.chapter_short(1), "LOBBY")
	assert_eq(FloorDirectory.chapter_title(7), "Structured Records and Repeated Patterns")
	assert_eq(FloorDirectory.chapter_short(7), "STRUCTURED RECORDS")


func test_invalid_numbers_give_empty_answers() -> void:
	for floor_number: int in [-1, 0, 31]:
		assert_false(FloorDirectory.is_valid(floor_number))
		assert_eq(FloorDirectory.id_for(floor_number), &"")
		assert_eq(FloorDirectory.title_for(floor_number), "")
		assert_eq(FloorDirectory.scene_for(floor_number), "")
		assert_eq(FloorDirectory.chapter_for(floor_number), 0)
	for chapter: int in [0, 8]:
		assert_eq(FloorDirectory.chapter_title(chapter), "")
		assert_eq(FloorDirectory.chapter_short(chapter), "")
		assert_eq(FloorDirectory.chapter_first_floor(chapter), 0)
		assert_eq(FloorDirectory.chapter_last_floor(chapter), 0)
	assert_eq(FloorDirectory.number_for(&"floor_99_nowhere"), 0)
