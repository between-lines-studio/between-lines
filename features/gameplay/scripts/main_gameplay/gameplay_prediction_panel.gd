class_name GameplayPredictionPanel
extends RefCounted

## Manages MainGameplay's PredictionInputDialog overlay, default floor
## prediction target setup, and confirm/clear/cancel callbacks.

var _overlay: CanvasLayer = null
var _dialog: PredictionInputDialog = null


func mount_on(host: MainGameplay) -> void:
	_overlay = CanvasLayer.new()
	_overlay.name = "PredictionOverlay"
	_overlay.layer = 15
	host.add_child(_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(center)

	_dialog = PredictionInputDialog.new()
	_dialog.name = "PredictionInputDialog"
	_dialog.prediction_confirmed.connect(
		func(obj_id: StringName, val: String) -> void: _on_confirmed(host, obj_id, val)
	)
	_dialog.prediction_cleared.connect(func(obj_id: StringName) -> void: _on_cleared(host, obj_id))
	_dialog.dialog_cancelled.connect(func() -> void: close(host))
	center.add_child(_dialog)


func is_open() -> bool:
	return _dialog != null and _dialog.visible


func open(
	host: MainGameplay, object_id: StringName, object_label: String, target_id: StringName
) -> void:
	if _dialog == null:
		return
	var target := host._prediction_session.get_target(target_id)
	var entry := host._prediction_session.get_entry(target_id)
	var existing_text := str(entry.predicted_value) if entry != null else ""
	var type_hint := target.value_type_hint if target != null else ""
	if host._player != null:
		host._player.set_input_enabled(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_dialog.open_for_target(object_id, object_label, existing_text, type_hint)


func close(host: MainGameplay) -> void:
	if _dialog != null:
		_dialog.close_dialog()
	if not host.is_sidebar_open():
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
		if host._player != null:
			host._player.set_input_enabled(true)


static func setup_default_floor_predictions(host: MainGameplay, puzzle_id: StringName) -> void:
	var target_ids := _pick_predictable_object_ids(host)
	if target_ids.is_empty():
		return
	var targets: Array[PredictionTarget] = []
	var steps: Array[TraceExecutionStep] = []
	for idx in target_ids.size():
		var obj_id := target_ids[idx]
		var slot := host._slots_by_id.get(obj_id) as InteractableObjectSlot
		var obj_label := slot.object_label if slot != null else String(obj_id)
		var expected_val := idx + 1
		targets.append(
			PredictionTarget.new(
				obj_id,
				obj_label,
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
				expected_val,
				"%s = %d" % [obj_label, expected_val],
				ObjectStateSnapshot.VisualState.CHANGED,
				"Check %s" % obj_label
			)
		)
	host.configure_floor_prediction_puzzle(puzzle_id, targets, steps, host._active_snippet_viewer)


func _on_confirmed(host: MainGameplay, object_id: StringName, raw_value: String) -> void:
	var target_id := host._prediction_session.resolve_target_id_for_object(object_id)
	var target := host._prediction_session.get_target(target_id)
	var type_hint := target.value_type_hint if target != null else ""
	var parsed: Variant = PredictionExecutionBridge.parse_predicted_value(raw_value, type_hint)
	if host._prediction_session.record_prediction_by_object(object_id, parsed):
		if host._state_visualizer.has_object(object_id):
			var line_num := target.line_number if target != null else 0
			host._state_visualizer.apply_step_update(
				object_id,
				parsed,
				line_num,
				ObjectStateSnapshot.VisualState.CHANGED,
				"Predicted: %s" % str(parsed)
			)
		if host._event_label != null:
			var label_text := target.target_label if target != null else String(object_id)
			host._event_label.text = (
				"Saved prediction: %s = %s (walk to RUN to test)" % [label_text, str(parsed)]
			)
	close(host)


func _on_cleared(host: MainGameplay, object_id: StringName) -> void:
	var target_id := host._prediction_session.resolve_target_id_for_object(object_id)
	if target_id != &"":
		host._prediction_session.clear_prediction(target_id)
	if host._state_visualizer.has_object(object_id):
		host._state_visualizer.apply_step_update(
			object_id, 0, 0, ObjectStateSnapshot.VisualState.IDLE, ""
		)
	if host._event_label != null:
		host._event_label.text = "Cleared prediction for %s" % String(object_id)
	close(host)


static func _pick_predictable_object_ids(host: MainGameplay) -> Array[StringName]:
	var targets: Array[StringName] = []
	for obj_id: StringName in host._state_slots_by_id.keys():
		if obj_id == host.RUN_CONSOLE_OBJECT_ID:
			continue
		var snap := host._state_visualizer.get_state_snapshot(obj_id)
		if snap != null and (snap.concept_key == &"variable" or snap.concept_key == &"storage"):
			targets.append(obj_id)
		if targets.size() >= 3:
			return targets
	for obj_id: StringName in host._state_slots_by_id.keys():
		if obj_id != host.RUN_CONSOLE_OBJECT_ID and not targets.has(obj_id):
			targets.append(obj_id)
		if targets.size() >= 3:
			break
	return targets
