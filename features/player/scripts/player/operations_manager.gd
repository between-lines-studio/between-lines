class_name OperationsManager
extends PaperDollWalker

## The player character. The only cutout that reads input; movement itself is shared
## with the coworkers through PaperDollWalker.

var _input_enabled := true
## Time since the last footfall in the walk clip, as of last frame; INF while standing.
var _walk_clip_time := INF

@onready var _footsteps: AudioStreamPlayer = $Footsteps


## While disabled, WASD does nothing and the manager stands idle where it is, for example
## while a menu memo has focus.
func set_input_enabled(enabled: bool) -> void:
	_input_enabled = enabled


func is_input_enabled() -> bool:
	return _input_enabled


func _process(delta: float) -> void:
	walk(_read_direction(), delta)
	if _stepped():
		_footsteps.play()


## True once per step: the walk clip lands a foot at its start and again halfway through.
func _stepped() -> bool:
	var clip_time := INF
	if _animation_player.current_animation == WALK_ANIMATION:
		clip_time = fmod(
			_animation_player.current_animation_position,
			_animation_player.current_animation_length / 2.0
		)
	var stepped := clip_time < _walk_clip_time
	_walk_clip_time = clip_time
	return stepped


func _read_direction() -> Vector2:
	if not _input_enabled:
		return Vector2.ZERO
	# WASD only: the arrow keys belong to menu focus navigation.
	return Vector2(
		_key_axis(KEY_A, KEY_D),
		_key_axis(KEY_W, KEY_S),
	)


func _key_axis(negative_key: Key, positive_key: Key) -> float:
	return (
		float(Input.is_physical_key_pressed(positive_key))
		- float(Input.is_physical_key_pressed(negative_key))
	)
