class_name OfficeConfirmMemo
extends Control

## A taped cream memo that asks the player to confirm a leave action (quit here; restart or
## quit from the pause screen later). A 40% dim covers and blocks everything behind it.
## Focus starts on the cancel button and stays on the two buttons. Esc, B and a click on
## the dim all cancel; only the confirm button confirms.

signal confirmed
signal cancelled
## Any button-like answer, so the owner can play its click.
signal click_requested

const CARD_WIDTH := 400.0
const CARD_BORDER := 2
const CARD_RADIUS := 12
const CARD_PADDING := 24.0
const DIM_ALPHA := 0.4
const TITLE_TEXT_SIZE := 24
const BODY_TEXT_SIZE := 16
const BUTTON_TEXT_SIZE := 17
const BUTTON_SIZE := Vector2(150.0, 44.0)
const BUTTON_GAP := 12
const TITLE_GAP := 8.0
const BODY_GAP := 24.0
const TAPE_SIZE := Vector2(96.0, 24.0)
const TAPE_ALPHA := 0.85
const TAPE_TILT_DEGREES := -3.0
## Fixed, so the torn ends are the same every time and never shimmer.
const TAPE_SEED := 4127
const TAPE_TEETH := 6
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
## How far above its resting place the memo is drawn while it slides in.
var _drop := 0.0
var _tape_outline := PackedVector2Array()
var _dim: ColorRect
var _holder: Control
var _card: PanelContainer
var _tape: Control
var _title_label: Label
var _body_label: Label
var _cancel_button: OfficePaperButton
var _confirm_button: OfficePaperButton


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_dim = ColorRect.new()
	_dim.name = "Dim"
	_dim.color = Color(OfficeUiStyle.SIDEBAR, DIM_ALPHA)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(_on_dim_input)
	add_child(_dim)
	# Containers reset position and rotation, so the card and its tilted tape sit in a plain
	# holder that is centred and slid by hand.
	_holder = Control.new()
	_holder.name = "Memo"
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_holder)
	_build_card()
	_build_tape()
	_link_focus()
	resized.connect(_layout_card)
	_card.minimum_size_changed.connect(_layout_card)
	_layout_card()


func _unhandled_input(event: InputEvent) -> void:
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
	# The offset, not the position, is tweened: the card's wrapped text can still change
	# its height, and _layout_card must keep centring it.
	_open_tween.tween_method(_set_drop, -OPEN_DROP, 0.0, OPEN_SECONDS)
	_open_tween.tween_property(_holder, "modulate:a", 1.0, OPEN_SECONDS)
	_open_tween.tween_property(_dim, "modulate:a", 1.0, OPEN_SECONDS)


## Closes at once, without emitting anything.
func close() -> void:
	_kill_open_tween()
	visible = false


func is_open() -> bool:
	return visible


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
	if _card == null:
		return
	var card_size := _card.get_combined_minimum_size()
	_card.size = card_size
	_holder.size = card_size
	_holder.position = ((size - card_size) * 0.5).round() + Vector2(0.0, _drop)
	_tape.position = Vector2((card_size.x - TAPE_SIZE.x) * 0.5, -TAPE_SIZE.y * 0.5)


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


func _build_card() -> void:
	_card = PanelContainer.new()
	_card.name = "Card"
	_card.custom_minimum_size.x = CARD_WIDTH
	_card.add_theme_stylebox_override(&"panel", _card_style())
	_holder.add_child(_card)
	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override(&"separation", 0)
	_card.add_child(content)
	_title_label = OfficeUiStyle.make_label(
		title_text, OfficeUiStyle.INK, OfficeUiStyle.DISPLAY_FONT, TITLE_TEXT_SIZE, true
	)
	_title_label.name = "Title"
	content.add_child(_title_label)
	content.add_child(_gap(TITLE_GAP))
	_body_label = OfficeUiStyle.make_label(
		body_text, OfficeUiStyle.INK, OfficeUiStyle.BODY_FONT, BODY_TEXT_SIZE
	)
	_body_label.name = "Body"
	content.add_child(_body_label)
	content.add_child(_gap(BODY_GAP))
	var buttons := HBoxContainer.new()
	buttons.name = "Buttons"
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override(&"separation", BUTTON_GAP)
	content.add_child(buttons)
	_cancel_button = _make_button(cancel_text, &"cancel", false, cancel_icon)
	buttons.add_child(_cancel_button)
	_confirm_button = _make_button(confirm_text, &"confirm", true, confirm_icon)
	buttons.add_child(_confirm_button)


func _make_button(
	caption: String, action: StringName, primary: bool, icon: StringName
) -> OfficePaperButton:
	var button := OfficePaperButton.new()
	button.name = String(action).to_pascal_case()
	button.text = caption
	button.action_id = action
	button.primary = primary
	button.icon_id = icon
	button.surface = OfficePaperButton.Surface.PAPER
	button.text_size = BUTTON_TEXT_SIZE
	button.custom_minimum_size = BUTTON_SIZE
	button.activated.connect(_on_button_activated)
	button.click_requested.connect(click_requested.emit)
	return button


func _build_tape() -> void:
	_tape_outline = torn_tape_outline(TAPE_SIZE, TAPE_SEED, TAPE_TEETH)
	_tape = Control.new()
	_tape.name = "Tape"
	_tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tape.size = TAPE_SIZE
	_tape.pivot_offset = TAPE_SIZE * 0.5
	_tape.rotation = deg_to_rad(TAPE_TILT_DEGREES)
	_tape.draw.connect(_draw_tape)
	_holder.add_child(_tape)


func _draw_tape() -> void:
	_tape.draw_colored_polygon(_tape_outline, Color(OfficeUiStyle.TAPE, TAPE_ALPHA))


## A strip of tape_size with straight long edges and torn short ends, the same for a seed.
static func torn_tape_outline(tape_size: Vector2, tape_seed: int, teeth: int) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = tape_seed
	var outline := PackedVector2Array()
	for index: int in teeth + 1:
		var depth := rng.randf_range(2.0, 5.0) if index % 2 == 1 else rng.randf_range(0.0, 1.5)
		outline.append(Vector2(tape_size.x - depth, tape_size.y * index / teeth))
	for index: int in range(teeth, -1, -1):
		var depth := rng.randf_range(2.0, 5.0) if index % 2 == 1 else rng.randf_range(0.0, 1.5)
		outline.append(Vector2(depth, tape_size.y * index / teeth))
	return outline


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


func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap
