@tool
class_name ActionOrderSidebar
extends Control

## Right-hand sliding sidebar displaying the player's recorded action order.
## Layout and static theme styles live in `action_order_sidebar.tscn`; this
## script handles dynamic step rows and the 0.22s slide animation.

const BODY_FONT := preload("res://features/ui/assets/fonts/nunito.ttf")
const SLIDE_DURATION := 0.22
const RIGHT_MARGIN := 16.0
const BG_ROW := Color(0.92, 0.87, 0.77, 0.95)
const BG_BADGE := Color(0.16, 0.56, 0.52, 0.96)
const TEXT_INK := Color(0.22, 0.13, 0.07, 1.0)
const TEXT_LIGHT := Color(0.98, 0.94, 0.86, 1.0)

var _row_style: StyleBoxFlat = null
var _badge_style: StyleBoxFlat = null
var _slide_tween: Tween = null
var _is_open: bool = false

@onready var _steps_container: VBoxContainer = %StepsList
@onready var _empty_label: Label = %EmptyLabel


func _ready() -> void:
	_init_shared_row_styles()
	if Engine.is_editor_hint():
		set_steps(
			[
				{"step": 1, "text": "Guest Token 1 obtained"},
				{"step": 2, "text": "Guest Token 1 placed\n └── guests = 1"},
			]
		)
		return
	set_steps([])
	resized.connect(_snap_to_slide_state)
	call_deferred(&"_snap_to_slide_state")


func set_panel_visible(is_open: bool, animate: bool = true) -> void:
	_is_open = is_open
	mouse_filter = Control.MOUSE_FILTER_STOP if is_open else Control.MOUSE_FILTER_IGNORE
	if not is_inside_tree() or Engine.is_editor_hint():
		return
	var target_x := _target_x_for_state(is_open)
	if _slide_tween != null:
		_slide_tween.kill()
	if not animate:
		position.x = target_x
		return
	_slide_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_property(self, "position:x", target_x, SLIDE_DURATION)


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


func _snap_to_slide_state() -> void:
	if _slide_tween != null and _slide_tween.is_running():
		return
	position.x = _target_x_for_state(_is_open)


func _target_x_for_state(is_open: bool) -> float:
	var viewport_width := get_viewport_rect().size.x
	if viewport_width <= 0.0:
		return position.x
	return viewport_width - size.x - RIGHT_MARGIN if is_open else viewport_width + RIGHT_MARGIN


func _init_shared_row_styles() -> void:
	_row_style = StyleBoxFlat.new()
	_row_style.bg_color = BG_ROW
	_row_style.border_color = Color(0.55, 0.42, 0.28, 0.55)
	_row_style.set_border_width_all(1)
	_row_style.set_corner_radius_all(8)
	_row_style.content_margin_left = 10.0
	_row_style.content_margin_right = 10.0
	_row_style.content_margin_top = 6.0
	_row_style.content_margin_bottom = 6.0

	_badge_style = StyleBoxFlat.new()
	_badge_style.bg_color = BG_BADGE
	_badge_style.set_corner_radius_all(14)


func _create_step_row(step_number: int, row_text: String) -> PanelContainer:
	var row_panel := PanelContainer.new()
	row_panel.add_theme_stylebox_override("panel", _row_style)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	row_panel.add_child(hbox)

	var badge := PanelContainer.new()
	badge.custom_minimum_size = Vector2(28, 28)
	badge.add_theme_stylebox_override("panel", _badge_style)
	hbox.add_child(badge)

	var num_label := Label.new()
	num_label.text = str(step_number)
	num_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num_label.add_theme_font_override("font", BODY_FONT)
	num_label.add_theme_color_override("font_color", TEXT_LIGHT)
	num_label.add_theme_font_size_override("font_size", 14)
	badge.add_child(num_label)

	var text_label := Label.new()
	text_label.text = row_text
	text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.add_theme_font_override("font", BODY_FONT)
	text_label.add_theme_color_override("font_color", TEXT_INK)
	text_label.add_theme_font_size_override("font_size", 15)
	hbox.add_child(text_label)
	return row_panel
