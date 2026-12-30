class_name LiftRideHost
extends Control

## Plays the lift ride over the map while the floor's scene loads in the background. Enter or a
## click skips the ride, and Esc goes back to the map. It never enters a floor itself: the map
## does that when finished arrives.

signal finished(floor_number: int, floor_scene: PackedScene)
signal cancelled

const RIDE_SCENE := "res://features/world/scenes/office/lift_ride.tscn"
const FADE_TIME := 0.2

var _floor_number := 0
var _reduce_motion := false
var _ride: LiftRide
## True once the ride is over and the screen is fading out.
var _ending := false

@onready var _viewport: SubViewport = %RideViewport
@onready var _fade: ColorRect = %Fade
@onready var _floor: Label = %Floor
@onready var _title: Label = %Title
@onready var _status: Label = %Status
@onready var _keyboard_hints: Control = %KeyboardHints
@onready var _joypad_hints: Control = %JoypadHints


func start(floor_number: int, reduce_motion: bool, joypad: bool) -> void:
	_floor_number = floor_number
	_reduce_motion = reduce_motion
	_ending = false
	_floor.text = "Floor %02d" % floor_number
	_title.text = FloorDirectory.title_for(floor_number)
	_status.text = "Going up"
	_status.accessibility_name = "Taking the lift to Floor %d" % floor_number
	_keyboard_hints.visible = not joypad
	_joypad_hints.visible = joypad
	visible = true
	ResourceLoader.load_threaded_request(FloorDirectory.scene_for(floor_number))
	_ride = (load(RIDE_SCENE) as PackedScene).instantiate()
	_viewport.add_child(_ride)
	_ride.ride_finished.connect(_finish)
	_ride.play(floor_number, reduce_motion)
	_fade_to(0.0)


func is_active() -> bool:
	return visible


## Removes the ride and shows the map again.
func close() -> void:
	visible = false
	_fade.modulate.a = 1.0
	if _ride != null:
		_ride.queue_free()
		_ride = null


# The map is locked during the ride, so every key and click stops here.
func _input(event: InputEvent) -> void:
	if not visible or event is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()
	if _ending or event.is_echo():
		return
	if event.is_action_pressed(&"ui_cancel"):
		close()
		cancelled.emit()
	elif event.is_action_pressed(&"ui_accept") or OfficeUiStyle.is_left_press(event):
		_ride.stop()
		_finish()


func _finish() -> void:
	_ending = true
	_status.text = "Loading"
	_status.accessibility_name = "Loading"
	await _fade_to(1.0)
	# Waits here, under the dark screen, if the floor is still loading.
	var path := FloorDirectory.scene_for(_floor_number)
	finished.emit(_floor_number, ResourceLoader.load_threaded_get(path) as PackedScene)


func _fade_to(alpha: float) -> void:
	var seconds := 0.0 if _reduce_motion else FADE_TIME
	var tween := create_tween()
	tween.tween_property(_fade, ^"modulate:a", alpha, seconds)
	await tween.finished
