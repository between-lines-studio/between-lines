extends PanelContainer
## Read-only listing. The active line is one-based, with zero for no highlight.

signal language_requested(language_id: String)

const TaskSkin = preload("res://features/ui/scripts/ui/learning_task_skin.gd")
const Languages = preload("res://features/learning/resources/language_activities.gd")
const KEYWORDS := [
	"if",
	"else",
	"elif",
	"while",
	"for",
	"in",
	"and",
	"or",
	"def",
	"class",
	"return",
	"let",
	"const",
	"of",
	"function",
	"new",
	"this",
	"self",
	"constructor",
]

var active_line := 0
var _font := SystemFont.new()
var _tokens := RegEx.new()
var _highlight := StyleBoxFlat.new()
var _success_highlight := StyleBoxFlat.new()
var _error_highlight := StyleBoxFlat.new()
var _quiet := StyleBoxFlat.new()
var _text_size := 15

@onready var _scroll: ScrollContainer = $Content/Scroll
@onready var _lines: VBoxContainer = $Content/Scroll/Lines
@onready var _tabs: Dictionary[String, Button] = {
	Languages.PYTHON: $Content/Tabs/Python,
	"javascript": $Content/Tabs/JS,
	"typescript": $Content/Tabs/TS,
}


func _ready() -> void:
	var board := TaskSkin.panel_style(&"chalk")
	board.bg_color = Color("#1c2b24")
	board.border_color = Color("#392716")
	board.set_border_width_all(5)
	board.set_corner_radius_all(6)
	board.set_content_margin_all(10)
	board.content_margin_top = 9
	board.content_margin_bottom = 10
	add_theme_stylebox_override("panel", board)
	_font.font_names = PackedStringArray(["Consolas", "Menlo", "DejaVu Sans Mono", "monospace"])
	_tokens.compile('"[^"]*"|[a-zA-Z_][a-zA-Z_0-9]*|[0-9]+|[=+*/<>!&|-]+')
	_highlight.bg_color = Color("#504d2b")
	_highlight.border_color = TaskSkin.TAPE
	_highlight.set_border_width_all(2)
	_highlight.set_corner_radius_all(6)
	_highlight.set_content_margin_all(4)
	_success_highlight.bg_color = Color("#244b31")
	_success_highlight.border_color = Color("#57c973")
	_success_highlight.set_border_width_all(2)
	_success_highlight.set_corner_radius_all(6)
	_success_highlight.set_content_margin_all(4)
	_error_highlight.bg_color = Color("#5e2424")
	_error_highlight.border_color = Color("#ef5350")
	_error_highlight.set_border_width_all(2)
	_error_highlight.set_corner_radius_all(6)
	_error_highlight.set_content_margin_all(4)
	_quiet.bg_color = Color.TRANSPARENT
	_quiet.set_content_margin_all(4)
	var group := ButtonGroup.new()
	for language_id in _tabs:
		var tab := _tabs[language_id]
		tab.button_group = group
		TaskSkin.apply_button(tab, &"language")
		var idle := TaskSkin.panel_style(&"language")
		idle.bg_color = Color("#2b3e35")
		idle.set_content_margin_all(2)
		tab.add_theme_font_size_override("font_size", 12)
		tab.add_theme_stylebox_override("normal", idle)
		tab.add_theme_stylebox_override("pressed", TaskSkin.panel_style(&"language"))
		tab.custom_minimum_size = Vector2(58 if language_id == Languages.PYTHON else 28, 25)
		tab.pressed.connect(language_requested.emit.bind(language_id))
	_lines.resized.connect(_fit_listing)
	get_viewport().size_changed.connect(_fit_listing)


func show_code(code: String, language_id: String) -> void:
	if language_id == Languages.JAVASCRIPT_TYPESCRIPT:
		language_id = "javascript"
	for id in _tabs:
		_tabs[id].button_pressed = id == language_id
	for row in _lines.get_children():
		_lines.remove_child(row)
		row.queue_free()
	active_line = 0
	_scroll.scroll_vertical = 0
	if code.is_empty():
		return
	for line in code.split("\n"):
		_add_line(line, _lines.get_child_count() + 1)
	highlight_line(1)


func line_count() -> int:
	return _lines.get_child_count()


func highlight_line(number: int, state: StringName = &"active") -> void:
	if active_line:
		_lines.get_child(active_line - 1).add_theme_stylebox_override("panel", _quiet)
	active_line = number if number > 0 and number <= line_count() else 0
	if active_line:
		var row := _lines.get_child(active_line - 1)
		var style := _highlight
		if state == &"correct":
			style = _success_highlight
		elif state == &"error":
			style = _error_highlight
		row.add_theme_stylebox_override("panel", style)
		_reveal_active.call_deferred()


func _reveal_active() -> void:
	# A new challenge can replace every row before the next layout pass.
	if is_inside_tree() and active_line:
		_scroll.ensure_control_visible(_lines.get_child(active_line - 1))


func _fit_listing() -> void:
	_scroll.custom_minimum_size.y = minf(_lines.size.y, get_viewport_rect().size.y * 0.38)


func _add_line(source: String, number: int) -> void:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", _quiet)
	var content := HBoxContainer.new()
	row.add_child(content)
	var gutter := Label.new()
	gutter.text = str(number)
	gutter.custom_minimum_size.x = 25
	gutter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gutter.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	gutter.add_theme_font_override("font", _font)
	gutter.add_theme_font_size_override("font_size", _text_size)
	gutter.add_theme_color_override("font_color", Color("#b3b59a"))
	content.add_child(gutter)
	var listing := RichTextLabel.new()
	listing.fit_content = true
	listing.scroll_active = false
	listing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	listing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	listing.add_theme_font_override("normal_font", _font)
	listing.add_theme_font_size_override("normal_font_size", _text_size)
	listing.add_theme_color_override("default_color", TaskSkin.CREAM)
	content.add_child(listing)
	_lines.add_child(row)
	var start := 0
	for token in _tokens.search_all(source):
		listing.add_text(source.substr(start, token.get_start() - start))
		var word := token.get_string()
		listing.push_color(_token_color(word))
		listing.add_text(word)
		listing.pop()
		start = token.get_end()
	listing.add_text(source.substr(start))


func _token_color(word: String) -> Color:
	if word in KEYWORDS:
		return Color("#ffba85")
	if word.is_valid_int() or word.begins_with('"'):
		return Color("#a7e48c")
	if not word.is_valid_identifier():
		return Color("#85d6ea")
	return TaskSkin.CREAM
