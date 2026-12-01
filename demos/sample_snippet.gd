class_name SampleSnippet
extends RefCounted

## Example [CodeSnippet] used by the Task 1 demo and smoke test.

static func create() -> CodeSnippet:
	var snippet := CodeSnippet.new()
	snippet.title = "Score Tracker"
	snippet.language = "GDScript"

	var lines: Array[String] = [
		"# Challenge: keep the player's score in range.",
		"var score: int = 0",
		"var lives: int = 3",
		"const MAX_SCORE: int = 100",
		"var enemies: Array = []",
		"",
		"func add_points(amount: int) -> void:",
		"    score += amount",
		"    if score >= MAX_SCORE:",
		"        score = MAX_SCORE",
		"        lives += 1",
		"",
		"    for enemy in enemies:",
		"        if enemy.is_defeated():",
		"            continue",
		"",
		"    while score > 0 and lives > 0:",
		"        score -= 1",
		"        break",
	]
	snippet.code = _join(lines)

	snippet.initial_variables = [
		_variable("score", "int", "0", 2, "Current player score."),
		_variable("lives", "int", "3", 3, "Remaining lives."),
		_variable("MAX_SCORE", "int", "100", 4, "Score ceiling."),
		_variable("enemies", "Array", "[]", 5, "Enemies to inspect."),
	]

	snippet.control_flow = [
		_flow("func", "add_points(amount: int)", 7, 0, "Entry point for scoring."),
		_flow("if", "score >= MAX_SCORE", 9, 1, "Caps the score and awards a life."),
		_flow("for", "enemy in enemies", 13, 1, "Visits every enemy."),
		_flow("if", "enemy.is_defeated()", 14, 2, "Skips defeated enemies."),
		_flow("continue", "", 15, 3, "Jumps to the next enemy."),
		_flow("while", "score > 0 and lives > 0", 17, 1, "Spends score while both counters are positive."),
		_flow("break", "", 19, 2, "Leaves the loop immediately."),
	]
	return snippet

static func _join(lines: Array[String]) -> String:
	var result := ""
	for i in range(lines.size()):
		if i > 0:
			result += "\n"
		result += lines[i]
	return result

static func _variable(
	name: String,
	type_hint: String,
	initial_value: String,
	line: int,
	description: String
) -> CodeVariable:
	var variable := CodeVariable.new()
	variable.name = name
	variable.type_hint = type_hint
	variable.initial_value = initial_value
	variable.line = line
	variable.description = description
	return variable

static func _flow(
	kind: String,
	condition: String,
	line: int,
	depth: int,
	description: String
) -> ControlFlowNode:
	var node := ControlFlowNode.new()
	node.kind = kind
	node.condition = condition
	node.line = line
	node.depth = depth
	node.description = description
	return node
