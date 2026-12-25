class_name ActionOrderSidebar
extends Control

## Right-hand sidebar displaying the player's recorded action order (1, 2, 3...)
## aligned at the same level as the left snippet sidebar and toggled via TAB.

const BG_PAPER := Color(0.96, 0.93, 0.85, 0.96)
const BG_HEADER := Color(0.24, 0.14, 0.07, 0.96)
const BG_ROW := Color(0.92, 0.87, 0.77, 0.95)
const BG_BADGE := Color(0.16, 0.56, 0.52, 0.96)
const BORDER_INK := Color(0.35, 0.20, 0.09, 0.90)
const TEXT_INK := Color(0.22, 0.13, 0.07, 1.0)
const TEXT_MUTED := Color(0.45, 0.36, 0.28, 1.0)
const TEXT_LIGHT := Color(0.98, 0.94, 0.86, 1.0)

const SLIDE_DURATION := 0.22
const RIGHT_MARGIN := 16.0

var _steps_container: VBoxContainer = null
var _empty_label: Label = null
var _slide_tween: Tween = null
var _is_open: bool = false


func _ready() -> void:
	name = "ActionOrderSidebar"
	anchor_left = 0.72
	anchor_top = 0.0
	anchor_right = 1.0
	anchor_bottom = 1.0
	offset_top = 64.0
	offset_right = -RIGHT_MARGIN
	offset_bottom = -16.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_layout()
	set_steps([])
	resized.connect(_snap_to_slide_state)
	call_deferred(&"_snap_to_slide_state")


func set_panel_visible(is_open: bool, animate: bool = true) -> void:
	_is_open = is_open
	mouse_filter = Control.MOUSE_FILTER_STOP if is_open else Control.MOUSE_FILTER_IGNORE
	if not is_inside_tree():
		return
	var target_x := _target_x_for_state(is_open)
	if not animate:
		if _slide_tween != null:
			_slide_tween.kill()
		position.x = target_x
		return
	if _slide_tween != null:
		_slide_tween.kill()
	_slide_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_property(self, "position:x", target_x, SLIDE_DURATION)


func _snap_to_slide_state() -> void:
	if _slide_tween != null and _slide_tween.is_running():
		return
	position.x = _target_x_for_state(_is_open)


func _target_x_for_state(is_open: bool) -> float:
	var viewport_width := get_viewport_rect().size.x
	if viewport_width <= 0.0:
		return position.x
	if is_open:
		return viewport_width - size.x - RIGHT_MARGIN
	return viewport_width + RIGHT_MARGIN


func set_steps(steps: Array[Dictionary]) -> void:
	if _steps_container == null:
		return
	for child in _steps_container.get_children():
		child.queue_free()

	if _empty_label != null:
		_empty_label.visible = steps.is_empty()

	for step_entry in steps:
		var step_num := int(step_entry.get("step", 0))
		var row_text := String(step_entry.get("text", ""))
		_steps_container.add_child(_create_step_row(step_num, row_text))


func _build_layout() -> void:
	var card := PanelContainer.new()
	card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = BG_PAPER
	card_style.border_color = BORDER_INK
	card_style.set_border_width_all(2)
	card_style.set_corner_radius_all(10)
	card.add_theme_stylebox_override("panel", card_style)
	add_child(card)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	card.add_child(outer)

	var header_panel := PanelContainer.new()
	var header_style := StyleBoxFlat.new()
	header_style.bg_color = BG_HEADER
	header_style.corner_radius_top_left = 8
	header_style.corner_radius_top_right = 8
	header_style.content_margin_left = 14.0
	header_style.content_margin_right = 14.0
	header_style.content_margin_top = 10.0
	header_style.content_margin_bottom = 10.0
	header_panel.add_theme_stylebox_override("panel", header_style)
	outer.add_child(header_panel)

	var header_row := HBoxContainer.new()
	header_panel.add_child(header_row)

	var title := Label.new()
	title.text = "Action Order"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", TEXT_LIGHT)
	title.add_theme_font_size_override("font_size", 20)
	header_row.add_child(title)

	var body_margin := MarginContainer.new()
	body_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_margin.add_theme_constant_override("margin_left", 12)
	body_margin.add_theme_constant_override("margin_right", 12)
	body_margin.add_theme_constant_override("margin_bottom", 12)
	outer.add_child(body_margin)

	var body_stack := VBoxContainer.new()
	body_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_margin.add_child(body_stack)

	_empty_label = Label.new()
	_empty_label.text = "No actions yet"
	_empty_label.add_theme_color_override("font_color", TEXT_MUTED)
	_empty_label.add_theme_font_size_override("font_size", 15)
	body_stack.add_child(_empty_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_stack.add_child(scroll)

	_steps_container = VBoxContainer.new()
	_steps_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_steps_container.add_theme_constant_override("separation", 6)
	scroll.add_child(_steps_container)


func _create_step_row(step_number: int, row_text: String) -> PanelContainer:
	var row_panel := PanelContainer.new()
	var row_style := StyleBoxFlat.new()
	row_style.bg_color = BG_ROW
	row_style.border_color = Color(0.55, 0.42, 0.28, 0.55)
	row_style.set_border_width_all(1)
	row_style.set_corner_radius_all(8)
	row_style.content_margin_left = 10.0
	row_style.content_margin_right = 10.0
	row_style.content_margin_top = 6.0
	row_style.content_margin_bottom = 6.0
	row_panel.add_theme_stylebox_override("panel", row_style)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	row_panel.add_child(hbox)

	var badge := PanelContainer.new()
	badge.custom_minimum_size = Vector2(28, 28)
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = BG_BADGE
	badge_style.set_corner_radius_all(14)
	badge.add_theme_stylebox_override("panel", badge_style)
	hbox.add_child(badge)

	var num_label := Label.new()
	num_label.text = str(step_number)
	num_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num_label.add_theme_color_override("font_color", TEXT_LIGHT)
	num_label.add_theme_font_size_override("font_size", 14)
	badge.add_child(num_label)

	var text_label := Label.new()
	text_label.text = row_text
	text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.add_theme_color_override("font_color", TEXT_INK)
	text_label.add_theme_font_size_override("font_size", 15)
	hbox.add_child(text_label)
	return row_panel
