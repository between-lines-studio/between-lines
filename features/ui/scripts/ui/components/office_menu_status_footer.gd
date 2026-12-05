class_name OfficeMenuStatusFooter
extends Control

const CREAM := Color("#fbf3dc")
const KRAFT_LIGHT := Color("#e3c896")
const BODY_FONT := preload("res://features/ui/assets/fonts/nunito.ttf")

@export var initial_status := "Read the notes. Rebuild the Work Queue. See what happens."
@export var footer_text := "A WARM OFFICE. A MESSY WORK QUEUE."

var _status_label: Label
var _footer_label: Label


func _ready() -> void:
	_status_label = _make_label(initial_status, CREAM)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_footer_label = _make_label(footer_text, KRAFT_LIGHT)


func apply_layout(panel_width: float, scale_factor: float) -> void:
	if _status_label == null:
		return
	var pad := 26.0 * scale_factor
	size = Vector2(panel_width, 700.0 * scale_factor)
	_status_label.position = Vector2(pad, 613.0 * scale_factor)
	_status_label.size = Vector2(panel_width - pad * 2.0, 53.0 * scale_factor)
	_status_label.add_theme_font_size_override(&"font_size", maxi(12, roundi(13.0 * scale_factor)))
	_footer_label.position = Vector2(pad, 678.0 * scale_factor)
	_footer_label.size = Vector2(panel_width - pad * 2.0, 22.0 * scale_factor)
	_footer_label.add_theme_font_size_override(&"font_size", maxi(12, roundi(12.0 * scale_factor)))


func set_status(message: String) -> void:
	if _status_label != null:
		_status_label.text = message


func configure(status: String, footer: String) -> void:
	initial_status = status
	footer_text = footer
	if _status_label == null:
		return
	_status_label.text = status
	_footer_label.text = footer


func _make_label(caption: String, color: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override(&"font", _bold(BODY_FONT))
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
