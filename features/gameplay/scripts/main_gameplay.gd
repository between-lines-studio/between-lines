class_name MainGameplay
extends Node3D

## Global gameplay host that loads any office floor scene and wires BLS-32
## (Object Interaction Indicators) and BLS-72 (Camera Zoom & Focus Inspect)
## uniformly across all levels without per-level hardcoding.

const ZOOM_MODE := CameraZoomSnapshot.ZoomMode

const MAIN_MENU_SCENE_PATH := "res://features/ui/scenes/ui/menus/main_menu.tscn"
const PROXIMITY_FOCUS_RADIUS := 2.6
const DEFAULT_SPAWN_POSITION := Vector3(0.0, 0.0, 3.6)

const PLAYABLE_FLOOR_SCENES: Array[String] = [
	"res://features/gameplay/scenes/levels/floor_01_guest_area.tscn",
	"res://features/gameplay/scenes/levels/floor_02_reception_desk.tscn",
]

var _binder: WorldFloorInteractableBinder = WorldFloorInteractableBinder.new()
var _registry: WorldInteractionRegistry = WorldInteractionRegistry.new()
var _zoom_controller: WorldCameraZoomController = WorldCameraZoomController.new()

var _active_floor_node: Node = null
var _active_floor_index: int = 0
var _slots_bound: Array[InteractableObjectSlot] = []
var _slots_by_id: Dictionary = {}
var _last_player_position: Vector3 = Vector3.INF
var _proximity_focused_id: StringName = &""

@onready var _floor_container: Node3D = $FloorContainer
@onready var _player: OperationsManager = $OperationsManager
@onready var _zoom_rig: WorldCameraZoomRig = $WorldCameraZoomRig
@onready var _zoom_camera: Camera3D = $WorldCameraZoomRig/ZoomCamera
@onready var _floor_label: Label = $GameplayHud/Panel/Margin/VBox/FloorLabel
@onready var _status_label: Label = $GameplayHud/Panel/Margin/VBox/StatusLabel
@onready var _event_label: Label = $GameplayHud/Panel/Margin/VBox/EventLabel


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	_zoom_controller.zoom_snapshot_changed.connect(_on_zoom_snapshot_changed)
	if _zoom_camera != null:
		_zoom_camera.make_current()
	if _zoom_rig != null:
		_zoom_rig.bind_to_controller(_zoom_controller)
	load_floor_index(0)


func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_zoom_controller.unbind_interaction_registry()


func _process(_delta: float) -> void:
	if _player == null:
		return
	if _player.global_position.distance_squared_to(_last_player_position) > 0.0001:
		_last_player_position = _player.global_position
		_update_proximity_focus()
		if _zoom_rig != null:
			_zoom_rig.apply_camera_zoom_snapshot(_zoom_controller.get_zoom_snapshot())


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed:
			if mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_zoom_controller.zoom_by_steps(-1.0)
				return
			if mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_zoom_controller.zoom_by_steps(1.0)
				return
		return

	if event is InputEventKey:
		var key_event := event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
		_handle_key_input(key_event.keycode)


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

	if _player != null:
		_player.position = DEFAULT_SPAWN_POSITION
		_player.set_walk_area(-3.6, 4.4, 5.2, 5.8)
		_last_player_position = _player.global_position
		_proximity_focused_id = &""
		_update_proximity_focus()

	_zoom_controller.exit_inspect_mode()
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
		KEY_F:
			_toggle_inspect_focused_object()
		KEY_ESCAPE:
			_registry.clear_focus()
			_zoom_controller.exit_inspect_mode()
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
	_zoom_controller.unbind_interaction_registry()
	_registry = WorldInteractionRegistry.new()
	_registry.focus_changed.connect(_on_focus_changed)
	_registry.interaction_triggered.connect(_on_interaction_triggered)
	_registry.interaction_blocked.connect(_on_interaction_blocked)
	_zoom_controller.bind_interaction_registry(_registry, true)


func _disable_floor_preview_cameras(node: Node) -> void:
	if node is Camera3D:
		(node as Camera3D).current = false
	for child in node.get_children():
		_disable_floor_preview_cameras(child)


func _toggle_inspect_focused_object() -> void:
	var zoom_snapshot := _zoom_controller.get_zoom_snapshot()
	var focused_id := _registry.get_focused_object_id()
	if (
		zoom_snapshot.zoom_mode == ZOOM_MODE.INSPECT_OBJECT
		and (focused_id == &"" or focused_id == zoom_snapshot.focus_object_id)
	):
		_zoom_controller.exit_inspect_mode()
		return
	if focused_id == &"" or not _slots_by_id.has(focused_id):
		return
	var slot := _slots_by_id[focused_id] as InteractableObjectSlot
	_zoom_controller.inspect_object(focused_id, slot.global_position)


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
	var best_id: StringName = &""
	var best_dist_sq := PROXIMITY_FOCUS_RADIUS * PROXIMITY_FOCUS_RADIUS
	for slot in _slots_bound:
		if not is_instance_valid(slot):
			continue
		var offset := slot.global_position - origin
		var dist_sq := offset.x * offset.x + offset.z * offset.z
		if dist_sq <= best_dist_sq:
			best_dist_sq = dist_sq
			best_id = slot.object_id
	return best_id


func _on_focus_changed(
	_previous_object_id: StringName, _current_snapshot: InteractionIndicatorSnapshot
) -> void:
	_update_status_hud()


func _on_interaction_triggered(snapshot: InteractionIndicatorSnapshot) -> void:
	if _event_label != null:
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
	match mode:
		ZOOM_MODE.OVERVIEW:
			return "OVERVIEW"
		ZOOM_MODE.INSPECT_OBJECT:
			return "INSPECT"
		_:
			return "FOLLOW"
