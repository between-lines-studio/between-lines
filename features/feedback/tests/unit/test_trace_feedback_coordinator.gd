extends SceneTree

## Headless unit tests for TraceFeedbackSnapshot and TraceFeedbackCoordinator.

const FEEDBACK_TONE := TraceFeedbackSnapshot.FeedbackTone
const STATUS_GLYPH := TraceFeedbackSnapshot.StatusGlyph

var _failures: Array[String] = []


class FakeFeedbackAdapter:
	extends RefCounted

	var snapshots_received: Array[TraceFeedbackSnapshot] = []

	func apply_trace_feedback(snapshot: TraceFeedbackSnapshot) -> void:
		snapshots_received.append(snapshot)


func _initialize() -> void:
	_test_approved_result_publishes_accessible_feedback()
	_test_diverged_result_flags_object_and_generates_concise_copy()
	_test_dynamic_adapter_binding_late_sync_and_flag_transition()
	_test_clear_feedback_resets_flagged_object_and_global_adapters()
	_test_invalid_adapters_rejected()

	if _failures.is_empty():
		print("TraceFeedbackCoordinator tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_approved_result_publishes_accessible_feedback() -> void:
	var validator := TraceValidator.new()
	var coordinator := TraceFeedbackCoordinator.new()

	var step := TraceStepRecord.new(
		0, 1, &"card_print", &"printer_station", &"output", &"deliver", {"destination": "hr"}
	)
	var result := validator.validate_trace([step], [step])

	var published: Array[TraceFeedbackSnapshot] = []
	var flagged: Array[StringName] = []
	coordinator.feedback_published.connect(
		func(snap: TraceFeedbackSnapshot) -> void: published.append(snap)
	)
	coordinator.object_error_flagged.connect(
		func(object_id: StringName, _snap: TraceFeedbackSnapshot) -> void: flagged.append(object_id)
	)

	var snapshot := coordinator.publish_validation_result(result)
	_expect(snapshot.feedback_tone == FEEDBACK_TONE.APPROVED, "approved tone must be APPROVED")
	_expect(snapshot.status_label == "APPROVED", "approved status_label must be APPROVED")
	_expect(snapshot.status_glyph == STATUS_GLYPH.CHECKMARK, "approved glyph must be CHECKMARK")
	_expect(snapshot.flagged_object_id == &"", "approved snapshot must not flag an object")
	_expect(snapshot.can_replay, "approved run must still allow replay")
	_expect(published.size() == 1, "feedback_published must emit once")
	_expect(flagged.is_empty(), "object_error_flagged must not emit on approval")


func _test_diverged_result_flags_object_and_generates_concise_copy() -> void:
	var validator := TraceValidator.new()
	var coordinator := TraceFeedbackCoordinator.new()

	var predicted: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 2, &"card_route", &"printer_station", &"branch", &"deliver", {"destination": "hr"}
		),
	]
	var actual: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 2, &"card_route", &"printer_station", &"branch", &"deliver", {"destination": "legal"}
		),
	]
	var result := validator.validate_trace(predicted, actual)

	var flagged_events: Array[StringName] = []
	coordinator.object_error_flagged.connect(
		func(object_id: StringName, _snap: TraceFeedbackSnapshot) -> void:
			flagged_events.append(object_id)
	)

	var snapshot := coordinator.publish_validation_result(result)
	_expect(snapshot.feedback_tone == FEEDBACK_TONE.ERROR, "divergence tone must be ERROR")
	_expect(snapshot.status_label == "CHECK TRACE", "divergence label must be CHECK TRACE")
	_expect(snapshot.status_glyph == STATUS_GLYPH.WARNING, "divergence glyph must be WARNING")
	_expect(snapshot.flagged_object_id == &"printer_station", "must flag printer_station")
	_expect(snapshot.flagged_step_index == 0, "must report step index 0")
	_expect(snapshot.flagged_line_number == 2, "must report line number 2")
	_expect(snapshot.flagged_card_id == &"card_route", "must report card_route")
	_expect(snapshot.can_replay, "diverged run must permit replay")
	_expect(
		(
			snapshot.summary_message.contains("printer station")
			and snapshot.summary_message.contains("destination")
		),
		"summary message must reference affected station and differing key"
	)
	_expect(
		not snapshot.summary_message.contains("legal"),
		"summary message must not give away the exact answer value"
	)
	_expect(
		flagged_events == [&"printer_station"], "object_error_flagged must emit for flagged object"
	)
	_expect(
		coordinator.get_flagged_object_id() == &"printer_station",
		"coordinator must expose active flagged object ID"
	)


func _test_dynamic_adapter_binding_late_sync_and_flag_transition() -> void:
	var validator := TraceValidator.new()
	var coordinator := TraceFeedbackCoordinator.new()

	var global_hud := FakeFeedbackAdapter.new()
	var printer_adapter := FakeFeedbackAdapter.new()
	var board_adapter := FakeFeedbackAdapter.new()

	_expect(coordinator.bind_global_feedback_adapter(global_hud), "global adapter must bind")
	_expect(
		(
			global_hud.snapshots_received.size() == 1
			and global_hud.snapshots_received[0].feedback_tone == FEEDBACK_TONE.NEUTRAL
		),
		"global adapter must receive initial neutral snapshot on bind"
	)

	# Publish an error on printer_station before printer_adapter binds (late sync test).
	var pred_1: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 1, &"card_print", &"printer_station", &"output", &"deliver", {"sent": 1}
		),
	]
	var act_1: Array[TraceStepRecord] = [
		TraceStepRecord.new(
			0, 1, &"card_print", &"printer_station", &"output", &"deliver", {"sent": 2}
		),
	]
	coordinator.publish_validation_result(validator.validate_trace(pred_1, act_1))

	_expect(
		coordinator.bind_object_feedback_adapter(&"printer_station", printer_adapter),
		"object adapter must bind"
	)
	_expect(
		(
			printer_adapter.snapshots_received.size() == 1
			and printer_adapter.snapshots_received[0].is_flagged_for_object(&"printer_station")
		),
		"late-bound object adapter must immediately receive active error snapshot"
	)

	coordinator.bind_object_feedback_adapter(&"variable_board", board_adapter)
	_expect(
		(
			board_adapter.snapshots_received.size() == 1
			and not board_adapter.snapshots_received[0].is_flagged_for_object(&"variable_board")
		),
		"non-flagged object adapter must receive neutral snapshot on bind"
	)

	# Publish a new error on variable_board: printer_station must automatically clear.
	var pred_2: Array[TraceStepRecord] = [
		TraceStepRecord.new(0, 1, &"card_var", &"variable_board", &"variable", &"assign", {"x": 1}),
	]
	var act_2: Array[TraceStepRecord] = [
		TraceStepRecord.new(0, 1, &"card_var", &"variable_board", &"variable", &"assign", {"x": 4}),
	]
	coordinator.publish_validation_result(validator.validate_trace(pred_2, act_2))

	_expect(
		(
			printer_adapter.snapshots_received.size() == 2
			and printer_adapter.snapshots_received[1].feedback_tone == FEEDBACK_TONE.NEUTRAL
		),
		"previously flagged object must receive neutral snapshot when flag moves"
	)
	_expect(
		(
			board_adapter.snapshots_received.size() == 2
			and board_adapter.snapshots_received[1].is_flagged_for_object(&"variable_board")
		),
		"newly flagged object must receive error snapshot"
	)


func _test_clear_feedback_resets_flagged_object_and_global_adapters() -> void:
	var validator := TraceValidator.new()
	var coordinator := TraceFeedbackCoordinator.new()
	var printer_adapter := FakeFeedbackAdapter.new()
	var global_hud := FakeFeedbackAdapter.new()
	var cleared_events: Array[int] = []
	coordinator.feedback_cleared.connect(func() -> void: cleared_events.append(1))

	coordinator.bind_object_feedback_adapter(&"printer_station", printer_adapter)
	coordinator.bind_global_feedback_adapter(global_hud)

	var pred: Array[TraceStepRecord] = [
		TraceStepRecord.new(0, 1, &"c1", &"printer_station", &"output", &"deliver", {"sent": 1}),
	]
	var act: Array[TraceStepRecord] = [
		TraceStepRecord.new(0, 1, &"c1", &"printer_station", &"output", &"deliver", {"sent": 0}),
	]
	coordinator.publish_validation_result(validator.validate_trace(pred, act))

	coordinator.clear_feedback()
	_expect(cleared_events.size() == 1, "feedback_cleared must emit once")
	_expect(coordinator.get_flagged_object_id() == &"", "flagged object must clear")
	_expect(
		printer_adapter.snapshots_received.back().feedback_tone == FEEDBACK_TONE.NEUTRAL,
		"object adapter must receive neutral snapshot on clear"
	)
	_expect(
		global_hud.snapshots_received.back().feedback_tone == FEEDBACK_TONE.NEUTRAL,
		"global adapter must receive neutral snapshot on clear"
	)


func _test_invalid_adapters_rejected() -> void:
	var coordinator := TraceFeedbackCoordinator.new()
	var valid_adapter := FakeFeedbackAdapter.new()
	_expect(
		not coordinator.bind_object_feedback_adapter(&"", valid_adapter),
		"empty object_id must be rejected"
	)
	_expect(
		not coordinator.bind_object_feedback_adapter(&"printer_station", RefCounted.new()),
		"adapter missing apply_trace_feedback must be rejected"
	)
	_expect(
		not coordinator.bind_global_feedback_adapter(null), "null global adapter must be rejected"
	)
