extends SceneTree

## Headless unit tests for ConceptInteractionRegistry and ConceptObjectSnapshot.

const CONCEPT_KIND := ConceptObjectSnapshot.ConceptKind
const ACTION := ConceptInteractionRegistry.InteractionAction
const INDICATOR_STATE := InteractionIndicatorSnapshot.IndicatorState

var _failures: Array[String] = []


class FakeConceptAdapter:
	extends RefCounted

	var snapshots_received: Array[ConceptObjectSnapshot] = []

	func apply_concept_snapshot(snapshot: ConceptObjectSnapshot) -> void:
		snapshots_received.append(snapshot)


func _initialize() -> void:
	_test_registration_and_lookup()
	_test_variable_token_and_const_immutability()
	_test_counter_bounds_and_gate_toggle()
	_test_control_console_trigger()
	_test_bls32_interaction_lock_and_runtime_override()
	_test_state_table_and_reset_all()
	_test_dynamic_adapter_binding_and_late_sync()
	_test_state_summary_formatting()

	if _failures.is_empty():
		print("ConceptInteractionRegistry tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_registration_and_lookup() -> void:
	var registry := ConceptInteractionRegistry.new()
	var registered: Array[ConceptObjectSnapshot] = []
	registry.concept_object_registered.connect(
		func(snapshot: ConceptObjectSnapshot) -> void: registered.append(snapshot)
	)

	var invalid_empty := ConceptObjectSnapshot.new(&"", CONCEPT_KIND.VARIABLE, &"score")
	_expect(not registry.register_concept_object(invalid_empty), "empty object_id must fail")

	var score_snapshot := ConceptObjectSnapshot.new(
		&"var_score", CONCEPT_KIND.VARIABLE, &"score", "Score Stand", "int", 7, true, 2
	)
	_expect(registry.register_concept_object(score_snapshot), "valid concept must register")
	_expect(
		not registry.register_concept_object(score_snapshot), "duplicate object_id must be rejected"
	)

	var duplicate_key := ConceptObjectSnapshot.new(
		&"var_score_2", CONCEPT_KIND.VARIABLE, &"score", "Duplicate Key", "int", 0
	)
	_expect(
		not registry.register_concept_object(duplicate_key),
		"duplicate concept_key must be rejected"
	)

	_expect(registry.has_concept_object(&"var_score"), "has_concept_object must be true")
	_expect(registry.has_concept_key(&"score"), "has_concept_key must be true")
	_expect(registered.size() == 1, "concept_object_registered must emit once")
	_expect(
		registry.get_concept_snapshot_by_key(&"score").value_current == 7,
		"lookup by concept_key must return current value"
	)

	_expect(registry.unregister_concept_object(&"var_score"), "unregister must succeed")
	_expect(not registry.has_concept_object(&"var_score"), "object must be removed")
	_expect(not registry.has_concept_key(&"score"), "concept_key lookup must be removed")


func _test_variable_token_and_const_immutability() -> void:
	var registry := ConceptInteractionRegistry.new()
	var bonus_token := ConceptObjectSnapshot.new(
		&"token_bonus", CONCEPT_KIND.TOKEN, &"bonus_points", "Bonus Token", "int", 5, true, 3
	)
	var target_const := ConceptObjectSnapshot.new(
		&"var_target",
		CONCEPT_KIND.VARIABLE,
		&"TARGET_SCORE",
		"Target Constant",
		"int",
		10,
		false,
		4
	)
	registry.register_concept_object(bonus_token)
	registry.register_concept_object(target_const)

	var rejections: Array[String] = []
	registry.concept_action_rejected.connect(
		func(_id: StringName, _action: int, reason: String) -> void: rejections.append(reason)
	)

	_expect(
		registry.perform_player_action(&"token_bonus", ACTION.SET_VALUE, 12),
		"valid int SET_VALUE on token must succeed"
	)
	_expect(
		registry.get_concept_snapshot(&"token_bonus").value_current == 12,
		"token value must update to 12"
	)
	_expect(
		not registry.perform_player_action(&"token_bonus", ACTION.SET_VALUE, "not_an_int"),
		"type-mismatched SET_VALUE must fail"
	)
	_expect(
		not registry.perform_player_action(&"var_target", ACTION.SET_VALUE, 99),
		"SET_VALUE on const variable must fail"
	)
	_expect(
		registry.perform_player_action(&"var_target", ACTION.INSPECT),
		"INSPECT on const variable must succeed"
	)
	_expect(
		registry.get_concept_snapshot(&"var_target").value_current == 10,
		"const value must remain 10"
	)
	_expect(rejections.size() == 2, "two rejected actions must emit concept_action_rejected")


func _test_counter_bounds_and_gate_toggle() -> void:
	var registry := ConceptInteractionRegistry.new()
	var loop_counter := ConceptObjectSnapshot.new(
		&"counter_loop",
		CONCEPT_KIND.COUNTER,
		&"loop_i",
		"Loop Counter",
		"int",
		0,
		true,
		4,
		{"min": 0, "max": 2}
	)
	var branch_gate := ConceptObjectSnapshot.new(
		&"gate_if",
		CONCEPT_KIND.GATE,
		&"gate_line_3",
		"Decision Gate",
		"bool",
		false,
		true,
		3,
		{"condition": "score >= 10"}
	)
	registry.register_concept_object(loop_counter)
	registry.register_concept_object(branch_gate)

	_expect(
		not registry.perform_player_action(&"counter_loop", ACTION.DECREMENT),
		"decrement below min bound must fail"
	)
	_expect(
		registry.perform_player_action(&"counter_loop", ACTION.INCREMENT),
		"first increment must succeed"
	)
	_expect(
		registry.perform_player_action(&"counter_loop", ACTION.INCREMENT),
		"second increment must succeed"
	)
	_expect(
		not registry.perform_player_action(&"counter_loop", ACTION.INCREMENT),
		"increment above max bound must fail"
	)
	_expect(
		registry.get_concept_snapshot(&"counter_loop").value_current == 2,
		"counter must stay at max bound 2"
	)

	_expect(
		registry.perform_player_action(&"gate_if", ACTION.TOGGLE_GATE), "toggling gate must succeed"
	)
	_expect(
		registry.get_concept_snapshot(&"gate_if").value_current == true,
		"gate must become open (true)"
	)
	_expect(
		not registry.perform_player_action(&"counter_loop", ACTION.TOGGLE_GATE),
		"toggling a counter must be rejected"
	)


func _test_control_console_trigger() -> void:
	var registry := ConceptInteractionRegistry.new()
	var console := ConceptObjectSnapshot.new(
		&"run_console",
		CONCEPT_KIND.CONTROL_CONSOLE,
		&"run_console",
		"RUN Console",
		"string",
		"ready",
		false
	)
	registry.register_concept_object(console)

	var triggered: Array[StringName] = []
	registry.concept_action_performed.connect(
		func(snapshot: ConceptObjectSnapshot, action: int) -> void:
			if action == ACTION.TRIGGER_CONSOLE:
				triggered.append(snapshot.object_id)
	)

	_expect(
		registry.perform_player_action(&"run_console", ACTION.TRIGGER_CONSOLE),
		"triggering RUN console must succeed"
	)
	_expect(
		not registry.perform_player_action(&"run_console", ACTION.SET_VALUE, "running"),
		"SET_VALUE on control console must be rejected"
	)
	_expect(triggered == [&"run_console"], "console trigger must emit concept_action_performed")


func _test_bls32_interaction_lock_and_runtime_override() -> void:
	var interaction_registry := WorldInteractionRegistry.new()
	var concept_registry := ConceptInteractionRegistry.new(interaction_registry)
	var score_snapshot := ConceptObjectSnapshot.new(
		&"var_score", CONCEPT_KIND.VARIABLE, &"score", "Score Stand", "int", 0
	)
	concept_registry.register_concept_object(score_snapshot)

	_expect(
		interaction_registry.has_object(&"var_score"),
		"concept registration must mirror into WorldInteractionRegistry"
	)

	interaction_registry.set_execution_lock(true, "Pip is tracing line 3")
	var blocked_reasons: Array[String] = []
	concept_registry.concept_action_rejected.connect(
		func(_id: StringName, _action: int, reason: String) -> void: blocked_reasons.append(reason)
	)

	_expect(
		not concept_registry.perform_player_action(&"var_score", ACTION.SET_VALUE, 5),
		"player mutation must be blocked during execution lock"
	)
	_expect(
		blocked_reasons == ["Pip is tracing line 3"],
		"rejection must surface BLS-32 execution lock reason"
	)
	_expect(
		concept_registry.apply_runtime_value(&"score", 42),
		"runtime value update must succeed while execution lock is active"
	)
	_expect(
		concept_registry.get_concept_snapshot(&"var_score").value_current == 42,
		"runtime update must apply new value"
	)

	interaction_registry.set_execution_lock(false)
	_expect(
		concept_registry.perform_player_action(&"var_score", ACTION.SET_VALUE, 7),
		"player mutation must succeed after execution unlock"
	)

	interaction_registry.set_object_state(&"var_score", INDICATOR_STATE.IN_USE)
	_expect(
		not concept_registry.perform_player_action(&"var_score", ACTION.SET_VALUE, 8),
		"player mutation must be blocked while object is IN_USE"
	)


func _test_state_table_and_reset_all() -> void:
	var registry := ConceptInteractionRegistry.new()
	registry.register_concept_object(
		ConceptObjectSnapshot.new(&"var_a", CONCEPT_KIND.VARIABLE, &"a", "A", "int", 1)
	)
	registry.register_concept_object(
		ConceptObjectSnapshot.new(&"gate_b", CONCEPT_KIND.GATE, &"gate_b", "Gate B", "bool", false)
	)
	registry.apply_runtime_value(&"a", 9)
	registry.apply_runtime_value(&"gate_b", true)

	var state_before_reset := registry.capture_state_table()
	_expect(state_before_reset.get(&"a") == 9, "state table must capture updated variable value")
	_expect(state_before_reset.get(&"gate_b") == true, "state table must capture gate state")

	registry.reset_all_concepts()
	var state_after_reset := registry.capture_state_table()
	_expect(state_after_reset.get(&"a") == 1, "reset_all_concepts must restore variable initial")
	_expect(state_after_reset.get(&"gate_b") == false, "reset_all_concepts must restore gate")


func _test_dynamic_adapter_binding_and_late_sync() -> void:
	var registry := ConceptInteractionRegistry.new()
	registry.register_concept_object(
		ConceptObjectSnapshot.new(&"var_total", CONCEPT_KIND.VARIABLE, &"total", "Total", "int", 0)
	)
	registry.apply_runtime_value(&"total", 15)

	var adapter := FakeConceptAdapter.new()
	_expect(
		not registry.bind_concept_adapter(&"missing", adapter), "binding unknown object must fail"
	)
	_expect(
		not registry.bind_concept_adapter(&"var_total", RefCounted.new()),
		"adapter missing apply_concept_snapshot must be rejected"
	)
	_expect(registry.bind_concept_adapter(&"var_total", adapter), "valid adapter must bind")
	_expect(
		(
			adapter.snapshots_received.size() == 1
			and adapter.snapshots_received[0].value_current == 15
		),
		"late-bound adapter must immediately receive current snapshot"
	)

	registry.apply_runtime_value(&"total", 20)
	_expect(
		(
			adapter.snapshots_received.size() == 2
			and adapter.snapshots_received[1].value_current == 20
		),
		"bound adapter must receive subsequent updates"
	)

	registry.unbind_concept_adapter(&"var_total")
	registry.apply_runtime_value(&"total", 25)
	_expect(adapter.snapshots_received.size() == 2, "unbound adapter must stop receiving updates")


func _test_state_summary_formatting() -> void:
	var var_snap := ConceptObjectSnapshot.new(
		&"var_x", CONCEPT_KIND.VARIABLE, &"total_score", "Total", "int", 5, true
	)
	_expect(var_snap.format_state_summary() == "total_score = 5", "variable summary must match")

	var const_snap := ConceptObjectSnapshot.new(
		&"var_target", CONCEPT_KIND.VARIABLE, &"TARGET_SCORE", "Target", "int", 10, false
	)
	_expect(
		const_snap.format_state_summary() == "TARGET_SCORE = 10 (const)",
		"const summary must include (const)"
	)

	var gate_snap := ConceptObjectSnapshot.new(
		&"gate_1",
		CONCEPT_KIND.GATE,
		&"gate_1",
		"Gate",
		"bool",
		true,
		true,
		3,
		{"condition": "x > 5"}
	)
	_expect(
		gate_snap.format_state_summary() == "Gate [x > 5]: OPEN",
		"gate summary must include condition and OPEN/CLOSED state"
	)
