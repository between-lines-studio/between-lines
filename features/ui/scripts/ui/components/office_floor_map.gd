class_name OfficeFloorMap
extends Control

## The floor directory's climbing tree (level_map.md, "The tree"), laid out in
## office_floor_map.tscn: under Canvas sit the ledger, the trunk and branches, the connectors,
## the chapter tags, the START hub, the 30 floors and their 120 requests at their canvas
## positions. Arrow keys follow each node's focus neighbours, set in the scene along the drawn
## connectors. This script moves the camera (Canvas's position and scale), shows states and
## asks to enter; the screen decides with LevelProgress.

signal floor_selected(floor_number: int)
signal challenge_selected(floor_number: int, index: int)
signal enter_requested(floor_number: int)
signal overview_toggled(on: bool)

const START := Vector2i.ZERO
const NONE := Vector2i(-1, -1)
const GLIDE_TIME := 0.18
const SAFE_MARGIN := 24.0
const PAN_SPEED := 900.0
const WHEEL_STEP := 60.0
## Where the camera centre may go, in canvas px: the tree with its 40 px margin.
const PAN_BOUNDS := Rect2(-913.0, -3090.0, 1480.0, 3230.0)
const OVERVIEW_SCALE := 0.35
## The overview is centred on this x and pans vertically only.
const OVERVIEW_CENTRE_X := -172.0
## In the overview a floor shows at 55% of its size rather than 35%, so it stays readable.
const OVERVIEW_NODE_GROWTH := 0.55 / OVERVIEW_SCALE
const CONNECTOR_WIDTH := 4.0
const REFUSED_CONNECTOR_WIDTH := 3.0

## Tiled along a connector to a locked floor, and to a not-ready one.
@export var dash_texture: Texture2D
@export var dot_texture: Texture2D

var reduce_motion := false

var _nodes: Dictionary[Vector2i, OfficeFloorNode] = {}
var _states: Dictionary[int, OfficeFloorNode.Progress] = {}
## Each floor's arrow neighbours that lead to one of its requests, which the overview hides:
## {floor node: {neighbour property: path}}.
var _request_neighbours: Dictionary[OfficeFloorNode, Dictionary] = {}
var _camera := Vector2.ZERO
var _view_scale := 1.0
var _overview := false
var _locked := false
var _reserved: Array[Rect2] = []
## The height along the bottom the status strip covers while a note shows.
var _bottom_reserve := 0.0
var _tween: Tween
var _dragging := false
var _hovered: OfficeFloorNode
var _tag_owner: OfficeFloorNode
## The node the map opened on; its first fit also keeps the START hub in view (Floors 1-2).
var _opening: OfficeFloorNode
var _pending_centre := NONE

@onready var _canvas: Control = $Canvas
@onready var _links: Node = $Canvas/Links
@onready var _chapter_tags: Node = $Canvas/ChapterTags
@onready var _hidden_in_overview: Array[CanvasItem] = [
	$Canvas/Stubs, $Canvas/Twigs, $Canvas/ChapterTags, $Canvas/Requests
]


func _ready() -> void:
	var stops: Array[Node] = [$Canvas/Start]
	stops.append_array($Canvas/Requests.get_children())
	stops.append_array($Canvas/Floors.get_children())
	for node: OfficeFloorNode in stops:
		_nodes[node.target()] = node
		node.focus_entered.connect(_on_node_focused.bind(node))
		node.gui_input.connect(_on_node_gui_input.bind(node))
		node.mouse_entered.connect(_on_node_hovered.bind(node, true))
		node.mouse_exited.connect(_on_node_hovered.bind(node, false))
		if node.is_floor():
			_request_neighbours[node] = _neighbours_to_requests(node)
	resized.connect(_on_resized)
	_apply_view()


func _process(delta: float) -> void:
	if _locked or focused_target() == NONE:
		return
	var actions: Array[StringName] = [
		&"map_pan_left", &"map_pan_right", &"map_pan_up", &"map_pan_down"
	]
	for action: StringName in actions:
		if not InputMap.has_action(action):
			return
	var pan := Input.get_vector(actions[0], actions[1], actions[2], actions[3])
	if not pan.is_zero_approx():
		_pan_by(pan * PAN_SPEED * delta)


## START, then floors 1-30: the map's part of the Tab order.
func tab_stops() -> Array[Control]:
	var stops: Array[Control] = [_nodes[START]]
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		stops.append(_nodes[Vector2i(floor_number, 0)])
	return stops


func control_for(target: Vector2i) -> OfficeFloorNode:
	return _nodes.get(target)


func floor_node(floor_number: int) -> OfficeFloorNode:
	return _nodes.get(Vector2i(floor_number, 0))


func request_node(floor_number: int, index: int) -> OfficeFloorNode:
	return _nodes.get(Vector2i(floor_number, index))


## The focused map target, or NONE when focus is outside the map.
func focused_target() -> Vector2i:
	if not is_inside_tree():
		return NONE
	var node := get_viewport().gui_get_focus_owner() as OfficeFloorNode
	if node != null and _nodes.get(node.target()) == node:
		return node.target()
	return NONE


## Focuses target and centres the camera on it: at once on first open, or with the usual glide
## when glide is true (HOME and the START button). With focus false the opening view is set
## but nothing is focused yet (the lift intro focuses later).
func centre_on(target: Vector2i, glide: bool = false, focus: bool = true) -> void:
	var node := control_for(target)
	if node == null:
		return
	if glide:
		focus_target(target)
		return
	_opening = node
	if size.x <= 0.0:
		_pending_centre = target
	if not _overview:
		_set_view(_clamp_camera(node.position + node.size * 0.5), _view_scale)
	if focus:
		node.set_meta(&"glide", false)
		node.grab_focus()
	_follow.call_deferred(node, false)


func focus_target(target: Vector2i, glide: bool = true) -> void:
	var node := control_for(target)
	if node == null or not node.is_visible_in_tree():
		return
	if node.has_focus():
		_follow(node, glide)
		return
	node.set_meta(&"glide", glide)
	node.grab_focus()


## Shows each floor's state on the floor, its requests, its connector and its chapter tag.
func set_states(states: Dictionary[int, OfficeFloorNode.Progress], approved: int) -> void:
	_states = states.duplicate()
	for node: OfficeFloorNode in _nodes.values():
		if node.floor_number > 0:
			node.set_state(_state_of(node.floor_number))
	_style_links()
	for tag: Control in _chapter_tags.get_children():
		var first: int = tag.get_meta(&"floor")
		tag.get_node(^"Row/Lock").visible = _state_of(first) == OfficeFloorNode.Progress.LOCKED
	_nodes[START].accessibility_name = (
		"Start, Lift Lobby. %d of %d floors approved." % [approved, FloorDirectory.count()]
	)


## Sets the accessible description of a floor (n, 0) or a request (n, 1-4).
func set_description(target: Vector2i, description: String) -> void:
	var node := control_for(target)
	if node != null:
		node.accessibility_description = description


## The part of the map the toolbar and KEY card cover, and the height along the bottom the
## status strip covers while a note shows (0 when none does). A new height refits the focus.
func set_reserved_rects(rects: Array[Rect2], bottom: float = 0.0) -> void:
	_reserved = rects
	if is_equal_approx(bottom, _bottom_reserve):
		return
	_bottom_reserve = bottom
	var node := control_for(focused_target())
	if node != null:
		_follow(node, false)


func is_overview() -> bool:
	return _overview


## While locked (the lift ride plays), the map ignores arrows, pan and clicks.
func set_input_locked(locked: bool) -> void:
	_locked = locked


func set_overview(on: bool) -> void:
	if on == _overview:
		return
	_overview = on
	var focused := focused_target()
	for item: CanvasItem in _hidden_in_overview:
		item.visible = not on
	for node: OfficeFloorNode in _nodes.values():
		if node.request_index > 0:
			node.focus_mode = Control.FOCUS_NONE if on else Control.FOCUS_ALL
		else:
			node.set_overview(on, OVERVIEW_NODE_GROWTH)
	# Arrows that lead to a hidden request do nothing in the overview.
	for node: OfficeFloorNode in _request_neighbours:
		var paths: Dictionary = _request_neighbours[node]
		for property: StringName in paths:
			node.set(property, NodePath(".") if on else paths[property])
	_style_links()
	if on and focused.y > 0:
		focused = Vector2i(focused.x, 0)
		_nodes[focused].grab_focus()
	var centre := _centre_of(focused if focused != NONE else START)
	if on:
		_glide_to(_overview_camera(centre.y), OVERVIEW_SCALE)
	else:
		_glide_to(_clamp_to_bounds(centre, 1.0), 1.0)
	_update_tag()
	overview_toggled.emit(on)


## The screen shift that brings rect inside safe and out of reserved (the toolbar and KEY
## card corner), the smaller way round. A rect too big for safe is centred on it.
static func fit_shift(rect: Rect2, safe: Rect2, reserved_rects: Array[Rect2]) -> Vector2:
	var shift := Vector2(
		_axis_shift(rect.position.x, rect.end.x, safe.position.x, safe.end.x),
		_axis_shift(rect.position.y, rect.end.y, safe.position.y, safe.end.y)
	)
	for reserved: Rect2 in reserved_rects:
		var moved := Rect2(rect.position + shift, rect.size)
		if not reserved.has_area() or not moved.intersects(reserved):
			continue
		var left := reserved.position.x - moved.end.x
		var down := reserved.end.y - moved.position.y
		var left_fits := moved.position.x + left >= safe.position.x
		var down_fits := moved.end.y + down <= safe.end.y
		if left_fits and (absf(left) <= absf(down) or not down_fits):
			shift.x += left
		elif down_fits:
			shift.y += down
	return shift


static func _axis_shift(low: float, high: float, safe_low: float, safe_high: float) -> float:
	if high - low > safe_high - safe_low:
		return (safe_low + safe_high) * 0.5 - (low + high) * 0.5
	if low < safe_low:
		return safe_low - low
	if high > safe_high:
		return safe_high - high
	return 0.0


func _state_of(floor_number: int) -> OfficeFloorNode.Progress:
	return _states.get(floor_number, OfficeFloorNode.Progress.LOCKED)


## A connector shows the state of the floor it leads to: dashed when locked, dotted when not
## ready, solid otherwise. Its width keeps a readable line in the overview's zoom.
func _style_links() -> void:
	var growth := OVERVIEW_NODE_GROWTH if _overview else 1.0
	for link: Line2D in _links.get_children():
		match _state_of(link.get_meta(&"floor")):
			OfficeFloorNode.Progress.LOCKED:
				link.texture = dash_texture
				link.width = REFUSED_CONNECTOR_WIDTH * growth
			OfficeFloorNode.Progress.NOT_READY:
				link.texture = dot_texture
				link.width = REFUSED_CONNECTOR_WIDTH * growth
			_:
				link.texture = null
				link.width = CONNECTOR_WIDTH * growth


func _neighbours_to_requests(node: OfficeFloorNode) -> Dictionary:
	var paths := {}
	for property: StringName in [
		&"focus_neighbor_top",
		&"focus_neighbor_bottom",
		&"focus_neighbor_left",
		&"focus_neighbor_right"
	]:
		var path: NodePath = node.get(property)
		var other := node.get_node_or_null(path) as OfficeFloorNode
		if other != null and other.request_index > 0:
			paths[property] = path
	return paths


# ---------------------------------------------------------------- camera


func _apply_view() -> void:
	_canvas.scale = Vector2.ONE * _view_scale
	_canvas.position = (size * 0.5 - _camera * _view_scale).round()


func _set_view(to_camera: Vector2, to_scale: float) -> void:
	_camera = to_camera
	_view_scale = to_scale
	_apply_view()


func _centre_of(target: Vector2i) -> Vector2:
	var node := control_for(target)
	return node.position + node.size * 0.5 if node != null else Vector2.ZERO


## The rectangle the camera keeps the focused group in: the map minus SAFE_MARGIN and, while a
## note shows, minus the status strip along the bottom.
func _safe_rect() -> Rect2:
	return Rect2(Vector2.ZERO, size - Vector2(0.0, _bottom_reserve)).grow(-SAFE_MARGIN)


func _follow(node: OfficeFloorNode, glide: bool) -> void:
	_update_tag()
	if _overview or size.x <= 0.0:
		return
	var wanted := _camera_for(node)
	if wanted.is_equal_approx(_camera):
		return
	if glide:
		_glide_to(wanted, _view_scale)
	else:
		_set_view(wanted, _view_scale)


## The camera centre that keeps node, its floor's fan and its focus tag in the safe area.
func _camera_for(node: OfficeFloorNode) -> Vector2:
	var group := _screen_rect(node)
	if node.floor_number > 0:
		for index: int in range(5):
			var member := control_for(Vector2i(node.floor_number, index))
			if member != null:
				group = group.merge(_screen_rect(member))
		var tag := node.get_node_or_null(^"Tag") as Control
		if tag != null and tag.visible:
			group = group.merge(_screen_rect(tag))
	if node == _opening:
		var hub := _nodes[START]
		var with_hub := group.merge(_screen_rect(hub)).merge(
			_screen_rect(hub.get_node(^"Body/Plate"))
		)
		if with_hub.size.x <= _safe_rect().size.x and with_hub.size.y <= _safe_rect().size.y:
			group = with_hub
	var grown: Array[Rect2] = []
	for rect: Rect2 in _reserved:
		grown.append(rect.grow(SAFE_MARGIN))
	var wanted := _camera - fit_shift(group, _safe_rect(), grown) / _view_scale
	# Near the canvas edge the group may need the view past the canvas: the bounds grow to it.
	var half := size * 0.5 / _view_scale
	return _clamp_to_bounds(wanted, _view_scale, PAN_BOUNDS.merge(Rect2(wanted - half, half * 2.0)))


## control's rectangle in this control's coordinates, as drawn now.
func _screen_rect(control: Control) -> Rect2:
	var rect := control.get_global_rect()
	rect.position -= global_position
	return rect


func _clamp_camera(point: Vector2) -> Vector2:
	if _overview:
		return _overview_camera(point.y)
	return _clamp_to_bounds(point, _view_scale)


func _clamp_to_bounds(point: Vector2, view_scale: float, bounds: Rect2 = PAN_BOUNDS) -> Vector2:
	var half := size * 0.5 / view_scale
	return Vector2(
		_clamp_axis(point.x, bounds.position.x + half.x, bounds.end.x - half.x),
		_clamp_axis(point.y, bounds.position.y + half.y, bounds.end.y - half.y)
	)


## The overview camera: x fixed on the tree, y kept inside the canvas.
func _overview_camera(y: float) -> Vector2:
	var point := _clamp_to_bounds(Vector2(OVERVIEW_CENTRE_X, y), OVERVIEW_SCALE)
	return Vector2(OVERVIEW_CENTRE_X, point.y)


## value inside low..high, or their middle when the view is larger than the canvas.
static func _clamp_axis(value: float, low: float, high: float) -> float:
	return (low + high) * 0.5 if low > high else clampf(value, low, high)


func _glide_to(to_camera: Vector2, to_scale: float) -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	if reduce_motion or not is_inside_tree():
		_set_view(to_camera, to_scale)
		return
	var from_camera := _camera
	var from_scale := _view_scale
	_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_method(
		func(t: float) -> void:
			_set_view(from_camera.lerp(to_camera, t), lerpf(from_scale, to_scale, t)),
		0.0,
		1.0,
		GLIDE_TIME
	)


func _pan_by(screen_delta: Vector2) -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	var delta := screen_delta / _view_scale
	if _overview:
		delta.x = 0.0
	_set_view(_clamp_camera(_camera + delta), _view_scale)


func _on_resized() -> void:
	if _pending_centre != NONE and size.x > 0.0:
		var target := _pending_centre
		_pending_centre = NONE
		centre_on(target, false, false)
		return
	_apply_view()


# ---------------------------------------------------------------- input


func _on_node_focused(node: OfficeFloorNode) -> void:
	if node != _opening:
		_opening = null
	var glide: bool = node.get_meta(&"glide", true)
	node.remove_meta(&"glide")
	_follow(node, glide)
	if node.request_index > 0:
		challenge_selected.emit(node.floor_number, node.request_index)
	else:
		floor_selected.emit(node.floor_number)


## Enter or a click on the focused floor asks to enter it; a click elsewhere focuses. Arrow
## keys are left to Godot, which follows the scene's focus neighbours.
func _on_node_gui_input(event: InputEvent, node: OfficeFloorNode) -> void:
	if _locked:
		node.accept_event()
		return
	if event.is_action_pressed(&"ui_accept") and not event.is_echo():
		node.accept_event()
		if node.floor_number > 0:
			enter_requested.emit(node.floor_number)
		return
	if OfficeUiStyle.is_left_press(event):
		node.accept_event()
		node.set_pressed_look(true)
		if node.has_focus() and node.is_floor():
			enter_requested.emit(node.floor_number)
			return
		node.grab_focus()
		return
	var button := event as InputEventMouseButton
	if button != null and not button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		node.set_pressed_look(false)


## Drag pans; the wheel pans up and down (Shift: sideways, Ctrl: overview in and out).
func _gui_input(event: InputEvent) -> void:
	if _locked:
		return
	var button := event as InputEventMouseButton
	if button != null:
		accept_event()
		if button.button_index == MOUSE_BUTTON_LEFT:
			_dragging = button.pressed
			return
		if not button.pressed:
			return
		var step := 0.0
		match button.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				step = WHEEL_STEP
			MOUSE_BUTTON_WHEEL_DOWN:
				step = -WHEEL_STEP
			_:
				return
		if button.ctrl_pressed:
			set_overview(step < 0.0)
		elif button.shift_pressed:
			_pan_by(Vector2(-step, 0.0))
		else:
			_pan_by(Vector2(0.0, -step))
		return
	var motion := event as InputEventMouseMotion
	if motion != null and _dragging:
		_pan_by(-motion.relative)
		accept_event()


func _on_node_hovered(node: OfficeFloorNode, hovered: bool) -> void:
	if hovered:
		_hovered = node
	elif _hovered == node:
		_hovered = null
	_update_tag()


## One focus tag at a time: on the hovered floor or request in pointer mode, else on the
## focused one; none in the overview or on START.
func _update_tag() -> void:
	var owner_node: OfficeFloorNode = null
	if not _overview:
		if OfficeUiStyle.pointer_mode() and _hovered != null:
			owner_node = _hovered
		elif is_inside_tree():
			owner_node = get_viewport().gui_get_focus_owner() as OfficeFloorNode
	if owner_node != null and owner_node.floor_number == 0:
		owner_node = null
	if owner_node == _tag_owner:
		return
	if _tag_owner != null:
		_tag_owner.show_tag(false)
	_tag_owner = owner_node
	if owner_node != null:
		owner_node.show_tag(true)
