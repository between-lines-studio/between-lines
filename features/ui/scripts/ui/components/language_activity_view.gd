extends Control

signal prediction_submitted(prediction: String)
signal next_requested
signal finish_requested
signal restart_requested
signal change_language_requested
signal office_requested

const TASK_BUTTON = preload("res://features/ui/scripts/ui/components/learning_task_button.gd")
const TaskSkin = preload("res://features/ui/scripts/ui/learning_task_skin.gd")
const DISPLAY_FONT = preload("res://features/ui/assets/fonts/fredoka.ttf")
const BODY_FONT = preload("res://features/ui/assets/fonts/nunito.ttf")

const INK := Color("#2b1d10")
const CREAM := Color("#fbf3dc")
const PAPER_EDGE := Color("#c9a86a")
const TAPE := Color("#f5c842")
const STAMP_RED := Color("#c0392b")
const STAMP_GREEN := Color("#2f7a3f")

var _activity_title: Label
var _activity_counter: Label
var _language_badge: Label
var _question_label: Label
var _prediction_input: LineEdit
var _feedback_panel: PanelContainer
var _feedback_label: Label
var _next_button: Button
var _code_rows: VBoxContainer
var _variables_row: HFlowContainer
var _trace_panel: PanelContainer
var _trace_message: Label
var _trace_counter: Label
var _trace_previous: Button
var _trace_next: Button
var _sidebar: PanelContainer

var _code_lines: Array[String] = []
var _trace_steps: Array[Dictionary] = []
var _labels: Array[Label] = []
var _code_font: Font
var _trace_index := -1
var _is_completed := false
var _is_last_activity := false


func _ready() -> void:
	var system_code_font := SystemFont.new()
	system_code_font.font_names = PackedStringArray(["monospace"])
	_code_font = system_code_font
	_build_screen()


func show_activity(activity: Dictionary, index: int, count: int, selected_language: String) -> void:
	_is_completed = false
	_is_last_activity = index + 1 >= count
	_activity_title.text = str(activity.get("title", "Code trace"))
	_activity_counter.text = "ACTIVITY %d / %d" % [index + 1, count]
	_language_badge.text = "%s  /  %s" % [selected_language, str(activity.example_language)]
	_question_label.text = str(activity.get("question", "What happens when this code runs?"))
	_prediction_input.clear()
	_prediction_input.visible = true
	_prediction_input.editable = true
	_set_feedback("WAITING FOR YOUR PREDICTION", Color("#2f6f85"))
	_next_button.disabled = true
	_next_button.text = "FINISH ACTIVITIES" if _is_last_activity else "NEXT ACTIVITY"
	_trace_steps.clear()
	_trace_index = -1
	_trace_panel.visible = false
	_code_lines.clear()
	for line_value in str(activity.get("code", "")).split("\n"):
		_code_lines.append(str(line_value))
	_render_code(-1)
	_render_variables({})
	_prediction_input.grab_focus()


func show_result(result: Dictionary) -> void:
	var is_correct := bool(result.get("is_correct", false))
	var answer := str(result.get("answer", ""))
	if is_correct:
		_set_feedback("[OK] APPROVED  /  Your prediction matches the output.", STAMP_GREEN)
	else:
		_set_feedback("[X] REVIEW  /  The program prints %s." % answer, STAMP_RED)
	_trace_steps.clear()
	for trace_step in result.get("trace", []):
		if trace_step is Dictionary:
			var trace_dictionary: Dictionary = trace_step
			_trace_steps.append(trace_dictionary.duplicate(true))
	_trace_index = 0 if not _trace_steps.is_empty() else -1
	_trace_panel.visible = not _trace_steps.is_empty()
	_next_button.disabled = false
	if not _trace_steps.is_empty():
		_render_trace_step()
	_next_button.grab_focus()


func show_completion(language_label: String) -> void:
	_is_completed = true
	_activity_title.text = "Request complete"
	_activity_counter.text = "SESSION FILED"
	_question_label.text = "You finished both activities in the %s session." % language_label
	_prediction_input.editable = false
	_prediction_input.visible = false
	_set_feedback("[OK] FILED  /  SESSION COMPLETE", STAMP_GREEN)
	_next_button.text = "PRACTICE AGAIN"
	_next_button.disabled = false
	_trace_panel.visible = false
	_next_button.grab_focus()


func _build_screen() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("#6b5a45")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 16)
	margin.add_child(columns)
	columns.add_child(_build_sidebar())
	columns.add_child(_build_workspace())
	_apply_responsive_layout()
	resized.connect(_apply_responsive_layout)


func _build_sidebar() -> PanelContainer:
	var sidebar := PanelContainer.new()
	_sidebar = sidebar
	sidebar.custom_minimum_size.x = 360
	sidebar.add_theme_stylebox_override("panel", TaskSkin.panel_style(&"sidebar"))
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	sidebar.add_child(margin)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)
	content.add_child(_make_label("BYTEWORKS INC.  /  REQUEST MEMO", 13, TAPE, true))
	_activity_title = _make_label("Read the Work Queue", 27, CREAM, true)
	content.add_child(_activity_title)
	_activity_counter = _make_label("ACTIVITY 1 / 2", 13, Color("#e3c896"), true)
	content.add_child(_activity_counter)

	var memo := PanelContainer.new()
	memo.add_theme_stylebox_override("panel", TaskSkin.panel_style(&"paper"))
	content.add_child(memo)
	var memo_margin := MarginContainer.new()
	memo_margin.add_theme_constant_override("margin_left", 14)
	memo_margin.add_theme_constant_override("margin_right", 14)
	memo_margin.add_theme_constant_override("margin_top", 12)
	memo_margin.add_theme_constant_override("margin_bottom", 12)
	memo.add_child(memo_margin)
	var memo_content := VBoxContainer.new()
	memo_content.add_theme_constant_override("separation", 6)
	memo_margin.add_child(memo_content)
	memo_content.add_child(_make_label("DIRECTOR'S REQUEST", 12, Color("#8a5a34"), true))
	_question_label = _make_label("What happens when this code runs?", 16, INK)
	_question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	memo_content.add_child(_question_label)

	_prediction_input = LineEdit.new()
	_prediction_input.placeholder_text = "Type your prediction"
	_prediction_input.custom_minimum_size.y = 44
	_prediction_input.add_theme_font_override("font", BODY_FONT)
	_prediction_input.add_theme_font_size_override("font_size", 16)
	_prediction_input.add_theme_color_override("font_color", INK)
	_prediction_input.add_theme_color_override("font_placeholder_color", Color("#6b5a45"))
	_prediction_input.add_theme_stylebox_override("normal", _line_edit_style())
	_prediction_input.add_theme_stylebox_override("focus", _line_edit_focus_style())
	_prediction_input.text_submitted.connect(_submit_prediction)
	content.add_child(_prediction_input)

	_feedback_panel = PanelContainer.new()
	_feedback_panel.add_theme_stylebox_override("panel", TaskSkin.panel_style(&"language"))
	content.add_child(_feedback_panel)
	var feedback_margin := MarginContainer.new()
	feedback_margin.add_theme_constant_override("margin_left", 10)
	feedback_margin.add_theme_constant_override("margin_right", 10)
	feedback_margin.add_theme_constant_override("margin_top", 6)
	feedback_margin.add_theme_constant_override("margin_bottom", 6)
	_feedback_panel.add_child(feedback_margin)
	_feedback_label = _make_label("WAITING FOR YOUR PREDICTION", 13, CREAM, true)
	_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback_margin.add_child(_feedback_label)
	var submit := _make_button("SUBMIT PREDICTION", &"run")
	submit.pressed.connect(_submit_current_prediction)
	content.add_child(submit)

	_next_button = _make_button("NEXT ACTIVITY", &"next")
	_next_button.disabled = true
	_next_button.pressed.connect(_request_next)
	content.add_child(_next_button)
	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 8)
	var language_button := _make_button("CHANGE LANGUAGE", &"language")
	language_button.pressed.connect(func() -> void: change_language_requested.emit())
	navigation.add_child(language_button)
	var office_button := _make_button("OFFICE", &"secondary")
	office_button.pressed.connect(func() -> void: office_requested.emit())
	navigation.add_child(office_button)
	content.add_child(navigation)
	return sidebar


func _build_workspace() -> PanelContainer:
	var workspace := PanelContainer.new()
	workspace.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	workspace.add_theme_stylebox_override("panel", TaskSkin.panel_style(&"kraft"))
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	workspace.add_child(margin)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	content.add_child(header)
	header.add_child(_make_label("WORK QUEUE CODE", 17, INK, true))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var language_tag := PanelContainer.new()
	language_tag.add_theme_stylebox_override("panel", TaskSkin.panel_style(&"language"))
	header.add_child(language_tag)
	var tag_margin := MarginContainer.new()
	tag_margin.add_theme_constant_override("margin_left", 8)
	tag_margin.add_theme_constant_override("margin_right", 8)
	tag_margin.add_theme_constant_override("margin_top", 3)
	tag_margin.add_theme_constant_override("margin_bottom", 3)
	language_tag.add_child(tag_margin)
	_language_badge = _make_label("PYTHON", 12, CREAM, true)
	_language_badge.autowrap_mode = TextServer.AUTOWRAP_OFF
	_language_badge.custom_minimum_size.x = 260
	tag_margin.add_child(_language_badge)

	var code_card := PanelContainer.new()
	code_card.custom_minimum_size.y = 270
	code_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	code_card.add_theme_stylebox_override("panel", TaskSkin.panel_style(&"chalk"))
	content.add_child(code_card)
	var code_margin := MarginContainer.new()
	code_margin.add_theme_constant_override("margin_left", 14)
	code_margin.add_theme_constant_override("margin_right", 14)
	code_margin.add_theme_constant_override("margin_top", 14)
	code_margin.add_theme_constant_override("margin_bottom", 12)
	code_card.add_child(code_margin)
	var code_content := VBoxContainer.new()
	code_content.add_theme_constant_override("separation", 10)
	code_margin.add_child(code_content)
	var code_scroll := ScrollContainer.new()
	code_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	code_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	code_scroll.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	code_content.add_child(code_scroll)
	_code_rows = VBoxContainer.new()
	_code_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_code_rows.add_theme_constant_override("separation", 2)
	code_scroll.add_child(_code_rows)

	var variables := PanelContainer.new()
	variables.add_theme_stylebox_override("panel", TaskSkin.panel_style(&"card"))
	code_content.add_child(variables)
	var variable_margin := MarginContainer.new()
	variable_margin.add_theme_constant_override("margin_left", 10)
	variable_margin.add_theme_constant_override("margin_right", 10)
	variable_margin.add_theme_constant_override("margin_top", 6)
	variable_margin.add_theme_constant_override("margin_bottom", 6)
	variables.add_child(variable_margin)
	var variable_content := VBoxContainer.new()
	variable_content.add_theme_constant_override("separation", 4)
	variable_margin.add_child(variable_content)
	variable_content.add_child(_make_label("VARIABLE BOARD", 12, INK, true))
	_variables_row = HFlowContainer.new()
	_variables_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_variables_row.add_theme_constant_override("h_separation", 12)
	variable_content.add_child(_variables_row)

	_trace_panel = PanelContainer.new()
	_trace_panel.custom_minimum_size.y = 180
	_trace_panel.add_theme_stylebox_override("panel", TaskSkin.panel_style(&"paper"))
	_trace_panel.visible = false
	content.add_child(_trace_panel)
	var trace_margin := MarginContainer.new()
	trace_margin.add_theme_constant_override("margin_left", 14)
	trace_margin.add_theme_constant_override("margin_right", 14)
	trace_margin.add_theme_constant_override("margin_top", 10)
	trace_margin.add_theme_constant_override("margin_bottom", 10)
	_trace_panel.add_child(trace_margin)
	var trace_content := VBoxContainer.new()
	trace_content.add_theme_constant_override("separation", 8)
	trace_margin.add_child(trace_content)
	var trace_header := HBoxContainer.new()
	trace_header.add_theme_constant_override("separation", 8)
	trace_content.add_child(trace_header)
	trace_header.add_child(_make_label("EXECUTION TRACE", 14, INK, true))
	var trace_spacer := Control.new()
	trace_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	trace_header.add_child(trace_spacer)
	_trace_counter = _make_label("STEP 0 / 0", 12, Color("#8a5a34"), true)
	trace_header.add_child(_trace_counter)
	_trace_message = _make_label("Submit a prediction to inspect the run.", 15, INK)
	_trace_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	trace_content.add_child(_trace_message)
	var trace_navigation := HBoxContainer.new()
	trace_navigation.add_theme_constant_override("separation", 8)
	_trace_previous = _make_button("PREVIOUS STEP", &"secondary")
	_trace_previous.pressed.connect(_previous_trace_step)
	trace_navigation.add_child(_trace_previous)
	_trace_next = _make_button("NEXT STEP", &"next")
	_trace_next.pressed.connect(_next_trace_step)
	trace_navigation.add_child(_trace_next)
	trace_content.add_child(trace_navigation)
	return workspace


func _apply_responsive_layout() -> void:
	if not is_instance_valid(_activity_title):
		return
	var scale_factor := clampf(minf(size.y / 720.0, size.x / 1280.0), 0.85, 1.15)
	_sidebar.custom_minimum_size.x = 420 if size.x >= 1600.0 else 360
	for label in _labels:
		var base_size := int(label.get_meta(&"base_font_size", 14))
		label.add_theme_font_size_override(&"font_size", maxi(12, roundi(base_size * scale_factor)))
	_prediction_input.add_theme_font_size_override(&"font_size", roundi(16.0 * scale_factor))


func _render_code(active_line: int) -> void:
	for child in _code_rows.get_children():
		_code_rows.remove_child(child)
		child.queue_free()
	for line_index in _code_lines.size():
		var line_panel := PanelContainer.new()
		line_panel.custom_minimum_size.y = 30
		line_panel.add_theme_stylebox_override(
			"panel", _active_line_style() if line_index == active_line else _quiet_line_style()
		)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var marker := ColorRect.new()
		marker.custom_minimum_size.x = 4
		marker.color = TAPE if line_index == active_line else Color.TRANSPARENT
		row.add_child(marker)
		var number := _make_label("%02d" % (line_index + 1), 14, Color("#c9a86a"))
		number.custom_minimum_size.x = 28
		row.add_child(number)
		var code_label := _make_label(_code_lines[line_index], 16, CREAM)
		code_label.add_theme_font_override(&"font", _code_font)
		code_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		code_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(code_label)
		line_panel.add_child(row)
		_code_rows.add_child(line_panel)


func _render_variables(variables: Dictionary) -> void:
	for child in _variables_row.get_children():
		_variables_row.remove_child(child)
		child.queue_free()
	if variables.is_empty():
		_variables_row.add_child(_make_label("No values recorded yet.", 14, INK))
		return
	for variable_key in variables.keys():
		var variable_name := str(variable_key)
		var variable_value := str(variables.get(variable_key, ""))
		_variables_row.add_child(
			_make_label("%s = %s" % [variable_name, variable_value], 14, INK, true)
		)


func _render_trace_step() -> void:
	if _trace_index < 0 or _trace_index >= _trace_steps.size():
		return
	var step: Dictionary = _trace_steps[_trace_index]
	var line_index := int(step.get("line", -1))
	var variables: Dictionary = step.get("variables", {})
	_trace_message.text = str(step.get("message", "Execution step"))
	_trace_counter.text = "STEP %d / %d" % [_trace_index + 1, _trace_steps.size()]
	_trace_previous.disabled = _trace_index == 0
	_trace_next.disabled = _trace_index == _trace_steps.size() - 1
	_render_code(line_index)
	_render_variables(variables)


func _submit_current_prediction() -> void:
	_submit_prediction(_prediction_input.text)


func _submit_prediction(prediction: String) -> void:
	prediction_submitted.emit(prediction)


func _request_next() -> void:
	if _is_completed:
		restart_requested.emit()
	elif _is_last_activity:
		finish_requested.emit()
	else:
		next_requested.emit()


func _previous_trace_step() -> void:
	_trace_index = maxi(0, _trace_index - 1)
	_render_trace_step()


func _next_trace_step() -> void:
	_trace_index = mini(_trace_steps.size() - 1, _trace_index + 1)
	_render_trace_step()


func _set_feedback(message: String, color: Color) -> void:
	_feedback_label.text = message
	_feedback_panel.add_theme_stylebox_override("panel", _feedback_style(color))


func _make_button(caption: String, variant: StringName) -> Button:
	var button := TASK_BUTTON.new()
	button.text = caption
	button.set("task_variant", variant)
	button.custom_minimum_size = Vector2(0, 44)
	button.add_theme_font_size_override(&"font_size", 15)
	return button


func _make_label(caption: String, font_size: int, color: Color, display := false) -> Label:
	var label := Label.new()
	label.text = caption
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.add_theme_font_override(&"font", DISPLAY_FONT if display else BODY_FONT)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.set_meta(&"base_font_size", font_size)
	_labels.append(label)
	return label


func _feedback_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = INK
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	return style


func _line_edit_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = CREAM
	style.border_color = PAPER_EDGE
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10
	style.content_margin_right = 10
	return style


func _line_edit_focus_style() -> StyleBoxFlat:
	var style := _line_edit_style()
	style.border_color = INK
	style.set_border_width_all(2)
	style.shadow_color = TAPE
	style.shadow_size = 3
	style.shadow_offset = Vector2.ZERO
	return style


func _active_line_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(TAPE, 0.18)
	style.set_corner_radius_all(2)
	return style


func _quiet_line_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color.TRANSPARENT
	return style


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		change_language_requested.emit()
