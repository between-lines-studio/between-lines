extends Control

const LanguageActivities = preload("res://features/learning/resources/language_activities.gd")
const LearningSession = preload("res://features/learning/scripts/learning/learning_session.gd")

const PAGE_BACKGROUND := Color("111827")
const PANEL_BACKGROUND := Color("1f2937")
const ACCENT := Color("60a5fa")
const TEXT_COLOR := Color("f9fafb")

var _session = LearningSession.new()
var _page: VBoxContainer


func _ready() -> void:
	_build_shell()
	_show_language_picker()


func _build_shell() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = PAGE_BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 0)
	panel.add_theme_stylebox_override("panel", _panel_style())
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 32)
	margin.add_theme_constant_override("margin_bottom", 32)
	panel.add_child(margin)

	_page = VBoxContainer.new()
	_page.add_theme_constant_override("separation", 16)
	margin.add_child(_page)


func _show_language_picker() -> void:
	_clear_page()
	_add_title("Choose your programming language")
	_add_body("Select a language to start tracing code.")
	for language in LanguageActivities.get_languages():
		var language_id: String = language.id
		var button := _make_button(language.label)
		button.pressed.connect(_start_language.bind(language_id))
		_page.add_child(button)


func _start_language(language_id: String) -> void:
	if _session.start(language_id):
		_show_activity()


func _show_activity() -> void:
	_clear_page()
	var activity := _session.current_activity()
	_add_title(LanguageActivities.get_language_label(_session.selected_language))
	_add_body(
		(
			"Activity %d of %d: %s"
			% [_session.activity_index() + 1, _session.activity_count(), activity.title]
		)
	)

	var code := TextEdit.new()
	code.custom_minimum_size = Vector2(0, 150)
	code.editable = false
	code.wrap_mode = TextEdit.LINE_WRAPPING_NONE
	code.text = activity.code
	code.add_theme_color_override("background_color", Color("0b1220"))
	code.add_theme_color_override("font_color", TEXT_COLOR)
	code.add_theme_font_size_override("font_size", 17)
	_page.add_child(code)

	_add_body(activity.question)
	var prediction := LineEdit.new()
	prediction.placeholder_text = "Your prediction"
	prediction.add_theme_font_size_override("font_size", 17)
	_page.add_child(prediction)

	var result_label := _make_label("")
	_page.add_child(result_label)
	var trace_box := VBoxContainer.new()
	trace_box.add_theme_constant_override("separation", 8)
	_page.add_child(trace_box)

	var submit := _make_button("Submit prediction")
	submit.pressed.connect(_show_trace.bind(prediction, result_label, trace_box))
	_page.add_child(submit)

	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 12)
	var next_label := "Finish activities" if _session.is_complete() else "Next activity"
	var next_button := _make_button(next_label)
	next_button.disabled = true
	next_button.pressed.connect(_advance_or_finish)
	navigation.add_child(next_button)
	var change_button := _make_button("Change language")
	change_button.pressed.connect(_show_language_picker)
	navigation.add_child(change_button)
	_page.add_child(navigation)
	result_label.set_meta("next_button", next_button)


func _show_trace(prediction: LineEdit, result_label: Label, trace_box: VBoxContainer) -> void:
	var result := _session.submit_prediction(prediction.text)
	if result.is_empty():
		return
	result_label.text = "Correct!" if result.is_correct else "Not quite. Answer: %s" % result.answer
	result_label.add_theme_color_override(
		"font_color", Color("86efac") if result.is_correct else Color("fca5a5")
	)
	trace_box.add_child(_make_body_label("Execution trace"))
	for step in result.trace:
		trace_box.add_child(_make_body_label("- %s" % step))
	result_label.get_meta("next_button").disabled = false


func _advance_or_finish() -> void:
	if _session.is_complete():
		_show_completion()
	elif _session.advance():
		_show_activity()


func _show_completion() -> void:
	_clear_page()
	_add_title("Activities complete")
	_add_body(
		(
			"You finished the %s tracing activities."
			% LanguageActivities.get_language_label(_session.selected_language)
		)
	)
	var restart := _make_button("Practice this language again")
	restart.pressed.connect(_start_language.bind(_session.selected_language))
	_page.add_child(restart)
	var change := _make_button("Choose another language")
	change.pressed.connect(_show_language_picker)
	_page.add_child(change)


func _clear_page() -> void:
	for child in _page.get_children():
		_page.remove_child(child)
		child.queue_free()


func _add_title(value: String) -> void:
	var label := _make_label(value)
	label.add_theme_font_size_override("font_size", 28)
	_page.add_child(label)


func _add_body(value: String) -> void:
	_page.add_child(_make_body_label(value))


func _make_body_label(value: String) -> Label:
	var label := _make_label(value)
	label.add_theme_font_size_override("font_size", 16)
	return label


func _make_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", TEXT_COLOR)
	return label


func _make_button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 48)
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", TEXT_COLOR)
	button.add_theme_color_override("font_hover_color", ACCENT)
	return button


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_BACKGROUND
	style.corner_radius_top_left = 16
	style.corner_radius_top_right = 16
	style.corner_radius_bottom_left = 16
	style.corner_radius_bottom_right = 16
	return style
