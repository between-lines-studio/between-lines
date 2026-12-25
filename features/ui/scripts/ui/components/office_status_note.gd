class_name OfficeStatusNote
extends Control

## A taped cream note on the office wall that answers the control the player just used:
## beside a rail button, or hanging under the profile chip. A third mode, set only through
## set_status_under, pins it just above a control inside a scrolling area, such as a
## floor-directory tile, and hides it once that control scrolls out. A fourth, set_status_strip,
## lays it out as a one-line strip along the bottom of an area (the floor directory's map
## viewport, directly above its hint band). It never takes focus, never
## blocks a click and has no timer. It hides when focus moves away from its anchor, on a
## left or right click anywhere but the anchor, on a walk key (W, A, S, D) or when the menu calls
## hide_note before a panel or memo opens. Its label is a polite live region.

const WIDTH := 300.0
const LARGE_TEXT_WIDTH := 340.0
const TEXT_SIZE := 14
const MAX_LINES := 3
const BORDER := 2
const RADIUS := 10
const PADDING := Vector2(12.0, 10.0)
const TAPE_SIZE := Vector2(40.0, 14.0)
const TAPE_DEGREES := -6.0
## The tape's centre sits on the card's top edge, this far from the left.
const TAPE_LEFT := 24.0
const FLAP_SECONDS := 0.2
const FLAP_DEGREES := -4.0
## The note never comes closer than this to the top or bottom of the screen.
const SCREEN_MARGIN := 16.0
## Anchored mode (level_map.md, "Status note placement"). Above the anchor the gap is its
## focus ring 5 + the note's shadow 5 + 2; below it (last resort) it is ring 5 + tape 9 + 2.
const ABOVE_GAP := 12.0
const BELOW_GAP := 16.0
## How far the tape reaches above the card's top edge (14 cos 6° + 40 sin 6°, halved, up).
const TAPE_REACH := 9.0
## The note's left edge from the anchor's left edge, and its clearance inside the area.
const ANCHOR_INSET := 16.0
const CLIP_MARGIN := 8.0
## The walk keys, by physical position, so AZERTY's Z Q S D count too.
const WALK_KEYS: Array[Key] = [KEY_W, KEY_A, KEY_S, KEY_D]
## Strip mode (level_map.md, Status note): one line of Nunito 14 (17) cream on sidebar_edge,
## a 1 px paper_edge top rule and 8 px vertical padding, so 36 px tall (40 with large text).
const STRIP_HEIGHT := 36.0
const LARGE_TEXT_STRIP_HEIGHT := 40.0
const STRIP_PADDING := Vector2(12.0, 8.0)

## Left edge of the note beside an anchor on the rail: 16 px clear of the rail.
@export var beside_left := 396.0
## Top of the note when it hangs under an anchor right of beside_left (the profile chip).
@export var under_top := 58.0

var _anchor: Control
var _large_text := false
var _reduced_motion := false
var _tween: Tween
var _pending_text := ""
## The anchor and its ancestors up to the note's parent: the note follows them when they move
## or resize, and hides when one of them hides.
var _watched: Array[Control] = []
var _place_queued := false
## Set only by set_status_under: the scrolling area the note stays inside. Null keeps the
## beside-the-rail and under-the-chip modes.
var _clip: ScrollContainer
## Set only by set_status_strip: the area whose bottom edge the strip runs along.
var _strip_area: Control
## Anchored mode: the screen's scroll helper for making room above the anchor, whether this
## note already asked for room, and whether that scroll is still to arrive.
var _make_room := Callable()
var _room_requested := false
var _room_scroll_pending := false
var _card: PanelContainer
var _label: Label
var _tape: Panel


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	visible = false
	_card = PanelContainer.new()
	_card.name = "Card"
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_theme_stylebox_override(&"panel", _card_style())
	add_child(_card)
	_label = OfficeUiStyle.make_label("", OfficeUiStyle.INK, OfficeUiStyle.BODY_FONT, TEXT_SIZE)
	_label.name = "Message"
	_label.max_lines_visible = MAX_LINES
	# Each message is announced without interrupting and without moving focus.
	_label.accessibility_live = AccessibilityServer.LIVE_POLITE
	_card.add_child(_label)
	_tape = Panel.new()
	_tape.name = "Tape"
	_tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tape.size = TAPE_SIZE
	_tape.position = Vector2(TAPE_LEFT, 0.0) - TAPE_SIZE * 0.5
	_tape.pivot_offset = TAPE_SIZE * 0.5
	_tape.rotation = deg_to_rad(TAPE_DEGREES)
	var tape_style := StyleBoxFlat.new()
	tape_style.bg_color = OfficeUiStyle.TAPE
	_tape.add_theme_stylebox_override(&"panel", tape_style)
	add_child(_tape)
	# The flap hangs from the tape.
	pivot_offset = Vector2(TAPE_LEFT, 0.0)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	get_viewport().size_changed.connect(_queue_place)
	# Wrapped text settles a frame after it changes; refit when it does.
	_label.minimum_size_changed.connect(_queue_place)
	_card.minimum_size_changed.connect(_queue_place)
	set_large_text(_large_text)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if _is_dismissing_press(event):
		var position_in_view := (event as InputEventMouseButton).position
		if not _anchor_valid() or not _anchor.get_global_rect().has_point(position_in_view):
			hide_note()
	elif event is InputEventKey and event.is_pressed() and not event.is_echo():
		if WALK_KEYS.has((event as InputEventKey).physical_keycode):
			hide_note()


## Shows message beside or under anchor. The same message again keeps the note and
## re-announces it; in standard motion the entrance replays.
func set_status(message: String, anchor: Control) -> void:
	_set_clip(null)
	_set_strip(null)
	_make_room = Callable()
	_room_requested = false
	_room_scroll_pending = false
	_show(message, anchor)


## Shows message as a full-width one-line strip along the bottom edge of area. It answers
## anchor (the control the player used) and hides like the other modes; it has no tape and
## no flap, only a fade in standard motion. Text past one line ends in an ellipsis.
func set_status_strip(message: String, anchor: Control, area: Control) -> void:
	_set_clip(null)
	_set_strip(area)
	_make_room = Callable()
	_room_requested = false
	_room_scroll_pending = false
	_show(message, anchor)


## Shows message just above anchor (ABOVE_GAP), ANCHOR_INSET in from its left edge and
## inside clip horizontally, so it never covers the anchor or what sits below it. When there
## isn't room above inside clip, make_room is called once with the shortfall in px, so the
## screen can scroll clip up through its own scroll helper (without one, the note scrolls clip
## itself); that scroll never hides the note. Only with clip already at the top may the note
## rise above clip, clamped to SCREEN_MARGIN. It hides, without the flap, once anchor is no
## longer fully inside clip, and doesn't come back when it scrolls back in.
func set_status_under(
	message: String, anchor: Control, clip: ScrollContainer, make_room := Callable()
) -> void:
	_set_clip(clip)
	_set_strip(null)
	_make_room = make_room
	_room_requested = false
	_show(message, anchor)


## How many px clip must scroll up so a note_size note, tape included, fits above anchor_rect
## and CLIP_MARGIN inside clip_rect. 0 when it already fits.
static func room_shortfall(anchor_rect: Rect2, clip_rect: Rect2, note_size: Vector2) -> float:
	var tape_top := anchor_rect.position.y - ABOVE_GAP - note_size.y - TAPE_REACH
	return maxf(0.0, clip_rect.position.y + CLIP_MARGIN - tape_top)


## The note's rectangle in anchored mode, all rects in the same (screen) coordinates: above
## the anchor, clamped so the tape stays SCREEN_MARGIN inside the screen's top; below the
## anchor only if even that would cover it.
static func anchored_rect(anchor_rect: Rect2, clip_rect: Rect2, note_size: Vector2) -> Rect2:
	var left := anchor_rect.position.x + ANCHOR_INSET
	var first_left := clip_rect.position.x + CLIP_MARGIN
	var last_left := maxf(first_left, clip_rect.end.x - CLIP_MARGIN - note_size.x)
	left = clampf(left, first_left, last_left)
	var top := anchor_rect.position.y - ABOVE_GAP - note_size.y
	var highest := SCREEN_MARGIN + TAPE_REACH
	if top < highest:
		top = highest
		if top + note_size.y + ABOVE_GAP > anchor_rect.position.y:
			top = anchor_rect.end.y + BELOW_GAP
	return Rect2(Vector2(left, top), note_size)


func _show(message: String, anchor: Control) -> void:
	_attach_to(anchor)
	# Visible before the text changes, so the live region announces it.
	visible = true
	if message == _label.text:
		_reannounce(message)
	else:
		_pending_text = ""
		_label.text = message
	_place()
	_play_entrance()


## Hides the note at once, in both motion modes. Hiding never announces anything.
func hide_note() -> void:
	_stop_motion()
	visible = false
	_pending_text = ""
	_attach_to(null)
	_set_clip(null)
	_set_strip(null)
	_make_room = Callable()
	_room_requested = false
	_room_scroll_pending = false


func status_text() -> String:
	return _pending_text if not _pending_text.is_empty() else _label.text


func is_showing() -> bool:
	return visible


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	if not is_node_ready():
		return
	OfficeUiStyle.apply_large_text(self, enabled)
	_place()


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	if enabled:
		_stop_motion()


## The card's width for the current text mode.
func note_width() -> float:
	return LARGE_TEXT_WIDTH if _large_text else WIDTH


## The strip's height for the current text mode.
func strip_height() -> float:
	return LARGE_TEXT_STRIP_HEIGHT if _large_text else STRIP_HEIGHT


## True while the note shows as a strip, so the screen keeps its content clear of it.
func is_strip() -> bool:
	return visible and _strip_valid()


## Sizes the card to its text and moves it next to the anchor.
func _place() -> void:
	if not is_node_ready() or not visible or not _anchor_valid():
		return
	if _strip_valid():
		var area_rect := _strip_area.get_global_rect()
		var strip_size := Vector2(area_rect.size.x, strip_height())
		_card.custom_minimum_size = Vector2.ZERO
		_label.size = Vector2(strip_size.x - 2.0 * STRIP_PADDING.x, _label.size.y)
		_card.size = strip_size
		size = strip_size
		global_position = Vector2(area_rect.position.x, area_rect.end.y - strip_size.y).round()
		return
	var width := note_width()
	var inner := width - 2.0 * (PADDING.x + BORDER)
	_label.size = Vector2(inner, _label.size.y)
	_card.custom_minimum_size.x = width
	var card_size := Vector2(width, _card.get_combined_minimum_size().y)
	_card.size = card_size
	size = card_size
	var anchor_rect := _anchor.get_global_rect()
	var view_height := get_viewport_rect().size.y
	if _clip_valid():
		var clip_rect := _clip.get_global_rect()
		if not _room_requested and room_shortfall(anchor_rect, clip_rect, card_size) > 0.0:
			# Measure again once the label has wrapped at its new width, then make room.
			_room_requested = true
			_make_room_above.call_deferred()
		global_position = anchored_rect(anchor_rect, clip_rect, card_size).position.round()
	elif anchor_rect.position.x < beside_left:
		var top := anchor_rect.get_center().y - card_size.y * 0.5
		var lowest := maxf(SCREEN_MARGIN, view_height - SCREEN_MARGIN - card_size.y)
		global_position = Vector2(beside_left, clampf(top, SCREEN_MARGIN, lowest)).round()
	else:
		global_position = Vector2(anchor_rect.end.x - card_size.x, under_top).round()


func _attach_to(anchor: Control) -> void:
	if anchor == _anchor and (anchor == null or not _watched.is_empty()):
		return
	for watched: Control in _watched:
		if is_instance_valid(watched):
			watched.item_rect_changed.disconnect(_queue_place)
			watched.visibility_changed.disconnect(_on_anchor_visibility_changed)
	if _anchor_valid() and _anchor.tree_exiting.is_connected(hide_note):
		_anchor.tree_exiting.disconnect(hide_note)
	_watched.clear()
	_anchor = anchor
	if not _anchor_valid():
		return
	_anchor.tree_exiting.connect(hide_note)
	var node: Node = _anchor
	while node != null and node != get_parent():
		var control := node as Control
		if control != null:
			control.item_rect_changed.connect(_queue_place)
			control.visibility_changed.connect(_on_anchor_visibility_changed)
			_watched.append(control)
		node = node.get_parent()


## True for the presses that dismiss the note: left or right buttons, not the wheel.
static func _is_dismissing_press(event: InputEvent) -> bool:
	var button := event as InputEventMouseButton
	return (
		button != null
		and button.pressed
		and button.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]
	)


func _queue_place() -> void:
	if not _place_queued:
		_place_queued = true
		_place_now.call_deferred()


func _place_now() -> void:
	_place_queued = false
	_place()


func _on_anchor_visibility_changed() -> void:
	if visible and (not _anchor_valid() or not _anchor.is_visible_in_tree()):
		hide_note()


func _anchor_valid() -> bool:
	return _anchor != null and is_instance_valid(_anchor)


## Anchored mode: scrolls clip up by the note's shortfall above the anchor, measured with the
## settled card size. The scroll's callback re-places the note and doesn't hide it.
func _make_room_above() -> void:
	if not visible or not _clip_valid() or not _anchor_valid():
		return
	var card_size := Vector2(note_width(), _card.get_combined_minimum_size().y)
	var shortfall := room_shortfall(_anchor.get_global_rect(), _clip.get_global_rect(), card_size)
	var amount := ceilf(minf(shortfall, float(_clip.scroll_vertical)))
	if amount <= 0.0:
		return
	_room_scroll_pending = true
	if _make_room.is_valid():
		_make_room.call(amount)
	else:
		_clip.scroll_vertical -= int(amount)


func _strip_valid() -> bool:
	return _strip_area != null and is_instance_valid(_strip_area)


## Switches between the taped card and the strip: style, text colour, one line, no tape.
func _set_strip(area: Control) -> void:
	var was_strip := _strip_valid()
	_strip_area = area
	var strip := _strip_valid()
	if strip == was_strip or not is_node_ready():
		return
	_card.add_theme_stylebox_override(&"panel", _strip_style() if strip else _card_style())
	_label.add_theme_color_override(
		&"font_color", OfficeUiStyle.CREAM if strip else OfficeUiStyle.INK
	)
	_label.max_lines_visible = 1 if strip else MAX_LINES
	_label.autowrap_mode = TextServer.AUTOWRAP_OFF if strip else TextServer.AUTOWRAP_WORD_SMART
	_label.text_overrun_behavior = (
		TextServer.OVERRUN_TRIM_ELLIPSIS if strip else TextServer.OVERRUN_NO_TRIMMING
	)
	_label.clip_text = strip
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tape.visible = not strip
	_card.size = Vector2.ZERO


func _clip_valid() -> bool:
	return _clip != null and is_instance_valid(_clip)


func _set_clip(clip: ScrollContainer) -> void:
	if clip == _clip:
		return
	if _clip_valid():
		var old_bar := _clip.get_v_scroll_bar()
		if old_bar.value_changed.is_connected(_on_clip_scrolled):
			old_bar.value_changed.disconnect(_on_clip_scrolled)
	_clip = clip
	if _clip_valid():
		_clip.get_v_scroll_bar().value_changed.connect(_on_clip_scrolled)


## Under-anchor mode: once the anchor is no longer fully inside the scrolling area, the note
## hides for good.
func _on_clip_scrolled(_value: float) -> void:
	# The ScrollContainer moves its content in a deferred sort, so check after it.
	_follow_clip.call_deferred()


func _follow_clip() -> void:
	if not visible or not _clip_valid() or not _anchor_valid():
		return
	if _room_scroll_pending:
		# The note's own make-room scroll: re-place, never hide.
		_room_scroll_pending = false
		_place()
		return
	if _clip.get_global_rect().encloses(_anchor.get_global_rect()):
		_place()
	else:
		hide_note()


## Screen readers only announce a change, so clear the text and set it again next frame. The
## label keeps its height meanwhile, so the card doesn't flicker.
func _reannounce(message: String) -> void:
	_label.custom_minimum_size.y = _label.size.y
	_label.text = ""
	_pending_text = message
	get_tree().process_frame.connect(_restore_text, CONNECT_ONE_SHOT)


func _restore_text() -> void:
	_label.custom_minimum_size.y = 0.0
	if _pending_text.is_empty():
		return
	_label.text = _pending_text
	_pending_text = ""
	_place()


func _play_entrance() -> void:
	_stop_motion()
	if _reduced_motion:
		return
	if not _strip_valid():
		rotation = deg_to_rad(FLAP_DEGREES)
	modulate.a = 0.0
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.set_parallel()
	_tween.tween_property(self, "rotation", 0.0, FLAP_SECONDS)
	_tween.tween_property(self, "modulate:a", 1.0, FLAP_SECONDS)


func _stop_motion() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
	rotation = 0.0
	modulate.a = 1.0


func _on_focus_changed(control: Control) -> void:
	if visible and control != _anchor:
		hide_note()


## sidebar_edge with a 1 px paper_edge rule along its top, square like the hint band below it.
func _strip_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.SIDEBAR_EDGE
	style.border_color = OfficeUiStyle.PAPER_EDGE
	style.border_width_top = 1
	style.content_margin_left = STRIP_PADDING.x
	style.content_margin_right = STRIP_PADDING.x
	style.content_margin_top = STRIP_PADDING.y
	style.content_margin_bottom = STRIP_PADDING.y
	return style


func _card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.CREAM
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(BORDER)
	style.set_corner_radius_all(RADIUS)
	style.anti_aliasing = true
	style.shadow_color = OfficeUiStyle.SHADOW
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 3)
	style.content_margin_left = PADDING.x + BORDER
	style.content_margin_right = PADDING.x + BORDER
	style.content_margin_top = PADDING.y + BORDER
	style.content_margin_bottom = PADDING.y + BORDER
	return style
