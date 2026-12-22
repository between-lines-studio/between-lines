class_name OfficeIcons
extends RefCounted

## Ink line icons drawn with CanvasItem calls, like the rest of the paper UI, so they stay
## crisp at any size and take the colour of the text beside them. Each icon fits a square.
## An icon is never the only cue: it sits next to a word, or (on the top bar) its button
## shows its word in a label pill and carries it as its accessible name.

const PLAY := &"play"
const HELP := &"help"
const SETTINGS := &"settings"
const INFO := &"info"
const EXIT := &"exit"
const PROFILE := &"profile"
const PERSON := &"person"
const SWITCH := &"switch"
const CLOSE := &"close"
const BACK := &"back"
const FORWARD := &"forward"
const PLUS := &"plus"
const FOLDER := &"folder"
const CHECK := &"check"
const CODE := &"code"
const OPEN_DOT := &"open_dot"
const BELL := &"bell"
const CHEVRON_DOWN := &"chevron_down"
const CHEVRON_UP := &"chevron_up"
const ARROW_UP := &"arrow_up"
const ARROW_DOWN := &"arrow_down"
const MOUSE := &"mouse"
const DPAD := &"dpad"
const BOX_EMPTY := &"box_empty"
const BOX_CHECKED := &"box_checked"
const LOCK := &"lock"
## A small sign hanging from a nail on two strings, struck through: a floor not ready yet.
const OUT_OF_ORDER := &"out_of_order"
const ARC_POINTS := 24


## Draws icon in the square that fits rect, centred, with lines width px wide. An unknown
## or empty icon draws nothing.
static func draw(
	canvas: CanvasItem, icon: StringName, rect: Rect2, color: Color, width: float
) -> void:
	var side := minf(rect.size.x, rect.size.y)
	var box := Rect2(rect.position + (rect.size - Vector2(side, side)) * 0.5, Vector2(side, side))
	match icon:
		PLAY:
			canvas.draw_colored_polygon(_points(box, [0.26, 0.14, 0.86, 0.5, 0.26, 0.86]), color)
		HELP:
			_circle(canvas, box, 0.5, 0.5, 0.44, color, width)
			var hook := _arc_points(box, Vector2(0.5, 0.4), 0.14, PI * 1.05, PI * 2.35)
			hook.append(_at(box, 0.5, 0.62))
			canvas.draw_polyline(hook, color, width, true)
			_dot(canvas, box, 0.5, 0.76, color, width)
		SETTINGS:
			_circle(canvas, box, 0.5, 0.5, 0.26, color, width)
			_circle(canvas, box, 0.5, 0.5, 0.09, color, width)
			for tooth: int in 8:
				var direction := Vector2.from_angle(TAU * tooth / 8.0)
				var centre := box.get_center()
				canvas.draw_line(
					centre + direction * side * 0.3,
					centre + direction * side * 0.46,
					color,
					width * 1.6
				)
		INFO:
			_circle(canvas, box, 0.5, 0.5, 0.44, color, width)
			_dot(canvas, box, 0.5, 0.3, color, width)
			_line(canvas, box, [0.5, 0.45, 0.5, 0.74], color, width)
		EXIT:
			_line(canvas, box, [0.56, 0.16, 0.18, 0.16, 0.18, 0.84, 0.56, 0.84], color, width)
			_line(canvas, box, [0.42, 0.5, 0.9, 0.5], color, width)
			_line(canvas, box, [0.74, 0.34, 0.9, 0.5, 0.74, 0.66], color, width)
		PROFILE:
			canvas.draw_rect(
				Rect2(_at(box, 0.08, 0.2), Vector2(side * 0.84, side * 0.6)), color, false, width
			)
			_circle(canvas, box, 0.31, 0.44, 0.09, color, width)
			canvas.draw_polyline(
				_arc_points(box, Vector2(0.31, 0.72), 0.14, PI, TAU), color, width, true
			)
			_line(canvas, box, [0.52, 0.42, 0.82, 0.42], color, width)
			_line(canvas, box, [0.52, 0.58, 0.74, 0.58], color, width)
		PERSON:
			_circle(canvas, box, 0.5, 0.32, 0.17, color, width)
			canvas.draw_polyline(
				_arc_points(box, Vector2(0.5, 0.94), 0.36, PI, TAU), color, width, true
			)
		SWITCH:
			_line(canvas, box, [0.12, 0.34, 0.86, 0.34], color, width)
			_line(canvas, box, [0.7, 0.18, 0.86, 0.34, 0.7, 0.5], color, width)
			_line(canvas, box, [0.88, 0.66, 0.14, 0.66], color, width)
			_line(canvas, box, [0.3, 0.5, 0.14, 0.66, 0.3, 0.82], color, width)
		CLOSE:
			_line(canvas, box, [0.22, 0.22, 0.78, 0.78], color, width)
			_line(canvas, box, [0.78, 0.22, 0.22, 0.78], color, width)
		BACK:
			_line(canvas, box, [0.86, 0.5, 0.14, 0.5], color, width)
			_line(canvas, box, [0.4, 0.24, 0.14, 0.5, 0.4, 0.76], color, width)
		FORWARD:
			_line(canvas, box, [0.14, 0.5, 0.86, 0.5], color, width)
			_line(canvas, box, [0.6, 0.24, 0.86, 0.5, 0.6, 0.76], color, width)
		PLUS:
			_line(canvas, box, [0.5, 0.16, 0.5, 0.84], color, width)
			_line(canvas, box, [0.16, 0.5, 0.84, 0.5], color, width)
		FOLDER:
			_line(
				canvas,
				box,
				[0.1, 0.24, 0.4, 0.24, 0.5, 0.34, 0.9, 0.34, 0.9, 0.8, 0.1, 0.8, 0.1, 0.24],
				color,
				width
			)
		CHECK:
			_line(canvas, box, [0.16, 0.52, 0.42, 0.76, 0.86, 0.26], color, width * 1.25)
		CODE:
			_line(canvas, box, [0.28, 0.22, 0.04, 0.5, 0.28, 0.78], color, width)
			_line(canvas, box, [0.72, 0.22, 0.96, 0.5, 0.72, 0.78], color, width)
			_line(canvas, box, [0.58, 0.16, 0.42, 0.84], color, width)
		OPEN_DOT:
			_circle(canvas, box, 0.5, 0.5, 0.26, color, width)
		BELL:
			var dome := _points(box, [0.16, 0.74, 0.25, 0.63, 0.28, 0.44])
			dome.append_array(_arc_points(box, Vector2(0.5, 0.44), 0.22, PI, TAU))
			dome.append_array(_points(box, [0.75, 0.63, 0.84, 0.74, 0.16, 0.74]))
			canvas.draw_polyline(dome, color, width, true)
			for point: Vector2 in dome:
				canvas.draw_circle(point, width * 0.5, color, true, -1.0, true)
			canvas.draw_polyline(
				_arc_points(box, Vector2(0.5, 0.76), 0.1, 0.0, PI), color, width, true
			)
			_line(canvas, box, [0.5, 0.12, 0.5, 0.22], color, width)
		CHEVRON_DOWN:
			_line(canvas, box, [0.18, 0.34, 0.5, 0.66, 0.82, 0.34], color, width)
		CHEVRON_UP:
			_line(canvas, box, [0.18, 0.66, 0.5, 0.34, 0.82, 0.66], color, width)
		ARROW_UP:
			_line(canvas, box, [0.5, 0.86, 0.5, 0.14], color, width)
			_line(canvas, box, [0.24, 0.4, 0.5, 0.14, 0.76, 0.4], color, width)
		ARROW_DOWN:
			_line(canvas, box, [0.5, 0.14, 0.5, 0.86], color, width)
			_line(canvas, box, [0.24, 0.6, 0.5, 0.86, 0.76, 0.6], color, width)
		MOUSE:
			var body := _arc_points(box, Vector2(0.5, 0.36), 0.24, PI, TAU)
			body.append_array(_arc_points(box, Vector2(0.5, 0.64), 0.24, 0.0, PI))
			body.append(body[0])
			canvas.draw_polyline(body, color, width, true)
			_line(canvas, box, [0.5, 0.12, 0.5, 0.42], color, width)
			_line(canvas, box, [0.26, 0.42, 0.74, 0.42], color, width)
		DPAD:
			_line(
				canvas,
				box,
				[
					0.37,
					0.1,
					0.63,
					0.1,
					0.63,
					0.37,
					0.9,
					0.37,
					0.9,
					0.63,
					0.63,
					0.63,
					0.63,
					0.9,
					0.37,
					0.9,
					0.37,
					0.63,
					0.1,
					0.63,
					0.1,
					0.37,
					0.37,
					0.37,
					0.37,
					0.1
				],
				color,
				width
			)
		BOX_EMPTY:
			_line(
				canvas,
				box,
				[0.14, 0.14, 0.86, 0.14, 0.86, 0.86, 0.14, 0.86, 0.14, 0.14],
				color,
				width
			)
		BOX_CHECKED:
			_line(
				canvas,
				box,
				[0.14, 0.14, 0.86, 0.14, 0.86, 0.86, 0.14, 0.86, 0.14, 0.14],
				color,
				width
			)
			_line(canvas, box, [0.3, 0.5, 0.45, 0.66, 0.72, 0.34], color, width * 1.25)
		LOCK:
			var shackle := _arc_points(box, Vector2(0.5, 0.36), 0.17, PI, TAU)
			shackle.insert(0, _at(box, 0.33, 0.47))
			shackle.append(_at(box, 0.67, 0.47))
			canvas.draw_polyline(shackle, color, width, true)
			_line(
				canvas, box, [0.2, 0.47, 0.8, 0.47, 0.8, 0.88, 0.2, 0.88, 0.2, 0.47], color, width
			)
			_dot(canvas, box, 0.5, 0.64, color, width)
			_line(canvas, box, [0.5, 0.64, 0.5, 0.75], color, width)
		OUT_OF_ORDER:
			_dot(canvas, box, 0.5, 0.14, color, width)
			_line(canvas, box, [0.2, 0.44, 0.5, 0.14, 0.8, 0.44], color, width)
			_line(
				canvas,
				box,
				[0.12, 0.44, 0.88, 0.44, 0.88, 0.84, 0.12, 0.84, 0.12, 0.44],
				color,
				width
			)
			_line(canvas, box, [0.26, 0.78, 0.74, 0.5], color, width)


## A point given as fractions of box.
static func _at(box: Rect2, x: float, y: float) -> Vector2:
	return box.position + Vector2(x, y) * box.size.x


## Pairs of fractions as points in box.
static func _points(box: Rect2, coords: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index: int in range(0, coords.size(), 2):
		points.append(_at(box, coords[index], coords[index + 1]))
	return points


static func _line(
	canvas: CanvasItem, box: Rect2, coords: Array, color: Color, width: float
) -> void:
	var points := _points(box, coords)
	canvas.draw_polyline(points, color, width, true)
	# Round the joints and ends, so thick strokes look inked rather than cut.
	for point: Vector2 in points:
		canvas.draw_circle(point, width * 0.5, color, true, -1.0, true)


static func _circle(
	canvas: CanvasItem, box: Rect2, x: float, y: float, radius: float, color: Color, width: float
) -> void:
	canvas.draw_arc(
		_at(box, x, y), radius * box.size.x, 0.0, TAU, ARC_POINTS * 2, color, width, true
	)


static func _dot(
	canvas: CanvasItem, box: Rect2, x: float, y: float, color: Color, width: float
) -> void:
	canvas.draw_circle(_at(box, x, y), width * 0.75, color, true, -1.0, true)


static func _arc_points(
	box: Rect2, centre: Vector2, radius: float, from_angle: float, to_angle: float
) -> PackedVector2Array:
	var points := PackedVector2Array()
	for step: int in ARC_POINTS + 1:
		var angle := lerpf(from_angle, to_angle, float(step) / ARC_POINTS)
		points.append(
			_at(box, centre.x, centre.y) + Vector2.from_angle(angle) * radius * box.size.x
		)
	return points
