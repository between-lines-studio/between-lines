class_name OfficePaperButton
extends Button

## A paper menu button. Every state has a non-colour cue, applied instantly: hover raises
## the shadow, pressed sinks the button 2 px, and focus draws a 2 px ink line and a 3 px
## tape ring around it.

signal activated(action: StringName)
signal click_requested

## What the button sits on. On the dark sidebar a primary button is outlined in paper_edge
## so its boundary reaches 3:1; on paper it is outlined in ink.
enum Surface { SIDEBAR, PAPER }

const PRIMARY_HOVER := Color("#b13428")
const PRIMARY_PRESSED := Color("#a93226")
const SECONDARY_HOVER := Color("#ead6b0")
const SECONDARY_PRESSED := Color("#d5bc8d")
const DEFAULT_HEIGHT := 44.0
const RADIUS := 9
const BORDER_WIDTH := 2
const SHADOW_SIZE := 2
const SHADOW_OFFSET := 3
const HOVER_SHADOW_OFFSET := 5
const PRESS_SINK := 2
const FOCUS_INK_WIDTH := 2
const FOCUS_TAPE_WIDTH := 3
const CONTENT_MARGIN_X := 12.0
const CONTENT_MARGIN_Y := 4.0

@export var action_id: StringName
@export var primary := false
@export var surface := Surface.SIDEBAR
## Text size at standard size; large_text scales it through OfficeUiStyle.
@export var text_size := 17

var _focus_ink: StyleBoxFlat
var _focus_tape: StyleBoxFlat


func _ready() -> void:
	if custom_minimum_size.y <= 0.0:
		custom_minimum_size.y = DEFAULT_HEIGHT
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	OfficeUiStyle.style_text(self, OfficeUiStyle.BODY_FONT, text_size, true)
	_apply_styles()
	pressed.connect(_emit_activation)


## The fill of each state, for the button's role. Hover and pressed fills are fixed tokens.
func state_fill(state: StringName) -> Color:
	match state:
		&"hover":
			return PRIMARY_HOVER if primary else SECONDARY_HOVER
		&"pressed":
			return PRIMARY_PRESSED if primary else SECONDARY_PRESSED
	return OfficeUiStyle.STAMP_RED if primary else OfficeUiStyle.KRAFT_LIGHT


func outline_color() -> Color:
	if primary and surface == Surface.SIDEBAR:
		return OfficeUiStyle.PAPER_EDGE
	return OfficeUiStyle.INK


func _draw() -> void:
	if has_focus():
		var rect := Rect2(Vector2.ZERO, size)
		draw_style_box(_focus_tape, rect)
		draw_style_box(_focus_ink, rect)


func _apply_styles() -> void:
	var text_color := OfficeUiStyle.CREAM if primary else OfficeUiStyle.INK
	add_theme_stylebox_override(&"normal", _state_style(&"normal", SHADOW_OFFSET))
	add_theme_stylebox_override(&"hover", _state_style(&"hover", HOVER_SHADOW_OFFSET))
	var pressed_style := _state_style(&"pressed", 0)
	pressed_style.shadow_size = 0
	# Sink the box and its text 2 px without changing the button's size.
	pressed_style.expand_margin_top = -PRESS_SINK
	pressed_style.expand_margin_bottom = PRESS_SINK
	pressed_style.content_margin_top = CONTENT_MARGIN_Y + PRESS_SINK
	pressed_style.content_margin_bottom = CONTENT_MARGIN_Y - PRESS_SINK
	add_theme_stylebox_override(&"pressed", pressed_style)
	add_theme_stylebox_override(&"hover_pressed", pressed_style)
	# Focus is drawn in _draw as two rings, which one StyleBoxFlat cannot express.
	add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	_focus_ink = _ring(OfficeUiStyle.INK, FOCUS_INK_WIDTH, 0)
	_focus_tape = _ring(OfficeUiStyle.TAPE, FOCUS_TAPE_WIDTH, FOCUS_INK_WIDTH)
	for state: StringName in [
		&"font_color",
		&"font_hover_color",
		&"font_pressed_color",
		&"font_hover_pressed_color",
		&"font_focus_color",
	]:
		add_theme_color_override(state, text_color)


func _emit_activation() -> void:
	click_requested.emit()
	activated.emit(action_id)


func _state_style(state: StringName, shadow_offset: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = state_fill(state)
	style.border_color = outline_color()
	style.set_border_width_all(BORDER_WIDTH)
	style.set_corner_radius_all(RADIUS)
	style.shadow_color = OfficeUiStyle.SHADOW
	style.shadow_size = SHADOW_SIZE
	style.shadow_offset = Vector2(0, shadow_offset)
	style.content_margin_left = CONTENT_MARGIN_X
	style.content_margin_right = CONTENT_MARGIN_X
	style.content_margin_top = CONTENT_MARGIN_Y
	style.content_margin_bottom = CONTENT_MARGIN_Y
	return style


## A ring of width px that starts offset px outside the button edge.
func _ring(color: Color, width: int, offset: int) -> StyleBoxFlat:
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = color
	ring.set_border_width_all(width)
	ring.set_expand_margin_all(offset + width)
	ring.set_corner_radius_all(RADIUS + offset + width)
	return ring
