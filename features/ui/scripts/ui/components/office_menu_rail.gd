class_name OfficeMenuRail
extends Panel

## The menu column on the left of the title screen: the taped cardboard sign, the menu
## buttons and the version footer. The buttons grow to fill the space between the two section
## gaps (rail_layout), so there is no empty band and nothing pinned to the bottom.

signal action_selected(action: StringName)
signal click_requested
## A rail button took focus.
signal action_focused(action: StringName)

const CONTINUE_ACTION := &"continue"
const NEW_GAME_ACTION := &"play"
## Between the subtitle and the buttons, and between the buttons and the footer, at 720.
const SECTION_GAP := 24
const VERSION_TEXT_SIZE := 14
## On tall windows a gap grows by at most this much of its base size, so the buttons stay a
## group; section_bottom takes the rest.
const MAX_GAP_GROWTH := 0.6

var _fit_queued := false

@onready var _margin: MarginContainer = $Margin
@onready var _sign_holder: Control = %SignHolder
@onready var _sign: PanelContainer = %Sign
@onready var _branding: OfficeMenuBranding = %Branding
@onready var _section_gap_top: Control = %SectionGapTop
@onready var _actions: OfficeMenuActionList = %Actions
@onready var _section_gap_bottom: Control = %SectionGapBottom
@onready var _version: Label = %Version


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	# The branding text and the buttons (CONTINUE is always shown; it is primary only when
	# there is progress to resume) are nodes in office_menu_rail.tscn.
	_actions.set_primary_action(NEW_GAME_ACTION)
	_actions.action_selected.connect(_forward_action)
	_actions.click_requested.connect(_forward_click)
	_actions.action_focused.connect(_forward_focus)
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	_version.text = "v%s" % version if not version.is_empty() else ""
	OfficeUiStyle.style_text(_version, OfficeUiStyle.BODY_FONT, VERSION_TEXT_SIZE)
	_version.add_theme_color_override(&"font_color", OfficeUiStyle.CREAM)
	resized.connect(_fit_buttons)
	_sign.minimum_size_changed.connect(_queue_fit)
	_version.minimum_size_changed.connect(_queue_fit)
	_fit_buttons()


## The height rule (main_menu_rework.md, Rail buttons). budget is the rail height minus its
## padding, the sign, the footer and the gaps at their base sizes; group_counts holds the
## shown buttons in each group. Returns the secondary button height and four gap sizes:
## section_top, button_gap (used between every pair of buttons in a group, so twice on the
## standard rail), group_gap and section_bottom. Space the buttons can't use (they stop
## at MAX_SECONDARY_HEIGHT) goes to the gaps in proportion to their base sizes, each rounded
## down, with the remainder on section_bottom so the footer stays on the bottom padding.
static func rail_layout(budget: float, group_counts: Array[int]) -> Dictionary:
	var count := group_counts[0] + group_counts[1]
	var bases := _base_gaps(group_counts)
	var secondary := OfficeMenuActionList.secondary_height_for(budget, count)
	var used := secondary * count + (OfficeMenuActionList.PRIMARY_EXTRA if count > 0 else 0.0)
	var leftover := maxi(0, floori(budget - used))
	var weight := 0
	for gap_name: StringName in bases:
		weight += int(bases[gap_name]) * _gap_count(gap_name, group_counts)
	var layout := {&"secondary": secondary}
	var spent := 0
	for gap_name: StringName in bases:
		var base := int(bases[gap_name])
		var extra := floori(float(leftover * base) / weight) if weight > 0 else 0
		extra = mini(extra, roundi(base * MAX_GAP_GROWTH))
		layout[gap_name] = base + extra
		spent += extra * _gap_count(gap_name, group_counts)
	layout[&"section_bottom"] = int(layout[&"section_bottom"]) + leftover - spent
	return layout


## The base gap sizes that apply to these group counts; a gap with no buttons on either side
## counts as zero.
static func _base_gaps(group_counts: Array[int]) -> Dictionary:
	var both := group_counts[0] > 0 and group_counts[1] > 0
	return {
		&"section_top": SECTION_GAP,
		&"button_gap": OfficeMenuActionList.BASE_BUTTON_GAP,
		&"group_gap": OfficeMenuActionList.BASE_GROUP_GAP if both else 0,
		&"section_bottom": SECTION_GAP,
	}


## How many times a gap appears on the rail: once, except the button gap, which sits between
## each pair of buttons in a group.
static func _gap_count(gap_name: StringName, group_counts: Array[int]) -> int:
	if gap_name == &"button_gap":
		return maxi(0, group_counts[0] - 1) + maxi(0, group_counts[1] - 1)
	return 1


## Makes CONTINUE the one primary button when there is progress, otherwise NEW GAME.
## CONTINUE stays shown and enabled; the menu explains when nothing can be resumed.
## floor_number is the floor it leads to, shown on the button; 0 shows none.
func set_continue_available(available: bool, floor_number: int = 0) -> void:
	_actions.set_primary_action(CONTINUE_ACTION if available else NEW_GAME_ACTION)
	var button := _actions.button_for(CONTINUE_ACTION)
	var has_floor := available and floor_number > 0
	button.trailing_text = "FL %02d" % floor_number if has_floor else ""
	button.accessibility_name = "Continue, floor %d" % floor_number if has_floor else ""


func set_primary_action(action: StringName) -> void:
	_actions.set_primary_action(action)


func set_action_visible(action: StringName, shown: bool) -> void:
	_actions.set_action_visible(action, shown)
	_fit_buttons()


## Focuses the primary button (CONTINUE with progress, otherwise NEW GAME).
func focus_first_action() -> void:
	_actions.focus_first_action()


func focus_action(action: StringName) -> bool:
	return _actions.focus_action(action)


func focused_action() -> StringName:
	return _actions.focused_action()


## The shown button for action, or null if it is hidden or doesn't exist.
func shown_button(action: StringName) -> OfficePaperButton:
	var button := _actions.button_for(action)
	return button if button != null and button.visible else null


func primary_button() -> OfficePaperButton:
	return _actions.primary_button()


func visible_buttons() -> Array[OfficePaperButton]:
	return _actions.visible_buttons()


## See OfficeMenuActionList.set_outer_links.
func set_outer_links(right: Control, next: Control, previous: Control) -> void:
	_actions.set_outer_links(right, next, previous)


## While false no rail button can take focus, which keeps focus inside an open memo.
func set_actions_focusable(enabled: bool) -> void:
	_actions.set_focusable(enabled)


func set_large_text(enabled: bool) -> void:
	_branding.set_large_text(enabled)
	_actions.set_large_text(enabled)
	OfficeUiStyle.apply_large_text(_version, enabled)
	_fit_buttons()


## Applies the height rule for the rail's current height.
func _fit_buttons() -> void:
	_fit_queued = false
	_fit_sign()
	var counts := _actions.shown_counts()
	var bases := _base_gaps(counts)
	var base_total := 0
	for gap_name: StringName in bases:
		base_total += int(bases[gap_name]) * _gap_count(gap_name, counts)
	var padding := (
		_margin.get_theme_constant(&"margin_top") + _margin.get_theme_constant(&"margin_bottom")
	)
	var budget := (
		size.y
		- padding
		- _sign_holder.custom_minimum_size.y
		- _version.get_combined_minimum_size().y
		- base_total
	)
	var layout := rail_layout(budget, counts)
	_section_gap_top.custom_minimum_size.y = int(layout[&"section_top"])
	_section_gap_bottom.custom_minimum_size.y = int(layout[&"section_bottom"])
	_actions.apply_layout(
		float(layout[&"secondary"]), int(layout[&"button_gap"]), int(layout[&"group_gap"])
	)


## The sign is tilted, and containers reset rotation, so it sits in a plain holder.
func _fit_sign() -> void:
	_sign.size = Vector2(_sign_holder.size.x, 0.0)
	_sign.pivot_offset = _sign.size * 0.5
	_sign_holder.custom_minimum_size.y = _sign.get_combined_minimum_size().y


## Text sizes settle a step after a large-text change; fit again once they have.
func _queue_fit() -> void:
	if not _fit_queued:
		_fit_queued = true
		_fit_buttons.call_deferred()


func _forward_action(action: StringName) -> void:
	action_selected.emit(action)


func _forward_click() -> void:
	click_requested.emit()


func _forward_focus(action: StringName) -> void:
	action_focused.emit(action)
