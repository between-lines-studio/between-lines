class_name OfficeLiftBackdrop
extends SubViewportContainer

## The lift behind the floor directory (level_map.md, "Lift backdrop and arrival intro"): a
## full-rect SubViewportContainer with its own 3D world holding one LiftRide, the ink dim over
## it, the ink cover for the intro's first 0.2 s, and the intro's skip plate. It owns the
## viewport's render mode (Rendering cost) and pauses the car while the window is out of focus.
## It never decides when the intro plays or touches the board; the map does that.

## Emitted on window focus out (true) and in (false), so the map can pause its own UI tween.
signal paused_changed(paused: bool)

const RIDE_SCENE := "res://features/world/scenes/office/lift_ride.tscn"
## The ink dim over the parked car while picking (0 during the intro and the hand-off).
const DIM_ALPHA := 0.55
const SKIP_PLATE_BOTTOM := OfficeLiftRideHost.PLATE_BOTTOM
## Stick travel under this doesn't skip the intro.
const SKIP_AXIS_DEADZONE := 0.5

var dim: ColorRect
var ink: ColorRect
var skip_plate: PanelContainer

var _viewport: SubViewport
var _ride: LiftRide
var _skip_label: Label
var _reduce_motion := false
var _focus_out := false
var _ink_tween: Tween
## The press that skipped the intro: its release is swallowed too (a click acts on release).
var _skip_release: InputEvent


## A backdrop with lift_ride.tscn in it, or null if the scene is missing or isn't a LiftRide
## (the map then keeps OfficeDressing, with no intro and no error).
static func create() -> OfficeLiftBackdrop:
	if not ResourceLoader.exists(RIDE_SCENE):
		return null
	var scene := load(RIDE_SCENE) as PackedScene
	if scene == null:
		return null
	var node := scene.instantiate()
	if not node is LiftRide:
		if node != null:
			node.free()
		return null
	var backdrop := OfficeLiftBackdrop.new()
	backdrop._ride = node as LiftRide
	backdrop._viewport.add_child(backdrop._ride)
	return backdrop


## Puts the lift behind map (level_map.md, Backdrop node): LiftBackdrop and LiftDim under
## everything, the intro ink and skip plate over everything, and hands the car to host. Returns
## null when the ride fails, leaving OfficeDressing visible (no intro, no error).
static func attach(map: Control, host: OfficeLiftRideHost) -> OfficeLiftBackdrop:
	var dressing := map.get_node_or_null(^"OfficeDressing") as CanvasItem
	var backdrop := create()
	if dressing != null:
		dressing.visible = backdrop == null
	if backdrop == null:
		return null
	map.add_child(backdrop)
	map.move_child(backdrop, 0)
	map.add_child(backdrop.dim)
	map.move_child(backdrop.dim, 1)
	map.add_child(backdrop.ink)
	map.add_child(backdrop.skip_plate)
	host.use_backdrop(backdrop, backdrop.ride())
	return backdrop


## A 1 px paper_edge keyline just outside panel (level_map.md, Q18): it lifts the board and rail
## edges off the lift behind them. right_only draws it on the rail's right edge alone.
static func add_keyline(panel: Control, radius: int, right_only: bool) -> void:
	var line := Panel.new()
	line.name = "EdgeKeyline"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxFlat.new()
	style.draw_center = false
	style.border_color = OfficeUiStyle.PAPER_EDGE
	style.anti_aliasing = true
	if right_only:
		style.border_width_right = 1
		style.expand_margin_right = 1.0
	else:
		style.set_border_width_all(1)
		style.set_expand_margin_all(1.0)
		style.set_corner_radius_all(radius + 1)
	line.add_theme_stylebox_override(&"panel", style)
	panel.add_child(line)


## The render mode the viewport should be in: live unless reduce_motion (one frame per
## change), and off while the window is out of focus.
static func update_mode_for(reduce_motion: bool, focus_out: bool) -> SubViewport.UpdateMode:
	if focus_out:
		return SubViewport.UPDATE_DISABLED
	return SubViewport.UPDATE_ONCE if reduce_motion else SubViewport.UPDATE_ALWAYS


func _init() -> void:
	name = "LiftBackdrop"
	stretch = true
	stretch_shrink = 1
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_viewport = SubViewport.new()
	_viewport.name = "LiftViewport"
	_viewport.own_world_3d = true
	_viewport.handle_input_locally = false
	_viewport.gui_disable_input = true
	add_child(_viewport)
	dim = _full_rect("LiftDim", Color(OfficeUiStyle.INK, DIM_ALPHA))
	ink = _full_rect("LiftInk", OfficeUiStyle.INK)
	ink.visible = false
	_build_skip_plate()
	resized.connect(redraw)


func _ready() -> void:
	# A map opened while the window is already out of focus gets no focus-out notification.
	_set_focus_out(not LiftCameraShake.window_has_focus(self))


func ride() -> LiftRide:
	return _ride


func viewport() -> SubViewport:
	return _viewport


func set_reduce_motion(enabled: bool) -> void:
	_reduce_motion = enabled
	if _ride != null:
		_ride.reduce_motion = enabled
	_apply_update_mode()


## Parks the car at floor_number in the backdrop framing, with the idle shake (unless
## reduce_motion). eased_seconds > 0 eases the framing back (after a cancelled ride).
func park(floor_number: int, eased_seconds: float = 0.0) -> void:
	_ride.set_idle(floor_number)
	_ride.set_backdrop_framing(true, eased_seconds)
	redraw()


## With reduce_motion the viewport draws one frame per change: call after anything visible moves.
func redraw() -> void:
	_apply_update_mode()


## The intro's 3D side: ink 1 -> 0 over the host's FADE_TIME, the skip plate from CUT_IN_TIME,
## and the car's ride from G to park_floor.
func begin_intro(park_floor: int, joypad: bool) -> void:
	_skip_label.text = OfficeLiftRideHost.skip_line(joypad)
	skip_plate.visible = false
	ink.visible = true
	ink.modulate.a = 1.0
	_kill_ink()
	_ink_tween = create_tween()
	_ink_tween.tween_property(ink, ^"modulate:a", 0.0, OfficeLiftRideHost.FADE_TIME)
	_ink_tween.tween_callback(_show_skip_plate)
	if _focus_out:
		_ink_tween.pause()
	_ride.play_intro(park_floor, _reduce_motion)
	redraw()


## The UI starts to arrive (INTRO_UI_START): the skip plate goes so it never covers the board.
func hide_skip_plate() -> void:
	skip_plate.visible = false


## The intro is over (arrived or skipped): no ink, no skip plate.
func end_intro() -> void:
	_kill_ink()
	ink.visible = false
	ink.modulate.a = 0.0
	skip_plate.visible = false


func set_skip_joypad(joypad: bool) -> void:
	_skip_label.text = OfficeLiftRideHost.skip_line(joypad)


func set_large_text(enabled: bool) -> void:
	OfficeUiStyle.apply_large_text(skip_plate, enabled)


## During the intro the first press only skips: returns true for it and marks it handled. The
## rest of that press (echoes, its release, the stick held over) is swallowed too, so it never
## moves focus or enters a floor.
func consume_skip(event: InputEvent, intro_running: bool) -> bool:
	if _skip_release != null and same_input(event, _skip_release):
		get_viewport().set_input_as_handled()
		if is_let_go(event):
			_skip_release = null
		return false
	if not intro_running or not skips_intro(event):
		return false
	get_viewport().set_input_as_handled()
	_skip_release = event
	return true


func is_paused() -> bool:
	return _focus_out


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			_set_focus_out(true)
		NOTIFICATION_APPLICATION_FOCUS_IN:
			_set_focus_out(false)


## Window focus out / in (also the test hook): the car's tweens and shake hold where they are
## and the viewport stops drawing; both resume on focus in.
func _set_focus_out(out: bool) -> void:
	if out == _focus_out:
		return
	_focus_out = out
	if _ride != null:
		_ride.set_paused(out)
	if _ink_tween != null and _ink_tween.is_valid():
		if out:
			_ink_tween.pause()
		else:
			_ink_tween.play()
	_apply_update_mode()
	paused_changed.emit(out)


func _apply_update_mode() -> void:
	_viewport.render_target_update_mode = update_mode_for(_reduce_motion, _focus_out)


func _show_skip_plate() -> void:
	if ink.visible and _ride != null and _ride.intro_playing:
		skip_plate.visible = true


func _kill_ink() -> void:
	if _ink_tween != null:
		_ink_tween.kill()
		_ink_tween = null


func _full_rect(node_name: String, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.name = node_name
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	return rect


func _build_skip_plate() -> void:
	skip_plate = PanelContainer.new()
	skip_plate.name = "IntroSkipPlate"
	skip_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	skip_plate.anchor_left = 0.5
	skip_plate.anchor_right = 0.5
	skip_plate.anchor_top = 1.0
	skip_plate.anchor_bottom = 1.0
	skip_plate.grow_horizontal = Control.GROW_DIRECTION_BOTH
	skip_plate.grow_vertical = Control.GROW_DIRECTION_BEGIN
	skip_plate.offset_bottom = -SKIP_PLATE_BOTTOM
	skip_plate.visible = false
	skip_plate.add_theme_stylebox_override(&"panel", OfficeLiftRideHost.plate_style())
	_skip_label = OfficeUiStyle.make_label(
		"", OfficeUiStyle.QUIET_TEXT, OfficeUiStyle.BODY_FONT, OfficeLiftRideHost.BODY_SIZE, false
	)
	_skip_label.name = "Skip"
	_skip_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skip_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	skip_plate.add_child(_skip_label)


## Whether event skips the intro: a key, mouse button, controller button or touch press, or a
## stick pushed past SKIP_AXIS_DEADZONE. Mouse motion, the wheel and key echoes never do.
static func skips_intro(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.is_pressed() and not event.is_echo()
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		return (
			button.pressed
			and button.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]
		)
	if event is InputEventJoypadButton or event is InputEventScreenTouch:
		return event.is_pressed()
	if event is InputEventJoypadMotion:
		return absf((event as InputEventJoypadMotion).axis_value) >= SKIP_AXIS_DEADZONE
	return false


## Whether event comes from the same key, button, touch or stick axis as press.
static func same_input(event: InputEvent, press: InputEvent) -> bool:
	if event is InputEventKey and press is InputEventKey:
		var key := event as InputEventKey
		var pressed_key := press as InputEventKey
		return (
			key.keycode == pressed_key.keycode
			and key.physical_keycode == pressed_key.physical_keycode
		)
	if event is InputEventMouseButton and press is InputEventMouseButton:
		return (
			(event as InputEventMouseButton).button_index
			== (press as InputEventMouseButton).button_index
		)
	if event is InputEventJoypadButton and press is InputEventJoypadButton:
		return (
			(event as InputEventJoypadButton).button_index
			== (press as InputEventJoypadButton).button_index
		)
	if event is InputEventScreenTouch and press is InputEventScreenTouch:
		return (event as InputEventScreenTouch).index == (press as InputEventScreenTouch).index
	if event is InputEventJoypadMotion and press is InputEventJoypadMotion:
		return (event as InputEventJoypadMotion).axis == (press as InputEventJoypadMotion).axis
	return false


## Whether event lets go: a release, or a stick back under SKIP_AXIS_DEADZONE.
static func is_let_go(event: InputEvent) -> bool:
	if event is InputEventJoypadMotion:
		return absf((event as InputEventJoypadMotion).axis_value) < SKIP_AXIS_DEADZONE
	return not event.is_pressed()
