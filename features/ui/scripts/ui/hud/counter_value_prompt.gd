class_name CounterValuePrompt
extends PanelContainer

## Asks the player for a counter's new value. Digits only; Enter sets it, Esc cancels.

signal value_submitted(object_id: StringName, value: int)
signal closed

const MAX_DIGITS := 2

var _object_id: StringName = &""

@onready var _title: Label = %Title
@onready var _field: LineEdit = %Field


func _ready() -> void:
	visible = false
	_field.max_length = MAX_DIGITS
	_field.text_changed.connect(_on_text_changed)
	_field.text_submitted.connect(_on_text_submitted)


func open(object_id: StringName, label: String, current_value: int) -> void:
	_object_id = object_id
	_title.text = "Set %s" % label
	_field.text = str(current_value)
	visible = true
	_field.grab_focus()
	_field.select_all()


func is_open() -> bool:
	return visible


func close() -> void:
	if not visible:
		return
	visible = false
	_field.release_focus()
	closed.emit()


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if key_event.pressed and not key_event.echo and key_event.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()


func _on_text_changed(new_text: String) -> void:
	var digits := ""
	for character in new_text:
		if character >= "0" and character <= "9":
			digits += character
	if digits != new_text:
		_field.text = digits
		_field.caret_column = digits.length()


func _on_text_submitted(text: String) -> void:
	if text.is_empty():
		return
	var object_id := _object_id
	close()
	value_submitted.emit(object_id, int(text))
