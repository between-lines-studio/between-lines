class_name MapLegend
extends Control

## The see-through overlay that explains the map's colours and signs. The LEGEND button,
## L or controller Y opens and closes it. The X, Esc or B, or a click anywhere also closes it.

var _focus_before: Control

@onready var _close_button: Button = %CloseButton


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func open() -> void:
	_focus_before = get_viewport().gui_get_focus_owner()
	visible = true
	_close_button.grab_focus()


func close() -> void:
	visible = false
	if _focus_before != null:
		_focus_before.grab_focus()


func _on_shade_input(event: InputEvent) -> void:
	if OfficeUiStyle.is_left_press(event):
		close()
