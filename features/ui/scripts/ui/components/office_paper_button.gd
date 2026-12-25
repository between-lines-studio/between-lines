@tool
class_name OfficePaperButton
extends Button

## A paper menu button (a @tool script, so scenes show its look in the editor). Every state
## has a non-colour cue, applied instantly: hover raises
## the shadow, pressed sinks the button 2 px, and focus draws a 2 px ink line and a 3 px
## tape ring around it. With icon_id set, an OfficeIcons icon in the text colour sits just
## left of the centred caption, or in a fixed box at the left edge (icon_at_left with
## icon_box, so captions line up), or alone in the middle (icon_only). It sinks with the
## text. icon_after_text puts the icon just right of the centred caption instead (a "CH ->"
## button). A button can also carry a state word at its right edge (trailing_text) and an
## unread badge on its top-right corner (badge_text); focus rings draw over both.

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
const ICON_GAP := 8.0
## Left-aligned layout (main_menu_rework.md): edge to icon box, and icon box to caption.
const BOX_PADDING := 16.0
## large_text widens the icon box by this much (20 to 24, 24 to 28).
const LARGE_TEXT_BOX_GROWTH := 4.0
const BOX_GAP := 12.0
## icon_only draws its icon this size at standard size.
const ICON_ONLY_SIZE := 20
## Icon lines are this fraction of the drawn text size, never thinner than MIN_ICON_LINE.
const ICON_LINE_SCALE := 0.11
const MIN_ICON_LINE := 2.0
const TRAILING_TEXT_SIZE := 16
## The badge's centre sits this far in from the button's top-right corner.
const BADGE_INSET := 6.0
const BADGE_HEIGHT := 20
const BADGE_TEXT_SIZE := 14
const BADGE_RING := 2
const BADGE_TEXT_ROOM := 10.0
## The badge is at most this many times as wide as it is tall.
const BADGE_MAX_STRETCH := 1.5
const _TEXT_COLOR_STATES: Array[StringName] = [
	&"font_color",
	&"font_hover_color",
	&"font_pressed_color",
	&"font_hover_pressed_color",
	&"font_focus_color",
]

@export var action_id: StringName
@export var primary := false:
	set(value):
		primary = value
		if is_node_ready():
			_apply_styles()
			queue_redraw()
@export var surface := Surface.SIDEBAR
## Text size at standard size; large_text scales it through OfficeUiStyle.
@export var text_size := 17
## An OfficeIcons name, or empty for no icon.
@export var icon_id: StringName:
	set(value):
		icon_id = value
		queue_redraw()
## Left-aligns the caption and draws the icon at the left, in a box icon_box wide.
@export var icon_at_left := false
## Width of the icon box at standard size (main_menu_rework.md: 20, 24 with large text).
## 0 makes the box as wide as the icon.
@export var icon_box := 0.0
## Left-aligned layout: edge to icon box, and caption to the right edge. The rail uses 20.
@export var edge_padding := BOX_PADDING
## No caption: the icon sits alone in the middle at ICON_ONLY_SIZE.
@export var icon_only := false
## Draws the icon just after the centred caption rather than before it.
@export var icon_after_text := false:
	set(value):
		icon_after_text = value
		queue_redraw()
## Centres the icon, gap and caption as one group rather than the caption alone (the floor
## directory's toolbar). Off everywhere else, so other buttons keep their layout.
@export var centre_icon_group := false:
	set(value):
		centre_icon_group = value
		if is_node_ready():
			_update_content_margins()
		queue_redraw()
## A state word drawn at the right edge, such as ON or OFF. It sinks with the caption.
@export var trailing_text := "":
	set(value):
		trailing_text = value
		queue_redraw()
## Short text on a red pill over the top-right corner, such as "3" or "9+". Empty hides it.
@export var badge_text := "":
	set(value):
		badge_text = value
		queue_redraw()

var _focus_ink: StyleBoxFlat
var _focus_tape: StyleBoxFlat
var _text_color: Color
var _state_styles: Array[StyleBoxFlat] = []
var _badge_style: StyleBoxFlat
var _small_font: Font


func _ready() -> void:
	if custom_minimum_size.y <= 0.0:
		custom_minimum_size.y = DEFAULT_HEIGHT
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if icon_at_left:
		alignment = HORIZONTAL_ALIGNMENT_LEFT
	_small_font = OfficeUiStyle.bold(OfficeUiStyle.BODY_FONT)
	_badge_style = _make_badge_style()
	_apply_look()
	pressed.connect(_emit_activation)
	add_to_group(OfficeUiStyle.FOCUS_RING_GROUP)


func _notification(what: int) -> void:
	# OfficeUiStyle.apply_large_text changes the font size override, which lands here; the
	# icon box and badge grow with it.
	if what == NOTIFICATION_THEME_CHANGED and is_node_ready():
		_update_content_margins()
	# The look is built in _ready (this is a @tool script so scenes show it in the editor);
	# keep it out of the saved scene, which stores only the exported settings.
	elif what == NOTIFICATION_EDITOR_PRE_SAVE and is_node_ready():
		_clear_look()
	elif what == NOTIFICATION_EDITOR_POST_SAVE and is_node_ready():
		_apply_look()


func caption_font() -> Font:
	return OfficeUiStyle.BODY_FONT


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


## True while large_text has scaled the caption up.
func is_large_text() -> bool:
	return get_theme_font_size(&"font_size") > text_size


## The icon's side: the drawn text size, so it scales with large_text.
func icon_size() -> float:
	if icon_only:
		return float(OfficeUiStyle.text_size(ICON_ONLY_SIZE, is_large_text()))
	return float(get_theme_font_size(&"font_size"))


## The left-aligned icon box's width at the current text size.
func icon_box_width() -> float:
	if icon_box <= 0.0:
		return icon_size()
	return icon_box + (LARGE_TEXT_BOX_GROWTH if is_large_text() else 0.0)


## Where a left-aligned caption starts, from the button's outer edge: 48 (52 with large
## text) for a 20 px box and 16 px padding, 56 (60) for the rail's 24 px box and 20 px.
func caption_left() -> float:
	return edge_padding + icon_box_width() + BOX_GAP


## Room kept for the icon on each side of a centred caption, so it stays centred.
func icon_room() -> float:
	return 0.0 if icon_id.is_empty() else text_size + ICON_GAP


## The badge pill's height at the current text size.
func badge_height() -> float:
	return float(OfficeUiStyle.text_size(BADGE_HEIGHT, is_large_text()))


## The badge's rectangle in button coordinates, or an empty rect with no badge.
func badge_rect() -> Rect2:
	if badge_text.is_empty() or _small_font == null:
		return Rect2()
	var height := badge_height()
	var text_width := (
		_small_font.get_string_size(badge_text, HORIZONTAL_ALIGNMENT_LEFT, -1, _badge_text_size()).x
	)
	var width := clampf(text_width + BADGE_TEXT_ROOM, height, height * BADGE_MAX_STRETCH)
	var centre := Vector2(size.x - BADGE_INSET, BADGE_INSET)
	return Rect2(centre - Vector2(width, height) * 0.5, Vector2(width, height))


func _draw() -> void:
	if not icon_id.is_empty():
		_draw_icon()
	if not trailing_text.is_empty():
		_draw_trailing_text()
	_draw_extra()
	if not badge_text.is_empty():
		_draw_badge()
	# Focus-visible: no ring while pressed or held, or after the mouse was last used.
	if OfficeUiStyle.draws_focus_ring(self, sink() > 0.0):
		var rect := Rect2(Vector2.ZERO, size)
		draw_style_box(_focus_tape, rect)
		draw_style_box(_focus_ink, rect)


## Redraws the ring after the focus-visible state changes (OfficeUiStyle.FOCUS_RING_GROUP).
func refresh_focus_ring() -> void:
	queue_redraw()


## For subclasses: drawn over the button and its caption, under the badge and focus rings.
func _draw_extra() -> void:
	pass


## How far the content sinks in the current draw state.
func sink() -> float:
	var draw_mode := get_draw_mode()
	var sunk := draw_mode == DRAW_PRESSED or draw_mode == DRAW_HOVER_PRESSED
	return float(PRESS_SINK) if sunk else 0.0


## The text colour of the button's role.
func content_color() -> Color:
	return _text_color


func _draw_icon() -> void:
	var side := icon_size()
	var left := (size.x - side) * 0.5
	if icon_at_left:
		left = edge_padding + (icon_box_width() - side) * 0.5
	elif not icon_only:
		var font := get_theme_font(&"font")
		var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(side)).x
		var shift := 0.0
		if centre_icon_group:
			# Matches content_margins: the caption sits half the icon and gap off centre.
			var font_size := get_theme_font_size(&"font_size")
			text_width = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			shift = icon_room() * 0.5 * (-1.0 if icon_after_text else 1.0)
		left = (size.x - text_width) * 0.5 + shift - ICON_GAP - side
		if icon_after_text:
			left = (size.x + text_width) * 0.5 + shift + ICON_GAP
	var top := (size.y - side) * 0.5 + sink()
	var width := maxf(MIN_ICON_LINE, side * ICON_LINE_SCALE)
	OfficeIcons.draw(self, icon_id, Rect2(left, top, side, side), _text_color, width)


func _draw_trailing_text() -> void:
	var font := get_theme_font(&"font")
	var font_size := OfficeUiStyle.text_size(TRAILING_TEXT_SIZE, is_large_text())
	var text_width := (
		font.get_string_size(trailing_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	)
	var height := font.get_height(font_size)
	var baseline := (size.y - height) * 0.5 + font.get_ascent(font_size) + sink()
	draw_string(
		font,
		Vector2(size.x - edge_padding - text_width, baseline),
		trailing_text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		_text_color
	)


func _draw_badge() -> void:
	var rect := badge_rect()
	_badge_style.set_corner_radius_all(roundi(rect.size.y * 0.5))
	draw_style_box(_badge_style, rect)
	var font_size := _badge_text_size()
	var text_width := (
		_small_font.get_string_size(badge_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	)
	var height := _small_font.get_height(font_size)
	var origin := Vector2(
		rect.get_center().x - text_width * 0.5,
		rect.get_center().y - height * 0.5 + _small_font.get_ascent(font_size)
	)
	draw_string(
		_small_font,
		origin,
		badge_text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		OfficeUiStyle.CREAM
	)


func _badge_text_size() -> int:
	return OfficeUiStyle.text_size(BADGE_TEXT_SIZE, is_large_text())


func _apply_look() -> void:
	OfficeUiStyle.style_text(self, caption_font(), text_size, true)
	_apply_styles()


func _clear_look() -> void:
	OfficeUiStyle.clear_text(self)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		remove_theme_stylebox_override(state)
	for state: StringName in _TEXT_COLOR_STATES:
		remove_theme_color_override(state)


func _apply_styles() -> void:
	var text_color := OfficeUiStyle.CREAM if primary else OfficeUiStyle.INK
	_text_color = text_color
	_state_styles.clear()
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
	for state: StringName in _TEXT_COLOR_STATES:
		add_theme_color_override(state, text_color)
	_update_content_margins()


## Left and right content margins for the current layout and text size.
func content_margins() -> Vector2:
	if icon_at_left:
		return Vector2(caption_left(), edge_padding)
	if icon_only:
		return Vector2(CONTENT_MARGIN_X, CONTENT_MARGIN_X)
	if centre_icon_group:
		# Room for the icon on its own side only: the caption shifts by half the icon and gap.
		if icon_after_text:
			return Vector2(CONTENT_MARGIN_X, CONTENT_MARGIN_X + icon_room())
		return Vector2(CONTENT_MARGIN_X + icon_room(), CONTENT_MARGIN_X)
	return Vector2(CONTENT_MARGIN_X + icon_room(), CONTENT_MARGIN_X + icon_room())


## Edits the state styles in place, and only when a margin really changes: an edited override
## notifies a theme change, which lands back here.
func _update_content_margins() -> void:
	var margins := content_margins()
	for style: StyleBoxFlat in _state_styles:
		if style.content_margin_left != margins.x:
			style.content_margin_left = margins.x
		if style.content_margin_right != margins.y:
			style.content_margin_right = margins.y
	queue_redraw()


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
	style.content_margin_top = CONTENT_MARGIN_Y
	style.content_margin_bottom = CONTENT_MARGIN_Y
	_state_styles.append(style)
	return style


## stamp_red with a 2 px cream ring: the ring carries the badge against the dark tray.
func _make_badge_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.STAMP_RED
	style.border_color = OfficeUiStyle.CREAM
	style.set_border_width_all(BADGE_RING)
	style.anti_aliasing = true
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
