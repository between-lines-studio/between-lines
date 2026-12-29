class_name FloorSessionRuntime
extends Node3D

## Global runtime attached to any loaded office floor scene (via FloorEntry or
## MainGameplay). Wires BLS-32 interaction indicators (PR #18 interactive_objects),
## BLS-72 camera zoom/inspect, and PR #16 OfficeMemoPanel sidebar with
## click-outside-to-dismiss cursor management — zero per-level hardcoding.

signal sidebar_visibility_changed(is_open: bool)
## Emitted on RUN with RunCheck.compare's result: {passed, wrong}.
signal run_checked(result: Dictionary)

const ChallengeLoader = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")

const LEVEL_MAP_SCENE_PATH := "res://features/ui/scenes/ui/menus/level_map.tscn"
const PLAYER_SCENE_PATH := "res://features/player/scenes/player/operations_manager.tscn"
const MEMO_PANEL_SCENE_PATH := "res://features/ui/scenes/ui/hud/office_memo_panel.tscn"
const ORDER_SIDEBAR_SCENE_PATH := "res://features/ui/scenes/ui/hud/action_order_sidebar.tscn"
const HELD_ITEM_BANNER_SCENE_PATH := "res://features/ui/scenes/ui/hud/held_item_banner.tscn"
const COUNTER_PROMPT_SCENE_PATH := "res://features/ui/scenes/ui/hud/counter_value_prompt.tscn"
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
var _registry: WorldInteractionRegistry = WorldInteractionRegistry.new()
var _concept_registry: ConceptInteractionRegistry = ConceptInteractionRegistry.new(_registry)
var _concept_actions: RoomConceptActions = RoomConceptActions.new(_concept_registry, _registry)
var _zoom_controller: WorldCameraZoomController = WorldCameraZoomController.new(
	WorldCameraZoomController.DEFAULT_DISTANCE_MIN, ROOM_ZOOM_MAX_DISTANCE
)

var _floor_root: Node = null
var _player: OperationsManager = null
var _zoom_rig: WorldCameraZoomRig = null
var _zoom_camera: Camera3D = null
var _slots_bound: Array[InteractableObjectSlot] = []
var _slots_by_id: Dictionary = {}
var _last_player_position: Vector3 = Vector3.INF
var _player_facing_direction: Vector2 = Vector2(0.0, -1.0)
var _proximity_focused_id: StringName = &""

var _sidebar_layer: CanvasLayer = null
var _backdrop_catcher: Control = null
var _memo_panel: Control = null
var _order_sidebar: ActionOrderSidebar = null
var _held_item_banner: HeldItemBanner = null
var _counter_prompt: CounterValuePrompt = null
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
	_concept_actions.value_entry_requested.connect(_on_value_entry_requested)

	_bind_floor_interactables()
	_resolve_or_spawn_player()
	_setup_camera_zoom_rig()
	_setup_sidebar_overlay()
	_setup_held_item_hud()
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

	var packed_prompt := ResourceLoader.load(COUNTER_PROMPT_SCENE_PATH) as PackedScene
	if packed_prompt != null:
		_counter_prompt = packed_prompt.instantiate() as CounterValuePrompt
		if _counter_prompt != null:
			_sidebar_layer.add_child(_counter_prompt)
			_counter_prompt.value_submitted.connect(_on_counter_value_submitted)
			_counter_prompt.closed.connect(_on_counter_prompt_closed)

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
	elif action == &"Run":
		run_checked.emit(check_run(int(_memo_panel.get(&"challenge_id"))))


func check_run(challenge_id: int) -> Dictionary:
	var challenge := ChallengeLoader.load_challenge(floor_number, challenge_id, language_id)
	var expected: Dictionary = challenge.get("expected", {})
	return RunCheck.compare(expected, RoomCodeValues.read(_concept_actions, challenge_id))


func _handle_key_event(key_event: InputEventKey) -> void:
	if not key_event.pressed or key_event.echo:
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
	if not mouse_event.pressed or _sidebar_open:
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
	var tray_id: StringName = RoomFocusTargets.find_held_kind_tray(
		_concept_actions,
		front_ray_id,
		_measure_horizontal_clearance.bind(origin),
		INTERACTION_RANGE_METERS
	)
	if tray_id != &"":
		return tray_id
	if front_ray_id != &"":
		return RoomFocusTargets.pick_stacked_row(_concept_actions, front_ray_id)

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
	return RoomFocusTargets.pick_stacked_row(_concept_actions, best_id)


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
			and _concept_actions.is_object_aimable(slot.object_id)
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
	var bounds := slot.get_model_bounds()
	if bounds.size == Vector3.ZERO:
		var center_offset := Vector2(
			slot.global_position.x - origin.x, slot.global_position.z - origin.z
		)
		return maxf(center_offset.length() - FALLBACK_OBJECT_RADIUS, 0.0)
	var clamped_x := clampf(origin.x, bounds.position.x, bounds.end.x)
	var clamped_z := clampf(origin.z, bounds.position.z, bounds.end.z)
	return Vector2(origin.x - clamped_x, origin.z - clamped_z).length()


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


func _is_visual_only() -> bool:
	return _floor_root != null and bool(_floor_root.get(&"interactions_visual_only"))


func _on_value_entry_requested(object_id: StringName, label: String, current_value: int) -> void:
	if _counter_prompt == null:
		return
	if _player != null and is_instance_valid(_player):
		_player.set_input_enabled(false)
	_counter_prompt.open(object_id, label, current_value)


func _on_counter_value_submitted(object_id: StringName, value: int) -> void:
	_concept_actions.set_counter_value(object_id, value)


func _on_counter_prompt_closed() -> void:
	if _player != null and is_instance_valid(_player):
		_player.set_input_enabled(true)


func _on_interaction_triggered(snapshot: InteractionIndicatorSnapshot) -> void:
	if snapshot == null or _is_visual_only():
		return
	_concept_actions.use_object(snapshot.object_id)
	if _player != null and is_instance_valid(_player):
		_update_proximity_focus()
