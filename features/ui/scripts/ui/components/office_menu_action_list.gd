class_name OfficeMenuActionList
extends VBoxContainer

## The rail's menu buttons in two groups, captions and icons left-aligned so every caption
## starts at the same x. Exactly one shown button is primary (stamp_red, PRIMARY_EXTRA px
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
const DEFAULT_SECONDARY_HEIGHT := 66.0
const MIN_SECONDARY_HEIGHT := 52.0
const MAX_SECONDARY_HEIGHT := 72.0
## The primary is always this much taller, a second cue beside its colour.
const PRIMARY_EXTRA := 6.0
const PRIMARY_TEXT_SIZE := 22
const SECONDARY_TEXT_SIZE := 20
## Fixed for every button, so captions line up at 56 (60 with large text).
const ICON_BOX := 24.0
const EDGE_PADDING := 20.0

## Each item: caption, action, group (1 or 2), and optionally an OfficeIcons icon.
@export var menu_items: Array[Dictionary] = [
	{"caption": "NEW GAME", "action": &"play", "icon": &"play", "group": 1},
	{"caption": "HOW TO PLAY", "action": &"how_to_play", "icon": &"help", "group": 1},
	{"caption": "EXIT", "action": &"exit", "icon": &"exit", "group": 2},
]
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
var _group_one: VBoxContainer
var _group_gap: Control
var _group_two: VBoxContainer


func _ready() -> void:
	add_theme_constant_override(&"separation", 0)
	_group_one = _make_group(&"GroupOne")
	_group_gap = Control.new()
	_group_gap.name = "GroupGap"
	_group_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_group_gap)
	_group_two = _make_group(&"GroupTwo")
	_build_buttons()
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


func set_actions(items: Array[Dictionary]) -> void:
	menu_items = items.duplicate(true)
	if is_node_ready():
		_build_buttons()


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


func _make_group(group_name: StringName) -> VBoxContainer:
	var group := VBoxContainer.new()
	group.name = group_name
	group.add_theme_constant_override(&"separation", _button_gap)
	add_child(group)
	return group


func _build_buttons() -> void:
	for button: OfficePaperButton in _buttons:
		button.get_parent().remove_child(button)
		button.queue_free()
	_buttons.clear()
	for item: Dictionary in menu_items:
		var button := OfficePaperButton.new()
		var action := StringName(item.get("action", ""))
		var group_two := int(item.get("group", 1)) == 2
		button.name = String(action).to_pascal_case()
		button.text = str(item.get("caption", ""))
		button.action_id = action
		button.icon_id = StringName(item.get("icon", ""))
		button.icon_at_left = true
		button.icon_box = ICON_BOX
		button.edge_padding = EDGE_PADDING
		button.focus_mode = Control.FOCUS_ALL if _focusable else Control.FOCUS_NONE
		button.visible = not _hidden_actions.has(action)
		button.activated.connect(_forward_action)
		button.click_requested.connect(_forward_click)
		button.focus_entered.connect(_on_button_focused.bind(action))
		(_group_two if group_two else _group_one).add_child(button)
		_apply_role(button, action == primary_action)
		_buttons.append(button)
		# The button sets its own focus mode when it enters the tree.
		button.focus_mode = Control.FOCUS_ALL if _focusable else Control.FOCUS_NONE
	_update_group_gap()
	OfficeUiStyle.apply_large_text(self, _large_text)
	_link_focus()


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


## Primary: stamp_red, 22 px text. Secondary: kraft_light, 20 px text. Heights from
## apply_layout.
func _apply_role(button: OfficePaperButton, primary: bool) -> void:
	button.custom_minimum_size.y = _button_height(primary)
	button.text_size = PRIMARY_TEXT_SIZE if primary else SECONDARY_TEXT_SIZE
	button.primary = primary
	if button.is_node_ready():
		OfficeUiStyle.style_text(
			button, OfficeUiStyle.BODY_FONT, button.text_size, true, _large_text
		)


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
