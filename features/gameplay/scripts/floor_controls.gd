class_name FloorSessionRuntime
extends Node3D

## Central hub for any loaded office floor scene (via FloorEntry or MainGameplay).
## Coordinates player focus (PlayerFocusFinder), HUD/camera setup (FloorHudSetup),
## predictions (FloorPredictionSync), popups (FloorPredictionOverlays), and Pip
## retrace/validation (PipTraceFlow) with zero per-level hardcoding.

signal sidebar_visibility_changed(is_open: bool)

const CHALLENGE_LOADER = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")
const LEVEL_MAP_SCENE_PATH := "res://features/ui/scenes/ui/menus/level_map.tscn"
const RUN_CONSOLE_OBJECT_ID := &"run_console"
const ROOM_ZOOM_MAX_DISTANCE := 21.4

var floor_number: int = 1
## The challenge being played: C1 first, then the next one after each correct RUN.
var challenge_number: int = 1:
	set(value):
		challenge_number = value
		_concept_actions.challenge_id = value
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
var _overlays: FloorPredictionOverlays = FloorPredictionOverlays.new()
var _trace_flow: PipTraceFlow = PipTraceFlow.new()

var _floor_root: Node = null
var _player: OperationsManager = null
var _pip_actor: PipExecutionActor = null
var _zoom_rig: WorldCameraZoomRig = null
var _zoom_camera: Camera3D = null
var _slots_bound: Array[InteractableObjectSlot] = []
var _slots_by_id: Dictionary = {}
var _state_slots_by_id: Dictionary = {}
var _expected_steps: Array[TraceExecutionStep] = []
var _last_counter_input_by_id: Dictionary = {}
var _last_player_position: Vector3 = Vector3.INF
var _player_initial_position: Vector3 = Vector3.ZERO
var _player_initial_rotation: Vector3 = Vector3.ZERO
var _player_facing_direction: Vector2 = Vector2(0.0, -1.0)
var _proximity_focused_id: StringName = &""

var _sidebar_layer: CanvasLayer = null
var _backdrop_catcher: Control = null
var _memo_panel: Control = null
var _order_sidebar: ActionOrderSidebar = null
var _held_item_banner: HeldItemBanner = null
var _sidebar_open: bool = false


func setup(
	p_floor_root: Node,
	p_floor_number: int = 1,
	p_language_id: String = "python",
	p_challenge_number: int = 1
) -> void:
	_floor_root = p_floor_root
	floor_number = maxi(p_floor_number, 1)
	challenge_number = maxi(p_challenge_number, 1)
	language_id = p_language_id if not p_language_id.is_empty() else "python"


func _ready() -> void:
	if _floor_root == null:
		_floor_root = get_parent()
	if _floor_root == null:
		return

	_registry.interaction_triggered.connect(_on_interaction_triggered)
	_concept_actions.held_item_changed.connect(_on_held_item_changed)
	_concept_actions.recorded_steps_changed.connect(_on_recorded_steps_changed)
	_concept_actions.group_count_changed.connect(_on_group_count_changed)
	_trace_runner.active_line_changed.connect(
		func(line_no: int, _idx: int) -> void:
			_trace_flow.on_trace_active_line_changed(self, line_no)
	)
	_trace_runner.pip_action_requested.connect(
		func(step: TraceExecutionStep, ok: bool) -> void:
			_trace_flow.on_trace_pip_action_requested(self, step, ok)
	)
	_trace_runner.execution_finished.connect(
		func(ok: bool, first_err: int) -> void:
			_trace_flow.on_trace_execution_finished(self, ok, first_err)
	)

	FloorHudSetup.ensure_run_console(_floor_root, RUN_CONSOLE_OBJECT_ID)
	_bind_floor_interactables()
	_player = FloorHudSetup.resolve_or_spawn_player(_floor_root)
	_concept_actions._player_node = _player
	if _player != null:
		_player_initial_position = _player.global_position
		_player_initial_rotation = _player.rotation
		_last_player_position = _player.global_position
		_update_proximity_focus()
	_pip_actor = FloorHudSetup.spawn_pip_actor(self, _floor_root, _player, RUN_CONSOLE_OBJECT_ID)
	if _pip_actor != null:
		_pip_actor.arrived_at_target.connect(
			func(_pos: Vector3) -> void: _trace_flow.on_pip_arrived_at_target(self)
		)
		_pip_actor.step_animation_completed.connect(
			func(_idx: int) -> void: _trace_flow.on_pip_step_animation_completed(self)
		)
	var cam := FloorHudSetup.setup_camera_rig(self, _floor_root, _player, _zoom_controller)
	_zoom_rig = cam["rig"] as WorldCameraZoomRig
	_zoom_camera = cam["camera"] as Camera3D
	var hud := FloorHudSetup.setup_hud_overlays(
		self,
		floor_number,
		challenge_number,
		language_id,
		_concept_actions,
		_on_backdrop_gui_input,
		_on_memo_action_requested,
		_on_memo_language_changed
	)
	_sidebar_layer = hud["layer"] as CanvasLayer
	_backdrop_catcher = hud["backdrop"] as Control
	_memo_panel = hud["memo"] as Control
	_held_item_banner = hud["banner"] as HeldItemBanner
	_order_sidebar = hud["order_sidebar"] as ActionOrderSidebar
	_setup_prediction_overlays()
	_setup_floor_predictions()
	_sync_sidebar_state(false)


func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if _zoom_rig != null and is_instance_valid(_zoom_rig):
		_zoom_rig.unbind_from_controller()


func _process(_delta: float) -> void:
	if _memo_panel != null:
		var panel_open := not bool(_memo_panel.get(&"collapsed"))
		if panel_open != _sidebar_open:
			_sync_sidebar_state(panel_open)
	_trace_flow.step_camera_follow(self)
	if _player == null or not is_instance_valid(_player):
		return
	var moved_delta := _player.global_position - _last_player_position
	var horizontal_move := Vector2(moved_delta.x, moved_delta.z)
	if horizontal_move.length_squared() > 0.0001:
		_player_facing_direction = horizontal_move.normalized()
		_last_player_position = _player.global_position
		_update_proximity_focus()
		if _zoom_rig != null and not _trace_flow.camera_following_pip:
			_zoom_rig.apply_camera_zoom_snapshot(_zoom_controller.get_zoom_snapshot())


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		FloorInputHandler.handle_key_event(self, event as InputEventKey)
	elif event is InputEventMouseButton:
		FloorInputHandler.handle_mouse_button_event(self, event as InputEventMouseButton)


func get_registry() -> WorldInteractionRegistry:
	return _registry


func get_concept_registry() -> ConceptInteractionRegistry:
	return _concept_registry


func get_concept_actions() -> RoomConceptActions:
	return _concept_actions


func get_prediction_session() -> OutcomePredictionSession:
	return _prediction_session


func get_trace_runner() -> TraceExecutionRunner:
	return _trace_runner


func get_state_visualizer() -> ObjectStateVisualizer:
	return _state_visualizer


func activate_run_console() -> bool:
	return _trace_flow.activate_run_console(self)


func check_run(number: int) -> Dictionary:
	var challenge := CHALLENGE_LOADER.load_challenge(floor_number, number, language_id)
	var expected: Dictionary = challenge.get("expected", {})
	var result := RunCheck.compare(expected, RoomCodeValues.read(_concept_actions, number))
	# Multiplying means equal groups, so the right total in uneven groups is still wrong.
	var groups := RoomPropStock.unequal_groups(_concept_actions)
	if not groups.is_empty():
		result["passed"] = false
		result["groups"] = groups
	return result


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
	for state_slot in _state_binder.bind_floor_from_interactables(_slots_bound, _state_visualizer):
		_state_slots_by_id[state_slot.object_id] = state_slot


func _setup_floor_predictions() -> void:
	_expected_steps = FloorPredictionSync.setup_floor_predictions(
		floor_number,
		challenge_number,
		language_id,
		_slots_by_id,
		_state_slots_by_id,
		_concept_registry,
		_state_visualizer,
		_prediction_session,
		RUN_CONSOLE_OBJECT_ID
	)


func _setup_prediction_overlays() -> void:
	_overlays.mount_on(self)
	_overlays.counter_value_confirmed.connect(_on_counter_input_confirmed)
	_overlays.counter_value_cleared.connect(_on_counter_input_cleared)
	_overlays.counter_input_closed.connect(_restore_gameplay_input)
	_overlays.section_chosen.connect(_on_section_chosen)
	_overlays.result_modal_retry.connect(func() -> void: _trace_flow.reset_for_retry(self))
	_overlays.result_modal_quit.connect(_on_result_modal_quit)
	_overlays.result_modal_next.connect(_on_result_modal_next)


func _sync_sidebar_state(is_open: bool) -> void:
	_sidebar_open = is_open
	if _backdrop_catcher != null:
		_backdrop_catcher.visible = is_open
	if _order_sidebar != null:
		_order_sidebar.set_panel_visible(is_open)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if is_open else Input.MOUSE_MODE_HIDDEN)
	sidebar_visibility_changed.emit(is_open)


func _on_held_item_changed(item_label: String) -> void:
	if _held_item_banner != null:
		_held_item_banner.set_held_item(item_label)


func _on_recorded_steps_changed(steps: Array[Dictionary]) -> void:
	if _order_sidebar != null:
		_order_sidebar.set_steps(steps)


func _on_group_count_changed(group_key: StringName, pending_count: int, is_active: bool) -> void:
	_overlays.update_group_count_bubble(_player, group_key, pending_count, is_active)


func _on_backdrop_gui_input(event: InputEvent) -> void:
	if _sidebar_open and event is InputEventMouseButton:
		var me := event as InputEventMouseButton
		if me.pressed and me.button_index == MOUSE_BUTTON_LEFT:
			set_sidebar_open(false)


func _on_memo_action_requested(action: StringName) -> void:
	if action == &"Menu":
		_on_result_modal_quit()
	elif action == &"Undo":
		FloorInputHandler.apply_room_history(self, &"undo")


func _on_memo_language_changed(new_language: String) -> void:
	language_id = new_language
	var pip_running := _trace_runner.is_running() or (_pip_actor != null and _pip_actor.is_busy())
	if not pip_running and _memo_panel != null and _memo_panel.has_method(&"highlight_line"):
		_memo_panel.call(&"highlight_line", 0)


func _update_proximity_focus() -> void:
	var nearest_id := PlayerFocusFinder.find_nearest_slot_id(
		get_world_3d(),
		_player.global_position,
		_player_facing_direction,
		_slots_bound,
		_concept_actions
	)
	if nearest_id == _proximity_focused_id:
		return
	_proximity_focused_id = nearest_id
	if nearest_id == &"":
		_registry.clear_focus()
	else:
		_registry.focus_object(nearest_id)


func _on_interaction_triggered(snapshot: InteractionIndicatorSnapshot) -> void:
	FloorInputHandler.on_interaction_triggered(self, snapshot)


func _on_counter_input_confirmed(object_id: StringName, raw_value: String) -> void:
	var parsed: Variant = PredictionExecutionBridge.parse_predicted_value(raw_value, "int")
	if typeof(parsed) == TYPE_INT and _concept_actions.set_counter_value(object_id, int(parsed)):
		_last_counter_input_by_id[object_id] = str(int(parsed))
		FloorInputHandler.mark_acting(self)
		var is_chair := (
			_concept_actions.get_prop_role(object_id) == RoomConceptActions.PropRole.COUNTABLE
		)
		FloorPredictionSync.record_sequential_prediction(
			_prediction_session,
			_expected_steps,
			&"group_chairs" if is_chair else object_id,
			int(parsed)
		)


func _on_count_confirmed(object_id: StringName) -> void:
	var count := TokenAndTrayActions.confirm_count(_concept_actions, object_id)
	if not _prediction_session.is_locked():
		FloorPredictionSync.record_sequential_prediction(
			_prediction_session,
			_expected_steps,
			RoomCodeValues.line_object_id(_concept_actions, object_id),
			count
		)


func _on_counter_input_cleared(object_id: StringName) -> void:
	_last_counter_input_by_id.erase(object_id)
	_concept_actions.set_counter_value(object_id, 0)


func _on_section_chosen(section_id: StringName) -> void:
	_restore_gameplay_input()
	_concept_actions.use_object(section_id)


func _restore_gameplay_input() -> void:
	if _overlays.is_any_open():
		return
	if _player != null:
		_player.set_input_enabled(true)
	if not _sidebar_open:
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


func _on_result_modal_quit() -> void:
	get_tree().change_scene_to_file(LEVEL_MAP_SCENE_PATH)


func current_challenge() -> Dictionary:
	return CHALLENGE_LOADER.load_challenge(floor_number, challenge_number, language_id)


func has_next_challenge() -> bool:
	return not (
		CHALLENGE_LOADER.load_challenge(floor_number, challenge_number + 1, language_id).is_empty()
	)


func _on_result_modal_next() -> void:
	if not has_next_challenge():
		var ending := String(current_challenge().get("ending", ""))
		if ending.is_empty():
			_on_result_modal_quit()
		else:
			_overlays.show_ending.call_deferred(ending)
		return
	challenge_number += 1
	if bool(_floor_root.get(&"keep_room_between_challenges")):
		RoomRetrace.keep_as_start(_concept_actions)
	if _memo_panel != null and _memo_panel.has_method(&"load_challenge"):
		_memo_panel.call(&"load_challenge", floor_number, challenge_number, language_id)
	_trace_flow.reset_for_retry(self)
