class_name PuzzlePredictionBuilder
extends RefCounted

## Bridges CodeSnippet and FloorConfig resources into PredictionTarget arrays
## consumed by OutcomePredictionSession without coupling features/tracing to
## features/puzzles.


static func build_target_from_variable(
	variable: CodeVariable,
	object_id: StringName = &"",
	step_index: int = PredictionTarget.FINAL_STEP_INDEX,
	is_required: bool = true
) -> PredictionTarget:
	if variable == null:
		return null
	var variable_name := variable.name.strip_edges()
	if variable_name.is_empty():
		return null
	return PredictionTarget.new(
		StringName(variable_name),
		variable_name,
		PredictionTarget.TargetKind.VARIABLE_VALUE,
		object_id,
		step_index,
		variable.line,
		variable.type_hint,
		is_required
	)


static func build_targets_from_snippet(
	snippet: CodeSnippet, object_bindings: Dictionary = {}, target_names: Array[String] = []
) -> Array[PredictionTarget]:
	var targets: Array[PredictionTarget] = []
	if snippet == null:
		return targets

	var filter_active := not target_names.is_empty()
	var seen_ids: Dictionary = {}

	for variable in snippet.initial_variables:
		if variable == null:
			continue
		var variable_name := variable.name.strip_edges()
		if variable_name.is_empty():
			continue
		if filter_active and not target_names.has(variable_name):
			continue

		var target_id := StringName(variable_name)
		if seen_ids.has(target_id):
			continue
		seen_ids[target_id] = true

		var bound_object_id := _resolve_object_binding(object_bindings, variable_name, target_id)
		targets.append(build_target_from_variable(variable, bound_object_id))

	return targets


static func _resolve_object_binding(
	object_bindings: Dictionary, variable_name: String, target_id: StringName
) -> StringName:
	if object_bindings.has(target_id):
		return StringName(object_bindings[target_id])
	if object_bindings.has(variable_name):
		return StringName(object_bindings[variable_name])
	return &""


## Parses simple assignment lines (e.g. `badges = 2`, `let guests = 0;`) into
## paired `PredictionTarget` and `TraceExecutionStep` arrays bound to matching
## concept objects in `concept_keys_to_object_ids` (concept_key -> object_id).
static func build_from_assignment_lines(
	snippet_text: String, concept_keys_to_object_ids: Dictionary, object_labels: Dictionary = {}
) -> Dictionary:
	var targets: Array[PredictionTarget] = []
	var steps: Array[TraceExecutionStep] = []
	var counts_by_key: Dictionary = {}
	var values_so_far: Dictionary = {}
	var raw_lines := snippet_text.split("\n")

	for line_idx in raw_lines.size():
		var parsed := _parse_simple_assignment(raw_lines[line_idx])
		if parsed.is_empty():
			continue
		var var_name := String(parsed["name"])
		if bool(parsed.get("is_expression", false)):
			var evaluated: Variant = _evaluate(String(parsed["value"]), values_so_far)
			if evaluated != null:
				parsed["value"] = evaluated
				parsed["type_hint"] = _type_hint_of(evaluated)
		values_so_far[var_name] = parsed["value"]
		var key := StringName(var_name)
		if not concept_keys_to_object_ids.has(key):
			continue
		var object_id := StringName(concept_keys_to_object_ids[key])
		if object_id == &"":
			continue

		var occurrence := int(counts_by_key.get(key, 0)) + 1
		counts_by_key[key] = occurrence
		var target_id := key if occurrence == 1 else StringName("%s_%d" % [var_name, occurrence])
		var bound_obj_id := object_id if occurrence == 1 else &""

		var expected_val: Variant = parsed["value"]
		var type_hint := String(parsed["type_hint"])
		var label := String(object_labels.get(object_id, var_name))
		var line_num := line_idx + 1
		var step_idx := steps.size()

		targets.append(
			PredictionTarget.new(
				target_id,
				label,
				PredictionTarget.TargetKind.VARIABLE_VALUE,
				bound_obj_id,
				step_idx,
				line_num,
				type_hint,
				true
			)
		)
		steps.append(
			TraceExecutionStep.new(
				step_idx,
				line_num,
				object_id,
				expected_val,
				"%s = %s" % [var_name, str(expected_val)],
				ObjectStateSnapshot.VisualState.CHANGED,
				"Check %s" % var_name
			)
		)

	return {"targets": targets, "steps": steps}


static func _parse_simple_assignment(raw_line: String) -> Dictionary:
	var line := raw_line.strip_edges()
	if line.is_empty() or line.begins_with("#") or line.begins_with("//"):
		return {}
	if line.ends_with(";"):
		line = line.substr(0, line.length() - 1).strip_edges()
	var eq_idx := line.find("=")
	if eq_idx <= 0 or line.find("==") == eq_idx:
		return {}

	var lhs := line.substr(0, eq_idx).strip_edges()
	var rhs := line.substr(eq_idx + 1).strip_edges()
	if lhs.is_empty() or rhs.is_empty():
		return {}

	for prefix in ["let ", "const ", "var "]:
		if lhs.begins_with(prefix):
			lhs = lhs.substr(prefix.length()).strip_edges()
			break
	var colon_idx := lhs.find(":")
	if colon_idx > 0:
		lhs = lhs.substr(0, colon_idx).strip_edges()
	if lhs.is_empty() or lhs.contains(" "):
		return {}

	var type_hint := "String"
	var parsed_val: Variant = rhs
	var is_expression := false
	if rhs.is_valid_int():
		type_hint = "int"
		parsed_val = int(rhs)
	elif rhs.is_valid_float():
		type_hint = "float"
		parsed_val = float(rhs)
	elif rhs.to_lower() == "true" or rhs.to_lower() == "false":
		type_hint = "bool"
		parsed_val = rhs.to_lower() == "true"
	elif rhs.begins_with('"') or rhs.begins_with("'"):
		parsed_val = rhs.trim_prefix('"').trim_suffix('"').trim_prefix("'").trim_suffix("'")
	else:
		is_expression = true

	return {
		"name": lhs, "value": parsed_val, "type_hint": type_hint, "is_expression": is_expression
	}


## Evaluates an expression line such as `stock + 2` with the values set by earlier lines;
## null when it uses a name not set yet or is not plain arithmetic or logic.
static func _evaluate(source: String, values: Dictionary) -> Variant:
	var text := source.replace("True", "true").replace("False", "false")
	var expression := Expression.new()
	if expression.parse(text, PackedStringArray(values.keys())) != OK:
		return null
	var result: Variant = expression.execute(values.values(), null, false, true)
	return null if expression.has_execute_failed() else result


static func _type_hint_of(value: Variant) -> String:
	match typeof(value):
		TYPE_INT:
			return "int"
		TYPE_FLOAT:
			return "float"
		TYPE_BOOL:
			return "bool"
	return "String"
