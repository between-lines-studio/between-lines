class_name FloorEntry
extends Node

## The menus' one way into a floor. It asks LevelProgress.try_enter, which decides and
## changes scene, and remembers the floor so the floor directory can focus it on return.
##
## Until a pause menu exists (level_map.md, open question 3), it also puts a small watcher
## on the tree root, outside the current scene: Esc or controller B inside the entered floor
## returns to the floor directory. The watcher is root's first child, and Godot delivers
## _unhandled_input in reverse tree order, so it sees ui_cancel only after the floor's nodes
## (and the autoloads) left it unhandled. It frees itself once the floor is no longer the
## current scene. Floor scenes are not edited and there is no autoload.

const LEVEL_MAP_SCENE := "res://features/ui/scenes/ui/menus/level_map.tscn"
const WATCHER_NAME := &"FloorEntryWatcher"
const WATCHER_GROUP := &"floor_entry_watcher"
const RUNTIME_NODE_NAME := &"FloorSessionRuntime"

## The floor most recently entered from a menu this session, or 0. The floor directory
## focuses it when the player comes back.
static var last_entered_floor := 0
## The challenge entered with it, 1 to 4, or 0.
static var last_entered_challenge := 0
## True from entering a floor until the map opens again, so the map knows the player didn't come
## from the main menu.
static var in_floor := false

## The scene file this watcher returns from, and whether that scene has loaded yet.
var _floor_scene := ""
var _floor_number := 1
var _challenge_number := 1
var _language_id := "python"
var _floor_seen := false


## Enters floor_number for profile through LevelProgress.try_enter and returns its result.
## On OK the scene is changing and the Esc watcher is in place; on anything else nothing
## changed: no scene change, no watcher, last_entered_floor kept. preloaded is the floor's
## scene loaded ahead (the lift ride preloads it); null loads it from file. challenge_number
## (1 to 4) is the challenge the office memo opens on, or 0 for the floor's next one. A locked
## challenge is refused with ERR_UNAUTHORIZED.
static func enter(
	tree: SceneTree,
	profile: PlayerProfile,
	floor_number: int,
	preloaded: PackedScene = null,
	challenge_number: int = 0
) -> Error:
	if challenge_number == 0:
		challenge_number = maxi(LevelProgress.next_challenge(profile, floor_number), 1)
	elif not LevelProgress.is_level_unlocked(profile, floor_number, challenge_number):
		return ERR_UNAUTHORIZED
	var result := LevelProgress.try_enter(tree, profile, floor_number, preloaded)
	if result != OK:
		return result
	last_entered_floor = floor_number
	last_entered_challenge = challenge_number
	in_floor = true
	var resolved_language := "python"
	if profile != null:
		var profile_lang: Variant = profile.get(&"language")
		if profile_lang is String and not (profile_lang as String).is_empty():
			resolved_language = profile_lang as String
	var scene_path := FloorDirectory.scene_for(floor_number)
	watch(tree, scene_path, floor_number, resolved_language, challenge_number)
	return OK


## THE GAMEPLAY HOOK: call FloorEntry.complete_level() once when the player solves the level
## they are in. It approves the level and opens the next one; the map shows it on return.
## Returns OK, or ERR_INVALID_PARAMETER when the floor wasn't entered from a menu.
static func complete_level() -> Error:
	var tree := Engine.get_main_loop() as SceneTree
	var session := tree.root.get_node(LevelProgress.SESSION_PATH)
	return LevelProgress.complete_level(
		session.call(&"active_profile"), last_entered_floor, last_entered_challenge
	)


## Puts the Esc watcher for scene_path on root, at index 0, at the end of the frame. Any
## watcher already there is replaced, so there is never more than one.
static func watch(
	tree: SceneTree,
	scene_path: String,
	floor_number: int = 1,
	language_id: String = "python",
	challenge_number: int = 1
) -> void:
	var watcher := FloorEntry.new()
	watcher.name = WATCHER_NAME
	watcher._floor_scene = scene_path
	watcher._floor_number = maxi(floor_number, 1)
	watcher._challenge_number = maxi(challenge_number, 1)
	watcher._language_id = language_id if not language_id.is_empty() else "python"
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
	root.get_tree().node_added.connect(watcher._on_tree_node_added)


func _exit_tree() -> void:
	var tree := get_tree()
	if tree != null and tree.node_added.is_connected(_on_tree_node_added):
		tree.node_added.disconnect(_on_tree_node_added)


func _on_tree_node_added(node: Node) -> void:
	if _floor_seen or node == null:
		return
	if node.scene_file_path == _floor_scene and node.get_parent() == get_tree().root:
		_floor_seen = true
		_attach_floor_runtime(node)


func _process(_delta: float) -> void:
	var current := get_tree().current_scene
	var is_current := current != null and current.scene_file_path == _floor_scene
	if is_current:
		if not _floor_seen:
			_floor_seen = true
			_attach_floor_runtime(current)
	elif _floor_seen:
		# The floor has gone, through this watcher or anything else: stop watching.
		queue_free()


func _attach_floor_runtime(floor_scene: Node) -> void:
	if floor_scene == null or floor_scene.get_node_or_null(NodePath(RUNTIME_NODE_NAME)) != null:
		return
	var runtime := FloorSessionRuntime.new()
	runtime.name = RUNTIME_NODE_NAME
	runtime.setup(floor_scene, _floor_number, _language_id, _challenge_number)
	floor_scene.add_child(runtime)


func _unhandled_input(event: InputEvent) -> void:
	if not _floor_seen or not event.is_action_pressed(&"ui_cancel", false, true):
		return
	var current := get_tree().current_scene
	if current == null or current.scene_file_path != _floor_scene:
		return
	get_viewport().set_input_as_handled()
	if get_tree().change_scene_to_file(LEVEL_MAP_SCENE) == OK:
		queue_free()
