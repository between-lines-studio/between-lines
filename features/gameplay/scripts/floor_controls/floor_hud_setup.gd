class_name FloorHudSetup
extends RefCounted

## Builds and wires the floor's camera zoom rig, sidebar/memo overlay, held-item
## banner, Action Order sidebar, entry fade-in, and player/Pip scene cleanup.

const PLAYER_SCENE_PATH := "res://features/player/scenes/player/operations_manager.tscn"
const PIP_ACTOR_SCENE_PATH := "res://features/world/scenes/npcs/pip_walker.tscn"
const RUN_CONSOLE_SCENE_PATH := "res://features/world/scenes/objects/run_console.tscn"
const MEMO_PANEL_SCENE_PATH := "res://features/ui/scenes/ui/hud/office_memo_panel.tscn"
const ORDER_SIDEBAR_SCENE_PATH := "res://features/ui/scenes/ui/hud/action_order_sidebar.tscn"
const HELD_ITEM_BANNER_SCENE_PATH := "res://features/ui/scenes/ui/hud/held_item_banner.tscn"
const DEFAULT_RUN_CONSOLE_POSITION := Vector3(0.0, 0.0, 2.1)
const DEFAULT_PIP_HOME_POSITION := Vector3(-1.05, 0.0, 2.1)
const PIP_RUN_CONSOLE_OFFSET := Vector3(-1.05, 0.0, 0.0)
const CAMERA_AXIS_DEFAULT := Vector3(0.0, 0.866025, 0.5)
const CAMERA_PITCH_DEGREES := -60.0
const CAMERA_FOV := 40.0
const ROOM_HALF_EXTENTS := Vector2(7.5, 5.2)


static func ensure_run_console(floor_root: Node, console_id: StringName) -> void:
	if find_run_console_slot(floor_root, console_id) != null:
		return
	var packed := ResourceLoader.load(RUN_CONSOLE_SCENE_PATH) as PackedScene
	if packed == null:
		return
	var console := packed.instantiate() as Node3D
	if console == null:
		return
	console.position = DEFAULT_RUN_CONSOLE_POSITION
	floor_root.add_child(console)


static func resolve_or_spawn_player(floor_root: Node) -> OperationsManager:
	var player := find_operations_manager(floor_root)
	if player != null:
		return player
	var packed := ResourceLoader.load(PLAYER_SCENE_PATH) as PackedScene
	if packed == null:
		return null
	player = packed.instantiate() as OperationsManager
	player.position = Vector3(0.0, 0.0, 3.6)
	player.walk_speed = 2.0
	floor_root.add_child(player)
	return player


static func spawn_pip_actor(
	host: Node, floor_root: Node, player: OperationsManager, console_id: StringName
) -> PipExecutionActor:
	remove_static_floor_pip(floor_root)
	var packed := ResourceLoader.load(PIP_ACTOR_SCENE_PATH) as PackedScene
	if packed == null:
		return null
	var pip := packed.instantiate() as PipExecutionActor
	if pip == null:
		return null
	if player != null:
		pip.scale = player.scale
	host.add_child(pip)
	var pip_home := DEFAULT_PIP_HOME_POSITION
	var console_slot := find_run_console_slot(floor_root, console_id)
	if console_slot != null and is_instance_valid(console_slot):
		pip_home = console_slot.global_position + PIP_RUN_CONSOLE_OFFSET
	pip.set_home_position(pip_home)
	if player != null:
		pip.set_other_characters([player])
		player.set_other_characters([pip])
	return pip


static func setup_camera_rig(
	host: Node,
	floor_root: Node,
	player: OperationsManager,
	zoom_controller: WorldCameraZoomController
) -> Dictionary:
	disable_preview_cameras(floor_root, null)
	var rig := WorldCameraZoomRig.new()
	rig.name = "WorldCameraZoomRig"
	rig.camera_axis_direction = CAMERA_AXIS_DEFAULT
	rig.follow_anchor = player
	rig.clamp_to_room_bounds = true
	rig.room_center = Vector3.ZERO
	rig.room_half_extents = ROOM_HALF_EXTENTS
	host.add_child(rig)

	var cam := Camera3D.new()
	cam.name = "ZoomCamera"
	cam.fov = CAMERA_FOV
	cam.rotation_degrees = Vector3(CAMERA_PITCH_DEGREES, 0.0, 0.0)
	rig.add_child(cam)
	rig.camera = cam
	rig.bind_to_controller(zoom_controller)
	zoom_controller.snap_to_target()
	cam.make_current()
	play_entry_fade_in(host)
	return {"rig": rig, "camera": cam}


static func setup_hud_overlays(
	host: Node,
	floor_number: int,
	challenge_number: int,
	language_id: String,
	concept_actions: RoomConceptActions,
	on_backdrop: Callable,
	on_memo_action: Callable,
	on_memo_lang: Callable
) -> Dictionary:
	var layer := CanvasLayer.new()
	layer.name = "SidebarOverlay"
	layer.layer = 10
	host.add_child(layer)

	var root_ctrl := Control.new()
	root_ctrl.name = "SidebarViewportRoot"
	root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root_ctrl)

	var backdrop := Control.new()
	backdrop.name = "BackdropCatcher"
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.visible = false
	backdrop.gui_input.connect(on_backdrop)
	root_ctrl.add_child(backdrop)

	var memo: Control = null
	var packed_memo := ResourceLoader.load(MEMO_PANEL_SCENE_PATH) as PackedScene
	if packed_memo != null:
		memo = packed_memo.instantiate() as Control
		if memo != null:
			root_ctrl.add_child(memo)
			memo.call(&"load_challenge", floor_number, challenge_number, language_id)
			if memo.has_method(&"highlight_line"):
				memo.call(&"highlight_line", 0)
			if memo.has_signal(&"action_requested"):
				memo.connect(&"action_requested", on_memo_action)
			if memo.has_signal(&"language_changed"):
				memo.connect(&"language_changed", on_memo_lang)
			if not bool(memo.get(&"collapsed")):
				memo.call(&"toggle_panel")

	var banner: HeldItemBanner = null
	var packed_banner := ResourceLoader.load(HELD_ITEM_BANNER_SCENE_PATH) as PackedScene
	if packed_banner != null:
		banner = packed_banner.instantiate() as HeldItemBanner
		if banner != null:
			layer.add_child(banner)
			banner.set_held_item(concept_actions.get_held_item_label())

	var order_sb: ActionOrderSidebar = null
	var packed_sb := ResourceLoader.load(ORDER_SIDEBAR_SCENE_PATH) as PackedScene
	if packed_sb != null:
		order_sb = packed_sb.instantiate() as ActionOrderSidebar
		if order_sb != null:
			layer.add_child(order_sb)
			order_sb.set_panel_visible(false, false)
			order_sb.set_steps(concept_actions.get_recorded_steps())

	return {
		"layer": layer,
		"backdrop": backdrop,
		"memo": memo,
		"banner": banner,
		"order_sidebar": order_sb,
	}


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
		else:
			remove_static_floor_pip(child)


static func disable_preview_cameras(node: Node, keep_camera: Camera3D) -> void:
	if node is Camera3D and node != keep_camera:
		(node as Camera3D).current = false
	for child in node.get_children():
		disable_preview_cameras(child, keep_camera)
