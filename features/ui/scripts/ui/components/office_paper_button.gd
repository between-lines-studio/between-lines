@tool
class_name OfficePaperButton
extends Button

## A paper button. Its look is the PaperButton type variations in office_theme.tres (the
## project theme): fills, outline, shadow, the 2 px press sink, font and colours. Its icons are
## the Blender renders in features/ui/assets/ui/icons/, tinted by the theme's icon colours.
## This script only picks the variation for the button's role and layout, keeps text and icon
## size in step with large_text, and draws what a theme can't: the two focus rings (a 2 px ink
## line inside a 3 px tape ring), an unread badge and a state word at the right edge.
## It is a @tool script, so scenes show the button in the editor.

signal activated(action: StringName)
signal click_requested

## What the button sits on. On the dark sidebar a primary button is outlined in paper_edge
## so its boundary reaches 3:1; on paper it is outlined in ink.
enum Surface { SIDEBAR, PAPER }

const ICON_DIR := "res://features/ui/assets/ui/icons/"
const DEFAULT_HEIGHT := 44.0
## The theme's corner radius and ring widths, for components that draw matching rings.
const RADIUS := 9
const FOCUS_INK_WIDTH := 2
const FOCUS_TAPE_WIDTH := 3
const PRESS_SINK := 2
## icon_only draws its icon this size at standard size.
const ICON_ONLY_SIZE := 20
## The badge's centre sits this far in from the button's top-right corner.
const BADGE_INSET := 6.0
const BADGE_HEIGHT := 20
const BADGE_TEXT_ROOM := 10.0
## The badge is at most this many times as wide as it is tall.
const BADGE_MAX_STRETCH := 1.5
## The trailing word's gap to the right edge.
const TRAILING_PADDING := 16.0

## Icons loaded so far. Held here so an icon drawn in _draw outlives the draw call (a texture
## freed before the frame renders draws as a blank square).
static var _icons: Dictionary[StringName, Texture2D] = {}

@export var action_id: StringName
@export var primary := false:
	set(value):
		primary = value
		_refresh_variation()
@export var surface := Surface.SIDEBAR:
	set(value):
		surface = value
		_refresh_variation()
## Text size at standard size; large_text scales it through OfficeUiStyle.
@export var text_size := 17
## An icon name from OfficeIcons (its PNG in ICON_DIR), or empty for no icon.
@export var icon_id: StringName:
	set(value):
		icon_id = value
		icon = icon_texture(value)
## Left-aligns the caption after the icon (a menu item: PaperButtonItem).
@export var icon_at_left := false:
	set(value):
		icon_at_left = value
		_refresh_variation()
## No caption: the icon sits alone in the middle at ICON_ONLY_SIZE.
@export var icon_only := false:
	set(value):
		icon_only = value
		_refresh_variation()
## Puts the icon after the caption (a "CH ->" button).
@export var icon_after_text := false:
	set(value):
		icon_after_text = value
		_refresh_variation()
## A state word drawn at the right edge, such as ON or OFF. It sinks with the caption.
@export var trailing_text := "":
	set(value):
		trailing_text = value
		queue_redraw()
## Short text on a red pill over the top-right corner, such as "3" or "9+". Empty hides it.
@export var badge_text := "":
	set(value):
		badge_text = value
		queue_redraw()

## The content margins a subclass asked for (content_margins), as last applied.
var _margins := Vector2(-1.0, -1.0)
## True while the editor saves the scene.
var _saving := false


## The icon's texture, or null for an empty or unknown name.
static func icon_texture(id: StringName) -> Texture2D:
	if id.is_empty():
		return null
	if not _icons.has(id):
		var path := ICON_DIR + String(id) + ".png"
		_icons[id] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _icons[id]


func _init() -> void:
	_refresh_variation()


func _ready() -> void:
	if custom_minimum_size.y <= 0.0:
		custom_minimum_size.y = DEFAULT_HEIGHT
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	OfficeUiStyle.style_text(self, caption_font(), text_size, true)
	pressed.connect(_emit_activation)
	add_to_group(OfficeUiStyle.FOCUS_RING_GROUP)
	_fit_to_text_size()


func _notification(what: int) -> void:
	# OfficeUiStyle.apply_large_text changes the font size override, which lands here; the
	# icon and any subclass margins follow it.
	if not is_node_ready():
		return
	if what == NOTIFICATION_THEME_CHANGED and not _saving:
		_fit_to_text_size()
	# _ready sets the text and icon sizes; keep them out of the scene the editor saves.
	elif what == NOTIFICATION_EDITOR_PRE_SAVE:
		_saving = true
		OfficeUiStyle.clear_text(self)
		remove_theme_constant_override(&"icon_max_width")
	elif what == NOTIFICATION_EDITOR_POST_SAVE:
		_saving = false
		OfficeUiStyle.style_text(self, caption_font(), text_size, true)


## True while large_text has scaled the caption up.
func is_large_text() -> bool:
	return get_theme_font_size(&"font_size") > text_size


## How far the content sinks in the current draw state.
func sink() -> float:
	var draw_mode := get_draw_mode()
	var sunk := draw_mode == DRAW_PRESSED or draw_mode == DRAW_HOVER_PRESSED
	return float(PRESS_SINK) if sunk else 0.0


## The caption font for a subclass with its own; null keeps the theme font.
func caption_font() -> Font:
	return null


## The caption colour of the button's role, from the theme.
func content_color() -> Color:
	return get_theme_color(&"font_color")


## For subclasses with their own content beside the caption: left and right margins in px.
## Negative keeps the theme's margins.
func content_margins() -> Vector2:
	return Vector2(-1.0, -1.0)


## The badge's rectangle in button coordinates, or an empty rect with no badge.
func badge_rect() -> Rect2:
	if badge_text.is_empty():
		return Rect2()
	var height := float(OfficeUiStyle.text_size(BADGE_HEIGHT, is_large_text()))
	var font := get_theme_font(&"font")
	var text_width := font.get_string_size(badge_text, 0, -1, _badge_font_size()).x
	var width := clampf(text_width + BADGE_TEXT_ROOM, height, height * BADGE_MAX_STRETCH)
	var centre := Vector2(size.x - BADGE_INSET, BADGE_INSET)
	return Rect2(centre - Vector2(width, height) * 0.5, Vector2(width, height))


## Redraws the ring after the focus-visible state changes (OfficeUiStyle.FOCUS_RING_GROUP).
func refresh_focus_ring() -> void:
	queue_redraw()


func _draw() -> void:
	if not trailing_text.is_empty():
		_draw_trailing_text()
	_draw_extra()
	if not badge_text.is_empty():
		_draw_badge()
	# Focus-visible: no ring while pressed or held, or after the mouse was last used.
	if OfficeUiStyle.draws_focus_ring(self, sink() > 0.0):
		var rect := Rect2(Vector2.ZERO, size)
		draw_style_box(get_theme_stylebox(&"focus_tape"), rect)
		draw_style_box(get_theme_stylebox(&"focus_ink"), rect)


## For subclasses: drawn over the button and its caption, under the badge and focus rings.
func _draw_extra() -> void:
	pass


## The theme variation for the role and layout, and where the icon goes.
func _refresh_variation() -> void:
	var variation := "PaperButton"
	if icon_at_left:
		variation += "Item"
	if primary:
		variation += "Primary"
		if surface == Surface.PAPER and not icon_at_left:
			variation += "OnPaper"
	elif icon_only:
		variation += "Icon"
	theme_type_variation = StringName(variation)
	alignment = HORIZONTAL_ALIGNMENT_LEFT if icon_at_left else HORIZONTAL_ALIGNMENT_CENTER
	if icon_only:
		icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		icon_alignment = (
			HORIZONTAL_ALIGNMENT_RIGHT if icon_after_text else HORIZONTAL_ALIGNMENT_LEFT
		)


## Keeps the icon as tall as the caption (ICON_ONLY_SIZE alone) and a subclass's margins.
## Each override is set only when it changes, since setting one notifies a theme change.
func _fit_to_text_size() -> void:
	var side := OfficeUiStyle.text_size(ICON_ONLY_SIZE if icon_only else text_size, is_large_text())
	if get_theme_constant(&"icon_max_width") != side:
		add_theme_constant_override(&"icon_max_width", side)
	_update_content_margins()


## Applies content_margins on copies of the theme's state styles, when a subclass asks.
func _update_content_margins() -> void:
	var margins := content_margins()
	if margins.x < 0.0 or margins == _margins:
		queue_redraw()
		return
	_margins = margins
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		var style := get_theme_stylebox(state).duplicate() as StyleBox
		style.content_margin_left = margins.x
		style.content_margin_right = margins.y
		add_theme_stylebox_override(state, style)
	queue_redraw()


func _draw_trailing_text() -> void:
	var font := get_theme_font(&"font")
	var font_size := OfficeUiStyle.text_size(
		get_theme_font_size(&"trailing_font_size"), is_large_text()
	)
	var text_width := font.get_string_size(trailing_text, 0, -1, font_size).x
	var baseline := (size.y - font.get_height(font_size)) * 0.5 + font.get_ascent(font_size)
	var origin := Vector2(size.x - TRAILING_PADDING - text_width, baseline + sink())
	draw_string(font, origin, trailing_text, 0, -1, font_size, content_color())


func _draw_badge() -> void:
	var rect := badge_rect()
	draw_style_box(get_theme_stylebox(&"badge"), rect)
	var font := get_theme_font(&"font")
	var font_size := _badge_font_size()
	var text_width := font.get_string_size(badge_text, 0, -1, font_size).x
	var origin := Vector2(
		rect.get_center().x - text_width * 0.5,
		rect.get_center().y - font.get_height(font_size) * 0.5 + font.get_ascent(font_size)
	)
	draw_string(font, origin, badge_text, 0, -1, font_size, get_theme_color(&"badge_font_color"))


func _badge_font_size() -> int:
	return OfficeUiStyle.text_size(get_theme_font_size(&"badge_font_size"), is_large_text())


func _emit_activation() -> void:
	click_requested.emit()
	activated.emit(action_id)
