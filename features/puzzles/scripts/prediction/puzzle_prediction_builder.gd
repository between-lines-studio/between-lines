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
