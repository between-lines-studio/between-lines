class_name OfficeLiftBackdrop
extends SubViewportContainer

## The lift behind the floor directory (level_map.md, "Lift backdrop and arrival intro"): a
## full-rect SubViewportContainer with its own 3D world holding one LiftRide, the ink dim over
## it, the ink cover for the intro's first 0.2 s, and the intro's skip plate. All of them are
## nodes in level_map.tscn, so the editor shows the lift behind the board. It owns the
## viewport's render mode (Rendering cost) and pauses the car while the window is out of focus.
## It never decides when the intro plays or touches the board; the map does that.

## Emitted on window focus out (true) and in (false), so the map can pause its own UI tween.
signal paused_changed(paused: bool)

## Stick travel under this doesn't skip the intro.
const SKIP_AXIS_DEADZONE := 0.5

## The ink dim over the parked car while picking (0 during the intro and the hand-off).
@export var dim: ColorRect
@export var ink: ColorRect
@export var skip_plate: PanelContainer

var _reduce_motion := false
var _focus_out := false
var _ink_tween: Tween
## The press that skipped the intro: its release is swallowed too (a click acts on release).
var _skip_release: InputEvent

@onready var _viewport: SubViewport = $LiftViewport
@onready var _ride: LiftRide = $LiftViewport/LiftRide as LiftRide
@onready var _skip_label: Label = skip_plate.get_node(^"Skip")


## The map's LiftBackdrop node, handed to host, or null when the scene has none or its LiftRide
## is gone: the map then shows OfficeDressing, with no intro and no error. lift_ride.tscn is a
## dependency of level_map.tscn, so a missing file stops the map loading at all.
static func attach(map: Control, host: OfficeLiftRideHost) -> OfficeLiftBackdrop:
	var backdrop := map.get_node_or_null(^"LiftBackdrop") as OfficeLiftBackdrop
	if backdrop != null and backdrop.ride() == null:
		backdrop.visible = false
		backdrop = null
	var dressing := map.get_node_or_null(^"OfficeDressing") as CanvasItem
	if dressing != null:
		dressing.visible = backdrop == null
	if backdrop == null:
		return null
	host.use_backdrop(backdrop, backdrop.ride())
	return backdrop


## The render mode the viewport should be in: live unless reduce_motion (one frame per
## change), and off while the window is out of focus.
static func update_mode_for(reduce_motion: bool, focus_out: bool) -> SubViewport.UpdateMode:
	if focus_out:
		return SubViewport.UPDATE_DISABLED
	return SubViewport.UPDATE_ONCE if reduce_motion else SubViewport.UPDATE_ALWAYS


func _ready() -> void:
	resized.connect(redraw)
	skip_plate.add_theme_stylebox_override(&"panel", OfficeLiftRideHost.plate_style())
	OfficeUiStyle.style_text(_skip_label, OfficeUiStyle.BODY_FONT, OfficeLiftRideHost.BODY_SIZE)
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
