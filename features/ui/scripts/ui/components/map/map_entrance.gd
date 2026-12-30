class_name MapEntrance
extends Control

## The way in from the main menu: lift doors slide open onto the map. The movement is the "open"
## animation on Animation. Any key or click skips it, so nothing behind the doors gets pressed.

@onready var _animation: AnimationPlayer = $Animation


func play() -> void:
	visible = true
	_animation.play(&"open")
	_animation.advance(0.0)
	_animation.pause()
	# Loading the map makes the first frames long, so the doors wait for them to pass.
	await get_tree().process_frame
	await get_tree().process_frame
	_animation.play(&"open")


func _input(event: InputEvent) -> void:
	if not visible or event is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()
	if event.is_pressed() and not event.is_echo():
		_animation.play(&"open")
		_animation.advance(_animation.current_animation_length)
