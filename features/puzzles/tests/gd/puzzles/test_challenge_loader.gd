extends SceneTree
## Run from the project root with Godot --headless --script followed by this file.

const Loader = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")
const LANGUAGES := ["python", "javascript", "typescript"]
const DEBUG_RESULTS := {
	32: [{"pages": 8}, {"pages": 6}],
	68: [{"printed": 4}, {"printed": 3}],
	100: [{"cleared": 0}, {"cleared": 2}],
	120: [{"count": 2}, {"count": 3}],
}

var _failures := 0


func _initialize() -> void:
	for level in range(1, 121):
		_check_level(level)
	_check_boundaries()
	_check_examples()
	_check_revised_challenges()
	_check_pip_lines()
	if _failures == 0:
		print("Puzzle campaign: PASS (120 levels, Python, JavaScript, TypeScript and picker alias)")
	quit(1 if _failures else 0)


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failures += 1


func _check_level(level: int) -> void:
	var floor_id := ceili(level / 4.0)
	var challenge_id := (level - 1) % 4 + 1
	for language in LANGUAGES:
		var data := Loader.load_level(level, language)
		var context := "Level %d (%s): " % [level, language]
		_check(not data.is_empty(), context + "missing challenge")
		if data.is_empty():
			continue
		_check(data == Loader.load_challenge(floor_id, challenge_id, language), context + "lookup")
		_check(data.level_id == level and data.floor_id == floor_id, context + "wrong level")
		_check(data.challenge_id == challenge_id, context + "wrong challenge")
		_check(data.language_id == language, context + "wrong language")
		if language == "javascript":
			var combined := Loader.load_level(level, "javascript_typescript")
			_check(combined.get("code") == data.code, context + "picker compatibility")
		for key in ["room_name", "objective", "concept", "instruction", "mode", "code"]:
			_check(not data[key].strip_edges().is_empty(), context + key)
		_check(not data.expected.is_empty(), context + "missing answer")
		_check(data.requires_extended_interpreter == (level > 100), context + "interpreter")
		var debug := level in DEBUG_RESULTS
		_check(data.mode.contains("Debug") == debug, context + "mode")
		_check(data.correction.is_empty() != debug, context + "correction")
		if debug:
			_check(data.before_fix == DEBUG_RESULTS[level][0], context + "before fix")
			_check(data.expected == DEBUG_RESULTS[level][1], context + "after fix")
		else:
			_check(data.before_fix.is_empty(), context + "unexpected fault")
		if level == 68:
			_check("= requests + 1" in data.code, context + "extra print pass")
			_check("to copies = requests." in data.correction, context + "copy calculation")
		if floor_id == 1:
			_check(data.code.count("\n") == 0, context + "expected one assignment")


func _check_revised_challenges() -> void:
	_check_snippet(11, 4, "priority = priority + 2", {"lane": 3})
	_check_snippet(16, 4, "remaining = 3", {"passes": 0, "remaining": 3})
	_check_snippet(20, 4, "stock[i] = stock[i] + 1", {"stock": [3, 5, 2], "picked": 5})
	_check_snippet(24, 3, "item > limit", {"ready": 2, "waiting": 2})
	_check_snippet(26, 4, "total = total - next_batch()", {"total": 4})
	var totals := {"first": 16, "swapped": 23, "difference": 7}
	_check_snippet(27, 4, "invoice_total(3, 2, 10)", totals)
	var stock := {"forms": 4, "folders": 3, "badges": 5}
	_check_snippet(28, 4, "found = stock[key]", {"stock": stock, "found": 3})


func _check_snippet(
	floor_id: int, challenge_id: int, expression: String, expected: Dictionary
) -> void:
	for language in LANGUAGES:
		var data := Loader.load_challenge(floor_id, challenge_id, language)
		var context := "Floor %d C%d (%s): " % [floor_id, challenge_id, language]
		_check(expression in data.get("code", ""), context + "missing " + expression)
		_check(data.get("expected") == expected, context + "wrong answer")


func _check_boundaries() -> void:
	for level in [0, -1, 121]:
		_check(Loader.load_level(level, "python").is_empty(), "Invalid level")
	for pair in [[0, 1], [31, 1], [1, 0], [1, 5]]:
		_check(Loader.load_challenge(pair[0], pair[1], "python").is_empty(), "Invalid IDs")
	_check(Loader.load_level(1, "unknown").is_empty(), "Unsupported language")


func _check_examples() -> void:
	var ts := Loader.load_level(1, "typescript")
	_check(ts.get("code") == "let guests: number = 0;", "Guest Area TypeScript")
	var first := Loader.load_level(1, "python")
	_check(first.get("code") == "guests = 0", "Guest Area Python")
	var js := Loader.load_level(1, "javascript_typescript")
	_check(js.get("code") == "let guests = 0;", "Guest Area JS")
	var update := Loader.load_level(77, "python")
	if not update.is_empty():
		update.expected.stock[1] = -1
		var fresh := Loader.load_level(77, "python")
		_check(fresh.expected.stock == [2, 5, 1], "Answer mutation leaked into cached data")


func _check_pip_lines() -> void:
	for floor_number in [1, 4, 5]:
		_check_floor_pip_lines(floor_number)
	var later := Loader.load_challenge(2, 1, "python")
	_check(String(later.get("pip_right", "")).is_empty(), "floors without lines stay empty")


func _check_floor_pip_lines(floor_number: int) -> void:
	for challenge_id in range(1, 5):
		var data := Loader.load_challenge(floor_number, challenge_id, "python")
		var context := "Floor %d C%d: " % [floor_number, challenge_id]
		for key in ["pip_request", "pip_right", "pip_wrong"]:
			_check(not String(data.get(key, "")).is_empty(), context + "missing " + key)
		var explains := String(data.get("mode", "")).contains("Explain")
		_check(
			explains != String(data.get("explain_question", "")).is_empty(),
			context + "an Explain question belongs on Explain challenges only"
		)
		_check(not String(data.get("ending", "")).is_empty(), context + "missing the floor ending")
		_check(
			String(data.get("instruction", "")).contains("press Enter"),
			context + "steps must say to press Enter"
		)
