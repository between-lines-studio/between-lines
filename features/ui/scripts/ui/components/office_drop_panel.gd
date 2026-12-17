class_name OfficeDropPanel
extends Control

## A cream card that drops from the top bar, under a transparent full-screen catcher: a
## click outside closes it without reaching anything beneath. It is a plain layer, not a
## PopupPanel, so focus works like the memos: Up/Down and Tab/Shift+Tab run through its
## controls and wrap, Left/Right stay put, and Esc or B close it. Subclasses build the
## content in _build_content; the owner anchors it under its trigger and returns focus.

signal closed
## Any button-like answer, so the owner can play its click.
signal click_requested

const CARD_WIDTH := 320.0
const LARGE_TEXT_CARD_WIDTH := 368.0
const CARD_BORDER := 2
const CARD_RADIUS := 12
const CARD_PADDING := 12.0
const OPEN_SECONDS := 0.18
const OPEN_DROP := 8.0
const HEADING_TEXT_SIZE := 14
const BODY_TEXT_SIZE := 14
const BUTTON_TEXT_SIZE := 17
const BUTTON_HEIGHT := 44.0
const ICON_BOX := 20.0
const RULE_HEIGHT := 2.0

var _reduced_motion := false
var _large_text := false
var _anchor_right := 0.0
var _anchor_top := 0.0
var _min_left := 0.0
var _open_tween: Tween
## How far above its resting place the card is drawn while it drops in.
var _drop := 0.0
var _catcher: Control
var _holder: Control
var _card: PanelContainer
var _content: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_catcher = Control.new()
	_catcher.name = "Catcher"
	_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_catcher.gui_input.connect(_on_catcher_input)
	add_child(_catcher)
	_holder = Control.new()
	_holder.name = "Holder"
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_holder)
	_card = PanelContainer.new()
	_card.name = "Card"
	_card.add_theme_stylebox_override(&"panel", _card_style())
	_holder.add_child(_card)
	_content = VBoxContainer.new()
	_content.name = "Content"
	_content.add_theme_constant_override(&"separation", 0)
	_card.add_child(_content)
	resized.connect(_layout_card)
	_card.minimum_size_changed.connect(_layout_card)


func _unhandled_input(event: InputEvent) -> void:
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


## For subclasses: fills content and returns the control that takes focus first.
func _build_content(_parent: VBoxContainer) -> Control:
	return null


func _rebuild() -> Control:
	for child: Node in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	_card.custom_minimum_size.x = LARGE_TEXT_CARD_WIDTH if _large_text else CARD_WIDTH
	var first := _build_content(_content)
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
	if _card == null:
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
		if child is Control and (child as Control).focus_mode == Control.FOCUS_ALL:
			chain.append(child as Control)
		elif not child is OfficePaperButton:
			_collect_focusable(child, chain)


## Fredoka bold 14 caps kraft_dark (5.28:1 on cream).
func _heading(caption: String) -> Label:
	var label := OfficeUiStyle.make_label(
		caption, OfficeUiStyle.KRAFT_DARK, OfficeUiStyle.DISPLAY_FONT, HEADING_TEXT_SIZE, true
	)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	return label


func _label(caption: String, color: Color, base_size: int, caps: bool = false) -> Label:
	return OfficeUiStyle.make_label(caption, color, OfficeUiStyle.BODY_FONT, base_size, caps)


## A secondary paper button, left-aligned like the rail.
func _button(caption: String, action: StringName, icon: StringName) -> OfficePaperButton:
	var button := OfficePaperButton.new()
	button.name = String(action).to_pascal_case()
	button.text = caption
	button.action_id = action
	button.icon_id = icon
	button.icon_at_left = true
	button.icon_box = ICON_BOX
	button.surface = OfficePaperButton.Surface.PAPER
	button.text_size = BUTTON_TEXT_SIZE
	button.custom_minimum_size.y = BUTTON_HEIGHT
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.click_requested.connect(click_requested.emit)
	return button


func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap


## A decorative 2 px paper_edge rule.
func _rule() -> ColorRect:
	var rule := ColorRect.new()
	rule.color = OfficeUiStyle.PAPER_EDGE
	rule.custom_minimum_size.y = RULE_HEIGHT
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rule


## A small tag such as ON SHIFT or NEW: Nunito bold 12 caps ink on tape, 2 px ink border.
func _tag(caption: String, icon: StringName = &"") -> PanelContainer:
	var tag := PanelContainer.new()
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.TAPE
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	tag.add_theme_stylebox_override(&"panel", style)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 4)
	tag.add_child(row)
	if not icon.is_empty():
		var side := float(OfficeUiStyle.text_size(12, _large_text))
		row.add_child(OfficeIconView.create(icon, side, 2.0))
	var label := _label(caption, OfficeUiStyle.INK, 12, true)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(label)
	return tag


func _card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.CREAM
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(CARD_BORDER)
	style.set_corner_radius_all(CARD_RADIUS)
	style.shadow_color = OfficeUiStyle.SHADOW
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 3)
	style.set_content_margin_all(CARD_PADDING + CARD_BORDER)
	return style
