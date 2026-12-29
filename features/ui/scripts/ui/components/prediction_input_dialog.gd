class_name PredictionInputDialog
extends Control

## Reusable taped-memo modal input UI for INPUT_NEEDED office objects
## (e.g. GuestCounter, FormCounter, ChairCounter, TotalCounter).
## Matches OfficeConfirmMemo's cream card, dim backdrop, and typography.

signal prediction_confirmed(object_id: StringName, raw_value: String)
signal prediction_cleared(object_id: StringName)
signal dialog_cancelled

const CARD_WIDTH := 390.0
const DIM_ALPHA := 0.4
const DEFAULT_PLACEHOLDER := "e.g. 2"
const COLOR_PAPER := Color(0.96, 0.93, 0.85, 0.99)
const COLOR_BORDER := Color(0.42, 0.27, 0.16, 1.0)
const COLOR_INK := Color(0.22, 0.14, 0.09, 1.0)
const COLOR_SUBTLE := Color(0.45, 0.34, 0.24, 1.0)

var _active_object_id: StringName = &""
var _dim: ColorRect = null
var _title_label: Label = null
var _hint_label: Label = null
var _value_input: LineEdit = null
var _confirm_button: Button = null
var _cancel_button: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_layout()
	visible = false


func open_for_target(
	object_id: StringName,
	object_label: String,
	current_value_text: String = "",
	value_type_hint: String = "",
	placeholder_override: String = ""
) -> void:
	if _title_label == null:
		_build_layout()
	_active_object_id = object_id
	_title_label.text = object_label
	var type_suffix := " (%s)" % value_type_hint if not value_type_hint.is_empty() else ""
	_hint_label.text = "Enter a value%s and press Confirm." % type_suffix
	_value_input.placeholder_text = (
		placeholder_override if not placeholder_override.is_empty() else DEFAULT_PLACEHOLDER
	)
	_value_input.text = current_value_text
	visible = true
	_value_input.grab_focus()
	_value_input.select_all()


func close_dialog() -> void:
	_active_object_id = &""
	if _value_input != null:
		_value_input.release_focus()
	if is_inside_tree():
		get_viewport().gui_release_focus()
	visible = false


func get_active_object_id() -> StringName:
	return _active_object_id


func _build_layout() -> void:
	if _title_label != null:
		return

	_dim = ColorRect.new()
	_dim.name = "Dim"
	_dim.color = Color(OfficeUiStyle.SIDEBAR, DIM_ALPHA)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(_on_dim_input)
	add_child(_dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(CARD_WIDTH, 184.0)
	card.mouse_filter = Control.MOUSE_FILTER_STOP

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = COLOR_PAPER
	panel_style.border_color = COLOR_BORDER
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 22.0
	panel_style.content_margin_top = 18.0
	panel_style.content_margin_right = 22.0
	panel_style.content_margin_bottom = 18.0
	card.add_theme_stylebox_override(&"panel", panel_style)
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 10)
	card.add_child(vbox)

	_title_label = Label.new()
	_title_label.add_theme_color_override(&"font_color", COLOR_INK)
	_title_label.add_theme_font_size_override(&"font_size", 22)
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

	_cancel_button = Button.new()
	_cancel_button.text = "Cancel"
	_cancel_button.pressed.connect(_on_cancel_pressed)
	buttons.add_child(_cancel_button)

	_confirm_button = Button.new()
	_confirm_button.text = "Confirm"
	_confirm_button.pressed.connect(_on_confirm_pressed)
	buttons.add_child(_confirm_button)


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			_on_cancel_pressed()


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


func _on_cancel_pressed() -> void:
	close_dialog()
	dialog_cancelled.emit()
