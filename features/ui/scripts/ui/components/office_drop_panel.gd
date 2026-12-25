@tool
class_name OfficeDropPanel
extends Control

## A cream card that drops from the top bar, under a transparent full-screen catcher: a
## click outside closes it without reaching anything beneath. It is a plain layer, not a
## PopupPanel, so focus works like the memos: Up/Down and Tab/Shift+Tab run through its
## controls and wrap, Left/Right stay put, and Esc or B close it. Subclasses build the
## content in _fill_content; the owner anchors it under its trigger and returns focus.

signal closed
## Any button-like answer, so the owner can play its click.
signal click_requested

const CARD_WIDTH := 320.0
const LARGE_TEXT_CARD_WIDTH := 368.0
const OPEN_SECONDS := 0.18
const OPEN_DROP := 8.0
const BODY_TEXT_SIZE := 14

var _reduced_motion := false
var _large_text := false
var _anchor_right := 0.0
var _anchor_top := 0.0
var _min_left := 0.0
var _open_tween: Tween
## How far above its resting place the card is drawn while it drops in.
var _drop := 0.0

@onready var _catcher: Control = $Catcher
@onready var _holder: Control = $Holder
@onready var _card: PanelContainer = $Holder/Card
@onready var _content: VBoxContainer = $Holder/Card/Content


func _ready() -> void:
	resized.connect(_layout_card)
	_card.minimum_size_changed.connect(_layout_card)
	if Engine.is_editor_hint():
		return
	visible = false
	_catcher.gui_input.connect(_on_catcher_input)


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if visible and event.is_action_pressed(&"ui_cancel", false, true):
		get_viewport().set_input_as_handled()
		click_requested.emit()
		close()


## Opens with focus on the first control, dropping 8 px into place unless motion is reduced.
func open() -> void:
	if visible:
		return
	visible = true
	var first := _rebuild()
	if first != null:
		first.grab_focus()
	_kill_open_tween()
	if _reduced_motion:
		return
	_set_drop(-OPEN_DROP)
	_holder.modulate.a = 0.0
	_open_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.set_parallel()
	_open_tween.tween_method(_set_drop, -OPEN_DROP, 0.0, OPEN_SECONDS)
	_open_tween.tween_property(_holder, "modulate:a", 1.0, OPEN_SECONDS)


## Closes at once and emits closed if it was open.
func close() -> void:
	if not visible:
		return
	_kill_open_tween()
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


## The card's right edge sits at right_x and its top at top_y, in this layer's coordinates.
## If its left edge would fall left of min_left, it shifts right to min_left.
func anchor_under(right_x: float, top_y: float, min_left: float) -> void:
	_anchor_right = right_x
	_anchor_top = top_y
	_min_left = min_left
	_layout_card()


func card_rect() -> Rect2:
	return Rect2(_holder.position - Vector2(0.0, _drop), _card.size)


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	if enabled and is_node_ready():
		_kill_open_tween()


## Widens the card and rebuilds it in place, keeping focus on the same control.
func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	if is_node_ready() and visible:
		refresh()


## Rebuilds the open card from its current data, keeping focus on the same place.
func refresh() -> void:
	if not visible:
		return
	var chain := focus_chain()
	var focused := chain.find(get_viewport().gui_get_focus_owner())
	var first := _rebuild()
	chain = focus_chain()
	if focused >= 0 and not chain.is_empty():
		chain[mini(focused, chain.size() - 1)].grab_focus()
	elif first != null:
		first.grab_focus()


## The focusable controls in focus order.
func focus_chain() -> Array[Control]:
	var chain: Array[Control] = []
	_collect_focusable(_content, chain)
	return chain


func is_large_text() -> bool:
	return _large_text


## For subclasses: shows the current data and returns the control that takes focus first.
func _fill_content() -> Control:
	return null


func _rebuild() -> Control:
	_card.custom_minimum_size.x = LARGE_TEXT_CARD_WIDTH if _large_text else CARD_WIDTH
	var first := _fill_content()
	OfficeUiStyle.apply_large_text(_content, _large_text)
	_link_focus(focus_chain())
	_layout_card()
	return first


func _on_catcher_input(event: InputEvent) -> void:
	if OfficeUiStyle.is_left_press(event):
		_catcher.accept_event()
		click_requested.emit()
		close()


func _kill_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	_drop = 0.0
	if _holder != null:
		_holder.modulate.a = 1.0
	_layout_card()


func _set_drop(drop: float) -> void:
	_drop = drop
	_layout_card()


func _layout_card() -> void:
	if not is_node_ready():
		return
	var card_size := _card.get_combined_minimum_size()
	_card.size = card_size
	_holder.size = card_size
	var left := maxf(_anchor_right - card_size.x, _min_left)
	_holder.position = Vector2(left, _anchor_top + _drop).round()


## Up/Down and Tab/Shift+Tab run through the chain and wrap; Left/Right stay put.
func _link_focus(chain: Array[Control]) -> void:
	var count := chain.size()
	for index: int in count:
		var control := chain[index]
		var previous := control.get_path_to(chain[(index - 1 + count) % count])
		var next := control.get_path_to(chain[(index + 1) % count])
		var own := control.get_path_to(control)
		control.focus_neighbor_top = previous
		control.focus_previous = previous
		control.focus_neighbor_bottom = next
		control.focus_next = next
		control.focus_neighbor_left = own
		control.focus_neighbor_right = own


func _collect_focusable(node: Node, chain: Array[Control]) -> void:
	for child: Node in node.get_children():
		if child is Control and not (child as Control).visible:
			continue
		if child is Control and (child as Control).focus_mode == Control.FOCUS_ALL:
			chain.append(child as Control)
		elif not child is OfficePaperButton:
			_collect_focusable(child, chain)


func _clear(container: Container) -> void:
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()
