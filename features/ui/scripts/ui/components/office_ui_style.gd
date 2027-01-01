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
## Control-hint labels on the sidebar, 7.71:1: brighter than QUIET_TEXT, as they instruct.
const HINT_TEXT := Color("#c9b48a")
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
## Every control that draws a focus ring joins this group and has refresh_focus_ring(), which
## redraws it when the focus-visible state changes.
const FOCUS_RING_GROUP := &"office_focus_ring"
## Keyboard and controller moves that show the focus ring again.
const NAVIGATION_ACTIONS: Array[StringName] = [
	&"ui_up",
	&"ui_down",
	&"ui_left",
	&"ui_right",
	&"ui_focus_next",
	&"ui_focus_prev",
]
## A mouse must move at least this far (logical px) from where it rested at the last
## navigation input to hide the rings, so a resting or jittery mouse can't hide them.
const POINTER_JITTER := 2.0

## The focus-visible rule: rings show after keyboard or controller navigation and hide once
## the mouse or touch is used, so a click never leaves a ring behind. Shared by every menu.
static var _focus_ring_visible := true
## Where the pointer rested at the last navigation input, so smaller moves count as jitter.
static var _navigation_mouse := Vector2.ZERO
static var _has_navigation_mouse := false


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


## True for a left mouse button press. Dims and click-catchers close only on this, so a
## wheel tick or a right or middle click never dismisses a surface.
static func is_left_press(event: InputEvent) -> bool:
	var button := event as InputEventMouseButton
	return button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT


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


## Like style_text, but only the size: the font comes from the control's theme.
static func style_text_size(control: Control, base_size: int, large_text: bool = false) -> void:
	style_text(control, null, base_size, false, large_text)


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


## Undoes style_text: the font, its size and the remembered style.
static func clear_text(control: Control) -> void:
	control.remove_meta(_TEXT_META)
	control.remove_theme_font_override(&"font")
	control.remove_theme_font_size_override(&"font_size")


static func _apply_text(control: Control, base: Font, font_size: int, caps: bool) -> void:
	if base != null:
		control.add_theme_font_override(&"font", bold(base, font_size, caps))
	control.add_theme_font_size_override(&"font_size", font_size)


## True while focus rings should show: the last navigation came from a keyboard or controller.
static func focus_ring_visible() -> bool:
	return _focus_ring_visible


## True while the pointer is the most recent input: the inverse of focus_ring_visible, so a
## screen that follows the hovered item (the floor card) and the focus rings never disagree.
static func pointer_mode() -> bool:
	return not _focus_ring_visible


## Shows or hides every focus ring in tree. Unchanged state redraws nothing.
static func set_focus_ring_visible(ring_visible: bool, tree: SceneTree) -> void:
	if _focus_ring_visible == ring_visible:
		return
	_focus_ring_visible = ring_visible
	if tree != null:
		tree.call_group(FOCUS_RING_GROUP, &"refresh_focus_ring")
		# Esc, B, Enter and A switch the mode before the surface they open or close moves
		# focus; refresh again once it has, so the new focus owner and its pill update.
		tree.call_group_flags(
			SceneTree.GROUP_CALL_DEFERRED, FOCUS_RING_GROUP, &"refresh_focus_ring"
		)


## How event changes the focus-visible state. 1 shows rings: arrow keys, Tab, D-pad, stick, a
## press of Esc or B, and a release of Enter, Space or A (so a held button still shows no
## ring, but the control that takes focus afterwards does). 0 hides them: mouse motion of
## POINTER_JITTER or more from rest, a mouse press, touch. -1 leaves them: other keys such as
## W, A, S, D, other releases, and jitter. rest is where the pointer was at the last
## navigation input.
static func focus_ring_change_for(event: InputEvent, rest: Vector2) -> int:
	if event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		return 0 if motion.position.distance_to(rest) >= POINTER_JITTER else -1
	if event is InputEventScreenDrag:
		return 0
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		return 0 if event.is_pressed() else -1
	for action: StringName in NAVIGATION_ACTIONS:
		if event.is_action_pressed(action, true):
			return 1
	if event.is_action_pressed(&"ui_cancel") or event.is_action_released(&"ui_accept"):
		return 1
	var joypad := event as InputEventJoypadButton
	if joypad != null:
		if joypad.pressed and joypad.button_index == JOY_BUTTON_B:
			return 1
		if not joypad.pressed and joypad.button_index == JOY_BUTTON_A:
			return 1
	return -1


## Updates the focus-visible state from event. Menus call it from _input.
static func track_focus_ring(event: InputEvent, tree: SceneTree) -> void:
	var motion := event as InputEventMouseMotion
	if motion != null and not _has_navigation_mouse:
		# At launch nothing has navigated yet: measure from where this move started.
		_navigation_mouse = motion.position - motion.relative
		_has_navigation_mouse = true
	var change := focus_ring_change_for(event, _navigation_mouse)
	if change == 1 and tree != null:
		_navigation_mouse = tree.root.get_mouse_position()
		_has_navigation_mouse = true
	if change != -1:
		set_focus_ring_visible(change == 1, tree)


## Whether control should draw its focus ring now: it has focus, rings are visible and it isn't
## being pressed (held is true while a mouse button, Enter, Space or joypad A holds it down).
static func draws_focus_ring(control: Control, held: bool) -> bool:
	return control.has_focus() and _focus_ring_visible and not held
