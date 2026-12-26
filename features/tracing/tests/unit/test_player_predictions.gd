extends SceneTree

## Headless unit tests for OutcomePredictionSession, PredictionTarget,
## PredictionEntry, and PredictionSubmission.

const SESSION_STATE := OutcomePredictionSession.SessionState
const TARGET_KIND := PredictionTarget.TargetKind

var _failures: Array[String] = []


class FakePredictionAdapter:
	extends RefCounted

	var updates_received: Array[Dictionary] = []

	func apply_prediction_state(
		target: PredictionTarget, entry: PredictionEntry, is_locked: bool
	) -> void:
		updates_received.append({"target": target, "entry": entry, "is_locked": is_locked})


func _initialize() -> void:
	_test_begin_session_validation_and_queries()
	_test_record_update_clear_and_object_binding()
	_test_submission_completeness_and_locking()
	_test_reopen_for_revision_preserves_drafts()
	_test_dynamic_adapter_binding_and_late_sync()
	_test_submission_lookup_helpers()

	if _failures.is_empty():
		print("OutcomePredictionSession tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _build_sample_targets() -> Array[PredictionTarget]:
	return [
		PredictionTarget.new(
			&"total_score", "total_score", TARGET_KIND.VARIABLE_VALUE, &"stand_total", -1, 5, "int"
		),
		PredictionTarget.new(
			&"gate_result",
			"gate_result",
			TARGET_KIND.BRANCH_OUTCOME,
			&"decision_gate",
			1,
			8,
			"bool"
		),
		PredictionTarget.new(
			&"bonus_note", "bonus_note", TARGET_KIND.OUTPUT_VALUE, &"", -1, 10, "String", false
		),
	]


func _test_begin_session_validation_and_queries() -> void:
	var session := OutcomePredictionSession.new()
	_expect(
		session.get_session_state() == SESSION_STATE.UNINITIALIZED,
		"new session must start UNINITIALIZED"
	)
	_expect(session.is_locked(), "uninitialized session must report locked")

	var empty_targets: Array[PredictionTarget] = []
	_expect(
		not session.begin_session(&"", _build_sample_targets()), "empty puzzle_id must be rejected"
	)
	_expect(
		not session.begin_session(&"floor_01", empty_targets), "empty targets list must be rejected"
	)

	var duplicate_target_ids: Array[PredictionTarget] = [
		PredictionTarget.new(&"score", "score"),
		PredictionTarget.new(&"score", "score_dup"),
	]
	_expect(
		not session.begin_session(&"floor_01", duplicate_target_ids),
		"duplicate target_id must be rejected"
	)

	var duplicate_object_ids: Array[PredictionTarget] = [
		PredictionTarget.new(&"a", "a", TARGET_KIND.VARIABLE_VALUE, &"shared_stand"),
		PredictionTarget.new(&"b", "b", TARGET_KIND.VARIABLE_VALUE, &"shared_stand"),
	]
	_expect(
		not session.begin_session(&"floor_01", duplicate_object_ids),
		"duplicate non-empty object_id must be rejected"
	)

	var started_events: Array[Dictionary] = []
	session.session_started.connect(
		func(puzzle_id: StringName, targets: Array[PredictionTarget]) -> void:
			started_events.append({"puzzle_id": puzzle_id, "count": targets.size()})
	)

	_expect(session.begin_session(&"floor_01", _build_sample_targets()), "valid session must start")
	_expect(
		session.get_session_state() == SESSION_STATE.DRAFTING, "started session must enter DRAFTING"
	)
	_expect(session.get_puzzle_id() == &"floor_01", "puzzle_id must match")
	_expect(session.get_attempt_number() == 1, "initial attempt_number must be 1")
	_expect(not session.is_locked(), "drafting session must not be locked")
	_expect(session.get_targets().size() == 3, "get_targets must return all 3 targets")
	_expect(
		session.resolve_target_id_for_object(&"stand_total") == &"total_score",
		"object_id lookup must resolve target_id"
	)
	_expect(
		started_events.size() == 1 and started_events[0]["count"] == 3,
		"session_started must emit once with target list"
	)


func _test_record_update_clear_and_object_binding() -> void:
	var session := OutcomePredictionSession.new()
	session.begin_session(&"floor_01", _build_sample_targets())

	var recorded_entries: Array[PredictionEntry] = []
	var cleared_ids: Array[StringName] = []
	session.prediction_recorded.connect(
		func(entry: PredictionEntry) -> void: recorded_entries.append(entry)
	)
	session.prediction_cleared.connect(func(id: StringName) -> void: cleared_ids.append(id))

	_expect(not session.record_prediction(&"unknown", 42), "recording unknown target must fail")
	_expect(
		not session.record_prediction_by_object(&"missing_prop", 42),
		"recording unknown object_id must fail"
	)

	_expect(session.record_prediction(&"total_score", 5), "recording valid target must succeed")
	var first_entry := session.get_entry(&"total_score")
	_expect(first_entry != null and first_entry.predicted_value == 5, "value must be 5")
	_expect(first_entry.revision_count == 1, "initial revision_count must be 1")

	_expect(
		session.record_prediction_by_object(&"stand_total", 10),
		"recording via object_id must update bound target"
	)
	var revised_entry := session.get_entry(&"total_score")
	_expect(revised_entry.predicted_value == 10, "updated value must be 10")
	_expect(revised_entry.revision_count == 2, "revision_count must increment on edit")
	_expect(recorded_entries.size() == 2, "prediction_recorded must emit twice")

	_expect(session.clear_prediction(&"total_score"), "clearing recorded target must succeed")
	_expect(session.get_entry(&"total_score") == null, "cleared entry must be removed")
	_expect(not session.clear_prediction(&"total_score"), "clearing empty target must fail")
	_expect(cleared_ids == [&"total_score"], "prediction_cleared must emit once")


func _test_submission_completeness_and_locking() -> void:
	var session := OutcomePredictionSession.new()
	session.begin_session(&"floor_01", _build_sample_targets())

	var rejected_lists: Array = []
	var submitted_bundles: Array[PredictionSubmission] = []
	session.submission_rejected.connect(
		func(missing: Array[StringName]) -> void: rejected_lists.append(missing)
	)
	session.prediction_submitted.connect(
		func(bundle: PredictionSubmission) -> void: submitted_bundles.append(bundle)
	)

	session.record_prediction(&"total_score", 5)
	_expect(not session.can_submit(), "cannot submit while required gate_result is missing")
	_expect(session.submit_prediction() == null, "incomplete submit_prediction must return null")
	_expect(
		rejected_lists.size() == 1 and rejected_lists[0] == [&"gate_result"],
		"submission_rejected must list only missing required targets"
	)

	# Optional bonus_note can remain empty and submission must still succeed.
	session.record_prediction_by_object(&"decision_gate", true)
	_expect(session.can_submit(), "can_submit must be true once required targets are set")

	var submission := session.submit_prediction()
	_expect(submission != null, "complete submit_prediction must return PredictionSubmission")
	_expect(
		session.get_session_state() == SESSION_STATE.SUBMITTED,
		"session must transition to SUBMITTED"
	)
	_expect(session.is_locked(), "submitted session must be locked")
	_expect(
		not session.record_prediction(&"total_score", 99), "recording while locked must be rejected"
	)
	_expect(not session.clear_prediction(&"total_score"), "clearing while locked must be rejected")
	_expect(session.submit_prediction() == null, "submitting twice while locked must return null")
	_expect(submitted_bundles.size() == 1, "prediction_submitted must emit once")
	_expect(session.get_last_submission() == submission, "get_last_submission must cache bundle")


func _test_reopen_for_revision_preserves_drafts() -> void:
	var session := OutcomePredictionSession.new()
	session.begin_session(&"floor_01", _build_sample_targets())
	_expect(not session.reopen_for_revision(), "reopen before submit must fail")

	session.record_prediction(&"total_score", 5)
	session.record_prediction(&"gate_result", false)
	session.submit_prediction()

	var reopened_attempts: Array[int] = []
	session.session_reopened.connect(func(attempt: int) -> void: reopened_attempts.append(attempt))

	_expect(session.reopen_for_revision(), "reopen after submit must succeed")
	_expect(
		session.get_session_state() == SESSION_STATE.DRAFTING,
		"reopened session must return to DRAFTING"
	)
	_expect(session.get_attempt_number() == 2, "attempt_number must increment to 2")
	_expect(reopened_attempts == [2], "session_reopened must emit attempt 2")
	_expect(
		session.get_entry(&"total_score").predicted_value == 5,
		"prior draft entries must be preserved for revision"
	)

	_expect(
		session.record_prediction(&"gate_result", true), "edits must be allowed again after reopen"
	)
	var second_submission := session.submit_prediction()
	_expect(
		second_submission != null and second_submission.attempt_number == 2,
		"second submission must carry attempt_number 2"
	)


func _test_dynamic_adapter_binding_and_late_sync() -> void:
	var session := OutcomePredictionSession.new()
	session.begin_session(&"floor_01", _build_sample_targets())
	session.record_prediction(&"total_score", 5)

	var adapter := FakePredictionAdapter.new()
	_expect(
		not session.bind_prediction_adapter(&"missing", adapter), "binding unknown target must fail"
	)
	_expect(
		not session.bind_prediction_adapter(&"total_score", RefCounted.new()),
		"adapter missing seam method must be rejected"
	)
	_expect(
		session.bind_prediction_adapter(&"total_score", adapter),
		"valid adapter must bind successfully"
	)
	_expect(
		(
			adapter.updates_received.size() == 1
			and adapter.updates_received[0]["entry"].predicted_value == 5
			and not adapter.updates_received[0]["is_locked"]
		),
		"late-bound adapter must immediately receive current entry and lock state"
	)

	session.record_prediction(&"gate_result", true)
	session.submit_prediction()
	_expect(
		adapter.updates_received.size() == 2 and adapter.updates_received[1]["is_locked"] == true,
		"adapter must receive lock state on submission"
	)

	session.unbind_prediction_adapter(&"total_score")
	session.reopen_for_revision()
	_expect(adapter.updates_received.size() == 2, "unbound adapter must stop receiving updates")


func _test_submission_lookup_helpers() -> void:
	var session := OutcomePredictionSession.new()
	session.begin_session(&"floor_01", _build_sample_targets())
	session.record_prediction(&"total_score", 5)
	session.record_prediction(&"gate_result", true)
	var submission := session.submit_prediction()

	_expect(submission.has_entry(&"total_score"), "has_entry must find total_score")
	_expect(not submission.has_entry(&"bonus_note"), "omitted optional target must not be present")
	_expect(
		submission.get_entry(&"gate_result").predicted_value == true,
		"get_entry must return gate_result"
	)
	_expect(
		submission.get_entries_for_step(1).size() == 1,
		"get_entries_for_step(1) must return step 1 entries"
	)
	_expect(
		submission.get_entries_for_step(PredictionTarget.FINAL_STEP_INDEX).size() == 1,
		"get_entries_for_step(-1) must return final outcome entries"
	)
	var value_map := submission.to_value_map()
	_expect(
		value_map.get(&"total_score") == 5 and value_map.get(&"gate_result") == true,
		"to_value_map must expose predicted values keyed by target_id"
	)
