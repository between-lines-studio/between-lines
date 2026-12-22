class_name OfficeStatusNote
extends Control

## A taped cream note on the office wall that answers the control the player just used:
## beside a rail button, or hanging under the profile chip. It never takes focus, never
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
## The walk keys, by physical position, so AZERTY's Z Q S D count too.
const WALK_KEYS: Array[Key] = [KEY_W, KEY_A, KEY_S, KEY_D]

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


## Sizes the card to its text and moves it next to the anchor.
func _place() -> void:
	if not is_node_ready() or not visible or not _anchor_valid():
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
	if anchor_rect.position.x < beside_left:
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
