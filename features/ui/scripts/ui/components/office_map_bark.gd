class_name OfficeMapBark
extends RefCounted

## The floor directory's decoration, drawn by OfficeFloorMap at the start of its _draw()
## (docs/ux/level_map.md, "Trunk", "Boughs", "Bark stubs" and "Board background"): the ledger
## sheet and chapter washes, then the tapering trunk band, the boughs under the branch links and
## the ten bark stubs. All of it is in canvas space, so it pans and zooms with the tree, and none
## of it is focusable, announced or animated. Colours are OfficeFloorMap's named constants.

## Ledger rules every this many canvas px (y 0 runs through START); overview keeps every third.
const RULE_STEP := 48.0
const OVERVIEW_RULE_EVERY := 3
## The two washed chapters: [floors along the capsule, outer radius, inner radius] in canvas px.
const WASHES: Array[Array] = [
	[[9, 10, 11, 12, 13], 72.0, 56.0],
	[[18, 19, 20, 21, 22, 23, 24], 120.0, 96.0],
]


## The washes behind CH2 and CH4, then the 1 px ledger rules across the visible board.
static func draw_background(map: OfficeFloorMap, overview: bool) -> void:
	var zoom := map.view_scale()
	for wash: Array in WASHES:
		var points := PackedVector2Array()
		for floor_number: int in wash[0]:
			points.append(map.to_screen(OfficeMapLayout.floor_position(floor_number)))
		_draw_capsule(map, points, wash[1] * zoom, OfficeFloorMap.WASH_OUTER)
		_draw_capsule(map, points, wash[2] * zoom, OfficeFloorMap.WASH_INNER)
	var step := RULE_STEP * (OVERVIEW_RULE_EVERY if overview else 1)
	var half_height := map.size.y * 0.5 / zoom
	var first := ceili((map.camera().y - half_height) / step)
	var last := floori((map.camera().y + half_height) / step)
	for row: int in range(first, last + 1):
		# A primitive 1 px line on a pixel centre stays crisp at every zoom.
		var y := floorf(map.to_screen(Vector2(0.0, row * step)).y) + 0.5
		map.draw_line(Vector2(0.0, y), Vector2(map.size.x, y), OfficeFloorMap.LEDGER_RULE, -1.0)


## The trunk band (26 px at START to 14 px at Floor 30), the boughs (16 px at the fork to 8 px
## at the tip) and, at 100% only, the bark stubs (9 px to a 4 px round tip). width_scale is the
## map's overview line scale.
static func draw_tree(map: OfficeFloorMap, width_scale: float, overview: bool) -> void:
	var color := OfficeFloorMap.TRUNK_COLOR
	var trunk := OfficeMapLayout.TRUNK
	for index: int in range(1, trunk.size()):
		var link := Vector3i(trunk[index - 1], trunk[index], 0)
		var widths := PackedFloat32Array()
		for step: int in OfficeMapLayout.LINK_SEGMENTS + 1:
			var t := float(step) / OfficeMapLayout.LINK_SEGMENTS
			widths.append(OfficeMapLayout.trunk_width(index, t) * width_scale)
		_draw_band(map, _to_screen(map, OfficeMapLayout.link_points(link)), widths, color)
	for index: int in trunk.size():
		var width := OfficeMapLayout.trunk_width(maxi(index, 1), 0.0 if index == 0 else 1.0)
		var point := OfficeMapLayout.target_position(Vector2i(trunk[index], 0), false)
		map.draw_circle(map.to_screen(point), width * width_scale * 0.5, color, true, -1.0, true)
	for branch: Array in OfficeMapLayout.BRANCHES:
		for index: int in range(1, branch.size()):
			var link := Vector3i(branch[index - 1], branch[index], 1)
			var widths := PackedFloat32Array()
			for step: int in OfficeMapLayout.LINK_SEGMENTS + 1:
				var t := float(step) / OfficeMapLayout.LINK_SEGMENTS
				widths.append(OfficeMapLayout.bough_width(link, t) * width_scale)
			_draw_band(map, _to_screen(map, OfficeMapLayout.link_points(link)), widths, color)
			var tip := map.to_screen(OfficeMapLayout.floor_position(link.y))
			var radius := OfficeMapLayout.bough_width(link, 1.0) * width_scale * 0.5
			map.draw_circle(tip, radius, color, true, -1.0, true)
	if overview:
		return
	for stub: Vector3i in OfficeMapLayout.BARK_STUBS:
		var points := _to_screen(map, OfficeMapLayout.bark_stub_points(stub))
		var widths := PackedFloat32Array(
			[OfficeMapLayout.BARK_STUB_BASE_WIDTH, OfficeMapLayout.BARK_STUB_TIP_WIDTH]
		)
		_draw_band(map, points, widths, color)
		map.draw_circle(points[1], widths[1] * 0.5, color, true, -1.0, true)


static func _to_screen(map: OfficeFloorMap, points: PackedVector2Array) -> PackedVector2Array:
	var screen := PackedVector2Array()
	for point: Vector2 in points:
		screen.append(map.to_screen(point))
	return screen


## A filled band along points (screen px), widths[i] wide at points[i], offset along each
## sample's normal. Two triangles per segment never fail to triangulate on a bend; a 1 px
## antialiased line along each edge softens it.
static func _draw_band(
	item: CanvasItem, points: PackedVector2Array, widths: PackedFloat32Array, color: Color
) -> void:
	var count := points.size()
	if count < 2:
		return
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for index: int in count:
		var ahead := points[mini(index + 1, count - 1)]
		var behind := points[maxi(index - 1, 0)]
		var normal := (ahead - behind).orthogonal().normalized() * widths[index] * 0.5
		left.append(points[index] + normal)
		right.append(points[index] - normal)
	var indices := PackedInt32Array()
	for index: int in count - 1:
		indices.append_array(
			[index, index + 1, count + index, index + 1, count + index + 1, count + index]
		)
	var vertices := left.duplicate()
	vertices.append_array(right)
	RenderingServer.canvas_item_add_triangle_array(
		item.get_canvas_item(), indices, vertices, PackedColorArray([color])
	)
	item.draw_polyline(left, color, 1.0, true)
	item.draw_polyline(right, color, 1.0, true)


## A round-capped capsule of radius (screen px) through points in order.
static func _draw_capsule(
	item: CanvasItem, points: PackedVector2Array, radius: float, color: Color
) -> void:
	item.draw_polyline(points, color, radius * 2.0)
	for point: Vector2 in points:
		item.draw_circle(point, radius, color, true, -1.0, true)
