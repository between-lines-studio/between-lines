class_name LiftRide
extends Node3D
## The short lift ride between the floor directory and a floor (docs/ux/level_map.md, "Lift
## ride"): the inside of the lift car from elevator.glb, lift_car_interior.glb and
## lift_shaft_landing.glb, all placed with no offset, seen from the car's own camera.
##
## play() runs the beats: the doors close, the header indicator steps from G to the target with
## its arrow lit, the arrow switches off on arrival, and the car and landing doors open. It then
## emits ride_finished; the caller fades to ink and enters the floor (beat 5). skip() and
## cancel() stop it at any beat. The ride never reads or changes progress.
##
## Sound: each cue plays only if its file exists, on the SFX bus.
##
## The floor directory also keeps one ride as its backdrop ("Lift backdrop and arrival intro"):
## play_intro() rides up from G to the park floor, set_idle() parks the car behind the board,
## and play(..., from_floor) continues from the park floor into a floor. The camera shake
## (LiftCameraShake) is written to ShakePivot only, never to RideCamera, so it composes with the
## beat-4 tilt; it is off with reduce_motion.

signal beat_started(beat: Beat)
signal ride_finished
signal ride_skipped
signal ride_cancelled
signal intro_finished

## DEPART is the 0.25 s lead of a ride that starts from the parked car (play with from_floor),
## while the UI leaves; that ride has no CUT_IN or DOORS_CLOSE.
enum Beat { IDLE, CUT_IN, DOORS_CLOSE, TRAVEL, ARRIVE, DOORS_OPEN, DONE, DEPART }

const CUT_IN_TIME := 0.2
const DOORS_CLOSE_TIME := 0.5
const TRAVEL_TIME := 1.2
## The intro's travel from G to the park floor, and its still hold after the stop.
const INTRO_TRAVEL_TIME := 1.0
const INTRO_HOLD_TIME := 0.3
## The camera's turn into and out of the backdrop framing (level_map.md, Backdrop camera framing).
const FRAMING_IN_TIME := 0.4
## A ride from the parked car starts after the UI's 0.25 s exit; the framing eases back in it.
const DEPART_TIME := 0.25
const BACKDROP_PITCH_DEGREES := 3.5
const BACKDROP_YAW_DEGREES := 10.0
const ARRIVE_TIME := 0.3
const DOORS_OPEN_TIME := 0.4
## With reduce_motion: doors shut, indicator on the target, ding, hold, done.
const REDUCED_HOLD_TIME := 0.6
const MOTOR_FADE_IN := 0.15
const MOTOR_FADE_OUT := 0.2
const SILENT_DB := -40.0
## How far each door leaf slides open along the doorway, in metres (a leaf is 0.79 wide).
const DOOR_TRAVEL := 0.76
## The camera's pitch (level_map.md, Camera): up 7° for beats 0-3, so the whole button panel and
## the header show, tilting down to -12° while the doors open so the arrival frame shows the
## corridor floor. It never travels or shakes; with reduce_motion it never tilts.
const REST_PITCH_DEGREES := 7.0
const ARRIVAL_PITCH_DEGREES := -12.0
## The doorway's centre line, between the two leaves.
const DOORWAY_Z := 0.9
## The window in the car's left wall (lift_car_interior.glb's Window_* pieces) replaces this
## elevator.glb wall, which is hidden in the ride so elevator.glb itself stays unchanged.
const WALLS_REPLACED_BY_WINDOW: Array[StringName] = [&"Elevator_CarSide01"]
## The floor arithmetic lives in LiftFloors; these stay here for existing callers.
const MAX_INDICATOR_VALUES := LiftFloors.MAX_INDICATOR_VALUES
const FLOOR_HEIGHT := LiftFloors.FLOOR_HEIGHT
const OUTSIDE_HEIGHT_PARAM := &"height"
const GROUND_TEXT := LiftFloors.GROUND_TEXT
const BASEMENT_TEXT := LiftFloors.BASEMENT_TEXT
const BASEMENT_FLOOR := LiftFloors.BASEMENT_FLOOR
const SFX_BUS := &"SFX"
const DOOR_CLOSE_SOUND := "res://shared/assets/audio/sfx/lift_door_close.wav"
const MOTOR_SOUND := "res://shared/assets/audio/sfx/lift_motor_loop.wav"
const DING_SOUND := "res://shared/assets/audio/sfx/lift_ding.wav"
const DOOR_OPEN_SOUND := "res://shared/assets/audio/sfx/lift_door_open.wav"
const CAR_DOOR_PREFIX := "Elevator_ElevatorDoor"
const LANDING_DOORS: Array[StringName] = [&"Landing_DoorBackLeft", &"Landing_DoorBackRight"]
const ARROW_OFF := Color("#3a2a1a")
## A lit arrow glows the amber of the indicator digits, so it stands apart from the brass plate.
const ARROW_LIT := Color(1.0, 0.706, 0.227)
const ARROW_LIT_ENERGY := 1.4
## Floor buttons in lift_car_interior.glb are named by what they say: ButtonPanel_Button01-30
## (no 25, which is B1), ButtonPanel_ButtonG and ButtonPanel_ButtonB1. Each gets its number as a
## Label3D; the target floor's button lights like the arrows from the cut-in until arrival.
const BUTTON_PREFIX := "ButtonPanel_Button"
const BUTTON_FONT := preload("res://features/ui/assets/fonts/fredoka.ttf")
const BUTTON_TEXT := Color("#f5e9cc")
const BUTTON_TEXT_DARK := Color("#2a1c0e")
## From a button's centre to just in front of its face, towards the car.
const BUTTON_LABEL_OFFSET := Vector3(0.0, 0.0, -0.0075)

var target_floor := 0
## Changing it while the car is on screen zeroes the shake on the next frame (or idles again).
var reduce_motion := false:
	set = _set_reduce_motion
## Read-only outside this class: an intro is running.
var intro_playing := false
## Read-only outside this class: the floor the car is parked at (set_idle, play_intro), or -1.
var parked_floor := -1
## Read-only outside this class: 0 the ride framing, 1 the backdrop framing, or between.
var framing := 0.0
## The shake state; LiftRide writes its offset to ShakePivot. Read-only outside this class.
var shake := LiftCameraShake.new()

var _beat := Beat.IDLE
var _tween: Tween
var _tilt_tween: Tween
var _view_tween: Tween
var _motor_tween: Tween
## Each door piece and its closed position.
var _doors: Dictionary[Node3D, Vector3] = {}
var _arrow_off_material: StandardMaterial3D
var _arrow_lit_material: StandardMaterial3D
var _players: Dictionary[String, AudioStreamPlayer] = {}
## Each floor button and its number label, keyed by the text on it ("1", "G", "B1").
var _buttons: Dictionary[String, MeshInstance3D] = {}
var _button_labels: Dictionary[String, Label3D] = {}
var _lit_button := ""
var _intro_tween: Tween
var _framing_tween: Tween
## The floor a ride or the intro travels from (0 for G).
var _travel_from := 0
var _base_pitch := REST_PITCH_DEGREES
var _shake_enabled := true
var _paused := false
var _pivot_rest := Transform3D.IDENTITY

@onready var _indicator: Label3D = %IndicatorNumber
@onready var _landing_number: Label3D = %LandingNumber
@onready var _camera: Camera3D = %RideCamera
@onready var _pivot: Node3D = %ShakePivot
@onready var _outside_view: MeshInstance3D = %OutsideView
@onready var _arrow_up: MeshInstance3D = _find_mesh(&"Header_ArrowUp")
@onready var _arrow_down: MeshInstance3D = _find_mesh(&"Header_ArrowDown")


func _ready() -> void:
	_arrow_off_material = StandardMaterial3D.new()
	_arrow_off_material.albedo_color = ARROW_OFF
	_arrow_off_material.roughness = 0.9
	_arrow_lit_material = StandardMaterial3D.new()
	_arrow_lit_material.albedo_color = ARROW_LIT
	_arrow_lit_material.emission_enabled = true
	_arrow_lit_material.emission = ARROW_LIT
	_arrow_lit_material.emission_energy_multiplier = ARROW_LIT_ENERGY
	_collect_doors()
	_collect_buttons()
	for path: String in [DOOR_CLOSE_SOUND, MOTOR_SOUND, DING_SOUND, DOOR_OPEN_SOUND]:
		_players[path] = _make_player(path)
	_set_arrows(0)
	_set_lit_button("")
	_indicator.text = GROUND_TEXT
	_landing_number.text = GROUND_TEXT
	for wall_name: StringName in WALLS_REPLACED_BY_WINDOW:
		var wall := _find_mesh(wall_name)
		if wall != null:
			wall.visible = false
	_set_outside_height(0.0)
	set_doors_open(0.0)
	_pivot_rest = _pivot.transform
	# Every ride (the backdrop or the host's own) holds still while the window is out of focus.
	set_paused(not LiftCameraShake.window_has_focus(self))


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		set_paused(true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		set_paused(false)


func _process(delta: float) -> void:
	if _paused or not _shake_active():
		return
	if not shake.is_active():
		if _pivot.transform != _pivot_rest:
			_pivot.transform = _pivot_rest
		return
	_apply_shake(shake.advance(delta))


## Starts the ride to floor_number. With motion_reduced the doors stay shut, the indicator is
## already on the target, the ding plays at once and the ride ends after REDUCED_HOLD_TIME.
## from_floor >= 0 continues from the car parked there (the map's backdrop): the doors are
## already shut, so CUT_IN and DOORS_CLOSE are skipped; DEPART_TIME first lets the UI leave
## while the framing eases back, then TRAVEL runs from from_floor (or, on the same floor,
## straight to ARRIVE with no travel and no jolts).
func play(floor_number: int, motion_reduced: bool, from_floor: int = -1) -> void:
	target_floor = floor_number
	reduce_motion = motion_reduced
	_travel_from = maxi(from_floor, 0)
	_stop_tweens()
	_stop_intro()
	intro_playing = false
	# From the parked car the idle shake fades out during DEPART; otherwise it stops now.
	if from_floor < 0 or reduce_motion or not _shake_active():
		shake.reset()
		_reset_pivot()
	_camera.current = true
	parked_floor = -1
	_base_pitch = REST_PITCH_DEGREES
	_set_lit_button(LiftFloors.floor_text(floor_number))
	if reduce_motion:
		_set_framing(0.0)
		_enter_beat(Beat.ARRIVE)
		set_doors_open(0.0)
		_indicator.text = LiftFloors.floor_text(floor_number)
		_landing_number.text = LiftFloors.floor_text(floor_number)
		_set_outside_height(LiftFloors.outside_height_for(floor_number))
		_set_arrows(0)
		_set_lit_button("")
		_play_sound(DING_SOUND)
		_tween = _new_tween()
		_tween.tween_interval(REDUCED_HOLD_TIME)
		_tween.tween_callback(_finish)
		return
	var start_text := LiftFloors.level_text(LiftFloors.level_of(_travel_from))
	_indicator.text = start_text
	_landing_number.text = start_text
	_set_outside_height(LiftFloors.outside_height_for(_travel_from))
	_set_arrows(0)
	var values := LiftFloors.indicator_values_between(_travel_from, floor_number)
	_tween = _new_tween()
	if from_floor >= 0:
		_enter_beat(Beat.DEPART)
		set_doors_open(0.0)
		shake.stop_idle(DEPART_TIME)
		set_backdrop_framing(false, DEPART_TIME)
		_tween.tween_interval(DEPART_TIME)
	else:
		_set_framing(0.0)
		_enter_beat(Beat.CUT_IN)
		set_doors_open(1.0)
		_tween.tween_interval(CUT_IN_TIME)
		_tween.tween_callback(_on_doors_close)
		_tween.tween_method(_ease_doors.bind(true), 0.0, 1.0, DOORS_CLOSE_TIME)
	if values.size() > 1:
		var step_time := TRAVEL_TIME / float(values.size() - 1)
		_tween.tween_callback(_on_travel)
		for index: int in range(1, values.size()):
			_tween.tween_interval(step_time)
			_tween.tween_callback(_show_indicator.bind(values[index]))
	_tween.tween_callback(_on_arrive)
	_tween.tween_interval(ARRIVE_TIME)
	_tween.tween_callback(_on_doors_open)
	_tween.tween_method(_ease_doors.bind(false), 0.0, 1.0, DOORS_OPEN_TIME)
	_tween.tween_callback(_finish)


## The intro behind the floor directory (level_map.md, Intro sequence, Lift rows): doors open
## at G, they close, the car travels INTRO_TRAVEL_TIME to park_floor with the travel shake, the
## stop jolt, a still hold, then the camera turns to the backdrop framing and the car parks.
## Emits intro_finished at the end. With motion_reduced it parks at once.
func play_intro(park_floor: int, motion_reduced: bool) -> void:
	reduce_motion = motion_reduced
	target_floor = park_floor
	_travel_from = 0
	_stop_tweens()
	_stop_intro()
	shake.reset()
	_reset_pivot()
	_camera.current = true
	_beat = Beat.IDLE
	intro_playing = true
	if reduce_motion:
		finish_intro()
		return
	_set_framing(0.0)
	set_doors_open(1.0)
	_set_outside_height(0.0)
	_indicator.text = GROUND_TEXT
	_landing_number.text = GROUND_TEXT
	_set_arrows(0)
	_set_lit_button("")
	var values := LiftFloors.indicator_values_between(0, park_floor)
	_intro_tween = _new_tween()
	_intro_tween.tween_interval(CUT_IN_TIME)
	_intro_tween.tween_callback(_play_sound.bind(DOOR_CLOSE_SOUND))
	_intro_tween.tween_method(_ease_doors.bind(true), 0.0, 1.0, DOORS_CLOSE_TIME)
	if values.size() > 1:
		var step_time := INTRO_TRAVEL_TIME / float(values.size() - 1)
		_intro_tween.tween_callback(_start_travel.bind(INTRO_TRAVEL_TIME))
		for index: int in range(1, values.size()):
			_intro_tween.tween_interval(step_time)
			_intro_tween.tween_callback(_show_indicator.bind(values[index]))
		_intro_tween.tween_callback(_stop_travel)
	else:
		_intro_tween.tween_interval(INTRO_TRAVEL_TIME)
	_intro_tween.tween_interval(INTRO_HOLD_TIME)
	_intro_tween.tween_callback(set_backdrop_framing.bind(true, FRAMING_IN_TIME))
	_intro_tween.tween_interval(FRAMING_IN_TIME)
	_intro_tween.tween_callback(_end_intro)


## Jumps any intro to its parked end state; no sound, emits intro_finished.
func finish_intro() -> void:
	if not intro_playing:
		return
	_stop_intro()
	_stop_sounds()
	_end_intro.call()


## Parked state: doors shut, indicator/height at floor_number, no arrow, no lit button.
## Starts the Idle shake layers (fade in 0.5 s) unless reduce_motion or shake is disabled.
func set_idle(floor_number: int) -> void:
	_stop_tweens()
	_stop_motor_now()
	_beat = Beat.IDLE
	parked_floor = floor_number
	target_floor = floor_number
	set_doors_open(0.0)
	var text := LiftFloors.level_text(LiftFloors.level_of(floor_number))
	_indicator.text = text
	_landing_number.text = text
	_set_outside_height(LiftFloors.outside_height_for(floor_number))
	_set_arrows(0)
	_set_lit_button("")
	_base_pitch = REST_PITCH_DEGREES
	_apply_camera()
	shake.reset()
	_reset_pivot()
	if _shake_active():
		shake.start_idle()


## Backdrop framing (pitch +3.5°, yaw +10°) or the ride framing (+7°, yaw 0), eased over seconds;
## seconds 0 snaps (reduce_motion).
func set_backdrop_framing(on: bool, seconds: float) -> void:
	if _framing_tween != null:
		_framing_tween.kill()
		_framing_tween = null
	var to := 1.0 if on else 0.0
	if seconds <= 0.0 or reduce_motion:
		_set_framing(to)
		return
	_framing_tween = _new_tween().set_trans(Tween.TRANS_CUBIC)
	_framing_tween.set_ease(Tween.EASE_OUT if on else Tween.EASE_IN)
	_framing_tween.tween_method(_set_framing, framing, to, seconds)
	if _paused:
		_framing_tween.pause()


## Pauses or resumes every shake layer and intro tween in place (window focus out / in).
func set_paused(paused: bool) -> void:
	_paused = paused
	for tween: Tween in [
		_tween, _intro_tween, _framing_tween, _tilt_tween, _view_tween, _motor_tween
	]:
		if tween == null or not tween.is_valid():
			continue
		if paused:
			tween.pause()
		else:
			tween.play()
	for player: AudioStreamPlayer in _players.values():
		player.stream_paused = paused


## Turns all Shake table layers (idle and travel) on or off; always off while reduce_motion is true.
func set_shake_enabled(enabled: bool) -> void:
	_shake_enabled = enabled
	_refresh_shake()


## Whether the shake may run: enabled and not reduce_motion.
func _shake_active() -> bool:
	return _shake_enabled and not reduce_motion


## Goes straight to the hand-off: the sound stops, there is no ding.
func skip() -> void:
	if not is_playing():
		return
	_stop_tweens()
	_stop_sounds()
	shake.reset()
	_reset_pivot()
	_beat = Beat.DONE
	ride_skipped.emit()


## Stops the ride at any beat before the hand-off.
func cancel() -> void:
	if not is_playing():
		return
	_stop_tweens()
	_stop_sounds()
	shake.reset()
	_reset_pivot()
	_beat = Beat.IDLE
	ride_cancelled.emit()


func is_playing() -> bool:
	return _beat != Beat.IDLE and _beat != Beat.DONE


func beat() -> Beat:
	return _beat


func indicator_text() -> String:
	return _indicator.text


## Which header arrow is lit: 1 up, -1 down, 0 none.
func lit_arrow() -> int:
	if _arrow_up.material_override == _arrow_lit_material:
		return 1
	if _arrow_down.material_override == _arrow_lit_material:
		return -1
	return 0


## 0 closed, 1 fully open; moves the car leaves and the landing doors together.
func set_doors_open(amount: float) -> void:
	for door: Node3D in _doors:
		var rest: Vector3 = _doors[door]
		var side := -1.0 if rest.z < DOORWAY_Z else 1.0
		door.position = rest + Vector3(0.0, 0.0, side * DOOR_TRAVEL * amount)


func door_count() -> int:
	return _doors.size()


func _ease_doors(t: float, closing: bool) -> void:
	var eased := ease(t, -2.0)
	set_doors_open(1.0 - eased if closing else eased)


func _on_doors_close() -> void:
	_enter_beat(Beat.DOORS_CLOSE)
	_play_sound(DOOR_CLOSE_SOUND)


func _on_travel() -> void:
	_enter_beat(Beat.TRAVEL)
	_start_travel(TRAVEL_TIME)


func _on_arrive() -> void:
	_enter_beat(Beat.ARRIVE)
	_indicator.text = LiftFloors.floor_text(target_floor)
	_landing_number.text = LiftFloors.floor_text(target_floor)
	_set_arrows(0)
	_set_lit_button("")
	_stop_motor()
	if shake.is_travelling():
		shake.stop_travel()
	_play_sound(DING_SOUND)


func _on_doors_open() -> void:
	_enter_beat(Beat.DOORS_OPEN)
	shake.reset()
	_reset_pivot()
	_play_sound(DOOR_OPEN_SOUND)
	if reduce_motion:
		return
	_tilt_tween = _new_tween()
	_tilt_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_tilt_tween.tween_method(
		set_camera_pitch, REST_PITCH_DEGREES, ARRIVAL_PITCH_DEGREES, DOORS_OPEN_TIME
	)


## Pitch in degrees, positive up; the camera keeps facing the doors.
func set_camera_pitch(degrees: float) -> void:
	_base_pitch = degrees
	_apply_camera()


## The base pitch (the ride's +7° or the beat-4 tilt), without the backdrop framing or shake.
func camera_pitch() -> float:
	return _base_pitch


## Slides the view outside the window to the car's height above the street, in metres.
func _set_outside_height(metres: float) -> void:
	_outside_material().set_shader_parameter(OUTSIDE_HEIGHT_PARAM, metres)


func outside_height() -> float:
	return _outside_material().get_shader_parameter(OUTSIDE_HEIGHT_PARAM)


func _outside_material() -> ShaderMaterial:
	return _outside_view.mesh.surface_get_material(0) as ShaderMaterial


func _finish() -> void:
	_tween = null
	_beat = Beat.DONE
	ride_finished.emit()


func _show_indicator(text: String) -> void:
	_indicator.text = text


func _enter_beat(next: Beat) -> void:
	_beat = next
	beat_started.emit(next)


## The text on the lit floor button, or "" when none is lit.
func lit_button() -> String:
	return _lit_button


func button_count() -> int:
	return _buttons.size()


func _set_lit_button(text: String) -> void:
	_lit_button = text
	for key: String in _buttons:
		var lit := key == text
		_buttons[key].material_override = _arrow_lit_material if lit else null
		var on_amber := lit or key == GROUND_TEXT or key == BASEMENT_TEXT
		_button_labels[key].modulate = BUTTON_TEXT_DARK if on_amber else BUTTON_TEXT


func _set_arrows(direction: int) -> void:
	_arrow_up.material_override = _arrow_lit_material if direction > 0 else _arrow_off_material
	_arrow_down.material_override = (_arrow_lit_material if direction < 0 else _arrow_off_material)


func _stop_tweens() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	if _tilt_tween != null:
		_tilt_tween.kill()
		_tilt_tween = null
	if _view_tween != null:
		_view_tween.kill()
		_view_tween = null


func _collect_doors() -> void:
	_doors.clear()
	for node: Node in find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		var mesh_name := String(mesh.name)
		if mesh_name.begins_with(CAR_DOOR_PREFIX) or LANDING_DOORS.has(mesh.name):
			_doors[mesh] = mesh.position


func _collect_buttons() -> void:
	for node: Node in find_children(BUTTON_PREFIX + "*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		var suffix := String(mesh.name).trim_prefix(BUTTON_PREFIX)
		var text := str(suffix.to_int()) if suffix.is_valid_int() else suffix
		if not (suffix.is_valid_int() or text == GROUND_TEXT or text == BASEMENT_TEXT):
			continue
		var label := Label3D.new()
		label.name = "ButtonText" + text
		label.text = text
		label.font = BUTTON_FONT
		label.font_size = 40
		label.outline_size = 0
		label.pixel_size = 0.0004
		label.shaded = false
		label.double_sided = false
		add_child(label)
		# Turned to face into the car, like CapacityText on the same wall.
		label.rotation.y = PI
		label.position = to_local(mesh.global_position) + BUTTON_LABEL_OFFSET
		_buttons[text] = mesh
		_button_labels[text] = label


func _find_mesh(mesh_name: StringName) -> MeshInstance3D:
	return find_child(String(mesh_name), true, false) as MeshInstance3D


## A player for path on the SFX bus, with no stream when the file doesn't exist.
func _make_player(path: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = path.get_file().get_basename().to_pascal_case()
	player.bus = SFX_BUS
	if ResourceLoader.exists(path):
		player.stream = load(path) as AudioStream
	add_child(player)
	return player


func _play_sound(path: String) -> void:
	var player: AudioStreamPlayer = _players.get(path)
	if player != null and player.stream != null:
		player.volume_db = 0.0
		player.play()
		player.stream_paused = _paused


func _start_motor() -> void:
	var player: AudioStreamPlayer = _players.get(MOTOR_SOUND)
	if player == null or player.stream == null:
		return
	player.volume_db = SILENT_DB
	player.play()
	player.stream_paused = _paused
	_motor_tween = _new_tween()
	_motor_tween.tween_property(player, ^"volume_db", 0.0, MOTOR_FADE_IN)


func _stop_motor() -> void:
	var player: AudioStreamPlayer = _players.get(MOTOR_SOUND)
	if player == null or not player.playing:
		return
	if _motor_tween != null:
		_motor_tween.kill()
	_motor_tween = _new_tween()
	_motor_tween.tween_property(player, ^"volume_db", SILENT_DB, MOTOR_FADE_OUT)
	_motor_tween.tween_callback(player.stop)


func _stop_sounds() -> void:
	if _motor_tween != null:
		_motor_tween.kill()
		_motor_tween = null
	for player: AudioStreamPlayer in _players.values():
		player.stop()


## The car starts to move from _travel_from to target_floor over duration: the arrow for the
## direction (down to a lower level, B1 included), the target's button, the motor, the outside
## view easing between the two heights, and the travel shake with its start jolt.
func _start_travel(duration: float) -> void:
	var direction := signi(LiftFloors.level_of(target_floor) - LiftFloors.level_of(_travel_from))
	_set_arrows(direction if direction != 0 else 1)
	_set_lit_button(LiftFloors.floor_text(target_floor))
	_start_motor()
	_view_tween = _new_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_view_tween.tween_method(
		_set_outside_height,
		LiftFloors.outside_height_for(_travel_from),
		LiftFloors.outside_height_for(target_floor),
		duration
	)
	if _paused:
		_view_tween.pause()
	if _shake_active():
		shake.start_travel(duration)


## The intro's stop: arrow off, the button stays lit, motor out, the stop jolt, no ding.
func _stop_travel() -> void:
	_indicator.text = LiftFloors.level_text(LiftFloors.level_of(target_floor))
	_landing_number.text = _indicator.text
	_set_arrows(0)
	_stop_motor()
	if shake.is_travelling():
		shake.stop_travel()


func _end_intro() -> void:
	_intro_tween = null
	intro_playing = false
	if _framing_tween != null:
		_framing_tween.kill()
		_framing_tween = null
	set_idle(target_floor)
	_set_framing(1.0)
	intro_finished.emit()


func _stop_intro() -> void:
	if _intro_tween != null:
		_intro_tween.kill()
		_intro_tween = null
	if _framing_tween != null:
		_framing_tween.kill()
		_framing_tween = null


func _set_framing(amount: float) -> void:
	framing = amount
	_apply_camera()


## RideCamera's own rotation: the base pitch (the ride's +7°, or the beat-4 tilt) blended with
## the backdrop framing. The shake is never added here; it lives on ShakePivot.
func _apply_camera() -> void:
	var pitch := lerpf(_base_pitch, BACKDROP_PITCH_DEGREES, framing)
	_camera.rotation = Vector3(deg_to_rad(pitch), deg_to_rad(BACKDROP_YAW_DEGREES * framing), 0.0)


func _apply_shake(offset: LiftCameraShake.Offset) -> void:
	var turn := Basis.from_euler(
		Vector3(
			deg_to_rad(offset.rotation.x),
			deg_to_rad(offset.rotation.y),
			deg_to_rad(offset.rotation.z)
		)
	)
	_pivot.transform = _pivot_rest * Transform3D(turn, offset.position)


func _reset_pivot() -> void:
	if _pivot != null:
		_pivot.transform = _pivot_rest


## The shake turned off (setting or reduce_motion): zero now. Turned on while parked: idle again.
func _refresh_shake() -> void:
	if not _shake_active():
		shake.reset()
		_reset_pivot()
	elif parked_floor >= 0 and not intro_playing and _beat == Beat.IDLE:
		shake.start_idle()


func _stop_motor_now() -> void:
	if _motor_tween != null:
		_motor_tween.kill()
		_motor_tween = null
	var player: AudioStreamPlayer = _players.get(MOTOR_SOUND)
	if player != null:
		player.stop()


func _set_reduce_motion(enabled: bool) -> void:
	reduce_motion = enabled
	if is_node_ready():
		_refresh_shake()


## Every tween here starts paused while the window is out of focus (set_paused resumes it).
func _new_tween() -> Tween:
	var tween := create_tween()
	if _paused:
		tween.pause()
	return tween
