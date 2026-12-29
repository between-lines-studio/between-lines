extends SceneTree

## Levels open one after another, the map shows it, no nodes overlap, and DevAccess opens more.
## Run with: godot --headless --path . -s res://features/ui/tests/gd/test_level_locks.gd

const FloorTreeScene = preload("res://features/ui/scenes/ui/components/map/floor_tree.tscn")
const NEXT := FloorStop.State.NEXT_UP
const DONE := FloorStop.State.APPROVED
const SHUT := FloorStop.State.LOCKED

var _failed := false
var _profile := PlayerProfile.create("T01", PlayerProfile.Language.PYTHON, 0)
var _tree: FloorTree


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, context: String) -> void:
	if not condition:
		_failed = true
		push_error(context)


func _run() -> void:
	_tree = FloorTreeScene.instantiate()
	root.add_child(_tree)
	LevelProgress.dev_access.unlock_all = false
	LevelProgress.dev_access.unlocked_levels = []
	_check_order()
	_check_dev_access()
	_check_spacing()
	print("FAILED" if _failed else "PASSED: level locks")
	quit(1 if _failed else 0)


func _open_levels() -> Array[int]:
	_tree.show_progress(_profile)
	var levels: Array[int] = []
	for floor_number: int in range(1, 31):
		var stop := _tree.stop_for(floor_number)
		for challenge: int in range(1, 5):
			if stop.can_enter(challenge):
				levels.append(stop.level_number(challenge))
	return levels


func _check_order() -> void:
	_check(_open_levels() == [1], "Only Level 1 is open at the start")
	_check(LevelProgress.is_level_unlocked(null, 1, 1), "Level 1 is open with no profile")
	_check(
		LevelProgress.complete_level(_profile, 1, 3) == ERR_UNAUTHORIZED,
		"A locked level can't be completed"
	)
	LevelProgress.complete_level(_profile, 1, 1)
	LevelProgress.complete_level(_profile, 1, 1)
	_check(_open_levels() == [1, 2], "Level 1 opens Level 2")
	var expected: Array[FloorStop.State] = [DONE, NEXT, SHUT, SHUT]
	_check(
		_tree.stop_for(1).challenge_states == expected, "Floor 1 shows done, next, locked, locked"
	)
	for challenge: int in [2, 3, 4]:
		_check(not LevelProgress.is_approved(_profile, 1), "Floor 1 waits for all four")
		LevelProgress.mark_level_approved(_profile, 1, challenge)
	_check(LevelProgress.is_approved(_profile, 1), "Four levels approve Floor 1")
	_check(_open_levels() == [1, 2, 3, 4, 5], "Floor 1 opens Level 5")
	for floor_number: int in range(1, 31):
		_check(
			_tree.stop_for(floor_number).is_fogged == (floor_number > 4), "Fog on %d" % floor_number
		)


func _check_dev_access() -> void:
	var access := LevelProgress.dev_access
	access.toggle_level(48)
	_check(_open_levels() == [1, 2, 3, 4, 5, 48], "Only Level 48 is added")
	_check(LevelProgress.check_entry(_profile, 12) == OK, "Level 48 opens Floor 12")
	access.toggle_level(48)
	access.unlock_all = true
	_check(_open_levels().size() == 100, "Every ready level is open")
	access.unlock_all = false


func _check_spacing() -> void:
	for open_floor: int in range(1, 31):
		var open_stop := _tree.stop_for(open_floor)
		open_stop.is_fogged = false
		open_stop.set_open(true, false)
		for other_floor: int in range(1, 31):
			if other_floor != open_floor:
				_check_apart(open_stop, _tree.stop_for(other_floor))
		open_stop.set_open(false, false)


## Every circle of the open floor, with its selection ring, clears the closed floor's circles.
func _check_apart(open_stop: FloorStop, closed_stop: FloorStop) -> void:
	for open_button: Button in open_stop.buttons:
		var ring := _circle(open_button) + Vector3(0, 0, 8)
		for closed_button: Button in closed_stop.buttons:
			var circle := _circle(closed_button)
			var gap := Vector2(ring.x - circle.x, ring.y - circle.y).length() - ring.z - circle.z
			var names := [open_stop.floor_number, closed_stop.floor_number, gap]
			_check(gap > 0, "Floor %d open overlaps floor %d by %.1f" % names)


## A button's centre and radius on the board.
func _circle(button: Button) -> Vector3:
	var to_board := button.get_global_transform()
	var centre := to_board * (button.size * 0.5)
	return Vector3(centre.x, centre.y, button.size.x * 0.5 * to_board.get_scale().x)
