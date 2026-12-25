@tool
class_name OfficeChapterStamps
extends Control

## One hexagonal stamp per FloorDirectory chapter with its approved floors under it, such as
## "3/8". A finished chapter is filled and ticked; an unfinished one is hollow and numbered.

const STAMP_RADIUS := 19.0
const COUNT_TEXT_SIZE := 14
const NUMBER_TEXT_SIZE := 18
const COUNT_GAP := 4.0

var _counts: Array[Vector2i] = []
var _large_text := false
var _number_font := OfficeUiStyle.bold(OfficeUiStyle.DISPLAY_FONT)
var _count_font := OfficeUiStyle.bold(OfficeUiStyle.BODY_FONT)


func _ready() -> void:
	_fit()
	if Engine.is_editor_hint():
		_counts = chapter_counts(null)


## (approved floors, floors) for each chapter. profile may be null.
static func chapter_counts(profile: PlayerProfile) -> Array[Vector2i]:
	var counts: Array[Vector2i] = []
	for chapter: int in range(1, FloorDirectory.chapter_count() + 1):
		var first := FloorDirectory.chapter_first_floor(chapter)
		var last := FloorDirectory.chapter_last_floor(chapter)
		var approved := 0
		for floor_number: int in range(first, last + 1):
			if LevelProgress.is_approved(profile, floor_number):
				approved += 1
		counts.append(Vector2i(approved, last - first + 1))
	return counts


func set_counts(counts: Array[Vector2i]) -> void:
	_counts = counts
	var spoken := PackedStringArray()
	for index: int in counts.size():
		spoken.append(
			"Chapter %d: %d of %d approved" % [index + 1, counts[index].x, counts[index].y]
		)
	accessibility_name = ". ".join(spoken)
	queue_redraw()


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	_fit()


func _fit() -> void:
	var text_height := _count_font.get_height(OfficeUiStyle.text_size(COUNT_TEXT_SIZE, _large_text))
	custom_minimum_size.y = ceilf(STAMP_RADIUS * 2.0 + COUNT_GAP + text_height)
	queue_redraw()


func _draw() -> void:
	var step := size.x / maxi(1, _counts.size())
	for index: int in _counts.size():
		var count := _counts[index]
		var centre := Vector2(step * (index + 0.5), STAMP_RADIUS)
		var done := count.x == count.y
		var hexagon := PackedVector2Array()
		for corner: int in 7:
			hexagon.append(centre + Vector2.UP.rotated(TAU * corner / 6.0) * (STAMP_RADIUS - 1.5))
		draw_colored_polygon(
			hexagon.slice(0, 6), OfficeUiStyle.STAMP_RED if done else OfficeUiStyle.KRAFT_LIGHT
		)
		draw_polyline(hexagon, OfficeUiStyle.INK, 2.5, true)
		if done:
			var icon := Rect2(centre - Vector2.ONE * 9.0, Vector2.ONE * 18.0)
			OfficeIcons.draw(self, OfficeIcons.CHECK, icon, OfficeUiStyle.CREAM, 3.0)
		else:
			_draw_centred(_number_font, str(index + 1), centre, NUMBER_TEXT_SIZE)
		var text_size := OfficeUiStyle.text_size(COUNT_TEXT_SIZE, _large_text)
		var count_centre := Vector2(
			centre.x, STAMP_RADIUS * 2.0 + COUNT_GAP + _count_font.get_height(text_size) * 0.5
		)
		_draw_centred(_count_font, "%d/%d" % [count.x, count.y], count_centre, text_size)


func _draw_centred(font: Font, text: String, centre: Vector2, text_size: int) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size).x
	var baseline := centre.y - font.get_height(text_size) * 0.5 + font.get_ascent(text_size)
	draw_string(
		font,
		Vector2(centre.x - width * 0.5, baseline),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		text_size,
		OfficeUiStyle.INK
	)
