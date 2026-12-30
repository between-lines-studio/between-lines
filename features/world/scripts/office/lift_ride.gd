class_name LiftRide
extends Node3D
## The short lift ride between the level map and a floor (docs/ux/level_map.md, "Lift ride"):
## the inside of the lift car, seen from the car's own camera.
##
## play() closes the doors, steps the indicator from G to the target, stops, and opens the
## doors, then emits ride_finished. The ride never reads or changes progress.
##
## How it looks and sounds is all in lift_ride.tscn; this script only moves the car's parts, lights
## the target's button and arrow, and times the sounds.

signal ride_finished

const CUT_IN_TIME := 0.2
const DOORS_CLOSE_TIME := 0.5
const TRAVEL_TIME := 1.2
const ARRIVE_TIME := 0.3
const DOORS_OPEN_TIME := 0.4
## With reduce_motion: doors shut, indicator on the target, ding, hold, done.
const REDUCED_HOLD_TIME := 0.6
const MOTOR_FADE_IN := 0.15
const MOTOR_FADE_OUT := 0.2
const SILENT_DB := -40.0
## How far each door leaf slides open along the doorway, in metres (a leaf is 0.79 wide).
const DOOR_TRAVEL := 0.76
## The doorway's centre line, between the two leaves.
const DOORWAY_Z := 0.9
## The camera looks up at the button panel and the header, then tilts down while the doors open
## so the arrival frame shows the corridor floor.
const REST_PITCH_DEGREES := 7.0
const ARRIVAL_PITCH_DEGREES := -12.0
const CAR_DOOR_PREFIX := "Elevator_ElevatorDoor"
const LANDING_DOORS: Array[StringName] = [&"Landing_DoorBackLeft", &"Landing_DoorBackRight"]
## Floor buttons in lift_car_interior.glb are named by what they say: ButtonPanel_Button01-30, and
## ButtonPanel_ButtonB1 for Floor 25. Their numbers end the same way.
const BUTTON_PREFIX := "ButtonPanel_Button"
const NUMBER_PREFIX := "ButtonPanel_Number"

## Covers the target floor's button and the arrow while they are lit.
@export var lit_material: Material
## The cut-out layers outside the window, and how far each slides per metre the car climbs. Near
## layers slide more than far ones, which gives the view its depth.
@export var view_slides: Dictionary[NodePath, float] = {}

var _target_floor := 0
var _shake := LiftCameraShake.new()
var _paused := false
var _tweens: Array[Tween] = []
## Each door piece and its closed position.
var _doors: Dictionary[Node3D, Vector3] = {}
var _lit_button: MeshInstance3D
var _lit_number: MeshInstance3D

@onready var _indicator: Label3D = %IndicatorNumber
@onready var _landing_number: Label3D = %LandingNumber
@onready var _camera: Camera3D = %RideCamera
@onready var _pivot: Node3D = %ShakePivot
@onready var _pivot_rest: Transform3D = _pivot.transform
@onready var _door_close_sound: AudioStreamPlayer = %LiftDoorClose
@onready var _motor_sound: AudioStreamPlayer = %LiftMotorLoop
@onready var _ding_sound: AudioStreamPlayer = %LiftDing
@onready var _door_open_sound: AudioStreamPlayer = %LiftDoorOpen
@onready var _sounds: Array[AudioStreamPlayer] = [
	_door_close_sound, _motor_sound, _ding_sound, _door_open_sound
]
## G's number is always dark, because its button is always amber. A lit number borrows it.
@onready var _dark_number_material: Material = (
	_find_mesh(NUMBER_PREFIX + LiftFloors.GROUND_TEXT).get_active_material(0)
)
@onready var _arrow_up: MeshInstance3D = _find_mesh("Header_ArrowUp")
@onready var _arrow_down: MeshInstance3D = _find_mesh("Header_ArrowDown")


func _ready() -> void:
	_collect_doors()
	_set_outside_height(0.0)
	# A headless run has no window to focus.
	_set_paused(DisplayServer.get_name() != "headless" and not get_window().has_focus())


## The ride holds still while the window is out of focus.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_set_paused(true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_set_paused(false)


func _process(delta: float) -> void:
	if not _paused and _shake.is_active():
		_pivot.transform = _pivot_rest * _shake.advance(delta)


## Starts the ride from G to floor_number. With reduce_motion the doors stay shut, the indicator
## is already on the target, the ding plays at once and the ride ends after REDUCED_HOLD_TIME.
func play(floor_number: int, reduce_motion: bool) -> void:
	_target_floor = floor_number
	var tween := _new_tween()
	if reduce_motion:
		_show_floor(LiftFloors.floor_text(floor_number))
		_set_outside_height(LiftFloors.outside_height_for(floor_number))
		_play_sound(_ding_sound)
		tween.tween_interval(REDUCED_HOLD_TIME)
		tween.tween_callback(ride_finished.emit)
		return
	_light_button()
	_set_doors_open(1.0)
	tween.tween_interval(CUT_IN_TIME)
	tween.tween_callback(_play_sound.bind(_door_close_sound))
	tween.tween_method(_ease_doors.bind(true), 0.0, 1.0, DOORS_CLOSE_TIME)
	tween.tween_callback(_on_travel)
	var values := LiftFloors.indicator_values(floor_number)
	for index: int in range(1, values.size()):
		tween.tween_interval(TRAVEL_TIME / (values.size() - 1))
		tween.tween_callback(_indicator.set_text.bind(values[index]))
	tween.tween_callback(_on_arrive)
	tween.tween_interval(ARRIVE_TIME)
	tween.tween_callback(_on_doors_open)
	tween.tween_method(_ease_doors.bind(false), 0.0, 1.0, DOORS_OPEN_TIME)
	tween.tween_callback(ride_finished.emit)


## Stops the ride and its sounds where they are; ride_finished is not emitted.
func stop() -> void:
	for tween: Tween in _tweens:
		tween.kill()
	for player: AudioStreamPlayer in _sounds:
		player.stop()
	_stop_shake()


## The car starts to move: the arrow (down only for the basement), the motor, the view outside
## and the shake.
func _on_travel() -> void:
	var arrow := _arrow_down if _target_floor == LiftFloors.BASEMENT_FLOOR else _arrow_up
	arrow.material_override = lit_material
	_start_motor()
	var tween := _new_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var height := LiftFloors.outside_height_for(_target_floor)
	tween.tween_method(_set_outside_height, 0.0, height, TRAVEL_TIME)
	_shake.start_travel(TRAVEL_TIME)


func _on_arrive() -> void:
	_show_floor(LiftFloors.floor_text(_target_floor))
	_turn_lights_off()
	_stop_motor()
	_shake.stop_travel()
	_play_sound(_ding_sound)


func _on_doors_open() -> void:
	_stop_shake()
	_play_sound(_door_open_sound)
	var tween := _new_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_method(
		_set_camera_pitch, REST_PITCH_DEGREES, ARRIVAL_PITCH_DEGREES, DOORS_OPEN_TIME
	)


## 0 closed, 1 fully open; moves the car leaves and the landing doors together.
func _set_doors_open(amount: float) -> void:
	for door: Node3D in _doors:
		var rest: Vector3 = _doors[door]
		var side := -1.0 if rest.z < DOORWAY_Z else 1.0
		door.position = rest + Vector3(0.0, 0.0, side * DOOR_TRAVEL * amount)


func _ease_doors(t: float, closing: bool) -> void:
	var eased := ease(t, -2.0)
	_set_doors_open(1.0 - eased if closing else eased)


## Pitch in degrees, positive up; the camera keeps facing the doors.
func _set_camera_pitch(degrees: float) -> void:
	_camera.rotation = Vector3(deg_to_rad(degrees), 0.0, 0.0)


## Slides the view outside the window to the car's height above the street, in metres.
func _set_outside_height(metres: float) -> void:
	for layer: NodePath in view_slides:
		(get_node(layer) as Node3D).position.y = -metres * view_slides[layer]


func _show_floor(text: String) -> void:
	_indicator.text = text
	_landing_number.text = text


## Lights the target floor's button and darkens its number.
func _light_button() -> void:
	var basement := _target_floor == LiftFloors.BASEMENT_FLOOR
	var button_name := LiftFloors.BASEMENT_TEXT if basement else "%02d" % _target_floor
	_lit_button = _find_mesh(BUTTON_PREFIX + button_name)
	_lit_button.material_override = lit_material
	_lit_number = _find_mesh(NUMBER_PREFIX + button_name)
	_lit_number.material_override = _dark_number_material


func _turn_lights_off() -> void:
	_arrow_up.material_override = null
	_arrow_down.material_override = null
	_lit_button.material_override = null
	_lit_number.material_override = null


func _collect_doors() -> void:
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if String(mesh.name).begins_with(CAR_DOOR_PREFIX) or LANDING_DOORS.has(mesh.name):
			_doors[mesh] = mesh.position


func _find_mesh(mesh_name: String) -> MeshInstance3D:
	return find_child(mesh_name, true, false) as MeshInstance3D


func _play_sound(player: AudioStreamPlayer) -> void:
	player.play()
	player.stream_paused = _paused


func _start_motor() -> void:
	_motor_sound.volume_db = SILENT_DB
	_play_sound(_motor_sound)
	_new_tween().tween_property(_motor_sound, ^"volume_db", 0.0, MOTOR_FADE_IN)


func _stop_motor() -> void:
	var tween := _new_tween()
	tween.tween_property(_motor_sound, ^"volume_db", SILENT_DB, MOTOR_FADE_OUT)
	tween.tween_callback(_motor_sound.stop)


func _stop_shake() -> void:
	_shake.reset()
	_pivot.transform = _pivot_rest


func _set_paused(paused: bool) -> void:
	_paused = paused
	for tween: Tween in _tweens:
		if tween.is_valid():
			if paused:
				tween.pause()
			else:
				tween.play()
	for player: AudioStreamPlayer in _sounds:
		player.stream_paused = paused


## Every tween here starts paused while the window is out of focus (_set_paused resumes it).
func _new_tween() -> Tween:
	var tween := create_tween()
	if _paused:
		tween.pause()
	_tweens.append(tween)
	return tween
