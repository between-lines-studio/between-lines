class_name CardboardPaint
extends RefCounted

## Finds the colours for the sides of the paper-doll characters: whatever is drawn just inside the
## ink outline, so a sleeve's side is sleeve-coloured and hair wraps round the head.

const INK := Color("4a2a14")
const INK_RANGE := 0.05
## How alike the pixels around a fill pixel must be, so blends along the ink are left out.
const SAME_RANGE := 0.12
const PAINT_SIZE := 48
## How far the side's lighting leans to the front and back; more looks rounder.
const ROUNDING := 0.8

## Keyed by mesh path: once its mesh is swapped, the .glb can unload and load again.
static var _painted_by_path: Dictionary[String, ArrayMesh] = {}


static func paint_texture(texture: Texture2D) -> Texture2D:
	var paint := _paint_image(texture)
	return ImageTexture.create_from_image(paint) if paint != null else null


## A small copy of a drawing with its fill colours spread over the ink and the empty space.
static func _paint_image(texture: Texture2D) -> Image:
	var drawing := _readable(texture)
	if drawing == null:
		return null
	var longest := maxi(drawing.get_width(), drawing.get_height())
	var size := Vector2i((Vector2(drawing.get_size()) * PAINT_SIZE / longest).ceil())
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var frontier: Array[Vector2i] = []
	var done := {}
	for y: int in image.get_height():
		for x: int in image.get_width():
			var spot := (Vector2(x, y) + Vector2(0.5, 0.5)) / Vector2(size)
			var pixel := Vector2i(spot * Vector2(drawing.get_size()))
			if _is_fill(drawing, pixel):
				image.set_pixel(x, y, Color(drawing.get_pixelv(pixel), 1.0))
				frontier.append(Vector2i(x, y))
				done[Vector2i(x, y)] = true
	var next := 0
	while next < frontier.size():
		var from := frontier[next]
		next += 1
		for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var to := from + offset
			if done.has(to) or not Rect2i(Vector2i.ZERO, image.get_size()).has_point(to):
				continue
			done[to] = true
			image.set_pixelv(to, image.get_pixelv(from))
			frontier.append(to)
	return image


## A copy of a character modelled thick in its .glb with the "_edge" surface painted to match the
## drawings of the same bone. Returns the mesh itself if it has no such surface.
static func painted(source: ArrayMesh) -> ArrayMesh:
	if _painted_by_path.has(source.resource_path):
		return _painted_by_path[source.resource_path]
	var drawings := _drawings_by_bone(source)
	var result := ArrayMesh.new()
	var has_edge := false
	for i: int in source.get_surface_count():
		var arrays := source.surface_get_arrays(i)
		var material := source.surface_get_material(i)
		if (
			material != null
			and material.resource_name.ends_with("_edge")
			and not drawings.is_empty()
		):
			has_edge = true
			_paint_edge(arrays, drawings)
			var painted_material := material.duplicate() as BaseMaterial3D
			painted_material.albedo_texture = null
			painted_material.vertex_color_use_as_albedo = true
			painted_material.vertex_color_is_srgb = true
			material = painted_material
		var flags := source.surface_get_format(i) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		result.add_surface_from_arrays(source.surface_get_primitive_type(i), arrays, [], {}, flags)
		result.surface_set_name(i, source.surface_get_name(i))
		result.surface_set_material(i, material)
	if not has_edge:
		return source
	if not source.resource_path.is_empty():
		_painted_by_path[source.resource_path] = result
	return result


static func _paint_edge(arrays: Array, drawings: Dictionary) -> void:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var bones_each := bones.size() / vertices.size()
	var middles := {}
	for v: int in vertices.size():
		var bone := bones[v * bones_each]
		var z := vertices[v].z
		var span: Vector2 = middles.get(bone, Vector2(z, z))
		middles[bone] = Vector2(minf(span.x, z), maxf(span.y, z))
	var colours := PackedColorArray()
	colours.resize(vertices.size())
	for v: int in vertices.size():
		var bone := bones[v * bones_each]
		var span: Vector2 = middles[bone]
		var depth := inverse_lerp(span.x, span.y, vertices[v].z) * 2.0 - 1.0
		var outward := Vector2(normals[v].x, normals[v].y).normalized()
		var side := 1 if depth >= 0.0 else -1
		var at := Vector2(vertices[v].x, vertices[v].y)
		colours[v] = _colour_at(drawings.get(Vector2i(bone, side), []), at)
		if outward != Vector2.ZERO:
			normals[v] = Vector3(outward.x, outward.y, depth * ROUNDING).normalized()
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_NORMAL] = normals


static func _colour_at(drawings: Array, at: Vector2) -> Color:
	if drawings.is_empty():
		return INK
	# Details drawn over a part, like a tie, come first and only colour what lies on them.
	for drawing: Dictionary in drawings:
		var area: Rect2 = drawing.area
		if area.grow(0.002).has_point(at) or drawing == drawings.back():
			var part := (at - area.position) / area.size
			part = Vector2(1.0 - part.x if drawing.mirrored else part.x, 1.0 - part.y)
			var image: Image = drawing.image
			var last := Vector2(image.get_size() - Vector2i.ONE)
			return image.get_pixelv(Vector2i((part * last).round().clamp(Vector2.ZERO, last)))
	return INK


## The art surfaces of each bone and side (1 front, -1 back), smallest first: details go on top.
static func _drawings_by_bone(source: ArrayMesh) -> Dictionary:
	var drawings := {}
	for i: int in source.get_surface_count():
		var material := source.surface_get_material(i) as BaseMaterial3D
		if material == null or not is_art(material):
			continue
		var image := _paint_image(material.albedo_texture)
		var arrays := source.surface_get_arrays(i)
		if image == null or arrays[Mesh.ARRAY_BONES] == null:
			continue
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var key := Vector2i(
			arrays[Mesh.ARRAY_BONES][0], 1 if "_front" in material.resource_name else -1
		)
		var card := card_area(vertices, arrays[Mesh.ARRAY_TEX_UV])
		card.image = image
		if not drawings.has(key):
			drawings[key] = []
		drawings[key].append(card)
	for key: Vector2i in drawings:
		drawings[key].sort_custom(
			func(a: Dictionary, b: Dictionary) -> bool: return a.area.get_area() < b.area.get_area()
		)
	return drawings


## Where a whole drawing lies on the card, worked out from how its vertices are mapped.
static func card_area(vertices: PackedVector3Array, uvs: PackedVector2Array) -> Dictionary:
	var left := 0
	var right := 0
	var low := 0
	var high := 0
	for v: int in vertices.size():
		left = v if vertices[v].x < vertices[left].x else left
		right = v if vertices[v].x > vertices[right].x else right
		low = v if vertices[v].y < vertices[low].y else low
		high = v if vertices[v].y > vertices[high].y else high
	var u_per_x := (uvs[right].x - uvs[left].x) / (vertices[right].x - vertices[left].x)
	var v_per_y := (uvs[high].y - uvs[low].y) / (vertices[high].y - vertices[low].y)
	var x_at_0 := vertices[left].x - uvs[left].x / u_per_x
	var x_at_1 := x_at_0 + 1.0 / u_per_x
	var y_at_0 := vertices[low].y - uvs[low].y / v_per_y
	var y_at_1 := y_at_0 + 1.0 / v_per_y
	var corner := Vector2(minf(x_at_0, x_at_1), minf(y_at_0, y_at_1))
	var size := Vector2(absf(x_at_1 - x_at_0), absf(y_at_1 - y_at_0))
	return {"area": Rect2(corner, size), "mirrored": u_per_x < 0.0}


## Drawings are named mat_<who>_<part>_art_front or mat_<who>_<part>_front_art.
static func is_art(material: Material) -> bool:
	return "_art_" in material.resource_name or material.resource_name.ends_with("_art")


## Whether a pixel is plain fill colour: not empty, not ink and not a blend at an outline.
static func _is_fill(image: Image, at: Vector2i) -> bool:
	var pixel := image.get_pixelv(at)
	if pixel.a < 0.9 or _difference(pixel, INK) < INK_RANGE:
		return false
	for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var beside := at + offset * 2
		if not Rect2i(Vector2i.ZERO, image.get_size()).has_point(beside):
			return false
		if _difference(image.get_pixelv(beside), pixel) > SAME_RANGE:
			return false
	return true


static func _difference(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


static func _readable(texture: Texture2D) -> Image:
	var image := texture.get_image() if texture != null else null
	if image == null or image.is_empty():
		return null
	image = image.duplicate()
	if image.is_compressed() and image.decompress() != OK:
		return null
	image.clear_mipmaps()
	return image
