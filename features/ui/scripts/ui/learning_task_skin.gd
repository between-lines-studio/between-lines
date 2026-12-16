extends RefCounted

const INK := Color("#2b1d10")
const EDGE := Color("#1a120b")
const CREAM := Color("#fbf3dc")
const PAPER_EDGE := Color("#c9a86a")
const KRAFT := Color("#c79a5f")
const KRAFT_LIGHT := Color("#e3c896")
const CHALK := Color("#1e3a2f")
const CHALK_EDGE := Color("#3f6b58")
const TAPE := Color("#f5c842")
const INFO_BLUE := Color("#2f6f85")
const STAMP_RED := Color("#c0392b")
const STAMP_GREEN := Color("#2f7a3f")
const SIDEBAR := Color("#2b2219")


static func apply_button(button: Button, variant: StringName) -> void:
	var fill := KRAFT_LIGHT
	var text_color := INK
	match variant:
		&"language_python":
			fill = TAPE
			text_color = INK
		&"language":
			fill = INFO_BLUE
			text_color = CREAM
		&"run":
			fill = STAMP_RED
			text_color = CREAM
		&"next":
			fill = STAMP_GREEN
			text_color = CREAM
		&"secondary":
			fill = Color("#6b5a45")
			text_color = CREAM
	button.add_theme_color_override(&"font_color", text_color)
	button.add_theme_color_override(&"font_hover_color", text_color)
	button.add_theme_color_override(&"font_pressed_color", text_color)
	button.add_theme_color_override(&"font_focus_color", text_color)
	button.add_theme_color_override(&"font_disabled_color", Color(text_color, 0.58))
	button.add_theme_stylebox_override(&"normal", _button_style(fill))
	button.add_theme_stylebox_override(&"hover", _button_style(fill.lightened(0.08)))
	button.add_theme_stylebox_override(&"pressed", _button_style(fill.darkened(0.1)))
	button.add_theme_stylebox_override(&"disabled", _button_style(fill.darkened(0.45)))
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color(fill, 0.16)
	focus.border_color = INK
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(9)
	focus.set_expand_margin_all(2)
	focus.shadow_color = TAPE
	focus.shadow_size = 3
	focus.shadow_offset = Vector2.ZERO
	button.add_theme_stylebox_override(&"focus", focus)


static func panel_style(surface: StringName) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	var background := CREAM
	var edge := EDGE
	match surface:
		&"paper":
			background = CREAM
			edge = EDGE
		&"card":
			background = KRAFT_LIGHT
			edge = PAPER_EDGE
		&"chalk":
			background = CHALK
			edge = CHALK_EDGE
		&"language":
			background = INFO_BLUE
			edge = EDGE
		&"sidebar":
			background = SIDEBAR
			edge = EDGE
		&"kraft":
			background = KRAFT
			edge = EDGE
	style.bg_color = background
	style.border_color = edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(6 if surface == &"language" else 12)
	if surface == &"sidebar":
		style.set_corner_radius_all(0)
	if surface != &"chalk":
		style.shadow_color = Color(EDGE, 0.38)
		style.shadow_size = 5
		style.shadow_offset = Vector2(0, 3)
	return style


static func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = INK
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	style.shadow_color = Color(EDGE, 0.42)
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 3)
	return style
