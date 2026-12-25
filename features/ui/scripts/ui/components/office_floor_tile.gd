@tool
class_name OfficeFloorTile
extends OfficePaperButton

## One floor on the floor directory (level_map.md, "Floor tile anatomy"): a status glyph at
## the left, a number plate, the floor's name and a status tag at the right edge. Open and
## approved floors are secondary paper, the next-up floor is the primary (stamp_red) paper,
## and a locked floor is an empty slot: no paper, a dashed outline, a lock glyph and the word
## LOCKED. Every state has its own glyph and word, so none relies on colour. Locked tiles
## stay focusable and clickable so the screen can explain them, but they never sink or rise.
## The tile only shows a state; LevelProgress decides it.

## NOT_READY: the floor's cards need interpreter features the game lacks (floors 26-30).
enum Progress { LOCKED, OPEN, NEXT_UP, APPROVED, NOT_READY }

const STAMP_GREEN := Color("#2f7a3f")
const HEIGHT := 52.0
const LARGE_TEXT_HEIGHT := 60.0
const CAPTION_SIZE := 17
const GLYPH_BOX := 20.0
const EDGE := 16.0
const PLATE_SIZE := Vector2(40.0, 32.0)
const PLATE_GAP := 12.0
const PLATE_RADIUS := 6
const PLATE_BORDER := 2
const NUMBER_SIZE := 18
const TAG_SIZE := 13
const TAG_GLYPH := 14
const TAG_GLYPH_GAP := 4.0
## The APPROVED stamp's padding inside its fill (6 × 2 px), radius and tilt.
const STAMP_PADDING := Vector2(6.0, 2.0)
const STAMP_RADIUS := 4
const STAMP_TILT_DEGREES := -3.0
## Room kept between the caption and the tag.
const CAPTION_TAG_GAP := 12.0
const DASH := 6.0
const DASH_GAP := 4.0

var floor_number := 0
var progress := Progress.LOCKED
var _number_font: Font
var _tag_font: Font
var _fonts_size := -1


func _init() -> void:
	icon_at_left = true
	icon_box = GLYPH_BOX
	edge_padding = EDGE
	text_size = CAPTION_SIZE
	surface = Surface.SIDEBAR
	clip_text = true
	text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	custom_minimum_size.y = HEIGHT


func _ready() -> void:
	_refresh_fonts()
	super._ready()
	_apply_progress()


func _notification(what: int) -> void:
	# OfficePaperButton's own _notification runs too; this adds the tile's height and fonts.
	if what == NOTIFICATION_THEME_CHANGED and is_node_ready():
		_refresh_fonts()
		custom_minimum_size.y = LARGE_TEXT_HEIGHT if is_large_text() else HEIGHT


## The state a floor shows, from what LevelProgress says about it.
static func progress_for(unlocked: bool, approved: bool, next_up: bool) -> Progress:
	if approved:
		return Progress.APPROVED
	if not unlocked:
		return Progress.LOCKED
	return Progress.NEXT_UP if next_up else Progress.OPEN


## The caps word on the tag.
static func tag_word(state: Progress) -> String:
	match state:
		Progress.OPEN:
			return "OPEN"
		Progress.NEXT_UP:
			return "NEXT\u00a0UP"
		Progress.APPROVED:
			return "APPROVED"
		Progress.NOT_READY:
			return "NOT\u00a0READY"
	return "LOCKED"


static func glyph_for(state: Progress) -> StringName:
	match state:
		Progress.OPEN:
			return OfficeIcons.OPEN_DOT
		Progress.NEXT_UP:
			return OfficeIcons.FORWARD
		Progress.APPROVED:
			return OfficeIcons.CHECK
		Progress.NOT_READY:
			return OfficeIcons.OUT_OF_ORDER
	return OfficeIcons.LOCK


## "Floor 4, Supply Counter. Locked." The visible words, in reading order.
static func accessible_name(number: int, title: String, state: Progress) -> String:
	return "Floor %d, %s. %s." % [number, title, tag_word(state).capitalize()]


## The chapter, in full, and for a locked floor which floor to get approved:
## "Chapter 2, Security and Access. Get Floor 8 approved first."
static func accessible_description(state: Progress, chapter: int, blocking: int) -> String:
	var chapter_text := "Chapter %d, %s." % [chapter, FloorDirectory.chapter_title(chapter)]
	if state == Progress.LOCKED and blocking > 0:
		return "%s Get Floor %d approved first." % [chapter_text, blocking]
	return chapter_text


## Draws a rounded rectangle outline in dashes of dash px with gap px between them. The
## corners are drawn solid, so the outline keeps its shape.
static func draw_dashed_outline(
	canvas: CanvasItem,
	rect: Rect2,
	radius: float,
	color: Color,
	width: float,
	dash: float = DASH,
	gap: float = DASH_GAP
) -> void:
	var inner := rect.grow(-width * 0.5)
	var r := minf(radius, minf(inner.size.x, inner.size.y) * 0.5)
	var left := inner.position.x
	var top := inner.position.y
	var right := inner.end.x
	var bottom := inner.end.y
	var sides: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(left + r, top), Vector2(right - r, top)]),
		PackedVector2Array([Vector2(right, top + r), Vector2(right, bottom - r)]),
		PackedVector2Array([Vector2(right - r, bottom), Vector2(left + r, bottom)]),
		PackedVector2Array([Vector2(left, bottom - r), Vector2(left, top + r)]),
	]
	for side: PackedVector2Array in sides:
		var length := side[0].distance_to(side[1])
		var direction := (side[1] - side[0]).normalized()
		var along := 0.0
		while along < length:
			var end := minf(along + dash, length)
			canvas.draw_line(side[0] + direction * along, side[0] + direction * end, color, width)
			along += dash + gap
	var corners := [
		[Vector2(left + r, top + r), PI],
		[Vector2(right - r, top + r), PI * 1.5],
		[Vector2(right - r, bottom - r), 0.0],
		[Vector2(left + r, bottom - r), PI * 0.5],
	]
	for corner: Array in corners:
		var start: float = corner[1]
		canvas.draw_arc(corner[0], r, start, start + PI * 0.5, 8, color, width, true)


## Sets the floor and its state. The caption is the floor's name.
func configure(number: int, title: String, state: Progress) -> void:
	floor_number = number
	text = title
	set_progress(state)


func set_progress(state: Progress) -> void:
	progress = state
	if is_node_ready():
		_apply_progress()


func is_locked() -> bool:
	return progress == Progress.LOCKED


## Locked tiles never sink: they won't open.
func sink() -> float:
	return 0.0 if is_locked() else super.sink()


## The caption starts after the glyph box and the number plate (100 px at standard size)
## and stops before the tag.
func content_margins() -> Vector2:
	return Vector2(
		plate_left() + PLATE_SIZE.x + PLATE_GAP, edge_padding + tag_width() + CAPTION_TAG_GAP
	)


func plate_left() -> float:
	return edge_padding + icon_box_width() + BOX_GAP


## The tag's width: glyph, gap and word, plus the stamp's padding when it is APPROVED.
func tag_width() -> float:
	if _tag_font == null:
		return 0.0
	var word := tag_word(progress)
	var text_width := _tag_font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, _tag_size()).x
	var width := _tag_glyph() + TAG_GLYPH_GAP + text_width
	if progress == Progress.APPROVED:
		width += STAMP_PADDING.x * 2.0
	return width


func _apply_progress() -> void:
	icon_id = glyph_for(progress)
	# The primary setter restyles; set it last so a locked tile restyles once more below.
	primary = progress == Progress.NEXT_UP
	_apply_styles()
	queue_redraw()


## Paper tiles keep the paper button's look. A locked tile has no paper and no shadow; its
## dashed outline is drawn in _draw_extra, and hover turns it solid.
func _apply_styles() -> void:
	super._apply_styles()
	if not is_locked():
		return
	_text_color = OfficeUiStyle.HINT_TEXT
	for state: StringName in [
		&"font_color",
		&"font_hover_color",
		&"font_pressed_color",
		&"font_hover_pressed_color",
		&"font_focus_color",
	]:
		add_theme_color_override(state, OfficeUiStyle.HINT_TEXT)
	for index: int in _state_styles.size():
		var style := _state_styles[index]
		style.draw_center = false
		style.shadow_size = 0
		style.set_border_width_all(0)
		style.expand_margin_top = 0.0
		style.expand_margin_bottom = 0.0
		style.content_margin_top = CONTENT_MARGIN_Y
		style.content_margin_bottom = CONTENT_MARGIN_Y
	# normal, hover, pressed: only hover draws a solid outline.
	var hover := _state_styles[1]
	hover.border_color = OfficeUiStyle.PAPER_EDGE
	hover.set_border_width_all(BORDER_WIDTH)


func _draw_extra() -> void:
	if is_locked() and get_draw_mode() != DRAW_HOVER:
		draw_dashed_outline(
			self, Rect2(Vector2.ZERO, size), RADIUS, OfficeUiStyle.PAPER_EDGE, BORDER_WIDTH
		)
	_draw_plate()
	_draw_tag()


func _draw_plate() -> void:
	var rect := Rect2(Vector2(plate_left(), (size.y - PLATE_SIZE.y) * 0.5 + sink()), PLATE_SIZE)
	var plate := StyleBoxFlat.new()
	plate.draw_center = not is_locked()
	plate.bg_color = OfficeUiStyle.CREAM
	plate.border_color = OfficeUiStyle.PAPER_EDGE
	plate.set_border_width_all(PLATE_BORDER)
	plate.set_corner_radius_all(PLATE_RADIUS)
	draw_style_box(plate, rect)
	var number := "%02d" % floor_number
	var font_size := OfficeUiStyle.text_size(NUMBER_SIZE, is_large_text())
	var text_width := (
		_number_font.get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	)
	var baseline := (
		rect.get_center().y
		- _number_font.get_height(font_size) * 0.5
		+ _number_font.get_ascent(font_size)
	)
	var color := OfficeUiStyle.HINT_TEXT if is_locked() else OfficeUiStyle.INK
	draw_string(
		_number_font,
		Vector2(rect.get_center().x - text_width * 0.5, baseline),
		number,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		color
	)


func _draw_tag() -> void:
	var font_size := _tag_size()
	var line_height := _tag_font.get_height(font_size)
	var width := tag_width()
	var height := line_height + (STAMP_PADDING.y * 2.0 if progress == Progress.APPROVED else 0.0)
	var rect := Rect2(
		Vector2(size.x - edge_padding - width, (size.y - height) * 0.5 + sink()),
		Vector2(width, height)
	)
	var color := content_color()
	if progress == Progress.APPROVED:
		color = OfficeUiStyle.CREAM
		draw_set_transform(rect.get_center(), deg_to_rad(STAMP_TILT_DEGREES), Vector2.ONE)
		rect.position = -rect.size * 0.5
		var stamp := StyleBoxFlat.new()
		stamp.bg_color = STAMP_GREEN
		stamp.set_corner_radius_all(STAMP_RADIUS)
		stamp.anti_aliasing = true
		draw_style_box(stamp, rect)
		rect = rect.grow_individual(-STAMP_PADDING.x, 0.0, -STAMP_PADDING.x, 0.0)
	var glyph := _tag_glyph()
	var glyph_rect := Rect2(
		Vector2(rect.position.x, rect.get_center().y - glyph * 0.5), Vector2(glyph, glyph)
	)
	OfficeIcons.draw(
		self, glyph_for(progress), glyph_rect, color, maxf(MIN_ICON_LINE, glyph * 0.13)
	)
	var baseline := rect.get_center().y - line_height * 0.5 + _tag_font.get_ascent(font_size)
	draw_string(
		_tag_font,
		Vector2(rect.position.x + glyph + TAG_GLYPH_GAP, baseline),
		tag_word(progress),
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		color
	)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _tag_size() -> int:
	return OfficeUiStyle.text_size(TAG_SIZE, is_large_text())


func _tag_glyph() -> float:
	return float(OfficeUiStyle.text_size(TAG_GLYPH, is_large_text()))


## Bold Fredoka for the number and bold caps Nunito for the tag, rebuilt when large_text
## changes the tag's size (its caps tracking depends on it).
func _refresh_fonts() -> void:
	var tag_size := _tag_size() if is_inside_tree() else TAG_SIZE
	if tag_size == _fonts_size and _tag_font != null:
		return
	_fonts_size = tag_size
	_number_font = OfficeUiStyle.bold(OfficeUiStyle.DISPLAY_FONT)
	_tag_font = OfficeUiStyle.bold(OfficeUiStyle.BODY_FONT, tag_size, true)
	if is_node_ready():
		_update_content_margins()
