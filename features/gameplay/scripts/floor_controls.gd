class_name FloorSessionRuntime
extends Node3D

## Global runtime attached to any loaded office floor scene (via FloorEntry or
## MainGameplay). Wires BLS-32 interaction indicators (PR #18 interactive_objects),
## BLS-72 camera zoom/inspect, and PR #16 OfficeMemoPanel sidebar with
## click-outside-to-dismiss cursor management — zero per-level hardcoding.

signal sidebar_visibility_changed(is_open: bool)

const CHALLENGE_LOADER = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")
const LEVEL_MAP_SCENE_PATH := "res://features/ui/scenes/ui/menus/level_map.tscn"
const PLAYER_SCENE_PATH := "res://features/player/scenes/player/operations_manager.tscn"
const PIP_ACTOR_SCENE_PATH := "res://features/world/scenes/npcs/pip_execution_actor.tscn"
const RUN_CONSOLE_SCENE_PATH := "res://features/world/scenes/objects/run_console.tscn"
const RUN_CONSOLE_OBJECT_ID := &"run_console"
const MEMO_PANEL_SCENE_PATH := "res://features/ui/scenes/ui/hud/office_memo_panel.tscn"
const ORDER_SIDEBAR_SCENE_PATH := "res://features/ui/scenes/ui/hud/action_order_sidebar.tscn"
const HELD_ITEM_BANNER_SCENE_PATH := "res://features/ui/scenes/ui/hud/held_item_banner.tscn"
const DEFAULT_PIP_HOME_POSITION := Vector3(-2.4, 0.0, 3.2)
const DEFAULT_RUN_CONSOLE_POSITION := Vector3(-1.4, 0.0, 2.2)
const INTERACTION_RANGE_METERS := 0.5
const FALLBACK_OBJECT_RADIUS := 0.55
const FORWARD_RAY_LENGTH := 1.6
const FRONT_PRIORITY_BIAS := 0.45
const CAMERA_AXIS_DEFAULT := Vector3(0.0, 0.866025, 0.5)
const CAMERA_PITCH_DEGREES := -60.0
const CAMERA_FOV := 40.0
const ROOM_ZOOM_MAX_DISTANCE := 21.4
const ROOM_HALF_EXTENTS := Vector2(7.5, 5.2)

var floor_number: int = 1
var language_id: String = "python"

var _binder: WorldFloorInteractableBinder = WorldFloorInteractableBinder.new()
var _state_binder: WorldFloorStateBinder = WorldFloorStateBinder.new()
var _registry: WorldInteractionRegistry = WorldInteractionRegistry.new()
var _concept_registry: ConceptInteractionRegistry = ConceptInteractionRegistry.new(_registry)
var _concept_actions: RoomConceptActions = RoomConceptActions.new(_concept_registry, _registry)
var _state_visualizer: ObjectStateVisualizer = ObjectStateVisualizer.new()
var _trace_runner: TraceExecutionRunner = TraceExecutionRunner.new(_state_visualizer)
var _prediction_session: OutcomePredictionSession = OutcomePredictionSession.new()
var _zoom_controller: WorldCameraZoomController = WorldCameraZoomController.new(
	WorldCameraZoomController.DEFAULT_DISTANCE_MIN, ROOM_ZOOM_MAX_DISTANCE
)

var _floor_root: Node = null
var _player: OperationsManager = null
var _pip_actor: PipExecutionActor = null
var _zoom_rig: WorldCameraZoomRig = null
var _zoom_camera: Camera3D = null
var _slots_bound: Array[InteractableObjectSlot] = []
var _slots_by_id: Dictionary = {}
var _state_slots_by_id: Dictionary = {}
var _expected_steps: Array[TraceExecutionStep] = []
var _last_player_position: Vector3 = Vector3.INF
var _player_facing_direction: Vector2 = Vector2(0.0, -1.0)
var _proximity_focused_id: StringName = &""

var _sidebar_layer: CanvasLayer = null
var _backdrop_catcher: Control = null
var _memo_panel: Control = null
var _order_sidebar: ActionOrderSidebar = null
var _held_item_banner: HeldItemBanner = null
var _prediction_overlay: CanvasLayer = null
var _prediction_dialog: PredictionInputDialog = null
var _sidebar_open: bool = false


func setup(p_floor_root: Node, p_floor_number: int = 1, p_language_id: String = "python") -> void:
	_floor_root = p_floor_root
	floor_number = maxi(p_floor_number, 1)
	language_id = p_language_id if not p_language_id.is_empty() else "python"


func _ready() -> void:
	if _floor_root == null:
		_floor_root = get_parent()
	if _floor_root == null:
		return

	_registry.focus_changed.connect(_on_focus_changed)
	_registry.interaction_triggered.connect(_on_interaction_triggered)
	_concept_actions.held_item_changed.connect(_on_held_item_changed)
	_concept_actions.recorded_steps_changed.connect(_on_recorded_steps_changed)
	_trace_runner.active_line_changed.connect(_on_trace_active_line_changed)
	_trace_runner.pip_action_requested.connect(_on_trace_pip_action_requested)
	_trace_runner.execution_finished.connect(_on_trace_execution_finished)

	_ensure_run_console()
	_bind_floor_interactables()
	_resolve_or_spawn_player()
	_resolve_or_spawn_pip()
	_setup_camera_zoom_rig()
	_setup_sidebar_overlay()
	_setup_held_item_hud()
	_setup_prediction_overlay()
	_setup_floor_predictions()
	_sync_sidebar_state(false)


func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if _zoom_rig != null and is_instance_valid(_zoom_rig):
		_zoom_rig.unbind_from_controller()


func _process(_delta: float) -> void:
	_poll_memo_panel_collapse_state()
	if _player == null or not is_instance_valid(_player):
		return
	_concept_actions.update_carried_token_visual(_player)
	var moved_delta := _player.global_position - _last_player_position
	var horizontal_move := Vector2(moved_delta.x, moved_delta.z)
	if horizontal_move.length_squared() > 0.0001:
		_player_facing_direction = horizontal_move.normalized()
		_last_player_position = _player.global_position
		_update_proximity_focus()
		if _zoom_rig != null:
			_zoom_rig.apply_camera_zoom_snapshot(_zoom_controller.get_zoom_snapshot())


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		_handle_key_event(event as InputEventKey)
		return
	if event is InputEventMouseButton:
		_handle_mouse_button_event(event as InputEventMouseButton)


func get_registry() -> WorldInteractionRegistry:
	return _registry


func get_concept_registry() -> ConceptInteractionRegistry:
	return _concept_registry


func get_concept_actions() -> RoomConceptActions:
	return _concept_actions


func get_zoom_controller() -> WorldCameraZoomController:
	return _zoom_controller


func get_prediction_session() -> OutcomePredictionSession:
	return _prediction_session


func get_trace_runner() -> TraceExecutionRunner:
	return _trace_runner


func get_state_visualizer() -> ObjectStateVisualizer:
	return _state_visualizer


func activate_run_console() -> bool:
	if _trace_runner.is_running() or _expected_steps.is_empty():
		return false
	var pip_start := _pip_actor.global_position if _pip_actor != null else DEFAULT_PIP_HOME_POSITION
	var result := PredictionExecutionBridge.try_run_predictions(
		_prediction_session, _trace_runner, _expected_steps, _collect_object_positions(), pip_start
	)
	if not bool(result["started"]):
		if String(result["reason"]) == "missing_predictions":
			var missing: Array = result["missing_target_ids"]
			_concept_actions.show_custom_operation(
				RUN_CONSOLE_OBJECT_ID, "Set predictions first (%d left)" % missing.size(), true
			)
		return false
	_registry.set_execution_lock(true, "Pip is running your prediction")
	_concept_actions.show_custom_operation(RUN_CONSOLE_OBJECT_ID, "Running prediction...")
	if _memo_panel != null and _memo_panel.has_method(&"set_phase"):
		_memo_panel.call(&"set_phase", "RUN")
	_trace_runner.advance_step()
	return true


func is_sidebar_open() -> bool:
	return _sidebar_open


func set_sidebar_open(is_open: bool) -> void:
	if _memo_panel != null:
		var is_collapsed: bool = bool(_memo_panel.get(&"collapsed"))
		if is_open and is_collapsed:
			_memo_panel.call(&"toggle_panel")
		elif not is_open and not is_collapsed:
			_memo_panel.call(&"toggle_panel")
	_sync_sidebar_state(is_open)


func _bind_floor_interactables() -> void:
	_slots_bound = _binder.bind_floor_root(_floor_root, _registry)
	_slots_by_id.clear()
	for slot in _slots_bound:
		_slots_by_id[slot.object_id] = slot
	_concept_actions.bind_room_slots(_slots_bound)

	_state_slots_by_id.clear()
	var state_slots := _state_binder.bind_floor_from_interactables(_slots_bound, _state_visualizer)
	for state_slot in state_slots:
		_state_slots_by_id[state_slot.object_id] = state_slot


func _resolve_or_spawn_player() -> void:
	_player = _find_operations_manager(_floor_root)
	if _player == null:
		var packed := ResourceLoader.load(PLAYER_SCENE_PATH) as PackedScene
		if packed != null:
			_player = packed.instantiate() as OperationsManager
			_player.position = Vector3(0.0, 0.0, 3.6)
			_player.walk_speed = 2.0
			_floor_root.add_child(_player)
	if _player != null:
		_last_player_position = _player.global_position
		_update_proximity_focus()


func _setup_camera_zoom_rig() -> void:
	_disable_floor_preview_cameras(_floor_root)
	_zoom_rig = WorldCameraZoomRig.new()
	_zoom_rig.name = "WorldCameraZoomRig"
	_zoom_rig.camera_axis_direction = CAMERA_AXIS_DEFAULT
	_zoom_rig.follow_anchor = _player
	_zoom_rig.clamp_to_room_bounds = true
	_zoom_rig.room_center = Vector3.ZERO
	_zoom_rig.room_half_extents = ROOM_HALF_EXTENTS
	add_child(_zoom_rig)

	_zoom_camera = Camera3D.new()
	_zoom_camera.name = "ZoomCamera"
	_zoom_camera.fov = CAMERA_FOV
	_zoom_camera.rotation_degrees = Vector3(CAMERA_PITCH_DEGREES, 0.0, 0.0)
	_zoom_rig.add_child(_zoom_camera)
	_zoom_rig.camera = _zoom_camera
	_zoom_rig.bind_to_controller(_zoom_controller)
	_zoom_controller.snap_to_target()
	_zoom_camera.make_current()
	_play_entry_fade_in()


func _play_entry_fade_in() -> void:
	var fade_layer := CanvasLayer.new()
	fade_layer.name = "EntryFadeLayer"
	fade_layer.layer = 20
	add_child(fade_layer)

	var fade_rect := ColorRect.new()
	fade_rect.color = Color(0.07, 0.06, 0.05, 1.0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_layer.add_child(fade_rect)

	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 0.0, 0.25)
	tween.finished.connect(fade_layer.queue_free)


func _setup_sidebar_overlay() -> void:
	_sidebar_layer = CanvasLayer.new()
	_sidebar_layer.name = "SidebarOverlay"
	_sidebar_layer.layer = 10
	add_child(_sidebar_layer)

	var root_control := Control.new()
	root_control.name = "SidebarViewportRoot"
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sidebar_layer.add_child(root_control)

	_backdrop_catcher = Control.new()
	_backdrop_catcher.name = "BackdropCatcher"
	_backdrop_catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_backdrop_catcher.visible = false
	_backdrop_catcher.gui_input.connect(_on_backdrop_gui_input)
	root_control.add_child(_backdrop_catcher)

	var packed_memo := ResourceLoader.load(MEMO_PANEL_SCENE_PATH) as PackedScene
	if packed_memo == null:
		return
	_memo_panel = packed_memo.instantiate() as Control
	if _memo_panel == null:
		return
	root_control.add_child(_memo_panel)
	_memo_panel.call(&"load_challenge", floor_number, 1, language_id)
	if _memo_panel.has_signal(&"action_requested"):
		_memo_panel.connect(&"action_requested", _on_memo_action_requested)
	# Start collapsed so player sees the full office floor with hidden cursor.
	if not bool(_memo_panel.get(&"collapsed")):
		_memo_panel.call(&"toggle_panel")


func _setup_held_item_hud() -> void:
	if _sidebar_layer == null:
		return
	var packed_banner := ResourceLoader.load(HELD_ITEM_BANNER_SCENE_PATH) as PackedScene
	if packed_banner != null:
		_held_item_banner = packed_banner.instantiate() as HeldItemBanner
		if _held_item_banner != null:
			_sidebar_layer.add_child(_held_item_banner)
			_held_item_banner.set_held_item(_concept_actions.get_held_item_label())

	var packed_sidebar := ResourceLoader.load(ORDER_SIDEBAR_SCENE_PATH) as PackedScene
	if packed_sidebar != null:
		_order_sidebar = packed_sidebar.instantiate() as ActionOrderSidebar
		if _order_sidebar != null:
			_sidebar_layer.add_child(_order_sidebar)
			_order_sidebar.set_panel_visible(_sidebar_open, false)
			_order_sidebar.set_steps(_concept_actions.get_recorded_steps())


func _on_held_item_changed(item_label: String) -> void:
	if _held_item_banner != null:
		_held_item_banner.set_held_item(item_label)


func _on_recorded_steps_changed(steps: Array[Dictionary]) -> void:
	if _order_sidebar != null:
		_order_sidebar.set_steps(steps)


func _poll_memo_panel_collapse_state() -> void:
	if _memo_panel == null:
		return
	var panel_open := not bool(_memo_panel.get(&"collapsed"))
	if panel_open != _sidebar_open:
		_sync_sidebar_state(panel_open)


func _sync_sidebar_state(is_open: bool) -> void:
	_sidebar_open = is_open
	if _backdrop_catcher != null:
		_backdrop_catcher.visible = is_open
	if _order_sidebar != null:
		_order_sidebar.set_panel_visible(is_open)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if is_open else Input.MOUSE_MODE_HIDDEN)
	sidebar_visibility_changed.emit(is_open)


func _on_backdrop_gui_input(event: InputEvent) -> void:
	if not _sidebar_open:
		return
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			set_sidebar_open(false)


func _on_memo_action_requested(action: StringName) -> void:
	if action == &"Menu":
		LevelMap.open_reason = LevelMap.OpenReason.FROM_FLOOR
		get_tree().change_scene_to_file(LEVEL_MAP_SCENE_PATH)


func _handle_key_event(key_event: InputEventKey) -> void:
	if not key_event.pressed or key_event.echo:
		return
	if _is_prediction_dialog_open():
		if key_event.keycode == KEY_ESCAPE:
			_close_prediction_dialog()
			get_viewport().set_input_as_handled()
		return
	if key_event.keycode == KEY_TAB:
		set_sidebar_open(not _sidebar_open)
		get_viewport().set_input_as_handled()
		return
	if _sidebar_open and key_event.keycode == KEY_ESCAPE:
		set_sidebar_open(false)
		get_viewport().set_input_as_handled()
		return

	match key_event.keycode:
		KEY_E:
			_registry.select_focused_object()
		KEY_C:
			_zoom_controller.toggle_overview_mode()
		KEY_ESCAPE:
			if _registry.get_focused_object_id() != &"":
				_registry.clear_focus()
				get_viewport().set_input_as_handled()


func _handle_mouse_button_event(mouse_event: InputEventMouseButton) -> void:
	if not mouse_event.pressed or _sidebar_open or _is_prediction_dialog_open():
		return
	if mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:
		_zoom_controller.zoom_by_steps(-1.0)
	elif mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_zoom_controller.zoom_by_steps(1.0)


func _update_proximity_focus() -> void:
	var nearest_id := _find_nearest_slot_id(_player.global_position)
	if nearest_id == _proximity_focused_id:
		return
	_proximity_focused_id = nearest_id
	if nearest_id == &"":
		_registry.clear_focus()
		return
	_registry.focus_object(nearest_id)


func _find_nearest_slot_id(origin: Vector3) -> StringName:
	var front_ray_id := _raycast_front_slot_id(origin)
	if front_ray_id != &"":
		return front_ray_id

	var best_id: StringName = &""
	var best_score := INF
	for slot in _slots_bound:
		if not is_instance_valid(slot):
			continue
		if not _concept_actions.is_object_focusable(slot.object_id):
			continue
		var clearance := _measure_horizontal_clearance(slot, origin)
		if clearance > INTERACTION_RANGE_METERS:
			continue
		var to_slot := Vector2(slot.global_position.x - origin.x, slot.global_position.z - origin.z)
		var facing_dot := (
			to_slot.normalized().dot(_player_facing_direction)
			if to_slot.length_squared() > 0.0001
			else 1.0
		)
		var score := clearance - facing_dot * FRONT_PRIORITY_BIAS
		if score < best_score:
			best_score = score
			best_id = slot.object_id
	return best_id


func _raycast_front_slot_id(origin: Vector3) -> StringName:
	var world_3d := get_world_3d()
	if world_3d == null:
		return &""
	var forward_3d := Vector3(_player_facing_direction.x, 0.0, _player_facing_direction.y)
	if forward_3d.length_squared() <= 0.0001:
		return &""
	var space_state := world_3d.direct_space_state
	for ray_height in [0.75, 0.35]:
		var ray_from := origin + Vector3(0.0, ray_height, 0.0)
		var ray_to := ray_from + forward_3d * FORWARD_RAY_LENGTH
		var query := PhysicsRayQueryParameters3D.create(ray_from, ray_to)
		query.collide_with_bodies = true
		query.collide_with_areas = true
		var hit := space_state.intersect_ray(query)
		if hit.is_empty():
			continue
		var collider := hit.get("collider") as Node
		var slot := _find_bound_slot_for_node(collider)
		if (
			slot != null
			and _concept_actions.is_object_focusable(slot.object_id)
			and _measure_horizontal_clearance(slot, origin) <= INTERACTION_RANGE_METERS + 0.35
		):
			return slot.object_id
	return &""


func _find_bound_slot_for_node(node: Node) -> InteractableObjectSlot:
	var current := node
	while current != null:
		for slot in _slots_bound:
			if is_instance_valid(slot) and (slot == current or slot.visual_root == current):
				return slot
		current = current.get_parent()
	return null


func _measure_horizontal_clearance(slot: InteractableObjectSlot, origin: Vector3) -> float:
	var bounds := _compute_visual_bounds(slot.visual_root)
	if bounds.size == Vector3.ZERO:
		var center_offset := Vector2(
			slot.global_position.x - origin.x, slot.global_position.z - origin.z
		)
		return maxf(center_offset.length() - FALLBACK_OBJECT_RADIUS, 0.0)
	var clamped_x := clampf(origin.x, bounds.position.x, bounds.end.x)
	var clamped_z := clampf(origin.z, bounds.position.z, bounds.end.z)
	return Vector2(origin.x - clamped_x, origin.z - clamped_z).length()


func _compute_visual_bounds(root: Node3D) -> AABB:
	if root == null or not is_instance_valid(root):
		return AABB()
	var merged := AABB()
	var has_bounds := false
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


func _find_operations_manager(node: Node) -> OperationsManager:
	if node is OperationsManager:
		return node as OperationsManager
	for child in node.get_children():
		var found := _find_operations_manager(child)
		if found != null:
			return found
	return null


func _disable_floor_preview_cameras(node: Node) -> void:
	if node is Camera3D and node != _zoom_camera:
		(node as Camera3D).current = false
	for child in node.get_children():
		_disable_floor_preview_cameras(child)


func _on_focus_changed(
	_previous_object_id: StringName, _current_snapshot: InteractionIndicatorSnapshot
) -> void:
	pass


func _on_interaction_triggered(snapshot: InteractionIndicatorSnapshot) -> void:
	if snapshot == null:
		return
	if snapshot.object_id == RUN_CONSOLE_OBJECT_ID:
		activate_run_console()
		return

	var target_id := _prediction_session.resolve_target_id_for_object(snapshot.object_id)
	var holding_token := _concept_actions.get_held_token_id() != &""
	if target_id != &"" and not _prediction_session.is_locked() and not holding_token:
		_open_prediction_dialog(snapshot.object_id, snapshot.object_label, target_id)
		return

	_concept_actions.use_object(snapshot.object_id)
	if target_id != &"" and not _prediction_session.is_locked():
		var concept_snap := _concept_registry.get_concept_snapshot(snapshot.object_id)
		if concept_snap != null:
			_prediction_session.record_prediction_by_object(
				snapshot.object_id, concept_snap.value_current
			)
	if _player != null and is_instance_valid(_player):
		_update_proximity_focus()


func _ensure_run_console() -> void:
	if _find_run_console_slot(_floor_root) != null:
		return
	var packed := ResourceLoader.load(RUN_CONSOLE_SCENE_PATH) as PackedScene
	if packed == null:
		return
	var console := packed.instantiate() as Node3D
	if console == null:
		return
	console.position = DEFAULT_RUN_CONSOLE_POSITION
	_floor_root.add_child(console)


func _find_run_console_slot(node: Node) -> InteractableObjectSlot:
	if (
		node is InteractableObjectSlot
		and (node as InteractableObjectSlot).object_id == RUN_CONSOLE_OBJECT_ID
	):
		return node as InteractableObjectSlot
	for child in node.get_children():
		var found := _find_run_console_slot(child)
		if found != null:
			return found
	return null


func _resolve_or_spawn_pip() -> void:
	var packed := ResourceLoader.load(PIP_ACTOR_SCENE_PATH) as PackedScene
	if packed == null:
		return
	_pip_actor = packed.instantiate() as PipExecutionActor
	if _pip_actor == null:
		return
	_floor_root.add_child(_pip_actor)
	_pip_actor.set_home_position(DEFAULT_PIP_HOME_POSITION)
	_pip_actor.step_animation_completed.connect(_on_pip_step_animation_completed)
	if _player != null:
		_pip_actor.set_other_characters([_player])
		_player.set_other_characters([_pip_actor])


func _setup_prediction_overlay() -> void:
	_prediction_overlay = CanvasLayer.new()
	_prediction_overlay.name = "PredictionOverlay"
	_prediction_overlay.layer = 15
	add_child(_prediction_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prediction_overlay.add_child(center)

	_prediction_dialog = PredictionInputDialog.new()
	_prediction_dialog.name = "PredictionInputDialog"
	_prediction_dialog.prediction_confirmed.connect(_on_prediction_confirmed)
	_prediction_dialog.prediction_cleared.connect(_on_prediction_cleared)
	_prediction_dialog.dialog_cancelled.connect(_on_prediction_dialog_cancelled)
	center.add_child(_prediction_dialog)


func _setup_floor_predictions() -> void:
	var data := CHALLENGE_LOADER.load_challenge(floor_number, 1, language_id)
	var code_text := String(data.get("code", ""))
	var key_map: Dictionary = {}
	var label_map: Dictionary = {}
	for obj_id: StringName in _slots_by_id.keys():
		if obj_id == RUN_CONSOLE_OBJECT_ID:
			continue
		var slot := _slots_by_id[obj_id] as InteractableObjectSlot
		if slot != null and is_instance_valid(slot):
			label_map[obj_id] = slot.object_label
		var concept_snap := _concept_registry.get_concept_snapshot(obj_id)
		if concept_snap != null and concept_snap.concept_key != &"":
			key_map[concept_snap.concept_key] = obj_id

	var built := PuzzlePredictionBuilder.build_from_assignment_lines(code_text, key_map, label_map)
	var targets: Array[PredictionTarget] = built["targets"]
	var steps: Array[TraceExecutionStep] = built["steps"]

	if targets.is_empty():
		var fallback_ids := _pick_fallback_target_ids()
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
		return
	_prediction_session.begin_session(StringName("floor_%02d" % floor_number), targets)
	_expected_steps = steps


func _pick_fallback_target_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for obj_id: StringName in _state_slots_by_id.keys():
		if obj_id == RUN_CONSOLE_OBJECT_ID:
			continue
		var snap := _state_visualizer.get_state_snapshot(obj_id)
		if snap != null and (snap.concept_key == &"variable" or snap.concept_key == &"storage"):
			ids.append(obj_id)
		if ids.size() >= 3:
			break
	return ids


func _collect_object_positions() -> Dictionary:
	var positions: Dictionary = {}
	for obj_id: StringName in _slots_by_id.keys():
		var slot := _slots_by_id[obj_id] as InteractableObjectSlot
		if is_instance_valid(slot):
			positions[obj_id] = slot.global_position
	return positions


func _is_prediction_dialog_open() -> bool:
	return _prediction_dialog != null and _prediction_dialog.visible


func _open_prediction_dialog(
	object_id: StringName, object_label: String, target_id: StringName
) -> void:
	if _prediction_dialog == null:
		return
	var target := _prediction_session.get_target(target_id)
	var existing_entry := _prediction_session.get_entry(target_id)
	var existing_text := str(existing_entry.predicted_value) if existing_entry != null else ""
	var type_hint := target.value_type_hint if target != null else ""
	if _player != null:
		_player.set_input_enabled(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_prediction_dialog.open_for_target(object_id, object_label, existing_text, type_hint)


func _close_prediction_dialog() -> void:
	if _prediction_dialog != null:
		_prediction_dialog.close_dialog()
	if not _sidebar_open:
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
		if _player != null:
			_player.set_input_enabled(true)


func _on_prediction_confirmed(object_id: StringName, raw_value: String) -> void:
	var target_id := _prediction_session.resolve_target_id_for_object(object_id)
	var target := _prediction_session.get_target(target_id)
	var type_hint := target.value_type_hint if target != null else ""
	var parsed_value: Variant = PredictionExecutionBridge.parse_predicted_value(
		raw_value, type_hint
	)
	if _prediction_session.record_prediction_by_object(object_id, parsed_value):
		if _state_visualizer.has_object(object_id):
			var line_num := target.line_number if target != null else 0
			_state_visualizer.apply_step_update(
				object_id,
				parsed_value,
				line_num,
				ObjectStateSnapshot.VisualState.CHANGED,
				"Predicted: %s" % str(parsed_value)
			)
		_concept_actions.show_custom_operation(object_id, "Predicted: %s" % str(parsed_value))
	_close_prediction_dialog()


func _on_prediction_cleared(object_id: StringName) -> void:
	var target_id := _prediction_session.resolve_target_id_for_object(object_id)
	if target_id != &"":
		_prediction_session.clear_prediction(target_id)
	if _state_visualizer.has_object(object_id):
		_state_visualizer.apply_step_update(
			object_id, 0, 0, ObjectStateSnapshot.VisualState.IDLE, ""
		)
	_close_prediction_dialog()


func _on_prediction_dialog_cancelled() -> void:
	_close_prediction_dialog()


func _on_trace_active_line_changed(line_number: int, _step_index: int) -> void:
	if _memo_panel != null and _memo_panel.has_method(&"highlight_line"):
		_memo_panel.call(&"highlight_line", line_number)


func _on_trace_pip_action_requested(step: TraceExecutionStep, is_match: bool) -> void:
	if _pip_actor == null:
		return
	var target_pos := DEFAULT_PIP_HOME_POSITION
	if _state_slots_by_id.has(step.object_id):
		var state_slot := _state_slots_by_id[step.object_id] as ObjectStateVisualSlot
		if is_instance_valid(state_slot):
			target_pos = state_slot.global_position
	_pip_actor.begin_step_action(target_pos, step, is_match)


func _on_pip_step_animation_completed(_step_index: int) -> void:
	if _trace_runner.is_running():
		_trace_runner.advance_step()


func _on_trace_execution_finished(all_matched: bool, first_mismatch_step: int) -> void:
	_registry.set_execution_lock(false)
	if _memo_panel != null and _memo_panel.has_method(&"highlight_line"):
		_memo_panel.call(&"highlight_line", 0)
	if _memo_panel != null and _memo_panel.has_method(&"set_phase"):
		_memo_panel.call(&"set_phase", "CHECK")
	if not all_matched:
		_prediction_session.reopen_for_revision()
	if _pip_actor != null:
		var summary := "Trace OK!" if all_matched else "Mismatch @ step %d" % first_mismatch_step
		_pip_actor.return_home(summary, all_matched)
