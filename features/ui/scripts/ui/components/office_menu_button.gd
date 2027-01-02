@tool
class_name OfficeMenuButton
extends OfficePaperButton

## A title screen button: a cut-cornered paper strip with a cardboard edge under it and the
## icon on a coloured tab. Hover lights the tab in tape yellow and shows an arrow; pressing
## squashes the edge. trailing_text is drawn as a tape tag. Its strip and rings override the
## PaperButton theme styles; they stay out of the saved scene.

const PRIMARY_HOVER := Color("#b13428")
const PRIMARY_PRESSED := Color("#a93226")
const SECONDARY_HOVER := Color("#ead6b0")
const SECONDARY_PRESSED := Color("#d5bc8d")
const OUTLINE := 3
const EDGE := 8
const CORNER_CUT := 10
## Where the corner cut meets the top of the cardboard edge.
const LIP_INSET := 3.0
const TAB_WIDTH := 58.0
const CAPTION_GAP := 18.0
const RIGHT_PADDING := 20.0
const MARGIN_Y := 4.0
const SHADOW_SIZE := 2
const SHADOW_OFFSET := 3
const HOVER_SHADOW_OFFSET := 5
const ICON_SCALE := 1.3
const ICON_LINE_SCALE := 0.132
const TAG_PADDING := Vector2(8.0, 4.0)
const TAG_TEXT_SIZE := 15
const ARROW_SIZE := 18.0
const _STYLED_STATES: Array[StringName] = [
	&"normal", &"hover", &"pressed", &"hover_pressed", &"focus_ink", &"focus_tape"
]

## The primary value the strip was last styled for; -1 before the first styling.
var _styled_primary := -1


func _ready() -> void:
	super()
	# The icon sits on the tab, drawn in _draw_extra.
	icon = null
	_apply_menu_look()


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	# primary changes the theme variation, which lands here.
	if what == NOTIFICATION_THEME_CHANGED and not _saving and _styled_primary != int(primary):
		_apply_menu_look()
	elif what == NOTIFICATION_EDITOR_PRE_SAVE:
		for state: StringName in _STYLED_STATES:
			remove_theme_stylebox_override(state)
		_styled_primary = -1
	elif what == NOTIFICATION_EDITOR_POST_SAVE:
		_apply_menu_look()


func caption_font() -> Font:
	return OfficeUiStyle.DISPLAY_FONT


func _apply_menu_look() -> void:
	_styled_primary = int(primary)
	add_theme_stylebox_override(&"normal", _strip(&"normal", SHADOW_OFFSET))
	add_theme_stylebox_override(&"hover", _strip(&"hover", HOVER_SHADOW_OFFSET))
	var pressed_style := _strip(&"pressed", 0)
	pressed_style.shadow_size = 0
	# Sink the strip and its text without changing the button's size.
	pressed_style.expand_margin_top = -PRESS_SINK
	pressed_style.expand_margin_bottom = PRESS_SINK
	pressed_style.content_margin_top = MARGIN_Y + PRESS_SINK
	pressed_style.content_margin_bottom = MARGIN_Y - PRESS_SINK
	add_theme_stylebox_override(&"pressed", pressed_style)
	add_theme_stylebox_override(&"hover_pressed", pressed_style)
	add_theme_stylebox_override(&"focus_ink", _ring(OfficeUiStyle.INK, FOCUS_INK_WIDTH, 0))
	add_theme_stylebox_override(
		&"focus_tape", _ring(OfficeUiStyle.TAPE, FOCUS_TAPE_WIDTH, FOCUS_INK_WIDTH)
	)


func _fill(state: StringName) -> Color:
	match state:
		&"hover":
			return PRIMARY_HOVER if primary else SECONDARY_HOVER
		&"pressed":
			return PRIMARY_PRESSED if primary else SECONDARY_PRESSED
	return OfficeUiStyle.STAMP_RED if primary else OfficeUiStyle.CREAM


func _strip(state: StringName, shadow_offset: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = _fill(state)
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(OUTLINE)
	style.set_corner_radius_all(CORNER_CUT)
	# One segment per corner cuts it straight, like paper.
	style.corner_detail = 1
	style.shadow_color = OfficeUiStyle.SHADOW
	style.shadow_size = SHADOW_SIZE
	style.shadow_offset = Vector2(0, shadow_offset)
	style.content_margin_left = TAB_WIDTH + CAPTION_GAP
	style.content_margin_right = RIGHT_PADDING
	style.content_margin_top = MARGIN_Y
	style.content_margin_bottom = MARGIN_Y + EDGE - OUTLINE
	return style


## A ring of width px that starts offset px outside the strip's edge.
func _ring(color: Color, width: int, offset: int) -> StyleBoxFlat:
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = color
	ring.set_border_width_all(width)
	ring.set_expand_margin_all(offset + width)
	ring.set_corner_radius_all(CORNER_CUT + offset + width)
	ring.corner_detail = 1
	return ring


## The strip without its outline and cardboard edge. Pressed, the edge is gone.
func _face() -> Rect2:
	var top := OUTLINE + sink()
	var bottom := size.y + sink() - OUTLINE if sink() > 0.0 else size.y - EDGE
	return Rect2(OUTLINE, top, size.x - OUTLINE * 2.0, bottom - top)


func _is_lit() -> bool:
	return get_draw_mode() == DRAW_HOVER or get_draw_mode() == DRAW_HOVER_PRESSED


func _draw_extra() -> void:
	var face := _face()
	if sink() <= 0.0:
		_draw_edge(face)
	_draw_tab(face)
	if not _is_lit() or not trailing_text.is_empty():
		return
	var centre := Vector2(face.end.x - 24.0, face.get_center().y)
	var arrow := Rect2(centre - Vector2.ONE * ARROW_SIZE * 0.5, Vector2.ONE * ARROW_SIZE)
	OfficeIcons.draw(self, OfficeIcons.FORWARD, arrow, content_color(), 3.0)


func _draw_tab(face: Rect2) -> void:
	var cut := CORNER_CUT - OUTLINE * 0.5
	var tab := Rect2(face.position, Vector2(TAB_WIDTH - OUTLINE, face.size.y))
	var tab_color := OfficeUiStyle.TAPE if _is_lit() or primary else OfficeUiStyle.KRAFT_LIGHT
	draw_colored_polygon(
		PackedVector2Array(
			[
				tab.position + Vector2(cut, 0.0),
				Vector2(tab.end.x, tab.position.y),
				tab.end,
				Vector2(tab.position.x + LIP_INSET, tab.end.y),
				Vector2(tab.position.x, tab.end.y - LIP_INSET),
				tab.position + Vector2(0.0, cut),
			]
		),
		tab_color
	)
	draw_line(Vector2(tab.end.x, tab.position.y), tab.end, OfficeUiStyle.INK, 2.0)
	var side := get_theme_font_size(&"font_size") * ICON_SCALE
	var icon_rect := Rect2(tab.get_center() - Vector2.ONE * side * 0.5, Vector2.ONE * side)
	OfficeIcons.draw(self, icon_id, icon_rect, OfficeUiStyle.INK, side * ICON_LINE_SCALE)


## The cardboard edge under the face, following the bottom corner cuts.
func _draw_edge(face: Rect2) -> void:
	var bottom := size.y - OUTLINE
	var top_left := Vector2(face.position.x + LIP_INSET, face.end.y)
	var top_right := Vector2(face.end.x - LIP_INSET, face.end.y)
	var slant := Vector2(bottom - face.end.y, bottom - face.end.y)
	draw_colored_polygon(
		PackedVector2Array(
			[top_left, top_right, top_right + slant * Vector2(-1.0, 1.0), top_left + slant]
		),
		OfficeUiStyle.PAPER_EDGE
	)
	draw_line(top_left, top_right, OfficeUiStyle.INK, 2.0)


func _draw_trailing_text() -> void:
	var font := get_theme_font(&"font")
	var font_size := OfficeUiStyle.text_size(TAG_TEXT_SIZE, is_large_text())
	var text_width := (
		font.get_string_size(trailing_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	)
	var tag_size := Vector2(text_width, font.get_height(font_size)) + TAG_PADDING * 2.0
	var face := _face()
	var tag := Rect2(
		Vector2(face.end.x - 14.0 - tag_size.x, face.get_center().y - tag_size.y * 0.5), tag_size
	)
	draw_rect(tag, OfficeUiStyle.TAPE)
	draw_rect(tag, OfficeUiStyle.INK, false, 2.0)
	var baseline := tag.position + TAG_PADDING + Vector2(0.0, font.get_ascent(font_size))
	draw_string(
		font, baseline, trailing_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, OfficeUiStyle.INK
	)
