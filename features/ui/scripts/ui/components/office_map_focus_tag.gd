@tool
class_name OfficeMapFocusTag
extends PanelContainer

## The small cream label beside the focused or hovered map node (level_map.md, "Focus tag"):
## the floor's title in Nunito Bold, then " · " and the state word in Fredoka caps. When that is
## too wide it breaks before " · ", so the state word starts the second line, without
## the dot. A chapter's last floor adds "End of Chapter {c}" on its own line. It ignores the mouse.

const MAX_WIDTH := 240.0
const LARGE_TEXT_MAX_WIDTH := 288.0
const TITLE_SIZE := 14
const WORD_SIZE := 12
const PADDING := Vector2(10.0, 6.0)
const SEPARATOR := " · "

## The leader (level_map.md, Focus tag placement): a solid 2 px tape line from the focus ring
## ending in a 6 px tape dot at the tag's edge, part of the focus cue.
const LEADER_WIDTH := 2.0
const LEADER_DOT := 6.0

var _label: RichTextLabel
var _large_text := false
var _title := ""
var _word := ""
var _extra := ""
## The leader to the node (level_map.md, Focus tag placement), in this tag's coordinates. The
## tag draws it so it shows above the nodes; empty when the tag sits close to its node.
var _leader := PackedVector2Array()


func _init() -> void:
	name = "FocusTag"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.CREAM
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = PADDING.x
	style.content_margin_right = PADDING.x
	style.content_margin_top = PADDING.y
	style.content_margin_bottom = PADDING.y
	add_theme_stylebox_override(&"panel", style)
	_label = RichTextLabel.new()
	_label.name = "Text"
	_label.bbcode_enabled = false
	_label.fit_content = true
	_label.scroll_active = false
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_color_override(&"default_color", OfficeUiStyle.INK)
	add_child(_label)


## extra, when not empty, is a line of its own under the title and state.
func show_text(title: String, word: String, extra: String = "") -> void:
	_title = title
	_word = word
	_extra = extra
	_rebuild()
	visible = true


## points: [rim point, tag point] in the parent's coordinates, or empty for no leader.
func set_leader(points: PackedVector2Array) -> void:
	var local := PackedVector2Array()
	for point: Vector2 in points:
		local.append(point - position)
	if local != _leader:
		_leader = local
		queue_redraw()


func _draw() -> void:
	if _leader.size() == 2:
		draw_line(_leader[0], _leader[1], OfficeUiStyle.TAPE, LEADER_WIDTH, true)
		draw_circle(_leader[1], LEADER_DOT * 0.5, OfficeUiStyle.TAPE, true, -1.0, true)


func text() -> String:
	return _label.get_parsed_text()


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	if visible:
		_rebuild()


func _rebuild() -> void:
	var title_size := OfficeUiStyle.text_size(TITLE_SIZE, _large_text)
	var word_size := OfficeUiStyle.text_size(WORD_SIZE, _large_text)
	var title_font := OfficeUiStyle.bold(OfficeUiStyle.BODY_FONT, title_size)
	var word_font := OfficeUiStyle.bold(OfficeUiStyle.DISPLAY_FONT, word_size, true)
	var limit := (LARGE_TEXT_MAX_WIDTH if _large_text else MAX_WIDTH) - PADDING.x * 2.0
	var title_width := (
		title_font.get_string_size(_title + SEPARATOR, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x
	)
	var word_width := (
		word_font.get_string_size(_word.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, word_size).x
	)
	var one_line := title_width + word_width + 4.0 <= limit
	_label.clear()
	_label.push_font(title_font, title_size)
	# Wrapped, the state word starts the second line on its own, without the dot.
	_label.add_text(_title + (SEPARATOR if one_line else "\n"))
	_label.pop()
	_label.push_font(word_font, word_size)
	_label.add_text(_word.to_upper())
	_label.pop()
	var natural := title_width + word_width + 4.0
	if not _extra.is_empty():
		_label.push_font(title_font, title_size)
		_label.add_text("\n" + _extra)
		_label.pop()
		natural = maxf(
			natural,
			title_font.get_string_size(_extra, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x + 4.0
		)
	_label.custom_minimum_size.x = minf(natural, limit)
	reset_size()
