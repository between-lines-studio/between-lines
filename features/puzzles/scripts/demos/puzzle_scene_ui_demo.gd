extends Control

## Simple UI shell around the reusable puzzle floor panel.
## The play area is a placeholder and does not run gameplay.

const FLOOR_MANAGER_PATH := ^"/root/Floors"

const _TEXT_COLOR := Color("#f5ead8")
const _MUTED_COLOR := Color("#c6b8a3")
const _ACCENT_COLOR := Color("#e4b84f")
const _BUTTON_COLOR := Color("#4a3b2d")

var _floor_manager: FloorManager

@onready var _lesson_panel: FloorPanel = $SafeMargin/Layout/Workspace/LessonPanel
@onready var _floor_progress: Label = $SafeMargin/Layout/Header/HeaderContent/FloorProgress
@onready var _status_label: Label = $SafeMargin/Layout/Footer/FooterContent/StatusLabel
@onready var _previous_button: Button = $SafeMargin/Layout/Header/HeaderContent/PreviousButton
@onready var _next_button: Button = $SafeMargin/Layout/Header/HeaderContent/NextButton
@onready var _hint_button: Button = $SafeMargin/Layout/Footer/FooterContent/HintButton
@onready var _run_button: Button = $SafeMargin/Layout/Footer/FooterContent/RunButton
@onready var _header_panel: PanelContainer = $SafeMargin/Layout/Header
@onready var _play_panel: PanelContainer = $SafeMargin/Layout/Workspace/PlayArea
@onready var _footer_panel: PanelContainer = $SafeMargin/Layout/Footer
@onready var _placeholder_note: Label = _play_panel.get_node(
	"PlayLayout/Placeholder/PlaceholderLayout/PlaceholderNote"
)


func _ready() -> void:
	_apply_ui_theme()
	_previous_button.pressed.connect(_on_previous_pressed)
	_next_button.pressed.connect(_on_next_pressed)
	_hint_button.pressed.connect(_on_hint_pressed)
	_run_button.pressed.connect(_on_run_pressed)

	_floor_manager = get_node_or_null(FLOOR_MANAGER_PATH) as FloorManager
	if _floor_manager == null:
		_floor_progress.text = "Floor - / -"
		_status_label.text = "Floor manager is not available."
		_previous_button.disabled = true
		_next_button.disabled = true
		return

	_lesson_panel.manager_path = _floor_manager.get_path()
	if not _floor_manager.current_floor_changed.is_connected(_on_floor_changed):
		_floor_manager.current_floor_changed.connect(_on_floor_changed)
	_lesson_panel.start_challenge()
	_update_floor_status(_floor_manager.current_floor)


func _apply_ui_theme() -> void:
	_header_panel.add_theme_stylebox_override(
		"panel", _make_panel_style(Color("#413426"), Color("#65513b"), 10)
	)
	_play_panel.add_theme_stylebox_override(
		"panel", _make_panel_style(Color("#332b24"), Color("#65513b"), 10)
	)
	_footer_panel.add_theme_stylebox_override(
		"panel", _make_panel_style(Color("#29231e"), Color("#65513b"), 10)
	)
	_lesson_panel.add_theme_stylebox_override(
		"panel", _make_panel_style(Color("#2b251f"), Color("#65513b"), 10)
	)

	for button: Button in [_previous_button, _next_button, _hint_button, _run_button]:
		button.add_theme_color_override("font_color", _TEXT_COLOR)
		button.add_theme_color_override("font_hover_color", Color.WHITE)
		button.add_theme_color_override("font_pressed_color", Color.WHITE)
		button.add_theme_stylebox_override(
			"normal", _make_panel_style(_BUTTON_COLOR, Color("#65513b"), 7)
		)
		button.add_theme_stylebox_override(
			"hover", _make_panel_style(Color("#5b4937"), _ACCENT_COLOR, 7)
		)
		button.add_theme_stylebox_override(
			"pressed", _make_panel_style(Color("#30271f"), _ACCENT_COLOR, 7)
		)
		button.add_theme_stylebox_override(
			"disabled", _make_panel_style(Color("#302a24"), Color("#65513b"), 7)
		)

	for label: Label in [
		$SafeMargin/Layout/Header/HeaderContent/GameTitle,
		$SafeMargin/Layout/Header/HeaderContent/FloorProgress,
		$SafeMargin/Layout/Workspace/PlayArea/PlayLayout/PlayTitle,
		$SafeMargin/Layout/Workspace/PlayArea/PlayLayout/Placeholder/PlaceholderLayout/PlaceholderTitle,
		_status_label,
	]:
		label.add_theme_color_override("font_color", _TEXT_COLOR)

	$SafeMargin/Layout/Header/HeaderContent/GameTitle.add_theme_font_size_override("font_size", 21)
	_floor_progress.add_theme_color_override("font_color", _ACCENT_COLOR)
	_placeholder_note.add_theme_color_override("font_color", _MUTED_COLOR)
	_placeholder_note.add_theme_font_size_override("font_size", 14)


func _make_panel_style(background: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(8)
	return style


func _on_previous_pressed() -> void:
	if _floor_manager != null and _floor_manager.previous_floor():
		return
	_status_label.text = "You are at the first floor."


func _on_next_pressed() -> void:
	if _floor_manager != null and _floor_manager.next_floor():
		return
	_status_label.text = "You are at the last floor."


func _on_hint_pressed() -> void:
	_status_label.text = "Hint: trace each line and watch the values change."


func _on_run_pressed() -> void:
	_status_label.text = "UI preview only; gameplay actions are not connected yet."


func _on_floor_changed(config: FloorConfig) -> void:
	_update_floor_status(config)


func _update_floor_status(config: FloorConfig) -> void:
	if config == null or _floor_manager == null:
		_floor_progress.text = "Floor - / -"
		_previous_button.disabled = true
		_next_button.disabled = true
		return

	var floor_position := _floor_manager.current_index + 1
	var floor_count := _floor_manager.count()
	_floor_progress.text = "Floor %d / %d" % [floor_position, floor_count]
	_previous_button.disabled = floor_position <= 1
	_next_button.disabled = floor_position >= floor_count
	_status_label.text = "Ready to trace: %s" % config.title
