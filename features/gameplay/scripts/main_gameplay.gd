class_name MainGameplay
extends Node3D

## Global gameplay host that loads any office floor scene and wires BLS-32
## (Object Interaction Indicators), BLS-72 (Camera Zoom), BLS-29 (Programming
## Concept Interaction), BLS-31 (Pip Execution & Live State Visuals), and
## BLS-25 (Outcome Prediction & RUN Console) uniformly across all levels.

signal sidebar_visibility_changed(is_open: bool)

const ZOOM_MODE := CameraZoomSnapshot.ZoomMode

const MAIN_MENU_SCENE_PATH := "res://features/ui/scenes/ui/menus/main_menu.tscn"
const ORDER_SIDEBAR_SCENE_PATH := "res://features/ui/scenes/ui/hud/action_order_sidebar.tscn"
const HELD_ITEM_BANNER_SCENE_PATH := "res://features/ui/scenes/ui/hud/held_item_banner.tscn"
const RUN_CONSOLE_SCENE_PATH := "res://features/world/scenes/objects/run_console.tscn"
const RUN_CONSOLE_OBJECT_ID := &"run_console"
const INTERACTION_RANGE_METERS := 0.5
const FALLBACK_OBJECT_RADIUS := 0.55
const FORWARD_RAY_LENGTH := 1.6
const FRONT_PRIORITY_BIAS := 0.45
const DEFAULT_SPAWN_POSITION := Vector3(0.0, 0.0, 3.6)
const DEFAULT_PIP_HOME_POSITION := Vector3(-1.05, 0.0, 2.1)
const PIP_RUN_CONSOLE_OFFSET := Vector3(-1.05, 0.0, 0.0)
const DEFAULT_RUN_CONSOLE_POSITION := Vector3(0.0, 0.0, 2.1)

const PLAYABLE_FLOOR_SCENES: Array[String] = [
	"res://features/gameplay/scenes/levels/floor_01_guest_area.tscn",
	"res://features/gameplay/scenes/levels/floor_02_reception_desk.tscn",
]

var _binder: WorldFloorInteractableBinder = WorldFloorInteractableBinder.new()
var _state_binder: WorldFloorStateBinder = WorldFloorStateBinder.new()
var _registry: WorldInteractionRegistry = WorldInteractionRegistry.new()
var _concept_registry: ConceptInteractionRegistry = ConceptInteractionRegistry.new(_registry)
var _concept_actions: RoomConceptActions = RoomConceptActions.new(_concept_registry, _registry)
var _state_visualizer: ObjectStateVisualizer = ObjectStateVisualizer.new()
var _trace_runner: TraceExecutionRunner = TraceExecutionRunner.new()
var _prediction_session: OutcomePredictionSession = OutcomePredictionSession.new()
var _zoom_controller: WorldCameraZoomController = WorldCameraZoomController.new()

var _active_floor_node: Node = null
var _active_floor_index: int = 0
var _slots_bound: Array[InteractableObjectSlot] = []
var _slots_by_id: Dictionary = {}
var _state_slots_by_id: Dictionary = {}
var _expected_floor_steps: Array[TraceExecutionStep] = []
var _active_retrace_step: TraceExecutionStep = null
var _pending_execution_finish: Dictionary = {}
var _camera_following_pip: bool = false
var _active_snippet_viewer: CodeSnippetViewer = null
var _prediction_overlay: CanvasLayer = null
var _prediction_dialog: PredictionInputDialog = null
var _last_player_position: Vector3 = Vector3.INF
var _player_facing_direction: Vector2 = Vector2(0.0, -1.0)
var _proximity_focused_id: StringName = &""
var _order_sidebar: ActionOrderSidebar = null
var _held_item_banner: HeldItemBanner = null
var _sidebar_open: bool = false

@onready var _floor_container: Node3D = $FloorContainer
@onready var _player: OperationsManager = $OperationsManager
@onready var _pip_actor: PipExecutionActor = $PipExecutionActor
@onready var _zoom_rig: WorldCameraZoomRig = $WorldCameraZoomRig
@onready var _zoom_camera: Camera3D = $WorldCameraZoomRig/ZoomCamera
@onready var _floor_label: Label = $GameplayHud/Panel/Margin/VBox/FloorLabel
@onready var _status_label: Label = $GameplayHud/Panel/Margin/VBox/StatusLabel
@onready var _event_label: Label = $GameplayHud/Panel/Margin/VBox/EventLabel
@onready var _sidebar_overlay: CanvasLayer = $SidebarOverlay
@onready var _backdrop_catcher: Control = $SidebarOverlay/BackdropCatcher
@onready var _sidebar_slot: Control = $SidebarOverlay/SidebarSlot


func _ready() -> void:
	if _backdrop_catcher != null:
		_backdrop_catcher.gui_input.connect(_on_backdrop_gui_input)
	_build_prediction_overlay()
	set_sidebar_open(false)
	_zoom_controller.zoom_snapshot_changed.connect(_on_zoom_snapshot_changed)
	if _zoom_camera != null:
		_zoom_camera.make_current()
	if _zoom_rig != null:
		_zoom_rig.bind_to_controller(_zoom_controller)
	if _pip_actor != null:
		_pip_actor.arrived_at_target.connect(_on_pip_arrived_at_target)
		_pip_actor.step_animation_completed.connect(_on_pip_step_animation_completed)
	_setup_held_item_hud()
	load_floor_index(0)


func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _process(_delta: float) -> void:
	if _camera_following_pip:
		if _pip_actor != null and is_instance_valid(_pip_actor) and _pip_actor.is_busy():
			if _zoom_rig != null:
				_zoom_rig.apply_camera_zoom_snapshot(_zoom_controller.get_zoom_snapshot())
		else:
			_camera_following_pip = false
			if _zoom_rig != null:
				_zoom_rig.follow_anchor = _player
				_zoom_rig.apply_camera_zoom_snapshot(_zoom_controller.get_zoom_snapshot())
	if _player == null:
		return
	var moved_delta := _player.global_position - _last_player_position
	var horizontal_move := Vector2(moved_delta.x, moved_delta.z)
	if horizontal_move.length_squared() > 0.0001:
		_player_facing_direction = horizontal_move.normalized()
		_last_player_position = _player.global_position
		_update_proximity_focus()
		if _zoom_rig != null and not _camera_following_pip:
			_zoom_rig.apply_camera_zoom_snapshot(_zoom_controller.get_zoom_snapshot())


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		_handle_key_event(event as InputEventKey)
		return
	if not _sidebar_open and event is InputEventMouseButton:
		_handle_mouse_button_event(event as InputEventMouseButton)


func _handle_key_event(key_event: InputEventKey) -> void:
	if not key_event.pressed or key_event.echo:
		return
	if _is_prediction_dialog_open():
		if key_event.keycode == KEY_ESCAPE:
			_close_prediction_dialog()
		return
	if key_event.keycode == KEY_TAB:
		toggle_sidebar()
		return
	if _sidebar_open:
		if key_event.keycode == KEY_ESCAPE:
			set_sidebar_open(false)
		return
	_handle_key_input(key_event.keycode)


func _handle_mouse_button_event(mouse_event: InputEventMouseButton) -> void:
	if _is_prediction_dialog_open() or not mouse_event.pressed:
		return
	if mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:
		_zoom_controller.zoom_by_steps(-1.0)
	elif mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_zoom_controller.zoom_by_steps(1.0)


## Plug-in seam for the floating sidebar scene (mounts on top of BackdropCatcher).
func mount_sidebar(sidebar_control: Control) -> void:
	if _sidebar_slot == null or sidebar_control == null:
		return
	for child in _sidebar_slot.get_children():
		child.queue_free()
	sidebar_control.mouse_filter = Control.MOUSE_FILTER_STOP
	_sidebar_slot.add_child(sidebar_control)


func set_sidebar_open(is_open: bool) -> void:
	_sidebar_open = is_open
	if _order_sidebar != null:
		_order_sidebar.set_panel_visible(is_open)
	if _sidebar_overlay != null:
		_sidebar_overlay.visible = is_open
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if is_open else Input.MOUSE_MODE_HIDDEN)
	if _player != null:
		_player.set_input_enabled(not is_open)
	sidebar_visibility_changed.emit(is_open)


func toggle_sidebar() -> void:
	set_sidebar_open(not _sidebar_open)


func is_sidebar_open() -> bool:
	return _sidebar_open


func _on_backdrop_gui_input(event: InputEvent) -> void:
	if not _sidebar_open:
		return
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			set_sidebar_open(false)


func load_floor_index(index: int) -> bool:
	if index < 0 or index >= PLAYABLE_FLOOR_SCENES.size():
		return false
	_active_floor_index = index
	return load_floor_scene(PLAYABLE_FLOOR_SCENES[index])


func load_floor_scene(scene_path: String) -> bool:
	var packed := ResourceLoader.load(scene_path) as PackedScene
	if packed == null:
		return false

	_clear_active_floor()
	_reset_registry()

	var floor_instance := packed.instantiate()
	_floor_container.add_child(floor_instance)
	_active_floor_node = floor_instance
	_disable_floor_preview_cameras(floor_instance)
	_ensure_run_console(floor_instance)

	if _zoom_camera != null:
		_zoom_camera.make_current()

	_slots_bound = _binder.bind_floor_root(floor_instance, _registry)
	_slots_by_id.clear()
	for slot in _slots_bound:
		_slots_by_id[slot.object_id] = slot
	_concept_actions.bind_room_slots(_slots_bound)

	_state_slots_by_id.clear()
	var state_slots := _state_binder.bind_floor_from_interactables(_slots_bound, _state_visualizer)
	for state_slot in state_slots:
		_state_slots_by_id[state_slot.object_id] = state_slot

	_setup_default_floor_predictions(StringName(floor_instance.name))

	if _player != null:
		_player.position = DEFAULT_SPAWN_POSITION
		_player.set_walk_area(-3.6, 4.4, 5.2, 5.8)
		_last_player_position = _player.global_position
		_proximity_focused_id = &""
		_update_proximity_focus()

	if _pip_actor != null:
		_pip_actor.set_walk_area(-3.6, 4.4, 5.2, 5.8)
		var pip_home := DEFAULT_PIP_HOME_POSITION
		var console_slot := _slots_by_id.get(RUN_CONSOLE_OBJECT_ID) as InteractableObjectSlot
		if console_slot != null and is_instance_valid(console_slot):
			pip_home = console_slot.global_position + PIP_RUN_CONSOLE_OFFSET
		_pip_actor.set_home_position(pip_home)
		if _player != null:
			_pip_actor.set_other_characters([_player])
			_player.set_other_characters([_pip_actor])

	_zoom_controller.set_overview_mode(false)
	_zoom_controller.snap_to_target()
	if _zoom_rig != null:
		_zoom_rig.apply_camera_zoom_snapshot(_zoom_controller.get_zoom_snapshot())

	if _floor_label != null:
		_floor_label.text = (
			"Floor %d/%d: %s (%d interactables)"
			% [
				_active_floor_index + 1,
				PLAYABLE_FLOOR_SCENES.size(),
				floor_instance.name,
				_slots_bound.size(),
			]
		)
	if _event_label != null:
		_event_label.text = "Ready"
	_update_status_hud()
	return true


func _handle_key_input(keycode: Key) -> void:
	match keycode:
		KEY_E:
			_registry.select_focused_object()
		KEY_C:
			_zoom_controller.toggle_overview_mode()
		KEY_ESCAPE:
			_registry.clear_focus()
		KEY_BRACKETLEFT:
			load_floor_index(maxi(_active_floor_index - 1, 0))
		KEY_BRACKETRIGHT:
			load_floor_index(mini(_active_floor_index + 1, PLAYABLE_FLOOR_SCENES.size() - 1))
		KEY_M:
			get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)


func _clear_active_floor() -> void:
	if _active_floor_node != null and is_instance_valid(_active_floor_node):
		_active_floor_node.queue_free()
	_active_floor_node = null
	_slots_bound.clear()
	_slots_by_id.clear()
	_state_slots_by_id.clear()


func _reset_registry() -> void:
	_registry = WorldInteractionRegistry.new()
	_concept_registry = ConceptInteractionRegistry.new(_registry)
	_concept_actions = RoomConceptActions.new(_concept_registry, _registry)
	_registry.focus_changed.connect(_on_focus_changed)
	_registry.interaction_triggered.connect(_on_interaction_triggered)
	_registry.interaction_blocked.connect(_on_interaction_blocked)
	_concept_actions.held_item_changed.connect(_on_held_item_changed)
	_concept_actions.recorded_steps_changed.connect(_on_recorded_steps_changed)
	_on_held_item_changed(_concept_actions.get_held_item_label())
	_on_recorded_steps_changed(_concept_actions.get_recorded_steps())

	_state_visualizer = ObjectStateVisualizer.new()
	_trace_runner = TraceExecutionRunner.new(_state_visualizer)
	_trace_runner.active_line_changed.connect(_on_trace_active_line_changed)
	_trace_runner.pip_action_requested.connect(_on_trace_pip_action_requested)
	_trace_runner.execution_finished.connect(_on_trace_execution_finished)
	_prediction_session = OutcomePredictionSession.new()
	_expected_floor_steps.clear()


## Configures custom prediction targets and expected trace steps for the active floor.
func configure_floor_prediction_puzzle(
	puzzle_id: StringName,
	targets: Array[PredictionTarget],
	expected_steps: Array[TraceExecutionStep],
	snippet_viewer: CodeSnippetViewer = null
) -> bool:
	if not _prediction_session.begin_session(puzzle_id, targets):
		return false
	_expected_floor_steps = expected_steps.duplicate()
	_active_snippet_viewer = snippet_viewer
	return true


## Activates the RUN Console: validates predictions exist, orders Pip's path by
## shortest distance, and runs background trace validation.
func activate_run_console() -> bool:
	if _trace_runner.is_running() or _expected_floor_steps.is_empty():
		return false
	var pip_start := _pip_actor.global_position if _pip_actor != null else DEFAULT_PIP_HOME_POSITION
	var result := PredictionExecutionBridge.try_run_predictions(
		_prediction_session,
		_trace_runner,
		_expected_floor_steps,
		_collect_object_positions(),
		pip_start
	)
	if not bool(result["started"]):
		if String(result["reason"]) == "missing_predictions":
			var missing: Array = result["missing_target_ids"]
			if _event_label != null:
				_event_label.text = (
					"Enter predictions on objects first before pressing RUN (%d left)"
					% missing.size()
				)
		return false
	_concept_actions.reset_room_objects()
	_active_retrace_step = null
	_pending_execution_finish.clear()
	_registry.clear_focus()
	if _pip_actor != null and _zoom_rig != null:
		_camera_following_pip = true
		_zoom_controller.set_overview_mode(false)
		_zoom_rig.follow_anchor = _pip_actor
		_zoom_rig.apply_camera_zoom_snapshot(_zoom_controller.get_zoom_snapshot())
	_trace_runner.advance_step()
	return true


## Runs a step-by-step trace visualization with Pip animating across floor objects.
func run_trace_visualization(
	steps: Array[TraceExecutionStep],
	player_actions: Dictionary = {},
	snippet_viewer: CodeSnippetViewer = null
) -> bool:
	if steps.is_empty():
		return false
	_active_snippet_viewer = snippet_viewer
	_trace_runner.configure_trace(steps, player_actions)
	if not _trace_runner.start_run():
		return false
	_registry.set_execution_lock(true, "Pip is tracing code")
	_trace_runner.advance_step()
	return true


func get_state_visualizer() -> ObjectStateVisualizer:
	return _state_visualizer


func get_trace_runner() -> TraceExecutionRunner:
	return _trace_runner


func get_prediction_session() -> OutcomePredictionSession:
	return _prediction_session


func _disable_floor_preview_cameras(node: Node) -> void:
	if node is Camera3D:
		(node as Camera3D).current = false
	for child in node.get_children():
		_disable_floor_preview_cameras(child)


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


func _on_focus_changed(
	_previous_object_id: StringName, _current_snapshot: InteractionIndicatorSnapshot
) -> void:
	_update_status_hud()


func _on_interaction_triggered(snapshot: InteractionIndicatorSnapshot) -> void:
	if snapshot == null:
		return
	if snapshot.object_id == RUN_CONSOLE_OBJECT_ID:
		activate_run_console()
		_update_status_hud()
		return

	var handled := _concept_actions.use_object(snapshot.object_id)
	if handled and not _prediction_session.is_locked():
		var concept_snap := _concept_registry.get_concept_snapshot(snapshot.object_id)
		if concept_snap != null:
			_prediction_session.record_prediction_by_object(
				snapshot.object_id, concept_snap.value_current
			)
		elif (
			_concept_actions.get_prop_role(snapshot.object_id)
			== RoomConceptActions.PropRole.COUNTABLE
		):
			var chairs_snap := _concept_registry.get_concept_snapshot_by_key(&"chairs")
			if chairs_snap != null:
				_prediction_session.record_prediction_by_object(
					chairs_snap.object_id, chairs_snap.value_current
				)
	if _player != null and is_instance_valid(_player):
		_update_proximity_focus()
	if _event_label != null:
		_event_label.text = "Interacted: %s" % snapshot.object_label
	_update_status_hud()


func _on_interaction_blocked(snapshot: InteractionIndicatorSnapshot, reason: String) -> void:
	if _event_label != null:
		_event_label.text = "Blocked: %s (%s)" % [snapshot.object_label, reason]
	_update_status_hud()


func _on_zoom_snapshot_changed(_snapshot: CameraZoomSnapshot) -> void:
	_update_status_hud()


func _on_trace_active_line_changed(line_number: int, _step_index: int) -> void:
	if line_number <= 0 and _pip_actor != null and _pip_actor.is_busy():
		return
	if _active_snippet_viewer != null and is_instance_valid(_active_snippet_viewer):
		_active_snippet_viewer.highlight_active_line(line_number)
	if _event_label != null and line_number > 0:
		_event_label.text = "Pip running line %d..." % line_number


func _on_trace_pip_action_requested(step: TraceExecutionStep, is_match: bool) -> void:
	if _pip_actor == null:
		return
	_active_retrace_step = step
	var target_pos := DEFAULT_PIP_HOME_POSITION
	if _state_slots_by_id.has(step.object_id):
		var state_slot := _state_slots_by_id[step.object_id] as ObjectStateVisualSlot
		if is_instance_valid(state_slot):
			target_pos = state_slot.global_position
	_pip_actor.begin_step_action(target_pos, step, is_match)


func _on_pip_arrived_at_target(_target_position: Vector3) -> void:
	if _active_retrace_step == null:
		return
	if _active_retrace_step.expected_value != null:
		_concept_actions.retrace_object_value(
			_active_retrace_step.object_id, _active_retrace_step.expected_value
		)
	_active_retrace_step = null


func _on_pip_step_animation_completed(_step_index: int) -> void:
	if _trace_runner.is_running():
		_trace_runner.advance_step()
		return
	if not _pending_execution_finish.is_empty():
		var finish_data := _pending_execution_finish.duplicate()
		_pending_execution_finish.clear()
		_finalize_trace_execution(
			bool(finish_data["all_matched"]), int(finish_data["first_mismatch_step"])
		)


func _on_trace_execution_finished(all_matched: bool, first_mismatch_step: int) -> void:
	if _pip_actor != null and _pip_actor.is_busy():
		_pending_execution_finish = {
			"all_matched": all_matched,
			"first_mismatch_step": first_mismatch_step,
		}
		return
	_finalize_trace_execution(all_matched, first_mismatch_step)


func _finalize_trace_execution(all_matched: bool, first_mismatch_step: int) -> void:
	set_sidebar_open(false)
	if not all_matched:
		_prediction_session.reopen_for_revision()
	if _pip_actor != null:
		var summary := "Correct!" if all_matched else "Try again!"
		_pip_actor.return_home(summary, all_matched)
	if _event_label != null:
		_event_label.text = (
			"Prediction matched! All object states verified."
			if all_matched
			else (
				"Prediction mismatch at step %d - edit objects and press RUN again."
				% first_mismatch_step
			)
		)


func _build_prediction_overlay() -> void:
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
		if _event_label != null:
			var label_text := target.target_label if target != null else String(object_id)
			_event_label.text = (
				"Saved prediction: %s = %s (walk to RUN to test)" % [label_text, str(parsed_value)]
			)
	_close_prediction_dialog()


func _on_prediction_cleared(object_id: StringName) -> void:
	var target_id := _prediction_session.resolve_target_id_for_object(object_id)
	if target_id != &"":
		_prediction_session.clear_prediction(target_id)
	if _state_visualizer.has_object(object_id):
		_state_visualizer.apply_step_update(
			object_id, 0, 0, ObjectStateSnapshot.VisualState.IDLE, ""
		)
	if _event_label != null:
		_event_label.text = "Cleared prediction for %s" % String(object_id)
	_close_prediction_dialog()


func _on_prediction_dialog_cancelled() -> void:
	_close_prediction_dialog()


func _ensure_run_console(floor_root: Node) -> void:
	if _find_run_console_slot(floor_root) != null:
		return
	var packed := ResourceLoader.load(RUN_CONSOLE_SCENE_PATH) as PackedScene
	if packed == null:
		return
	var console := packed.instantiate() as Node3D
	if console == null:
		return
	console.position = DEFAULT_RUN_CONSOLE_POSITION
	floor_root.add_child(console)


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


func _setup_default_floor_predictions(puzzle_id: StringName) -> void:
	var target_ids := _pick_predictable_object_ids()
	if target_ids.is_empty():
		return
	var targets: Array[PredictionTarget] = []
	var steps: Array[TraceExecutionStep] = []
	for idx in target_ids.size():
		var obj_id := target_ids[idx]
		var slot := _slots_by_id.get(obj_id) as InteractableObjectSlot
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
	configure_floor_prediction_puzzle(puzzle_id, targets, steps, _active_snippet_viewer)


func _collect_object_positions() -> Dictionary:
	var positions: Dictionary = {}
	for obj_id: StringName in _slots_by_id.keys():
		var slot := _slots_by_id[obj_id] as InteractableObjectSlot
		if is_instance_valid(slot):
			positions[obj_id] = slot.global_position
	return positions


func _pick_predictable_object_ids() -> Array[StringName]:
	var targets: Array[StringName] = []
	for obj_id: StringName in _state_slots_by_id.keys():
		if obj_id == RUN_CONSOLE_OBJECT_ID:
			continue
		var snap := _state_visualizer.get_state_snapshot(obj_id)
		if snap != null and (snap.concept_key == &"variable" or snap.concept_key == &"storage"):
			targets.append(obj_id)
		if targets.size() >= 3:
			return targets
	for obj_id: StringName in _state_slots_by_id.keys():
		if obj_id == RUN_CONSOLE_OBJECT_ID:
			continue
		if not targets.has(obj_id):
			targets.append(obj_id)
		if targets.size() >= 3:
			break
	return targets


func _update_status_hud() -> void:
	if _status_label == null:
		return
	var zoom_snapshot := _zoom_controller.get_zoom_snapshot()
	var zoom_mode_name := _format_zoom_mode(zoom_snapshot.zoom_mode)
	var limit_tag := ""
	if zoom_snapshot.is_at_max_zoom():
		limit_tag = " MAX"
	elif zoom_snapshot.is_at_min_zoom():
		limit_tag = " MIN"
	var zoom_text := "%s (%.1fm%s)" % [zoom_mode_name, zoom_snapshot.distance_current, limit_tag]

	var focused_id := _registry.get_focused_object_id()
	if focused_id == &"":
		_status_label.text = "Focused: None | Zoom: %s" % zoom_text
		return
	var snapshot := _registry.get_indicator_snapshot(focused_id)
	var focus_text := snapshot.object_label if snapshot != null else String(focused_id)
	_status_label.text = "Focused: %s | Zoom: %s" % [focus_text, zoom_text]


func _format_zoom_mode(mode: int) -> String:
	if mode == ZOOM_MODE.OVERVIEW:
		return "OVERVIEW"
	return "FOLLOW"


func _setup_held_item_hud() -> void:
	var hud_layer := CanvasLayer.new()
	hud_layer.name = "HeldItemHudLayer"
	hud_layer.layer = 10
	add_child(hud_layer)

	var packed_banner := ResourceLoader.load(HELD_ITEM_BANNER_SCENE_PATH) as PackedScene
	if packed_banner != null:
		_held_item_banner = packed_banner.instantiate() as HeldItemBanner
		if _held_item_banner != null:
			hud_layer.add_child(_held_item_banner)
			_held_item_banner.set_held_item(_concept_actions.get_held_item_label())

	var packed_sidebar := ResourceLoader.load(ORDER_SIDEBAR_SCENE_PATH) as PackedScene
	if packed_sidebar != null:
		_order_sidebar = packed_sidebar.instantiate() as ActionOrderSidebar
		if _order_sidebar != null:
			hud_layer.add_child(_order_sidebar)
			_order_sidebar.set_panel_visible(_sidebar_open, false)
			_order_sidebar.set_steps(_concept_actions.get_recorded_steps())


func _on_held_item_changed(item_label: String) -> void:
	if _held_item_banner != null:
		_held_item_banner.set_held_item(item_label)


func _on_recorded_steps_changed(steps: Array[Dictionary]) -> void:
	if _order_sidebar != null:
		_order_sidebar.set_steps(steps)
