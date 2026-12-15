extends SceneTree

## Headless unit tests for ObjectStateVisualSlot dynamic 3D binding adapter.

const VISUAL_STATE := ObjectStateSnapshot.VisualState

var _failures: Array[String] = []


func _initialize() -> void:
	_test_slot_auto_registers_and_receives_live_updates_without_mesh()
	_test_slot_binds_to_preregistered_object_and_syncs_latest_state()
	_test_slot_pip_focus_transform_uses_anchor_when_present()
	_test_slot_unbind_stops_receiving_updates()

	if _failures.is_empty():
		print("ObjectStateVisualSlot tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_slot_auto_registers_and_receives_live_updates_without_mesh() -> void:
	var visualizer := ObjectStateVisualizer.new()
	var slot := ObjectStateVisualSlot.new()
	slot.object_id = &"variable_stand_x"
	slot.concept_key = &"variable"
	slot.object_label = "Variable Stand X"
	slot.initial_value_text = "x = 0"

	var updates: Array[ObjectStateSnapshot] = []
	slot.state_visual_updated.connect(
		func(snapshot: ObjectStateSnapshot) -> void: updates.append(snapshot)
	)

	_expect(slot.visual_root == null, "slot must work with no 3D mesh assigned")
	_expect(slot.bind_to_visualizer(visualizer), "slot must bind and auto-register")
	_expect(visualizer.has_object(&"variable_stand_x"), "visualizer must contain slot object_id")
	_expect(updates.size() == 1, "slot must receive initial snapshot on bind")
	_expect(
		slot.get_last_state_snapshot().visual_state == VISUAL_STATE.IDLE,
		"initial slot snapshot must be IDLE"
	)

	visualizer.apply_step_update(&"variable_stand_x", 4, 2, VISUAL_STATE.WRITING, "x = 4")
	_expect(updates.size() == 2, "slot must receive live step update")
	_expect(
		slot.get_last_state_snapshot().state_label == "x = 4",
		"slot snapshot must update state_label"
	)
	slot.free()


func _test_slot_binds_to_preregistered_object_and_syncs_latest_state() -> void:
	var visualizer := ObjectStateVisualizer.new()
	visualizer.register_object(&"printer_unit", "Office Printer", &"printer", 0, "Idle")
	visualizer.apply_step_update(&"printer_unit", 3, 5, VISUAL_STATE.ACTIVE, "Printing 3")

	var slot := ObjectStateVisualSlot.new()
	slot.object_id = &"printer_unit"
	_expect(slot.bind_to_visualizer(visualizer), "slot must bind to pre-registered object")
	_expect(
		slot.get_last_state_snapshot().state_value == 3,
		"slot must sync to latest state immediately on bind"
	)
	_expect(
		slot.get_last_state_snapshot().visual_state == VISUAL_STATE.ACTIVE,
		"slot must sync to latest ACTIVE visual state"
	)
	slot.free()


func _test_slot_pip_focus_transform_uses_anchor_when_present() -> void:
	var slot := ObjectStateVisualSlot.new()
	slot.transform = Transform3D(Basis.IDENTITY, Vector3(1.0, 2.0, 3.0))
	_expect(
		slot.get_pip_focus_transform().origin == Vector3(1.0, 2.0, 3.0),
		"PIP focus transform must fall back to slot transform when anchor is unset"
	)

	var anchor := Node3D.new()
	anchor.transform = Transform3D(Basis.IDENTITY, Vector3(4.0, 5.0, 6.0))
	slot.pip_camera_anchor = anchor
	_expect(
		slot.get_pip_focus_transform().origin == Vector3(4.0, 5.0, 6.0),
		"PIP focus transform must use pip_camera_anchor when assigned"
	)
	anchor.free()
	slot.free()


func _test_slot_unbind_stops_receiving_updates() -> void:
	var visualizer := ObjectStateVisualizer.new()
	var slot := ObjectStateVisualSlot.new()
	slot.object_id = &"delivery_trolley"
	slot.object_label = "Delivery Trolley"
	slot.bind_to_visualizer(visualizer)

	slot.unbind_from_visualizer()
	visualizer.apply_step_update(&"delivery_trolley", "Room B", 8, VISUAL_STATE.CHANGED, "Room B")
	_expect(
		slot.get_last_state_snapshot().visual_state == VISUAL_STATE.IDLE,
		"unbound slot must not receive further updates"
	)
	slot.free()
