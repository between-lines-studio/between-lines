@tool
class_name OfficeConfirmMemo
extends Control

signal confirmed
signal cancelled
## Any button-like answer, so the owner can play its click.
signal click_requested

const OPEN_SECONDS := 0.18
const OPEN_DROP := 12.0

@export var title_text := "CLOCK OUT?"
@export_multiline var body_text := "This closes Between Lines. The office will still be here."
@export var cancel_text := "STAY"
@export var confirm_text := "CLOCK OUT"
## OfficeIcons names drawn beside each caption.
@export var cancel_icon := &"back"
@export var confirm_icon := &"exit"

var _reduced_motion := false
var _open_tween: Tween
var _drop := 0.0

@onready var _dim: ColorRect = $Dim
@onready var _holder: Control = $Memo
@onready var _card: PanelContainer = $Memo/Card
@onready var _tape: OfficeTornTape = $Memo/Tape
@onready var _title_label: OfficeLabel = $Memo/Card/Content/Title
@onready var _body_label: OfficeLabel = $Memo/Card/Content/Body
@onready var _cancel_button: OfficePaperButton = $Memo/Card/Content/Buttons/Cancel
@onready var _confirm_button: OfficePaperButton = $Memo/Card/Content/Buttons/Confirm


func _ready() -> void:
	_title_label.text = title_text
	_body_label.text = body_text
	_cancel_button.text = cancel_text
	_cancel_button.icon_id = cancel_icon
	_confirm_button.text = confirm_text
	_confirm_button.icon_id = confirm_icon
	resized.connect(_layout_card)
	_card.minimum_size_changed.connect(_layout_card)
	_layout_card()
	if Engine.is_editor_hint():
		return
	visible = false
	_dim.gui_input.connect(_on_dim_input)
	for button: OfficePaperButton in [_cancel_button, _confirm_button]:
		button.activated.connect(_on_button_activated)
		button.click_requested.connect(click_requested.emit)
	_link_focus()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if visible and event.is_action_pressed(&"ui_cancel", false, true):
		get_viewport().set_input_as_handled()
		_cancel()


func open() -> void:
	if visible:
		return
	visible = true
	_layout_card()
	_cancel_button.grab_focus()
	_kill_open_tween()
	if _reduced_motion:
		return
	_set_drop(-OPEN_DROP)
	_holder.modulate.a = 0.0
	_dim.modulate.a = 0.0
	_open_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.set_parallel()
	# Tweens the offset because wrapped text can still change the card's height mid-slide.
	_open_tween.tween_method(_set_drop, -OPEN_DROP, 0.0, OPEN_SECONDS)
	_open_tween.tween_property(_holder, "modulate:a", 1.0, OPEN_SECONDS)
	_open_tween.tween_property(_dim, "modulate:a", 1.0, OPEN_SECONDS)


## Closes at once, without emitting anything.
func close() -> void:
	_kill_open_tween()
	visible = false


func is_open() -> bool:
	return visible


func set_buttons(p_cancel: String, p_confirm: String) -> void:
	cancel_text = p_cancel
	confirm_text = p_confirm
	if _cancel_button != null:
		_cancel_button.text = cancel_text
	if _confirm_button != null:
		_confirm_button.text = confirm_text


func set_message(p_title: String, p_body: String) -> void:
	title_text = p_title
	body_text = p_body
	if _title_label != null:
		_title_label.text = title_text
	if _body_label != null:
		_body_label.text = body_text
	if is_node_ready():
		_layout_card()


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	if enabled and is_node_ready():
		_kill_open_tween()


func set_large_text(enabled: bool) -> void:
	if is_node_ready():
		OfficeUiStyle.apply_large_text(self, enabled)


func cancel_button() -> OfficePaperButton:
	return _cancel_button


func confirm_button() -> OfficePaperButton:
	return _confirm_button


func _cancel() -> void:
	close()
	click_requested.emit()
	cancelled.emit()


func _confirm() -> void:
	close()
	confirmed.emit()


func _on_button_activated(action: StringName) -> void:
	if action == &"confirm":
		_confirm()
	else:
		# The button has already asked for its click.
		close()
		cancelled.emit()


func _on_dim_input(event: InputEvent) -> void:
	if OfficeUiStyle.is_left_press(event):
		_dim.accept_event()
		_cancel()


func _kill_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	_drop = 0.0
	_holder.modulate.a = 1.0
	_dim.modulate.a = 1.0
	_layout_card()


func _set_drop(drop: float) -> void:
	_drop = drop
	_layout_card()


func _layout_card() -> void:
	var card_size := _card.get_combined_minimum_size()
	_card.size = card_size
	_holder.size = card_size
	_holder.position = ((size - card_size) * 0.5).round() + Vector2(0.0, _drop)
	_tape.position = Vector2((card_size.x - _tape.size.x) * 0.5, -_tape.size.y * 0.5)


## Left/Right and Tab/Shift+Tab swap between the two buttons; Up/Down stay put.
func _link_focus() -> void:
	for pair: Array in [[_cancel_button, _confirm_button], [_confirm_button, _cancel_button]]:
		var button: OfficePaperButton = pair[0]
		var other := button.get_path_to(pair[1])
		var own := button.get_path_to(button)
		button.focus_neighbor_left = other
		button.focus_neighbor_right = other
		button.focus_next = other
		button.focus_previous = other
		button.focus_neighbor_top = own
		button.focus_neighbor_bottom = own
