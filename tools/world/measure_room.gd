extends SceneTree

## Prints the world-space bounds of a floor scene's parts, so props can be
## placed from measurements instead of guesses.
##
## Usage:
##   godot --headless --path . -s res://tools/world/measure_room.gd -- <scene> [options]
##
## Options: [--depth=N] [--filter=text]
##
## <scene>     res:// path of a floor scene, or a floor number such as 1 or 01
## --depth=N   how many node levels below each top-level node to print (default 2)
## --filter=t  only print nodes whose name contains t (case ignored); top levels always print
##
## Coordinates are metres. +Y is up, -Z is the back wall, +Z faces the preview camera.

const LEVELS_DIR := "res://features/gameplay/scenes/levels/"

var _depth := 2
var _filter := ""


func _init() -> void:
	var scene_arg := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--depth="):
			_depth = int(arg.trim_prefix("--depth="))
		elif arg.begins_with("--filter="):
			_filter = arg.trim_prefix("--filter=").to_lower()
		else:
			scene_arg = arg
	var scene_path := _resolve_scene(scene_arg)
	if scene_path.is_empty():
		push_error("measure_room: give a floor scene path or floor number")
		quit(1)
		return

	var floor_scene := (load(scene_path) as PackedScene).instantiate() as Node3D
	print("Scene: ", scene_path)
	var room := _bounds(floor_scene, Transform3D())
	if room.has_volume():
		print("Whole scene min=", _fmt(room.position), " max=", _fmt(room.end))
	for child in _top_level_nodes(floor_scene):
		_report(child, _parent_transform(child, floor_scene), 0)
	floor_scene.free()
	quit(0)


func _resolve_scene(arg: String) -> String:
	if arg.begins_with("res://"):
		return arg
	if not arg.is_valid_int():
		return ""
	var prefix := "floor_%02d_" % int(arg)
	for file_name in DirAccess.get_files_at(LEVELS_DIR):
		if file_name.begins_with(prefix) and file_name.ends_with(".tscn"):
			return LEVELS_DIR + file_name
	return ""


## The room shell's own children (Floor, Walls, Windows, Decor...) are more
## useful than the shell as one block, so the shell is opened one level.
func _top_level_nodes(floor_scene: Node) -> Array[Node]:
	var nodes: Array[Node] = []
	for child in floor_scene.get_children():
		if str(child.name).begins_with("RoomShell"):
			nodes.append_array(child.get_children())
		else:
			nodes.append(child)
	return nodes


func _parent_transform(node: Node, stop: Node) -> Transform3D:
	var xf := Transform3D()
	var parent := node.get_parent()
	while parent != null and parent != stop:
		if parent is Node3D:
			xf = (parent as Node3D).transform * xf
		parent = parent.get_parent()
	return xf


func _report(node: Node, parent_xf: Transform3D, level: int) -> void:
	var xf := parent_xf
	if node is Node3D:
		xf = parent_xf * (node as Node3D).transform
	var box := _bounds(node, parent_xf)
	var name_matches := _filter.is_empty() or str(node.name).to_lower().contains(_filter)
	if box.has_volume() or box.size != Vector3.ZERO:
		if level == 0 or name_matches:
			var line := (
				"%s%s  min=%s  max=%s"
				% ["  ".repeat(level), node.name, _fmt(box.position), _fmt(box.end)]
			)
			if node is Node3D and level > 0 and not (node is MeshInstance3D):
				line += "  origin=" + _fmt(xf.origin)
			print(line)
	if level < _depth:
		for child in node.get_children():
			_report(child, xf, level + 1)


func _bounds(node: Node, parent_xf: Transform3D) -> AABB:
	var xf := parent_xf
	if node is Node3D:
		xf = parent_xf * (node as Node3D).transform
		if not (node as Node3D).visible:
			return AABB()
	var box := AABB()
	var found := false
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		box = xf * (node as MeshInstance3D).mesh.get_aabb()
		found = true
	for child in node.get_children():
		var child_box := _bounds(child, xf)
		if child_box.size == Vector3.ZERO and child_box.position == Vector3.ZERO:
			continue
		box = child_box if not found else box.merge(child_box)
		found = true
	return box


func _fmt(v: Vector3) -> String:
	return "(%.2f, %.2f, %.2f)" % [v.x, v.y, v.z]
