extends SceneTree

## Headless unit tests for ConceptObjectSlot dynamic 3D binding adapter.

const CONCEPT_KIND := ConceptObjectSnapshot.ConceptKind
const INDICATOR_STATE := InteractionIndicatorSnapshot.IndicatorState
const VISUAL_STATE := ObjectStateSnapshot.VisualState

var _failures: Array[String] = []


func _initialize() -> void:
	_test_slot_registers_and_receives_updates_without_3d_mesh()
	_test_slot_binds_to_preregistered_concept_and_sibling_indicator_slot()
	_test_slot_unbind_stops_receiving_updates()
	_test_visualizer_auto_registers_and_receives_live_updates()
	_test_visualizer_pip_focus_transform_uses_anchor_when_present()
	_test_visualizer_unbind_stops_receiving_updates()

	if _failures.is_empty():
		print("ConceptObjectSlot tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_slot_registers_and_receives_updates_without_3d_mesh() -> void:
	var registry := ConceptInteractionRegistry.new()
	var slot := ConceptObjectSlot.new()
	slot.object_id = &"var_bonus"
	slot.concept_kind = CONCEPT_KIND.VARIABLE
	slot.concept_key = &"bonus_points"
	slot.display_label = "Bonus Stand"
	slot.value_type = "int"
	slot.initial_value_text = "5"

	var updates: Array[ConceptObjectSnapshot] = []
	slot.concept_visual_updated.connect(
		func(snapshot: ConceptObjectSnapshot) -> void: updates.append(snapshot)
	)

	_expect(slot.visual_root == null, "slot must work with no 3D mesh assigned")
	_expect(slot.bind_to_registries(registry), "slot must auto-register and bind")
	_expect(registry.has_concept_object(&"var_bonus"), "registry must contain slot object_id")
	_expect(updates.size() == 1, "slot must receive initial snapshot on bind")
	_expect(
		slot.get_last_concept_snapshot().value_current == 5,
		"initial slot snapshot must parse int 5"
	)

	registry.apply_runtime_value(&"bonus_points", 12)
	_expect(updates.size() == 2, "slot must receive runtime value update")
	_expect(slot.get_last_concept_snapshot().value_current == 12, "slot snapshot must update to 12")
	slot.free()


func _test_slot_binds_to_preregistered_concept_and_sibling_indicator_slot() -> void:
	var interaction_registry := WorldInteractionRegistry.new()
	var concept_registry := ConceptInteractionRegistry.new(interaction_registry)
	concept_registry.register_concept_object(
		ConceptObjectSnapshot.new(
			&"gate_if_line_3",
			CONCEPT_KIND.GATE,
			&"gate_if_line_3",
			"Decision Gate",
			"bool",
			false,
			true,
			3,
			{"condition": "score >= 10"}
		)
	)
	concept_registry.apply_runtime_value(&"gate_if_line_3", true)

	var indicator_slot := InteractableObjectSlot.new()
	var concept_slot := ConceptObjectSlot.new()
	concept_slot.object_id = &"gate_if_line_3"
	concept_slot.interaction_slot = indicator_slot

	_expect(
		concept_slot.bind_to_registries(concept_registry),
		"concept slot must bind to pre-registered concept and sibling indicator slot"
	)
	_expect(
		concept_slot.get_last_concept_snapshot().value_current == true,
		"concept slot must sync immediately to existing true gate state"
	)
	_expect(
		indicator_slot.get_last_indicator_snapshot() != null,
		"sibling indicator slot must bind via concept_registry's interaction_registry"
	)

	interaction_registry.focus_object(&"gate_if_line_3")
	_expect(
		indicator_slot.get_last_indicator_snapshot().indicator_state == INDICATOR_STATE.FOCUSED,
		"sibling indicator slot must receive FOCUSED state"
	)

	concept_slot.free()
	indicator_slot.free()


func _test_slot_unbind_stops_receiving_updates() -> void:
	var registry := ConceptInteractionRegistry.new()
	var slot := ConceptObjectSlot.new()
	slot.object_id = &"counter_for_line_4"
	slot.concept_kind = CONCEPT_KIND.COUNTER
	slot.concept_key = &"counter_for_line_4"
	slot.initial_value_text = "1"
	slot.bind_to_registries(registry)

	slot.unbind_from_registries()
	registry.apply_runtime_value(&"counter_for_line_4", 4)
	_expect(
		slot.get_last_concept_snapshot().value_current == 1,
		"unbound slot must not receive further concept updates"
	)
	slot.free()


func _test_visualizer_auto_registers_and_receives_live_updates() -> void:
	var visualizer := ObjectStateVisualizer.new()
	var slot := ConceptObjectSlot.new()
	slot.object_id = &"variable_stand_x"
	slot.concept_key = &"variable"
	slot.object_label = "Variable Stand X"
	slot.initial_value_text = "x = 0"

	var updates: Array[ObjectStateSnapshot] = []
	slot.state_visual_updated.connect(
		func(snapshot: ObjectStateSnapshot) -> void: updates.append(snapshot)
	)

	_expect(slot.bind_to_visualizer(visualizer), "slot must bind and auto-register")
	_expect(visualizer.has_object(&"variable_stand_x"), "visualizer must contain slot object_id")
	_expect(updates.size() == 1, "slot must receive initial snapshot on bind")

	visualizer.apply_step_update(&"variable_stand_x", 4, 2, VISUAL_STATE.WRITING, "x = 4")
	_expect(updates.size() == 2, "slot must receive live step update")
	_expect(
		slot.get_last_state_snapshot().state_label == "x = 4",
		"slot snapshot must update state_label"
	)
	slot.free()


func _test_visualizer_pip_focus_transform_uses_anchor_when_present() -> void:
	var slot := ConceptObjectSlot.new()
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


func _test_visualizer_unbind_stops_receiving_updates() -> void:
	var visualizer := ObjectStateVisualizer.new()
	var slot := ConceptObjectSlot.new()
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
