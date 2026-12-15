extends SceneTree

## Headless unit tests for ExecutionReplaySlot Node3D adapter.

var _failures: Array[String] = []


func _initialize() -> void:
	_test_slot_binds_filters_state_and_tracks_active_object()
	_test_slot_late_sync_and_unbind_on_exit_tree()

	if _failures.is_empty():
		print("ExecutionReplaySlot tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _build_steps() -> Array[ExecutionReplayStep]:
	return [
		ExecutionReplayStep.new(
			0, 1, &"counter_stand", {&"counter_stand": 1, &"gate_alpha": false}, "Step 0", 1, 1
		),
		ExecutionReplayStep.new(
			1, 2, &"gate_alpha", {&"counter_stand": 1, &"gate_alpha": true}, "Step 1", true, true
		),
	]


func _test_slot_binds_filters_state_and_tracks_active_object() -> void:
	var controller := ExecutionReplayController.new()
	controller.load_trace(_build_steps(), -1)

	var slot := ExecutionReplaySlot.new()
	_expect(not slot.bind_to_controller(controller), "slot without object_id must fail to bind")

	slot.object_id = &"gate_alpha"
	var updates: Array[Dictionary] = []
	slot.replay_step_visual_updated.connect(
		func(step: ExecutionReplayStep, state: Variant, is_active: bool) -> void:
			updates.append({"step": step.step_index, "state": state, "active": is_active})
	)

	_expect(slot.bind_to_controller(controller), "slot with object_id must bind")
	controller.start_replay(false, false)
	_expect(updates.size() == 1, "slot must receive initial replay step")
	_expect(updates[0]["state"] == false, "slot must extract its own object state")
	_expect(not updates[0]["active"], "gate_alpha is not active on step 0")

	controller.step_forward()
	_expect(updates.size() == 2, "slot must receive step 1")
	_expect(slot.get_last_object_state() == true, "slot state must update to true")
	_expect(slot.is_active_in_last_step(), "gate_alpha must be active on step 1")

	slot.free()


func _test_slot_late_sync_and_unbind_on_exit_tree() -> void:
	var controller := ExecutionReplayController.new()
	controller.load_trace(_build_steps(), -1)
	controller.start_replay(false, false)
	controller.step_forward()

	var slot := ExecutionReplaySlot.new()
	slot.object_id = &"counter_stand"

	var received_steps: Array[int] = []
	slot.replay_step_visual_updated.connect(
		func(step: ExecutionReplayStep, _state: Variant, _is_active: bool) -> void:
			received_steps.append(step.step_index)
	)

	_expect(slot.bind_to_controller(controller), "late-bound slot must bind")
	_expect(received_steps.size() == 1, "late-bound slot must receive active step immediately")
	_expect(slot.get_last_object_state() == 1, "late-bound slot must sync counter_stand state")

	slot._exit_tree()
	controller.step_backward()
	_expect(received_steps.size() == 1, "_exit_tree must unbind slot from controller")

	slot.free()
