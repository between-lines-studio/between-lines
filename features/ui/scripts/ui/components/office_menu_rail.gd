class_name OfficeMenuRail
extends Panel

signal action_selected(action: StringName)
signal click_requested

const INK := Color("#2b1d10")
const EDGE := Color("#1a120b")
const DESK := Color("#2b2219")
const KRAFT_DARK := Color("#8a5a34")
const PANEL_BASE_WIDTH := 380.0

@export var brand_text := "BYTEWORKS INC."
@export_multiline var title_text := "BETWEEN\nLINES"
@export_multiline var subtitle_text := "Trace the code.\nUnderstand the story."
@export var section_text := "CHOOSE YOUR SHIFT"
@export var initial_status := "Read the notes. Rebuild the Work Queue. See what happens."
@export var footer_text := "A WARM OFFICE. A MESSY WORK QUEUE."
@export var menu_items: Array[Dictionary] = [
	{"caption": "NEW GAME", "action": &"play", "primary": true},
	{"caption": "LEVELS", "action": &"levels", "primary": false},
	{"caption": "HOW TO PLAY", "action": &"how_to_play", "primary": false},
	{"caption": "ACHIEVEMENTS", "action": &"achievements", "primary": false},
	{"caption": "ABOUT", "action": &"about", "primary": false},
	{"caption": "EXIT", "action": &"exit", "primary": false},
]

@onready var _branding: OfficeMenuBranding = $Branding
@onready var _actions: OfficeMenuActionList = $Actions
@onready var _status_footer: OfficeMenuStatusFooter = $StatusFooter


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_theme_stylebox_override(&"panel", _panel_style())
	_branding.configure(brand_text, title_text, subtitle_text, section_text)
	_actions.set_actions(menu_items)
	_status_footer.configure(initial_status, footer_text)
	_actions.action_selected.connect(_forward_action)
	_actions.click_requested.connect(_forward_click)


func apply_layout(viewport_size: Vector2, panel_width: float) -> void:
	if _branding == null:
		return
	var scale_factor := clampf(minf(viewport_size.y / 720.0, viewport_size.x / 1280.0), 0.72, 1.3)
	position = Vector2.ZERO
	size = Vector2(panel_width, viewport_size.y)
	_branding.position = Vector2.ZERO
	_branding.apply_layout(panel_width, scale_factor)
	_actions.position = Vector2(26.0 * scale_factor, 309.0 * scale_factor)
	_actions.apply_layout(
		Vector2(panel_width - 52.0 * scale_factor, 297.0 * scale_factor), scale_factor
	)
	_status_footer.position = Vector2.ZERO
	_status_footer.apply_layout(panel_width, scale_factor)


func set_status(message: String) -> void:
	_status_footer.set_status(message)


func focus_first_action() -> void:
	_actions.focus_first_action()


func _forward_action(action: StringName) -> void:
	action_selected.emit(action)


func _forward_click() -> void:
	click_requested.emit()


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = DESK
	style.border_color = EDGE
	style.set_border_width_all(2)
	style.border_width_right = 3
	style.border_color = KRAFT_DARK
	style.shadow_color = Color(EDGE, 0.42)
	style.shadow_size = 8
	style.shadow_offset = Vector2(5, 0)
	return style
