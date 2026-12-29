class_name CardboardThickness
extends RefCounted

## Gives the flat paper-doll characters the depth of thick card at runtime: the front and back
## drawings move apart and stacked copies of each side's silhouette fill the gap in kraft, seen only
## from that side like the drawings themselves.
## The .glb and SVG art stay unchanged.

const THICKNESS := 0.1
const HALF := THICKNESS / 2.0
const LAYER_SPACING := 0.003
const EDGE_SHADER := preload("res://core/scripts/core/cardboard_edge.gdshader")
const THICK_META := &"cardboard_thick"
const IS_THICK_META := &"cardboard_is_thick"
const EDGE_META := &"cardboard_edge"
const EDGE_MATERIAL_META := &"cardboard_edge_material"

## Keyed by mesh path: once its cutouts are swapped, the .glb can unload and load again.
static var _thick_by_path: Dictionary[String, ArrayMesh] = {}


## Swaps the skinned cutout of an imported character for its thick version. Does nothing if
## the visual has no such cutout, as with the CoworkerRig, or if the cutout is already modelled
## thick in the .glb (pushing it apart again would double the card).
static func thicken_visual(visual: Node) -> void:
	for node: Node in visual.find_children("*", "MeshInstance3D", true, false):
		var cutout := node as MeshInstance3D
		var source := cutout.mesh as ArrayMesh
		var flat := source != null and source.get_aabb().size.z < HALF
		if cutout.skin != null and flat and _side(source, 0) != 0:
			cutout.mesh = thick_cutout(source)


## The cutout with its sides pushed apart and one filler surface per drawn surface, shared by
## every character made from the same source mesh.
static func thick_cutout(source: ArrayMesh) -> ArrayMesh:
	if source.has_meta(IS_THICK_META):
		return source
	if _thick_by_path.has(source.resource_path):
		return _thick_by_path[source.resource_path]
	if source.has_meta(THICK_META):
		return source.get_meta(THICK_META) as ArrayMesh
	var thick := ArrayMesh.new()
	var sides: Array[int] = []
	for i: int in source.get_surface_count():
		var side := _side(source, i)
		var arrays := source.surface_get_arrays(i)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for v: int in vertices.size():
			vertices[v].z += HALF * side
		arrays[Mesh.ARRAY_VERTEX] = vertices
		# Compressed attributes are decompressed by surface_get_arrays, so only the bone count stays.
		var flags := source.surface_get_format(i) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		thick.add_surface_from_arrays(source.surface_get_primitive_type(i), arrays, [], {}, flags)
		thick.surface_set_name(i, source.surface_get_name(i))
		thick.surface_set_material(i, source.surface_get_material(i))
		if side != 0:
			sides.append(i)
	for i: int in sides:
		var flags := source.surface_get_format(i) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		_add_filler(thick, source, i, flags)
	thick.set_meta(IS_THICK_META, true)
	source.set_meta(THICK_META, thick)
	if not source.resource_path.is_empty():
		_thick_by_path[source.resource_path] = thick
	return thick


## One filler mesh for a CoworkerRig bone, through the card, seen from its pieces' side (+Z).
## The rig turns the back filler round like the back cutouts. Null pieces are skipped.
static func filler_for(pieces: Array[Mesh]) -> ArrayMesh:
	var filler := ArrayMesh.new()
	for piece: Mesh in pieces:
		if piece == null:
			continue
		if not piece.has_meta(EDGE_META):
			var single := ArrayMesh.new()
			_add_filler(single, piece, 0, 0)
			piece.set_meta(EDGE_META, single)
		var cached := piece.get_meta(EDGE_META) as ArrayMesh
		filler.add_surface_from_arrays(
			Mesh.PRIMITIVE_TRIANGLES, cached.surface_get_arrays(0), [], {}, 0
		)
		filler.surface_set_material(filler.get_surface_count() - 1, cached.surface_get_material(0))
	return filler


## 1 for a front cutout surface, -1 for a back one, 0 for anything else.
static func _side(mesh: Mesh, surface: int) -> int:
	var material := mesh.surface_get_material(surface)
	if material == null or not material.resource_name.begins_with("mat_"):
		return 0
	if material.resource_name.ends_with("_front"):
		return 1
	if material.resource_name.ends_with("_back"):
		return -1
	return 0


## Appends one surface of stacked copies of a quad through the card, just inside the drawn sides.
static func _add_filler(target: ArrayMesh, source: Mesh, surface: int, flags: int) -> void:
	var arrays := source.surface_get_arrays(surface)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var copies := roundi(THICKNESS / LAYER_SPACING)
	var stacked := []
	stacked.resize(Mesh.ARRAY_MAX)
	var stacked_vertices := PackedVector3Array()
	var stacked_indices := PackedInt32Array()
	for copy: int in copies:
		var z := -HALF + LAYER_SPACING * (copy + 0.5)
		for vertex: Vector3 in vertices:
			stacked_vertices.append(Vector3(vertex.x, vertex.y, z))
		for index: int in indices:
			stacked_indices.append(index + copy * vertices.size())
		for a: int in Mesh.ARRAY_MAX:
			if a == Mesh.ARRAY_VERTEX or a == Mesh.ARRAY_INDEX or arrays[a] == null:
				continue
			var part: Variant = arrays[a]
			stacked[a] = part if stacked[a] == null else stacked[a] + part
	stacked[Mesh.ARRAY_VERTEX] = stacked_vertices
	stacked[Mesh.ARRAY_INDEX] = stacked_indices
	target.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, stacked, [], {}, flags)
	var material := source.surface_get_material(surface) as BaseMaterial3D
	target.surface_set_material(target.get_surface_count() - 1, _edge_material(material))


## One edge material per drawing, kept on its material: on the texture it would hold itself alive.
static func _edge_material(material: BaseMaterial3D) -> ShaderMaterial:
	var texture := material.albedo_texture if material != null else null
	if material != null and material.has_meta(EDGE_MATERIAL_META):
		return material.get_meta(EDGE_MATERIAL_META) as ShaderMaterial
	var edge := ShaderMaterial.new()
	edge.shader = EDGE_SHADER
	edge.set_shader_parameter(&"source_texture", texture)
	if material != null:
		material.set_meta(EDGE_MATERIAL_META, edge)
	return edge
