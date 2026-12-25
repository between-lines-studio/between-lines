extends SceneTree

## Checks PaperDollWalker turning: with turn_to_heading a 3D figure faces its heading, and
## without it a flat card turns only side_turn_degrees so it never goes edge-on.
## A headless SceneTree script, not a GUT test, so CI does not run it. Run it by hand:
##   godot --headless --path . -s res://features/player/tests/unit/player/test_walker_turning.gd

const PLAYER_SCENE := preload("res://features/player/scenes/player/operations_manager.tscn")
const STEP := 0.05
const STEPS := 200
const TOLERANCE := 0.01

var _failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var figure: PaperDollWalker = PLAYER_SCENE.instantiate()
	root.add_child(figure)
	# The player is a layered card, so the flag is off in its scene; set it to test the 3D path.
	figure.turn_to_heading = true
	_expect_yaw("3D right", figure, Vector2.RIGHT, PI / 2.0)
	_expect_yaw("3D left", figure, Vector2.LEFT, -PI / 2.0)
	_expect_yaw("3D away", figure, Vector2.UP, PI)
	_expect_yaw("3D toward camera", figure, Vector2.DOWN, 0.0)
	_expect_yaw("3D diagonal", figure, Vector2(1.0, 1.0), PI / 4.0)

	var card: PaperDollWalker = PLAYER_SCENE.instantiate()
	card.turn_to_heading = false
	root.add_child(card)
	var side := deg_to_rad(card.side_turn_degrees)
	_expect_yaw("card right", card, Vector2.RIGHT, side)
	_expect_yaw("card away-left", card, Vector2(-1.0, -1.0), PI + side)

	# Idle with face_camera_when_idle turns back to the camera; reduced motion snaps there.
	figure.face_camera_when_idle = true
	_walk(figure, Vector2.RIGHT)
	figure.set_reduced_motion(true)
	_expect_near("reduced motion faces the camera", _yaw(figure), 0.0)
	figure.walk(Vector2.ZERO, STEP)
	_expect_near("idle keeps facing the camera", _yaw(figure), 0.0)

	if _failures.is_empty():
		print("test_walker_turning: PASS")
		quit(0)
	else:
		for failure: String in _failures:
			printerr("FAIL: " + failure)
		quit(1)


func _expect_yaw(label: String, walker: PaperDollWalker, direction: Vector2, yaw: float) -> void:
	_walk(walker, direction)
	_expect_near(label, _yaw(walker), yaw)


func _walk(walker: PaperDollWalker, direction: Vector2) -> void:
	for i in STEPS:
		walker.walk(direction, STEP)


func _yaw(walker: PaperDollWalker) -> float:
	return (walker.get_node(^"Visual") as Node3D).rotation.y


func _expect_near(label: String, actual: float, expected: float) -> void:
	_expect(
		absf(angle_difference(actual, expected)) <= TOLERANCE,
		"%s: expected yaw %.3f, got %.3f" % [label, expected, actual]
	)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
