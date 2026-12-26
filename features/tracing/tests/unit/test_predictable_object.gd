extends SceneTree

## Headless unit tests for PredictionObjectSlot Node3D adapter binding.

var _failures: Array[String] = []


func _initialize() -> void:
	_test_slot_binds_by_target_id_and_submits_value()
	_test_slot_binds_by_object_id_and_tracks_lock()
	_test_slot_unbinds_on_tree_exit()

	if _failures.is_empty():
		print("PredictionObjectSlot tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _create_session() -> OutcomePredictionSession:
	var session := OutcomePredictionSession.new()
	var targets: Array[PredictionTarget] = [
		PredictionTarget.new(
			&"total_score",
			"total_score",
			PredictionTarget.TargetKind.VARIABLE_VALUE,
			&"variable_stand_total"
		),
	]
	session.begin_session(&"floor_01", targets)
	return session


func _test_slot_binds_by_target_id_and_submits_value() -> void:
	var session := _create_session()
	var slot := PredictionObjectSlot.new()
	slot.target_id = &"total_score"

	var received_updates: Array[Dictionary] = []
	slot.prediction_visual_updated.connect(
		func(target: PredictionTarget, entry: PredictionEntry, is_locked: bool) -> void:
			received_updates.append({"target": target, "entry": entry, "is_locked": is_locked})
	)

	_expect(not slot.bind_to_session(null), "binding null session must fail")
	_expect(slot.bind_to_session(session), "binding valid session by target_id must succeed")
	_expect(
		slot.get_resolved_target_id() == &"total_score", "resolved target_id must be total_score"
	)
	_expect(
		received_updates.size() == 1 and received_updates[0]["entry"] == null,
		"initial bind must sync null entry when unrecorded"
	)

	_expect(slot.submit_value(15), "submit_value must record prediction in session")
	_expect(
		slot.get_last_entry() != null and slot.get_last_entry().predicted_value == 15,
		"slot must cache latest predicted entry"
	)
	_expect(
		session.get_entry(&"total_score").predicted_value == 15,
		"session must receive value submitted via slot"
	)
	slot.free()


func _test_slot_binds_by_object_id_and_tracks_lock() -> void:
	var session := _create_session()
	session.record_prediction(&"total_score", 7)

	var slot := PredictionObjectSlot.new()
	slot.object_id = &"variable_stand_total"

	_expect(slot.bind_to_session(session), "binding via object_id must resolve target")
	_expect(
		slot.get_resolved_target_id() == &"total_score",
		"object_id binding must resolve to total_score"
	)
	_expect(
		slot.get_last_entry() != null and slot.get_last_entry().predicted_value == 7,
		"late-bound slot must sync existing prediction value"
	)
	_expect(not slot.is_prediction_locked(), "drafting session must not lock slot")

	session.submit_prediction()
	_expect(slot.is_prediction_locked(), "submitted session must lock slot")
	_expect(not slot.submit_value(99), "submit_value must fail while locked")

	session.reopen_for_revision()
	_expect(not slot.is_prediction_locked(), "reopened session must unlock slot")
	slot.free()


func _test_slot_unbinds_on_tree_exit() -> void:
	var session := _create_session()
	var slot := PredictionObjectSlot.new()
	slot.target_id = &"total_score"
	root.add_child(slot)
	slot.bind_to_session(session)

	var signal_count := 0
	slot.prediction_visual_updated.connect(
		func(_t: PredictionTarget, _e: PredictionEntry, _l: bool) -> void: signal_count += 1
	)

	root.remove_child(slot)
	session.record_prediction(&"total_score", 25)
	_expect(signal_count == 0, "slot removed from SceneTree must unbind and stop receiving updates")
	slot.free()
