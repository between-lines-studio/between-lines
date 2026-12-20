class_name OfficeFloorCard
extends Control

## The floor directory's SELECTED FLOOR memo (level_map.md, "Floor card"): a taped cream card
## with the floor number, its name, its chapter, a status tag and one line of guidance. Its
## height is fixed at the worst case (a two-line chapter), so the rail never jumps as the
## selection moves. Text is ink or kraft_dark only; every tag has a glyph and a word.

const WIDTH := 332.0
const HEIGHT := 198.0
const LARGE_TEXT_HEIGHT := 223.0
const PADDING := 16.0
const BORDER := 2
const RADIUS := 12
const TAPE_SIZE := Vector2(40.0, 14.0)
const TAPE_DEGREES := -6.0
const TAPE_LEFT := 24.0
const TOP_SIZE := 14
const NAME_SIZE := 22
const CHAPTER_SIZE := 14
const NOTE_SIZE := 14
## The chapter line is budgeted at two lines: 43 px, 51 with large text.
const CHAPTER_HEIGHT := 43.0
const LARGE_TEXT_CHAPTER_HEIGHT := 51.0
const TOP_GAP := 4.0
const NAME_GAP := 4.0
const CHAPTER_GAP := 10.0
const TAG_GAP := 8.0

var _large_text := false
var _progress := OfficeFloorTile.Progress.LOCKED
var _panel: PanelContainer
var _top_label: Label
var _name_label: Label
var _chapter_label: Label
var _tag: FloorTag
var _note_label: Label


## The card's status stamp: glyph and caps word. Next up and approved are filled stamps
## (approved tilted -3°); open has a solid ink outline; locked a dashed kraft_dark one.
class FloorTag:
	extends Control

	const TEXT_SIZE := 13
	const GLYPH := 14
	const GLYPH_GAP := 4.0
	const PADDING := Vector2(6.0, 2.0)
	const BORDER := 2.0
	const RADIUS := 4

	var progress := OfficeFloorTile.Progress.LOCKED
	var large_text := false
	var _font: Font
	var _font_size := -1

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

	func set_state(state: OfficeFloorTile.Progress, large: bool) -> void:
		progress = state
		large_text = large
		update_minimum_size()
		queue_redraw()

	func text_size() -> int:
		return OfficeUiStyle.text_size(TEXT_SIZE, large_text)

	func glyph_size() -> float:
		return float(OfficeUiStyle.text_size(GLYPH, large_text))

	func _get_minimum_size() -> Vector2:
		var font := _tag_font()
		var word := OfficeFloorTile.tag_word(progress)
		var text_width := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size()).x
		var inner := Vector2(glyph_size() + GLYPH_GAP + text_width, font.get_height(text_size()))
		return (inner + (PADDING + Vector2(BORDER, BORDER)) * 2.0).ceil()

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, get_minimum_size())
		var color := OfficeUiStyle.INK
		match progress:
			OfficeFloorTile.Progress.NEXT_UP:
				color = OfficeUiStyle.CREAM
				draw_style_box(_fill(OfficeUiStyle.STAMP_RED), rect)
			OfficeFloorTile.Progress.APPROVED:
				color = OfficeUiStyle.CREAM
				draw_set_transform(
					rect.get_center(), deg_to_rad(OfficeFloorTile.STAMP_TILT_DEGREES), Vector2.ONE
				)
				rect.position = -rect.size * 0.5
				draw_style_box(_fill(OfficeFloorTile.STAMP_GREEN), rect)
			OfficeFloorTile.Progress.OPEN:
				var outline := StyleBoxFlat.new()
				outline.draw_center = false
				outline.border_color = OfficeUiStyle.INK
				outline.set_border_width_all(int(BORDER))
				outline.set_corner_radius_all(RADIUS)
				draw_style_box(outline, rect)
			_:
				OfficeFloorTile.draw_dashed_outline(
					self, rect, RADIUS, OfficeUiStyle.KRAFT_DARK, BORDER
				)
		var inner := rect.grow(-(PADDING.x + BORDER))
		inner = Rect2(
			Vector2(inner.position.x, rect.position.y + PADDING.y + BORDER),
			Vector2(inner.size.x, rect.size.y - 2.0 * (PADDING.y + BORDER))
		)
		var glyph := glyph_size()
		OfficeIcons.draw(
			self,
			OfficeFloorTile.glyph_for(progress),
			Rect2(
				Vector2(inner.position.x, inner.get_center().y - glyph * 0.5), Vector2(glyph, glyph)
			),
			color,
			maxf(2.0, glyph * 0.13)
		)
		var font := _tag_font()
		var baseline := (
			inner.get_center().y - font.get_height(text_size()) * 0.5 + font.get_ascent(text_size())
		)
		draw_string(
			font,
			Vector2(inner.position.x + glyph + GLYPH_GAP, baseline),
			OfficeFloorTile.tag_word(progress),
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			text_size(),
			color
		)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _fill(color: Color) -> StyleBoxFlat:
		var style := StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(RADIUS)
		style.anti_aliasing = true
		return style

	func _tag_font() -> Font:
		if _font == null or _font_size != text_size():
			_font_size = text_size()
			_font = OfficeUiStyle.bold(OfficeUiStyle.BODY_FONT, _font_size, true)
		return _font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(WIDTH, HEIGHT)
	_panel = PanelContainer.new()
	_panel.name = "Card"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_theme_stylebox_override(&"panel", _card_style())
	add_child(_panel)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", 0)
	_panel.add_child(column)
	_top_label = _line(column, OfficeUiStyle.KRAFT_DARK, OfficeUiStyle.DISPLAY_FONT, TOP_SIZE, true)
	_top_label.name = "Number"
	_add_gap(column, TOP_GAP)
	_name_label = _line(column, OfficeUiStyle.INK, OfficeUiStyle.DISPLAY_FONT, NAME_SIZE)
	_name_label.name = "FloorName"
	_add_gap(column, NAME_GAP)
	_chapter_label = _line(column, OfficeUiStyle.KRAFT_DARK, OfficeUiStyle.BODY_FONT, CHAPTER_SIZE)
	_chapter_label.name = "Chapter"
	_chapter_label.max_lines_visible = 2
	_add_gap(column, CHAPTER_GAP)
	_tag = FloorTag.new()
	_tag.name = "Tag"
	column.add_child(_tag)
	_add_gap(column, TAG_GAP)
	_note_label = _line(column, OfficeUiStyle.INK, OfficeUiStyle.BODY_FONT, NOTE_SIZE)
	_note_label.name = "Note"
	var tape := Panel.new()
	tape.name = "Tape"
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tape.size = TAPE_SIZE
	tape.position = Vector2(TAPE_LEFT, 0.0) - TAPE_SIZE * 0.5
	tape.pivot_offset = TAPE_SIZE * 0.5
	tape.rotation = deg_to_rad(TAPE_DEGREES)
	var tape_style := StyleBoxFlat.new()
	tape_style.bg_color = OfficeUiStyle.TAPE
	tape.add_theme_stylebox_override(&"panel", tape_style)
	add_child(tape)
	set_large_text(_large_text)


## "FLOOR 03"
static func top_line(number: int) -> String:
	return "Floor %02d" % number


## "Chapter 1 · Lobby and Administration"
static func chapter_line(chapter: int) -> String:
	return "Chapter %d · %s" % [chapter, FloorDirectory.chapter_title(chapter)]


## The guidance line for a state; blocking is the floor to get approved for a locked one.
static func note_for(state: OfficeFloorTile.Progress, blocking: int) -> String:
	match state:
		OfficeFloorTile.Progress.NEXT_UP:
			return "Your next floor."
		OfficeFloorTile.Progress.OPEN:
			return "Open. You can start it any time."
		OfficeFloorTile.Progress.APPROVED:
			return "Approved. You can visit it again."
	return "Locked until Floor %d is approved." % blocking


static func loading_note(number: int) -> String:
	return "Taking the lift to Floor %d." % number


## Shows a floor. note replaces the state's guidance line when it isn't empty.
func show_floor(
	number: int, state: OfficeFloorTile.Progress, blocking: int, note: String = ""
) -> void:
	_progress = state
	if not is_node_ready():
		return
	_top_label.text = top_line(number)
	_name_label.text = FloorDirectory.title_for(number)
	_chapter_label.text = chapter_line(FloorDirectory.chapter_for(number))
	_tag.set_state(state, _large_text)
	_note_label.text = note if not note.is_empty() else note_for(state, blocking)


func note_text() -> String:
	return _note_label.text if is_node_ready() else ""


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	if not is_node_ready():
		return
	custom_minimum_size.y = LARGE_TEXT_HEIGHT if enabled else HEIGHT
	_chapter_label.custom_minimum_size.y = LARGE_TEXT_CHAPTER_HEIGHT if enabled else CHAPTER_HEIGHT
	OfficeUiStyle.apply_large_text(self, enabled)
	_tag.set_state(_progress, enabled)


func _line(parent: Control, color: Color, base: Font, base_size: int, caps: bool = false) -> Label:
	var label := OfficeUiStyle.make_label("", color, base, base_size, caps)
	if caps:
		label.uppercase = true
	parent.add_child(label)
	return label


func _add_gap(parent: Control, height: float) -> void:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(gap)


## cream, 2 px paper_edge border, radius 12, 16 px padding inside the border.
func _card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.CREAM
	style.border_color = OfficeUiStyle.PAPER_EDGE
	style.set_border_width_all(BORDER)
	style.set_corner_radius_all(RADIUS)
	style.anti_aliasing = true
	style.shadow_color = OfficeUiStyle.SHADOW
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 3)
	style.set_content_margin_all(PADDING + BORDER)
	return style
