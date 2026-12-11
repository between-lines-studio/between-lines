class_name OfficeMenuRail
extends Panel

## The dark menu rail on the left of the title screen. The upper region (branding and
## buttons) sits in a scroll area that only catches future overflow; the status slip and
## footer stay pinned below it, so the slip can never be scrolled away.

signal action_selected(action: StringName)
signal click_requested

const EDGE_WIDTH := 3
const SHADOW_ALPHA := 0.42
const SHADOW_SIZE := 8
const SHADOW_OFFSET := Vector2(5, 0)
const SETTINGS_ACTION := &"settings"

@export var brand_text := "BYTEWORKS INC."
@export_multiline var title_text := "BETWEEN\nLINES"
@export var subtitle_text := "Trace the code. Understand the story."
@export var section_text := "CHOOSE YOUR SHIFT"
## Shows SETTINGS. Off until the settings surface exists, so the menu never offers a
## placeholder; turning it on is the only change the menu needs.
@export var settings_available := false:
	set(value):
		settings_available = value
		if is_node_ready():
			_actions.set_action_visible(SETTINGS_ACTION, value)
@export var menu_items: Array[Dictionary] = [
	{"caption": "NEW GAME", "action": &"play", "primary": true, "group": 1},
	{"caption": "LEVELS", "action": &"levels", "group": 1},
	{"caption": "HOW TO PLAY", "action": &"how_to_play", "group": 1},
	{"caption": "SETTINGS", "action": SETTINGS_ACTION, "group": 2},
	{"caption": "ABOUT", "action": &"about", "group": 2},
	{"caption": "EXIT", "action": &"exit", "group": 2},
]

@onready var _upper: ScrollContainer = %Upper
@onready var _branding: OfficeMenuBranding = %Branding
@onready var _actions: OfficeMenuActionList = %Actions
@onready var _status_footer: OfficeMenuStatusFooter = %StatusFooter


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_theme_stylebox_override(&"panel", _panel_style())
	_upper.focus_mode = Control.FOCUS_NONE
	_branding.configure(brand_text, title_text, subtitle_text, section_text)
	_actions.set_action_visible(SETTINGS_ACTION, settings_available)
	_actions.set_actions(menu_items)
	_actions.action_selected.connect(_forward_action)
	_actions.click_requested.connect(_forward_click)


## Shows message on the status slip. Always marks it as a new note (and flaps it in with
## standard motion), even when the text is unchanged.
func set_status(message: String) -> void:
	_status_footer.set_status(message)


func focus_first_action() -> void:
	_actions.focus_first_action()


func focus_action(action: StringName) -> bool:
	return _actions.focus_action(action)


func focused_action() -> StringName:
	return _actions.focused_action()


## While false no rail button can take focus, which keeps focus inside an open memo.
func set_actions_focusable(enabled: bool) -> void:
	_actions.set_focusable(enabled)


func set_large_text(enabled: bool) -> void:
	_branding.set_large_text(enabled)
	_actions.set_large_text(enabled)
	_status_footer.set_large_text(enabled)


func set_reduced_motion(enabled: bool) -> void:
	_status_footer.set_reduced_motion(enabled)


## Snaps the status slip to rest, so only one UI animation plays at a time.
func finish_status_motion() -> void:
	_status_footer.finish_motion()


func set_walk_hint_visible(shown: bool) -> void:
	_status_footer.set_walk_hint_visible(shown)


func _forward_action(action: StringName) -> void:
	action_selected.emit(action)


func _forward_click() -> void:
	click_requested.emit()


## Filled, with a kraft_dark edge on the right only: the window frames the other sides.
func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.SIDEBAR
	style.border_color = OfficeUiStyle.KRAFT_DARK
	style.border_width_right = EDGE_WIDTH
	style.shadow_color = Color(OfficeUiStyle.SIDEBAR_EDGE, SHADOW_ALPHA)
	style.shadow_size = SHADOW_SIZE
	style.shadow_offset = SHADOW_OFFSET
	return style
