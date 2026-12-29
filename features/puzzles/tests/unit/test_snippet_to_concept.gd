extends SceneTree

## Headless unit tests for FloorConceptBinder bridging CodeSnippet / FloorConfig
## into ConceptInteractionRegistry.

const CONCEPT_KIND := ConceptObjectSnapshot.ConceptKind

var _failures: Array[String] = []


func _initialize() -> void:
	_test_populate_from_floor_config_variables_and_const()
	_test_populate_control_flow_gates_and_counters()
	_test_clear_existing_and_optional_run_console()

	if _failures.is_empty():
		print("FloorConceptBinder tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _make_variable(
	var_name: String, type_hint: String, initial_value: String, line: int
) -> CodeVariable:
	var variable := CodeVariable.new()
	variable.name = var_name
	variable.type_hint = type_hint
	variable.initial_value = initial_value
	variable.line = line
	return variable


func _make_flow(kind: String, condition: String, line: int, depth: int = 0) -> ControlFlowNode:
	var node := ControlFlowNode.new()
	node.kind = kind
	node.condition = condition
	node.line = line
	node.depth = depth
	return node


func _test_populate_from_floor_config_variables_and_const() -> void:
	var floor_config := FloorConfig.new()
	floor_config.floor_number = 1
	floor_config.title = "Floor 1 - Variables"
	floor_config.code = (
		"\n"
		. join(
			[
				"var starting_score: int = 0",
				"var bonus_points: int = 5",
				"const TARGET_SCORE: int = 10",
			]
		)
	)
	floor_config.initial_variables = [
		_make_variable("starting_score", "int", "0", 1),
		_make_variable("bonus_points", "int", "5", 2),
		_make_variable("TARGET_SCORE", "int", "10", 3),
	]

	var interaction_registry := WorldInteractionRegistry.new()
	var concept_registry := ConceptInteractionRegistry.new(interaction_registry)
	var registered_ids := FloorConceptBinder.populate_registry_from_snippet(
		floor_config, concept_registry
	)

	_expect(registered_ids.size() == 4, "3 variables + RUN console must register")
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"bonus_points").value_current == 5,
		"bonus_points must parse as int 5"
	)
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"bonus_points").is_mutable,
		"var bonus_points must be mutable"
	)
	_expect(
		not concept_registry.get_concept_snapshot_by_key(&"TARGET_SCORE").is_mutable,
		"const TARGET_SCORE must be immutable"
	)
	_expect(
		concept_registry.has_concept_object(FloorConceptBinder.RUN_CONSOLE_OBJECT_ID),
		"RUN console must be registered by default"
	)
	_expect(
		interaction_registry.has_object(&"var_bonus_points"),
		"binder-registered variables must mirror into WorldInteractionRegistry"
	)


func _test_populate_control_flow_gates_and_counters() -> void:
	var snippet := CodeSnippet.new()
	snippet.title = "Conditionals and Loops"
	snippet.initial_variables = [_make_variable("score", "int", "7", 1)]
	snippet.control_flow = [
		_make_flow("if", "score >= 10", 2),
		_make_flow("elif", "score >= 5", 4),
		_make_flow("for", "i in range(3)", 6),
	]

	var registry := ConceptInteractionRegistry.new()
	FloorConceptBinder.populate_registry_from_snippet(snippet, registry, false)

	var if_gate := registry.get_concept_snapshot(&"gate_if_line_2")
	var elif_gate := registry.get_concept_snapshot(&"gate_elif_line_4")
	var for_counter := registry.get_concept_snapshot(&"counter_for_line_6")

	_expect(if_gate != null and if_gate.concept_kind == CONCEPT_KIND.GATE, "if must map to GATE")
	_expect(if_gate.value_current == false, "gate must start closed (false)")
	_expect(
		if_gate.metadata.get("condition") == "score >= 10",
		"gate metadata must retain condition expression"
	)
	_expect(
		elif_gate != null and elif_gate.concept_kind == CONCEPT_KIND.GATE, "elif must map to GATE"
	)
	_expect(
		for_counter != null and for_counter.concept_kind == CONCEPT_KIND.COUNTER,
		"for must map to COUNTER"
	)
	_expect(for_counter.value_current == 0, "counter must start at 0")
	_expect(for_counter.metadata.get("min") == 0, "counter must enforce min bound 0")


func _test_clear_existing_and_optional_run_console() -> void:
	var registry := ConceptInteractionRegistry.new()
	registry.register_concept_object(
		ConceptObjectSnapshot.new(&"stale_var", CONCEPT_KIND.VARIABLE, &"stale", "Stale", "int", 1)
	)

	var snippet := CodeSnippet.new()
	snippet.title = "Fresh Floor"
	snippet.initial_variables = [_make_variable("flag", "bool", "true", 1)]

	var ids := FloorConceptBinder.populate_registry_from_snippet(snippet, registry, false, true)
	_expect(
		not registry.has_concept_object(&"stale_var"), "clear_existing must remove prior objects"
	)
	_expect(ids == [&"var_flag"], "only fresh variable must register when run console disabled")
	_expect(
		registry.get_concept_snapshot_by_key(&"flag").value_current == true,
		"bool literal true must parse to true"
	)
