class_name OfficeMenuActionList
extends VBoxContainer

## The rail's menu buttons in two groups. Focus runs top to bottom through the visible
## buttons and wraps at both ends; Left and Right do nothing.

signal action_selected(action: StringName)
signal click_requested

const BUTTON_GAP := 8
const GROUP_GAP := 16
const LARGE_TEXT_GROUP_GAP := 12
const PRIMARY_HEIGHT := 52.0
const PRIMARY_TEXT_SIZE := 18
const SECONDARY_HEIGHT := 44.0
const SECONDARY_TEXT_SIZE := 17
const GROUP_TWO_HEIGHT := 40.0
const GROUP_TWO_TEXT_SIZE := 16

## Each item: caption, action, group (1 or 2) and optionally primary.
@export var menu_items: Array[Dictionary] = [
	{"caption": "NEW GAME", "action": &"play", "primary": true, "group": 1},
	{"caption": "LEVELS", "action": &"levels", "group": 1},
	{"caption": "HOW TO PLAY", "action": &"how_to_play", "group": 1},
	{"caption": "SETTINGS", "action": &"settings", "group": 2},
	{"caption": "ABOUT", "action": &"about", "group": 2},
	{"caption": "EXIT", "action": &"exit", "group": 2},
]

var _hidden_actions: Array[StringName] = []
var _large_text := false
var _buttons: Array[OfficePaperButton] = []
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
	set_large_text(_large_text)


func set_actions(items: Array[Dictionary]) -> void:
	menu_items = items.duplicate(true)
	if is_node_ready():
		_build_buttons()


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
	_link_focus()


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	if not is_node_ready():
		return
	_group_gap.custom_minimum_size.y = LARGE_TEXT_GROUP_GAP if enabled else GROUP_GAP
	OfficeUiStyle.apply_large_text(self, enabled)


## Every rail button stops (or resumes) taking focus, for example while a memo is open.
func set_focusable(enabled: bool) -> void:
	for button: OfficePaperButton in _buttons:
		button.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE


func focus_first_action() -> void:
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
	for button: OfficePaperButton in _buttons:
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
	group.add_theme_constant_override(&"separation", BUTTON_GAP)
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
		button.primary = bool(item.get("primary", false))
		if button.primary:
			button.custom_minimum_size.y = PRIMARY_HEIGHT
			button.text_size = PRIMARY_TEXT_SIZE
		elif group_two:
			button.custom_minimum_size.y = GROUP_TWO_HEIGHT
			button.text_size = GROUP_TWO_TEXT_SIZE
		else:
			button.custom_minimum_size.y = SECONDARY_HEIGHT
			button.text_size = SECONDARY_TEXT_SIZE
		button.visible = not _hidden_actions.has(action)
		button.activated.connect(_forward_action)
		button.click_requested.connect(_forward_click)
		(_group_two if group_two else _group_one).add_child(button)
		_buttons.append(button)
	_group_gap.visible = _group_one.get_child_count() > 0 and _group_two.get_child_count() > 0
	OfficeUiStyle.apply_large_text(self, _large_text)
	_link_focus()


## Up/Down and Tab/Shift+Tab follow the shown buttons and wrap; Left/Right stay put.
func _link_focus() -> void:
	var buttons := visible_buttons()
	var count := buttons.size()
	for index: int in count:
		var button := buttons[index]
		var previous := button.get_path_to(buttons[(index - 1 + count) % count])
		var next := button.get_path_to(buttons[(index + 1) % count])
		var own := button.get_path_to(button)
		button.focus_neighbor_top = previous
		button.focus_previous = previous
		button.focus_neighbor_bottom = next
		button.focus_next = next
		button.focus_neighbor_left = own
		button.focus_neighbor_right = own


func _forward_action(action: StringName) -> void:
	action_selected.emit(action)


func _forward_click() -> void:
	click_requested.emit()
