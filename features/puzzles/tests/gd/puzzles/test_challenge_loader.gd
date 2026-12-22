extends SceneTree
## Run from the project root with Godot --headless --script followed by this file.

const Loader = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")
const DEBUG_LEVELS := [32, 68, 100, 120]

var _failures := 0


func _initialize() -> void:
	for level in range(1, 121):
		_check_level(level)
	_check_boundaries()
	_check_examples()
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
	for language in ["python", "javascript", "typescript"]:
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
		var debug := level in DEBUG_LEVELS
		_check(data.mode.contains("Debug") == debug, context + "mode")
		_check(data.before_fix.is_empty() != debug, context + "before fix")
		_check(data.correction.is_empty() != debug, context + "correction")
		if floor_id == 1:
			_check(data.code.count("\n") == 0, context + "expected one assignment")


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
	var capstone := Loader.load_level(100, "python")
	_check(capstone.get("before_fix") == {"cleared": 0}, "B1 initial result")
	_check(capstone.get("expected") == {"cleared": 2}, "B1 corrected result")
	var update := Loader.load_level(77, "python")
	if not update.is_empty():
		update.expected.stock[1] = -1
		var fresh := Loader.load_level(77, "python")
		_check(fresh.expected.stock == [2, 5, 1], "Answer mutation leaked into cached data")
