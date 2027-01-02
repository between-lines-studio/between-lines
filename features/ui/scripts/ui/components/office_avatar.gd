@tool
class_name OfficeAvatar
extends Control

## The procedural profile avatar: a cream circle with a 2 px ink ring and an ink icon inside
## (the person, or a plus when there is no profile yet). Profiles carry no picture, so every
## profile shares it. It ignores the mouse.

const DIAMETER := 28.0
const LARGE_TEXT_DIAMETER := 32.0
const RING_WIDTH := 2.0
## The icon fills this fraction of the circle: 18 px in a 28 px circle.
const ICON_FRACTION := 0.64
const ICON_LINE := 2.0

@export var icon_id := OfficeIcons.PERSON:
	set(value):
		icon_id = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


## A view diameter px across: 28, or 32 with large text.
static func create(icon: StringName, large_text: bool) -> OfficeAvatar:
	var avatar := OfficeAvatar.new()
	avatar.icon_id = icon
	avatar.set_large_text(large_text)
	return avatar


static func diameter_for(large_text: bool) -> float:
	return LARGE_TEXT_DIAMETER if large_text else DIAMETER


## Draws the avatar centred on centre.
static func draw_avatar(
	canvas: CanvasItem, centre: Vector2, diameter: float, icon: StringName
) -> void:
	var radius := diameter * 0.5
	canvas.draw_circle(centre, radius, OfficeUiStyle.CREAM, true, -1.0, true)
	canvas.draw_circle(
		centre, radius - RING_WIDTH * 0.5, OfficeUiStyle.INK, false, RING_WIDTH, true
	)
	var side := roundf(diameter * ICON_FRACTION)
	var icon_rect := Rect2(centre - Vector2(side, side) * 0.5, Vector2(side, side))
	OfficeIcons.draw(canvas, icon, icon_rect, OfficeUiStyle.INK, ICON_LINE)


func set_large_text(enabled: bool) -> void:
	var side := diameter_for(enabled)
	custom_minimum_size = Vector2(side, side)
	queue_redraw()


func _draw() -> void:
	var side := minf(size.x, size.y)
	draw_avatar(self, size * 0.5, side, icon_id)
