class_name FloorConceptBinder
extends RefCounted

## Maps puzzle CodeSnippet / FloorConfig resources into ConceptInteractionRegistry
## objects so puzzle data drives interactive world concepts without hard-coding
## 3D scenes or asset paths.

const RUN_CONSOLE_OBJECT_ID := &"run_console"
const RUN_CONSOLE_KEY := &"run_console"
const RUN_CONSOLE_LABEL := "RUN Console"
const GATE_FLOW_KINDS: Array[String] = ["if", "elif", "else"]
const COUNTER_FLOW_KINDS: Array[String] = ["for", "while"]


static func populate_registry_from_snippet(
	snippet: CodeSnippet,
	registry: ConceptInteractionRegistry,
	include_run_console: bool = true,
	clear_existing: bool = true
) -> Array[StringName]:
	var registered_ids: Array[StringName] = []
	if snippet == null or registry == null:
		return registered_ids

	if clear_existing:
		registry.clear_all()

	var source_code := snippet.get_code()
	for variable in snippet.initial_variables:
		if variable == null or variable.name.strip_edges().is_empty():
			continue
		var snapshot := _build_variable_snapshot(variable, source_code)
		if registry.register_concept_object(snapshot):
			registered_ids.append(snapshot.object_id)

	var flow_index := 0
	for flow_node in snippet.control_flow:
		flow_index += 1
		if flow_node == null:
			continue
		var snapshot := _build_control_flow_snapshot(flow_node, flow_index)
		if snapshot == null:
			continue
		if registry.register_concept_object(snapshot):
			registered_ids.append(snapshot.object_id)

	if include_run_console:
		var console_snapshot := ConceptObjectSnapshot.new(
			RUN_CONSOLE_OBJECT_ID,
			ConceptObjectSnapshot.ConceptKind.CONTROL_CONSOLE,
			RUN_CONSOLE_KEY,
			RUN_CONSOLE_LABEL,
			"string",
			"ready",
			false,
			0,
			{"snippet_title": snippet.title}
		)
		if registry.register_concept_object(console_snapshot):
			registered_ids.append(console_snapshot.object_id)

	return registered_ids


static func parse_initial_value(raw_value: String, type_hint: String) -> Variant:
	var trimmed := raw_value.strip_edges()
	match type_hint.to_lower():
		"int":
			if trimmed.is_valid_int():
				return int(trimmed)
			return 0
		"float":
			if trimmed.is_valid_float():
				return float(trimmed)
			return 0.0
		"bool":
			return trimmed.to_lower() == "true"
		"string", "str":
			return _strip_quotes(trimmed)
		_:
			if trimmed.is_valid_int():
				return int(trimmed)
			if trimmed.is_valid_float():
				return float(trimmed)
			if trimmed.to_lower() == "true":
				return true
			if trimmed.to_lower() == "false":
				return false
			return _strip_quotes(trimmed)


static func _build_variable_snapshot(
	variable: CodeVariable, source_code: String
) -> ConceptObjectSnapshot:
	var var_name := variable.name.strip_edges()
	var object_id := StringName("var_%s" % var_name.to_lower())
	var concept_key := StringName(var_name)
	var is_const := _is_constant_declaration(var_name, source_code)
	var raw_initial := variable.initial_value.strip_edges()
	var parsed_initial: Variant = parse_initial_value(raw_initial, variable.type_hint)
	var metadata: Dictionary = {
		"description": variable.description,
		"raw_initial_expression": raw_initial,
	}
	var label := "Constant: %s" % var_name if is_const else "Variable: %s" % var_name
	return ConceptObjectSnapshot.new(
		object_id,
		ConceptObjectSnapshot.ConceptKind.VARIABLE,
		concept_key,
		label,
		variable.type_hint,
		parsed_initial,
		not is_const,
		variable.line,
		metadata
	)


static func _build_control_flow_snapshot(
	flow_node: ControlFlowNode, fallback_index: int
) -> ConceptObjectSnapshot:
	var kind_lower := flow_node.kind.strip_edges().to_lower()
	var line_suffix := str(flow_node.line) if flow_node.line > 0 else str(fallback_index)
	var metadata: Dictionary = {
		"kind": kind_lower,
		"condition": flow_node.condition,
		"depth": flow_node.depth,
		"description": flow_node.description,
	}

	if GATE_FLOW_KINDS.has(kind_lower):
		var gate_id := StringName("gate_%s_line_%s" % [kind_lower, line_suffix])
		var gate_label := (
			"Decision Gate (%s %s)" % [kind_lower, flow_node.condition]
			if not flow_node.condition.is_empty()
			else "Decision Gate (%s)" % kind_lower
		)
		return ConceptObjectSnapshot.new(
			gate_id,
			ConceptObjectSnapshot.ConceptKind.GATE,
			gate_id,
			gate_label,
			"bool",
			false,
			true,
			flow_node.line,
			metadata
		)

	if COUNTER_FLOW_KINDS.has(kind_lower):
		metadata["min"] = 0
		var counter_id := StringName("counter_%s_line_%s" % [kind_lower, line_suffix])
		var counter_label := (
			"Loop Counter (%s %s)" % [kind_lower, flow_node.condition]
			if not flow_node.condition.is_empty()
			else "Loop Counter (%s)" % kind_lower
		)
		return ConceptObjectSnapshot.new(
			counter_id,
			ConceptObjectSnapshot.ConceptKind.COUNTER,
			counter_id,
			counter_label,
			"int",
			0,
			true,
			flow_node.line,
			metadata
		)

	return null


static func _is_constant_declaration(var_name: String, source_code: String) -> bool:
	if (
		var_name.length() > 1
		and var_name == var_name.to_upper()
		and var_name != var_name.to_lower()
	):
		return true
	if source_code.is_empty():
		return false
	for raw_line in source_code.split("\n"):
		var line := raw_line.strip_edges()
		if line.begins_with("const %s" % var_name):
			return true
	return false


static func _strip_quotes(text: String) -> String:
	if text.length() >= 2:
		var starts_double := text.begins_with('"') and text.ends_with('"')
		var starts_single := text.begins_with("'") and text.ends_with("'")
		if starts_double or starts_single:
			return text.substr(1, text.length() - 2)
	return text
