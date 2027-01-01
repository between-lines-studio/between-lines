@tool
extends VBoxContainer
## Runtime and Inspector previews share the same themed, data-driven answer rows.

signal submitted(choice_id: String)

var _group := ButtonGroup.new()

@onready var _submit: Button = %Submit


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_group.pressed.connect(_select_choice)
	_submit.pressed.connect(_submit_choice)


func present(choices: Dictionary) -> void:
	for button in _group.get_buttons():
		button.button_group = null
		remove_child(button)
		button.queue_free()
	_submit.disabled = true
	_submit.show()
	for choice_id: String in choices:
		var button := Button.new()
		button.name = choice_id
		button.text = "%s.  %s" % [choice_id, choices[choice_id].text]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.toggle_mode = true
		button.button_group = _group
		add_child(button)
		var status := Label.new()
		status.name = "Status"
		status.mouse_filter = Control.MOUSE_FILTER_IGNORE
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		status.theme_type_variation = &"ExplainStatus"
		button.add_child(status)
		status.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_child(_submit, -1)
	if not Engine.is_editor_hint() and not choices.is_empty():
		get_child(0).grab_focus()


func _select_choice(selected: BaseButton) -> void:
	for button in _group.get_buttons():
		button.get_node("Status").text = "SELECTED" if button == selected else ""
	_submit.disabled = false


func _submit_choice() -> void:
	var selected := _group.get_pressed_button()
	if selected != null:
		submitted.emit(String(selected.name))


func show_result(correct_id: String, chosen_id: String) -> void:
	_submit.hide()
	for button in _group.get_buttons():
		button.disabled = true
		var status: Label = button.get_node("Status")
		status.text = ""
		if button.name == correct_id:
			status.text = "CORRECT"
			button.theme_type_variation = &"ExplainRight"
		elif button.name == chosen_id:
			status.text = "YOUR CHOICE"
			button.theme_type_variation = &"ExplainWrong"
