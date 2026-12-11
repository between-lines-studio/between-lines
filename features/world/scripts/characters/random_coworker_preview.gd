extends Node3D

## Test scene for the mix-and-match coworkers, with the main menu stage's camera.
## R re-rolls everybody; W makes them walk away and back, or stand still again.

const FAR_Z := -2.0
const NEAR_Z := 0.6

var _coworkers: Array[RandomCoworker] = []
var _homes: Array[Vector3] = []
var _is_walking := false
var _heading := Vector2.UP


func _ready() -> void:
	get_viewport().msaa_3d = Viewport.MSAA_4X  # As on the menu stage.
	for child: Node in $Coworkers.get_children():
		var coworker := child as RandomCoworker
		_coworkers.append(coworker)
		_homes.append(coworker.position)
		coworker.set_home(coworker.position)


func _process(delta: float) -> void:
	if not _is_walking:
		return
	for coworker: RandomCoworker in _coworkers:
		coworker.walk(_heading, delta)
	if _coworkers[0].position.z <= FAR_Z:
		_heading = Vector2.DOWN
	elif _coworkers[0].position.z >= NEAR_Z:
		_heading = Vector2.UP


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_R:
			RandomCoworker.reroll_all(_coworkers)
		KEY_W:
			_set_walking(not _is_walking)


func _set_walking(is_walking: bool) -> void:
	_is_walking = is_walking
	_heading = Vector2.UP
	for i: int in _coworkers.size():
		# While this scene steers, the coworkers' own idling and strolling is off.
		_coworkers[i].set_process(not is_walking)
		_coworkers[i].set_home(_homes[i])
