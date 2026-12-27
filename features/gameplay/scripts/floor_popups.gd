class_name FloorPredictionOverlays
extends RefCounted

## Owns the PredictionInputDialog (for INPUT_NEEDED counters) and the post-run
## OfficeConfirmMemo result modal mounted on a floor runtime host.

signal counter_value_confirmed(object_id: StringName, raw_value: String)
signal counter_value_cleared(object_id: StringName)
signal counter_input_closed
signal result_modal_retry
signal result_modal_quit

const INPUT_DIALOG_PATH := "res://features/ui/scenes/ui/components/prediction_input_dialog.tscn"

var _counter_input_dialog: PredictionInputDialog = null
var _result_modal: OfficeConfirmMemo = null
var _thought_bubble_root: Node3D = null
var _thought_bubble_label: Label3D = null


func mount_on(host: Node) -> void:
	var input_layer := CanvasLayer.new()
	input_layer.name = "CounterInputLayer"
	input_layer.layer = 17
	host.add_child(input_layer)

	var packed_dialog := ResourceLoader.load(INPUT_DIALOG_PATH) as PackedScene
	_counter_input_dialog = (
		packed_dialog.instantiate() as PredictionInputDialog
		if packed_dialog != null
		else PredictionInputDialog.new()
	)
	_counter_input_dialog.name = "CounterInputDialog"
	_counter_input_dialog.prediction_confirmed.connect(_on_input_confirmed)
	_counter_input_dialog.prediction_cleared.connect(_on_input_cleared)
	_counter_input_dialog.dialog_cancelled.connect(_on_input_cancelled)
	input_layer.add_child(_counter_input_dialog)

	var modal_layer := CanvasLayer.new()
	modal_layer.name = "TraceResultModalLayer"
	modal_layer.layer = 18
	host.add_child(modal_layer)

	_result_modal = OfficeConfirmMemo.new()
	_result_modal.name = "TraceResultModal"
	_result_modal.title_text = "NOT QUITE!"
	_result_modal.body_text = ""
	_result_modal.cancel_text = "RETRY"
	_result_modal.confirm_text = "QUIT"
	_result_modal.cancel_icon = &"back"
	_result_modal.confirm_icon = &"exit"
	_result_modal.cancelled.connect(result_modal_retry.emit)
	_result_modal.confirmed.connect(result_modal_quit.emit)
	modal_layer.add_child(_result_modal)


func is_any_open() -> bool:
	return is_input_open() or is_result_open()


func update_group_count_bubble(
	player: Node3D, group_key: StringName, count: int, is_active: bool
) -> void:
	if not is_active or count < 0 or player == null or not is_instance_valid(player):
		if _thought_bubble_root != null and is_instance_valid(_thought_bubble_root):
			_thought_bubble_root.visible = false
		return
	if _thought_bubble_root == null or not is_instance_valid(_thought_bubble_root):
		_build_thought_bubble(player)
	elif _thought_bubble_root.get_parent() != player:
		_thought_bubble_root.reparent(player, false)
	_thought_bubble_label.text = "%s = %d" % [String(group_key), count]
	_thought_bubble_root.visible = true


func _build_thought_bubble(player: Node3D) -> void:
	_thought_bubble_root = Node3D.new()
	_thought_bubble_root.name = "GroupCountThoughtBubble"
	_thought_bubble_root.position = Vector3(0.0, 1.55, 0.0)
	player.add_child(_thought_bubble_root)

	var dot_mat := StandardMaterial3D.new()
	dot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dot_mat.albedo_color = Color(0.98, 0.95, 0.87, 1.0)
	for dot_cfg in [[0.04, 0.0, 0.04], [0.06, 0.12, 0.08]]:
		var dot := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = float(dot_cfg[0])
		sphere.height = float(dot_cfg[0]) * 2.0
		dot.mesh = sphere
		dot.material_override = dot_mat
		dot.position = Vector3(float(dot_cfg[2]), float(dot_cfg[1]), 0.0)
		_thought_bubble_root.add_child(dot)

	_thought_bubble_label = Label3D.new()
	_thought_bubble_label.name = "ThoughtBubbleLabel"
	_thought_bubble_label.position = Vector3(0.0, 0.34, 0.0)
	_thought_bubble_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_thought_bubble_label.font_size = 24
	_thought_bubble_label.outline_size = 6
	_thought_bubble_label.modulate = Color(0.99, 0.96, 0.88, 1.0)
	_thought_bubble_label.outline_modulate = Color(0.24, 0.14, 0.08, 0.98)
	_thought_bubble_label.no_depth_test = true
	_thought_bubble_root.add_child(_thought_bubble_label)


static func compute_world_aabb(root: Node3D) -> AABB:
	var has_bounds := false
	var merged := AABB()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		if current is VisualInstance3D:
			var visual := current as VisualInstance3D
			var world_aabb := visual.global_transform * visual.get_aabb()
			merged = world_aabb if not has_bounds else merged.merge(world_aabb)
			has_bounds = true
		for child in current.get_children():
			stack.append(child)
	return merged if has_bounds else AABB()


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
	var cursor_by_obj: Dictionary = {}
	for entry in concept_actions.get_recorded_steps():
		var raw_id := entry.get("object_id", &"") as StringName
		if raw_id == &"":
			continue
		var obj_id := (
			&"group_chairs"
			if concept_actions.get_prop_role(raw_id) == RoomConceptActions.PropRole.COUNTABLE
			else raw_id
		)
		var snap := concept_registry.get_concept_snapshot(obj_id)
		if snap == null:
			continue
		var matching: Array[PredictionTarget] = []
		for t in targets:
			var step_obj := (
				expected_steps[t.step_index].object_id
				if t.step_index >= 0 and t.step_index < expected_steps.size()
				else t.object_id
			)
			if step_obj == obj_id:
				matching.append(t)
		var idx := int(cursor_by_obj.get(obj_id, 0))
		if idx < matching.size():
			session.record_prediction(matching[idx].target_id, snap.value_current)
			cursor_by_obj[obj_id] = idx + 1
		else:
			session.record_prediction_by_object(obj_id, snap.value_current)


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
	for target in matching_targets:
		if session.get_entry(target.target_id) == null:
			session.record_prediction(target.target_id, value)
			return
	if not matching_targets.is_empty():
		var last_target := matching_targets[matching_targets.size() - 1]
		session.record_prediction(last_target.target_id, value)
		return
	session.record_prediction_by_object(object_id, value)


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


func is_input_open() -> bool:
	return _counter_input_dialog != null and _counter_input_dialog.visible


func is_result_open() -> bool:
	return _result_modal != null and _result_modal.is_open()


func get_result_modal() -> OfficeConfirmMemo:
	return _result_modal


func open_input(
	object_id: StringName,
	object_label: String,
	type_hint: String = "int",
	placeholder_override: String = ""
) -> void:
	if _counter_input_dialog != null:
		_counter_input_dialog.open_for_target(
			object_id, object_label, "", type_hint, placeholder_override
		)


func close_input() -> void:
	if _counter_input_dialog != null:
		_counter_input_dialog.close_dialog()
	counter_input_closed.emit()


func show_result(
	all_matched: bool, expected_steps: Array[TraceExecutionStep], first_mismatch_step: int
) -> void:
	if _result_modal == null:
		return
	if all_matched:
		_result_modal.set_message(
			"CORRECT!", "No tracing errors found. Your prediction matched the code."
		)
	else:
		_result_modal.set_message(
			"NOT QUITE!", _format_expected_feedback(expected_steps, first_mismatch_step)
		)
	_result_modal.open()


static func _format_expected_feedback(
	expected_steps: Array[TraceExecutionStep], first_mismatch_step: int
) -> String:
	var target_step: TraceExecutionStep = null
	if first_mismatch_step >= 0 and first_mismatch_step < expected_steps.size():
		target_step = expected_steps[first_mismatch_step]
	elif not expected_steps.is_empty():
		target_step = expected_steps[0]
	if target_step == null:
		return "Check the snippet and try again."
	var expected_text := (
		target_step.expected_state_label
		if not target_step.expected_state_label.is_empty()
		else str(target_step.expected_value)
	)
	return "Line %d expected: %s" % [target_step.line_number, expected_text]


func _on_input_confirmed(object_id: StringName, raw_value: String) -> void:
	counter_value_confirmed.emit(object_id, raw_value)
	counter_input_closed.emit()


func _on_input_cleared(object_id: StringName) -> void:
	counter_value_cleared.emit(object_id)
	counter_input_closed.emit()


func _on_input_cancelled() -> void:
	counter_input_closed.emit()


static func play_entry_fade_in(host: Node) -> void:
	var fade_layer := CanvasLayer.new()
	fade_layer.name = "EntryFadeLayer"
	fade_layer.layer = 20
	host.add_child(fade_layer)

	var fade_rect := ColorRect.new()
	fade_rect.color = Color(0.07, 0.06, 0.05, 1.0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_layer.add_child(fade_rect)

	var tween := host.create_tween()
	tween.tween_property(fade_rect, "color:a", 0.0, 0.25)
	tween.finished.connect(fade_layer.queue_free)


static func reset_player_to_spawn(
	player: OperationsManager,
	spawn_pos: Vector3,
	spawn_rot: Vector3,
	zoom_rig: WorldCameraZoomRig,
	zoom_ctrl: WorldCameraZoomController
) -> void:
	if player == null or not is_instance_valid(player):
		return
	player.global_position = spawn_pos
	player.rotation = spawn_rot
	if zoom_rig != null and zoom_ctrl != null:
		zoom_rig.snap_follow_anchor(player)
		zoom_rig.apply_camera_zoom_snapshot(zoom_ctrl.get_zoom_snapshot())


static func pick_fallback_target_ids(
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


static func collect_object_positions(
	slots_by_id: Dictionary, concept_actions: RoomConceptActions
) -> Dictionary:
	var positions: Dictionary = {}
	for obj_id: StringName in slots_by_id.keys():
		var slot := slots_by_id[obj_id] as InteractableObjectSlot
		if is_instance_valid(slot):
			positions[obj_id] = slot.global_position
			if (
				not positions.has(&"group_chairs")
				and concept_actions.get_prop_role(obj_id) == RoomConceptActions.PropRole.COUNTABLE
			):
				positions[&"group_chairs"] = slot.global_position
	return positions


static func find_operations_manager(node: Node) -> OperationsManager:
	if node is OperationsManager:
		return node as OperationsManager
	for child in node.get_children():
		var found := find_operations_manager(child)
		if found != null:
			return found
	return null


static func find_run_console_slot(node: Node, console_id: StringName) -> InteractableObjectSlot:
	if node is InteractableObjectSlot and (node as InteractableObjectSlot).object_id == console_id:
		return node as InteractableObjectSlot
	for child in node.get_children():
		var found := find_run_console_slot(child, console_id)
		if found != null:
			return found
	return null


static func remove_static_floor_pip(node: Node) -> void:
	if node == null:
		return
	for child in node.get_children():
		if (
			not (child is PipExecutionActor)
			and (child.name == &"Pip" or child.scene_file_path.ends_with("/pip.tscn"))
		):
			child.queue_free()
			continue
		remove_static_floor_pip(child)


static func disable_preview_cameras(node: Node, active_camera: Camera3D) -> void:
	if node is Camera3D and node != active_camera:
		(node as Camera3D).current = false
	for child in node.get_children():
		disable_preview_cameras(child, active_camera)
