extends Control

signal language_selected(language_id: String)
signal back_requested

const PAPER_BUTTON = preload("res://features/ui/scripts/ui/components/learning_task_button.gd")
const TaskSkin = preload("res://features/ui/scripts/ui/learning_task_skin.gd")
const DISPLAY_FONT = preload("res://features/ui/assets/fonts/fredoka.ttf")
const BODY_FONT = preload("res://features/ui/assets/fonts/nunito.ttf")

const INK := Color("#2b1d10")
const SIDEBAR := Color("#2b2219")
const CREAM := Color("#fbf3dc")

var _first_option: Button


func _ready() -> void:
	_build_screen()
	if _first_option != null:
		_first_option.grab_focus()


func _build_screen() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop := ColorRect.new()
	backdrop.color = SIDEBAR
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var folder := PanelContainer.new()
	folder.custom_minimum_size = Vector2(780, 350)
	folder.add_theme_stylebox_override("panel", TaskSkin.panel_style(&"paper"))
	center.add_child(folder)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	folder.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 20)
	margin.add_child(layout)
	layout.add_child(_make_label("Choose a language", 32, INK, true))

	var options := HBoxContainer.new()
	options.add_theme_constant_override("separation", 18)
	options.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(options)
	var python_option := _make_option("PYTHON", "python")
	var javascript_option := _make_option("JAVASCRIPT / TYPESCRIPT", "javascript_typescript")
	options.add_child(python_option)
	options.add_child(javascript_option)
	_first_option = python_option.get_meta("select_button") as Button

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	layout.add_child(footer)
	var footer_spacer := Control.new()
	footer_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(footer_spacer)
	var back_button := PAPER_BUTTON.new()
	back_button.text = "OFFICE"
	back_button.set("task_variant", &"secondary")
	back_button.custom_minimum_size = Vector2(120, 44)
	back_button.pressed.connect(func() -> void: back_requested.emit())
	footer.add_child(back_button)


func _make_option(title: String, language_id: String) -> PanelContainer:
	var option := VBoxContainer.new()
	option.alignment = BoxContainer.ALIGNMENT_CENTER
	option.add_theme_constant_override("separation", 16)
	option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var title_label := _make_label(title, 22, INK, true)
	option.add_child(title_label)
	var choose := PAPER_BUTTON.new()
	choose.text = "SELECT"
	var button_variant := &"language_python" if language_id == "python" else &"language"
	choose.set("task_variant", button_variant)
	choose.custom_minimum_size = Vector2(0, 52)
	choose.pressed.connect(_emit_selection.bind(language_id))
	option.add_child(choose)
	var backing := PanelContainer.new()
	backing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	backing.size_flags_vertical = Control.SIZE_EXPAND_FILL
	backing.add_theme_stylebox_override("panel", TaskSkin.panel_style(&"card"))
	var inner := MarginContainer.new()
	inner.add_theme_constant_override("margin_left", 20)
	inner.add_theme_constant_override("margin_right", 20)
	inner.add_theme_constant_override("margin_top", 16)
	inner.add_theme_constant_override("margin_bottom", 16)
	backing.add_child(inner)
	inner.add_child(option)
	backing.set_meta("select_button", choose)
	return backing


func _emit_selection(language_id: String) -> void:
	language_selected.emit(language_id)


func _make_label(value: String, font_size: int, color: Color, display := false) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", DISPLAY_FONT if display else BODY_FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		back_requested.emit()
