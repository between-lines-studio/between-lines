@tool
class_name OfficeMapObstacles
extends RefCounted

## What the floor directory's focus tag, its leader and the NEXT UP flags must not cover
## (level_map.md, "Focus tag placement"), in canvas px: floor discs and leaves as Vector3 circles
## (centre x, y, radius), chapter tags and the START plate as Rect2s, and twigs, connectors and
## bark stubs as polylines a leader may not cross. The map builds it once per layout (states,
## text size, overview), not on every glide or pan frame. Each shape remembers its node, so a
## label can skip its own without copying the list.

var shapes: Array = []
var owners: Array[Control] = []
var lines: Array[PackedVector2Array] = []


func is_empty() -> bool:
	return shapes.is_empty()


func clear() -> void:
	shapes.clear()
	owners.clear()
	lines.clear()


## zoom: the zoom the view settles at (1, or the overview zoom), so node sizes in screen px
## become canvas px. chapter_sizes: each chapter tag pill's size in screen px.
func build(
	floors: Dictionary[int, OfficeFloorNode],
	requests: Dictionary[Vector2i, OfficeFloorNode],
	hub: OfficeMapHub,
	chapter_sizes: Dictionary[int, Vector2],
	overview: bool,
	large_text: bool,
	zoom: float
) -> void:
	clear()
	for link: Vector3i in OfficeMapLayout.connectors():
		lines.append(OfficeMapLayout.link_points(link))
	if not overview:
		_add_bark_stubs()
	for floor_number: int in floors:
		var centre := OfficeMapLayout.floor_position(floor_number)
		_add(
			Vector3(centre.x, centre.y, floors[floor_number].disc_reach() / zoom),
			floors[floor_number]
		)
	if not overview:
		for target: Vector2i in requests:
			var centre := OfficeMapLayout.request_position(target.x, target.y, large_text)
			_add(
				Vector3(centre.x, centre.y, requests[target].disc_reach() / zoom), requests[target]
			)
			lines.append(PackedVector2Array([OfficeMapLayout.floor_position(target.x), centre]))
		var plate := hub.plate_rect()
		plate.position -= hub.disc_centre()
		_add(Rect2(plate.position / zoom, plate.size / zoom))
	_add(Vector3(0.0, 0.0, hub.diameter() * 0.5 / zoom))
	for chapter: int in chapter_sizes:
		var pill_size := chapter_sizes[chapter] / zoom
		var centre := OfficeMapLayout.chapter_tag_position(chapter)
		_add(Rect2(centre - pill_size * 0.5, pill_size))


## How much of rect (canvas px) the shapes other than skip's cover.
func area(rect: Rect2, skip: Control) -> float:
	return OfficeMapPlacement.overlap_area(rect, shapes, owners, skip)


## How many shapes other than skip's rect touches.
func count(rect: Rect2, skip: Control) -> int:
	return OfficeMapPlacement.overlap_count(rect, shapes, owners, skip)


## True when a leader from a to b touches a shape other than skip's or crosses a line.
func blocks(leader: PackedVector2Array, skip: Control) -> bool:
	return (
		leader.size() == 2
		and OfficeMapPlacement.segment_blocked(leader[0], leader[1], shapes, owners, skip, lines)
	)


## The bark stubs (shown at 100% only): each as a line a leader may not cross, plus circles
## along it at its tapering half-width so tags and flags keep off the bark too.
func _add_bark_stubs() -> void:
	for stub: Vector3i in OfficeMapLayout.BARK_STUBS:
		var points := OfficeMapLayout.bark_stub_points(stub)
		lines.append(points)
		for share: float in [0.0, 0.5, 1.0]:
			var centre := points[0].lerp(points[1], share)
			var half_width := (
				lerpf(
					OfficeMapLayout.BARK_STUB_BASE_WIDTH, OfficeMapLayout.BARK_STUB_TIP_WIDTH, share
				)
				* 0.5
			)
			_add(Vector3(centre.x, centre.y, half_width))


func _add(shape: Variant, owner_node: Control = null) -> void:
	shapes.append(shape)
	owners.append(owner_node)
