extends SceneTree

## Headless unit tests for TraceExecutionRunner covering BLS-31 criteria:
## - Code tracing validation & visualization (match vs mismatch)
## - Active code line highlighting
## - Variable value updates & stored data updates
## - Unchanged object states remain untouched
## - Step-by-step synchronization with Pip actions

const VISUAL_STATE := ObjectStateSnapshot.VisualState

var _failures: Array[String] = []


func _initialize() -> void:
	_test_matching_trace_updates_variables_storage_and_preserves_unaffected()
	_test_mismatched_player_action_flags_error_and_first_mismatch()
	_test_active_line_highlighting_tracks_each_step_and_clears_on_finish()

	if _failures.is_empty():
		print("TraceExecutionRunner tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_matching_trace_updates_variables_storage_and_preserves_unaffected() -> void:
	var visualizer := ObjectStateVisualizer.new()
	visualizer.register_object(&"numeric_counter", "Guest Counter", &"variable", 0, "guests = 0")
	visualizer.register_object(&"badge_tray", "Badge Tray", &"storage", [], "Tray: []")
	visualizer.register_object(&"visitor_chair", "Visitor Chair", &"object", "empty", "empty")

	var runner := TraceExecutionRunner.new(visualizer)
	var steps: Array[TraceExecutionStep] = [
		TraceExecutionStep.new(
			0, 2, &"numeric_counter", 3, "guests = 3", VISUAL_STATE.WRITING, "Set guests = 3"
		),
		TraceExecutionStep.new(
			1,
			4,
			&"badge_tray",
			["B1", "B2"],
			"Tray: [B1, B2]",
			VISUAL_STATE.CHANGED,
			"Store badges"
		),
	]
	var player_actions := {
		0: 3,
		1: ["B1", "B2"],
	}

	var pip_events: Array[StringName] = []
	runner.pip_action_requested.connect(
		func(step: TraceExecutionStep, is_match: bool) -> void:
			if is_match:
				pip_events.append(step.object_id)
	)

	runner.configure_trace(steps, player_actions)
	_expect(runner.start_run(), "start_run must succeed")

	var res_0 := runner.advance_step()
	_expect(res_0["is_match"], "step 0 must match player variable value")
	_expect(
		visualizer.get_state_snapshot(&"numeric_counter").state_value == 3,
		"variable object must update to 3"
	)
	_expect(
		visualizer.get_state_snapshot(&"badge_tray").visual_state == VISUAL_STATE.IDLE,
		"unaffected storage object must remain IDLE during step 0"
	)
	_expect(
		visualizer.get_state_snapshot(&"visitor_chair").visual_state == VISUAL_STATE.IDLE,
		"unaffected chair must remain IDLE during step 0"
	)

	var res_1 := runner.advance_step()
	_expect(res_1["is_match"], "step 1 must match player stored data")
	_expect(
		visualizer.get_state_snapshot(&"badge_tray").state_label == "Tray: [B1, B2]",
		"storage object must display updated data"
	)
	_expect(
		visualizer.get_state_snapshot(&"visitor_chair").state_value == "empty",
		"unaffected object must keep its original value"
	)
	_expect(
		not visualizer.get_state_snapshot(&"visitor_chair").has_changed,
		"unaffected object must not report has_changed"
	)
	_expect(
		pip_events == [&"numeric_counter", &"badge_tray"],
		"Pip must receive synchronized actions in execution order"
	)
	_expect(runner.get_all_matched(), "all_matched must be true when every step matches")
	_expect(
		runner.get_first_mismatch_step() == TraceExecutionRunner.NO_MISMATCH,
		"first_mismatch_step must stay NO_MISMATCH"
	)


func _test_mismatched_player_action_flags_error_and_first_mismatch() -> void:
	var visualizer := ObjectStateVisualizer.new()
	visualizer.register_object(&"numeric_counter", "Guest Counter", &"variable", 0, "guests = 0")

	var runner := TraceExecutionRunner.new(visualizer)
	var steps: Array[TraceExecutionStep] = [
		TraceExecutionStep.new(
			0, 3, &"numeric_counter", 5, "guests = 5", VISUAL_STATE.WRITING, "Set guests = 5"
		),
	]
	runner.configure_trace(steps, {0: 2})

	var all_ok := runner.run_all_steps()
	_expect(not all_ok, "run_all_steps must return false on mismatch")
	_expect(runner.get_first_mismatch_step() == 0, "first_mismatch_step must record step 0")
	var snap := visualizer.get_state_snapshot(&"numeric_counter")
	_expect(snap.visual_state == VISUAL_STATE.ERROR, "mismatched object must enter ERROR state")
	_expect(snap.state_label.contains("Got 2"), "mismatch label must show player's value")


func _test_active_line_highlighting_tracks_each_step_and_clears_on_finish() -> void:
	var visualizer := ObjectStateVisualizer.new()
	visualizer.register_object(&"numeric_counter", "Guest Counter", &"variable", 0)

	var runner := TraceExecutionRunner.new(visualizer)
	var steps: Array[TraceExecutionStep] = [
		TraceExecutionStep.new(0, 2, &"numeric_counter", 1, "1"),
		TraceExecutionStep.new(1, 5, &"numeric_counter", 2, "2"),
	]
	runner.configure_trace(steps)

	var lines_seen: Array[int] = []
	runner.active_line_changed.connect(
		func(line_number: int, _step_index: int) -> void: lines_seen.append(line_number)
	)

	runner.run_all_steps()
	_expect(
		lines_seen == [2, 5, 0],
		"active_line_changed must highlight lines 2, 5 and clear to 0 on completion"
	)

	var viewer := CodeSnippetViewer.new()
	viewer.highlight_active_line(5)
	_expect(viewer.get_highlighted_line() == 5, "viewer must store active highlighted line")
	viewer.clear_active_line_highlight()
	_expect(viewer.get_highlighted_line() == 0, "viewer must clear highlighted line to 0")
	viewer.free()
