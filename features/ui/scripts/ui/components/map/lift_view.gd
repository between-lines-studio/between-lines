class_name LiftView
extends SubViewportContainer

## The lift behind the level map. Its camera slowly looks left, up, right and back: the
## "look_around" animation on Animation. Reduced motion holds it still.

var reduce_motion := false:
	set(value):
		reduce_motion = value
		$Animation.play(&"RESET" if value else &"look_around")
