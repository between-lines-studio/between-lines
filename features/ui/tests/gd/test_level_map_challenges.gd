extends SceneTree

## Every challenge button on the level map opens the office memo on its own level (1 to 120).
## Run with: godot --headless --path . -s res://features/ui/tests/gd/test_level_map_challenges.gd

const Loader = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")
const FloorTreeScene = preload("res://features/ui/scenes/ui/components/map/floor_tree.tscn")

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, context: String) -> void:
	if not condition:
		_failed = true
		push_error(context)


func _run() -> void:
	var tree: FloorTree = FloorTreeScene.instantiate()
	root.add_child(tree)
	var levels := 0
	for floor_number: int in range(1, Loader.FLOOR_COUNT + 1):
		var stop := tree.stop_for(floor_number)
		for challenge: int in range(1, Loader.CHALLENGES_PER_FLOOR + 1):
			levels += 1
			_check(stop.level_number(challenge) == levels, "Map number for level %d" % levels)
			_check_memo(floor_number, challenge, levels)
	print("%s: %d levels" % ["FAILED" if _failed else "PASSED", levels])
	quit(1 if _failed else 0)


func _check_memo(floor_number: int, challenge: int, level: int) -> void:
	var room := Node3D.new()
	root.add_child(room)
	var runtime := FloorSessionRuntime.new()
	runtime.setup(room, floor_number, "python", challenge)
	room.add_child(runtime)
	var memo: Control = runtime.find_child("OfficeMemoPanel", true, false)
	var expected := Loader.load_level(level, "python")
	var title := "%d · %s" % [level, expected.room_name]
	_check(memo.get_node("%Challenge").text == title, "Memo title for level %d" % level)
	_check(
		_source(memo.get_node("%Snippet")) == expected.code.strip_edges(false),
		"Memo snippet for level %d" % level
	)
	room.free()


func _source(snippet: Node) -> String:
	var displayed := PackedStringArray()
	for row: Node in snippet.get_node("Content/Scroll/Lines").get_children():
		displayed.append(row.get_child(0).get_child(1).get_parsed_text())
	return "\n".join(displayed)
