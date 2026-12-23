class_name FloorEntry
extends Node

## The menus' one way into a floor. It asks LevelProgress.try_enter, which decides and
## changes scene, and remembers the floor so the floor directory can focus it on return.
##
## Until a pause menu exists (level_map.md, open question 4), it also puts a small watcher
## on the tree root, outside the current scene: Esc or controller B inside the entered floor
## returns to the floor directory. The watcher is root's first child, and Godot delivers
## _unhandled_input in reverse tree order, so it sees ui_cancel only after the floor's nodes
## (and the autoloads) left it unhandled. It frees itself once the floor is no longer the
## current scene. Floor scenes are not edited and there is no autoload.

const LEVEL_MAP_SCENE := "res://features/ui/scenes/ui/menus/level_map.tscn"
const WATCHER_NAME := &"FloorEntryWatcher"
const WATCHER_GROUP := &"floor_entry_watcher"

## The floor most recently entered from a menu this session, or 0. The floor directory
## focuses it when the player comes back.
static var last_entered_floor := 0

## The scene file this watcher returns from, and whether that scene has loaded yet.
var _floor_scene := ""
var _floor_seen := false


## Enters floor_number for profile through LevelProgress.try_enter and returns its result.
## On OK the scene is changing and the Esc watcher is in place; on anything else nothing
## changed: no scene change, no watcher, last_entered_floor kept. preloaded is the floor's
## scene loaded ahead (the lift ride preloads it); null loads it from file.
static func enter(
	tree: SceneTree, profile: PlayerProfile, floor_number: int, preloaded: PackedScene = null
) -> Error:
	var result := LevelProgress.try_enter(tree, profile, floor_number, preloaded)
	if result != OK:
		return result
	last_entered_floor = floor_number
	# Whatever brings the player back from this floor (the Esc watcher or the floor's own end)
	# returns to the map from a floor, so it opens with no intro.
	LevelMap.open_reason = LevelMap.OpenReason.FROM_FLOOR
	watch(tree, FloorDirectory.scene_for(floor_number))
	return OK


## Puts the Esc watcher for scene_path on root, at index 0, at the end of the frame. Any
## watcher already there is replaced, so there is never more than one.
static func watch(tree: SceneTree, scene_path: String) -> void:
	var watcher := FloorEntry.new()
	watcher.name = WATCHER_NAME
	watcher._floor_scene = scene_path
	_attach.call_deferred(tree.root, watcher)


## The watchers on root now (at most one once the frame's deferred calls have run).
static func watchers(tree: SceneTree) -> Array[Node]:
	return tree.get_nodes_in_group(WATCHER_GROUP)


static func _attach(root: Window, watcher: FloorEntry) -> void:
	for old: Node in root.get_tree().get_nodes_in_group(WATCHER_GROUP):
		old.remove_from_group(WATCHER_GROUP)
		root.remove_child(old)
		old.queue_free()
	watcher.add_to_group(WATCHER_GROUP)
	root.add_child(watcher)
	root.move_child(watcher, 0)


func _process(_delta: float) -> void:
	var current := get_tree().current_scene
	var in_floor := current != null and current.scene_file_path == _floor_scene
	if in_floor:
		_floor_seen = true
	elif _floor_seen:
		# The floor has gone, through this watcher or anything else: stop watching.
		queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if not _floor_seen or not event.is_action_pressed(&"ui_cancel", false, true):
		return
	var current := get_tree().current_scene
	if current == null or current.scene_file_path != _floor_scene:
		return
	get_viewport().set_input_as_handled()
	LevelMap.open_reason = LevelMap.OpenReason.FROM_FLOOR
	if get_tree().change_scene_to_file(LEVEL_MAP_SCENE) == OK:
		queue_free()
