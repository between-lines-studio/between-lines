class_name FloorPredictionSync
extends RefCounted

## Builds expected floor predictions from the active code snippet, records
## sequential player predictions, and resyncs OutcomePredictionSession after Undo/Redo.

const CHALLENGE_LOADER = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")


static func setup_floor_predictions(
	floor_number: int,
	challenge_number: int,
	language_id: String,
	slots_by_id: Dictionary,
	state_slots_by_id: Dictionary,
	concept_registry: ConceptInteractionRegistry,
	state_visualizer: ObjectStateVisualizer,
	prediction_session: OutcomePredictionSession,
	run_console_id: StringName
) -> Array[TraceExecutionStep]:
	var data := CHALLENGE_LOADER.load_challenge(floor_number, challenge_number, language_id)
	var code_text := String(data.get("code", ""))
	var key_map: Dictionary = {}
	var label_map: Dictionary = {}
	for obj_id: StringName in slots_by_id.keys():
		if obj_id == run_console_id:
			continue
		var slot := slots_by_id[obj_id] as InteractableObjectSlot
		if slot != null and is_instance_valid(slot):
			label_map[obj_id] = slot.object_label
	for concept_snap: ConceptObjectSnapshot in concept_registry.get_all_snapshots():
		if concept_snap == null or concept_snap.object_id == run_console_id:
			continue
		if concept_snap.concept_key != &"":
			key_map[concept_snap.concept_key] = concept_snap.object_id
			if not label_map.has(concept_snap.object_id):
				label_map[concept_snap.object_id] = concept_snap.display_label
	for obj_id: StringName in slots_by_id.keys():
		var slot := slots_by_id[obj_id] as InteractableObjectSlot
		var code_name := _code_variable_for(slot, challenge_number)
		if not code_name.is_empty():
			key_map[StringName(code_name)] = obj_id
		var total_name := _code_variable_for(
			slot, challenge_number, RoomPropStock.TOTAL_VARIABLE_META
		)
		if not total_name.is_empty():
			key_map[StringName(total_name)] = RoomPropStock.total_anchor(slot.visual_root)

	var built := PuzzlePredictionBuilder.build_from_assignment_lines(code_text, key_map, label_map)
	var targets: Array[PredictionTarget] = built["targets"]
	var steps: Array[TraceExecutionStep] = built["steps"]

	if targets.is_empty():
		var fallback_ids := _pick_fallback_target_ids(
			state_slots_by_id, state_visualizer, run_console_id
		)
		for idx in fallback_ids.size():
			var obj_id := fallback_ids[idx]
			var label := String(label_map.get(obj_id, String(obj_id)))
			targets.append(
				PredictionTarget.new(
					obj_id,
					label,
					PredictionTarget.TargetKind.VARIABLE_VALUE,
					obj_id,
					PredictionTarget.FINAL_STEP_INDEX,
					idx + 1,
					"int",
					true
				)
			)
			steps.append(
				TraceExecutionStep.new(
					idx,
					idx + 1,
					obj_id,
					idx + 1,
					"%s = %d" % [label, idx + 1],
					ObjectStateSnapshot.VisualState.CHANGED,
					"Check %s" % label
				)
			)

	if targets.is_empty():
		return []
	prediction_session.begin_session(StringName("floor_%02d" % floor_number), targets)
	return steps


static func record_sequential_prediction(
	session: OutcomePredictionSession,
	expected_steps: Array[TraceExecutionStep],
	object_id: StringName,
	value: Variant
) -> void:
	var matching_targets: Array[PredictionTarget] = []
	for target in session.get_targets():
		var step_obj := (
			expected_steps[target.step_index].object_id
			if target.step_index >= 0 and target.step_index < expected_steps.size()
			else target.object_id
		)
		if step_obj == object_id:
			matching_targets.append(target)
	# A line keeps taking the object's value until it matches that line, so acting a line
	# out one piece at a time (1, 2, 3 for `x = 3`) still lands on it; then the next line starts.
	for target in matching_targets:
		var entry := session.get_entry(target.target_id)
		var expected: Variant = (
			expected_steps[target.step_index].expected_value
			if target.step_index >= 0 and target.step_index < expected_steps.size()
			else null
		)
		if entry == null or not _same_value(entry.predicted_value, expected):
			session.record_prediction(target.target_id, value)
			return
	if not matching_targets.is_empty():
		var last_target := matching_targets[matching_targets.size() - 1]
		session.record_prediction(last_target.target_id, value)
		return
	session.record_prediction_by_object(object_id, value)


static func resync_predictions_from_room(
	session: OutcomePredictionSession,
	expected_steps: Array[TraceExecutionStep],
	concept_registry: ConceptInteractionRegistry,
	concept_actions: RoomConceptActions
) -> void:
	if session == null or session.is_locked():
		return
	var targets := session.get_targets()
	if targets.is_empty():
		return
	session.begin_session(session.get_puzzle_id(), targets)
	for entry in concept_actions.get_recorded_steps():
		var raw_id := entry.get("object_id", &"") as StringName
		if raw_id == &"" or entry.get("action", &"") in TokenAndTrayActions.UNCONFIRMED_ACTIONS:
			continue
		var obj_id := RoomCodeValues.line_object_id(concept_actions, raw_id)
		var snap := concept_registry.get_concept_snapshot(obj_id)
		if snap == null:
			continue
		var logged: Variant = _logged_value(String(entry.get("text", "")))
		record_sequential_prediction(
			session, expected_steps, obj_id, logged if logged != null else snap.value_current
		)


static func capture_recorded_object_values(
	recorded_steps: Array[Dictionary],
	concept_registry: ConceptInteractionRegistry,
	concept_actions: RoomConceptActions,
	run_console_id: StringName
) -> Dictionary:
	var values: Dictionary = {}
	for entry in recorded_steps:
		var obj_id := entry.get("object_id", &"") as StringName
		if obj_id == &"" or obj_id == run_console_id:
			continue
		var snap := concept_registry.get_concept_snapshot(obj_id)
		if snap != null:
			values[obj_id] = snap.value_current
		elif concept_actions.get_prop_role(obj_id) == RoomConceptActions.PropRole.COUNTABLE:
			var chairs_snap := concept_registry.get_concept_snapshot_by_key(&"chairs")
			if chairs_snap != null:
				values[&"group_chairs"] = chairs_snap.value_current
	return values


static func _pick_fallback_target_ids(
	state_slots_by_id: Dictionary,
	state_visualizer: ObjectStateVisualizer,
	run_console_id: StringName
) -> Array[StringName]:
	var ids: Array[StringName] = []
	for obj_id: StringName in state_slots_by_id.keys():
		if obj_id == run_console_id:
			continue
		var snap := state_visualizer.get_state_snapshot(obj_id)
		if snap != null and (snap.concept_key == &"variable" or snap.concept_key == &"storage"):
			ids.append(obj_id)
		if ids.size() >= 3:
			break
	return ids


## The code variable a placed object names for this challenge (its code_variable meta, or
## another such meta), or "" when it has none.
static func _code_variable_for(
	slot: InteractableObjectSlot,
	challenge_id: int,
	meta: StringName = RoomCodeValues.CODE_VARIABLE_META
) -> String:
	if slot == null or not is_instance_valid(slot):
		return ""
	return RoomCodeValues.challenge_meta(slot.visual_root, meta, challenge_id)


static func _same_value(first: Variant, second: Variant) -> bool:
	return typeof(first) == typeof(second) and first == second


## The value a logged step ends with ("... └── badges = 2"), or null when it has none.
static func _logged_value(text: String) -> Variant:
	var tail := text.get_slice("=", text.get_slice_count("=") - 1).strip_edges()
	return int(tail) if text.contains("=") and tail.is_valid_int() else null
