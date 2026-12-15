extends SceneTree

## Headless unit tests for TraceFeedbackObjectSlot dynamic 3D adapter.

const FEEDBACK_TONE := TraceFeedbackSnapshot.FeedbackTone

var _failures: Array[String] = []


func _initialize() -> void:
	_test_slot_binds_without_3d_mesh_and_receives_flagged_state()
	_test_slot_late_binds_to_active_error_and_clears_on_approval()
	_test_slot_unbind_stops_receiving_updates()

	if _failures.is_empty():
		print("TraceFeedbackObjectSlot tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_slot_binds_without_3d_mesh_and_receives_flagged_state() -> void:
	var validator := TraceValidator.new()
	var coordinator := TraceFeedbackCoordinator.new()
	var slot := TraceFeedbackObjectSlot.new()
	slot.object_id = &"printer_station"

	var updates: Array[Dictionary] = []
	slot.feedback_visual_updated.connect(
		func(snapshot: TraceFeedbackSnapshot, is_flagged: bool) -> void:
			updates.append({"tone": snapshot.feedback_tone, "flagged": is_flagged})
	)

	_expect(slot.visual_root == null, "slot must work without a 3D mesh assigned")
	_expect(slot.bind_to_coordinator(coordinator), "slot must bind to coordinator")
	_expect(updates.size() == 1, "slot must receive initial neutral snapshot on bind")
	_expect(not slot.is_object_flagged(), "slot must not be flagged initially")

	var pred: Array[TraceStepRecord] = [
		TraceStepRecord.new(0, 1, &"c1", &"printer_station", &"output", &"deliver", {"sent": 1}),
	]
	var act: Array[TraceStepRecord] = [
		TraceStepRecord.new(0, 1, &"c1", &"printer_station", &"output", &"deliver", {"sent": 2}),
	]
	coordinator.publish_validation_result(validator.validate_trace(pred, act))

	_expect(updates.size() == 2, "slot must receive error snapshot")
	_expect(slot.is_object_flagged(), "slot must report flagged state for matching object_id")
	_expect(
		slot.get_last_feedback_snapshot().feedback_tone == FEEDBACK_TONE.ERROR,
		"slot must store latest error snapshot"
	)
	slot.free()


func _test_slot_late_binds_to_active_error_and_clears_on_approval() -> void:
	var validator := TraceValidator.new()
	var coordinator := TraceFeedbackCoordinator.new()

	var pred_err: Array[TraceStepRecord] = [
		TraceStepRecord.new(0, 1, &"c1", &"variable_board", &"variable", &"assign", {"x": 1}),
	]
	var act_err: Array[TraceStepRecord] = [
		TraceStepRecord.new(0, 1, &"c1", &"variable_board", &"variable", &"assign", {"x": 5}),
	]
	coordinator.publish_validation_result(validator.validate_trace(pred_err, act_err))

	var slot := TraceFeedbackObjectSlot.new()
	slot.object_id = &"variable_board"
	_expect(slot.bind_to_coordinator(coordinator), "late-bound slot must bind")
	_expect(slot.is_object_flagged(), "late-bound slot must immediately sync to active error")

	coordinator.publish_validation_result(validator.validate_trace(act_err, act_err))
	_expect(not slot.is_object_flagged(), "approval must clear flagged state on slot")
	_expect(
		slot.get_last_feedback_snapshot().feedback_tone == FEEDBACK_TONE.APPROVED,
		"slot must receive APPROVED snapshot"
	)
	slot.free()


func _test_slot_unbind_stops_receiving_updates() -> void:
	var validator := TraceValidator.new()
	var coordinator := TraceFeedbackCoordinator.new()
	var slot := TraceFeedbackObjectSlot.new()
	slot.object_id = &"decision_gate"
	slot.bind_to_coordinator(coordinator)
	slot.unbind_from_coordinator()

	var pred: Array[TraceStepRecord] = [
		TraceStepRecord.new(0, 1, &"c1", &"decision_gate", &"branch", &"branch_true", {}),
	]
	var act: Array[TraceStepRecord] = [
		TraceStepRecord.new(0, 1, &"c1", &"decision_gate", &"branch", &"branch_false", {}),
	]
	coordinator.publish_validation_result(validator.validate_trace(pred, act))

	_expect(not slot.is_object_flagged(), "unbound slot must not receive error updates")
	_expect(
		slot.get_last_feedback_snapshot().feedback_tone == FEEDBACK_TONE.NEUTRAL,
		"unbound slot must retain last snapshot prior to unbind"
	)
	slot.free()
