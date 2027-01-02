extends CanvasLayer

## Lift doors that close over one scene and open on the next. The movement is the "close"
## animation on Animation; opening plays it backwards. Reduced motion changes scene straight away.

@onready var _animation: AnimationPlayer = $Animation


func change_scene(path: String) -> void:
	run(get_tree().change_scene_to_file.bind(path))


## Closes the doors, calls change (it changes scene and returns an Error) and opens them on
## whatever scene is current then. Returns change's result, or ERR_BUSY while doors move.
func run(change: Callable) -> Error:
	if visible:
		return ERR_BUSY
	if get_node(^"/root/UserSettings").get(&"reduce_motion"):
		return change.call()
	_animation.play(&"close")
	# Puts the doors in their open place before they are shown.
	_animation.seek(0.0, true)
	visible = true
	$CloseSound.play()
	await _animation.animation_finished
	var result: Error = change.call()
	if result == OK:
		await get_tree().scene_changed
		# The first frames after loading are long, so let them pass.
		await get_tree().process_frame
		await get_tree().process_frame
	$OpenSound.play()
	_animation.play_backwards(&"close")
	await _animation.animation_finished
	visible = false
	return result


# No keys or clicks reach the scenes while the doors are moving.
func _input(_event: InputEvent) -> void:
	if visible:
		get_viewport().set_input_as_handled()
