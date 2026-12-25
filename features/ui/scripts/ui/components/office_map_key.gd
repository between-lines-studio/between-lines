@tool
class_name OfficeMapKey
extends Control

## The floor directory's KEY card (level_map.md, "KEY card"): a cream index card listing the
## five floor states, each as a mini node drawn like the real one plus its word, and a last row
## for the C1-C4 sub-nodes. It is not focusable; the hub's accessible description carries it.

const SIZE := Vector2(200.0, 190.0)
const LARGE_TEXT_SIZE := Vector2(240.0, 228.0)
const PADDING := 12.0
const HEADER_SIZE := 14
const ROW_HEIGHT := 24.0
const ROW_TEXT_SIZE := 14
const MINI_NODE := 20.0
const MINI_REQUEST := 16.0
const MINI_BADGE := 10.0
const TEXT_GAP := 10.0
const HEADER_GAP := 6.0
const ROWS: Array[OfficeFloorTile.Progress] = [
	OfficeFloorTile.Progress.LOCKED,
	OfficeFloorTile.Progress.OPEN,
	OfficeFloorTile.Progress.NEXT_UP,
	OfficeFloorTile.Progress.APPROVED,
	OfficeFloorTile.Progress.NOT_READY,
]
const REQUEST_ROW_TEXT := "C1-C4 · four requests"
const REGULAR_WEIGHT := 400
const TOOLTIP := "Requests run in order. GO TO FLOOR starts at C1."

var _large_text := false


func _init() -> void:
	name = "KeyCard"
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_PASS
	tooltip_text = TOOLTIP
	_update_size()


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	_update_size()
	queue_redraw()


## The row words, top to bottom, for tests and the accessible description.
static func row_words() -> PackedStringArray:
	var words := PackedStringArray()
	for state: OfficeFloorTile.Progress in ROWS:
		words.append(OfficeFloorTile.tag_word(state))
	words.append(REQUEST_ROW_TEXT)
	return words


func _scale() -> float:
	return OfficeUiStyle.LARGE_TEXT_SCALE if _large_text else 1.0


func _update_size() -> void:
	custom_minimum_size = LARGE_TEXT_SIZE if _large_text else SIZE
	size = custom_minimum_size


func _draw() -> void:
	var s := _scale()
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.CREAM
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.shadow_color = OfficeUiStyle.SHADOW
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 3)
	draw_style_box(style, Rect2(Vector2.ZERO, size))
	var pad := PADDING * s
	var header_size := OfficeUiStyle.text_size(HEADER_SIZE, _large_text)
	var header_font := OfficeUiStyle.bold(OfficeUiStyle.DISPLAY_FONT, header_size, true)
	var top := pad
	draw_string(
		header_font,
		Vector2(pad, top + header_font.get_ascent(header_size)),
		"KEY",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		header_size,
		OfficeUiStyle.KRAFT_DARK
	)
	top += header_font.get_height(header_size) + HEADER_GAP * s
	var row_height := ROW_HEIGHT * s
	var text_size := OfficeUiStyle.text_size(ROW_TEXT_SIZE, _large_text)
	var word_font := OfficeUiStyle.bold(OfficeUiStyle.BODY_FONT, text_size)
	var mini := MINI_NODE * s
	for state: OfficeFloorTile.Progress in ROWS:
		var centre := Vector2(pad + mini * 0.5, top + row_height * 0.5)
		OfficeFloorNode.paint_floor_disc(self, centre, mini * 0.5, state, false, false)
		OfficeFloorNode.paint_badge(
			self, centre + Vector2(mini, mini) * 0.36, MINI_BADGE * s, state, false
		)
		_row_text(word_font, text_size, OfficeFloorTile.tag_word(state), centre, mini)
		top += row_height
	var request := MINI_REQUEST * s
	var request_centre := Vector2(pad + mini * 0.5, top + row_height * 0.5)
	draw_circle(request_centre, request * 0.5, OfficeUiStyle.CREAM, true, -1.0, true)
	draw_arc(request_centre, request * 0.5, 0.0, TAU, 32, OfficeUiStyle.PAPER_EDGE, 2.0, true)
	draw_arc(request_centre, request * 0.5 + 1.0, 0.0, TAU, 32, OfficeUiStyle.INK, 1.0, true)
	_row_text(_regular_font(), text_size, REQUEST_ROW_TEXT, request_centre, mini)


func _row_text(font: Font, font_size: int, text: String, centre: Vector2, mini: float) -> void:
	var baseline := centre.y - font.get_height(font_size) * 0.5 + font.get_ascent(font_size)
	draw_string(
		font,
		Vector2(centre.x + mini * 0.5 + TEXT_GAP * _scale(), baseline),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		OfficeUiStyle.INK
	)


## Nunito at its regular weight: the bundled file is variable and defaults to its lightest.
static func _regular_font() -> FontVariation:
	var variation := FontVariation.new()
	variation.base_font = OfficeUiStyle.BODY_FONT
	var weight_axis := TextServerManager.get_primary_interface().name_to_tag("wght")
	variation.variation_opentype = {weight_axis: REGULAR_WEIGHT}
	return variation
