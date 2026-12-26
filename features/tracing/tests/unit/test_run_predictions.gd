extends SceneTree

## Headless unit tests for PredictionExecutionBridge:
## - Execution-before-prediction guard (blocks RUN when predictions missing)
## - Matching predictions -> shortest-path execution + background pass
## - Mismatching predictions -> background mismatch detection + revision re-run
## - Typed value parsing ("2" -> int 2, "true" -> bool true)

var _failures: Array[String] = []


func _initialize() -> void:
	_test_execution_blocked_before_prediction()
	_test_matching_prediction_runs_shortest_path_and_passes()
	_test_mismatch_detected_and_reopened_for_correction()
	_test_value_parsing()

	if _failures.is_empty():
		print("PredictionExecutionBridge tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _setup_fixture() -> Dictionary:
	var visualizer := ObjectStateVisualizer.new()
	visualizer.register_object(&"coffee_table", &"variable", "Coffee Table", "0")
	visualizer.register_object(&"badge_tray", &"storage", "Badge Tray", "0")

	var runner := TraceExecutionRunner.new(visualizer)
	var session := OutcomePredictionSession.new()
	var targets: Array[PredictionTarget] = [
		PredictionTarget.new(
			&"coffee_table",
			"Coffee Table",
			PredictionTarget.TargetKind.VARIABLE_VALUE,
			&"coffee_table",
			PredictionTarget.FINAL_STEP_INDEX,
			1,
			"int"
		),
		PredictionTarget.new(
			&"badge_tray",
			"Badge Tray",
			PredictionTarget.TargetKind.VARIABLE_VALUE,
			&"badge_tray",
			PredictionTarget.FINAL_STEP_INDEX,
			2,
			"int"
		),
	]
	session.begin_session(&"floor_01", targets)

	var expected_steps: Array[TraceExecutionStep] = [
		TraceExecutionStep.new(
			0, 1, &"coffee_table", 2, "coffee = 2", ObjectStateSnapshot.VisualState.CHANGED
		),
		TraceExecutionStep.new(
			1, 2, &"badge_tray", 4, "badges = 4", ObjectStateSnapshot.VisualState.CHANGED
		),
	]
	var positions := {
		&"coffee_table": Vector3(6.0, 0.0, 0.0),
		&"badge_tray": Vector3(1.0, 0.0, 0.0),
	}
	return {
		"visualizer": visualizer,
		"runner": runner,
		"session": session,
		"steps": expected_steps,
		"positions": positions,
	}


func _test_execution_blocked_before_prediction() -> void:
	var fix := _setup_fixture()
	var session := fix["session"] as OutcomePredictionSession
	var runner := fix["runner"] as TraceExecutionRunner

	var result := PredictionExecutionBridge.try_run_predictions(
		session, runner, fix["steps"], fix["positions"], Vector3.ZERO
	)
	_expect(not bool(result["started"]), "RUN must be blocked when no predictions are saved")
	_expect(
		String(result["reason"]) == "missing_predictions",
		"rejection reason must be missing_predictions"
	)
	_expect(not runner.is_running(), "runner must not start before predictions are submitted")
	_expect(not session.is_locked(), "session must remain unlocked in DRAFTING")


func _test_matching_prediction_runs_shortest_path_and_passes() -> void:
	var fix := _setup_fixture()
	var session := fix["session"] as OutcomePredictionSession
	var runner := fix["runner"] as TraceExecutionRunner

	session.record_prediction_by_object(&"coffee_table", 2)
	session.record_prediction_by_object(&"badge_tray", 4)

	var result := PredictionExecutionBridge.try_run_predictions(
		session, runner, fix["steps"], fix["positions"], Vector3.ZERO
	)
	_expect(bool(result["started"]), "RUN must start once all required predictions are saved")
	_expect(session.is_locked(), "session must lock after submission")

	var ordered: Array = result["ordered_steps"]
	_expect(
		ordered.size() == 2 and ordered[0].object_id == &"coffee_table",
		"Pip must preserve action order (coffee_table before badge_tray) by default"
	)

	while runner.is_running():
		runner.advance_step()
	_expect(runner.get_all_matched(), "matching predictions must pass background validation")
	_expect(
		runner.get_first_mismatch_step() == TraceExecutionRunner.NO_MISMATCH,
		"no mismatch step should be reported"
	)


func _test_mismatch_detected_and_reopened_for_correction() -> void:
	var fix := _setup_fixture()
	var session := fix["session"] as OutcomePredictionSession
	var runner := fix["runner"] as TraceExecutionRunner

	session.record_prediction_by_object(&"coffee_table", 99)
	session.record_prediction_by_object(&"badge_tray", 4)

	var first_run := PredictionExecutionBridge.try_run_predictions(
		session, runner, fix["steps"], fix["positions"], Vector3.ZERO
	)
	_expect(bool(first_run["started"]), "first run with wrong value must still execute")
	while runner.is_running():
		runner.advance_step()
	_expect(not runner.get_all_matched(), "wrong coffee_table prediction must flag mismatch")

	_expect(session.reopen_for_revision(), "session must reopen for revision after mismatch")
	session.record_prediction_by_object(&"coffee_table", 2)
	var second_run := PredictionExecutionBridge.try_run_predictions(
		session, runner, fix["steps"], fix["positions"], Vector3.ZERO
	)
	_expect(bool(second_run["started"]), "second run after fixing prediction must succeed")
	while runner.is_running():
		runner.advance_step()
	_expect(runner.get_all_matched(), "corrected prediction must pass validation")


func _test_value_parsing() -> void:
	_expect(
		PredictionExecutionBridge.parse_predicted_value(" 2 ", "int") == 2,
		"int hint must parse ' 2 ' to integer 2"
	)
	_expect(
		PredictionExecutionBridge.parse_predicted_value("true", "bool") == true,
		"bool hint must parse 'true' to bool true"
	)
	_expect(
		PredictionExecutionBridge.parse_predicted_value("3.5", "float") == 3.5,
		"float hint must parse '3.5' to float 3.5"
	)
	_expect(
		PredictionExecutionBridge.parse_predicted_value("coffee", "String") == "coffee",
		"String hint must preserve text"
	)
