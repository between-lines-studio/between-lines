extends SceneTree

## Prints what a set dresser needs to know about prop models: bounds, anchors,
## which way the tall side is, and materials.
##
## Usage:
##   godot --headless --path . -s res://tools/world/measure_objects.gd -- [name ...]
##
## name   a GLB name in features/world/assets/objects/ (office_desk), or a res://
##        path to a .glb or object .tscn. With no names, every GLB in the folder.
##
## Coordinates are metres in the model's own space. "Tall side" is the mean z of
## the highest 20% of vertices: a chair's backrest sits on that side, so the
## chair faces the other way.

const OBJECTS_DIR := "res://features/world/assets/objects/"


func _init() -> void:
	var names := OS.get_cmdline_user_args()
	if names.is_empty():
		for file_name in DirAccess.get_files_at(OBJECTS_DIR):
			if file_name.ends_with(".glb"):
				names.append(file_name.get_basename())
	for item in names:
		var path := item if item.begins_with("res://") else OBJECTS_DIR + item + ".glb"
		if not ResourceLoader.exists(path):
			push_error("measure_objects: not found: " + path)
			continue
		var model := (load(path) as PackedScene).instantiate()
		_describe(path, model)
		model.free()
	quit(0)


func _describe(path: String, model: Node) -> void:
	var points: Array[Vector3] = []
	var anchors: Array[String] = []
	var materials: Dictionary[String, String] = {}
	var box := _walk(model, Transform3D(), points, anchors, materials)
	print(path.get_file())
	print("  bounds min=%s max=%s size=%s" % [_fmt(box.position), _fmt(box.end), _fmt(box.size)])
	print("  tall side z=%.2f (%s)" % [_tall_side(points, box), _side_hint(points, box)])
	for anchor in anchors:
		print("  anchor ", anchor)
	var material_names := materials.keys()
	material_names.sort()
	for material_name in material_names:
		print("  material %s %s" % [material_name, materials[material_name]])


func _walk(
	node: Node,
	parent_xf: Transform3D,
	points: Array[Vector3],
	anchors: Array[String],
	materials: Dictionary[String, String]
) -> AABB:
	var xf := parent_xf
	if node is Node3D:
		xf = parent_xf * (node as Node3D).transform
	var box := AABB()
	var found := false
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		var mesh := (node as MeshInstance3D).mesh
		box = xf * mesh.get_aabb()
		found = true
		for surface in mesh.get_surface_count():
			for vertex: Vector3 in mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
				points.append(xf * vertex)
			var material := mesh.surface_get_material(surface) as BaseMaterial3D
			if material != null:
				materials[material.resource_name] = "#" + material.albedo_color.to_html(false)
	elif node is Node3D and node.get_child_count() == 0 and str(node.name).ends_with("anchor"):
		anchors.append("%s at %s" % [node.name, _fmt(xf.origin)])
	for child in node.get_children():
		var child_box := _walk(child, xf, points, anchors, materials)
		if child_box.size == Vector3.ZERO:
			continue
		box = child_box if not found else box.merge(child_box)
		found = true
	return box


func _tall_side(points: Array[Vector3], box: AABB) -> float:
	var cutoff := box.position.y + box.size.y * 0.8
	var total := 0.0
	var count := 0
	for point in points:
		if point.y >= cutoff:
			total += point.z
			count += 1
	return total / maxf(count, 1)


func _side_hint(points: Array[Vector3], box: AABB) -> String:
	var offset := _tall_side(points, box) - box.get_center().z
	if absf(offset) < box.size.z * 0.15:
		return "centred"
	return "tall parts on -Z" if offset < 0.0 else "tall parts on +Z"


func _fmt(v: Vector3) -> String:
	return "(%.3f, %.3f, %.3f)" % [v.x, v.y, v.z]
