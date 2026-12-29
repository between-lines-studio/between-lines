extends SceneTree

## Headless unit tests for ObjectStateSnapshot and ObjectStateVisualizer.

const VISUAL_STATE := ObjectStateSnapshot.VisualState

var _failures: Array[String] = []


class FakeVisualAdapter:
	extends RefCounted

	var received_snapshots: Array[ObjectStateSnapshot] = []

	func apply_object_state_snapshot(snapshot: ObjectStateSnapshot) -> void:
		received_snapshots.append(snapshot)


class FakePipObserver:
	extends RefCounted

	var received_snapshots: Array[ObjectStateSnapshot] = []

	func apply_pip_snapshot(snapshot: ObjectStateSnapshot) -> void:
		received_snapshots.append(snapshot)


func _initialize() -> void:
	_test_registration_and_unregistration()
	_test_live_step_updates_and_value_diff()
	_test_batch_step_updates_and_pip_auto_follow()
	_test_pip_pinning_and_observer_dispatch()
	_test_error_completion_reset_and_replay_preview()
	_test_adapter_late_bind_and_invalid_adapter_rejection()

	if _failures.is_empty():
		print("ObjectStateVisualizer tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_registration_and_unregistration() -> void:
	var visualizer := ObjectStateVisualizer.new()
	_expect(not visualizer.register_object(&"", "Empty"), "empty object_id must be rejected")
	_expect(
		visualizer.register_object(&"counter_sent", "Sent Counter", &"counter", 0, "sent = 0"),
		"valid object registration must succeed"
	)
	_expect(
		not visualizer.register_object(&"counter_sent", "Duplicate", &"counter", 1),
		"duplicate object_id must be rejected"
	)

	var snapshot := visualizer.get_state_snapshot(&"counter_sent")
	_expect(snapshot != null, "registered snapshot must be retrievable")
	_expect(snapshot.concept_key == &"counter", "concept_key must be preserved")
	_expect(snapshot.state_value == 0, "initial state_value must be 0")
	_expect(snapshot.visual_state == VISUAL_STATE.IDLE, "initial visual_state must be IDLE")
	_expect(
		snapshot.format_pip_summary() == "Sent Counter: sent = 0",
		"initial PIP summary must format without line number"
	)

	_expect(visualizer.unregister_object(&"counter_sent"), "unregister must succeed")
	_expect(not visualizer.has_object(&"counter_sent"), "unregistered object must be removed")
	_expect(
		not visualizer.unregister_object(&"counter_sent"),
		"unregistering unknown object must return false"
	)


func _test_live_step_updates_and_value_diff() -> void:
	var visualizer := ObjectStateVisualizer.new()
	visualizer.register_object(&"var_count", "Count Stand", &"variable", 0, "count = 0")
	visualizer.begin_execution()

	var step_events: Array[int] = []
	visualizer.step_visualized.connect(
		func(step_index: int, _line: int, _changed: Array[ObjectStateSnapshot]) -> void:
			step_events.append(step_index)
	)

	var first := visualizer.apply_step_update(&"var_count", 1, 3, VISUAL_STATE.WRITING, "count = 1")
	_expect(first != null, "first step update must return snapshot")
	_expect(first.step_index == 0, "first auto step_index must be 0")
	_expect(first.line_number == 3, "line_number must be recorded")
	_expect(first.previous_value == 0, "previous_value must retain 0")
	_expect(first.state_value == 1, "state_value must update to 1")
	_expect(first.has_changed, "has_changed must be true when value changes")
	_expect(
		first.format_pip_summary() == "L3 | Count Stand: count = 1",
		"active line PIP summary must include line number"
	)

	var second := visualizer.apply_step_update(
		&"var_count", 1, 4, VISUAL_STATE.READING, "count = 1"
	)
	_expect(second.step_index == 1, "second auto step_index must be 1")
	_expect(not second.has_changed, "has_changed must be false when value is unchanged")
	_expect(step_events == [0, 1], "step_visualized must emit for each step")


func _test_batch_step_updates_and_pip_auto_follow() -> void:
	var visualizer := ObjectStateVisualizer.new()
	visualizer.register_object(&"gate_urgent", "Urgent Gate", &"gate", false, "CLOSED")
	visualizer.register_object(&"printer_tray", "Printer Tray", &"printer", 0, "0 sheets")
	visualizer.begin_execution()

	var updates: Array[Dictionary] = [
		{
			"object_id": &"gate_urgent",
			"value": false,
			"visual_state": VISUAL_STATE.READING,
			"state_label": "CLOSED",
		},
		{
			"object_id": &"printer_tray",
			"value": 2,
			"visual_state": VISUAL_STATE.CHANGED,
			"state_label": "2 sheets",
		},
	]
	var changed := visualizer.apply_step_batch(7, updates)
	_expect(changed.size() == 2, "batch must update both registered objects")
	_expect(
		visualizer.get_pip_snapshot().object_id == &"printer_tray",
		"PIP auto-follow must focus object whose value changed in batch"
	)
	_expect(
		visualizer.get_pip_snapshot().state_value == 2,
		"PIP snapshot must match focused object's latest value"
	)


func _test_pip_pinning_and_observer_dispatch() -> void:
	var visualizer := ObjectStateVisualizer.new()
	visualizer.register_object(&"obj_a", "Object A", &"variable", 10)
	visualizer.register_object(&"obj_b", "Object B", &"variable", 20)

	var observer := FakePipObserver.new()
	_expect(visualizer.set_pip_observer(observer), "valid PIP observer must bind")
	_expect(observer.received_snapshots.size() == 1, "binding PIP observer must push initial null")

	_expect(visualizer.pin_pip_object(&"obj_a"), "pinning registered object must succeed")
	_expect(visualizer.pip_pinned, "pip_pinned must be true")
	_expect(visualizer.get_pip_snapshot().object_id == &"obj_a", "pinned PIP target must be obj_a")

	visualizer.apply_step_update(&"obj_b", 25, 2)
	_expect(
		visualizer.get_pip_snapshot().object_id == &"obj_a",
		"pinned PIP target must not auto-follow obj_b"
	)

	visualizer.apply_step_update(&"obj_a", 15, 3)
	_expect(
		observer.received_snapshots.back().state_value == 15,
		"PIP observer must receive live updates for pinned object"
	)

	visualizer.unpin_pip_object()
	visualizer.apply_step_update(&"obj_b", 30, 4)
	_expect(
		visualizer.get_pip_snapshot().object_id == &"obj_b",
		"unpinned PIP must resume auto-following updated objects"
	)


func _test_error_completion_reset_and_replay_preview() -> void:
	var visualizer := ObjectStateVisualizer.new()
	visualizer.register_object(&"var_total", "Total Board", &"variable", 0, "total = 0")
	visualizer.begin_execution()

	visualizer.apply_step_update(&"var_total", 5, 2, VISUAL_STATE.CHANGED, "total = 5")
	visualizer.apply_step_update(&"var_total", 12, 4, VISUAL_STATE.CHANGED, "total = 12")
	_expect(visualizer.get_step_count() == 2, "step history must contain 2 frames")

	_expect(visualizer.preview_step(0), "preview_step(0) must succeed")
	_expect(
		visualizer.get_state_snapshot(&"var_total").state_value == 5,
		"preview_step(0) must restore step 0 snapshot"
	)
	_expect(not visualizer.preview_step(99), "out-of-range preview_step must return false")

	var error_snap := visualizer.mark_object_error(&"var_total", "Mismatch at L4", 4)
	_expect(error_snap.visual_state == VISUAL_STATE.ERROR, "mark_object_error must set ERROR")

	visualizer.complete_execution()
	_expect(
		visualizer.get_state_snapshot(&"var_total").visual_state == VISUAL_STATE.ERROR,
		"complete_execution must preserve ERROR visual state"
	)

	visualizer.reset_to_initial_states()
	var reset_snap := visualizer.get_state_snapshot(&"var_total")
	_expect(reset_snap.state_value == 0, "reset must restore initial value")
	_expect(reset_snap.visual_state == VISUAL_STATE.IDLE, "reset must restore IDLE state")


func _test_adapter_late_bind_and_invalid_adapter_rejection() -> void:
	var visualizer := ObjectStateVisualizer.new()
	visualizer.register_object(&"token_box", "Token Box", &"token", "A")
	visualizer.apply_step_update(&"token_box", "B", 5, VISUAL_STATE.CHANGED, "B")

	var invalid_adapter := RefCounted.new()
	_expect(
		not visualizer.bind_visual_adapter(&"token_box", invalid_adapter),
		"adapter missing apply_object_state_snapshot must be rejected"
	)

	var adapter := FakeVisualAdapter.new()
	_expect(
		visualizer.bind_visual_adapter(&"token_box", adapter),
		"valid adapter must bind to pre-updated object"
	)
	_expect(adapter.received_snapshots.size() == 1, "late bind must push current snapshot")
	_expect(
		adapter.received_snapshots[0].state_value == "B",
		"late-bound adapter must immediately see latest value B"
	)

	visualizer.unbind_visual_adapter(&"token_box")
	visualizer.apply_step_update(&"token_box", "C", 6)
	_expect(
		adapter.received_snapshots.size() == 1,
		"unbound adapter must not receive subsequent updates"
	)
