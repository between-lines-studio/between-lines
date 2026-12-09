extends Control

## Simple UI shell around the reusable puzzle floor panel.
## The play area is a placeholder and does not run gameplay.

const FLOOR_MANAGER_PATH := ^"/root/Floors"

const _INK_COLOR := Color("#2B1D10")
const _CREAM_COLOR := Color("#FBF3DC")
const _PAPER_EDGE_COLOR := Color("#D6A747")
const _KRAFT_COLOR := Color("#C79A5F")
const _KRAFT_LIGHT_COLOR := Color("#E3C896")
const _KRAFT_DARK_COLOR := Color("#8A5A34")
const _TAPE_COLOR := Color("#F5C842")
const _RUN_COLOR := Color("#D34632")
const _NEXT_COLOR := Color("#378B4B")
const _SECONDARY_COLOR := Color("#6B5A45")
const _MUTED_TEXT_COLOR := Color("#503A25")
const _DISPLAY_FONT_PATH := "res://features/ui/assets/fonts/fredoka.ttf"
const _BODY_FONT_PATH := "res://features/ui/assets/fonts/nunito.ttf"
const _PLACEHOLDER_TITLE_PATH := ^"PlaceholderLayout/PlaceholderTitle"

var _floor_manager: FloorManager
var _display_font: Font
var _body_font: Font
var _body_bold_font: Font

@onready var _lesson_panel: FloorPanel = $SafeMargin/Layout/Workspace/LessonPanel
@onready var _floor_title: Label = $SafeMargin/Layout/Workspace/LessonPanel/Layout/Header/FloorLabel
@onready
var _concept_label: Label = $SafeMargin/Layout/Workspace/LessonPanel/Layout/Header/ConceptLabel
@onready
var _objective_label: Label = $SafeMargin/Layout/Workspace/LessonPanel/Layout/Header/ObjectiveLabel
@onready var _floor_progress: Label = $SafeMargin/Layout/Header/HeaderContent/FloorProgress
@onready var _status_label: Label = $SafeMargin/Layout/Footer/FooterContent/StatusLabel
@onready var _previous_button: Button = $SafeMargin/Layout/Header/HeaderContent/PreviousButton
@onready var _next_button: Button = $SafeMargin/Layout/Header/HeaderContent/NextButton
@onready var _hint_button: Button = $SafeMargin/Layout/Footer/FooterContent/HintButton
@onready var _run_button: Button = $SafeMargin/Layout/Footer/FooterContent/RunButton
@onready var _header_panel: PanelContainer = $SafeMargin/Layout/Header
@onready var _play_panel: PanelContainer = $SafeMargin/Layout/Workspace/PlayArea
@onready var _footer_panel: PanelContainer = $SafeMargin/Layout/Footer
@onready var _placeholder_panel = _play_panel.get_node(^"PlayLayout/Placeholder") as PanelContainer
@onready var _game_title: Label = $SafeMargin/Layout/Header/HeaderContent/GameTitle
@onready var _play_title: Label = $SafeMargin/Layout/Workspace/PlayArea/PlayLayout/PlayTitle
@onready var _placeholder_title = _placeholder_panel.get_node(_PLACEHOLDER_TITLE_PATH) as Label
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
	_display_font = load(_DISPLAY_FONT_PATH) as Font
	_body_font = load(_BODY_FONT_PATH) as Font
	if _display_font == null:
		_display_font = SystemFont.new()
	if _body_font == null:
		_body_font = SystemFont.new()
	_body_bold_font = _font_with_weight(_body_font, 700)
	_display_font = _font_with_weight(_display_font, 600)
	_body_font = _font_with_weight(_body_font, 550)

	_header_panel.add_theme_stylebox_override(
		"panel", _make_panel_style(_KRAFT_LIGHT_COLOR, _KRAFT_DARK_COLOR, 16, 8)
	)
	_play_panel.add_theme_stylebox_override(
		"panel", _make_panel_style(_KRAFT_COLOR, _KRAFT_DARK_COLOR, 16)
	)
	_footer_panel.add_theme_stylebox_override(
		"panel", _make_panel_style(_CREAM_COLOR, _PAPER_EDGE_COLOR, 16, 8)
	)
	_lesson_panel.add_theme_stylebox_override(
		"panel", _make_panel_style(_CREAM_COLOR, _PAPER_EDGE_COLOR, 16)
	)
	_placeholder_panel.add_theme_stylebox_override(
		"panel", _make_panel_style(_CREAM_COLOR, _PAPER_EDGE_COLOR, 12)
	)

	_style_button(_previous_button, _SECONDARY_COLOR, Color("#5A4B3D"), Color("#4E4135"))
	_style_button(_next_button, _NEXT_COLOR, Color("#439B56"), Color("#276B38"))
	_style_button(_hint_button, _SECONDARY_COLOR, Color("#5A4B3D"), Color("#4E4135"))
	_style_button(_run_button, _RUN_COLOR, Color("#E6533D"), Color("#B83224"))

	for label: Label in [
		_game_title,
		_floor_title,
		_concept_label,
		_objective_label,
		_floor_progress,
		_play_title,
		_placeholder_title,
		_status_label,
	]:
		label.add_theme_font_override("font", _body_font)
		label.add_theme_font_size_override("font_size", 14)
		label.add_theme_color_override("font_color", _INK_COLOR)

	_game_title.add_theme_font_override("font", _display_font)
	_game_title.add_theme_font_size_override("font_size", 20)
	_floor_title.add_theme_font_override("font", _display_font)
	_floor_title.add_theme_font_size_override("font_size", 20)
	_play_title.add_theme_font_override("font", _display_font)
	_play_title.add_theme_font_size_override("font_size", 20)
	_placeholder_title.add_theme_font_override("font", _display_font)
	_placeholder_title.add_theme_font_size_override("font_size", 20)
	_concept_label.add_theme_font_override("font", _body_bold_font)
	_concept_label.add_theme_font_size_override("font_size", 16)
	_floor_progress.add_theme_font_override("font", _body_bold_font)
	_floor_progress.add_theme_font_size_override("font_size", 15)
	_floor_progress.add_theme_color_override("font_color", _INK_COLOR)
	_placeholder_note.add_theme_font_override("font", _body_font)
	_placeholder_note.add_theme_color_override("font_color", _MUTED_TEXT_COLOR)
	_placeholder_note.add_theme_font_size_override("font_size", 14)
	_status_label.add_theme_font_override("font", _body_bold_font)
	_status_label.add_theme_font_size_override("font_size", 15)


func _font_with_weight(base_font: Font, weight: int) -> FontVariation:
	var variation := FontVariation.new()
	variation.base_font = base_font
	var weight_axis := TextServerManager.get_primary_interface().name_to_tag("wght")
	variation.variation_opentype = {weight_axis: weight}
	return variation


func _style_button(button: Button, background: Color, hover: Color, pressed: Color) -> void:
	button.add_theme_font_override("font", _body_bold_font)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", _CREAM_COLOR)
	button.add_theme_color_override("font_hover_color", _CREAM_COLOR)
	button.add_theme_color_override("font_pressed_color", _CREAM_COLOR)
	button.add_theme_color_override("font_disabled_color", _INK_COLOR)
	button.add_theme_stylebox_override(
		"normal", _make_panel_style(background, _KRAFT_DARK_COLOR, 9, 8)
	)
	button.add_theme_stylebox_override("hover", _make_panel_style(hover, _TAPE_COLOR, 9, 8))
	button.add_theme_stylebox_override("pressed", _make_panel_style(pressed, _TAPE_COLOR, 9, 8))
	button.add_theme_stylebox_override(
		"disabled", _make_panel_style(_KRAFT_LIGHT_COLOR, _PAPER_EDGE_COLOR, 9, 8)
	)
	var focus_style := StyleBoxFlat.new()
	focus_style.bg_color = Color(0, 0, 0, 0)
	focus_style.border_color = _TAPE_COLOR
	focus_style.set_border_width_all(3)
	focus_style.set_corner_radius_all(9)
	focus_style.set_content_margin_all(8)
	button.add_theme_stylebox_override("focus", focus_style)


func _make_panel_style(
	background: Color, border: Color, radius: int, content_margin: float = 12.0
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(content_margin)
	style.shadow_color = Color(0.102, 0.071, 0.043, 0.24)
	style.shadow_size = 3
	style.shadow_offset = Vector2(0, 3)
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
