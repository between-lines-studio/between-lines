class_name OperationsManager
extends PaperDollWalker

## The player character. The only cutout that reads input; movement itself is shared
## with the coworkers through PaperDollWalker.

var _input_enabled := true


## While disabled, WASD does nothing and the manager stands idle where it is, for example
## while a menu memo has focus.
func set_input_enabled(enabled: bool) -> void:
	_input_enabled = enabled


func is_input_enabled() -> bool:
	return _input_enabled


func _process(delta: float) -> void:
	walk(_read_direction(), delta)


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
