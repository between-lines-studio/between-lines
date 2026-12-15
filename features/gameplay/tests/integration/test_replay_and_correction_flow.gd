extends SceneTree

## Headless integration test covering the end-to-end BLS-45 workflow:
## mismatched trace -> step-by-step replay pauses at first error -> 3D slot
## reflects live object state -> player corrects trace -> replay completes cleanly.

const REPLAY_STATUS := ExecutionReplayController.ReplayStatus

var _failures: Array[String] = []


func _initialize() -> void:
	_test_replay_pause_correct_and_clean_replay_flow()

	if _failures.is_empty():
		print("Replay and Correction integration tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_replay_pause_correct_and_clean_replay_flow() -> void:
	var actual_steps: Array[ExecutionReplayStep] = [
		ExecutionReplayStep.new(
			0, 1, &"token_counter", {&"token_counter": 1, &"exit_gate": false}, "tokens = 1", 1
		),
		ExecutionReplayStep.new(
			1, 2, &"token_counter", {&"token_counter": 3, &"exit_gate": false}, "tokens += 2", 3
		),
		ExecutionReplayStep.new(
			2, 3, &"exit_gate", {&"token_counter": 3, &"exit_gate": true}, "open exit_gate", true
		),
	]
	var initial_predictions := {0: 1, 1: 2, 2: true}

	var session := TraceCorrectionSession.new()
	_expect(session.start_session(actual_steps, initial_predictions), "session must start")
	_expect(session.get_first_error_step_index() == 1, "mismatch must be detected at step 1")

	var controller := ExecutionReplayController.new()
	var counter_slot := ExecutionReplaySlot.new()
	counter_slot.object_id = &"token_counter"
	var gate_slot := ExecutionReplaySlot.new()
	gate_slot.object_id = &"exit_gate"

	_expect(counter_slot.bind_to_controller(controller), "counter_slot must bind")
	_expect(gate_slot.bind_to_controller(controller), "gate_slot must bind")

	# 1. Replay mismatched trace and verify automatic pause at first error.
	_expect(
		controller.load_trace(session.build_replay_steps(), session.get_first_error_step_index()),
		"replay must load session steps"
	)
	controller.start_replay(true, true)
	_expect(counter_slot.get_last_object_state() == 1, "step 0 must show tokens = 1")
	_expect(counter_slot.is_active_in_last_step(), "counter_slot must be active on step 0")

	controller.step_forward()
	_expect(
		controller.get_replay_status() == REPLAY_STATUS.AT_ERROR,
		"replay must pause in AT_ERROR at step 1"
	)
	_expect(counter_slot.get_last_object_state() == 3, "step 1 must show actual tokens = 3")
	_expect(controller.get_current_step().is_error_step, "step 1 must be marked as error step")

	# 2. Player submits correction for step 1 and resolves the trace.
	var resolved_snapshot := session.submit_step_correction(1, 3)
	_expect(resolved_snapshot.is_resolved(), "correcting step 1 must resolve trace")

	# 3. Reload corrected trace into replay controller and verify clean completion.
	controller.load_trace(session.build_replay_steps(), session.get_first_error_step_index())
	controller.set_step_interval_seconds(0.25)
	controller.start_replay(true, true)
	controller.advance_playback(0.6)

	_expect(
		controller.get_replay_status() == REPLAY_STATUS.COMPLETED,
		"corrected replay must complete without pausing on errors"
	)
	_expect(gate_slot.get_last_object_state() == true, "final step must open exit_gate")
	_expect(gate_slot.is_active_in_last_step(), "gate_slot must be active on final step")

	counter_slot.free()
	gate_slot.free()
