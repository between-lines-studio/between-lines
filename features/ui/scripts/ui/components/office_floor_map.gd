@tool
class_name OfficeFloorMap
extends Control

## The floor directory's climbing tree (level_map.md, "The tree"): the START marker at the
## bottom, Chapter 1 and each chapter's first floor on a vertical trunk, the rest of each chapter
## on a dead-end branch, and a fan of four request leaves per floor. It owns the layout, the
## connectors, the camera, the overview and the focus graph (OfficeMapLayout). It only shows
## states and asks to enter; the screen decides with LevelProgress. Godot's automatic spatial
## focus is not used: arrows follow the drawn connectors.

signal floor_selected(floor_number: int)
signal floor_pressed  # Every press on a floor number, even one that is refused.
signal challenge_selected(floor_number: int, index: int)
signal enter_requested(floor_number: int)
signal overview_toggled(on: bool)

const GLIDE_TIME := 0.18
const SAFE_MARGIN := 24.0
## The focus tag sits this far outside the focus ring (level_map.md, Focus tag placement).
const TAG_GAP := 4.0
## Further than this from the node's rim, a tape leader joins tag and node (OfficeMapFocusTag).
const LEADER_REACH := 16.0
## A focus tag with no clear side beside its node tries every side again TAG_STEP further out,
## up to TAG_MAX_OUT (128 px, 8 steps; a hard cap), then settles for the least overlap, which
## the overlap check then reports. It is never pushed further.
const TAG_STEP := 16.0
const TAG_MAX_OUT := 128.0
const CONNECTOR_WIDTH := 4.0
const REFUSED_CONNECTOR_WIDTH := 3.0
const CONNECTOR_DASH := 10.0
const CONNECTOR_DASH_GAP := 8.0
const CONNECTOR_DOT := 2.0
const CONNECTOR_DOT_GAP := 4.0
const TWIG_WIDTH := 3.0
const CHAPTER_TAG_HEIGHT := 28.0
const LARGE_TEXT_CHAPTER_TAG_HEIGHT := 32.0
const CHAPTER_TAG_MIN_WIDTH := 64.0
const LARGE_TEXT_CHAPTER_TAG_MIN_WIDTH := 72.0
## Board decoration without design tokens (level_map.md): the trunk, boughs and bark stubs,
## the CH2 / CH4 washes (sidebar 20% and 40% toward sidebar_edge) and the ledger rules (70%).
const TRUNK_COLOR := Color("#3a2d20")
const WASH_OUTER := Color("#281f16")
const WASH_INNER := Color("#241c13")
const LEDGER_RULE := Color("#1f170f")
const CHAPTER_TAG_PADDING := 8.0
const CHAPTER_TAG_TEXT := 14
const CHAPTER_TAG_LOCK_GAP := 4.0
const PAN_SPEED := 900.0
const WHEEL_STEP := 60.0
## Where the camera centre may go, in canvas px: the canvas with its margin.
const PAN_BOUNDS := OfficeMapLayout.CANVAS

var reduce_motion := false

## The node centre_on is waiting to centre once the map has its real size.
var _pending_centre := OfficeMapLayout.NONE
var _hub: OfficeMapHub
var _floors: Dictionary[int, OfficeFloorNode] = {}
var _requests: Dictionary[Vector2i, OfficeFloorNode] = {}
var _states: Dictionary[int, OfficeFloorTile.Progress] = {}
var _focus_tag: OfficeMapFocusTag
var _camera := Vector2.ZERO
var _view_scale := 1.0
var _overview := false
var _large_text := false
var _reserved: Array[Rect2] = []
## The height along the bottom the status strip covers while a note shows.
var _bottom_reserve := 0.0
var _tween: Tween
var _hovered: Control
var _dragging := false
var _drag_moved := false
var _locked := false
## The focus tag's leader (rim point, tag point) in this control's coordinates; empty if none.
var _leader := PackedVector2Array()
## What tags, leaders and flags must not cover, built once per layout.
var _obstacles := OfficeMapObstacles.new()
## Pan bounds widened to the focused group, so a pan after focusing an edge tip doesn't snap.
var _focus_bounds := PAN_BOUNDS
## The control the map opened on; its first fit also keeps the START hub in view (Floors 1-2).
var _opening: Control


func _init() -> void:
	name = "FloorMap"
	clip_contents = true
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func _ready() -> void:
	resized.connect(_on_resized)
	_layout()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _locked or not _has_focus_inside():
		return
	var actions: Array[StringName] = [
		&"map_pan_left", &"map_pan_right", &"map_pan_up", &"map_pan_down"
	]
	for action: StringName in actions:
		if not InputMap.has_action(action):
			return
	var pan := Input.get_vector(actions[0], actions[1], actions[2], actions[3])
	if not pan.is_zero_approx():
		_pan_by(pan * PAN_SPEED * delta, true)


## START, then floors 1-30: the map's part of the Tab order.
func tab_stops() -> Array[Control]:
	var stops: Array[Control] = [_hub]
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		stops.append(_floors[floor_number])
	return stops


func floor_node(floor_number: int) -> OfficeFloorNode:
	return _floors.get(floor_number)


func request_node(floor_number: int, index: int) -> OfficeFloorNode:
	return _requests.get(Vector2i(floor_number, index))


## How many floors, requests and chapters the map built, as (floors, requests, chapters).
func layout_counts() -> Vector3i:
	var chapters: Dictionary[int, bool] = {}
	for floor_number: int in _floors:
		chapters[FloorDirectory.chapter_for(floor_number)] = true
	return Vector3i(_floors.size(), _requests.size(), chapters.size())


func control_for(target: Vector2i) -> Control:
	if target == OfficeMapLayout.START:
		return _hub
	if target.y == 0:
		return _floors.get(target.x)
	return _requests.get(target)


## The focused map target, or NONE when focus is outside the map.
func focused_target() -> Vector2i:
	var owner_control := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if owner_control == _hub:
		return OfficeMapLayout.START
	if owner_control is OfficeFloorNode:
		return (owner_control as OfficeFloorNode).target()
	return OfficeMapLayout.NONE


## Focuses target and centres the camera on it: at once on first open, or with the usual glide
## when glide is true (HOME and the START button; reduce_motion makes it instant). With focus
## false the opening view is set but nothing is focused yet (the lift intro focuses later).
func centre_on(target: Vector2i, glide: bool = false, focus: bool = true) -> void:
	var control := control_for(target)
	if glide and is_inside_tree() and size.x > 0.0:
		if not _overview:
			_glide_to(_clamp_camera(_camera_for_target(target)), _view_scale)
		if control != null and not control.has_focus():
			control.set_meta(&"no_follow", true)
			control.grab_focus()
		_update_focus_tag()
		return
	_pending_centre = target
	if size.x > 0.0 and size.y > 0.0:
		_pending_centre = OfficeMapLayout.NONE
	if not _overview:
		_set_view(_clamp_camera(_camera_for_target(target)), _view_scale)
	if control == null:
		return
	_opening = control
	if focus:
		control.set_meta(&"no_follow", true)
		focus_target(target, false)
	# Sizes settle after the first layout pass; fit the fan and tag then, without a glide.
	_follow.call_deferred(control, false)


func focus_target(target: Vector2i, glide: bool = true) -> void:
	var control := control_for(target)
	if control == null or not control.visible:
		return
	if control.has_focus():
		_follow(control, glide)
		return
	control.set_meta(&"glide", glide)
	control.grab_focus()


func set_states(states: Dictionary[int, OfficeFloorTile.Progress], approved: int) -> void:
	_states = states.duplicate()
	for floor_number: int in _floors:
		var state: OfficeFloorTile.Progress = _states.get(
			floor_number, OfficeFloorTile.Progress.LOCKED
		)
		_floors[floor_number].set_state(state)
		for index: int in range(1, OfficeMapLayout.REQUEST_COUNT + 1):
			_requests[Vector2i(floor_number, index)].set_state(state)
	_hub.accessibility_name = OfficeMapHub.accessible_name_for(approved)
	_obstacles.clear()
	queue_redraw()


## Sets the accessible description of a floor (n, 0) or a request (n, 1-4).
func set_description(target: Vector2i, description: String) -> void:
	var control := control_for(target)
	if control != null:
		control.accessibility_description = description


## The part of the map the toolbar and KEY card cover, in this control's coordinates, and the
## height along the bottom the status strip covers while a note shows (0 when none does). A
## change in that height refits the focused node at once.
func set_reserved_rects(rects: Array[Rect2], bottom: float = 0.0) -> void:
	_reserved = rects
	if is_equal_approx(bottom, _bottom_reserve):
		return
	_bottom_reserve = bottom
	var focused := control_for(focused_target())
	if focused != null and is_inside_tree():
		_follow(focused, false)


## The rectangle the camera keeps the focused group in: the map minus SAFE_MARGIN and, while a
## note shows, minus the status strip along the bottom.
func safe_rect() -> Rect2:
	return Rect2(Vector2.ZERO, size - Vector2(0.0, _bottom_reserve)).grow(-SAFE_MARGIN)


func is_overview() -> bool:
	return _overview


## While locked (the lift ride plays), the map ignores arrows, pan and clicks.
func set_input_locked(locked: bool) -> void:
	_locked = locked


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	_hub.set_large_text(enabled)
	for node: OfficeFloorNode in _floors.values():
		node.set_large_text(enabled)
	for node: OfficeFloorNode in _requests.values():
		node.set_large_text(enabled)
	_focus_tag.set_large_text(enabled)
	_obstacles.clear()
	if _overview:
		_set_view(_overview_camera(_camera.y), _overview_scale())
	else:
		_layout()


func set_overview(on: bool) -> void:
	if on == _overview:
		return
	var focused := focused_target()
	_overview = on
	_obstacles.clear()
	_focus_bounds = PAN_BOUNDS
	for node: OfficeFloorNode in _floors.values():
		node.set_overview(on)
	_hub.set_overview(on)
	for node: OfficeFloorNode in _requests.values():
		node.visible = not on
		node.focus_mode = Control.FOCUS_NONE if on else Control.FOCUS_ALL
	if on and focused.y > 0:
		_floors[focused.x].grab_focus()
		focused = Vector2i(focused.x, 0)
	var to_camera := _clamp_to_canvas(_camera_for_target(focused), 1.0)
	if on:
		to_camera = _overview_camera(_camera_for_target(focused).y)
	_glide_to(to_camera, _overview_scale() if on else 1.0)
	_update_focus_tag()
	overview_toggled.emit(on)


## Where the camera centre sits in canvas px, and the current zoom.
func camera() -> Vector2:
	return _camera


func view_scale() -> float:
	return _view_scale


## Canvas px to this control's px at the current camera.
func to_screen(canvas_point: Vector2) -> Vector2:
	return size * 0.5 + (canvas_point - _camera) * _view_scale


## The screen shift that brings rect inside safe and out of reserved (the toolbar and KEY
## card corner), the smaller way round. A rect too big for safe is centred on it.
static func fit_shift(rect: Rect2, safe: Rect2, reserved_rects: Array[Rect2]) -> Vector2:
	var shift := Vector2(
		_axis_shift(rect.position.x, rect.end.x, safe.position.x, safe.end.x),
		_axis_shift(rect.position.y, rect.end.y, safe.position.y, safe.end.y)
	)
	for reserved: Rect2 in reserved_rects:
		shift += _reserved_shift(Rect2(rect.position + shift, rect.size), safe, reserved)
	return shift


## The extra move that takes moved off reserved: left or down, whichever is shorter and fits.
static func _reserved_shift(moved: Rect2, safe: Rect2, reserved: Rect2) -> Vector2:
	var shift := Vector2.ZERO
	if reserved.has_area() and moved.intersects(reserved):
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


func _build() -> void:
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		for index: int in range(1, OfficeMapLayout.REQUEST_COUNT + 1):
			var request := OfficeFloorNode.create_request(floor_number, index)
			var floor_centre := OfficeMapLayout.floor_position(floor_number)
			request.ray_direction = (
				(OfficeMapLayout.request_position(floor_number, index, false) - floor_centre)
				. normalized()
			)
			_requests[request.target()] = request
			_connect_node(request)
			add_child(request)
	_hub = OfficeMapHub.new()
	_connect_node(_hub)
	add_child(_hub)
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		var node := OfficeFloorNode.create_floor(floor_number)
		node.flag_direction = OfficeMapLayout.other_side_direction(floor_number)
		_floors[floor_number] = node
		_connect_node(node)
		add_child(node)
	_focus_tag = OfficeMapFocusTag.new()
	add_child(_focus_tag)


func _connect_node(control: Control) -> void:
	control.focus_entered.connect(_on_node_focused.bind(control))
	control.gui_input.connect(_on_node_gui_input.bind(control))
	control.mouse_entered.connect(_on_node_hovered.bind(control, true))
	control.mouse_exited.connect(_on_node_hovered.bind(control, false))


func _layout() -> void:
	_hub.position = (
		(to_screen(Vector2.ZERO) - Vector2(_hub.size.x * 0.5, _hub.disc_centre().y)).round()
	)
	for floor_number: int in _floors:
		_place(_floors[floor_number], OfficeMapLayout.floor_position(floor_number))
	if not _overview:
		for target: Vector2i in _requests:
			_place(
				_requests[target], OfficeMapLayout.request_position(target.x, target.y, _large_text)
			)
	_update_focus_tag()
	queue_redraw()


func _place(node: Control, canvas_point: Vector2) -> void:
	node.position = (to_screen(canvas_point) - node.size * 0.5).round()


func _draw() -> void:
	var width_scale := maxf(_view_scale, 0.5)
	OfficeMapBark.draw_background(self, _overview)
	OfficeMapBark.draw_tree(self, width_scale, _overview)
	for link: Vector3i in OfficeMapLayout.connectors():
		_draw_connector(link.x, link.y, link.z == 1, width_scale)
	if _overview:
		return
	for target: Vector2i in _requests:
		var from := to_screen(OfficeMapLayout.floor_position(target.x))
		var to := to_screen(OfficeMapLayout.request_position(target.x, target.y, _large_text))
		var along := from.direction_to(to)
		draw_line(
			from + along * _floors[target.x].diameter() * 0.5,
			to - along * _requests[target].diameter() * 0.5,
			OfficeUiStyle.PAPER_EDGE,
			TWIG_WIDTH,
			true
		)
	for chapter: int in range(1, FloorDirectory.chapter_count() + 1):
		_draw_chapter_tag(chapter)


## The link from from_floor (0 for START) up or out to target_floor, trimmed at both discs'
## rims. Its style follows the state of the floor it leads to.
func _draw_connector(from_floor: int, target_floor: int, curved: bool, width_scale: float) -> void:
	var from := OfficeMapLayout.target_position(Vector2i(from_floor, 0), _large_text)
	var to := OfficeMapLayout.floor_position(target_floor)
	var start_radius := (
		_hub.diameter() * 0.5 if from_floor == 0 else _floors[from_floor].diameter() * 0.5
	)
	var end_radius := _floors[target_floor].diameter() * 0.5
	var points := PackedVector2Array()
	var start := to_screen(from)
	var end := to_screen(to)
	for point: Vector2 in OfficeMapLayout.link_points(
		Vector3i(from_floor, target_floor, 1 if curved else 0)
	):
		var on_screen := to_screen(point)
		if (
			on_screen.distance_to(start) >= start_radius
			and on_screen.distance_to(end) >= end_radius
		):
			points.append(on_screen)
	if points.size() < 2:
		return
	var state: OfficeFloorTile.Progress = _states.get(target_floor, OfficeFloorTile.Progress.LOCKED)
	match state:
		OfficeFloorTile.Progress.LOCKED:
			OfficeFloorNode.paint_dashed_polyline(
				self,
				points,
				OfficeUiStyle.PAPER_EDGE,
				REFUSED_CONNECTOR_WIDTH * width_scale,
				CONNECTOR_DASH * width_scale,
				CONNECTOR_DASH_GAP * width_scale
			)
		OfficeFloorTile.Progress.NOT_READY:
			OfficeFloorNode.paint_dashed_polyline(
				self,
				points,
				OfficeUiStyle.PAPER_EDGE,
				REFUSED_CONNECTOR_WIDTH * width_scale,
				CONNECTOR_DOT,
				CONNECTOR_DOT_GAP
			)
		_:
			draw_polyline(points, OfficeUiStyle.PAPER_EDGE, CONNECTOR_WIDTH * width_scale, true)


## "CH 2" in tape on a sidebar pill on the spoke, with a lock when the chapter's first floor
## is still locked.
func _draw_chapter_tag(chapter: int) -> void:
	var text := "CH %d" % chapter
	var text_size := OfficeUiStyle.text_size(CHAPTER_TAG_TEXT, _large_text)
	var font := OfficeUiStyle.bold(OfficeUiStyle.DISPLAY_FONT, text_size, true)
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size).x
	var locked := _chapter_locked(chapter)
	var lock_room := (text_size + CHAPTER_TAG_LOCK_GAP) if locked else 0.0
	var content := text_width + lock_room
	var rect := _chapter_tag_rect(chapter)
	var height := rect.size.y
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.SIDEBAR
	style.border_color = OfficeUiStyle.PAPER_EDGE
	style.set_border_width_all(1)
	style.set_corner_radius_all(int(height * 0.5))
	draw_style_box(style, rect)
	var baseline := (
		rect.get_center().y - font.get_height(text_size) * 0.5 + font.get_ascent(text_size)
	)
	var left := rect.get_center().x - content * 0.5
	draw_string(
		font,
		Vector2(left, baseline),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		text_size,
		OfficeUiStyle.TAPE
	)
	if locked:
		var glyph := float(text_size)
		var glyph_left := left + text_width + CHAPTER_TAG_LOCK_GAP
		OfficeIcons.draw(
			self,
			OfficeIcons.LOCK,
			Rect2(Vector2(glyph_left, rect.get_center().y - glyph * 0.5), Vector2(glyph, glyph)),
			OfficeUiStyle.TAPE,
			1.75
		)


func _chapter_locked(chapter: int) -> bool:
	return (
		_states.get(FloorDirectory.chapter_first_floor(chapter), OfficeFloorTile.Progress.LOCKED)
		== OfficeFloorTile.Progress.LOCKED
	)


## A chapter tag pill's rectangle in this control's coordinates for the current camera.
func _chapter_tag_rect(chapter: int) -> Rect2:
	var text_size := OfficeUiStyle.text_size(CHAPTER_TAG_TEXT, _large_text)
	var font := OfficeUiStyle.bold(OfficeUiStyle.DISPLAY_FONT, text_size, true)
	var text := "CH %d" % chapter
	var content := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size).x
	if _chapter_locked(chapter):
		content += text_size + CHAPTER_TAG_LOCK_GAP
	var height := LARGE_TEXT_CHAPTER_TAG_HEIGHT if _large_text else CHAPTER_TAG_HEIGHT
	var min_width := LARGE_TEXT_CHAPTER_TAG_MIN_WIDTH if _large_text else CHAPTER_TAG_MIN_WIDTH
	var pill_size := Vector2(maxf(content + CHAPTER_TAG_PADDING * 2.0, min_width), height)
	var centre := to_screen(OfficeMapLayout.chapter_tag_position(chapter))
	return Rect2((centre - pill_size * 0.5).round(), pill_size)


func _has_focus_inside() -> bool:
	return focused_target() != OfficeMapLayout.NONE


func _on_node_focused(control: Control) -> void:
	_opening = control if control == _opening else null
	var glide: bool = control.get_meta(&"glide", true)
	control.remove_meta(&"glide")
	if control.has_meta(&"no_follow"):
		control.remove_meta(&"no_follow")
		_update_focus_tag()
	else:
		_follow(control, glide)
	if control == _hub:
		floor_selected.emit(0)
	elif control is OfficeFloorNode:
		var node := control as OfficeFloorNode
		if node.kind == OfficeFloorNode.Kind.FLOOR:
			floor_selected.emit(node.floor_number)
		else:
			challenge_selected.emit(node.floor_number, node.request_index)


func _follow(control: Control, glide: bool) -> void:
	_update_focus_tag()
	if _overview:
		return
	var target := _camera_for_control(control)
	if target.is_equal_approx(_camera):
		return
	if glide:
		_glide_to(target, _view_scale)
	else:
		_set_view(target, _view_scale)


## The camera centre that keeps control, its fan and its focus tag in the safe area.
func _camera_for_control(control: Control) -> Vector2:
	var group := _group_rect(control)
	if control == _opening:
		group = OfficeMapLayout.opening_group(group, _hub.get_rect(), safe_rect())
	var grown: Array[Rect2] = []
	for rect: Rect2 in _reserved:
		grown.append(rect.grow(SAFE_MARGIN))
	var shift := fit_shift(group, safe_rect(), grown)
	var wanted := _camera - shift / _view_scale
	if _overview:
		return _clamp_camera(wanted)
	# Near the canvas edge the group (or its clearance from the toolbar and KEY) may need the
	# view past the canvas: the bounds grow to that view, which pans then keep (_pan_by).
	var half := size * 0.5 / _view_scale
	_focus_bounds = PAN_BOUNDS.merge(Rect2(wanted - half, half * 2.0))
	return _clamp_to_canvas(wanted, _view_scale, _focus_bounds)


func _camera_for_target(target: Vector2i) -> Vector2:
	if target == OfficeMapLayout.NONE:
		return Vector2.ZERO
	return OfficeMapLayout.target_position(Vector2i(target.x, 0), _large_text)


## control's rect plus its fan (for a floor or request) and its focus tag, at 100% zoom, in
## this control's coordinates for the current camera.
func _group_rect(control: Control) -> Rect2:
	var rect := control.get_rect()
	if control is OfficeFloorNode:
		var node := control as OfficeFloorNode
		var floor_control: OfficeFloorNode = _floors[node.floor_number]
		rect = rect.merge(floor_control.get_rect())
		for index: int in range(1, OfficeMapLayout.REQUEST_COUNT + 1):
			rect = rect.merge(_requests[Vector2i(node.floor_number, index)].get_rect())
		rect = rect.merge(_tag_rect_for(node, _tag_size_for(node), false))
	return rect


## Keeps the view inside the canvas at the current zoom; the overview pans vertically only.
func _clamp_camera(point: Vector2) -> Vector2:
	if _overview:
		return _overview_camera(point.y)
	return _clamp_to_canvas(point, _view_scale)


func _clamp_to_canvas(point: Vector2, view_scale: float, bounds: Rect2 = PAN_BOUNDS) -> Vector2:
	var half := size * 0.5 / view_scale
	return Vector2(
		OfficeMapLayout.clamp_axis(point.x, bounds.position.x + half.x, bounds.end.x - half.x),
		OfficeMapLayout.clamp_axis(point.y, bounds.position.y + half.y, bounds.end.y - half.y)
	)


## The overview camera: x fixed on the tree, y kept inside the canvas.
func _overview_camera(y: float) -> Vector2:
	var point := _clamp_to_canvas(Vector2(OfficeMapLayout.OVERVIEW_CENTRE_X, y), _overview_scale())
	return Vector2(OfficeMapLayout.OVERVIEW_CENTRE_X, point.y)


## The overview zoom: 0.35, or 0.38 with large text.
func _overview_scale() -> float:
	return (
		OfficeMapLayout.LARGE_TEXT_OVERVIEW_SCALE if _large_text else OfficeMapLayout.OVERVIEW_SCALE
	)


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


func _set_view(to_camera: Vector2, to_scale: float) -> void:
	_camera = to_camera
	_view_scale = to_scale
	_layout()


## keep_focus (the right stick): pan within the bounds focus widened; pointer drag and wheel
## stay inside the canvas.
func _pan_by(screen_delta: Vector2, keep_focus := false) -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	var delta := screen_delta / _view_scale
	if _overview:
		delta.x = 0.0
		_set_view(_clamp_camera(_camera + delta), _view_scale)
		return
	# The bounds the last focus widened to, so the first pan after it doesn't snap back.
	var bounds := _focus_bounds if keep_focus and _has_focus_inside() else PAN_BOUNDS
	_set_view(_clamp_to_canvas(_camera + delta, _view_scale, bounds), _view_scale)


func _on_node_gui_input(event: InputEvent, control: Control) -> void:
	if _locked:
		control.accept_event()
		return
	var alpha := _arrow_of(event)
	if alpha != 999:
		control.accept_event()
		var from := focused_target()
		if from == OfficeMapLayout.NONE:
			return
		var to := OfficeMapLayout.neighbour(from, alpha, _overview)
		if to != OfficeMapLayout.NONE:
			focus_target(to)
		return
	var is_floor: bool = control is OfficeFloorNode and control.kind == OfficeFloorNode.Kind.FLOOR
	if is_floor and (OfficeUiStyle.is_left_press(event) or event.is_action_pressed(&"ui_accept")):
		floor_pressed.emit()
	if event.is_action_pressed(&"ui_accept") and not event.is_echo():
		control.accept_event()
		_request_enter(control)
		return
	if OfficeUiStyle.is_left_press(event):
		control.accept_event()
		if control is OfficeFloorNode:
			(control as OfficeFloorNode).set_pressed_look(true)
		if control.has_focus() and is_floor:
			_request_enter(control)
			return
		control.grab_focus()
		return
	var button := event as InputEventMouseButton
	if button != null and not button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		if control is OfficeFloorNode:
			(control as OfficeFloorNode).set_pressed_look(false)


func _request_enter(control: Control) -> void:
	if control is OfficeFloorNode:
		enter_requested.emit((control as OfficeFloorNode).floor_number)


## The screen angle of an arrow action, or 999 for anything else.
static func _arrow_of(event: InputEvent) -> int:
	if event.is_action_pressed(&"ui_right", true):
		return OfficeMapLayout.ARROW_RIGHT
	if event.is_action_pressed(&"ui_down", true):
		return OfficeMapLayout.ARROW_DOWN
	if event.is_action_pressed(&"ui_left", true):
		return OfficeMapLayout.ARROW_LEFT
	if event.is_action_pressed(&"ui_up", true):
		return OfficeMapLayout.ARROW_UP
	return 999


func _gui_input(event: InputEvent) -> void:
	if _locked:
		return
	var button := event as InputEventMouseButton
	if button != null:
		_on_mouse_button(button)
		return
	var motion := event as InputEventMouseMotion
	if motion != null and _dragging:
		if motion.relative.length() > 0.0:
			_drag_moved = true
		_pan_by(-motion.relative)
		accept_event()


func _on_mouse_button(button: InputEventMouseButton) -> void:
	if button.button_index == MOUSE_BUTTON_LEFT:
		_dragging = button.pressed
		if button.pressed:
			_drag_moved = false
		accept_event()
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
	accept_event()
	if button.ctrl_pressed:
		set_overview(step < 0.0)
	elif button.shift_pressed:
		_pan_by(Vector2(-step, 0.0))
	else:
		_pan_by(Vector2(0.0, -step))


func _on_node_hovered(control: Control, hovered: bool) -> void:
	if hovered:
		_hovered = control
	elif _hovered == control:
		_hovered = null
	_update_focus_tag()


func _tag_owner() -> OfficeFloorNode:
	if _overview:
		return null
	if OfficeUiStyle.pointer_mode() and _hovered is OfficeFloorNode:
		return _hovered as OfficeFloorNode
	var owner_control := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	return owner_control as OfficeFloorNode


func _update_focus_tag() -> void:
	if _focus_tag == null:
		return
	for node: OfficeFloorNode in _floors.values():
		if not node.show_flag:
			node.show_flag = true
			node.queue_redraw()
		if node.state == OfficeFloorTile.Progress.NEXT_UP and not _overview:
			_place_flag(node)
	var tag_owner := _tag_owner()
	if tag_owner == null:
		_focus_tag.visible = false
		_leader = PackedVector2Array()
		_focus_tag.set_leader(_leader)
		return
	var extra := ""
	if tag_owner.kind == OfficeFloorNode.Kind.FLOOR and tag_owner.chapter_end:
		extra = OfficeMapLayout.chapter_end_line(tag_owner.floor_number)
	_focus_tag.show_text(_tag_title(tag_owner), OfficeFloorTile.tag_word(tag_owner.state), extra)
	_focus_tag.position = _tag_rect_for(tag_owner, _focus_tag.size).position.round()
	# Measured from the rim (with a chapter end's second ring); starts outside the focus ring.
	var tag_rect := Rect2(_focus_tag.position, _focus_tag.size)
	_leader = OfficeMapPlacement.leader(
		tag_owner.get_rect().get_center(),
		tag_owner.disc_reach(),
		tag_owner.focus_reach(),
		tag_rect,
		LEADER_REACH
	)
	_focus_tag.set_leader(_leader)
	var floor_control: OfficeFloorNode = _floors[tag_owner.floor_number]
	if tag_owner == floor_control:
		floor_control.show_flag = false
		floor_control.queue_redraw()


func _tag_title(node: OfficeFloorNode) -> String:
	if node.kind == OfficeFloorNode.Kind.REQUEST:
		var kinds := FloorDirectory.challenge_kinds_for(node.floor_number)
		var kind := kinds[node.request_index - 1] if node.request_index - 1 < kinds.size() else ""
		return "C%d %s" % [node.request_index, OfficeMapLayout.request_label(kind)]
	return "%02d %s" % [node.floor_number, FloorDirectory.title_for(node.floor_number)]


func _tag_size_for(node: OfficeFloorNode) -> Vector2:
	if _focus_tag.visible and _tag_owner() == node:
		return _focus_tag.size
	return Vector2(OfficeMapFocusTag.MAX_WIDTH, 30.0)


## The focus tag's rectangle beside node (level_map.md, "Focus tag placement"): the first side
## in side_order whose tag is inside the safe area and overlaps no disc, leaf, chapter tag or
## the START plate, else the side with the least overlap. With check_safe false (fitting the
## camera, which then brings the tag into the safe area) only the overlap counts.
func _tag_rect_for(node: OfficeFloorNode, tag_size: Vector2, check_safe: bool = true) -> Rect2:
	var order := _side_order(node)
	var candidates: Array[Rect2] = []
	for step: int in int(TAG_MAX_OUT / TAG_STEP) + 1:
		for direction: Vector2 in order:
			# Further out (on any side) only when no side is clear nearer in.
			var rect := _tag_rect_towards(node, direction, tag_size)
			rect.position += direction * TAG_STEP * step
			for slid: Rect2 in OfficeMapPlacement.slides(rect, direction, order[0]):
				# Each candidate is clamped into the safe area before it is tested.
				candidates.append(
					OfficeMapPlacement.pushed_inside(slid, safe_rect()) if check_safe else slid
				)
	return candidates[_pick_side(node, candidates, check_safe, true)]


## Opposite the leaves, up, down, toward the leaves. A request's "away" is along its ray.
func _side_order(node: OfficeFloorNode) -> Array[Vector2]:
	var away := node.ray_direction
	if node.kind == OfficeFloorNode.Kind.FLOOR:
		away = OfficeMapLayout.other_side_direction(node.floor_number)
	var order: Array[Vector2] = [away, Vector2.UP, Vector2.DOWN, -away]
	if absf(away.x) > 0.35 and absf(away.y) > 0.35:
		# A diagonal side can't slide; its level sides come last, as a fallback.
		var level := Vector2(signf(away.x), 0.0)
		order.append_array([level, -level])
	return order


## The NEXT UP flag uses the same side order and overlap rule as the focus tag. It is drawn
## wherever its node is on screen, so it is placed by overlap only (it never jumps on a pan).
func _place_flag(node: OfficeFloorNode) -> void:
	var order := _side_order(node)
	var candidates: Array[Rect2] = []
	var directions: Array[Vector2] = []
	var shifts: Array[Vector2] = []
	for direction: Vector2 in order:
		var local := node.flag_rect(direction)
		var base := Rect2(node.position + local.position, local.size)
		for slid: Rect2 in OfficeMapPlacement.slides(base, direction, order[0]):
			candidates.append(slid)
			directions.append(direction)
			shifts.append(slid.position - base.position)
	var pick := _pick_side(node, candidates, false)
	if directions[pick] != node.flag_direction or shifts[pick] != node.flag_shift:
		node.flag_direction = directions[pick]
		node.flag_shift = shifts[pick]
		node.queue_redraw()


## with_leader (the focus tag): a candidate whose leader would cross a disc, leaf, twig or
## connector counts as overlapping, as the leader is part of the tag.
func _pick_side(
	node: OfficeFloorNode, candidates: Array[Rect2], check_safe: bool, with_leader := false
) -> int:
	var obstacles := _ready_obstacles()
	# Pushed into the safe area, a label must not land on its own node either.
	var own := _to_canvas_point(node.get_rect().get_center())
	var own_disc: Array = [Vector3(own.x, own.y, node.focus_reach() / _view_scale)]
	var safe := safe_rect()
	var best := 0
	var best_score := INF
	for index: int in candidates.size():
		var rect := candidates[index]
		var canvas := _to_canvas_rect(rect)
		var score := obstacles.area(canvas, node)
		score += OfficeMapPlacement.overlap_area(canvas, own_disc)
		if with_leader and _leader_blocked(node, canvas):
			score += canvas.get_area()
		if check_safe:
			score += OfficeMapPlacement.unsafe_area(rect, safe, _reserved)
		if score <= 0.0:
			return index
		if score < best_score:
			best_score = score
			best = index
	return best


## The obstacle cache, built on first use after a layout change.
func _ready_obstacles() -> OfficeMapObstacles:
	if _obstacles.is_empty():
		var chapter_sizes: Dictionary[int, Vector2] = {}
		for chapter: int in range(1, FloorDirectory.chapter_count() + 1):
			chapter_sizes[chapter] = _chapter_tag_rect(chapter).size
		var zoom := _overview_scale() if _overview else 1.0
		_obstacles.build(_floors, _requests, _hub, chapter_sizes, _overview, _large_text, zoom)
	return _obstacles


## The leader node's tag would need at canvas_rect (canvas px), or empty.
func _leader_in_canvas(node: OfficeFloorNode, canvas_rect: Rect2) -> PackedVector2Array:
	var centre := _to_canvas_point(node.get_rect().get_center())
	var scale := _view_scale
	return OfficeMapPlacement.leader(
		centre,
		node.disc_reach() / scale,
		node.focus_reach() / scale,
		canvas_rect,
		LEADER_REACH / scale
	)


func _leader_blocked(node: OfficeFloorNode, canvas_rect: Rect2) -> bool:
	return _ready_obstacles().blocks(_leader_in_canvas(node, canvas_rect), node)


func _to_canvas_point(point: Vector2) -> Vector2:
	return _camera + (point - size * 0.5) / _view_scale


func _to_canvas_rect(rect: Rect2) -> Rect2:
	return Rect2(_to_canvas_point(rect.position), rect.size / _view_scale)


## For check 3c: how many obstacles the shown focus tag and the NEXT UP flags cover, and whether
## the tag leaves the safe area, plus its leader ([rim point, tag point] or empty) and whether
## it shows. {"tag": int, "flag": int, "tag_outside_safe": bool, "tag_visible": bool,
## "leader": PackedVector2Array, "tag_rect": Rect2}
func label_overlaps() -> Dictionary:
	var result := {
		"tag": 0,
		"flag": 0,
		"tag_outside_safe": false,
		"tag_visible": _focus_tag.visible,
		"leader": _leader if _focus_tag.visible else PackedVector2Array(),
		"tag_rect": Rect2(_focus_tag.position, _focus_tag.size),
	}
	var tag_owner := _tag_owner()
	if _focus_tag.visible and tag_owner != null:
		var rect := Rect2(_focus_tag.position, _focus_tag.size)
		var canvas := _to_canvas_rect(rect)
		result["tag"] = _ready_obstacles().count(canvas, tag_owner)
		if _leader_blocked(tag_owner, canvas):
			result["tag"] += 1
		result["tag_outside_safe"] = (
			OfficeMapPlacement.unsafe_area(rect, safe_rect(), _reserved) > 0.0
		)
	for node: OfficeFloorNode in _floors.values():
		if node.state == OfficeFloorTile.Progress.NEXT_UP and node.show_flag and not _overview:
			var local := node.flag_rect(node.flag_direction)
			var flag := Rect2(node.position + local.position + node.flag_shift, local.size)
			result["flag"] += _ready_obstacles().count(_to_canvas_rect(flag), node)
	return result


## TAG_GAP outside the node's focus ring, towards direction.
func _tag_rect_towards(node: OfficeFloorNode, direction: Vector2, tag_size: Vector2) -> Rect2:
	var centre := node.get_rect().get_center()
	var anchor := centre + direction * (node.focus_reach() + TAG_GAP)
	var top_left := anchor - tag_size * 0.5
	if direction.x > 0.35:
		top_left.x = anchor.x
	elif direction.x < -0.35:
		top_left.x = anchor.x - tag_size.x
	if direction.y > 0.35:
		top_left.y = anchor.y
	elif direction.y < -0.35:
		top_left.y = anchor.y - tag_size.y
	return Rect2(top_left, tag_size)


func _on_resized() -> void:
	if _pending_centre != OfficeMapLayout.NONE and size.x > 0.0 and size.y > 0.0:
		var target := _pending_centre
		_pending_centre = OfficeMapLayout.NONE
		if not _overview:
			_set_view(_clamp_camera(_camera_for_target(target)), _view_scale)
			var control := control_for(target)
			if control != null:
				_follow(control, false)
			return
	_layout()
