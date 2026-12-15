extends SceneTree

## Headless unit tests for WorldInteractionRegistry and InteractionIndicatorSnapshot.

const INDICATOR_STATE := InteractionIndicatorSnapshot.IndicatorState

var _failures: Array[String] = []


class FakeIndicatorAdapter:
	extends RefCounted

	var snapshots_received: Array[InteractionIndicatorSnapshot] = []

	func apply_indicator_snapshot(snapshot: InteractionIndicatorSnapshot) -> void:
		snapshots_received.append(snapshot)


func _initialize() -> void:
	_test_registration_and_validation()
	_test_single_focus_and_clear_focus()
	_test_select_focused_interactive_and_blocked()
	_test_execution_lock_preserves_prior_and_individual_locks()
	_test_dynamic_adapter_binding_and_late_sync()
	_test_unregister_clears_focus_and_adapter()
	_test_prompt_formatting()

	if _failures.is_empty():
		print("WorldInteractionRegistry tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_registration_and_validation() -> void:
	var registry := WorldInteractionRegistry.new()
	var registered_snapshots: Array[InteractionIndicatorSnapshot] = []
	registry.object_registered.connect(
		func(s: InteractionIndicatorSnapshot) -> void: registered_snapshots.append(s)
	)

	_expect(not registry.register_object(&"", "Empty ID"), "empty object_id must be rejected")
	_expect(
		registry.register_object(&"run_console", "RUN Console", "Run", "E"),
		"valid object must register"
	)
	_expect(
		not registry.register_object(&"run_console", "Duplicate"),
		"duplicate object_id must be rejected"
	)
	_expect(registry.has_object(&"run_console"), "has_object must return true after register")
	_expect(registry.get_object_ids() == [&"run_console"], "get_object_ids must list registered ID")
	_expect(registered_snapshots.size() == 1, "object_registered must emit once")

	var snapshot := registry.get_indicator_snapshot(&"run_console")
	_expect(snapshot != null, "snapshot must exist for registered object")
	_expect(snapshot.indicator_state == INDICATOR_STATE.IDLE, "initial state must be IDLE")
	_expect(snapshot.is_interactive, "IDLE snapshot must be interactive")
	_expect(registry.get_indicator_snapshot(&"missing") == null, "missing ID must return null")


func _test_single_focus_and_clear_focus() -> void:
	var registry := WorldInteractionRegistry.new()
	registry.register_object(&"variable_stand", "Variable Stand", "Inspect", "E")
	registry.register_object(&"decision_gate", "Decision Gate", "Check", "E")
	registry.register_object(&"printer_station", "Printer", "Use", "E")
	registry.set_object_state(&"printer_station", INDICATOR_STATE.COMPLETE)

	var focus_events: Array[Dictionary] = []
	registry.focus_changed.connect(
		func(prev_id: StringName, current: InteractionIndicatorSnapshot) -> void:
			focus_events.append({"prev": prev_id, "current": current})
	)

	_expect(not registry.focus_object(&"unknown"), "focusing unknown object must fail")
	_expect(registry.focus_object(&"variable_stand"), "focusing variable_stand must succeed")
	_expect(
		registry.get_focused_object_id() == &"variable_stand", "focused ID must be variable_stand"
	)
	_expect(
		(
			registry.get_indicator_snapshot(&"variable_stand").indicator_state
			== INDICATOR_STATE.FOCUSED
		),
		"focused IDLE object must transition to FOCUSED"
	)

	_expect(registry.focus_object(&"decision_gate"), "focusing decision_gate must succeed")
	_expect(
		registry.get_indicator_snapshot(&"variable_stand").indicator_state == INDICATOR_STATE.IDLE,
		"previous focused object must return to IDLE"
	)
	_expect(
		(
			registry.get_indicator_snapshot(&"decision_gate").indicator_state
			== INDICATOR_STATE.FOCUSED
		),
		"new focused object must become FOCUSED"
	)

	# Focusing a COMPLETE object keeps its COMPLETE state rather than overwriting with FOCUSED.
	_expect(registry.focus_object(&"printer_station"), "focusing COMPLETE object must succeed")
	_expect(
		(
			registry.get_indicator_snapshot(&"printer_station").indicator_state
			== INDICATOR_STATE.COMPLETE
		),
		"COMPLETE state must be preserved on focus"
	)

	registry.clear_focus()
	_expect(registry.get_focused_object_id() == &"", "clear_focus must reset focused ID")
	_expect(
		(
			registry.get_indicator_snapshot(&"printer_station").indicator_state
			== INDICATOR_STATE.COMPLETE
		),
		"clear_focus must preserve COMPLETE state"
	)
	_expect(focus_events.size() == 4, "focus_changed must emit for each transition and clear")


func _test_select_focused_interactive_and_blocked() -> void:
	var registry := WorldInteractionRegistry.new()
	registry.register_object(&"run_console", "RUN Console", "Run", "E")
	registry.register_object(&"locked_cabinet", "Filing Cabinet", "Open", "E")
	registry.set_object_state(&"locked_cabinet", INDICATOR_STATE.LOCKED, "Requires clearance")

	var triggered: Array[StringName] = []
	var blocked: Array[Dictionary] = []
	registry.interaction_triggered.connect(
		func(s: InteractionIndicatorSnapshot) -> void: triggered.append(s.object_id)
	)
	registry.interaction_blocked.connect(
		func(s: InteractionIndicatorSnapshot, reason: String) -> void:
			blocked.append({"id": s.object_id, "reason": reason})
	)

	_expect(registry.select_focused_object() == null, "selecting with no focus must return null")

	registry.focus_object(&"run_console")
	var selected := registry.select_focused_object()
	_expect(selected != null, "selecting interactive focused object must return snapshot")
	_expect(selected.indicator_state == INDICATOR_STATE.SELECTED, "state must become SELECTED")
	_expect(triggered == [&"run_console"], "interaction_triggered must emit for run_console")

	registry.focus_object(&"locked_cabinet")
	var blocked_snapshot := registry.select_focused_object()
	_expect(
		blocked_snapshot.indicator_state == INDICATOR_STATE.LOCKED,
		"selecting locked object must keep LOCKED state"
	)
	_expect(blocked.size() == 1, "interaction_blocked must emit for locked object")
	_expect(
		blocked[0]["reason"] == "Requires clearance",
		"interaction_blocked must carry the explicit lock reason"
	)


func _test_execution_lock_preserves_prior_and_individual_locks() -> void:
	var registry := WorldInteractionRegistry.new()
	registry.register_object(&"queue_rail", "Work Queue Rail", "Clip card", "E")
	registry.register_object(&"director_door", "Director Door", "Open", "E")
	registry.set_object_state(&"director_door", INDICATOR_STATE.LOCKED, "Staff only")
	registry.focus_object(&"queue_rail")

	registry.set_execution_lock(true, "Pip is running the queue")
	var rail_locked := registry.get_indicator_snapshot(&"queue_rail")
	var door_locked := registry.get_indicator_snapshot(&"director_door")
	_expect(rail_locked.indicator_state == INDICATOR_STATE.LOCKED, "rail must lock during run")
	_expect(rail_locked.lock_reason == "Pip is running the queue", "rail must carry run reason")
	_expect(door_locked.lock_reason == "Staff only", "individually locked object keeps its reason")

	# Late-registered objects during an active execution lock start locked.
	registry.register_object(&"late_prop", "Late Prop", "Inspect", "E")
	_expect(
		registry.get_indicator_snapshot(&"late_prop").indicator_state == INDICATOR_STATE.LOCKED,
		"late-registered object must obey active execution lock"
	)

	registry.set_execution_lock(false)
	_expect(
		registry.get_indicator_snapshot(&"queue_rail").indicator_state == INDICATOR_STATE.FOCUSED,
		"focused rail must restore to FOCUSED after execution unlock"
	)
	_expect(
		registry.get_indicator_snapshot(&"late_prop").indicator_state == INDICATOR_STATE.IDLE,
		"late-registered prop must restore to IDLE after execution unlock"
	)
	_expect(
		registry.get_indicator_snapshot(&"director_door").indicator_state == INDICATOR_STATE.LOCKED,
		"individually locked object must remain LOCKED after execution unlock"
	)


func _test_dynamic_adapter_binding_and_late_sync() -> void:
	var registry := WorldInteractionRegistry.new()
	registry.register_object(&"token_tray", "Token Tray", "Pick up", "E")
	registry.set_object_state(&"token_tray", INDICATOR_STATE.ERROR)

	var adapter := FakeIndicatorAdapter.new()
	_expect(
		not registry.bind_indicator_adapter(&"missing", adapter), "binding unknown object must fail"
	)
	_expect(
		not registry.bind_indicator_adapter(&"token_tray", RefCounted.new()),
		"adapter missing seam method must be rejected"
	)
	_expect(
		registry.bind_indicator_adapter(&"token_tray", adapter),
		"valid adapter must bind successfully"
	)
	_expect(
		(
			adapter.snapshots_received.size() == 1
			and adapter.snapshots_received[0].indicator_state == INDICATOR_STATE.ERROR
		),
		"late-bound adapter must immediately receive current snapshot"
	)

	registry.set_object_state(&"token_tray", INDICATOR_STATE.IDLE)
	_expect(
		(
			adapter.snapshots_received.size() == 2
			and adapter.snapshots_received[1].indicator_state == INDICATOR_STATE.IDLE
		),
		"adapter must receive subsequent state updates"
	)

	registry.unbind_indicator_adapter(&"token_tray")
	registry.set_object_state(&"token_tray", INDICATOR_STATE.COMPLETE)
	_expect(adapter.snapshots_received.size() == 2, "unbound adapter must stop receiving updates")


func _test_unregister_clears_focus_and_adapter() -> void:
	var registry := WorldInteractionRegistry.new()
	registry.register_object(&"temp_card", "Task Card", "Pick up", "E")
	registry.focus_object(&"temp_card")
	var unregistered_ids: Array[StringName] = []
	registry.object_unregistered.connect(func(id: StringName) -> void: unregistered_ids.append(id))

	_expect(registry.unregister_object(&"temp_card"), "unregister must succeed")
	_expect(not registry.has_object(&"temp_card"), "object must be removed")
	_expect(registry.get_focused_object_id() == &"", "focus must clear when focused object removed")
	_expect(unregistered_ids == [&"temp_card"], "object_unregistered must emit")


func _test_prompt_formatting() -> void:
	var idle_snapshot := InteractionIndicatorSnapshot.new(
		&"run_console", "RUN Console", "Run", "E", INDICATOR_STATE.IDLE
	)
	_expect(
		idle_snapshot.format_prompt_text() == "[E] Run - RUN Console",
		"interactive prompt format must include input hint, verb, and label"
	)

	var locked_snapshot := idle_snapshot.duplicate_with_state(
		INDICATOR_STATE.LOCKED, "Execution in progress"
	)
	_expect(
		locked_snapshot.format_prompt_text() == "Locked - Execution in progress (RUN Console)",
		"locked prompt format must include lock reason and label"
	)
