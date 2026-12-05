class_name OfficeMenuActionList
extends Control

signal action_selected(action: StringName)
signal click_requested

@export var menu_items: Array[Dictionary] = [
	{"caption": "NEW GAME", "action": &"play", "primary": true},
	{"caption": "LEVELS", "action": &"levels", "primary": false},
	{"caption": "HOW TO PLAY", "action": &"how_to_play", "primary": false},
	{"caption": "ACHIEVEMENTS", "action": &"achievements", "primary": false},
	{"caption": "ABOUT", "action": &"about", "primary": false},
	{"caption": "EXIT", "action": &"exit", "primary": false},
]

var _button_stack: VBoxContainer


func _ready() -> void:
	_button_stack = VBoxContainer.new()
	_button_stack.name = "ButtonStack"
	add_child(_button_stack)
	_build_buttons()


func apply_layout(content_size: Vector2, scale_factor: float) -> void:
	if _button_stack == null:
		return
	size = content_size
	_button_stack.position = Vector2.ZERO
	_button_stack.size = size
	_button_stack.add_theme_constant_override(&"separation", roundi(6.0 * scale_factor))
	for button: OfficePaperButton in _button_stack.get_children():
		button.custom_minimum_size.y = 44.0 * scale_factor
		button.add_theme_font_size_override(&"font_size", maxi(12, roundi(17.0 * scale_factor)))


func focus_first_action() -> void:
	if _button_stack != null and _button_stack.get_child_count() > 0:
		(_button_stack.get_child(0) as Control).grab_focus()


func set_actions(items: Array[Dictionary]) -> void:
	menu_items = items.duplicate(true)
	if _button_stack == null:
		return
	for button: Node in _button_stack.get_children():
		_button_stack.remove_child(button)
		button.queue_free()
	_build_buttons()


func _build_buttons() -> void:
	for item: Dictionary in menu_items:
		var button := OfficePaperButton.new()
		button.text = str(item.get("caption", ""))
		button.action_id = StringName(item.get("action", ""))
		button.primary = bool(item.get("primary", false))
		button.activated.connect(_forward_action)
		button.click_requested.connect(_forward_click)
		_button_stack.add_child(button)


func _forward_action(action: StringName) -> void:
	action_selected.emit(action)


func _forward_click() -> void:
	click_requested.emit()
