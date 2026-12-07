class_name OfficeMenuBranding
extends Control

const CREAM := Color("#fbf3dc")
const KRAFT_LIGHT := Color("#e3c896")
const PAPER_EDGE := Color("#c9a86a")
const TAPE := Color("#f5c842")
const DISPLAY_FONT := preload("res://features/ui/assets/fonts/fredoka.ttf")
const BODY_FONT := preload("res://features/ui/assets/fonts/nunito.ttf")

@export var brand_text := "BYTEWORKS INC."
@export_multiline var title_text := "BETWEEN\nLINES"
@export_multiline var subtitle_text := "Trace the code.\nUnderstand the story."
@export var section_text := "CHOOSE YOUR SHIFT"

var _brand_label: Label
var _title_label: Label
var _subtitle_label: Label
var _section_label: Label
var _divider: ColorRect


func _ready() -> void:
	_brand_label = _make_label(brand_text, TAPE, DISPLAY_FONT)
	_title_label = _make_label(title_text, CREAM, DISPLAY_FONT)
	_subtitle_label = _make_label(subtitle_text, KRAFT_LIGHT, BODY_FONT)
	_section_label = _make_label(section_text, TAPE, DISPLAY_FONT)
	_divider = ColorRect.new()
	_divider.name = "PaperRule"
	_divider.color = Color(PAPER_EDGE, 0.7)
	_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_divider)


func apply_layout(panel_width: float, scale_factor: float) -> void:
	if _brand_label == null:
		return
	var pad := 26.0 * scale_factor
	size = Vector2(panel_width, 295.0 * scale_factor)
	_brand_label.position = Vector2(pad, 34.0 * scale_factor)
	_brand_label.size = Vector2(panel_width - pad * 2.0, 26.0 * scale_factor)
	_brand_label.add_theme_font_size_override(&"font_size", maxi(12, roundi(16.0 * scale_factor)))
	_title_label.position = Vector2(pad - 2.0, 82.0 * scale_factor)
	_title_label.size = Vector2(panel_width - pad * 1.5, 106.0 * scale_factor)
	_title_label.add_theme_font_size_override(&"font_size", roundi(48.0 * scale_factor))
	_subtitle_label.position = Vector2(pad, 201.0 * scale_factor)
	_subtitle_label.size = Vector2(panel_width - pad * 2.0, 50.0 * scale_factor)
	_subtitle_label.add_theme_font_size_override(
		&"font_size", maxi(12, roundi(16.0 * scale_factor))
	)
	_section_label.position = Vector2(pad, 267.0 * scale_factor)
	_section_label.size = Vector2(panel_width - pad * 2.0, 22.0 * scale_factor)
	_section_label.add_theme_font_size_override(&"font_size", maxi(12, roundi(13.0 * scale_factor)))
	_divider.position = Vector2(pad, 293.0 * scale_factor)
	_divider.size = Vector2(panel_width - pad * 2.0, 2.0 * scale_factor)


func configure(brand: String, title: String, subtitle: String, section: String) -> void:
	brand_text = brand
	title_text = title
	subtitle_text = subtitle
	section_text = section
	if _brand_label == null:
		return
	_brand_label.text = brand_text
	_title_label.text = title_text
	_subtitle_label.text = subtitle_text
	_section_label.text = section_text


func _make_label(caption: String, color: Color, font_file: FontFile) -> Label:
	var label := Label.new()
	label.text = caption
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override(&"font", _bold(font_file))
	label.add_theme_color_override(&"font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(label)
	return label


func _bold(base: FontFile) -> FontVariation:
	var variation := FontVariation.new()
	variation.base_font = base
	var weight_axis := TextServerManager.get_primary_interface().name_to_tag("wght")
	variation.variation_opentype = {weight_axis: 700}
	return variation
