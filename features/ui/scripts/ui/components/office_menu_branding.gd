@tool
class_name OfficeMenuBranding
extends VBoxContainer

## The top of the menu rail: the company stamp, the title and the subtitle. The nodes and
## their look live in office_menu_branding.tscn; the exports below set their text (also in
## the editor, so a screen that overrides them, like the floor directory, shows its own).
## Heights come from the text, so large_text reflows without overlapping. The gap below the
## subtitle belongs to the rail column.

## The sizes the scene's labels use; large_text rescales from these.
const STAMP_TEXT_SIZE := 14
const TITLE_TEXT_SIZE := 52
const SUBTITLE_TEXT_SIZE := 15

@export var brand_text := "BYTEWORKS INC.":
	set(value):
		brand_text = value
		_show_text()
@export_multiline var title_text := "BETWEEN\nLINES":
	set(value):
		title_text = value
		_show_text()
@export var subtitle_text := "Trace the code. Understand the story.":
	set(value):
		subtitle_text = value
		_show_text()
## The title's text size. The floor directory sets 30 for its one-line heading.
@export var title_text_size := TITLE_TEXT_SIZE:
	set(value):
		title_text_size = value
		_show_text()

## Dark text for a paper sign (the title screen). Off, the text is light for the dark sidebar.
@export var on_paper := false

var _large_text := false

@onready var _stamp_holder: Control = $BrandStamp
@onready var _stamp: PanelContainer = $BrandStamp/Stamp
@onready var _brand_label: Label = $BrandStamp/Stamp/Brand
@onready var _title_label: Label = $Title
@onready var _subtitle_label: Label = $Subtitle


func _ready() -> void:
	_show_text()
	_stamp.minimum_size_changed.connect(_fit_stamp)
	_fit_stamp()
	if on_paper:
		_use_paper_colors()
	if Engine.is_editor_hint():
		return
	# The scene already has this look; style_text records it so large_text can rescale it.
	OfficeUiStyle.style_text(_brand_label, OfficeUiStyle.DISPLAY_FONT, STAMP_TEXT_SIZE, true)
	OfficeUiStyle.style_text(_title_label, OfficeUiStyle.DISPLAY_FONT, title_text_size, true)
	OfficeUiStyle.style_text(_subtitle_label, OfficeUiStyle.BODY_FONT, SUBTITLE_TEXT_SIZE)
	set_large_text(_large_text)


func _use_paper_colors() -> void:
	var stamp_style: StyleBoxFlat = _stamp.get_theme_stylebox(&"panel").duplicate()
	stamp_style.border_color = OfficeUiStyle.STAMP_RED
	_stamp.add_theme_stylebox_override(&"panel", stamp_style)
	_brand_label.add_theme_color_override(&"font_color", OfficeUiStyle.STAMP_RED)
	_title_label.add_theme_color_override(&"font_color", OfficeUiStyle.INK)
	_title_label.add_theme_color_override(&"font_shadow_color", OfficeUiStyle.PAPER_EDGE)
	_subtitle_label.add_theme_color_override(&"font_color", OfficeUiStyle.INK)


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	if not is_node_ready():
		return
	OfficeUiStyle.apply_large_text(self, enabled)


func _show_text() -> void:
	if not is_node_ready():
		return
	_brand_label.text = brand_text
	_title_label.text = title_text
	_subtitle_label.text = subtitle_text
	if title_text_size != TITLE_TEXT_SIZE:
		_title_label.add_theme_font_size_override(&"font_size", title_text_size)


## The stamp is tilted, and containers reset rotation, so it sits in a plain holder that
## takes the stamp's size.
func _fit_stamp() -> void:
	var stamp_size := _stamp.get_combined_minimum_size()
	_stamp.size = stamp_size
	_stamp.pivot_offset = stamp_size * 0.5
	_stamp_holder.custom_minimum_size = stamp_size
