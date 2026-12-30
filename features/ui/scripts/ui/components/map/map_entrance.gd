class_name MapEntrance
extends Control

## Brings the map in while the LiftTransition doors open on it. The movement is the "open" animation
## on Animation. Any key or click skips it, and that press does nothing else.

@onready var _animation: AnimationPlayer = $Animation


func play() -> void:
	visible = true
	_animation.play(&"open")
	_animation.advance(0.0)
	_animation.pause()
	# Loading the map makes the first frames long, so the animation waits for them to pass.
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
