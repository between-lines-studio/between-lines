class_name OfficeLiftRideHost
extends Control

## Runs the lift ride over the floor directory (level_map.md, "Lift ride"): it instances the
## world's lift_ride.tscn, shows the ride plate at the bottom centre, preloads the floor's scene
## on a thread, and owns the ride's input and its ink fades. ui_accept or a click skips to the
## hand-off; ui_cancel cancels back to the map. It never enters a floor itself: it emits
## handed_off with the preloaded scene, and the map calls FloorEntry.enter.
## With use_backdrop() it drives the map's own backdrop car instead (level_map.md, Hand-off into
## the floor ride): no ink fade-in, the ride continues from the parked floor, and a cancel parks
## the car again rather than freeing it.

signal handed_off(floor_number: int, preloaded: PackedScene)
signal cancelled(floor_number: int)

const RIDE_SCENE := "res://features/world/scenes/office/lift_ride.tscn"
const FADE_TIME := 0.2
const PLATE_PADDING := 16.0
const PLATE_BOTTOM := 24.0
const TITLE_SIZE := 14
const BODY_SIZE := 14
const SKIP_KEYBOARD := "Press Enter or click to skip."
const SKIP_JOYPAD := "Press (A) to skip."
const BACK_KEYBOARD := "Esc goes back to the map."
const BACK_JOYPAD := "(B) goes back to the map."
const LOADING_TEXT := "Loading…"

## Threaded requests a cancel dropped and nobody has collected yet. Static, so a collection
## outlives the host (leaving the map mid-load) and a later ride to the same floor reuses the
## request in flight instead of making a second one that would get only one collection.
static var _dropped: Dictionary[String, bool] = {}

## Off in tests, so no floor scene loads.
var preload_enabled := true

var _ride: LiftRide
var _floor := 0
var _reduce_motion := false
var _large_text := false
var _joypad := false
var _active := false
var _ending := false
var _fade: ColorRect
var _stage: SubViewportContainer
var _stage_viewport: SubViewport
var _fade_tween: Tween
var _plate: PanelContainer
var _title_label: Label
var _live_label: Label
var _skip_label: Label
var _back_label: Label
var _loading_label: Label
var _preload_path := ""
## The map's LiftBackdrop car, or null when the host makes its own.
var _backdrop_ride: LiftRide
var _park := 0


func _init() -> void:
	name = "LiftRideHost"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# The 3D car renders in its own world into a texture, so it draws above the 2D map.
	_stage = SubViewportContainer.new()
	_stage.name = "Stage"
	_stage.stretch = true
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)
	_stage_viewport = SubViewport.new()
	_stage_viewport.name = "StageViewport"
	_stage_viewport.own_world_3d = true
	_stage_viewport.handle_input_locally = false
	_stage.add_child(_stage_viewport)
	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.color = OfficeUiStyle.INK
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_plate()
	add_child(_fade)


## The ride plate's top line, "FLOOR 12 · RECORDS UPDATE" (the label is uppercase).
static func title_line(floor_number: int) -> String:
	return "Floor %02d · %s" % [floor_number, FloorDirectory.title_for(floor_number)]


static func live_line(floor_number: int) -> String:
	return "Taking the lift to Floor %d." % floor_number


static func skip_line(joypad: bool) -> String:
	return SKIP_JOYPAD if joypad else SKIP_KEYBOARD


static func back_line(joypad: bool) -> String:
	return BACK_JOYPAD if joypad else BACK_KEYBOARD


## Starts the ride to floor_number; the caller has already had OK from check_entry.
func start(floor_number: int, reduce_motion: bool, large_text: bool, joypad: bool) -> void:
	_floor = floor_number
	_reduce_motion = reduce_motion
	_joypad = joypad
	_active = true
	_ending = false
	set_large_text(large_text)
	_title_label.text = title_line(floor_number)
	# Live before the text, so the first line is announced.
	_live_label.accessibility_live = AccessibilityServer.LIVE_POLITE
	_live_label.text = live_line(floor_number)
	_skip_label.text = skip_line(joypad)
	_back_label.text = back_line(joypad)
	accessibility_name = LiftFloors.accessible_name_for(floor_number)
	visible = true
	_start_preload()
	if _backdrop_ride != null:
		_ride = _backdrop_ride
		_park = maxi(_ride.parked_floor, 0)
		_ride.play(floor_number, reduce_motion, _park)
		_fade.modulate.a = 0.0
		return
	var scene: PackedScene = null
	if ResourceLoader.exists(RIDE_SCENE):
		scene = load(RIDE_SCENE) as PackedScene
	_ride = scene.instantiate() as LiftRide if scene != null else null
	if _ride == null:
		# No lift to show: straight to the hand-off under ink, as a skip would.
		_fade.modulate.a = 1.0
		_hand_off.call_deferred()
		return
	_stage_viewport.add_child(_ride)
	_ride.ride_finished.connect(_on_ride_finished)
	_ride.play(floor_number, reduce_motion)
	if reduce_motion:
		_fade.modulate.a = 0.0
	else:
		_fade.modulate.a = 1.0
		_fade_to(0.0, Callable())


## Uses an existing stage and ride (the map's LiftBackdrop) instead of making its own; start()
## then continues from the ride's parked floor with no ink fade-in, and cancel() parks it again.
func use_backdrop(stage: SubViewportContainer, backdrop_ride: LiftRide) -> void:
	_backdrop_ride = backdrop_ride
	_stage.visible = stage == null
	if backdrop_ride != null and not backdrop_ride.ride_finished.is_connected(_on_ride_finished):
		backdrop_ride.ride_finished.connect(_on_ride_finished)


## Where a cancelled backdrop ride parks: back at park before ARRIVE, at the target from then on.
static func floor_number_after_cancel(park: int, target: int, arrived: bool) -> int:
	return target if arrived else park


func is_active() -> bool:
	return _active


func ride() -> LiftRide:
	return _ride


func plate_lines() -> PackedStringArray:
	return PackedStringArray(
		[_title_label.text, _live_label.text, _skip_label.text, _back_label.text]
	)


func plate_rect() -> Rect2:
	return _plate.get_global_rect()


## Goes to the hand-off: the ride stops and its sound with it, then a FADE_TIME fade to ink.
func skip() -> void:
	if not _active or _ending or _ride == null:
		return
	_ride.skip()
	_hand_off()


## Stops the ride before the hand-off and returns to the map; any preloaded scene is dropped.
func cancel() -> void:
	if not _active or _ending or _ride == null:
		return
	_ending = true
	var arrived := (
		_ride.beat() in [LiftRide.Beat.ARRIVE, LiftRide.Beat.DOORS_OPEN, LiftRide.Beat.DONE]
	)
	_ride.cancel()
	_drop_preload()
	if _backdrop_ride != null:
		# The car stays on screen: it parks where it is, with no ink flash.
		_ride.set_idle(floor_number_after_cancel(_park, _floor, arrived))
		_finish_cancel()
		return
	var done := func() -> void: _finish_cancel()
	if _reduce_motion:
		done.call()
	else:
		_fade_to(1.0, done)


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	OfficeUiStyle.apply_large_text(_plate, enabled)


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event.is_action_pressed(&"ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		cancel()
	elif (
		(event.is_action_pressed(&"ui_accept") and not event.is_echo())
		or OfficeUiStyle.is_left_press(event)
	):
		get_viewport().set_input_as_handled()
		skip()
	elif (
		event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton
	):
		# Everything else is swallowed: the map is locked while the ride plays.
		get_viewport().set_input_as_handled()


func _on_ride_finished() -> void:
	if not _ending:
		_hand_off()


func _hand_off() -> void:
	_ending = true
	var done := func() -> void: _finish_hand_off()
	if _reduce_motion:
		done.call()
	else:
		_fade_to(1.0, done)


func _finish_hand_off() -> void:
	if _preload_in_progress():
		# The floor is still loading: say so on the plate and let it draw before the wait.
		_loading_label.visible = true
		_loading_label.text = LOADING_TEXT
		await get_tree().process_frame
		await get_tree().process_frame
	var scene := _take_preload()
	_loading_label.visible = false
	_loading_label.text = ""
	_active = false
	handed_off.emit(_floor, scene)


func _finish_cancel() -> void:
	_active = false
	_ending = false
	visible = false
	_fade.modulate.a = 0.0
	if _ride != null and _ride != _backdrop_ride:
		_ride.queue_free()
		_ride = null
	cancelled.emit(_floor)


## Called by the map when the hand-off failed: the ride goes and the map comes back. A backdrop
## ride stays; the map parks it.
func close() -> void:
	_active = false
	_ending = false
	visible = false
	_fade.modulate.a = 0.0
	if _ride != null and _ride != _backdrop_ride:
		_ride.queue_free()
		_ride = null


func _fade_to(alpha: float, then: Callable) -> void:
	if _fade_tween != null:
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade, ^"modulate:a", alpha, FADE_TIME)
	if then.is_valid():
		_fade_tween.tween_callback(then)


func _start_preload() -> void:
	_preload_path = ""
	if not preload_enabled:
		return
	var path := FloorDirectory.scene_for(_floor)
	if path.is_empty() or not ResourceLoader.exists(path):
		return
	if _dropped.has(path):
		# A cancelled ride's request for this floor: take it over rather than request again.
		_dropped.erase(path)
		_preload_path = path
		return
	if ResourceLoader.load_threaded_request(path, "PackedScene") == OK:
		_preload_path = path


func _preload_in_progress() -> bool:
	return (
		not _preload_path.is_empty()
		and (
			ResourceLoader.load_threaded_get_status(_preload_path)
			== ResourceLoader.THREAD_LOAD_IN_PROGRESS
		)
	)


## Takes the preloaded scene at the hand-off. If the thread hasn't finished, load_threaded_get
## blocks until it has. That wait is deliberate: the screen is already faded to ink with
## "Loading…" on the plate, the scene change needs the scene anyway, and FloorEntry.enter would
## otherwise load the same file synchronously from scratch.
func _take_preload() -> PackedScene:
	if _preload_path.is_empty():
		return null
	var path := _preload_path
	_preload_path = ""
	var status := ResourceLoader.load_threaded_get_status(path)
	if (
		status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
		or status == ResourceLoader.THREAD_LOAD_FAILED
	):
		return null
	return ResourceLoader.load_threaded_get(path) as PackedScene


## Cancel: the threaded request is still collected so the loader frees it, once it finishes
## if it is in progress, otherwise now; the scene is discarded.
func _drop_preload() -> void:
	var path := _preload_path
	_preload_path = ""
	if not path.is_empty():
		_dropped[path] = true
		_collect_dropped(path)


## Waits on the SceneTree, not on this node, so it finishes even if the host is freed first.
## Stops without collecting when a new ride took the request over (it collects it then).
static func _collect_dropped(path: String) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	while (
		_dropped.has(path)
		and (
			ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS
		)
	):
		await tree.process_frame
	if not _dropped.has(path):
		return
	_dropped.erase(path)
	if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
		ResourceLoader.load_threaded_get(path)


## For tests: requests dropped and not yet collected.
static func pending_drops() -> int:
	return _dropped.size()


## The ride plate's panel: sidebar paper with a paper-edge rule (also the intro's skip plate).
static func plate_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.SIDEBAR
	style.border_color = OfficeUiStyle.PAPER_EDGE
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(PLATE_PADDING)
	return style


func _build_plate() -> void:
	_plate = PanelContainer.new()
	_plate.name = "RidePlate"
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate.anchor_left = 0.5
	_plate.anchor_right = 0.5
	_plate.anchor_top = 1.0
	_plate.anchor_bottom = 1.0
	_plate.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_plate.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_plate.offset_bottom = -PLATE_BOTTOM
	_plate.add_theme_stylebox_override(&"panel", plate_style())
	add_child(_plate)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", 4)
	_plate.add_child(column)
	_title_label = _plate_label(
		column, OfficeUiStyle.CREAM, OfficeUiStyle.DISPLAY_FONT, TITLE_SIZE, true
	)
	_title_label.name = "Title"
	_title_label.uppercase = true
	_live_label = _plate_label(column, OfficeUiStyle.CREAM, OfficeUiStyle.BODY_FONT, BODY_SIZE)
	_live_label.name = "Live"
	_skip_label = _plate_label(column, OfficeUiStyle.QUIET_TEXT, OfficeUiStyle.BODY_FONT, BODY_SIZE)
	_skip_label.name = "Skip"
	_back_label = _plate_label(column, OfficeUiStyle.QUIET_TEXT, OfficeUiStyle.BODY_FONT, BODY_SIZE)
	_back_label.name = "Back"
	_loading_label = _plate_label(column, OfficeUiStyle.CREAM, OfficeUiStyle.BODY_FONT, BODY_SIZE)
	_loading_label.name = "Loading"
	_loading_label.accessibility_live = AccessibilityServer.LIVE_POLITE
	_loading_label.visible = false


func _plate_label(
	parent: Control, color: Color, base: Font, base_size: int, caps: bool = false
) -> Label:
	var label := OfficeUiStyle.make_label("", color, base, base_size, caps)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	parent.add_child(label)
	return label
