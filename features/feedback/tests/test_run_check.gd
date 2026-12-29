extends SceneTree

## Usage: godot --headless --path . -s res://features/feedback/tests/test_run_check.gd

const EXPECTED := {"boxes": 3, "forms_per_box": 4, "total": 12}

var _failures: Array[String] = []


func _initialize() -> void:
	_test_matching_room_passes()
	_test_wrong_value_is_reported()
	_test_missing_variable_is_wrong()
	_test_wrong_type_is_wrong()
	_test_empty_expected_never_passes()
	if _failures.is_empty():
		print("RunCheck tests: PASS")
		quit(0)
		return
	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_matching_room_passes() -> void:
	var result := RunCheck.compare(EXPECTED, {"boxes": 3, "forms_per_box": 4, "total": 12, "x": 9})
	_expect(bool(result["passed"]), "a matching room must pass, extra variables ignored")
	_expect((result["wrong"] as Array).is_empty(), "a pass lists nothing wrong")


func _test_wrong_value_is_reported() -> void:
	var result := RunCheck.compare(EXPECTED, {"boxes": 3, "forms_per_box": 4, "total": 7})
	var wrong := result["wrong"] as Array
	_expect(not bool(result["passed"]), "a wrong total must fail")
	_expect(wrong == [{"variable": "total", "expected": 12, "actual": 7}], "only total is wrong")


func _test_missing_variable_is_wrong() -> void:
	var result := RunCheck.compare(EXPECTED, {"boxes": 3, "total": 12})
	var wrong := result["wrong"] as Array
	_expect(not bool(result["passed"]), "a missing variable must fail")
	_expect(
		wrong == [{"variable": "forms_per_box", "expected": 4, "actual": null}],
		"a missing variable is wrong with actual null"
	)
	_expect(
		(RunCheck.compare(EXPECTED, {})["wrong"] as Array).size() == 3,
		"an untouched room gets every variable wrong"
	)


func _test_wrong_type_is_wrong() -> void:
	var result := RunCheck.compare({"open": true}, {"open": 1})
	_expect(not bool(result["passed"]), "1 is not true")


func _test_empty_expected_never_passes() -> void:
	_expect(not bool(RunCheck.compare({}, {"boxes": 3})["passed"]), "no expected values, no pass")
