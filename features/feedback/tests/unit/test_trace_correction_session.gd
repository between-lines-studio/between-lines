extends SceneTree

## Headless unit tests for TraceCorrectionSession and TraceCorrectionSnapshot.

const CORRECTION_STATUS := TraceCorrectionSnapshot.CorrectionStatus

var _failures: Array[String] = []


class FakeFeedbackAdapter:
	extends RefCounted

	var snapshots_received: Array[TraceCorrectionSnapshot] = []

	func apply_correction_snapshot(snapshot: TraceCorrectionSnapshot) -> void:
		snapshots_received.append(snapshot)


class CustomTraceValidator:
	extends RefCounted

	var forced_error_index: int = -1

	func find_first_error_step(
		_actual_steps: Array[ExecutionReplayStep], _predictions: Dictionary
	) -> int:
		return forced_error_index


func _initialize() -> void:
	_test_start_session_and_initial_error_detection()
	_test_partial_and_full_trace_correction()
	_test_revert_and_reset_corrections()
	_test_custom_bls44_validator_seam()
	_test_feedback_adapter_late_sync_and_unbind()

	if _failures.is_empty():
		print("TraceCorrectionSession tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _build_actual_steps() -> Array[ExecutionReplayStep]:
	return [
		ExecutionReplayStep.new(0, 1, &"x_stand", {&"x_stand": 2}, "x = 2", 2),
		ExecutionReplayStep.new(1, 2, &"x_stand", {&"x_stand": 5}, "x = x + 3", 5),
		ExecutionReplayStep.new(
			2, 3, &"gate_flag", {&"x_stand": 5, &"gate_flag": true}, "open", true
		),
	]


func _test_start_session_and_initial_error_detection() -> void:
	var session := TraceCorrectionSession.new()
	var empty_steps: Array[ExecutionReplayStep] = []
	_expect(not session.start_session(empty_steps, {}), "empty steps must be rejected")
	_expect(
		not session.start_session(_build_actual_steps(), {}, RefCounted.new()),
		"validator missing find_first_error_step must be rejected"
	)

	var predictions := {0: 2, 1: 4, 2: false}
	_expect(session.start_session(_build_actual_steps(), predictions), "valid session must start")
	_expect(session.get_first_error_step_index() == 1, "first error must be step 1")
	_expect(not session.is_resolved(), "session with mismatches must not be resolved")

	var snapshot := session.get_current_snapshot()
	_expect(
		snapshot.correction_status == CORRECTION_STATUS.NEEDS_CORRECTION,
		"initial status must be NEEDS_CORRECTION"
	)
	_expect(snapshot.first_error_object_id == &"x_stand", "error object must be x_stand")
	_expect(snapshot.expected_value == 5 and snapshot.predicted_value == 4, "values must match")


func _test_partial_and_full_trace_correction() -> void:
	var session := TraceCorrectionSession.new()
	session.start_session(_build_actual_steps(), {0: 2, 1: 4, 2: false})

	var resolved_events: Array[TraceCorrectionSnapshot] = []
	session.trace_resolved.connect(
		func(s: TraceCorrectionSnapshot) -> void: resolved_events.append(s)
	)

	var wrong_attempt := session.submit_step_correction(1, 6)
	_expect(wrong_attempt.first_error_step_index == 1, "wrong correction keeps error at step 1")
	_expect(wrong_attempt.attempt_count == 1, "attempt_count must increment")

	var partial := session.submit_step_correction(1, 5)
	_expect(
		partial.correction_status == CORRECTION_STATUS.PARTIALLY_CORRECTED,
		"fixing first error while later error remains must be PARTIALLY_CORRECTED"
	)
	_expect(partial.first_error_step_index == 2, "next error must advance to step 2")
	_expect(resolved_events.is_empty(), "trace_resolved must not emit while step 2 is wrong")

	var solved := session.submit_step_correction(2, true)
	_expect(solved.is_resolved(), "fixing all mismatches must resolve session")
	_expect(
		solved.correction_status == CORRECTION_STATUS.RESOLVED, "resolved status must be RESOLVED"
	)
	_expect(solved.attempt_count == 3, "attempt_count must record all 3 submissions")
	_expect(resolved_events.size() == 1, "trace_resolved must emit once when solved")


func _test_revert_and_reset_corrections() -> void:
	var session := TraceCorrectionSession.new()
	session.start_session(_build_actual_steps(), {0: 2, 1: 4, 2: true})

	session.submit_step_correction(1, 5)
	_expect(session.is_resolved(), "session must be resolved after fixing step 1")

	var reverted := session.revert_step_correction(1)
	_expect(not reverted.is_resolved(), "reverting step 1 must restore mismatch")
	_expect(reverted.first_error_step_index == 1, "first error must return to step 1")
	_expect(session.get_predicted_value(1) == 4, "predicted value must revert to initial 4")

	session.submit_step_correction(1, 5)
	var reset_snapshot := session.reset_corrections()
	_expect(not reset_snapshot.is_resolved(), "reset_corrections must restore initial state")
	_expect(
		reset_snapshot.get_corrections_applied_copy().is_empty(),
		"reset_corrections must clear applied corrections"
	)


func _test_custom_bls44_validator_seam() -> void:
	var validator := CustomTraceValidator.new()
	validator.forced_error_index = 0

	var session := TraceCorrectionSession.new()
	_expect(
		session.start_session(_build_actual_steps(), {0: 2, 1: 5, 2: true}, validator),
		"session with custom validator must start"
	)
	_expect(
		session.get_first_error_step_index() == 0,
		"custom validator result must override default comparator"
	)

	validator.forced_error_index = -1
	var resolved := session.submit_step_correction(0, 2)
	_expect(resolved.is_resolved(), "validator returning -1 must resolve session")


func _test_feedback_adapter_late_sync_and_unbind() -> void:
	var session := TraceCorrectionSession.new()
	session.start_session(_build_actual_steps(), {0: 2, 1: 4, 2: true})

	var adapter := FakeFeedbackAdapter.new()
	_expect(not session.bind_feedback_adapter(&"", adapter), "empty adapter_id must be rejected")
	_expect(
		not session.bind_feedback_adapter(&"hud", RefCounted.new()),
		"adapter missing apply_correction_snapshot must be rejected"
	)
	_expect(session.bind_feedback_adapter(&"hud", adapter), "valid feedback adapter must bind")
	_expect(
		(
			adapter.snapshots_received.size() == 1
			and adapter.snapshots_received[0].first_error_step_index == 1
		),
		"late-bound feedback adapter must immediately receive current snapshot"
	)

	session.submit_step_correction(1, 5)
	_expect(
		adapter.snapshots_received.size() == 2 and adapter.snapshots_received[1].is_resolved(),
		"feedback adapter must receive updated snapshot on correction"
	)

	session.unbind_feedback_adapter(&"hud")
	session.reset_corrections()
	_expect(adapter.snapshots_received.size() == 2, "unbound adapter must stop receiving updates")
