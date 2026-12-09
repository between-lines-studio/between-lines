extends SceneTree

## One-time generator for the example concept/floor Resource assets.
## Run after an editor import:
## godot --headless --path . -s res://features/puzzles/scripts/floors/build_floor_resources.gd
##
## Groupmates do NOT need to run this to add floors. They can duplicate a floor
## resource and its matching snippet file, then edit each in its appropriate folder.

const CONCEPT_DIR := "res://features/puzzles/resources/puzzles/concepts"
const FLOOR_DIR := "res://features/puzzles/resources/puzzles/floors"
const CATALOG_PATH := "res://features/puzzles/resources/puzzles/floors/floor_catalog.tres"
const SNIPPET_DIR := "res://features/puzzles/content/puzzles/gdscript"

var _ran := false


func _process(_delta: float) -> bool:
	if _ran:
		return false
	_ran = true
	_run()
	return false


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(CONCEPT_DIR)
	DirAccess.make_dir_recursive_absolute(FLOOR_DIR)
	DirAccess.make_dir_recursive_absolute(SNIPPET_DIR)

	var variables := _save_concept(
		CONCEPT_DIR + "/variables.tres",
		&"variables",
		"Variables",
		"Variables store values that a player can track line by line.",
		["var", "const"],
		1
	)
	var conditionals := _save_concept(
		CONCEPT_DIR + "/conditionals.tres",
		&"conditionals",
		"Conditionals",
		"Conditionals choose one path when a condition is true or false.",
		["if", "elif", "else"],
		2
	)
	var loops := _save_concept(
		CONCEPT_DIR + "/loops.tres",
		&"loops",
		"Loops",
		"Loops repeat work and can stop early.",
		["for", "while", "break"],
		3
	)
	var functions := _save_concept(
		CONCEPT_DIR + "/functions.tres",
		&"functions",
		"Functions",
		"Functions package steps into a named block with a return value.",
		["func", "return"],
		4
	)
	var arrays_nested := _save_concept(
		CONCEPT_DIR + "/arrays_nested.tres",
		&"arrays_nested",
		"Arrays and Nested Logic",
		"Arrays hold many values, and nested logic checks each value.",
		["for", "if", "else"],
		5
	)

	# Floor 1 - variables.
	var f1_vars: Array[CodeVariable] = [
		_variable("starting_score", "int", "0", 2, "Score before the bonus."),
		_variable("bonus_points", "int", "5", 3, "Points added later."),
		_variable("TARGET_SCORE", "int", "10", 4, "A constant target."),
		_variable("total_score", "int", "starting_score + bonus_points", 5, "Final tracked value."),
	]
	var f1_flow: Array[ControlFlowNode] = []
	var floor_1 := _make_floor(
		1,
		variables,
		"Floor 1 - Variables",
		"Trace how values are stored and combined.",
		_join(
			[
				"# Floor 1: variables store values we can trace.",
				"var starting_score: int = 0",
				"var bonus_points: int = 5",
				"const TARGET_SCORE: int = 10",
				"var total_score: int = starting_score + bonus_points",
			]
		),
		f1_vars,
		f1_flow
	)

	# Floor 2 - conditionals.
	var f2_vars: Array[CodeVariable] = [
		_variable("score", "int", "7", 2, "Value used in the comparison."),
	]
	var f2_flow: Array[ControlFlowNode] = [
		_flow("if", "score >= 10", 3, 0, "Chooses the win path."),
		_flow("elif", "score >= 5", 5, 0, "Chooses the middle path."),
		_flow("else", "", 7, 0, "Chooses the retry path."),
	]
	var floor_2 := _make_floor(
		2,
		conditionals,
		"Floor 2 - Conditionals",
		"Trace which branch runs for score = 7.",
		_join(
			[
				"# Floor 2: conditionals choose one path.",
				"var score: int = 7",
				"if score >= 10:",
				'    print("win")',
				"elif score >= 5:",
				'    print("keep going")',
				"else:",
				'    print("try again")',
			]
		),
		f2_vars,
		f2_flow
	)

	# Floor 3 - loops.
	var f3_vars: Array[CodeVariable] = [
		_variable("score", "int", "0", 2, "Changes on each repeat."),
	]
	var f3_flow: Array[ControlFlowNode] = [
		_flow("for", "step in range(5)", 3, 0, "Repeats five times."),
		_flow("if", "score == 3", 5, 1, "Checks when to stop early."),
		_flow("break", "", 6, 2, "Leaves the for loop."),
		_flow("while", "score < 5", 7, 0, "Repeats until score reaches five."),
	]
	var floor_3 := _make_floor(
		3,
		loops,
		"Floor 3 - Loops",
		"Trace the repeated work and the early stop.",
		_join(
			[
				"# Floor 3: loops repeat work and can stop early.",
				"var score: int = 0",
				"for step in range(5):",
				"    score += 1",
				"    if score == 3:",
				"        break",
				"while score < 5:",
				"    score += 1",
			]
		),
		f3_vars,
		f3_flow
	)

	# Floor 4 - functions.
	var f4_vars: Array[CodeVariable] = [
		_variable(
			"final_score", "int", "clamp_score(12, 10)", 7, "Stores what the function returns."
		),
	]
	var f4_flow: Array[ControlFlowNode] = [
		_flow(
			"func", "clamp_score(value: int, maximum: int)", 2, 0, "Named block with parameters."
		),
		_flow("if", "value > maximum", 3, 1, "Checks the upper bound."),
		_flow("return", "maximum", 4, 2, "Returns the capped value."),
		_flow("return", "value", 5, 1, "Returns the original value."),
	]
	var floor_4 := _make_floor(
		4,
		functions,
		"Floor 4 - Functions",
		"Trace the parameters and both return paths.",
		_join(
			[
				"# Floor 4: functions package logic with parameters and a return value.",
				"func clamp_score(value: int, maximum: int) -> int:",
				"    if value > maximum:",
				"        return maximum",
				"    return value",
				"",
				"var final_score: int = clamp_score(12, 10)",
			]
		),
		f4_vars,
		f4_flow
	)

	# Floor 5 - arrays and nested logic.
	var f5_vars: Array[CodeVariable] = [
		_variable("scores", "Array[int]", "[4, 9, 2, 7]", 2, "Many values to inspect."),
		_variable("passed", "int", "0", 3, "Running count after each check."),
	]
	var f5_flow: Array[ControlFlowNode] = [
		_flow("for", "score in scores", 4, 0, "Visits every array value."),
		_flow("if", "score >= 5", 5, 1, "Nested decision inside the loop."),
		_flow("else", "", 7, 1, "Nested fallback path."),
	]
	var floor_5 := _make_floor(
		5,
		arrays_nested,
		"Floor 5 - Arrays and Nested Logic",
		"Trace each array value through the nested decision.",
		_join(
			[
				"# Floor 5: arrays hold many values; nested logic checks each one.",
				"var scores: Array[int] = [4, 9, 2, 7]",
				"var passed: int = 0",
				"for score in scores:",
				"    if score >= 5:",
				"        passed += 1",
				"    else:",
				"        passed -= 1",
			]
		),
		f5_vars,
		f5_flow
	)

	var floors: Array[FloorConfig] = []
	if not _save_floor(FLOOR_DIR + "/floor_01_variables.tres", floor_1):
		return
	floors.append(floor_1)
	if not _save_floor(FLOOR_DIR + "/floor_02_conditionals.tres", floor_2):
		return
	floors.append(floor_2)
	if not _save_floor(FLOOR_DIR + "/floor_03_loops.tres", floor_3):
		return
	floors.append(floor_3)
	if not _save_floor(FLOOR_DIR + "/floor_04_functions.tres", floor_4):
		return
	floors.append(floor_4)
	if not _save_floor(FLOOR_DIR + "/floor_05_arrays_nested.tres", floor_5):
		return
	floors.append(floor_5)

	var catalog := FloorCatalog.new()
	catalog.resource_name = "Floor Catalog"
	catalog.floors = floors
	var catalog_error := ResourceSaver.save(catalog, CATALOG_PATH)
	if catalog_error != OK:
		push_error("Could not save %s (error %d)" % [CATALOG_PATH, catalog_error])
		return

	print("Floor resource builder: PASS (%d floors)" % floors.size())


static func _save_concept(
	path: String,
	id: StringName,
	title: String,
	description: String,
	targets: Array[String],
	difficulty: int
) -> FloorConcept:
	var concept := FloorConcept.new()
	concept.resource_name = "Concept - " + title
	concept.id = id
	concept.title = title
	concept.description = description
	concept.target_structures = targets
	concept.difficulty = difficulty
	_save(concept, path)
	# Reload so the floor assets store an external reference to this concept file
	# instead of embedding a copy as a sub-resource.
	return ResourceLoader.load(path) as FloorConcept


static func _make_floor(
	number: int,
	concept: FloorConcept,
	title: String,
	objective: String,
	code: String,
	variables: Array[CodeVariable],
	flow: Array[ControlFlowNode]
) -> FloorConfig:
	var floor := FloorConfig.new()
	floor.resource_name = title
	floor.floor_number = number
	floor.concept = concept
	floor.learning_objective = objective
	floor.title = title
	floor.language = "GDScript"
	floor.code = code
	floor.initial_variables = variables
	floor.control_flow = flow
	return floor


static func _save_floor(path: String, floor: FloorConfig) -> bool:
	var snippet_path := (
		"%s/floor_%02d_%s.txt" % [SNIPPET_DIR, floor.floor_number, str(floor.concept.id)]
	)
	if not FileAccess.file_exists(snippet_path):
		var snippet_file := FileAccess.open(snippet_path, FileAccess.WRITE)
		if snippet_file == null:
			push_error(
				(
					"Could not write code snippet %s (error %d)"
					% [snippet_path, FileAccess.get_open_error()]
				)
			)
			return false
		snippet_file.store_string(floor.code)
		snippet_file.close()
	floor.code_path = snippet_path
	floor.code = ""

	var error := ResourceSaver.save(floor, path)
	if error != OK:
		push_error("Could not save %s (error %d)" % [path, error])
		return false
	return true


static func _save(resource: Resource, path: String) -> void:
	var error := ResourceSaver.save(resource, path)
	if error != OK:
		push_error("Could not save %s (error %d)" % [path, error])


static func _join(lines: Array) -> String:
	var result := ""
	for i in range(lines.size()):
		if i > 0:
			result += "\n"
		result += str(lines[i])
	return result


static func _variable(
	name: String, type_hint: String, initial_value: String, line: int, description: String
) -> CodeVariable:
	var variable := CodeVariable.new()
	variable.name = name
	variable.type_hint = type_hint
	variable.initial_value = initial_value
	variable.line = line
	variable.description = description
	return variable


static func _flow(
	kind: String, condition: String, line: int, depth: int, description: String
) -> ControlFlowNode:
	var node := ControlFlowNode.new()
	node.kind = kind
	node.condition = condition
	node.line = line
	node.depth = depth
	node.description = description
	return node
