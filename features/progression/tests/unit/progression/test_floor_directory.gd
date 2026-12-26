extends GutTest

## The directory must list every floor scene once, in number order, with the briefs from
## docs/design/floor-challenge-guide.md.

const LEVELS_FOLDER := "res://features/gameplay/scenes/levels"
const GUIDE_PATH := "res://docs/design/floor-challenge-guide.md"


func test_lists_thirty_floors() -> void:
	assert_eq(FloorDirectory.count(), 30)
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		assert_not_null(FloorDirectory.brief_for(floor_number), "floor file %d" % floor_number)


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


func test_invalid_numbers_give_empty_answers() -> void:
	for floor_number: int in [-1, 0, 31]:
		assert_false(FloorDirectory.is_valid(floor_number))
		assert_eq(FloorDirectory.id_for(floor_number), &"")
		assert_eq(FloorDirectory.title_for(floor_number), "")
		assert_eq(FloorDirectory.scene_for(floor_number), "")
	assert_eq(FloorDirectory.number_for(&"floor_99_nowhere"), 0)


func test_briefs_match_the_floor_challenge_guide_for_every_floor() -> void:
	var guide := _read_guide_briefs()
	assert_eq(guide.size(), FloorDirectory.count(), "floors briefed in the guide")
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		var brief: Dictionary = guide.get(floor_number, {})
		var objective: String = brief.get("objective", "")
		var concept: String = brief.get("concept", "")
		var kinds: Array[String] = []
		kinds.assign(brief.get("kinds", []))
		var label := "floor %d" % floor_number
		assert_eq(FloorDirectory.objective_for(floor_number), objective, label)
		assert_eq(FloorDirectory.concept_for(floor_number), concept, label)
		assert_eq(FloorDirectory.challenge_kinds_for(floor_number), kinds, label)
		assert_eq(FloorDirectory.challenge_kinds_for(floor_number).size(), 4, label)
		assert_ne(objective, "", label)
		assert_ne(concept, "", label)


func test_briefs_spot_checks() -> void:
	assert_eq(
		FloorDirectory.objective_for(1), "Open the visitor register and welcome the first guests."
	)
	assert_eq(FloorDirectory.concept_for(1), "Variables and assignment.")
	var floor_one: Array[String] = ["Guided", "Act", "Act", "Explain"]
	assert_eq(FloorDirectory.challenge_kinds_for(1), floor_one)
	assert_eq(FloorDirectory.challenge_kinds_for(24)[3], "Main request and Explain")
	assert_eq(FloorDirectory.challenge_kinds_for(25)[3], "Debug, Main request, and Explain")
	assert_eq(FloorDirectory.challenge_kinds_for(30)[3], "Debug, Main request, and Explain")


func test_challenge_kinds_are_a_copy() -> void:
	var kinds := FloorDirectory.challenge_kinds_for(1)
	kinds[0] = "Changed"
	kinds.append("Extra")
	assert_eq(FloorDirectory.challenge_kinds_for(1)[0], "Guided")
	assert_eq(FloorDirectory.challenge_kinds_for(1).size(), 4)


func test_only_floors_26_to_30_need_the_interpreter() -> void:
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		assert_eq(
			FloorDirectory.needs_interpreter(floor_number), floor_number >= 26, str(floor_number)
		)


func test_invalid_numbers_give_empty_briefs() -> void:
	for floor_number: int in [-1, 0, 31]:
		assert_eq(FloorDirectory.objective_for(floor_number), "")
		assert_eq(FloorDirectory.concept_for(floor_number), "")
		assert_true(FloorDirectory.challenge_kinds_for(floor_number).is_empty())
		assert_false(FloorDirectory.needs_interpreter(floor_number))


## Parses the floor briefs out of the guide: floor number -> {objective, concept, kinds}.
## Only "### Floor N:" sections count, so tables in other sections are ignored.
func _read_guide_briefs() -> Dictionary:
	var briefs := {}
	var text := FileAccess.get_file_as_string(GUIDE_PATH)
	assert_ne(text, "", "guide not readable at " + GUIDE_PATH)
	var floor_number := 0
	for raw_line: String in text.split("\n"):
		var line := raw_line.strip_edges(false, true)
		if line.begins_with("### Floor "):
			floor_number = line.trim_prefix("### Floor ").get_slice(":", 0).to_int()
			briefs[floor_number] = {"objective": "", "concept": "", "kinds": []}
		elif line.begins_with("## ") or line.begins_with("### "):
			floor_number = 0
		elif floor_number == 0:
			continue
		elif line.begins_with("| Objective | "):
			briefs[floor_number]["objective"] = _table_value(line, "| Objective | ")
		elif line.begins_with("| Concept | ") and briefs[floor_number]["concept"] == "":
			briefs[floor_number]["concept"] = _table_value(line, "| Concept | ")
		elif line.begins_with("#### C") and line.get_slice(":", 0).length() == 7:
			var kinds: Array = briefs[floor_number]["kinds"]
			kinds.append(line.substr(line.find(": ") + 2))
	return briefs


func _table_value(line: String, prefix: String) -> String:
	return line.trim_prefix(prefix).trim_suffix("|").strip_edges()


func test_challenge_instructions_come_from_the_floor_files() -> void:
	assert_eq(
		FloorDirectory.challenge_instruction(1, 2),
		"Read the badge request. Place two badge tokens by the counter. Run and check."
	)
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		for challenge_number: int in range(1, 5):
			assert_ne(FloorDirectory.challenge_instruction(floor_number, challenge_number), "")
	assert_eq(FloorDirectory.challenge_instruction(1, 0), "")
	assert_eq(FloorDirectory.challenge_instruction(1, 5), "")
	assert_eq(FloorDirectory.challenge_instruction(0, 1), "")
