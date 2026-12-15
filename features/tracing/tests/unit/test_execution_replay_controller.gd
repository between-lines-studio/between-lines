extends SceneTree

## Headless unit tests for ExecutionReplayController and ExecutionReplayStep.

const REPLAY_STATUS := ExecutionReplayController.ReplayStatus

var _failures: Array[String] = []


class FakeReplayVisualAdapter:
	extends RefCounted

	var steps_received: Array[ExecutionReplayStep] = []

	func apply_replay_step(step: ExecutionReplayStep) -> void:
		steps_received.append(step)


func _initialize() -> void:
	_test_load_validation_and_step_immutability()
	_test_step_navigation_and_bounds()
	_test_pause_at_first_error_and_resume_to_completion()
	_test_auto_playback_cadence()
	_test_dynamic_visual_adapter_late_sync_and_unbind()

	if _failures.is_empty():
		print("ExecutionReplayController tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _build_sample_steps() -> Array[ExecutionReplayStep]:
	return [
		ExecutionReplayStep.new(
			0, 1, &"counter_stand", {&"counter_stand": 1}, "Set counter = 1", 1, 1, false
		),
		ExecutionReplayStep.new(
			1,
			2,
			&"counter_stand",
			{&"counter_stand": 2, &"gate_alpha": false},
			"Increment counter = 2",
			2,
			3,
			true
		),
		ExecutionReplayStep.new(
			2,
			3,
			&"gate_alpha",
			{&"counter_stand": 2, &"gate_alpha": true},
			"Open gate_alpha",
			true,
			true,
			false
		),
	]


func _test_load_validation_and_step_immutability() -> void:
	var controller := ExecutionReplayController.new()
	var empty_steps: Array[ExecutionReplayStep] = []
	_expect(not controller.load_trace(empty_steps), "empty trace must be rejected")

	var raw_states := {&"counter_stand": 10}
	var step := ExecutionReplayStep.new(0, 1, &"counter_stand", raw_states, "Init", 10, 10, false)
	raw_states[&"counter_stand"] = 99
	_expect(
		step.get_object_state(&"counter_stand") == 10,
		"step must defensively copy object_states dictionary"
	)

	var steps := _build_sample_steps()
	_expect(
		not controller.load_trace(steps, 99),
		"out-of-bounds first_error_step_index must be rejected"
	)

	var loaded_events: Array[Dictionary] = []
	controller.replay_loaded.connect(
		func(count: int, error_index: int) -> void:
			loaded_events.append({"count": count, "error_index": error_index})
	)

	_expect(controller.load_trace(steps, 1), "valid trace must load")
	_expect(controller.get_step_count() == 3, "step count must be 3")
	_expect(controller.get_first_error_step_index() == 1, "first error index must be 1")
	_expect(controller.get_replay_status() == REPLAY_STATUS.IDLE, "status after load must be IDLE")
	_expect(loaded_events.size() == 1, "replay_loaded must emit once")


func _test_step_navigation_and_bounds() -> void:
	var controller := ExecutionReplayController.new()
	controller.load_trace(_build_sample_steps(), -1)

	_expect(controller.start_replay(false, false), "start_replay must succeed")
	_expect(controller.get_current_step_index() == 0, "replay must start at step 0")
	_expect(controller.get_replay_status() == REPLAY_STATUS.PAUSED, "manual replay starts PAUSED")

	var step_1 := controller.step_forward()
	_expect(step_1 != null and step_1.step_index == 1, "step_forward must move to step 1")

	var step_0 := controller.step_backward()
	_expect(step_0 != null and step_0.step_index == 0, "step_backward must move back to step 0")

	var jumped := controller.jump_to_step(2)
	_expect(jumped != null and jumped.step_index == 2, "jump_to_step(2) must move to final step")
	_expect(
		controller.get_replay_status() == REPLAY_STATUS.COMPLETED,
		"reaching final step must transition to COMPLETED"
	)
	_expect(controller.jump_to_step(10) == null, "out-of-range jump must return null")

	controller.stop_replay()
	_expect(controller.get_current_step_index() == -1, "stop_replay must reset step cursor")
	_expect(controller.get_replay_status() == REPLAY_STATUS.IDLE, "stop_replay must set IDLE")


func _test_pause_at_first_error_and_resume_to_completion() -> void:
	var controller := ExecutionReplayController.new()
	controller.load_trace(_build_sample_steps(), 1)

	var error_steps: Array[int] = []
	var completed_steps: Array[int] = []
	controller.replay_error_reached.connect(
		func(step: ExecutionReplayStep) -> void: error_steps.append(step.step_index)
	)
	controller.replay_completed.connect(
		func(step: ExecutionReplayStep) -> void: completed_steps.append(step.step_index)
	)

	controller.start_replay(true, true)
	_expect(controller.get_replay_status() == REPLAY_STATUS.PLAYING, "step 0 must be PLAYING")

	controller.step_forward()
	_expect(
		controller.get_replay_status() == REPLAY_STATUS.AT_ERROR,
		"reaching first error step must pause in AT_ERROR"
	)
	_expect(error_steps == [1], "replay_error_reached must emit for step 1")

	_expect(controller.resume_replay(), "resume_replay from AT_ERROR must succeed")
	_expect(controller.get_replay_status() == REPLAY_STATUS.PLAYING, "resumed replay is PLAYING")

	controller.step_forward()
	_expect(
		controller.get_replay_status() == REPLAY_STATUS.COMPLETED,
		"final step after resume must transition to COMPLETED"
	)
	_expect(completed_steps == [2], "replay_completed must emit for step 2")


func _test_auto_playback_cadence() -> void:
	var controller := ExecutionReplayController.new()
	controller.load_trace(_build_sample_steps(), -1)
	_expect(
		not controller.set_step_interval_seconds(0.01), "interval below minimum must be rejected"
	)
	_expect(controller.set_step_interval_seconds(0.5), "valid interval must be accepted")

	controller.start_replay(true, false)
	controller.advance_playback(0.25)
	_expect(controller.get_current_step_index() == 0, "partial interval must stay on step 0")

	controller.advance_playback(0.25)
	_expect(controller.get_current_step_index() == 1, "reaching 0.5s must advance to step 1")

	controller.pause_replay()
	controller.advance_playback(1.0)
	_expect(controller.get_current_step_index() == 1, "paused replay must not advance")

	controller.resume_replay()
	controller.advance_playback(0.6)
	_expect(controller.get_current_step_index() == 2, "resumed playback must advance to step 2")
	_expect(
		controller.get_replay_status() == REPLAY_STATUS.COMPLETED,
		"auto playback must finish in COMPLETED"
	)


func _test_dynamic_visual_adapter_late_sync_and_unbind() -> void:
	var controller := ExecutionReplayController.new()
	controller.load_trace(_build_sample_steps(), -1)
	controller.start_replay(false, false)
	controller.step_forward()

	var adapter := FakeReplayVisualAdapter.new()
	_expect(not controller.bind_visual_adapter(&"", adapter), "empty adapter_id must be rejected")
	_expect(
		not controller.bind_visual_adapter(&"bad", RefCounted.new()),
		"adapter missing apply_replay_step must be rejected"
	)
	_expect(controller.bind_visual_adapter(&"pip_view", adapter), "valid visual adapter must bind")
	_expect(
		adapter.steps_received.size() == 1 and adapter.steps_received[0].step_index == 1,
		"late-bound adapter must receive active step immediately"
	)

	controller.step_forward()
	_expect(
		adapter.steps_received.size() == 2 and adapter.steps_received[1].step_index == 2,
		"adapter must receive subsequent step transitions"
	)

	controller.unbind_visual_adapter(&"pip_view")
	controller.step_backward()
	_expect(adapter.steps_received.size() == 2, "unbound adapter must stop receiving steps")
