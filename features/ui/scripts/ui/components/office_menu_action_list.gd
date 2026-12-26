class_name OfficeMenuActionList
extends VBoxContainer

## The rail's menu buttons in two groups, captions and icons left-aligned so every caption
## starts at the same x. The buttons are OfficePaperButton nodes in the scene, under
## GroupOne and GroupTwo; their order there is the focus order. Exactly one shown button is
## primary (stamp_red, PRIMARY_EXTRA px
## taller than the rest); the others are secondary. The rail sets the heights and gaps with
## apply_layout so the buttons fill it. Up/Down run through the shown buttons and wrap.
## Right and Tab past the ends can lead out to the top bar (set_outer_links); Left does
## nothing.

signal action_selected(action: StringName)
signal click_requested
## A rail button took focus, so the top bar knows where Left and Down lead back to.
signal action_focused(action: StringName)

## The gaps at 1280×720; the rail grows them in proportion on taller windows.
const BASE_BUTTON_GAP := 12
const BASE_GROUP_GAP := 24
## Secondary height at 1280×720 until the rail hands over its own.
const DEFAULT_SECONDARY_HEIGHT := 60.0
const MIN_SECONDARY_HEIGHT := 52.0
const MAX_SECONDARY_HEIGHT := 60.0
## The primary is always this much taller, a second cue beside its colour.
const PRIMARY_EXTRA := 14.0
const PRIMARY_TEXT_SIZE := 22
const SECONDARY_TEXT_SIZE := 20

## The action drawn as the primary button.
@export var primary_action := &"play"

var _hidden_actions: Array[StringName] = []
var _large_text := false
var _focusable := true
var _secondary_height := DEFAULT_SECONDARY_HEIGHT
var _button_gap := BASE_BUTTON_GAP
var _group_gap_size := BASE_GROUP_GAP
var _buttons: Array[OfficePaperButton] = []
## Where Right, Tab past the last button and Shift+Tab before the first lead; null stays in
## the rail.
var _right_target: Control
var _next_target: Control
var _previous_target: Control

@onready var _group_one: VBoxContainer = $GroupOne
@onready var _group_gap: Control = $GroupGap
@onready var _group_two: VBoxContainer = $GroupTwo


func _ready() -> void:
	for group: VBoxContainer in [_group_one, _group_two]:
		for child: Node in group.get_children():
			var button := child as OfficePaperButton
			if button != null:
				_add_button(button)
	_update_group_gap()
	_link_focus()
	_apply_layout()
	set_large_text(_large_text)


## The secondary height for a button budget (the rail's space for buttons and their base
## gaps, minus those gaps) shared by count buttons, one of them primary.
static func secondary_height_for(budget: float, count: int) -> float:
	if count <= 0:
		return MAX_SECONDARY_HEIGHT
	return clampf(
		floorf((budget - PRIMARY_EXTRA) / count), MIN_SECONDARY_HEIGHT, MAX_SECONDARY_HEIGHT
	)


## Sets every secondary button to secondary_height (the primary is PRIMARY_EXTRA taller),
## the gap between buttons in a group and the gap before the second group.
func apply_layout(secondary_height: float, button_gap: int, group_gap: int) -> void:
	_secondary_height = secondary_height
	_button_gap = button_gap
	_group_gap_size = group_gap
	if is_node_ready():
		_apply_layout()


func secondary_height() -> float:
	return _secondary_height


## The shown buttons in each group: [group one, group two].
func shown_counts() -> Array[int]:
	var counts: Array[int] = [0, 0]
	for button: OfficePaperButton in visible_buttons():
		counts[1 if button.get_parent() == _group_two else 0] += 1
	return counts


## Makes action's button the one primary button; every other button becomes secondary.
func set_primary_action(action: StringName) -> void:
	primary_action = action
	if not is_node_ready():
		return
	for button: OfficePaperButton in _buttons:
		_apply_role(button, button.action_id == action)


func primary_button() -> OfficePaperButton:
	return button_for(primary_action)


## Shows or hides one action's button and relinks the focus chain around it.
func set_action_visible(action: StringName, shown: bool) -> void:
	if shown:
		_hidden_actions.erase(action)
	elif not _hidden_actions.has(action):
		_hidden_actions.append(action)
	if not is_node_ready():
		return
	var button := button_for(action)
	if button != null:
		button.visible = shown
	_update_group_gap()
	_link_focus()


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	if not is_node_ready():
		return
	OfficeUiStyle.apply_large_text(self, enabled)


## right: where Right goes from any button. next: where Tab goes from the last shown button.
## previous: where Shift+Tab goes from the first. Null keeps that move inside the rail.
func set_outer_links(right: Control, next: Control, previous: Control) -> void:
	_right_target = right
	_next_target = next
	_previous_target = previous
	if is_node_ready():
		_link_focus()


## Every rail button stops (or resumes) taking focus, for example while a memo is open.
func set_focusable(enabled: bool) -> void:
	_focusable = enabled
	for button: OfficePaperButton in _buttons:
		button.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE


## Focuses the primary button if it is shown, otherwise the first shown button.
func focus_first_action() -> void:
	var primary := primary_button()
	if primary != null and primary.visible:
		primary.grab_focus()
		return
	var buttons := visible_buttons()
	if not buttons.is_empty():
		buttons[0].grab_focus()


## Focuses the button for action. False if it doesn't exist or is hidden.
func focus_action(action: StringName) -> bool:
	var button := button_for(action)
	if button == null or not button.visible:
		return false
	button.grab_focus()
	return true


## The action of the button that has focus, or an empty StringName.
func focused_action() -> StringName:
	for button: OfficePaperButton in visible_buttons():
		if button.has_focus():
			return button.action_id
	return &""


func button_for(action: StringName) -> OfficePaperButton:
	for button: OfficePaperButton in _buttons:
		if button.action_id == action:
			return button
	return null


## The shown buttons in focus order.
func visible_buttons() -> Array[OfficePaperButton]:
	var shown: Array[OfficePaperButton] = []
	for button: OfficePaperButton in _buttons:
		if button.visible:
			shown.append(button)
	return shown


## Wires up one button from the scene. Buttons are ready before this list, so the focus mode
## set here sticks.
func _add_button(button: OfficePaperButton) -> void:
	var action := button.action_id
	button.focus_mode = Control.FOCUS_ALL if _focusable else Control.FOCUS_NONE
	button.visible = not _hidden_actions.has(action)
	button.activated.connect(_forward_action)
	button.click_requested.connect(_forward_click)
	button.focus_entered.connect(_on_button_focused.bind(action))
	_apply_role(button, action == primary_action)
	_buttons.append(button)


func _apply_layout() -> void:
	_group_one.add_theme_constant_override(&"separation", _button_gap)
	_group_two.add_theme_constant_override(&"separation", _button_gap)
	_group_gap.custom_minimum_size.y = _group_gap_size
	for button: OfficePaperButton in _buttons:
		button.custom_minimum_size.y = _button_height(button.action_id == primary_action)


func _update_group_gap() -> void:
	var counts := shown_counts()
	_group_gap.visible = counts[0] > 0 and counts[1] > 0


func _button_height(primary: bool) -> float:
	return _secondary_height + (PRIMARY_EXTRA if primary else 0.0)


## Primary: stamp_red, 22 px text. Secondary: cream, 20 px text. Heights from
## apply_layout.
func _apply_role(button: OfficePaperButton, primary: bool) -> void:
	button.custom_minimum_size.y = _button_height(primary)
	button.text_size = PRIMARY_TEXT_SIZE if primary else SECONDARY_TEXT_SIZE
	button.primary = primary
	if button.is_node_ready():
		OfficeUiStyle.style_text(button, button.caption_font(), button.text_size, true, _large_text)


## Up/Down follow the shown buttons and wrap. Tab/Shift+Tab follow them too, then lead out
## to the outer targets when set. Right leads to the right target; Left stays put.
func _link_focus() -> void:
	var buttons := visible_buttons()
	var count := buttons.size()
	for index: int in count:
		var button := buttons[index]
		var previous := button.get_path_to(buttons[(index - 1 + count) % count])
		var next := button.get_path_to(buttons[(index + 1) % count])
		var own := button.get_path_to(button)
		button.focus_neighbor_top = previous
		button.focus_neighbor_bottom = next
		button.focus_previous = previous
		button.focus_next = next
		if index == 0 and _previous_target != null:
			button.focus_previous = button.get_path_to(_previous_target)
		if index == count - 1 and _next_target != null:
			button.focus_next = button.get_path_to(_next_target)
		button.focus_neighbor_left = own
		button.focus_neighbor_right = (
			button.get_path_to(_right_target) if _right_target != null else own
		)


func _on_button_focused(action: StringName) -> void:
	action_focused.emit(action)


func _forward_action(action: StringName) -> void:
	action_selected.emit(action)


func _forward_click() -> void:
	click_requested.emit()
