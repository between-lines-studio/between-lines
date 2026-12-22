class_name PredictionInputDialog
extends PanelContainer

## Compact modal dialog that opens when the player presses [E] on an
## interactable floor object to enter and save a predicted value before
## activating the RUN Console.

signal prediction_confirmed(object_id: StringName, raw_value: String)
signal prediction_cleared(object_id: StringName)
signal dialog_cancelled

const COLOR_PAPER := Color(0.96, 0.93, 0.85, 0.98)
const COLOR_BORDER := Color(0.42, 0.27, 0.16, 1.0)
const COLOR_INK := Color(0.22, 0.14, 0.09, 1.0)
const COLOR_SUBTLE := Color(0.45, 0.34, 0.24, 1.0)

var _active_object_id: StringName = &""
var _title_label: Label = null
var _hint_label: Label = null
var _value_input: LineEdit = null
var _confirm_button: Button = null
var _clear_button: Button = null
var _cancel_button: Button = null


func _ready() -> void:
	_build_layout()
	visible = false


func open_for_target(
	object_id: StringName,
	object_label: String,
	current_value_text: String = "",
	value_type_hint: String = ""
) -> void:
	if _title_label == null:
		_build_layout()
	_active_object_id = object_id
	_title_label.text = "Predict Value: %s" % object_label
	var type_suffix := " (%s)" % value_type_hint if not value_type_hint.is_empty() else ""
	_hint_label.text = (
		"Enter the predicted value%s, then confirm before pressing RUN." % type_suffix
	)
	_value_input.text = current_value_text
	_clear_button.disabled = current_value_text.is_empty()
	visible = true
	_value_input.grab_focus()
	_value_input.select_all()


func close_dialog() -> void:
	_active_object_id = &""
	visible = false


func get_active_object_id() -> StringName:
	return _active_object_id


func _build_layout() -> void:
	if _title_label != null:
		return

	custom_minimum_size = Vector2(380.0, 176.0)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = COLOR_PAPER
	panel_style.border_color = COLOR_BORDER
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(10)
	panel_style.content_margin_left = 18.0
	panel_style.content_margin_top = 14.0
	panel_style.content_margin_right = 18.0
	panel_style.content_margin_bottom = 14.0
	add_theme_stylebox_override(&"panel", panel_style)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 10)
	add_child(vbox)

	_title_label = Label.new()
	_title_label.add_theme_color_override(&"font_color", COLOR_INK)
	_title_label.add_theme_font_size_override(&"font_size", 20)
	vbox.add_child(_title_label)

	_hint_label = Label.new()
	_hint_label.add_theme_color_override(&"font_color", COLOR_SUBTLE)
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_hint_label)

	_value_input = LineEdit.new()
	_value_input.placeholder_text = "e.g. 2"
	_value_input.text_submitted.connect(_on_input_submitted)
	vbox.add_child(_value_input)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override(&"separation", 8)
	vbox.add_child(buttons)

	_clear_button = Button.new()
	_clear_button.text = "Clear"
	_clear_button.pressed.connect(_on_clear_pressed)
	buttons.add_child(_clear_button)

	_cancel_button = Button.new()
	_cancel_button.text = "Cancel"
	_cancel_button.pressed.connect(_on_cancel_pressed)
	buttons.add_child(_cancel_button)

	_confirm_button = Button.new()
	_confirm_button.text = "Confirm"
	_confirm_button.pressed.connect(_on_confirm_pressed)
	buttons.add_child(_confirm_button)


func _on_input_submitted(_text: String) -> void:
	_on_confirm_pressed()


func _on_confirm_pressed() -> void:
	if _active_object_id == &"":
		return
	var trimmed := _value_input.text.strip_edges()
	if trimmed.is_empty():
		return
	var target_object_id := _active_object_id
	close_dialog()
	prediction_confirmed.emit(target_object_id, trimmed)


func _on_clear_pressed() -> void:
	if _active_object_id == &"":
		return
	var target_object_id := _active_object_id
	close_dialog()
	prediction_cleared.emit(target_object_id)


func _on_cancel_pressed() -> void:
	close_dialog()
	dialog_cancelled.emit()
