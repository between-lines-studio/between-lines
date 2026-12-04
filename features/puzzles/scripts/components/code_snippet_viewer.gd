class_name CodeSnippetViewer
extends PanelContainer

## Reusable viewer for a [CodeSnippet].
## Shows the snippet as read-only, syntax-highlighted code with line numbers and
## an outline of every initial variable and control-flow structure.

signal snippet_opened(snippet: CodeSnippet)

const _TEXT_COLOR := Color(0.88, 0.90, 0.93)
const _MUTED_COLOR := Color(0.62, 0.68, 0.74)
const _SECTION_COLOR := Color(0.55, 0.78, 1.00)
const _CONTROL_COLOR := Color(1.00, 0.68, 0.36)
const _DECLARATION_COLOR := Color(0.40, 0.85, 0.95)
const _KEYWORD_COLOR := Color(0.78, 0.62, 0.98)
const _NUMBER_COLOR := Color(0.62, 0.92, 0.58)
const _STRING_COLOR := Color(0.96, 0.78, 0.48)
const _COMMENT_COLOR := Color(0.50, 0.58, 0.54)
const _SYMBOL_COLOR := Color(0.82, 0.86, 0.90)
const _FUNCTION_COLOR := Color(0.58, 0.82, 1.00)
const _MEMBER_COLOR := Color(0.86, 0.88, 0.96)
const _BACKGROUND_COLOR := Color(0.055, 0.065, 0.085, 1.0)
const _PANEL_COLOR := Color(0.075, 0.085, 0.105, 1.0)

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
var _mono_font: Font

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
	if not is_node_ready():
		return
	_code_display.text = ""
	_title_label.text = "No snippet loaded"
	_language_label.text = ""
	_clear_container(_variables_list)
	_clear_container(_control_flow_list)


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
		var text := "• %s%s" % [variable.name, details]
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
		var text := "%s▸ %s" % [indent, kind]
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
	label.add_theme_font_override("font", _mono_font)
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", _MUTED_COLOR if muted else _TEXT_COLOR)
	return label


func _clear_container(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _apply_theme() -> void:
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

	_code_display.add_theme_font_override("font", _mono_font)
	_code_display.add_theme_font_size_override("font_size", 15)
	_code_display.add_theme_color_override("font_color", _TEXT_COLOR)
	_code_display.add_theme_color_override("font_readonly_color", _TEXT_COLOR)
	_code_display.add_theme_color_override("background_color", _BACKGROUND_COLOR)
	_code_display.add_theme_color_override("line_number_color", _MUTED_COLOR)
	_code_display.add_theme_color_override("current_line_color", Color(0, 0, 0, 0))

	for label: Label in [
		_title_label, _language_label, _outline_title, _variables_title, _control_flow_title
	]:
		label.add_theme_font_override("font", _mono_font)
		label.add_theme_font_size_override("font_size", 14)
		label.add_theme_color_override("font_color", _TEXT_COLOR)

	_title_label.add_theme_font_size_override("font_size", 17)
	_outline_title.add_theme_color_override("font_color", _SECTION_COLOR)
	_variables_title.add_theme_color_override("font_color", _SECTION_COLOR)
	_control_flow_title.add_theme_color_override("font_color", _SECTION_COLOR)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = _PANEL_COLOR
	panel_style.set_corner_radius_all(6)
	panel_style.set_content_margin_all(12)
	add_theme_stylebox_override("panel", panel_style)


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
