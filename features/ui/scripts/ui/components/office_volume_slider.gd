@tool
class_name OfficeVolumeSlider
extends HSlider

## One volume row for the settings memo: the caption, a paper track with a cream grabber, and
## the value ("Off" or "N%"). It is a single focusable HSlider, so it reports its value as a
## range. Left/Right step it by 10. Only a press or drag in the track sets the value; a click
## on the caption or the value just focuses the row, and the mouse wheel never changes it.

## A drag in the track ended, so the owner can play one click at the new volume.
signal drag_finished

const ROW_HEIGHT := 40.0
const CAPTION_COLUMN := 112.0
const VALUE_GAP := 8.0
const VALUE_COLUMN := 52.0
const LARGE_TEXT_VALUE_COLUMN := 60.0
const TEXT_SIZE := 16
const TRACK_HEIGHT := 8.0
const TRACK_BORDER := 2
const GRABBER_DIAMETER := 22.0
const GRABBER_BORDER := 2.0
const GRABBER_ACTIVE_BORDER := 3.0
const STEP := 10.0
## Keeps the caption and value clear of the focus ring; the value only takes what its column
## has left, so it never comes closer than VALUE_GAP to the track.
const TEXT_INSET := 6.0
const _DEFAULT_ICONS: Array[StringName] = [
	&"grabber", &"grabber_highlight", &"grabber_disabled", &"tick"
]
const _DEFAULT_STYLES: Array[StringName] = [
	&"slider", &"grabber_area", &"grabber_area_highlight", &"focus"
]

@export var caption := "MUSIC":
	set(value):
		caption = value
		queue_redraw()

var _large_text := false
var _dragging := false
var _hovered := false
var _caption_font: Font
var _value_font: Font
var _focus_ink: StyleBoxFlat
var _focus_tape: StyleBoxFlat
var _track_style: StyleBoxFlat
var _fill_style: StyleBoxFlat


func _init() -> void:
	min_value = 0.0
	max_value = 100.0
	step = STEP
	scrollable = false
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size.y = ROW_HEIGHT
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_hide_default_art()
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	value_changed.connect(_on_value_changed)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _ready() -> void:
	add_to_group(OfficeUiStyle.FOCUS_RING_GROUP)
	_caption_font = _make_caption_font()
	_value_font = OfficeUiStyle.bold(OfficeUiStyle.BODY_FONT)
	_focus_ink = _ring(OfficeUiStyle.INK, OfficePaperButton.FOCUS_INK_WIDTH, 0)
	_focus_tape = _ring(
		OfficeUiStyle.TAPE, OfficePaperButton.FOCUS_TAPE_WIDTH, OfficePaperButton.FOCUS_INK_WIDTH
	)
	_track_style = _bar_style(OfficeUiStyle.KRAFT_LIGHT, TRACK_BORDER)
	_fill_style = _bar_style(OfficeUiStyle.KRAFT_DARK, TRACK_BORDER)


func _notification(what: int) -> void:
	# Screen readers hear the same words as the screen: "Off" at 0, otherwise "N%".
	if what == NOTIFICATION_ACCESSIBILITY_UPDATE:
		var element := get_accessibility_element()
		if element.is_valid():
			AccessibilityServer.update_set_value(element, value_text(value))
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		for icon: StringName in _DEFAULT_ICONS:
			remove_theme_icon_override(icon)
		for style: StringName in _DEFAULT_STYLES:
			remove_theme_stylebox_override(style)
	elif what == NOTIFICATION_EDITOR_POST_SAVE:
		_hide_default_art()


## Everything is drawn in _draw.
func _hide_default_art() -> void:
	var empty_texture := ImageTexture.create_from_image(
		Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	)
	for icon: StringName in _DEFAULT_ICONS:
		add_theme_icon_override(icon, empty_texture)
	for style: StringName in _DEFAULT_STYLES:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())


## "Off" at 0, otherwise "N%".
static func value_text(volume: float) -> String:
	var rounded := roundi(volume)
	return "Off" if rounded <= 0 else "%d%%" % rounded


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	if is_node_ready():
		_caption_font = _make_caption_font()
	queue_redraw()


## Redraws the ring after the focus-visible state changes (OfficeUiStyle.FOCUS_RING_GROUP).
func refresh_focus_ring() -> void:
	queue_redraw()


func is_dragging() -> bool:
	return _dragging


## Ends a drag that is still running, for example when the memo closes under the pointer.
func end_drag() -> void:
	if not _dragging:
		return
	_dragging = false
	queue_redraw()
	drag_finished.emit()


## The track's rectangle: the full row height between the caption and value columns.
func track_rect() -> Rect2:
	var value_column := LARGE_TEXT_VALUE_COLUMN if _large_text else VALUE_COLUMN
	var width := maxf(size.x - CAPTION_COLUMN - VALUE_GAP - value_column, 1.0)
	return Rect2(CAPTION_COLUMN, 0.0, width, size.y)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.button_index != MOUSE_BUTTON_LEFT:
			return
		accept_event()
		if button.pressed:
			grab_focus()
			if track_rect().has_point(button.position):
				_dragging = true
				_set_value_at(button.position.x)
				queue_redraw()
		else:
			end_drag()
	elif event is InputEventMouseMotion and _dragging:
		accept_event()
		_set_value_at((event as InputEventMouseMotion).position.x)


func _draw() -> void:
	var font_size := OfficeUiStyle.text_size(TEXT_SIZE, _large_text)
	var middle := size.y * 0.5
	var caption_baseline := (
		middle - _caption_font.get_height(font_size) * 0.5 + _caption_font.get_ascent(font_size)
	)
	draw_string(
		_caption_font,
		Vector2(TEXT_INSET, caption_baseline),
		caption,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		OfficeUiStyle.INK
	)
	var track := track_rect()
	var bar := Rect2(track.position.x, middle - TRACK_HEIGHT * 0.5, track.size.x, TRACK_HEIGHT)
	draw_style_box(_track_style, bar)
	var centre_x := _grabber_x()
	if value > min_value:
		var filled := Rect2(bar.position, Vector2(centre_x - bar.position.x, bar.size.y))
		draw_style_box(_fill_style, filled)
	var radius := GRABBER_DIAMETER * 0.5
	var border := GRABBER_ACTIVE_BORDER if _hovered or _dragging else GRABBER_BORDER
	draw_circle(Vector2(centre_x, middle), radius, OfficeUiStyle.CREAM, true, -1.0, true)
	draw_circle(
		Vector2(centre_x, middle), radius - border * 0.5, OfficeUiStyle.INK, false, border, true
	)
	var text := value_text(value)
	var text_width := _value_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var value_column := LARGE_TEXT_VALUE_COLUMN if _large_text else VALUE_COLUMN
	var inset := clampf(value_column - text_width, 0.0, TEXT_INSET)
	var value_baseline := (
		middle - _value_font.get_height(font_size) * 0.5 + _value_font.get_ascent(font_size)
	)
	draw_string(
		_value_font,
		Vector2(size.x - inset - text_width, value_baseline),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		OfficeUiStyle.INK
	)
	# Focus-visible: no ring while dragging, or after the mouse was last used.
	if OfficeUiStyle.draws_focus_ring(self, _dragging):
		var rect := Rect2(Vector2.ZERO, size)
		draw_style_box(_focus_tape, rect)
		draw_style_box(_focus_ink, rect)


## The grabber travels inside the track, so it never hangs past either end.
func _grabber_x() -> float:
	var track := track_rect()
	var travel := maxf(track.size.x - GRABBER_DIAMETER, 1.0)
	var ratio := inverse_lerp(min_value, max_value, value)
	return track.position.x + GRABBER_DIAMETER * 0.5 + travel * clampf(ratio, 0.0, 1.0)


func _set_value_at(x: float) -> void:
	var track := track_rect()
	var travel := maxf(track.size.x - GRABBER_DIAMETER, 1.0)
	var ratio := clampf((x - track.position.x - GRABBER_DIAMETER * 0.5) / travel, 0.0, 1.0)
	value = lerpf(min_value, max_value, ratio)


func _set_hovered(hovered: bool) -> void:
	_hovered = hovered
	queue_redraw()


func _on_value_changed(_new_value: float) -> void:
	queue_redraw()
	queue_accessibility_update()


func _make_caption_font() -> Font:
	return OfficeUiStyle.bold(
		OfficeUiStyle.BODY_FONT, OfficeUiStyle.text_size(TEXT_SIZE, _large_text), true
	)


func _bar_style(color: Color, border: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(border)
	style.set_corner_radius_all(roundi(TRACK_HEIGHT * 0.5))
	style.anti_aliasing = true
	return style


## A ring of width px that starts offset px outside the row's edge.
func _ring(color: Color, width: int, offset: int) -> StyleBoxFlat:
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = color
	ring.set_border_width_all(width)
	ring.set_expand_margin_all(offset + width)
	ring.set_corner_radius_all(OfficePaperButton.RADIUS + offset + width)
	return ring
