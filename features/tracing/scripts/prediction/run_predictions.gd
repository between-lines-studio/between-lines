class_name PredictionExecutionBridge
extends RefCounted

## Connects OutcomePredictionSession (BLS-25) to TraceExecutionRunner (BLS-31).
## Enforces that predictions are submitted before execution runs, orders Pip's
## route by shortest travel distance, and supplies predicted values for
## background validation against expected snippet values.


static func try_run_predictions(
	session: OutcomePredictionSession,
	runner: TraceExecutionRunner,
	expected_steps: Array[TraceExecutionStep],
	object_positions: Dictionary = {},
	pip_start_position: Vector3 = Vector3.ZERO,
	extra_player_actions: Dictionary = {},
	preserve_step_order: bool = true
) -> Dictionary:
	if session == null or runner == null or expected_steps.is_empty() or runner.is_running():
		return _build_result(false, "invalid_state", [], null, [])

	var submission := session.submit_prediction()
	if submission == null:
		return _build_result(
			false, "missing_predictions", session.get_missing_required_target_ids(), null, []
		)

	var player_actions := build_player_actions(submission)
	for key in extra_player_actions.keys():
		if not player_actions.has(key):
			player_actions[key] = extra_player_actions[key]
	var ordered_steps: Array[TraceExecutionStep] = (
		expected_steps.duplicate()
		if preserve_step_order
		else PredictionRoutePlanner.order_steps_by_shortest_distance(
			expected_steps, object_positions, pip_start_position
		)
	)

	runner.configure_trace(ordered_steps, player_actions)
	if not runner.start_run():
		return _build_result(false, "runner_failed", [], submission, ordered_steps)

	return _build_result(true, "", [], submission, ordered_steps)


static func build_player_actions(submission: PredictionSubmission) -> Dictionary:
	var actions: Dictionary = {}
	if submission == null:
		return actions
	for entry in submission.entries:
		if entry == null:
			continue
		if entry.object_id != &"":
			actions[entry.object_id] = entry.predicted_value
		if entry.step_index >= 0:
			actions[entry.step_index] = entry.predicted_value
	return actions


static func parse_predicted_value(raw_text: String, value_type_hint: String = "") -> Variant:
	var trimmed := raw_text.strip_edges()
	var hint := value_type_hint.strip_edges().to_lower()

	if hint == "int" or (hint.is_empty() and trimmed.is_valid_int()):
		if trimmed.is_valid_int():
			return int(trimmed)
	if hint == "float" or (hint.is_empty() and trimmed.is_valid_float()):
		if trimmed.is_valid_float():
			return float(trimmed)
	if (
		hint == "bool"
		or (hint.is_empty() and (trimmed.to_lower() == "true" or trimmed.to_lower() == "false"))
	):
		var lowered := trimmed.to_lower()
		if lowered == "true":
			return true
		if lowered == "false":
			return false
	return trimmed


static func _build_result(
	started: bool,
	reason: String,
	missing_target_ids: Array[StringName],
	submission: PredictionSubmission,
	ordered_steps: Array[TraceExecutionStep]
) -> Dictionary:
	return {
		"started": started,
		"reason": reason,
		"missing_target_ids": missing_target_ids,
		"submission": submission,
		"ordered_steps": ordered_steps,
	}
