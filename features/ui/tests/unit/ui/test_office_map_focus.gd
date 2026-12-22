extends GutTest

## The floor directory's arrow-key focus graph (docs/ux/level_map.md, "Arrow-to-target
## table"): a bottom-to-top tree, the trunk walked with Up / Down and each branch entered with
## the arrow nearest its first curve. "-" in the spec (no move) is NONE here.

const UP := OfficeMapLayout.ARROW_UP
const DOWN := OfficeMapLayout.ARROW_DOWN
const LEFT := OfficeMapLayout.ARROW_LEFT
const RIGHT := OfficeMapLayout.ARROW_RIGHT
const START := OfficeMapLayout.START
const NONE := OfficeMapLayout.NONE
## Spec cells: a floor number, START (0), no move or the floor's C1 leaf.
const S := 0
const X := -1
const C1 := -2

## Each row: floor, then Up, Down, Left and Right, copied from the spec's table.
const SPEC_TABLE: Array[Array] = [
	[1, 2, S, C1, X],
	[2, 3, 1, X, C1],
	[3, 4, 2, C1, X],
	[4, 5, 3, X, C1],
	[5, 6, 4, C1, X],
	[6, 7, 5, X, C1],
	[7, 8, 6, C1, X],
	[8, 9, 7, X, C1],
	[9, 14, 8, 10, C1],
	[10, X, C1, 11, 9],
	[11, 12, X, C1, 10],
	[12, 13, X, C1, 11],
	[13, C1, X, X, 12],
	[14, 18, 9, C1, 15],
	[15, X, C1, 14, 16],
	[16, 17, X, 15, C1],
	[17, C1, X, 16, X],
	[18, 25, 14, 19, C1],
	[19, X, C1, 20, 18],
	[20, X, C1, 21, 19],
	[21, 22, X, C1, 20],
	[22, 23, X, C1, 21],
	[23, 24, X, C1, 22],
	[24, X, 23, X, C1],
	[25, 26, 18, X, C1],
	[26, 28, 25, C1, 27],
	[27, X, C1, 26, X],
	[28, 29, 26, X, C1],
	[29, 30, 28, C1, X],
	[30, C1, 29, X, X],
]
const ARROWS: Array[int] = [UP, DOWN, LEFT, RIGHT]


static func _floor(floor_number: int) -> Vector2i:
	return Vector2i(floor_number, 0)


static func _expected(floor_number: int, cell: int) -> Vector2i:
	match cell:
		X:
			return NONE
		C1:
			return Vector2i(floor_number, 1)
		S:
			return START
	return _floor(cell)


func test_every_row_of_the_spec_table() -> void:
	assert_eq(SPEC_TABLE.size(), FloorDirectory.count(), "one row per floor")
	for row: Array in SPEC_TABLE:
		var floor_number: int = row[0]
		for column: int in ARROWS.size():
			var expected := _expected(floor_number, row[column + 1])
			var got := OfficeMapLayout.neighbour(_floor(floor_number), ARROWS[column])
			assert_eq(got, expected, "from %d, arrow %d" % [floor_number, ARROWS[column]])


func test_up_never_goes_lower_and_down_never_higher() -> void:
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		var here := OfficeMapLayout.floor_position(floor_number).y
		var up := OfficeMapLayout.neighbour(_floor(floor_number), UP)
		if up.y == 0 and up.x > 0:
			assert_lte(OfficeMapLayout.floor_position(up.x).y, here, "Up from %d" % floor_number)
		var down := OfficeMapLayout.neighbour(_floor(floor_number), DOWN)
		if down.y == 0 and down.x > 0:
			assert_gte(
				OfficeMapLayout.floor_position(down.x).y, here, "Down from %d" % floor_number
			)


func test_start_only_climbs_to_floor_1() -> void:
	assert_eq(OfficeMapLayout.neighbour(START, UP), _floor(1))
	for alpha: int in [DOWN, LEFT, RIGHT]:
		assert_eq(OfficeMapLayout.neighbour(START, alpha), NONE)


func test_branches_are_entered_and_walked_back() -> void:
	var entries := {9: [LEFT, 10], 14: [RIGHT, 15], 18: [LEFT, 19], 26: [RIGHT, 27]}
	for trunk_floor: int in entries:
		var arrow: int = entries[trunk_floor][0]
		var first: int = entries[trunk_floor][1]
		assert_eq(OfficeMapLayout.neighbour(_floor(trunk_floor), arrow), _floor(first))
		var back := LEFT if arrow == RIGHT else RIGHT
		assert_eq(OfficeMapLayout.neighbour(_floor(first), back), _floor(trunk_floor))


func test_a_leaf_moves_along_its_fan_and_back_to_its_floor() -> void:
	# Floor 4's leaves fan out to the right (0 degrees): Left is the twig back, Up and Down
	# step along the fan, Right (outward) does nothing.
	assert_eq(OfficeMapLayout.leaf_direction(4), 0)
	var c2 := Vector2i(4, 2)
	assert_eq(OfficeMapLayout.neighbour(c2, LEFT), _floor(4))
	assert_eq(OfficeMapLayout.neighbour(c2, RIGHT), NONE)
	assert_eq(OfficeMapLayout.neighbour(c2, DOWN), Vector2i(4, 3))
	assert_eq(OfficeMapLayout.neighbour(c2, UP), Vector2i(4, 1))
	assert_eq(OfficeMapLayout.neighbour(Vector2i(4, 1), UP), NONE, "nothing before C1")
	assert_eq(OfficeMapLayout.neighbour(Vector2i(4, 4), DOWN), NONE, "nothing after C4")


func test_overview_has_no_leaf_stops() -> void:
	assert_eq(OfficeMapLayout.neighbour(_floor(1), LEFT, true), NONE)
	assert_eq(OfficeMapLayout.neighbour(_floor(30), UP, true), NONE)
	assert_eq(OfficeMapLayout.neighbour(_floor(9), LEFT, true), _floor(10))


func test_wrap_treats_minus_180_as_180() -> void:
	assert_eq(OfficeMapLayout.wrap_degrees(-180), 180)
	assert_eq(OfficeMapLayout.wrap_degrees(540), 180)
	assert_eq(OfficeMapLayout.wrap_degrees(-45), -45)


func test_chapter_jump_wraps_both_ways() -> void:
	assert_eq(OfficeMapLayout.chapter_jump(7, 1), 1)
	assert_eq(OfficeMapLayout.chapter_jump(1, -1), 7)
	assert_eq(OfficeMapLayout.chapter_jump(3, 1), 4)


func test_tips_lead_back_to_the_trunk() -> void:
	var returns := {13: 14, 17: 18, 24: 25, 27: 28}
	for tip: int in returns:
		assert_true(OfficeMapLayout.is_branch_tip(tip), "%d is a tip" % tip)
		assert_eq(OfficeMapLayout.trunk_return_floor(tip), returns[tip])
	assert_eq(
		OfficeMapLayout.trunk_return_line(13, false),
		"Next up: Floor 14, back on the trunk. PG DN or CH \u2192 goes there."
	)
	assert_eq(
		OfficeMapLayout.trunk_return_line(27, true),
		"Next up: Floor 28, back on the trunk. RB goes there."
	)
	assert_eq(OfficeMapLayout.trunk_return_line(8, false), "", "8 ends Chapter 1 on the trunk")
