@tool
class_name OfficeFloorNode
extends Control

## One stop on the floor directory map (level_map.md, "Floor node anatomy and states"): a
## floor disc with its 2-digit number and a state badge, or one of a floor's four request
## sub-nodes (C1-C4). Each is a real focus stop with an accessible name. The node only shows
## a state; LevelProgress decides it, and OfficeFloorMap places and links the nodes.
## Every state differs by fill, rim pattern, badge glyph and word, never by colour alone.

enum Kind { FLOOR, REQUEST }

const NOT_READY_FILL := Color("#a39276")
const NBSP := "\u00a0"
const DIAMETER := 72.0
const LARGE_TEXT_DIAMETER := 80.0
const OVERVIEW_DIAMETER := 40.0
const LARGE_TEXT_OVERVIEW_DIAMETER := 44.0
## A chapter's last floor (8, 13, 17, 24, 25, 27, 30) is 12 px larger with a second tape ring.
const CHAPTER_END_DIAMETER := 84.0
const LARGE_TEXT_CHAPTER_END_DIAMETER := 92.0
const OVERVIEW_CHAPTER_END_DIAMETER := 46.0
const LARGE_TEXT_OVERVIEW_CHAPTER_END_DIAMETER := 50.0
## A chapter end's second ring (level_map.md, Chapter end): 2 px paper_edge, 4 px outside the
## rim with a visible gap. tape is kept for focus, so the cue never reads as focus.
const END_RING_WIDTH := 2.0
const END_RING_GAP := 4.0
const REQUEST_DIAMETER := 40.0
const LARGE_TEXT_REQUEST_DIAMETER := 44.0
const RIM_WIDTH := 2.0
const NUMBER_SIZE := 24
const OVERVIEW_NUMBER_SIZE := 14
const REQUEST_LABEL_SIZE := 12
const BADGE := 20.0
const LARGE_TEXT_BADGE := 24.0
const OVERVIEW_BADGE := 16.0
const LARGE_TEXT_OVERVIEW_BADGE := 18.0
const BADGE_GLYPH := 14
const BADGE_OUTLINE := 1.5
const DASH := 6.0
const DASH_GAP := 4.0
const DOT := 2.0
const DOT_GAP := 4.0
const APPROVED_RING_WIDTH := 3.0
const APPROVED_RING_INSET := 6.0
const HATCH_WIDTH := 2.0
const HATCH_SPACING := 8.0
const PLATE := 40.0
const LARGE_TEXT_PLATE := 48.0
const FOCUS_GAP := 4.0
const FOCUS_TAPE_WIDTH := 3.0
const FOCUS_INK_WIDTH := 1.0
const HOVER_LIFT := 2.0
const PRESS_SINK := 2.0
const FLAG_SIZE := Vector2(72.0, 20.0)
const LARGE_TEXT_FLAG_SIZE := Vector2(86.0, 24.0)
const FLAG_TEXT_SIZE := 12
const FLAG_GAP := 6.0
const SEGMENT_GAP_DEGREES := 14.0
const ARC_POINTS := 48

var kind := Kind.FLOOR
var floor_number := 0
## 1-4 for C1-C4; 0 for a floor node.
var request_index := 0
var state := OfficeFloorTile.Progress.LOCKED
## The unit vector away from the fan, where the NEXT UP flag hangs.
var flag_direction := Vector2.LEFT
## Slides the flag along its side (set by the map's placement rule).
var flag_shift := Vector2.ZERO
## For a request, the unit vector from its floor through it, where the done badge sits.
var ray_direction := Vector2.RIGHT
var show_flag := true
## The last floor of its chapter: larger, with a gapped paper_edge second ring.
var chapter_end := false

var _large_text := false
var _overview := false
var _hovered := false
var _pressed := false


static func create_floor(number: int) -> OfficeFloorNode:
	var node := OfficeFloorNode.new()
	node.kind = Kind.FLOOR
	node.floor_number = number
	node.name = "Floor%02d" % number
	node.chapter_end = OfficeMapLayout.is_chapter_end(number)
	return node


static func create_request(number: int, index: int) -> OfficeFloorNode:
	var node := OfficeFloorNode.new()
	node.kind = Kind.REQUEST
	node.floor_number = number
	node.request_index = index
	node.name = "Floor%02dC%d" % [number, index]
	return node


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_to_group(OfficeUiStyle.FOCUS_RING_GROUP)
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	_update_size()


## The target this node stands for in OfficeMapLayout's focus graph.
func target() -> Vector2i:
	return Vector2i(floor_number, request_index)


func set_state(new_state: OfficeFloorTile.Progress) -> void:
	state = new_state
	_update_accessibility()
	queue_redraw()


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	_update_size()
	queue_redraw()


func set_overview(enabled: bool) -> void:
	_overview = enabled
	_update_size()
	queue_redraw()


func is_large_text() -> bool:
	return _large_text


func diameter() -> float:
	if kind == Kind.REQUEST:
		return LARGE_TEXT_REQUEST_DIAMETER if _large_text else REQUEST_DIAMETER
	if chapter_end:
		if _overview:
			return (
				LARGE_TEXT_OVERVIEW_CHAPTER_END_DIAMETER
				if _large_text
				else OVERVIEW_CHAPTER_END_DIAMETER
			)
		return LARGE_TEXT_CHAPTER_END_DIAMETER if _large_text else CHAPTER_END_DIAMETER
	if _overview:
		return LARGE_TEXT_OVERVIEW_DIAMETER if _large_text else OVERVIEW_DIAMETER
	return LARGE_TEXT_DIAMETER if _large_text else DIAMETER


## Refused floors (locked, not ready) don't lift on hover: nothing suggests they will open.
func can_lift() -> bool:
	return state != OfficeFloorTile.Progress.LOCKED and state != OfficeFloorTile.Progress.NOT_READY


## Redraws the ring after the focus-visible state changes (OfficeUiStyle.FOCUS_RING_GROUP).
func refresh_focus_ring() -> void:
	queue_redraw()


func set_pressed_look(pressed: bool) -> void:
	_pressed = pressed and can_lift()
	queue_redraw()


## "Floor 4, Supply Counter. Next up." / "Floor 4, request C1, Guided. Locked."
static func floor_accessible_name(number: int, progress: OfficeFloorTile.Progress) -> String:
	return (
		"Floor %d, %s. %s." % [number, FloorDirectory.title_for(number), state_sentence(progress)]
	)


static func request_accessible_name(
	number: int, index: int, progress: OfficeFloorTile.Progress
) -> String:
	var kinds := FloorDirectory.challenge_kinds_for(number)
	var kind_text := kinds[index - 1] if index - 1 < kinds.size() else ""
	return (
		"Floor %d, request C%d, %s. %s."
		% [number, index, OfficeMapLayout.request_label(kind_text), state_sentence(progress)]
	)


## The state word in sentence case, as screen readers hear it.
static func state_sentence(progress: OfficeFloorTile.Progress) -> String:
	var word := OfficeFloorTile.tag_word(progress).replace(NBSP, " ").to_lower()
	return word.left(1).to_upper() + word.substr(1)


func _update_accessibility() -> void:
	if kind == Kind.FLOOR:
		accessibility_name = floor_accessible_name(floor_number, state)
	else:
		accessibility_name = request_accessible_name(floor_number, request_index, state)


func _update_size() -> void:
	var side := diameter()
	custom_minimum_size = Vector2(side, side)
	size = custom_minimum_size
	pivot_offset = size * 0.5


func _set_hovered(hovered: bool) -> void:
	_hovered = hovered
	if not hovered:
		_pressed = false
	queue_redraw()


func _has_point(point: Vector2) -> bool:
	return point.distance_to(size * 0.5) <= diameter() * 0.5 + RIM_WIDTH


func _draw() -> void:
	var centre := size * 0.5
	var radius := diameter() * 0.5
	var lifted := _hovered and can_lift() and not _pressed and OfficeUiStyle.pointer_mode()
	if lifted:
		draw_circle(centre + Vector2(0.0, 3.0), radius, OfficeUiStyle.SHADOW, true, -1.0, true)
		centre.y -= HOVER_LIFT
	elif _pressed:
		centre.y += PRESS_SINK
	if kind == Kind.REQUEST:
		_draw_request(centre, radius)
	else:
		_draw_floor(centre, radius)
	if OfficeUiStyle.draws_focus_ring(self, _pressed):
		_draw_focus_ring(centre, radius)
	# The state badge goes above the focus ring, so focus never hides the state.
	_draw_badge(centre, radius)


func _draw_focus_ring(centre: Vector2, radius: float) -> void:
	var ring := radius + RIM_WIDTH * 0.5 + FOCUS_GAP + _end_ring_reach()
	draw_arc(centre, ring - 1.0, 0.0, TAU, ARC_POINTS, OfficeUiStyle.INK, FOCUS_INK_WIDTH, true)
	draw_arc(
		centre,
		ring + FOCUS_TAPE_WIDTH * 0.5,
		0.0,
		TAU,
		ARC_POINTS,
		OfficeUiStyle.TAPE,
		FOCUS_TAPE_WIDTH,
		true
	)


func _draw_floor(centre: Vector2, radius: float) -> void:
	var number_size := OfficeUiStyle.text_size(
		OVERVIEW_NUMBER_SIZE if _overview else NUMBER_SIZE, _large_text
	)
	paint_floor_disc(self, centre, radius, state, _large_text, not _overview)
	if chapter_end:
		draw_arc(
			centre,
			radius + RIM_WIDTH * 0.5 + END_RING_GAP + END_RING_WIDTH * 0.5,
			0.0,
			TAU,
			ARC_POINTS,
			OfficeUiStyle.PAPER_EDGE,
			END_RING_WIDTH,
			true
		)
	if (
		_overview
		and state not in [OfficeFloorTile.Progress.LOCKED, OfficeFloorTile.Progress.NOT_READY]
	):
		_draw_request_segments(centre, radius)
	paint_centred_text(
		self,
		"%02d" % floor_number,
		centre,
		OfficeUiStyle.DISPLAY_FONT,
		number_size,
		number_color(state)
	)


func _draw_request(centre: Vector2, radius: float) -> void:
	var refused := not can_lift()
	if refused:
		paint_dashed_circle(
			self, centre, radius, OfficeUiStyle.PAPER_EDGE, RIM_WIDTH, DASH, DASH_GAP
		)
	else:
		draw_circle(centre, radius, OfficeUiStyle.CREAM, true, -1.0, true)
		draw_arc(centre, radius, 0.0, TAU, ARC_POINTS, OfficeUiStyle.PAPER_EDGE, RIM_WIDTH, true)
	paint_centred_text(
		self,
		"C%d" % request_index,
		centre,
		OfficeUiStyle.DISPLAY_FONT,
		OfficeUiStyle.text_size(REQUEST_LABEL_SIZE, _large_text),
		OfficeUiStyle.QUIET_TEXT if refused else OfficeUiStyle.INK,
		true
	)


## In the overview, one rim segment per request in place of the hidden sub-nodes.
func _draw_request_segments(centre: Vector2, radius: float) -> void:
	var quarter := TAU / 4.0
	var gap := deg_to_rad(SEGMENT_GAP_DEGREES)
	for index: int in 4:
		var start := -PI * 0.5 + quarter * index + gap * 0.5
		draw_arc(
			centre, radius + 3.0, start, start + quarter - gap, 12, OfficeUiStyle.CREAM, 3.0, true
		)


## A floor's state badge (and NEXT UP flag), or a done request's CHECK on its ray.
func _draw_badge(centre: Vector2, radius: float) -> void:
	if kind == Kind.REQUEST:
		if state == OfficeFloorTile.Progress.APPROVED:
			var small := LARGE_TEXT_OVERVIEW_BADGE if _large_text else OVERVIEW_BADGE
			paint_badge(self, centre + ray_direction * radius, small, state, _large_text)
		return
	var badge_centre := centre + Vector2(radius, radius) * 0.70710678
	paint_badge(self, badge_centre, _badge_side(), state, _large_text)
	if state == OfficeFloorTile.Progress.NEXT_UP and show_flag and not _overview:
		_draw_flag(centre - size * 0.5)


## The NEXT UP flag's rectangle inside this control when it hangs towards direction: beyond the
## rim (and a chapter end's second ring) by FLAG_GAP.
func flag_rect(direction: Vector2) -> Rect2:
	var flag_size := LARGE_TEXT_FLAG_SIZE if _large_text else FLAG_SIZE
	var extent := absf(direction.x) * flag_size.x * 0.5 + absf(direction.y) * flag_size.y * 0.5
	var reach := diameter() * 0.5 + _end_ring_reach() + FLAG_GAP + extent
	return Rect2(size * 0.5 + direction * reach - flag_size * 0.5, flag_size)


## How far the focus ring reaches from the centre, its tape band included.
func focus_reach() -> float:
	return diameter() * 0.5 + RIM_WIDTH * 0.5 + FOCUS_GAP + _end_ring_reach() + FOCUS_TAPE_WIDTH


## How far the disc reaches from its centre, rim and a chapter end's second ring included.
func disc_reach() -> float:
	return diameter() * 0.5 + RIM_WIDTH * 0.5 + _end_ring_reach()


## offset moves the flag with the disc when it lifts or sinks.
func _draw_flag(offset: Vector2) -> void:
	var rect := flag_rect(flag_direction)
	rect.position += offset + flag_shift
	var flag_centre := rect.get_center()
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.TAPE
	style.set_corner_radius_all(2)
	draw_style_box(style, rect)
	paint_centred_text(
		self,
		OfficeFloorTile.tag_word(OfficeFloorTile.Progress.NEXT_UP),
		flag_centre,
		OfficeUiStyle.DISPLAY_FONT,
		OfficeUiStyle.text_size(FLAG_TEXT_SIZE, _large_text),
		OfficeUiStyle.INK,
		true
	)


func _badge_side() -> float:
	if _overview:
		return LARGE_TEXT_OVERVIEW_BADGE if _large_text else OVERVIEW_BADGE
	return LARGE_TEXT_BADGE if _large_text else BADGE


static func number_color(progress: OfficeFloorTile.Progress) -> Color:
	match progress:
		OfficeFloorTile.Progress.LOCKED:
			return OfficeUiStyle.QUIET_TEXT
		OfficeFloorTile.Progress.NEXT_UP:
			return OfficeUiStyle.CREAM
	return OfficeUiStyle.INK


## The floor disc for progress: fill, rim pattern and (approved) inner stamp ring, or
## (not ready) the hatched ring around a plain plate. with_inner_marks is off in the overview's
## small discs, where the ring and hatch would blur into the number.
static func paint_floor_disc(
	canvas: CanvasItem,
	centre: Vector2,
	radius: float,
	progress: OfficeFloorTile.Progress,
	large_text: bool,
	with_inner_marks: bool = true
) -> void:
	match progress:
		OfficeFloorTile.Progress.LOCKED:
			paint_dashed_circle(
				canvas, centre, radius, OfficeUiStyle.PAPER_EDGE, RIM_WIDTH, DASH, DASH_GAP
			)
		OfficeFloorTile.Progress.NOT_READY:
			canvas.draw_circle(centre, radius, NOT_READY_FILL, true, -1.0, true)
			var plate := (LARGE_TEXT_PLATE if large_text else PLATE) * 0.5
			if not with_inner_marks:
				plate = radius * 0.55
			paint_hatch(canvas, centre, plate, radius - RIM_WIDTH * 0.5)
			paint_dashed_circle(
				canvas, centre, radius, OfficeUiStyle.PAPER_EDGE, RIM_WIDTH, DOT, DOT_GAP
			)
		_:
			var fill := (
				OfficeUiStyle.STAMP_RED
				if progress == OfficeFloorTile.Progress.NEXT_UP
				else OfficeUiStyle.CREAM
			)
			canvas.draw_circle(centre, radius, fill, true, -1.0, true)
			canvas.draw_arc(
				centre, radius, 0.0, TAU, ARC_POINTS, OfficeUiStyle.PAPER_EDGE, RIM_WIDTH, true
			)
			if progress == OfficeFloorTile.Progress.APPROVED:
				var ring := radius - APPROVED_RING_INSET - APPROVED_RING_WIDTH * 0.5
				if not with_inner_marks:
					ring = radius - 3.0
				canvas.draw_arc(
					centre,
					ring,
					0.0,
					TAU,
					ARC_POINTS,
					OfficeFloorTile.STAMP_GREEN,
					APPROVED_RING_WIDTH if with_inner_marks else 2.0,
					true
				)


## The state badge: a small disc on the rim with the state's glyph.
static func paint_badge(
	canvas: CanvasItem,
	centre: Vector2,
	side: float,
	progress: OfficeFloorTile.Progress,
	large_text: bool
) -> void:
	var locked := progress == OfficeFloorTile.Progress.LOCKED
	var radius := side * 0.5
	canvas.draw_circle(
		centre, radius, OfficeUiStyle.SIDEBAR if locked else OfficeUiStyle.CREAM, true, -1.0, true
	)
	canvas.draw_arc(
		centre,
		radius,
		0.0,
		TAU,
		32,
		OfficeUiStyle.PAPER_EDGE if locked else OfficeUiStyle.INK,
		BADGE_OUTLINE,
		true
	)
	var glyph_color := OfficeUiStyle.INK
	if locked:
		glyph_color = OfficeUiStyle.PAPER_EDGE
	elif progress == OfficeFloorTile.Progress.APPROVED:
		glyph_color = OfficeFloorTile.STAMP_GREEN
	var glyph := minf(float(OfficeUiStyle.text_size(BADGE_GLYPH, large_text)), side * 0.72)
	OfficeIcons.draw(
		canvas,
		OfficeFloorTile.glyph_for(progress),
		Rect2(centre - Vector2(glyph, glyph) * 0.5, Vector2(glyph, glyph)),
		glyph_color,
		maxf(1.5, glyph * 0.13)
	)


## 45 degree ink hatch lines 8 px apart, only in the ring between inner and outer radius.
static func paint_hatch(canvas: CanvasItem, centre: Vector2, inner: float, outer: float) -> void:
	var along := Vector2(1.0, 1.0).normalized()
	var across := Vector2(1.0, -1.0).normalized()
	var offset := -floorf(outer / HATCH_SPACING) * HATCH_SPACING
	while offset <= outer:
		var reach := sqrt(maxf(0.0, outer * outer - offset * offset))
		var base := centre + across * offset
		if absf(offset) < inner:
			var hole := sqrt(inner * inner - offset * offset)
			canvas.draw_line(
				base - along * reach, base - along * hole, OfficeUiStyle.INK, HATCH_WIDTH, true
			)
			canvas.draw_line(
				base + along * hole, base + along * reach, OfficeUiStyle.INK, HATCH_WIDTH, true
			)
		elif reach > 0.0:
			canvas.draw_line(
				base - along * reach, base + along * reach, OfficeUiStyle.INK, HATCH_WIDTH, true
			)
		offset += HATCH_SPACING


## A circle outline in dash px dashes with gap px between them (a dotted rim for dash 2).
static func paint_dashed_circle(
	canvas: CanvasItem,
	centre: Vector2,
	radius: float,
	color: Color,
	width: float,
	dash: float,
	gap: float
) -> void:
	var circumference := TAU * radius
	var count := maxi(1, floori(circumference / (dash + gap)))
	var step := TAU / count
	var dash_angle := step * dash / (dash + gap)
	for index: int in count:
		var start := step * index
		canvas.draw_arc(centre, radius, start, start + dash_angle, 4, color, width, true)


## A polyline drawn in dashes of dash px with gap px between them.
static func paint_dashed_polyline(
	canvas: CanvasItem,
	points: PackedVector2Array,
	color: Color,
	width: float,
	dash: float,
	gap: float
) -> void:
	var drawing := true
	var left := dash
	for index: int in range(1, points.size()):
		var from := points[index - 1]
		var to := points[index]
		var length := from.distance_to(to)
		var travelled := 0.0
		while travelled < length:
			var piece := minf(left, length - travelled)
			var start := from.lerp(to, travelled / length)
			var end := from.lerp(to, (travelled + piece) / length)
			if drawing:
				canvas.draw_line(start, end, color, width, true)
			travelled += piece
			left -= piece
			if left <= 0.0:
				drawing = not drawing
				left = dash if drawing else gap


## text centred on centre in base at font_size, bold (caps tracked when caps).
static func paint_centred_text(
	canvas: CanvasItem,
	text: String,
	centre: Vector2,
	base: Font,
	font_size: int,
	color: Color,
	caps: bool = false
) -> void:
	var font := OfficeUiStyle.bold(base, font_size, caps)
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline := centre.y - font.get_height(font_size) * 0.5 + font.get_ascent(font_size)
	canvas.draw_string(
		font,
		Vector2(centre.x - width * 0.5, baseline),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		color
	)


## How far the chapter-end tape ring reaches past the rim; 0 on other nodes.
func _end_ring_reach() -> float:
	return END_RING_GAP + END_RING_WIDTH if chapter_end else 0.0
