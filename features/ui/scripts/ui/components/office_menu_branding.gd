class_name OfficeMenuBranding
extends VBoxContainer

## The top of the menu rail: the company stamp, the title, the subtitle and the heading
## with its rule. Heights come from the text, so large_text reflows without overlapping.

const STAMP_TEXT_SIZE := 14
const STAMP_BORDER := 2
const STAMP_RADIUS := 6
const STAMP_PADDING := Vector2(8.0, 4.0)
const STAMP_TILT_DEGREES := -2.0
const TITLE_TEXT_SIZE := 52
## Pulls the title's two lines together so their baselines are 50 px apart.
const TITLE_LINE_SPACING := -14
const TITLE_SHADOW_OFFSET := 3
const SUBTITLE_TEXT_SIZE := 15
const HEADING_TEXT_SIZE := 14
const RULE_HEIGHT := 2.0
const RULE_ALPHA := 0.7
const STAMP_GAP := 12.0
const TITLE_GAP := 6.0
const SUBTITLE_GAP := 20.0
const LARGE_TEXT_SUBTITLE_GAP := 12.0
const HEADING_GAP := 6.0
const RULE_GAP := 12.0

@export var brand_text := "BYTEWORKS INC."
@export_multiline var title_text := "BETWEEN\nLINES"
@export var subtitle_text := "Trace the code. Understand the story."
@export var section_text := "CHOOSE YOUR SHIFT"

var _large_text := false
var _stamp_holder: Control
var _stamp: PanelContainer
var _brand_label: Label
var _title_label: Label
var _subtitle_label: Label
var _subtitle_gap: Control
var _section_label: Label
var _divider: ColorRect


func _ready() -> void:
	add_theme_constant_override(&"separation", 0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_stamp()
	_add_gap(STAMP_GAP)
	_title_label = OfficeUiStyle.make_label(
		title_text, OfficeUiStyle.CREAM, OfficeUiStyle.DISPLAY_FONT, TITLE_TEXT_SIZE, true
	)
	_title_label.name = "Title"
	_title_label.add_theme_constant_override(&"line_spacing", TITLE_LINE_SPACING)
	_title_label.add_theme_color_override(&"font_shadow_color", OfficeUiStyle.SIDEBAR_EDGE)
	_title_label.add_theme_constant_override(&"shadow_offset_x", 0)
	_title_label.add_theme_constant_override(&"shadow_offset_y", TITLE_SHADOW_OFFSET)
	_title_label.add_theme_constant_override(&"shadow_outline_size", 0)
	add_child(_title_label)
	_add_gap(TITLE_GAP)
	_subtitle_label = OfficeUiStyle.make_label(
		subtitle_text, OfficeUiStyle.KRAFT_LIGHT, OfficeUiStyle.BODY_FONT, SUBTITLE_TEXT_SIZE
	)
	_subtitle_label.name = "Subtitle"
	add_child(_subtitle_label)
	_subtitle_gap = _add_gap(SUBTITLE_GAP)
	_section_label = OfficeUiStyle.make_label(
		section_text, OfficeUiStyle.TAPE, OfficeUiStyle.DISPLAY_FONT, HEADING_TEXT_SIZE, true
	)
	_section_label.name = "Heading"
	add_child(_section_label)
	_add_gap(HEADING_GAP)
	_divider = ColorRect.new()
	_divider.name = "PaperRule"
	_divider.color = Color(OfficeUiStyle.PAPER_EDGE, RULE_ALPHA)
	_divider.custom_minimum_size.y = RULE_HEIGHT
	_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_divider)
	_add_gap(RULE_GAP)
	set_large_text(_large_text)


func configure(brand: String, title: String, subtitle: String, section: String) -> void:
	brand_text = brand
	title_text = title
	subtitle_text = subtitle
	section_text = section
	if not is_node_ready():
		return
	_brand_label.text = brand_text
	_title_label.text = title_text
	_subtitle_label.text = subtitle_text
	_section_label.text = section_text


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	if not is_node_ready():
		return
	_subtitle_gap.custom_minimum_size.y = LARGE_TEXT_SUBTITLE_GAP if enabled else SUBTITLE_GAP
	OfficeUiStyle.apply_large_text(self, enabled)


## The stamp is tilted, and containers reset rotation, so it sits in a plain holder that
## takes the stamp's size.
func _build_stamp() -> void:
	_stamp_holder = Control.new()
	_stamp_holder.name = "BrandStamp"
	_stamp_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stamp_holder)
	_stamp = PanelContainer.new()
	_stamp.name = "Stamp"
	_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp.rotation = deg_to_rad(STAMP_TILT_DEGREES)
	_stamp.add_theme_stylebox_override(&"panel", _stamp_style())
	_stamp_holder.add_child(_stamp)
	_brand_label = OfficeUiStyle.make_label(
		brand_text, OfficeUiStyle.TAPE, OfficeUiStyle.DISPLAY_FONT, STAMP_TEXT_SIZE, true
	)
	_brand_label.name = "Brand"
	# The stamp is as wide as its text; a wrapping label would have no width to give it.
	_brand_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_stamp.add_child(_brand_label)
	_stamp.minimum_size_changed.connect(_fit_stamp)
	_fit_stamp()


func _fit_stamp() -> void:
	var stamp_size := _stamp.get_combined_minimum_size()
	_stamp.size = stamp_size
	_stamp.pivot_offset = stamp_size * 0.5
	_stamp_holder.custom_minimum_size = stamp_size


func _stamp_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.draw_center = false
	style.border_color = OfficeUiStyle.TAPE
	style.set_border_width_all(STAMP_BORDER)
	style.set_corner_radius_all(STAMP_RADIUS)
	style.content_margin_left = STAMP_PADDING.x + STAMP_BORDER
	style.content_margin_right = STAMP_PADDING.x + STAMP_BORDER
	style.content_margin_top = STAMP_PADDING.y + STAMP_BORDER
	style.content_margin_bottom = STAMP_PADDING.y + STAMP_BORDER
	return style


func _add_gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(gap)
	return gap
