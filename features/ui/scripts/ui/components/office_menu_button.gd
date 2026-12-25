@tool
class_name OfficeMenuButton
extends OfficePaperButton

## A title screen button: a cut-cornered paper strip with a cardboard edge under it and the
## icon on a coloured tab. Hover lights the tab in tape yellow and shows an arrow; pressing
## squashes the edge. trailing_text is drawn as a tape tag.

const OUTLINE := 3
const EDGE := 8
const CORNER_CUT := 10
## Where the corner cut meets the top of the cardboard edge.
const LIP_INSET := 3.0
const TAB_WIDTH := 58.0
const CAPTION_GAP := 18.0
const ICON_SCALE := 1.3
const TAG_PADDING := Vector2(8.0, 4.0)
const TAG_TEXT_SIZE := 15
const ARROW_SIZE := 18.0


func caption_font() -> Font:
	return OfficeUiStyle.DISPLAY_FONT


func caption_left() -> float:
	return TAB_WIDTH + CAPTION_GAP


func state_fill(state: StringName) -> Color:
	if not primary and state == &"normal":
		return OfficeUiStyle.CREAM
	return super(state)


func outline_color() -> Color:
	return OfficeUiStyle.INK


func _state_style(state: StringName, shadow_offset: int) -> StyleBoxFlat:
	var style := super(state, shadow_offset)
	style.set_border_width_all(OUTLINE)
	style.set_corner_radius_all(CORNER_CUT)
	# One segment per corner cuts it straight, like paper.
	style.corner_detail = 1
	style.content_margin_bottom = CONTENT_MARGIN_Y + EDGE - OUTLINE
	return style


## The strip without its outline and cardboard edge. Pressed, the edge is gone.
func _face() -> Rect2:
	var top := OUTLINE + sink()
	var bottom := size.y + sink() - OUTLINE if sink() > 0.0 else size.y - EDGE
	return Rect2(OUTLINE, top, size.x - OUTLINE * 2.0, bottom - top)


func _is_lit() -> bool:
	return get_draw_mode() == DRAW_HOVER or get_draw_mode() == DRAW_HOVER_PRESSED


func _draw_icon() -> void:
	var face := _face()
	if sink() <= 0.0:
		_draw_edge(face)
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
	var side := icon_size() * ICON_SCALE
	var icon := Rect2(tab.get_center() - Vector2.ONE * side * 0.5, Vector2.ONE * side)
	OfficeIcons.draw(self, icon_id, icon, OfficeUiStyle.INK, side * ICON_LINE_SCALE * 1.2)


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


func _ring(color: Color, width: int, offset: int) -> StyleBoxFlat:
	var ring := super(color, width, offset)
	ring.set_corner_radius_all(CORNER_CUT + offset + width)
	ring.corner_detail = 1
	return ring


func _draw_extra() -> void:
	if not _is_lit() or not trailing_text.is_empty():
		return
	var face := _face()
	var centre := Vector2(face.end.x - 24.0, face.get_center().y)
	var arrow := Rect2(centre - Vector2.ONE * ARROW_SIZE * 0.5, Vector2.ONE * ARROW_SIZE)
	OfficeIcons.draw(self, OfficeIcons.FORWARD, arrow, content_color(), 3.0)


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
