@tool
class_name OfficeIconView
extends Control

## One OfficeIcons icon as a control, for places outside a button: the ID card's photo and
## the floor record's state glyphs. It ignores the mouse.

@export var icon_id: StringName:
	set(value):
		icon_id = value
		queue_redraw()
@export var color := OfficeUiStyle.INK:
	set(value):
		color = value
		queue_redraw()
@export var line_width := 2.0:
	set(value):
		line_width = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


static func create(icon: StringName, side: float, width: float) -> OfficeIconView:
	var view := OfficeIconView.new()
	view.icon_id = icon
	view.line_width = width
	view.custom_minimum_size = Vector2(side, side)
	view.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return view


func _draw() -> void:
	OfficeIcons.draw(self, icon_id, Rect2(Vector2.ZERO, size), color, line_width)
