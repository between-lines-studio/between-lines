extends SceneTree

## Renders a floor scene to a PNG, from its PreviewCamera or as a top-down plan.
## Needs a real renderer: run without --headless. A window opens briefly.
##
## Usage:
##   godot --path . -s res://tools/world/render_floor.gd -- <scene> <output.png> [options]
##
## <scene>          res:// path of a floor scene, or a floor number such as 1 or 01
## <output.png>     absolute path to write; keep it outside the repository
## --top            straight-down orthographic plan of the room floor, back wall at the
##                  top of the image. Only what is below 2.5 m shows, so ceiling
##                  lights and beams do not hide the layout
## --size=WxH       image size, default 1600x900

const LEVELS_DIR := "res://features/gameplay/scenes/levels/"
const SETTLE_FRAMES := 30
const TOP_CUT_HEIGHT := 2.5
const TOP_MARGIN := 0.4

var _output := ""
var _frames := 0
var _view: SubViewport


## The floor renders into an offscreen SubViewport of the requested size, so the
## image size does not depend on the window or the screen.
func _initialize() -> void:
	var positional: Array[String] = []
	var top := false
	var size := Vector2i(1600, 900)
	for arg in OS.get_cmdline_user_args():
		if arg == "--top":
			top = true
		elif arg.begins_with("--size="):
			var parts := arg.trim_prefix("--size=").split("x")
			var valid := (
				parts.size() == 2
				and parts[0].is_valid_int()
				and parts[1].is_valid_int()
				and int(parts[0]) >= 1
				and int(parts[1]) >= 1
			)
			if not valid:
				push_error("render_floor: --size must look like --size=1600x900")
				quit(1)
				return
			size = Vector2i(int(parts[0]), int(parts[1]))
		else:
			positional.append(arg)
	if positional.size() < 2:
		push_error("render_floor: give a floor scene and an output .png path")
		quit(1)
		return
	var scene_path := _resolve_scene(positional[0])
	if scene_path.is_empty():
		push_error("render_floor: no floor scene for " + positional[0])
		quit(1)
		return
	_view = SubViewport.new()
	_view.size = size
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_view)
	var floor_scene := (load(scene_path) as PackedScene).instantiate() as Node3D
	_view.add_child(floor_scene)
	if top:
		_add_top_camera(floor_scene, size)
	_output = positional[1]


func _process(_delta: float) -> bool:
	if _output.is_empty():
		return false
	_frames += 1
	if _frames == SETTLE_FRAMES:
		var err := _view.get_texture().get_image().save_png(_output)
		if err != OK:
			push_error("render_floor: could not write %s (%s)" % [_output, error_string(err)])
			quit(1)
		else:
			print("render_floor: wrote ", _output)
			quit(0)
	return false


func _add_top_camera(floor_scene: Node3D, size: Vector2i) -> void:
	var area := _floor_area(floor_scene)
	var aspect := float(size.x) / float(size.y)
	var camera := Camera3D.new()
	camera.name = "TopPlanCamera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.size = maxf(area.size.z, area.size.x / aspect) + TOP_MARGIN * 2.0
	camera.near = 0.05
	camera.far = TOP_CUT_HEIGHT + 1.0
	var centre := area.get_center()
	# Looking straight down, with the back wall (-Z) at the top of the image.
	camera.transform = Transform3D(
		Basis(Vector3.RIGHT, -PI / 2.0), Vector3(centre.x, TOP_CUT_HEIGHT, centre.z)
	)
	floor_scene.add_child(camera)
	camera.make_current()
	print(
		(
			"render_floor: top plan of x %.2f to %.2f, z %.2f to %.2f"
			% [area.position.x, area.end.x, area.position.z, area.end.z]
		)
	)


## The room shell's Floor node gives the room's footprint; without one, the
## whole scene is used.
func _floor_area(floor_scene: Node3D) -> AABB:
	for child in floor_scene.get_children():
		if str(child.name).begins_with("RoomShell"):
			var floor_node := child.get_node_or_null("Floor")
			if floor_node != null:
				return _bounds(floor_node, (child as Node3D).transform)
	return _bounds(floor_scene, Transform3D())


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
		if child_box.size == Vector3.ZERO:
			continue
		box = child_box if not found else box.merge(child_box)
		found = true
	return box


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
