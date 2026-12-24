extends SceneTree

## Walks the player into the room shell's walls and into a prop with collide_with_world on, and
## checks the walls stop it, it slides along them, and the old walk area still applies when off.
## A headless SceneTree script, not a GUT test, so CI does not run it. Run it by hand:
##   godot --headless --path . -s res://features/player/tests/unit/player/test_walker_collision.gd

const PLAYER_SCENE := preload("res://features/player/scenes/player/operations_manager.tscn")
const SHELL_SCENE := preload("res://features/world/scenes/office/room_shell_lounge.tscn")
const DESK_SCENE := preload("res://features/world/scenes/objects/office_desk.tscn")
## Inner faces of the WallCollision boxes.
const WALL_LEFT := -6.85
const WALL_RIGHT := 6.85
const WALL_BACK := -4.95
const WALL_FRONT := 4.45
const STEP := 0.05
const STEPS := 400
const TOLERANCE := 0.03
## A z with no lounge planter pot by either side wall, so side-wall walks reach the wall.
const PLANTER_FREE_LANE := Vector3(0.0, 0.0, 0.75)

var _failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var shell: Node3D = SHELL_SCENE.instantiate()
	root.add_child(shell)
	var player: PaperDollWalker = PLAYER_SCENE.instantiate()
	player.collide_with_world = true
	root.add_child(player)
	await physics_frame
	await physics_frame
	var radius := player.body_radius

	_walk_from(player, PLANTER_FREE_LANE, Vector2.LEFT)
	_expect_near("left wall", player.position.x, WALL_LEFT + radius)
	_walk_from(player, PLANTER_FREE_LANE, Vector2.RIGHT)
	_expect_near("right wall", player.position.x, WALL_RIGHT - radius)
	_walk_from(player, Vector3.ZERO, Vector2.UP)
	_expect_near("back wall", player.position.z, WALL_BACK + radius)
	_walk_from(player, Vector3.ZERO, Vector2.DOWN)
	_expect_near("front wall", player.position.z, WALL_FRONT - radius)

	# Pressed into the left wall while also walking toward the camera, it slides along the wall.
	_walk_from(player, Vector3(0.0, 0.0, -2.0), Vector2.LEFT)
	_walk(player, Vector2(-1.0, 1.0), 20)
	_expect_near("slide keeps to the left wall", player.position.x, WALL_LEFT + radius)
	_expect(player.position.z > -1.5, "slide moves along the wall (z %.2f)" % player.position.z)

	# The lounge's back-left bowl planter: its pot's front face is at z -4.09.
	_walk_from(player, Vector3(-4.75, 0.0, -3.0), Vector2.UP)
	_expect_near("stops at the planter pot", player.position.z, -4.09 + radius)

	var desk: Node3D = DESK_SCENE.instantiate()
	desk.position = Vector3(0.0, 0.0, -2.5)
	root.add_child(desk)
	await physics_frame
	await physics_frame
	var desk_front := _front_face(desk.get_node(^"Body/Collision"))
	_walk_from(player, Vector3.ZERO, Vector2.UP)
	_expect_near("stops at the desk", player.position.z, desk_front + radius)

	var free_walker: PaperDollWalker = PLAYER_SCENE.instantiate()
	root.add_child(free_walker)
	await physics_frame
	_walk_from(free_walker, Vector3.ZERO, Vector2.LEFT)
	_expect(
		free_walker.position.x < WALL_LEFT - 1.0,
		"collide_with_world off ignores the walls (x %.2f)" % free_walker.position.x
	)

	if _failures.is_empty():
		print("test_walker_collision: PASS")
		quit(0)
	else:
		for failure: String in _failures:
			printerr("FAIL: " + failure)
		quit(1)


func _walk_from(walker: PaperDollWalker, start: Vector3, direction: Vector2) -> void:
	walker.position = start
	_walk(walker, direction, STEPS)


func _walk(walker: PaperDollWalker, direction: Vector2, steps: int) -> void:
	for i in steps:
		walker.walk(direction, STEP)


func _front_face(collision: CollisionShape3D) -> float:
	var box := collision.shape as BoxShape3D
	return collision.global_position.z + box.size.z * 0.5


func _expect_near(label: String, actual: float, expected: float) -> void:
	_expect(
		absf(actual - expected) <= TOLERANCE,
		"%s: expected %.3f, got %.3f" % [label, expected, actual]
	)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
