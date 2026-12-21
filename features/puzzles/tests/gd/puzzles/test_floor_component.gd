extends SceneTree

## Headless acceptance test for the data-driven floor component.
## Checks:
##   1. current floor -> matching concept -> matching snippet in the viewer
##   2. each snippet's code and structure genuinely demonstrate its concept
##   3. a new floor added at runtime also works (unlimited floor scalability)

const CATALOG_PATH := "res://features/puzzles/resources/puzzles/floors/floor_catalog.tres"
const CONTENT_ROOT := "res://features/puzzles/content/puzzles/"
## Targets met by declared variables rather than by a control-flow node.
## "=" is plain assignment (Python has no declaration keyword).
const VARIABLE_TARGETS := ["var", "const", "="]
## A lone "=" that is not part of ==, !=, <=, >=, +=, -=, *=, /= or %=.
const ASSIGNMENT_PATTERN := "(?<![=!<>+\\-*/%])=(?!=)"

var _ran := false


func _process(_delta: float) -> bool:
	if _ran:
		return false
	_ran = true
	_run_test()
	return false


func _run_test() -> void:
	var failures: Array[String] = []
	var catalog := ResourceLoader.load(CATALOG_PATH) as FloorCatalog
	if catalog == null:
		failures.append("floor catalog resource is missing")
		_finish(failures)
		return

	var manager := root.get_node_or_null("Floors") as FloorManager
	if manager == null:
		manager = FloorManager.new()
		manager.name = "Floors"
		root.add_child(manager)
	manager.catalog = catalog

	if manager.count() == 0:
		failures.append("floor catalog has no floors")
		_finish(failures)
		return

	manager.enter_floor(catalog.floors[0].floor_number)

	var PanelScene := preload("res://features/puzzles/scenes/floors/floor.tscn")
	var panel = PanelScene.instantiate()
	root.add_child(panel)
	var viewer := panel.get_viewer() as CodeSnippetViewer
	if viewer == null:
		failures.append("FloorPanel does not contain a CodeSnippetViewer")
		_finish(failures)
		return

	var expected_concepts := {
		1: &"variables",
		2: &"conditionals",
		3: &"assignment",
		4: &"functions",
		5: &"arrays_nested",
	}

	for i in range(catalog.floors.size()):
		var floor_config := catalog.floors[i]
		if floor_config == null:
			failures.append("catalog contains a null floor at index %d" % i)
			continue

		if not manager.enter_floor(floor_config.floor_number):
			failures.append("manager could not enter floor %d" % floor_config.floor_number)

		var shown := viewer.get_snippet()
		if shown != manager.get_current():
			failures.append("viewer did not follow current floor %d" % floor_config.floor_number)

		if floor_config.concept == null:
			failures.append("floor %d has no concept" % floor_config.floor_number)
			continue

		if (
			expected_concepts.has(floor_config.floor_number)
			and floor_config.concept.id != expected_concepts[floor_config.floor_number]
		):
			(
				failures
				. append(
					(
						"floor %d concept is %s, expected %s"
						% [
							floor_config.floor_number,
							floor_config.concept.id,
							expected_concepts[floor_config.floor_number],
						]
					)
				)
			)

		var code_display := _get_code_display(viewer)
		var language_dir := CONTENT_ROOT + floor_config.language.to_lower() + "/"
		if floor_config.language.is_empty() or not floor_config.code_path.begins_with(language_dir):
			failures.append(
				(
					"floor %d snippet is not stored in its language content folder"
					% floor_config.floor_number
				)
			)

		var floor_code := floor_config.get_code()
		if floor_code.is_empty():
			failures.append("floor %d snippet code is empty" % floor_config.floor_number)
		if code_display != null and code_display.text != floor_code:
			failures.append("viewer code does not match floor %d" % floor_config.floor_number)

		_check_concept_structures(failures, floor_config)
		_check_outline(failures, viewer, floor_config)

	for i in range(1, catalog.floors.size()):
		var previous := catalog.floors[i - 1]
		var current := catalog.floors[i]
		if (
			previous != null
			and current != null
			and previous.concept != null
			and current.concept != null
			and current.concept.difficulty <= previous.concept.difficulty
		):
			failures.append("difficulty does not increase at floor %d" % current.floor_number)

	# Scalability: a floor created at runtime needs no new component or scene.
	var before_count := manager.count()
	var custom_concept := FloorConcept.new()
	custom_concept.id = &"custom_runtime_concept"
	custom_concept.title = "Runtime Concept"
	custom_concept.target_structures = ["if"]
	custom_concept.difficulty = 99

	var custom_floor := FloorConfig.new()
	custom_floor.floor_number = 99
	custom_floor.concept = custom_concept
	custom_floor.title = "Runtime Floor"
	custom_floor.language = "GDScript"
	custom_floor.learning_objective = "Proves new floors need no new code."
	custom_floor.code = _join(
		[
			"# Runtime-added floor.",
			"var counter: int = 1",
			"if counter > 0:",
			"    counter += 1",
		]
	)
	var custom_vars: Array[CodeVariable] = [
		_variable("counter", "int", "1", 2, "Counter to trace."),
	]
	var custom_flow: Array[ControlFlowNode] = [
		_flow("if", "counter > 0", 3, 0, "Checks the counter."),
	]
	custom_floor.initial_variables = custom_vars
	custom_floor.control_flow = custom_flow

	manager.register_floor(custom_floor)
	if manager.count() != before_count + 1:
		failures.append("runtime floor was not added to the catalog")
	if manager.get_floor(99) != custom_floor:
		failures.append("runtime floor cannot be found by number")
	if viewer.get_snippet() != custom_floor:
		failures.append("viewer did not follow the runtime-added floor")

	var custom_display := _get_code_display(viewer)
	if custom_display != null and custom_display.text != custom_floor.get_code():
		failures.append("viewer code does not match the runtime-added floor")

	_finish(failures)


func _check_concept_structures(failures: Array[String], floor_config: FloorConfig) -> void:
	for target in floor_config.concept.target_structures:
		var keyword := str(target)
		if not _code_has_word(floor_config.get_code(), keyword):
			failures.append(
				"floor %d code does not contain %s" % [floor_config.floor_number, keyword]
			)

		if keyword in VARIABLE_TARGETS:
			if floor_config.initial_variables.is_empty():
				failures.append("floor %d has no initial variables" % floor_config.floor_number)
		elif not _has_kind(floor_config.control_flow, keyword):
			failures.append(
				"floor %d structure list is missing %s" % [floor_config.floor_number, keyword]
			)

	if floor_config.concept.id == &"arrays_nested":
		var for_depth := -1
		var if_depth := -1
		for node in floor_config.control_flow:
			if node == null:
				continue
			if node.kind == "for":
				for_depth = node.depth
			if node.kind == "if":
				if_depth = node.depth
		if for_depth < 0 or if_depth <= for_depth:
			failures.append("floor 5 does not contain an if nested inside its loop")

	if floor_config.concept.id == &"assignment":
		_check_assignment_floor(failures, floor_config)


## Each declared variable must match "name = value" on its stated line, and
## every challenge snippet from docs/design/floor-challenge-guide.md must appear
## exactly as written.
func _check_assignment_floor(failures: Array[String], floor_config: FloorConfig) -> void:
	var code := floor_config.get_code()
	var lines := code.split("\n")
	for variable in floor_config.initial_variables:
		if variable == null:
			continue
		var expected_line := "%s = %s" % [variable.name, variable.initial_value]
		var index := variable.line - 1
		if index < 0 or index >= lines.size() or lines[index].strip_edges() != expected_line:
			failures.append(
				(
					"floor %d line %d is not '%s'"
					% [floor_config.floor_number, variable.line, expected_line]
				)
			)

	if floor_config.floor_number != 3:
		return
	var guide_snippets := [
		"# C1: Act\n# Expected: copy is 4 and signed is 6.\nsigned = 4\ncopy = signed\nsigned = 6",
		"# C2: Act\n# Expected: saved is 3 and stock is 5.\nstock = 3\nsaved = stock\nstock = 5",
		(
			"# C3: Act\n# Expected: snapshot is 2 and queue is 1.\n"
			+ "queue = 2\nsnapshot = queue\nqueue = 1"
		),
		(
			"# C4: Explain\n# Expected: intake is 7 and visitors is 9.\n"
			+ "# Question: Explain why the intake value stayed at seven.\n"
			+ "visitors = 7\nintake = visitors\nvisitors = 9"
		),
	]
	var previous_end := 0
	for i in range(guide_snippets.size()):
		var snippet := str(guide_snippets[i])
		var found := code.find(snippet, previous_end)
		if found < 0:
			failures.append("floor 3 is missing challenge C%d, or it is out of order" % (i + 1))
			continue
		previous_end = found + snippet.length()
	_check_challenge_results(failures, code)
	if floor_config.language != "Python":
		failures.append("floor 3 language is %s, expected Python" % floor_config.language)


## Runs each challenge's lines with a tiny test-only evaluator that accepts
## only "name = integer" and "name = other_name", then compares the final
## values with the challenge's "# Expected:" line. This only checks the content
## data. It is not the game interpreter.
func _check_challenge_results(failures: Array[String], code: String) -> void:
	var header := RegEx.new()
	header.compile("^# (C\\d+): ")
	var expected_pair := RegEx.new()
	expected_pair.compile("(\\w+) is (-?\\d+)")
	var assign := RegEx.new()
	assign.compile("^(\\w+) = (-?\\d+|\\w+)$")
	var checked := 0
	var label := ""
	var expected: Dictionary = {}
	var values: Dictionary = {}
	for raw_line in (code + "\n# C0: end").split("\n"):
		var line := raw_line.strip_edges()
		var header_match := header.search(line)
		if header_match != null:
			if not label.is_empty():
				checked += 1
				_compare_challenge(failures, label, expected, values)
			label = header_match.get_string(1)
			expected = {}
			values = {}
			continue
		if label.is_empty() or line.is_empty():
			continue
		if line.begins_with("# Expected:"):
			for pair in expected_pair.search_all(line):
				expected[pair.get_string(1)] = int(pair.get_string(2))
			continue
		if line.begins_with("#"):
			continue
		var statement := assign.search(line)
		if statement == null:
			failures.append("floor 3 %s has an unsupported line: %s" % [label, line])
			continue
		var source := statement.get_string(2)
		if source.is_valid_int():
			values[statement.get_string(1)] = int(source)
		elif values.has(source):
			values[statement.get_string(1)] = int(values[source])
		else:
			failures.append("floor 3 %s reads %s before it is set" % [label, source])
	if checked != 4:
		failures.append("floor 3 has %d challenges, expected 4" % checked)


func _compare_challenge(
	failures: Array[String], label: String, expected: Dictionary, values: Dictionary
) -> void:
	if expected.is_empty():
		failures.append("floor 3 %s has no expected result" % label)
	for name in expected:
		var want: int = int(expected[name])
		if not values.has(name):
			failures.append("floor 3 %s never sets %s" % [label, name])
		elif int(values[name]) != want:
			failures.append(
				"floor 3 %s ends with %s = %d, expected %d" % [label, name, int(values[name]), want]
			)


func _check_outline(
	failures: Array[String], viewer: CodeSnippetViewer, floor_config: FloorConfig
) -> void:
	var flow_list := _get_control_flow_list(viewer)
	if flow_list == null:
		failures.append("control-flow outline node is missing")
		return
	for target in floor_config.concept.target_structures:
		var keyword := str(target)
		if keyword in VARIABLE_TARGETS:
			continue
		if not _outline_has(flow_list, keyword):
			failures.append("floor %d outline is missing %s" % [floor_config.floor_number, keyword])


func _get_code_display(viewer: Node) -> CodeEdit:
	return viewer.get_node("Layout/CodePanel/CodeLayout/CodeDisplay") as CodeEdit


func _get_control_flow_list(viewer: Node) -> VBoxContainer:
	var path := "Layout/OutlinePanel/OutlineLayout/OutlineScroll/OutlineContent/"
	path += "ControlFlowSection/ControlFlowList"
	return viewer.get_node(path) as VBoxContainer


func _has_kind(flow: Array[ControlFlowNode], kind: String) -> bool:
	for node in flow:
		if node != null and node.kind == kind:
			return true
	return false


func _outline_has(list: Node, token: String) -> bool:
	for child in list.get_children():
		var label := child as Label
		if label != null and label.text.contains(token):
			return true
	return false


func _code_has_word(code: String, word: String) -> bool:
	var regex := RegEx.new()
	if word == "=":
		# Look for a real assignment statement, not an "=" inside a comment.
		regex.compile(ASSIGNMENT_PATTERN)
		for line in code.split("\n"):
			if not line.strip_edges().begins_with("#") and regex.search(line) != null:
				return true
		return false
	regex.compile("\\b" + word + "\\b")
	return regex.search(code) != null


func _join(lines: Array) -> String:
	var result := ""
	for i in range(lines.size()):
		if i > 0:
			result += "\n"
		result += str(lines[i])
	return result


func _variable(
	name: String, type_hint: String, initial_value: String, line: int, description: String
) -> CodeVariable:
	var variable := CodeVariable.new()
	variable.name = name
	variable.type_hint = type_hint
	variable.initial_value = initial_value
	variable.line = line
	variable.description = description
	return variable


func _flow(
	kind: String, condition: String, line: int, depth: int, description: String
) -> ControlFlowNode:
	var node := ControlFlowNode.new()
	node.kind = kind
	node.condition = condition
	node.line = line
	node.depth = depth
	node.description = description
	return node


func _finish(failures: Array[String]) -> void:
	if failures.is_empty():
		print("Floor component test: PASS")
		quit(0)
		return
	for failure in failures:
		push_error("Floor component test: " + failure)
	print("Floor component test: FAIL (%d issue(s))" % failures.size())
	quit(1)
