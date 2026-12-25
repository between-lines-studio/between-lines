@tool
class_name OfficeFloorCard
extends Control

## The floor directory's SELECTED FLOOR memo (level_map.md, "Floor card"): a taped cream card
## with "FLOOR 04 · CH 1", the floor's name, its status tag, its objective, its concept, the
## C1-C4 request line and a note. Each block's line limit is a maximum, not reserved space:
## every block is sized to its own text and blocks sit 4 px apart. The card itself keeps its
## worst-case height, so the rail never jumps and the spare height collects below the note.
## Text past a limit ends in an ellipsis and shows in full as the block's tooltip. Text is
## ink or kraft_dark only; every tag has a glyph and a word.

const WIDTH := 332.0
const PADDING := 16.0
const BORDER := 2
const RADIUS := 12
const TAPE_SIZE := Vector2(40.0, 14.0)
const TAPE_DEGREES := -6.0
const TAPE_LEFT := 24.0
const TOP_SIZE := 14
const NAME_SIZE := 22
const BODY_SIZE := 14
const BLOCK_GAP := 4.0
const OBJECTIVE_LINES := 3
const CONCEPT_LINES := 2
const REQUEST_LINES := 2
## The card height reserves NOTE_RESERVED_LINES for the note (the state line or a request's
## description). A chapter end adds "End of Chapter {c}" and, once approved, the line back to
## the trunk; those grow into the spare height below the note, up to NOTE_LINES.
const NOTE_RESERVED_LINES := 2
const NOTE_LINES := 5
const HUB_TOP_TEXT := "GROUND · ENTRANCE"
const HUB_TITLE := "Lift Lobby"
const HUB_OBJECTIVE := "Each approved floor opens the next."
const NOT_READY_NOTE := "Not ready yet. This floor's cards can't run in the game."
## The request line breaks only after " · ": the space before the dot and the spaces inside a
## segment ("C4 Debug + Main + Explain") are non-breaking.
const NBSP := "\u00a0"
const REQUEST_SEPARATOR := NBSP + "· "

var _large_text := false
var _progress := OfficeFloorTile.Progress.LOCKED
var _panel: PanelContainer
var _top_label: Label
var _name_label: Label
var _tag: FloorTag
var _objective_label: Label
var _concept_label: Label
var _requests_label: RichTextLabel
var _note_label: Label
var _number := -1
var _blocking := 0
var _note := ""
var _focused_request := 0
var _extra := ""


## The card's status stamp: glyph and caps word. Next up and approved are filled stamps
## (approved tilted -3°); not ready is ink on a #A39276 plate; open has a solid ink outline;
## locked a dashed kraft_dark one.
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
			OfficeFloorTile.Progress.NOT_READY:
				draw_style_box(_fill(OfficeFloorNode.NOT_READY_FILL), rect)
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
	custom_minimum_size.x = WIDTH
	_panel = PanelContainer.new()
	_panel.name = "Card"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_theme_stylebox_override(&"panel", _card_style())
	add_child(_panel)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", int(BLOCK_GAP))
	_panel.add_child(column)
	_top_label = _line(column, OfficeUiStyle.KRAFT_DARK, OfficeUiStyle.DISPLAY_FONT, TOP_SIZE, true)
	_top_label.name = "Number"
	_name_label = _line(column, OfficeUiStyle.INK, OfficeUiStyle.DISPLAY_FONT, NAME_SIZE)
	_name_label.name = "FloorName"
	_name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_tag = FloorTag.new()
	_tag.name = "Tag"
	column.add_child(_tag)
	_objective_label = _block(column, "Objective", OfficeUiStyle.INK, OBJECTIVE_LINES)
	_concept_label = _block(column, "Concept", OfficeUiStyle.KRAFT_DARK, CONCEPT_LINES)
	_concept_label.tooltip_text = "Concept"
	_requests_label = RichTextLabel.new()
	_requests_label.name = "Requests"
	_requests_label.bbcode_enabled = true
	_requests_label.fit_content = true
	_requests_label.scroll_active = false
	_requests_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_requests_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_requests_label.add_theme_color_override(&"default_color", OfficeUiStyle.INK)
	column.add_child(_requests_label)
	_note_label = _block(column, "Note", OfficeUiStyle.INK, NOTE_LINES)
	var spare := Control.new()
	spare.name = "Spare"
	spare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spare.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spare)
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


## "FLOOR 04 · CH 1" (the label is uppercase).
static func top_line(number: int) -> String:
	return "Floor %02d · CH %d" % [number, FloorDirectory.chapter_for(number)]


## The guidance line for a state; blocking is the floor to get approved for a locked one.
static func note_for(state: OfficeFloorTile.Progress, blocking: int) -> String:
	match state:
		OfficeFloorTile.Progress.NEXT_UP:
			return "Your next floor."
		OfficeFloorTile.Progress.OPEN:
			return "Open. You can start it any time."
		OfficeFloorTile.Progress.APPROVED:
			return "Approved. You can visit it again."
		OfficeFloorTile.Progress.NOT_READY:
			return NOT_READY_NOTE
	return "Locked until Floor %d is approved." % blocking


static func loading_note(number: int) -> String:
	return "Taking the lift to Floor %d." % number


## "C1 Guided · C2 Act · C3 Act · C4 Explain"; the focused request (1-4) is underlined.
static func request_line(number: int, focused: int = 0) -> String:
	var parts := PackedStringArray()
	var kinds := FloorDirectory.challenge_kinds_for(number)
	for index: int in kinds.size():
		var label := OfficeMapLayout.request_label(kinds[index])
		var part := "C%d%s%s" % [index + 1, NBSP, label.replace(" ", NBSP)]
		if index + 1 == focused:
			part = "[u]%s[/u]" % part
		parts.append(part)
	return REQUEST_SEPARATOR.join(parts)


## Shows a floor. note replaces the state's guidance line when it isn't empty; focused_request
## (1-4) underlines that request and shows its description as the note. extra adds lines under
## the note (a chapter end's).
func show_floor(
	number: int,
	state: OfficeFloorTile.Progress,
	blocking: int,
	note: String = "",
	focused_request: int = 0,
	extra: String = ""
) -> void:
	_number = number
	_progress = state
	_blocking = blocking
	_note = note
	_focused_request = focused_request
	_extra = extra
	if not is_node_ready():
		return
	_tag.visible = true
	_requests_label.visible = true
	_set_block(_top_label, top_line(number))
	_set_block(_name_label, FloorDirectory.title_for(number))
	_tag.set_state(state, _large_text)
	_set_block(_objective_label, FloorDirectory.objective_for(number))
	_set_block(_concept_label, FloorDirectory.concept_for(number))
	_concept_label.tooltip_text = "Concept: " + FloorDirectory.concept_for(number)
	_requests_label.text = request_line(number, focused_request)
	var shown := note
	if shown.is_empty() and focused_request > 0:
		var kinds := FloorDirectory.challenge_kinds_for(number)
		if focused_request <= kinds.size():
			shown = OfficeMapLayout.request_description(kinds[focused_request - 1])
	if shown.is_empty():
		shown = note_for(state, blocking)
	# A chapter end's "End of Chapter {c}" and trunk-return line, each on its own line.
	_set_block(_note_label, shown if extra.is_empty() else shown + "\n" + extra)


## Shows START (the Lift Lobby) with note as its guidance line.
func show_hub(note: String) -> void:
	_number = 0
	_note = note
	_focused_request = 0
	_extra = ""
	if not is_node_ready():
		return
	_set_block(_top_label, HUB_TOP_TEXT)
	_set_block(_name_label, HUB_TITLE)
	_tag.visible = false
	_set_block(_objective_label, HUB_OBJECTIVE)
	_set_block(_concept_label, "")
	_requests_label.text = ""
	_requests_label.visible = false
	_set_block(_note_label, note)


func shown_number() -> int:
	return _number


func note_text() -> String:
	return _note_label.text if is_node_ready() else ""


func request_text() -> String:
	return _requests_label.text if is_node_ready() else ""


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	if not is_node_ready():
		return
	OfficeUiStyle.apply_large_text(self, enabled)
	var body := OfficeUiStyle.text_size(BODY_SIZE, enabled)
	_requests_label.add_theme_font_override(
		&"normal_font", OfficeUiStyle.bold(OfficeUiStyle.BODY_FONT, body)
	)
	_requests_label.add_theme_font_size_override(&"normal_font_size", body)
	_tag.set_state(_progress, enabled)
	custom_minimum_size.y = worst_case_height()
	if _number > 0:
		show_floor(_number, _progress, _blocking, _note, _focused_request, _extra)
	elif _number == 0:
		show_hub(_note)


## The card's height with every block at its limit (the note at NOTE_RESERVED_LINES) and the gaps
## around the spare space, so the rail below never moves as the selection changes.
func worst_case_height() -> float:
	var blocks := (
		_top_label.get_line_height()
		+ _name_label.get_line_height()
		+ _tag.get_combined_minimum_size().y
		+ _lines_height(_objective_label, OBJECTIVE_LINES)
		+ _lines_height(_concept_label, CONCEPT_LINES)
		+ _lines_height(_note_label, REQUEST_LINES)
		+ _lines_height(_note_label, NOTE_RESERVED_LINES)
	)
	return ceilf(blocks + BLOCK_GAP * 7.0 + (PADDING + BORDER) * 2.0)


## lines lines of label's text as the font draws them (Nunito 14 is 21 px a line here, not
## the spec's rounded 20), plus its line spacing between lines.
func _lines_height(label: Label, lines: int) -> float:
	var spacing := float(label.get_theme_constant(&"line_spacing"))
	return label.get_line_height() * lines + spacing * (lines - 1)


func _block(parent: Control, block_name: String, color: Color, lines: int) -> Label:
	var label := _line(parent, color, OfficeUiStyle.BODY_FONT, BODY_SIZE)
	label.name = block_name
	label.max_lines_visible = lines
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.clip_text = true
	label.mouse_filter = Control.MOUSE_FILTER_PASS
	return label


## Sets a block's text and sizes it to that text, up to its line limit. A clipped, ellipsised
## Label only asks for one line, so the height is set from the wrapped line count at the card's
## fixed text width; an empty block takes no room.
func _set_block(label: Label, text: String) -> void:
	label.text = text
	label.tooltip_text = text if label != _concept_label else label.tooltip_text
	if label.max_lines_visible <= 0:
		return
	label.visible = not text.is_empty()
	# The column's fixed width inside the padding and border, whatever the last layout pass left.
	label.size.x = WIDTH - 2.0 * (PADDING + BORDER)
	var lines := clampi(label.get_line_count(), 1, label.max_lines_visible)
	label.custom_minimum_size.y = _lines_height(label, lines)


func _line(parent: Control, color: Color, base: Font, base_size: int, caps: bool = false) -> Label:
	var label := OfficeUiStyle.make_label("", color, base, base_size, caps)
	if caps:
		label.uppercase = true
	parent.add_child(label)
	return label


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
