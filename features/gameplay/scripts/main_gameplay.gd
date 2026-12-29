class_name MainGameplay
extends Node3D

## Global gameplay host that loads any office floor scene and wires BLS-32
## (Object Interaction Indicators) and BLS-72 (Camera Zoom & Focus Inspect)
## uniformly across all levels without per-level hardcoding.

signal sidebar_visibility_changed(is_open: bool)

const ZOOM_MODE := CameraZoomSnapshot.ZoomMode

const MAIN_MENU_SCENE_PATH := "res://features/ui/scenes/ui/menus/main_menu.tscn"
const ORDER_SIDEBAR_SCENE_PATH := "res://features/ui/scenes/ui/hud/action_order_sidebar.tscn"
const HELD_ITEM_BANNER_SCENE_PATH := "res://features/ui/scenes/ui/hud/held_item_banner.tscn"
const COUNTER_PROMPT_SCENE_PATH := "res://features/ui/scenes/ui/hud/counter_value_prompt.tscn"
const INTERACTION_RANGE_METERS := 0.5
const FALLBACK_OBJECT_RADIUS := 0.55
const FORWARD_RAY_LENGTH := 1.6
const FRONT_PRIORITY_BIAS := 0.45
const DEFAULT_SPAWN_POSITION := Vector3(0.0, 0.0, 3.6)

const PLAYABLE_FLOOR_SCENES: Array[String] = [
	"res://features/gameplay/scenes/levels/floor_01_guest_area.tscn",
	"res://features/gameplay/scenes/levels/floor_02_reception_desk.tscn",
]

var _binder: WorldFloorInteractableBinder = WorldFloorInteractableBinder.new()
var _registry: WorldInteractionRegistry = WorldInteractionRegistry.new()
var _concept_registry: ConceptInteractionRegistry = ConceptInteractionRegistry.new(_registry)
var _concept_actions: RoomConceptActions = RoomConceptActions.new(_concept_registry, _registry)
var _zoom_controller: WorldCameraZoomController = WorldCameraZoomController.new()

var _active_floor_node: Node = null
var _active_floor_index: int = 0
var _slots_bound: Array[InteractableObjectSlot] = []
var _slots_by_id: Dictionary = {}
var _last_player_position: Vector3 = Vector3.INF
var _player_facing_direction: Vector2 = Vector2(0.0, -1.0)
var _proximity_focused_id: StringName = &""
var _order_sidebar: ActionOrderSidebar = null
var _held_item_banner: HeldItemBanner = null
var _counter_prompt: CounterValuePrompt = null
var _sidebar_open: bool = false

@onready var _floor_container: Node3D = $FloorContainer
@onready var _player: OperationsManager = $OperationsManager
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
	set_sidebar_open(false)
	_zoom_controller.zoom_snapshot_changed.connect(_on_zoom_snapshot_changed)
	if _zoom_camera != null:
		_zoom_camera.make_current()
	if _zoom_rig != null:
		_zoom_rig.bind_to_controller(_zoom_controller)
	_setup_held_item_hud()
	load_floor_index(0)


func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _process(_delta: float) -> void:
	if _player == null:
		return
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
	if not _sidebar_open and event is InputEventMouseButton:
		_handle_mouse_button_event(event as InputEventMouseButton)


func _handle_key_event(key_event: InputEventKey) -> void:
	if not key_event.pressed or key_event.echo:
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
	if not mouse_event.pressed:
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

	if _zoom_camera != null:
		_zoom_camera.make_current()

	_slots_bound = _binder.bind_floor_root(floor_instance, _registry)
	_slots_by_id.clear()
	for slot in _slots_bound:
		_slots_by_id[slot.object_id] = slot
	_concept_actions.bind_room_slots(_slots_bound)

	if _player != null:
		_player.position = DEFAULT_SPAWN_POSITION
		_player.set_walk_area(-3.6, 4.4, 5.2, 5.8)
		_last_player_position = _player.global_position
		_proximity_focused_id = &""
		_update_proximity_focus()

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


func _reset_registry() -> void:
	_registry = WorldInteractionRegistry.new()
	_concept_registry = ConceptInteractionRegistry.new(_registry)
	_concept_actions = RoomConceptActions.new(_concept_registry, _registry)
	_registry.focus_changed.connect(_on_focus_changed)
	_registry.interaction_triggered.connect(_on_interaction_triggered)
	_registry.interaction_blocked.connect(_on_interaction_blocked)
	_concept_actions.held_item_changed.connect(_on_held_item_changed)
	_concept_actions.recorded_steps_changed.connect(_on_recorded_steps_changed)
	_concept_actions.value_entry_requested.connect(_on_value_entry_requested)
	_on_held_item_changed(_concept_actions.get_held_item_label())
	_on_recorded_steps_changed(_concept_actions.get_recorded_steps())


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


func _on_focus_changed(
	_previous_object_id: StringName, _current_snapshot: InteractionIndicatorSnapshot
) -> void:
	_update_status_hud()


func _on_interaction_triggered(snapshot: InteractionIndicatorSnapshot) -> void:
	var visual_only := (
		_active_floor_node != null and bool(_active_floor_node.get(&"interactions_visual_only"))
	)
	if snapshot != null and not visual_only:
		_concept_actions.use_object(snapshot.object_id)
		if _player != null and is_instance_valid(_player):
			_update_proximity_focus()
	if _event_label != null and snapshot != null:
		_event_label.text = "Interacted: %s" % snapshot.object_label
	_update_status_hud()


func _on_interaction_blocked(snapshot: InteractionIndicatorSnapshot, reason: String) -> void:
	if _event_label != null:
		_event_label.text = "Blocked: %s (%s)" % [snapshot.object_label, reason]
	_update_status_hud()


func _on_zoom_snapshot_changed(_snapshot: CameraZoomSnapshot) -> void:
	_update_status_hud()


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

	var packed_prompt := ResourceLoader.load(COUNTER_PROMPT_SCENE_PATH) as PackedScene
	if packed_prompt != null:
		_counter_prompt = packed_prompt.instantiate() as CounterValuePrompt
		if _counter_prompt != null:
			hud_layer.add_child(_counter_prompt)
			_counter_prompt.value_submitted.connect(_on_counter_value_submitted)
			_counter_prompt.closed.connect(_on_counter_prompt_closed)

	var packed_sidebar := ResourceLoader.load(ORDER_SIDEBAR_SCENE_PATH) as PackedScene
	if packed_sidebar != null:
		_order_sidebar = packed_sidebar.instantiate() as ActionOrderSidebar
		if _order_sidebar != null:
			hud_layer.add_child(_order_sidebar)
			_order_sidebar.set_panel_visible(_sidebar_open, false)
			_order_sidebar.set_steps(_concept_actions.get_recorded_steps())


func _on_value_entry_requested(object_id: StringName, label: String, current_value: int) -> void:
	if _counter_prompt == null:
		return
	if _player != null:
		_player.set_input_enabled(false)
	_counter_prompt.open(object_id, label, current_value)


func _on_counter_value_submitted(object_id: StringName, value: int) -> void:
	_concept_actions.set_counter_value(object_id, value)
	_update_status_hud()


func _on_counter_prompt_closed() -> void:
	if _player != null:
		_player.set_input_enabled(not _sidebar_open)


func _on_held_item_changed(item_label: String) -> void:
	if _held_item_banner != null:
		_held_item_banner.set_held_item(item_label)


func _on_recorded_steps_changed(steps: Array[Dictionary]) -> void:
	if _order_sidebar != null:
		_order_sidebar.set_steps(steps)
