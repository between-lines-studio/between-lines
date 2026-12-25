class_name OfficeMapPlacement
extends RefCounted

## Geometry for placing the floor directory's focus tag and NEXT UP flag (level_map.md,
## "Focus tag placement"): the slides along a side, the push into the safe area, and how much a
## label overlaps the map's obstacles (Vector3 circles and Rect2s, in canvas px).


static func pushed_inside(rect: Rect2, area: Rect2) -> Rect2:
	var top_left := rect.position.clamp(area.position, (area.end - rect.size).max(area.position))
	return Rect2(top_left, rect.size)


## A label on one side: centred on the node, then slid half its length towards the away side,
## then the other way, then a full length each way. It stays on that side but can clear a
## neighbouring leaf. Labels on a diagonal (a request's ray) don't slide.
static func slides(rect: Rect2, direction: Vector2, away: Vector2) -> Array[Rect2]:
	var shift := Vector2.ZERO
	if absf(direction.x) <= 0.35:
		shift.x = rect.size.x * 0.5 * (-1.0 if away.x < 0.0 else 1.0)
	elif absf(direction.y) <= 0.35:
		shift.y = rect.size.y * 0.5 * (1.0 if away.y > 0.0 else -1.0)
	if shift == Vector2.ZERO or absf(direction.x) <= 0.35 and absf(direction.y) <= 0.35:
		return [rect]
	var result: Array[Rect2] = [rect]
	for factor: float in [1.0, -1.0, 2.0, -2.0]:
		result.append(Rect2(rect.position + shift * factor, rect.size))
	return result


## The area rect shares with the obstacles: exact zero when it touches none; a circle counts
## by its bounding square once touched, enough to rank the sides.
## owners (one per obstacle) and skip leave out the label's own node and its leaves' owner.
static func overlap_area(
	rect: Rect2, obstacles: Array, owners: Array[Control] = [], skip: Control = null
) -> float:
	var total := 0.0
	for index: int in obstacles.size():
		if skip != null and owners[index] == skip:
			continue
		var shape: Variant = obstacles[index]
		if shape is Rect2:
			total += rect.intersection(shape as Rect2).get_area()
			continue
		var circle: Vector3 = shape
		var centre := Vector2(circle.x, circle.y)
		var nearest := centre.clamp(rect.position, rect.end)
		if nearest.distance_to(centre) < circle.z:
			var square := Rect2(centre - Vector2.ONE * circle.z, Vector2.ONE * circle.z * 2.0)
			total += maxf(1.0, rect.intersection(square).get_area())
	return total


static func overlap_count(
	rect: Rect2, obstacles: Array, owners: Array[Control], skip: Control
) -> int:
	var count := 0
	for index: int in obstacles.size():
		if owners[index] != skip and overlap_area(rect, [obstacles[index]]) > 0.0:
			count += 1
	return count


## A leader to the nearest point of tag_rect when that point is more than reach from the rim
## (radius rim around centre); it starts at radius start (the focus ring's outer edge). Empty
## when the tag sits close enough.
static func leader(
	centre: Vector2, rim: float, start: float, tag_rect: Rect2, reach: float
) -> PackedVector2Array:
	var nearest := centre.clamp(tag_rect.position, tag_rect.end)
	if nearest.distance_to(centre) - rim <= reach:
		return PackedVector2Array()
	return PackedVector2Array([centre + centre.direction_to(nearest) * start, nearest])


## True when the segment a-b touches a circle (Vector3) or rect obstacle other than skip's, or
## crosses any of lines (twigs and connectors as polylines).
static func segment_blocked(
	a: Vector2,
	b: Vector2,
	obstacles: Array,
	owners: Array[Control],
	skip: Control,
	lines: Array[PackedVector2Array]
) -> bool:
	for index: int in obstacles.size():
		if owners[index] == skip:
			continue
		var shape: Variant = obstacles[index]
		if shape is Rect2:
			var box := shape as Rect2
			if box.has_point(a) or box.has_point(b) or _segment_hits_rect(a, b, box):
				return true
			continue
		var circle: Vector3 = shape
		var centre := Vector2(circle.x, circle.y)
		if Geometry2D.get_closest_point_to_segment(centre, a, b).distance_to(centre) < circle.z:
			return true
	for line: PackedVector2Array in lines:
		for point: int in line.size() - 1:
			if Geometry2D.segment_intersects_segment(a, b, line[point], line[point + 1]) != null:
				return true
	return false


static func _segment_hits_rect(a: Vector2, b: Vector2, box: Rect2) -> bool:
	var corners := [box.position, Vector2(box.end.x, box.position.y), box.end]
	corners.append(Vector2(box.position.x, box.end.y))
	for side: int in 4:
		var from: Vector2 = corners[side]
		var to: Vector2 = corners[(side + 1) % 4]
		if Geometry2D.segment_intersects_segment(a, b, from, to) != null:
			return true
	return false


## How much of rect lies outside safe or on a reserved rect (the toolbar and KEY card).
static func unsafe_area(rect: Rect2, safe: Rect2, reserved: Array[Rect2]) -> float:
	var total := rect.get_area() - safe.intersection(rect).get_area()
	for other: Rect2 in reserved:
		total += rect.intersection(other).get_area()
	return total
