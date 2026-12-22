class_name CodeSnippetViewer
extends PanelContainer

## Reusable viewer for a [CodeSnippet].
## Shows the snippet as read-only, syntax-highlighted code with line numbers and
## an outline of every initial variable and control-flow structure.

signal snippet_opened(snippet: CodeSnippet)

const _TEXT_COLOR := Color("#FBF3DC")
const _MUTED_COLOR := Color("#C9B48A")
const _SECTION_COLOR := Color("#F5C842")
const _CONTROL_COLOR := Color("#F1A875")
const _DECLARATION_COLOR := Color("#7DCCDE")
const _KEYWORD_COLOR := Color("#D3B2FF")
const _NUMBER_COLOR := Color("#9FD98A")
const _STRING_COLOR := Color("#FFD28A")
const _COMMENT_COLOR := Color("#E3C58B")
const _SYMBOL_COLOR := Color("#FBF3DC")
const _FUNCTION_COLOR := Color("#8BC7FF")
const _MEMBER_COLOR := Color("#EFE4CF")
const _BACKGROUND_COLOR := Color("#244B3B")
const _PANEL_COLOR := Color("#FBF3DC")
const _INK_COLOR := Color("#2B1D10")
const _MUTED_INK_COLOR := Color("#574126")
const _PAPER_EDGE_COLOR := Color("#D6A747")
const _CHALK_EDGE_COLOR := Color("#6A9C75")
const _ACTIVE_LINE_HIGHLIGHT_COLOR := Color(0.96, 0.78, 0.26, 0.28)

const _DISPLAY_FONT_PATH := "res://features/ui/assets/fonts/fredoka.ttf"
const _BODY_FONT_PATH := "res://features/ui/assets/fonts/nunito.ttf"

const _CONTROL_KEYWORDS := [
	"if",
	"elif",
	"else",
	"for",
	"while",
	"match",
	"when",
	"break",
	"continue",
	"return",
	"pass",
	"await",
]
const _DECLARATION_KEYWORDS := [
	"var",
	"const",
	"func",
	"class_name",
	"extends",
	"enum",
	"signal",
]
const _OTHER_KEYWORDS := [
	"self",
	"true",
	"false",
	"null",
	"and",
	"or",
	"not",
	"in",
	"as",
	"is",
	"static",
	"export",
	"onready",
]

var _snippet: CodeSnippet
var _highlighted_line: int = 0
var _mono_font: Font
var _display_font: Font
var _body_font: Font
var _body_medium_font: Font
var _body_bold_font: Font

@onready var _code_panel: PanelContainer = $Layout/CodePanel
@onready var _outline_panel: PanelContainer = $Layout/OutlinePanel
@onready var _title_label: Label = $Layout/CodePanel/CodeLayout/Header/TitleLabel
@onready var _language_label: Label = $Layout/CodePanel/CodeLayout/Header/LanguageLabel
@onready var _code_display: CodeEdit = $Layout/CodePanel/CodeLayout/CodeDisplay
@onready var _outline_title: Label = $Layout/OutlinePanel/OutlineLayout/OutlineTitle

@onready var _variables_title: Label = (
	get_node(
		(
			"Layout/OutlinePanel/OutlineLayout/OutlineScroll/OutlineContent/"
			+ "VariablesSection/VariablesTitle"
		)
	)
	as Label
)

@onready var _variables_list: VBoxContainer = (
	get_node(
		(
			"Layout/OutlinePanel/OutlineLayout/OutlineScroll/OutlineContent/"
			+ "VariablesSection/VariablesList"
		)
	)
	as VBoxContainer
)

@onready var _control_flow_title: Label = (
	get_node(
		(
			"Layout/OutlinePanel/OutlineLayout/OutlineScroll/OutlineContent/"
			+ "ControlFlowSection/ControlFlowTitle"
		)
	)
	as Label
)

@onready var _control_flow_list: VBoxContainer = (
	get_node(
		(
			"Layout/OutlinePanel/OutlineLayout/OutlineScroll/OutlineContent/"
			+ "ControlFlowSection/ControlFlowList"
		)
	)
	as VBoxContainer
)


func _ready() -> void:
	_apply_theme()
	_code_display.syntax_highlighter = _build_highlighter()
	_code_display.set_tab_size(4)
	if _snippet != null:
		_render()


## Sets the snippet, renders it, and makes the viewer visible.
## Call this when a challenge starts and its code snippet opens.
func open(snippet: CodeSnippet) -> void:
	set_snippet(snippet)
	visible = true


## Replaces the displayed snippet without changing visibility.
func set_snippet(snippet: CodeSnippet) -> void:
	_snippet = snippet
	if is_node_ready():
		_render()
	snippet_opened.emit(snippet)


func get_snippet() -> CodeSnippet:
	return _snippet


## Empties the viewer so it can be reused for the next challenge.
func clear() -> void:
	_snippet = null
	clear_active_line_highlight()
	if not is_node_ready():
		return
	_code_display.text = ""
	_title_label.text = "No snippet loaded"
	_language_label.text = ""
	_clear_container(_variables_list)
	_clear_container(_control_flow_list)


## Highlights a 1-based executing code line during live trace visualization.
## Passing 0 or a negative value clears the active highlight.
func highlight_active_line(line_number: int) -> void:
	clear_active_line_highlight()
	if line_number <= 0:
		return
	_highlighted_line = line_number
	if not is_node_ready() or _code_display == null:
		return
	var zero_based := line_number - 1
	if zero_based < 0 or zero_based >= _code_display.get_line_count():
		return
	_code_display.set_line_background_color(zero_based, _ACTIVE_LINE_HIGHLIGHT_COLOR)
	_code_display.set_caret_line(zero_based)
	_code_display.center_viewport_to_caret()


func clear_active_line_highlight() -> void:
	if is_node_ready() and _code_display != null and _highlighted_line > 0:
		var prev_index := _highlighted_line - 1
		if prev_index >= 0 and prev_index < _code_display.get_line_count():
			_code_display.set_line_background_color(prev_index, Color(0.0, 0.0, 0.0, 0.0))
	_highlighted_line = 0


func get_highlighted_line() -> int:
	return _highlighted_line


func _render() -> void:
	if _snippet == null:
		clear()
		return

	_title_label.text = _snippet.title if not _snippet.title.is_empty() else "Code snippet"
	_language_label.text = _snippet.language.to_upper() if not _snippet.language.is_empty() else ""
	_code_display.text = _normalize_code(_snippet.get_code())
	_render_variables()
	_render_control_flow()


func _normalize_code(code: String) -> String:
	return code.replace("\r\n", "\n").replace("\r", "\n").replace("\t", "    ")


func _render_variables() -> void:
	_clear_container(_variables_list)
	if _snippet.initial_variables.is_empty():
		_variables_list.add_child(_make_entry("No initial variables declared.", true))
		return

	for variable in _snippet.initial_variables:
		if variable == null:
			continue
		var details := ""
		if not variable.type_hint.is_empty():
			details += ": " + variable.type_hint
		if not variable.initial_value.is_empty():
			details += " = " + variable.initial_value
		var text := "- %s%s" % [variable.name, details]
		if variable.line > 0:
			text += "  (line %d)" % variable.line
		if not variable.description.is_empty():
			text += "\n    " + variable.description
		_variables_list.add_child(_make_entry(text, false))


func _render_control_flow() -> void:
	_clear_container(_control_flow_list)
	if _snippet.control_flow.is_empty():
		_control_flow_list.add_child(_make_entry("No control-flow structures defined.", true))
		return

	for node in _snippet.control_flow:
		if node == null:
			continue
		var indent := "    ".repeat(maxi(0, node.depth))
		var kind := node.kind if not node.kind.is_empty() else "block"
		var text := "%s> %s" % [indent, kind]
		if not node.condition.is_empty():
			text += " " + node.condition
		if node.line > 0:
			text += "  (line %d)" % node.line
		if not node.description.is_empty():
			text += "\n%s    %s" % [indent, node.description]
		_control_flow_list.add_child(_make_entry(text, false))


func _make_entry(text: String, muted: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_override("font", _body_medium_font)
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", _MUTED_INK_COLOR if muted else _INK_COLOR)
	return label


func _clear_container(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _apply_theme() -> void:
	_display_font = _font_with_weight(load(_DISPLAY_FONT_PATH) as Font, 600)
	_body_font = load(_BODY_FONT_PATH) as Font
	_body_medium_font = _font_with_weight(_body_font, 550)
	_body_bold_font = _font_with_weight(_body_font, 700)
	_mono_font = SystemFont.new()
	_mono_font.font_names = PackedStringArray(
		[
			"Consolas",
			"Menlo",
			"DejaVu Sans Mono",
			"Courier New",
			"monospace",
		]
	)

	_mono_font.font_weight = 500
	_code_display.add_theme_font_override("font", _mono_font)
	_code_display.add_theme_font_size_override("font_size", 15)
	_code_display.add_theme_color_override("font_color", _TEXT_COLOR)
	_code_display.add_theme_color_override("font_readonly_color", _TEXT_COLOR)
	_code_display.add_theme_color_override("background_color", _BACKGROUND_COLOR)
	_code_display.add_theme_color_override("line_number_color", Color("#E3C58B"))
	_code_display.add_theme_color_override("current_line_color", Color(0, 0, 0, 0))

	for label: Label in [
		_title_label, _language_label, _outline_title, _variables_title, _control_flow_title
	]:
		label.add_theme_font_override("font", _body_medium_font)
		label.add_theme_font_size_override("font_size", 14)

	_title_label.add_theme_font_override("font", _display_font)
	_title_label.add_theme_font_size_override("font_size", 20)
	_title_label.add_theme_color_override("font_color", _TEXT_COLOR)
	_language_label.add_theme_font_size_override("font_size", 12)
	_language_label.add_theme_color_override("font_color", _SECTION_COLOR)
	_outline_title.add_theme_font_override("font", _display_font)
	_outline_title.add_theme_font_size_override("font_size", 20)
	_outline_title.add_theme_color_override("font_color", _INK_COLOR)
	_variables_title.add_theme_font_override("font", _body_bold_font)
	_variables_title.add_theme_font_size_override("font_size", 15)
	_variables_title.add_theme_color_override("font_color", Color("#8A5A12"))
	_control_flow_title.add_theme_font_override("font", _body_bold_font)
	_control_flow_title.add_theme_font_size_override("font_size", 15)
	_control_flow_title.add_theme_color_override("font_color", Color("#8A5A12"))

	add_theme_stylebox_override("panel", _make_panel_style(Color("#C79A5F"), _INK_COLOR, 16))
	_code_panel.add_theme_stylebox_override(
		"panel", _make_panel_style(_BACKGROUND_COLOR, _CHALK_EDGE_COLOR, 12)
	)
	_outline_panel.add_theme_stylebox_override(
		"panel", _make_panel_style(_PANEL_COLOR, _PAPER_EDGE_COLOR, 12)
	)


func _make_panel_style(background: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(12)
	return style


func _font_with_weight(base_font: Font, weight: int) -> FontVariation:
	var variation := FontVariation.new()
	variation.base_font = base_font
	var weight_axis := TextServerManager.get_primary_interface().name_to_tag("wght")
	variation.variation_opentype = {weight_axis: weight}
	return variation


func _build_highlighter() -> CodeHighlighter:
	var highlighter := CodeHighlighter.new()
	highlighter.number_color = _NUMBER_COLOR
	highlighter.symbol_color = _SYMBOL_COLOR
	highlighter.function_color = _FUNCTION_COLOR
	highlighter.member_variable_color = _MEMBER_COLOR

	for keyword in _CONTROL_KEYWORDS:
		highlighter.add_keyword_color(keyword, _CONTROL_COLOR)
	for keyword in _DECLARATION_KEYWORDS:
		highlighter.add_keyword_color(keyword, _DECLARATION_COLOR)
	for keyword in _OTHER_KEYWORDS:
		highlighter.add_keyword_color(keyword, _KEYWORD_COLOR)

	highlighter.add_color_region("#", "", _COMMENT_COLOR, true)
	highlighter.add_color_region('"', '"', _STRING_COLOR)
	highlighter.add_color_region("'", "'", _STRING_COLOR)
	return highlighter
