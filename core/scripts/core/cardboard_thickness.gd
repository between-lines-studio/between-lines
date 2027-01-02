class_name CardboardThickness
extends RefCounted

## Gives the flat paper-doll characters the depth of thick card at runtime: the front and back
## drawings move apart and stacked copies of each side's silhouette fill the gap, seen only from
## that side like the drawings themselves. CardboardPaint colours the sides to match the drawings.
## The .glb and SVG art stay unchanged.

const THICKNESS := 0.1
const HALF := THICKNESS / 2.0
const LAYER_SPACING := 0.003
const EDGE_SHADER := preload("res://core/scripts/core/cardboard_edge.gdshader")
const THICK_META := &"cardboard_thick"
const IS_THICK_META := &"cardboard_is_thick"
const PAINT_META := &"cardboard_paint"

## Keyed by mesh path: once its cutouts are swapped, the .glb can unload and load again.
static var _thick_by_path: Dictionary[String, ArrayMesh] = {}


## Swaps the skinned cutout of an imported character for its thick version. Does nothing if
## the visual has no such cutout, as with the CoworkerRig. A cutout already modelled thick in the
## .glb only gets its sides painted (pushing it apart again would double the card).
static func thicken_visual(visual: Node) -> void:
	for node: Node in visual.find_children("*", "MeshInstance3D", true, false):
		var cutout := node as MeshInstance3D
		var source := cutout.mesh as ArrayMesh
		if cutout.skin == null or source == null:
			continue
		if source.get_aabb().size.z >= HALF:
			cutout.mesh = CardboardPaint.painted(source)
		elif _side(source, 0) != 0:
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
		_add_filler(thick, source, i, flags, source, _art_surface(source, i))
	thick.set_meta(IS_THICK_META, true)
	source.set_meta(THICK_META, thick)
	if not source.resource_path.is_empty():
		_thick_by_path[source.resource_path] = thick
	return thick


## One filler mesh for a CoworkerRig bone, through the card, seen from its pieces' side (+Z).
## The rig turns the back filler round like the back cutouts. Null pieces are skipped. The backing
## comes first and takes its colours from the art after it.
static func filler_for(pieces: Array[Mesh]) -> ArrayMesh:
	var filler := ArrayMesh.new()
	for i: int in pieces.size():
		if pieces[i] == null:
			continue
		var art := pieces[1] if i == 0 and pieces[1] != null else pieces[i]
		_add_filler(filler, pieces[i], 0, 0, art, 0)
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


## Appends one surface of stacked copies of a quad through the card, just inside the drawn sides,
## painted with the colours of art: the drawing on that side of the same body part.
static func _add_filler(
	target: ArrayMesh, source: Mesh, surface: int, flags: int, art: Mesh, art_surface: int
) -> void:
	var arrays := source.surface_get_arrays(surface)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var art_arrays := art.surface_get_arrays(art_surface)
	var card: Dictionary = CardboardPaint.card_area(
		art_arrays[Mesh.ARRAY_VERTEX], art_arrays[Mesh.ARRAY_TEX_UV]
	)
	var copies := roundi(THICKNESS / LAYER_SPACING)
	var stacked := []
	stacked.resize(Mesh.ARRAY_MAX)
	var stacked_vertices := PackedVector3Array()
	var stacked_indices := PackedInt32Array()
	var paint_uvs := PackedVector2Array()
	var depths := PackedColorArray()
	for copy: int in copies:
		var depth := (copy + 0.5) / copies
		for vertex: Vector3 in vertices:
			stacked_vertices.append(Vector3(vertex.x, vertex.y, lerpf(-HALF, HALF, depth)))
			var spot: Vector2 = (Vector2(vertex.x, vertex.y) - card.area.position) / card.area.size
			paint_uvs.append(Vector2(1.0 - spot.x if card.mirrored else spot.x, 1.0 - spot.y))
			depths.append(Color(depth, 0.0, 0.0))
		for index: int in indices:
			stacked_indices.append(index + copy * vertices.size())
		for a: int in Mesh.ARRAY_MAX:
			if a in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_INDEX, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_COLOR]:
				continue
			if arrays[a] == null:
				continue
			var part: Variant = arrays[a]
			stacked[a] = part if stacked[a] == null else stacked[a] + part
	stacked[Mesh.ARRAY_VERTEX] = stacked_vertices
	stacked[Mesh.ARRAY_INDEX] = stacked_indices
	stacked[Mesh.ARRAY_TEX_UV2] = paint_uvs
	stacked[Mesh.ARRAY_COLOR] = depths
	target.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, stacked, [], {}, flags)
	var edge := ShaderMaterial.new()
	edge.shader = EDGE_SHADER
	edge.set_shader_parameter(&"source_texture", _texture(source, surface))
	edge.set_shader_parameter(&"paint_texture", _paint(art, art_surface))
	edge.set_shader_parameter(&"u_direction", -1.0 if card.mirrored else 1.0)
	target.surface_set_material(target.get_surface_count() - 1, edge)


static func _texture(mesh: Mesh, surface: int) -> Texture2D:
	var material := mesh.surface_get_material(surface) as BaseMaterial3D
	return material.albedo_texture if material != null else null


## One paint texture per drawing, kept on its material.
static func _paint(art: Mesh, surface: int) -> Texture2D:
	var material := art.surface_get_material(surface)
	if material == null:
		return null
	if not material.has_meta(PAINT_META):
		material.set_meta(PAINT_META, CardboardPaint.paint_texture(_texture(art, surface)))
	return material.get_meta(PAINT_META) as Texture2D


## The drawing on top of a surface: the biggest one of its bone and side, or itself if it is art.
static func _art_surface(source: Mesh, surface: int) -> int:
	if CardboardPaint.is_art(source.surface_get_material(surface)):
		return surface
	var bone: int = source.surface_get_arrays(surface)[Mesh.ARRAY_BONES][0]
	var found := surface
	var biggest := 0.0
	for i: int in source.get_surface_count():
		if _side(source, i) != _side(source, surface):
			continue
		var arrays := source.surface_get_arrays(i)
		if not CardboardPaint.is_art(source.surface_get_material(i)):
			continue
		if arrays[Mesh.ARRAY_BONES][0] != bone:
			continue
		var card: Dictionary = CardboardPaint.card_area(
			arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_TEX_UV]
		)
		if card.area.get_area() > biggest:
			biggest = card.area.get_area()
			found = i
	return found
