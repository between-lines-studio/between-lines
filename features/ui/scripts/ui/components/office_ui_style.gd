class_name OfficeUiStyle
extends RefCounted

## Shared tokens and text helpers for the cardboard-office UI (design-system.md), so every
## label and button gets the same bold fonts, caps tracking, zero label margins and
## large_text scaling. Text styled through style_text() follows apply_large_text() later.

const INK := Color("#2b1d10")
const CREAM := Color("#fbf3dc")
const KRAFT_LIGHT := Color("#e3c896")
const KRAFT_DARK := Color("#8a5a34")
const PAPER_EDGE := Color("#c9a86a")
const TAPE := Color("#f5c842")
const STAMP_RED := Color("#c0392b")
const SIDEBAR := Color("#2b2219")
const SIDEBAR_EDGE := Color("#1a120b")
## Footer text on the sidebar, 5.38:1.
const QUIET_TEXT := Color("#a8957a")
const SHADOW := Color(SIDEBAR_EDGE, 0.42)
const DISPLAY_FONT := preload("res://features/ui/assets/fonts/fredoka.ttf")
const BODY_FONT := preload("res://features/ui/assets/fonts/nunito.ttf")
const BOLD_WEIGHT := 700
## Caps labels track by this fraction of their size (+0.04 em).
const CAPS_TRACKING := 0.04
## large_text scales text up to this size; bigger display text such as the title stays.
const LARGE_TEXT_LIMIT := 24
const LARGE_TEXT_SCALE := 1.2
const _TEXT_META := &"office_text_style"


## The size to draw text of base_size at, with or without large_text.
static func text_size(base_size: int, large_text: bool) -> int:
	if large_text and base_size <= LARGE_TEXT_LIMIT:
		return roundi(base_size * LARGE_TEXT_SCALE)
	return base_size


static func caps_tracking(font_size: int) -> int:
	return maxi(1, roundi(font_size * CAPS_TRACKING))


## The bold variation of base, with caps tracking for font_size when caps is set.
## Not cached: static caches keep the fonts alive past exit and Godot reports them leaked.
static func bold(base: Font, font_size: int = 0, caps: bool = false) -> FontVariation:
	var spacing := caps_tracking(font_size) if caps else 0
	var variation := FontVariation.new()
	variation.base_font = base
	var weight_axis := TextServerManager.get_primary_interface().name_to_tag("wght")
	variation.variation_opentype = {weight_axis: BOLD_WEIGHT}
	variation.spacing_glyph = spacing
	return variation


## In Godot 4.7.2 the default Label style adds 16 x 8 px around the text; menus use none.
static func zero_margin() -> StyleBoxEmpty:
	var style := StyleBoxEmpty.new()
	style.set_content_margin_all(0.0)
	return style


## A bold label with zero margins that wraps inside its container and ignores the mouse.
static func make_label(
	caption: String, color: Color, base: Font, base_size: int, caps: bool = false
) -> Label:
	var label := Label.new()
	label.text = caption
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_stylebox_override(&"normal", zero_margin())
	label.add_theme_color_override(&"font_color", color)
	style_text(label, base, base_size, caps)
	return label


## Gives control a bold font at base_size and remembers it, so apply_large_text can rescale.
static func style_text(
	control: Control, base: Font, base_size: int, caps: bool = false, large_text: bool = false
) -> void:
	control.set_meta(_TEXT_META, [base, base_size, caps])
	_apply_text(control, base, text_size(base_size, large_text), caps)


## Rescales every control under root (root included) that was styled with style_text.
static func apply_large_text(root: Node, large_text: bool) -> void:
	if root is Control and root.has_meta(_TEXT_META):
		var style: Array = root.get_meta(_TEXT_META)
		var base: Font = style[0]
		var base_size: int = style[1]
		var caps: bool = style[2]
		_apply_text(root as Control, base, text_size(base_size, large_text), caps)
	for child: Node in root.get_children():
		apply_large_text(child, large_text)


static func _apply_text(control: Control, base: Font, font_size: int, caps: bool) -> void:
	control.add_theme_font_override(&"font", bold(base, font_size, caps))
	control.add_theme_font_size_override(&"font_size", font_size)
