extends SceneTree

## Headless unit tests for PuzzlePredictionBuilder bridging CodeSnippet / FloorConfig
## into PredictionTarget arrays.

const FLOOR_01_PATH := "res://features/puzzles/resources/puzzles/floors/floor_01_variables.tres"

var _failures: Array[String] = []


func _initialize() -> void:
	_test_build_from_null_and_empty_variable()
	_test_build_from_floor_01_resource_with_bindings_and_filter()
	_test_session_integration_with_built_targets()
	_test_build_from_assignment_lines()
	_test_expression_lines_use_earlier_values()

	if _failures.is_empty():
		print("PuzzlePredictionBuilder tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_build_from_null_and_empty_variable() -> void:
	_expect(
		PuzzlePredictionBuilder.build_target_from_variable(null) == null,
		"null variable must return null target"
	)
	var empty_var := CodeVariable.new()
	empty_var.name = "   "
	_expect(
		PuzzlePredictionBuilder.build_target_from_variable(empty_var) == null,
		"blank variable name must return null target"
	)
	_expect(
		PuzzlePredictionBuilder.build_targets_from_snippet(null).is_empty(),
		"null snippet must return empty target list"
	)


func _test_build_from_floor_01_resource_with_bindings_and_filter() -> void:
	var floor_01 := ResourceLoader.load(FLOOR_01_PATH) as FloorConfig
	_expect(floor_01 != null, "floor_01_variables.tres must load as FloorConfig")
	if floor_01 == null:
		return

	var all_targets := PuzzlePredictionBuilder.build_targets_from_snippet(floor_01)
	_expect(all_targets.size() == 4, "floor_01 must produce 4 targets for its 4 variables")

	var filtered_targets := PuzzlePredictionBuilder.build_targets_from_snippet(
		floor_01, {"total_score": &"stand_total_score"}, ["total_score"]
	)
	_expect(filtered_targets.size() == 1, "filtered list must contain only total_score")
	if filtered_targets.is_empty():
		return

	var target := filtered_targets[0]
	_expect(target.target_id == &"total_score", "target_id must match variable name")
	_expect(target.object_id == &"stand_total_score", "object_id must reflect object_bindings")
	_expect(target.line_number == 5, "line_number must match CodeVariable.line")
	_expect(target.value_type_hint == "int", "value_type_hint must match CodeVariable.type_hint")
	_expect(
		target.target_kind == PredictionTarget.TargetKind.VARIABLE_VALUE,
		"target_kind must be VARIABLE_VALUE"
	)


func _test_session_integration_with_built_targets() -> void:
	var floor_01 := ResourceLoader.load(FLOOR_01_PATH) as FloorConfig
	if floor_01 == null:
		return

	var targets := PuzzlePredictionBuilder.build_targets_from_snippet(
		floor_01, {&"total_score": &"stand_total_score"}, ["total_score"]
	)
	var session := OutcomePredictionSession.new()
	_expect(
		session.begin_session(&"floor_01_variables", targets),
		"session must accept targets built from FloorConfig"
	)
	_expect(
		session.record_prediction_by_object(&"stand_total_score", 5),
		"recording via bound object_id must succeed"
	)
	var submission := session.submit_prediction()
	_expect(
		submission != null and submission.to_value_map().get(&"total_score") == 5,
		"submission must capture total_score = 5"
	)


func _test_build_from_assignment_lines() -> void:
	var code := "# Floor 1\nguests = 0\nlet badges: int = 2;\nvisitors = 1\n"
	var key_map := {
		&"guests": &"guest_tray",
		&"badges": &"badge_tray",
		&"visitors": &"visitor_tray",
	}
	var labels := {
		&"guest_tray": "Guest Tray",
		&"badge_tray": "Badge Tray",
		&"visitor_tray": "Visitor Tray",
	}

	var built := PuzzlePredictionBuilder.build_from_assignment_lines(code, key_map, labels)
	var targets: Array[PredictionTarget] = built["targets"]
	var steps: Array[TraceExecutionStep] = built["steps"]

	_expect(targets.size() == 3, "must build 3 targets for guests, badges, visitors")
	_expect(steps.size() == 3, "must build 3 expected trace steps")
	if steps.size() == 3:
		_expect(
			steps[1].object_id == &"badge_tray" and steps[1].expected_value == 2,
			"badges = 2 must bind to badge_tray with expected int 2"
		)
		_expect(
			targets[1].target_label == "Badge Tray" and targets[1].value_type_hint == "int",
			"badge target must preserve label and int hint"
		)


func _test_expression_lines_use_earlier_values() -> void:
	var code := "pen_boxes = 2\nstaple_boxes = 3\nboxes_delivered = pen_boxes + staple_boxes"
	code += '\ncopy = pen_boxes\nlabel = "pens"'
	var built := (
		PuzzlePredictionBuilder
		. build_from_assignment_lines(
			code,
			{
				&"pen_boxes": &"pen_tray",
				&"boxes_delivered": &"box_tray",
				&"copy": &"copy_counter",
				&"label": &"sign",
			}
		)
	)
	var values: Array = []
	for step: TraceExecutionStep in built["steps"]:
		values.append(step.expected_value)
	_expect(values == [2, 5, 2, "pens"], "expressions must use earlier lines: %s" % [values])
	var unknown := PuzzlePredictionBuilder.build_from_assignment_lines(
		"total = missing + 1", {&"total": &"total_tray"}
	)
	_expect(
		(unknown["steps"] as Array).size() == 1,
		"a line using an unknown name must still become a step"
	)
