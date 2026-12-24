class_name OfficeMapLayout
extends RefCounted

## The floor directory's geometry and focus graph (docs/ux/level_map.md, "The tree" and "Focus
## graph"), as pure functions so they can be tested without a scene. The tree climbs from the
## START marker at canvas (0, 0); x runs right and y down (Godot), so floors sit at negative y.
## Chapter 1 and each chapter's first floor form the trunk at x 0; the rest of a chapter is a
## dead-end branch that ends in a tip.
##
## A focus target is a Vector2i: x is the floor number (0 for START) and y is the request (0 for
## the floor node itself, 1-4 for C1-C4). NONE means "nothing": focus stays.

## Each floor's centre on the canvas, floor 1 first, from the spec's layout table.
const FLOOR_CENTRES: Array[Vector2] = [
	Vector2(-70, -200),
	Vector2(70, -350),
	Vector2(-70, -500),
	Vector2(70, -650),
	Vector2(-70, -800),
	Vector2(70, -950),
	Vector2(-70, -1100),
	Vector2(70, -1250),
	Vector2(50, -1440),
	Vector2(-100, -1494),
	Vector2(-240, -1572),
	Vector2(-366, -1670),
	Vector2(-475, -1787),
	Vector2(-50, -1680),
	Vector2(98, -1739),
	Vector2(234, -1824),
	Vector2(352, -1931),
	Vector2(50, -2040),
	Vector2(-102, -2089),
	Vector2(-247, -2157),
	Vector2(-382, -2241),
	Vector2(-507, -2342),
	Vector2(-618, -2457),
	Vector2(-714, -2585),
	Vector2(70, -2280),
	Vector2(-40, -2440),
	Vector2(147, -2525),
	Vector2(0, -2640),
	Vector2(-50, -2790),
	Vector2(0, -2940),
]
## Each floor's leaf direction in whole screen degrees (0 right, 90 down), floor 1 first: the
## middle of its C1-C4 fan. The focus tag and the NEXT UP flag go on the opposite side.
const LEAF_DIRECTIONS: Array[int] = [
	180,
	0,
	180,
	0,
	180,
	0,
	180,
	0,
	0,
	115,
	140,
	150,
	320,
	180,
	65,
	40,
	225,
	0,
	110,
	135,
	145,
	150,
	155,
	325,
	0,
	180,
	70,
	0,
	180,
	260,
]
## The trunk, bottom to top, START (0) first. Its links follow link_points' smooth curve.
const TRUNK: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 14, 18, 25, 26, 28, 29, 30]
## The dead-end branches, each from its trunk floor to its tip. Their links are curves.
const BRANCHES: Array[Array] = [
	[9, 10, 11, 12, 13], [14, 15, 16, 17], [18, 19, 20, 21, 22, 23, 24], [26, 27]
]
## The chapter tags' centres, chapter 1 first.
const CHAPTER_TAGS: Array[Vector2] = [
	Vector2(110, -80),
	Vector2(-557, -1875),
	Vector2(442, -2012),
	Vector2(-786, -2681),
	Vector2(-50, -2280),
	Vector2(251, -2585),
	Vector2(-130, -2640),
]
## The canvas with its 40 px margin.
const CANVAS := Rect2(-913.0, -3090.0, 1480.0, 3230.0)
const REQUEST_COUNT := 4
const REQUESTS_IN_ORDER_TEXT := "Requests run in order. Go to floor starts at C1."
const FAN_RADIUS := 78.0
const LARGE_TEXT_FAN_RADIUS := 86.0
## Leaf angles about the leaf direction, C1 (most counter-clockwise) first.
const FAN_OFFSETS: Array[int] = [-48, -16, 16, 48]
## A branch link's control point: the chord's midpoint pushed up by this share of the chord.
const CURVE_LIFT := 0.10
## Samples per link: every link_points curve has LINK_SEGMENTS + 1 points.
const LINK_SEGMENTS := 24
## The trunk's Catmull-Rom tangents at half the usual 0.5, so its bends stay gentle.
const TRUNK_TENSION := 0.25
## The trunk band's width in px at START and at Floor 30; it narrows linearly by link.
const TRUNK_BASE_WIDTH := 26.0
const TRUNK_CROWN_WIDTH := 14.0
## A bough's width in px at its fork floor and at its tip.
const BOUGH_FORK_WIDTH := 16.0
const BOUGH_TIP_WIDTH := 8.0
## The ten bark stubs as Vector3i(trunk link from, to, angle in screen degrees). Each leaves its
## link's midpoint sample; none points at a dead-end gap.
const BARK_STUBS: Array[Vector3i] = [
	Vector3i(1, 2, -135),
	Vector3i(2, 3, -45),
	Vector3i(3, 4, -135),
	Vector3i(4, 5, -45),
	Vector3i(5, 6, -135),
	Vector3i(6, 7, -45),
	Vector3i(7, 8, -135),
	Vector3i(9, 14, -45),
	Vector3i(14, 18, -135),
	Vector3i(26, 28, -135),
]
## A bark stub's length from the trunk's centre line, and its width at the base and the tip.
const BARK_STUB_LENGTH := 30.0
const BARK_STUB_BASE_WIDTH := 9.0
const BARK_STUB_TIP_WIDTH := 4.0
const OVERVIEW_SCALE := 0.35
const LARGE_TEXT_OVERVIEW_SCALE := 0.38
## The overview is centred on this x and pans vertically only.
const OVERVIEW_CENTRE_X := -172.0

const START := Vector2i(0, 0)
const NONE := Vector2i(-1, -1)

## Screen angles of the four arrows (Right 0, Down 90, Left 180, Up -90).
const ARROW_RIGHT := 0
const ARROW_DOWN := 90
const ARROW_LEFT := 180
const ARROW_UP := -90
## The arrows in the focus table's column order.
const TABLE_ARROWS: Array[int] = [ARROW_UP, ARROW_DOWN, ARROW_LEFT, ARROW_RIGHT]

## In FOCUS_TABLE: no move, and the floor's first leaf (C1). 0 is START.
const TO_NONE := -1
const TO_C1 := -2
## The arrow-to-target table (docs/ux/level_map.md, "Arrow-to-target table"): for each floor,
## Up, Down, Left, Right.
const FOCUS_TABLE: Dictionary[int, Array] = {
	1: [2, 0, TO_C1, TO_NONE],
	2: [3, 1, TO_NONE, TO_C1],
	3: [4, 2, TO_C1, TO_NONE],
	4: [5, 3, TO_NONE, TO_C1],
	5: [6, 4, TO_C1, TO_NONE],
	6: [7, 5, TO_NONE, TO_C1],
	7: [8, 6, TO_C1, TO_NONE],
	8: [9, 7, TO_NONE, TO_C1],
	9: [14, 8, 10, TO_C1],
	10: [TO_NONE, TO_C1, 11, 9],
	11: [12, TO_NONE, TO_C1, 10],
	12: [13, TO_NONE, TO_C1, 11],
	13: [TO_C1, TO_NONE, TO_NONE, 12],
	14: [18, 9, TO_C1, 15],
	15: [TO_NONE, TO_C1, 14, 16],
	16: [17, TO_NONE, 15, TO_C1],
	17: [TO_C1, TO_NONE, 16, TO_NONE],
	18: [25, 14, 19, TO_C1],
	19: [TO_NONE, TO_C1, 20, 18],
	20: [TO_NONE, TO_C1, 21, 19],
	21: [22, TO_NONE, TO_C1, 20],
	22: [23, TO_NONE, TO_C1, 21],
	23: [24, TO_NONE, TO_C1, 22],
	24: [TO_NONE, 23, TO_NONE, TO_C1],
	25: [26, 18, TO_NONE, TO_C1],
	26: [28, 25, TO_C1, 27],
	27: [TO_NONE, TO_C1, 26, TO_NONE],
	28: [29, 26, TO_NONE, TO_C1],
	29: [30, 28, TO_C1, TO_NONE],
	30: [TO_C1, 29, TO_NONE, TO_NONE],
}


static func floor_position(floor_number: int) -> Vector2:
	return FLOOR_CENTRES[floor_number - 1]


## A target's centre: START, a floor, or one of its leaves.
static func target_position(target: Vector2i, large_text: bool) -> Vector2:
	if target == START:
		return Vector2.ZERO
	if target.y > 0:
		return request_position(target.x, target.y, large_text)
	return floor_position(target.x)


static func leaf_direction(floor_number: int) -> int:
	return LEAF_DIRECTIONS[floor_number - 1]


## The angle from the floor to request index (1-4), in whole degrees.
static func request_angle(floor_number: int, index: int) -> int:
	return leaf_direction(floor_number) + FAN_OFFSETS[index - 1]


static func request_position(floor_number: int, index: int, large_text: bool) -> Vector2:
	var radius := LARGE_TEXT_FAN_RADIUS if large_text else FAN_RADIUS
	var direction := Vector2.from_angle(deg_to_rad(request_angle(floor_number, index)))
	return floor_position(floor_number) + direction * radius


## The unit vector away from the floor's leaves, where its focus tag and NEXT UP flag go.
static func other_side_direction(floor_number: int) -> Vector2:
	return Vector2.from_angle(deg_to_rad(leaf_direction(floor_number) + 180))


static func chapter_tag_position(chapter: int) -> Vector2:
	return CHAPTER_TAGS[chapter - 1]


## The chapter's last floor: 8, 13, 17, 24, 25, 27 and 30.
static func is_chapter_end(floor_number: int) -> bool:
	return (
		FloorDirectory.is_valid(floor_number)
		and (
			floor_number
			== FloorDirectory.chapter_last_floor(FloorDirectory.chapter_for(floor_number))
		)
	)


## A branch's last floor (13, 17, 24, 27): a chapter end that is not on the trunk.
static func is_branch_tip(floor_number: int) -> bool:
	return is_chapter_end(floor_number) and not TRUNK.has(floor_number)


## Where the player goes on after a branch tip: the next chapter's first floor, back on the
## trunk. 0 for any other floor.
static func trunk_return_floor(floor_number: int) -> int:
	if not is_branch_tip(floor_number):
		return 0
	return FloorDirectory.chapter_first_floor(FloorDirectory.chapter_for(floor_number) + 1)


## Every drawn connector as Vector3i(from, to, curved): from is a floor or 0 for START. There
## is none from a branch tip, so 13-14, 17-18, 24-25 and 27-28 are never joined.
static func connectors() -> Array[Vector3i]:
	var links: Array[Vector3i] = []
	for index: int in range(1, TRUNK.size()):
		links.append(Vector3i(TRUNK[index - 1], TRUNK[index], 0))
	for branch: Array in BRANCHES:
		for index: int in range(1, branch.size()):
			links.append(Vector3i(branch[index - 1], branch[index], 1))
	return links


## A branch link's control point: the chord's midpoint pushed up by 10% of the chord.
static func curve_control(start: Vector2, end: Vector2) -> Vector2:
	return (start + end) * 0.5 + Vector2(0.0, -CURVE_LIFT * start.distance_to(end))


## Evenly spaced points along a connector from start to end, both ends included; a straight
## link is a curve whose control point is its midpoint.
static func connector_points(
	start: Vector2, end: Vector2, curved: bool, segments: int = 24
) -> PackedVector2Array:
	var points := PackedVector2Array()
	var control := curve_control(start, end) if curved else (start + end) * 0.5
	for step: int in segments + 1:
		var t := float(step) / segments
		points.append(start.lerp(control, t).lerp(control.lerp(end, t), t))
	return points


## The points of a connector link Vector3i(from, to, curved), LINK_SEGMENTS + 1 of them, both
## ends included. A trunk link P1-P2 (P0 before it, P3 after) is a cubic Bezier with tangents
## TRUNK_TENSION x (P2 - P0) and (P3 - P1); START-1 leaves START and 29-30 reaches Floor 30
## vertically. A branch link is the quadratic of connector_points. This is the only source for
## the trunk band, the connectors, the obstacles and the focus departures.
static func link_points(link: Vector3i) -> PackedVector2Array:
	var from := _point_of(link.x)
	var to := _point_of(link.y)
	var index := TRUNK.find(link.y)
	if link.z == 1 or index < 1 or TRUNK[index - 1] != link.x:
		return connector_points(from, to, true, LINK_SEGMENTS)
	var rise := Vector2(0.0, (to.y - from.y) / 3.0)
	var control_from := from + rise
	if index >= 2:
		control_from = from + TRUNK_TENSION * (to - _point_of(TRUNK[index - 2])) / 3.0
	var control_to := to - rise
	if index + 1 < TRUNK.size():
		control_to = to - TRUNK_TENSION * (_point_of(TRUNK[index + 1]) - from) / 3.0
	var points := PackedVector2Array()
	for step: int in LINK_SEGMENTS + 1:
		var t := float(step) / LINK_SEGMENTS
		var u := 1.0 - t
		points.append(
			(
				from * (u * u * u)
				+ control_from * (3.0 * u * u * t)
				+ control_to * (3.0 * u * t * t)
				+ to * (t * t * t)
			)
		)
	return points


## The trunk band's width in px at share t (0-1) along trunk link index (1 is START-1).
static func trunk_width(index: int, t: float) -> float:
	var links := TRUNK.size() - 1
	var share := (index - 1 + clampf(t, 0.0, 1.0)) / links
	return lerpf(TRUNK_BASE_WIDTH, TRUNK_CROWN_WIDTH, share)


## A bough's width in px at share t (0-1) along branch link Vector3i(from, to, 1): 16 px at the
## fork floor down to 8 px at the tip, linearly by link.
static func bough_width(link: Vector3i, t: float) -> float:
	for branch: Array in BRANCHES:
		var index := branch.find(link.y)
		if index >= 1 and branch[index - 1] == link.x:
			var share := (index - 1 + clampf(t, 0.0, 1.0)) / (branch.size() - 1)
			return lerpf(BOUGH_FORK_WIDTH, BOUGH_TIP_WIDTH, share)
	return BOUGH_TIP_WIDTH


## A bark stub's centre line [base, tip] in canvas px: from its link's midpoint sample,
## BARK_STUB_LENGTH long at its angle.
static func bark_stub_points(stub: Vector3i) -> PackedVector2Array:
	var base := link_points(Vector3i(stub.x, stub.y, 0))[roundi(LINK_SEGMENTS * 0.5)]
	var tip := base + Vector2.from_angle(deg_to_rad(stub.z)) * BARK_STUB_LENGTH
	return PackedVector2Array([base, tip])


## A trunk entry's canvas point: START (0) or a floor's centre.
static func _point_of(trunk_entry: int) -> Vector2:
	return Vector2.ZERO if trunk_entry == 0 else floor_position(trunk_entry)


## d = wrap(degrees) into (-180, 180], in whole degrees.
static func wrap_degrees(degrees: int) -> int:
	var wrapped := posmod(degrees + 180, 360) - 180
	return 180 if wrapped == -180 else wrapped


## The target an arrow at screen angle alpha moves focus to from target, or NONE. In the
## overview there are no leaves, so arrows that lead to C1 do nothing.
static func neighbour(from: Vector2i, alpha: int, overview: bool = false) -> Vector2i:
	if from == START:
		return Vector2i(1, 0) if alpha == ARROW_UP else NONE
	if not FloorDirectory.is_valid(from.x):
		return NONE
	if from.y > 0:
		return _leaf_neighbour(from, alpha)
	var column := TABLE_ARROWS.find(alpha)
	if column < 0:
		return NONE
	var to: int = FOCUS_TABLE[from.x][column]
	if to == TO_NONE:
		return NONE
	if to == TO_C1:
		return NONE if overview else Vector2i(from.x, 1)
	return Vector2i(to, 0)


## On a leaf: the arrow nearest the twig back returns to the floor, the arrow nearest the
## clockwise tangent goes to the next leaf and its opposite to the previous one; the arrow
## along the leaf direction does nothing. At an exact 45 degree tie the tangent takes the
## vertical arrow and the twig (or the outward side) the horizontal one.
static func _leaf_neighbour(from: Vector2i, alpha: int) -> Vector2i:
	var d := wrap_degrees(alpha - leaf_direction(from.x))
	var magnitude := absi(d)
	var vertical := alpha == ARROW_UP or alpha == ARROW_DOWN
	var tangent := magnitude > 45 and magnitude < 135
	if magnitude == 45 or magnitude == 135:
		tangent = vertical
	if tangent:
		var index := from.y + (1 if d > 0 else -1)
		if index < 1 or index > REQUEST_COUNT:
			return NONE
		return Vector2i(from.x, index)
	if magnitude >= 135:
		return Vector2i(from.x, 0)
	return NONE


## The chapter a chapter jump lands on from chapter, wrapping 7 -> 1 and 1 -> 7.
static func chapter_jump(chapter: int, direction: int) -> int:
	var count := FloorDirectory.chapter_count()
	return posmod(chapter - 1 + direction, count) + 1


## Request kind labels for the card's request line: the guide's long kinds shortened.
static func request_label(kind: String) -> String:
	match kind:
		"Main request and Explain":
			return "Main + Explain"
		"Debug, Main request, and Explain":
			return "Debug + Main + Explain"
	return kind


## The description a focused request shows in the card's note line. A combined kind shows its
## first listed kind's description.
static func request_description(kind: String) -> String:
	var first := kind.split(",")[0].split(" and ")[0].strip_edges()
	match first:
		"Guided":
			return "Someone points to where to start. Not to the answer."
		"Act":
			return "Read the request, act, run the code and check."
		"Explain":
			return "After the check, answer a question about what the code did."
		"Debug":
			return "Starts with a wrong result. Find the faulty value."
		"Main request":
			return "The floor's main request."
	return ""


## A request sub-node's accessible description: its description, then how requests run.
static func request_accessible_description(kind: String) -> String:
	return "%s %s" % [request_description(kind), REQUESTS_IN_ORDER_TEXT]


## "End of Chapter 2" for a chapter's last floor.
static func chapter_end_line(floor_number: int) -> String:
	return "End of Chapter %d" % FloorDirectory.chapter_for(floor_number)


## "Next up: Floor 14, back on the trunk. PG DN or CH → goes there." for an approved branch tip
## (13, 17, 24, 27); joypad names the RB button. Empty for any other floor.
static func trunk_return_line(floor_number: int, joypad: bool) -> String:
	var next := trunk_return_floor(floor_number)
	if next == 0:
		return ""
	var how := "RB goes there." if joypad else "PG DN or CH → goes there."
	return "Next up: Floor %d, back on the trunk. %s" % [next, how]


## value inside low..high, or their middle when the view is larger than the canvas.
static func clamp_axis(value: float, low: float, high: float) -> float:
	if low > high:
		return (low + high) * 0.5
	return clampf(value, low, high)


## The opening fit (level_map.md, Wider lift frame, START plate): the focused group merged with
## the START hub's rect (disc and plate) when both fit inside safe together, so opening on
## Floor 1 or 2 keeps the START plate in view above the hint band; otherwise group alone.
static func opening_group(group: Rect2, hub_rect: Rect2, safe: Rect2) -> Rect2:
	var merged := group.merge(hub_rect)
	if merged.size.x <= safe.size.x and merged.size.y <= safe.size.y:
		return merged
	return group
