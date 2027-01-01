class_name MainGameplay
extends Node3D

## Central gameplay host that loads any office floor scene and delegates focus
## (PlayerFocusFinder), floor setup (FloorHudSetup), predictions
## (GameplayPredictionPanel), and Pip trace execution (GameplayTraceFlow).

signal sidebar_visibility_changed(is_open: bool)

const MAIN_MENU_SCENE_PATH := "res://features/ui/scenes/ui/menus/main_menu.tscn"
const ORDER_SIDEBAR_SCENE_PATH := "res://features/ui/scenes/ui/hud/action_order_sidebar.tscn"
const HELD_ITEM_BANNER_SCENE_PATH := "res://features/ui/scenes/ui/hud/held_item_banner.tscn"
const RUN_CONSOLE_OBJECT_ID := &"run_console"
const DEFAULT_SPAWN_POSITION := Vector3(0.0, 0.0, 3.6)

const PLAYABLE_FLOOR_SCENES: Array[String] = [
	"res://features/gameplay/scenes/levels/floor_01_guest_area.tscn",
	"res://features/gameplay/scenes/levels/floor_02_reception_desk.tscn",
	"res://features/gameplay/scenes/levels/floor_05_copy_prep.tscn",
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
var _prediction_panel: GameplayPredictionPanel = GameplayPredictionPanel.new()
var _trace_flow: GameplayTraceFlow = GameplayTraceFlow.new()

var _active_floor_node: Node = null
var _active_floor_index: int = 0
var _slots_bound: Array[InteractableObjectSlot] = []
var _slots_by_id: Dictionary = {}
var _state_slots_by_id: Dictionary = {}
var _expected_floor_steps: Array[TraceExecutionStep] = []
var _active_snippet_viewer: CodeSnippetViewer = null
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
	_prediction_panel.mount_on(self)
	set_sidebar_open(false)
	_zoom_controller.zoom_snapshot_changed.connect(
		func(_snap: CameraZoomSnapshot) -> void: GameplayTraceFlow.update_status_hud(self)
	)
	if _zoom_camera != null:
		_zoom_camera.make_current()
	if _zoom_rig != null:
		_zoom_rig.bind_to_controller(_zoom_controller)
	if _pip_actor != null:
		_pip_actor.arrived_at_target.connect(
			func(_pos: Vector3) -> void: _trace_flow.on_pip_arrived_at_target(self)
		)
		_pip_actor.step_animation_completed.connect(
			func(_idx: int) -> void: _trace_flow.on_pip_step_animation_completed(self)
		)
	_setup_held_item_hud()
	load_floor_index(0)


func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _process(_delta: float) -> void:
	_trace_flow.step_camera_follow(self)
	if _player == null:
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
		_handle_key_event(event as InputEventKey)
	elif not _sidebar_open and event is InputEventMouseButton:
		_handle_mouse_button_event(event as InputEventMouseButton)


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
	FloorHudSetup.disable_preview_cameras(floor_instance, _zoom_camera)
	FloorHudSetup.ensure_run_console(floor_instance, RUN_CONSOLE_OBJECT_ID)
	if _zoom_camera != null:
		_zoom_camera.make_current()

	_slots_bound = _binder.bind_floor_root(floor_instance, _registry)
	_slots_by_id.clear()
	for slot in _slots_bound:
		_slots_by_id[slot.object_id] = slot
	_concept_actions.bind_room_slots(_slots_bound)
	_concept_actions._player_node = _player
	_state_slots_by_id.clear()
	for state_slot in _state_binder.bind_floor_from_interactables(_slots_bound, _state_visualizer):
		_state_slots_by_id[state_slot.object_id] = state_slot

	GameplayPredictionPanel.setup_default_floor_predictions(self, StringName(floor_instance.name))
	_position_actors_for_floor()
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
	GameplayTraceFlow.update_status_hud(self)
	return true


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


func activate_run_console() -> bool:
	return _trace_flow.activate_run_console(self)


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


func _position_actors_for_floor() -> void:
	if _player != null:
		_player.position = DEFAULT_SPAWN_POSITION
		_player.set_walk_area(-3.6, 4.4, 5.2, 5.8)
		_last_player_position = _player.global_position
		_proximity_focused_id = &""
		_update_proximity_focus()
	if _pip_actor != null:
		_pip_actor.set_walk_area(-3.6, 4.4, 5.2, 5.8)
		var pip_home := FloorHudSetup.DEFAULT_PIP_HOME_POSITION
		var console_slot := _slots_by_id.get(RUN_CONSOLE_OBJECT_ID) as InteractableObjectSlot
		if console_slot != null and is_instance_valid(console_slot):
			pip_home = console_slot.global_position + FloorHudSetup.PIP_RUN_CONSOLE_OFFSET
		_pip_actor.set_home_position(pip_home)
		if _player != null:
			_pip_actor.set_other_characters([_player])
			_player.set_other_characters([_pip_actor])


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
	_registry.focus_changed.connect(
		func(_p: StringName, _c: InteractionIndicatorSnapshot) -> void:
			GameplayTraceFlow.update_status_hud(self)
	)
	_registry.interaction_triggered.connect(_on_interaction_triggered)
	_registry.interaction_blocked.connect(_on_interaction_blocked)
	_concept_actions.held_item_changed.connect(_on_held_item_changed)
	_concept_actions.recorded_steps_changed.connect(_on_recorded_steps_changed)
	_on_held_item_changed(_concept_actions.get_held_item_label())
	_on_recorded_steps_changed(_concept_actions.get_recorded_steps())

	_state_visualizer = ObjectStateVisualizer.new()
	_trace_runner = TraceExecutionRunner.new(_state_visualizer)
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
	_prediction_session = OutcomePredictionSession.new()
	_expected_floor_steps.clear()


func _handle_key_event(key_event: InputEventKey) -> void:
	if not key_event.pressed or key_event.echo:
		return
	if _prediction_panel.is_open():
		if key_event.keycode == KEY_ESCAPE:
			_prediction_panel.close(self)
		return
	if key_event.keycode == KEY_TAB:
		toggle_sidebar()
		return
	if _sidebar_open:
		if key_event.keycode == KEY_ESCAPE:
			set_sidebar_open(false)
		return
	match key_event.keycode:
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


func _handle_mouse_button_event(mouse_event: InputEventMouseButton) -> void:
	if _prediction_panel.is_open() or not mouse_event.pressed:
		return
	if mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:
		_zoom_controller.zoom_by_steps(-1.0)
	elif mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_zoom_controller.zoom_by_steps(1.0)


func _on_backdrop_gui_input(event: InputEvent) -> void:
	if _sidebar_open and event is InputEventMouseButton:
		var me := event as InputEventMouseButton
		if me.pressed and me.button_index == MOUSE_BUTTON_LEFT:
			set_sidebar_open(false)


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
	if (
		snapshot == null
		or (
			_active_floor_node != null and bool(_active_floor_node.get(&"interactions_visual_only"))
		)
	):
		return
	if snapshot.object_id == RUN_CONSOLE_OBJECT_ID:
		activate_run_console()
		GameplayTraceFlow.update_status_hud(self)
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
	GameplayTraceFlow.update_status_hud(self)


func _on_interaction_blocked(snapshot: InteractionIndicatorSnapshot, reason: String) -> void:
	if _event_label != null:
		_event_label.text = "Blocked: %s (%s)" % [snapshot.object_label, reason]
	GameplayTraceFlow.update_status_hud(self)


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
