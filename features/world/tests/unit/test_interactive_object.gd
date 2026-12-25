extends SceneTree

## Headless unit tests for InteractableObjectSlot dynamic 3D binding adapter.

const INDICATOR_STATE := InteractionIndicatorSnapshot.IndicatorState

var _failures: Array[String] = []


func _initialize() -> void:
	_test_slot_registers_and_receives_updates_without_3d_mesh()
	_test_slot_binds_to_preregistered_object_and_syncs_state()
	_test_slot_unbind_stops_receiving_updates()

	if _failures.is_empty():
		print("InteractableObjectSlot tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_slot_registers_and_receives_updates_without_3d_mesh() -> void:
	var registry := WorldInteractionRegistry.new()
	var slot := InteractableObjectSlot.new()
	slot.object_id = &"reception_counter"
	slot.object_label = "Reception Counter"
	slot.prompt_action_verb = "Inspect"
	slot.prompt_input_hint = "E"

	var visual_updates: Array[InteractionIndicatorSnapshot] = []
	slot.indicator_visual_updated.connect(
		func(snapshot: InteractionIndicatorSnapshot) -> void: visual_updates.append(snapshot)
	)

	_expect(slot.visual_root == null, "slot must work with no 3D mesh assigned")
	_expect(slot.bind_to_registry(registry), "slot must bind and auto-register")
	_expect(registry.has_object(&"reception_counter"), "registry must contain slot object_id")
	_expect(visual_updates.size() == 1, "slot must receive initial snapshot on bind")
	_expect(
		slot.get_last_indicator_snapshot().indicator_state == INDICATOR_STATE.IDLE,
		"initial slot snapshot must be IDLE"
	)

	registry.focus_object(&"reception_counter")
	_expect(visual_updates.size() == 2, "slot must receive focus state change")
	_expect(
		slot.get_last_indicator_snapshot().indicator_state == INDICATOR_STATE.FOCUSED,
		"slot snapshot must update to FOCUSED"
	)
	slot.free()


func _test_slot_binds_to_preregistered_object_and_syncs_state() -> void:
	var registry := WorldInteractionRegistry.new()
	registry.register_object(&"variable_stand", "Variable Stand", "Read", "E")
	registry.set_object_state(&"variable_stand", INDICATOR_STATE.IN_USE)

	var slot := InteractableObjectSlot.new()
	slot.object_id = &"variable_stand"
	_expect(slot.bind_to_registry(registry), "slot must bind to pre-registered object")
	_expect(
		slot.get_last_indicator_snapshot().indicator_state == INDICATOR_STATE.IN_USE,
		"slot must sync to existing IN_USE state immediately on bind"
	)
	slot.free()


func _test_slot_unbind_stops_receiving_updates() -> void:
	var registry := WorldInteractionRegistry.new()
	var slot := InteractableObjectSlot.new()
	slot.object_id = &"delivery_trolley"
	slot.object_label = "Delivery Trolley"
	slot.bind_to_registry(registry)

	slot.unbind_from_registry()
	registry.set_object_state(&"delivery_trolley", INDICATOR_STATE.ERROR)
	_expect(
		slot.get_last_indicator_snapshot().indicator_state == INDICATOR_STATE.IDLE,
		"unbound slot must not receive further updates"
	)
	slot.free()
