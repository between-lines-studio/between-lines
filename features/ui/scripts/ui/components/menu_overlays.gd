class_name MenuOverlays
extends Node

## Opens the main menu's panels and memos one at a time, keeps focus off the menu behind them
## and gives it back when they close.

signal click_requested

## Panels hang this far below the tray and never reach left of the rail plus the clearance.
const PANEL_GAP := 6.0
const PANEL_RAIL_CLEARANCE := 16.0

@export var menu: Control
@export var menu_rail: OfficeMenuRail
@export var top_bar: OfficeMenuTopBar
@export var status_note: OfficeStatusNote
@export var profile_drop_down: OfficeProfileDropDown
@export var notices_panel: OfficeNoticesPanel
@export var exit_memo: OfficeConfirmMemo
@export var profile_file: OfficeProfileFile
@export var settings_memo: OfficeSettingsMemo

var _exit_return_focus: Control
## False while one panel closes so another panel or a memo can open in its place.
var _panel_returns_focus := true


func _ready() -> void:
	for overlay: Control in [
		profile_drop_down, notices_panel, exit_memo, profile_file, settings_memo
	]:
		overlay.connect(&"click_requested", click_requested.emit)
	for panel: OfficeDropPanel in [profile_drop_down, notices_panel]:
		panel.closed.connect(_on_panel_closed.bind(panel))
	top_bar.settings_requested.connect(open_settings)
	settings_memo.closed.connect(_on_settings_closed)
	settings_memo.set_control_rows(OfficeControlHints.settings_rows())
	exit_memo.cancelled.connect(_on_exit_cancelled)


func is_any_open() -> bool:
	return (
		exit_memo.is_open()
		or profile_file.is_open()
		or settings_memo.is_open()
		or profile_drop_down.is_open()
		or notices_panel.is_open()
	)


func open_panel(panel: OfficeDropPanel) -> void:
	prepare_memo()
	anchor_panels()
	panel.open()


func close_panels() -> void:
	_panel_returns_focus = false
	profile_drop_down.close()
	notices_panel.close()
	_panel_returns_focus = true


## Clears the way for a panel or memo.
func prepare_memo() -> void:
	status_note.hide_note()
	close_panels()
	_set_menu_interactive(false)


func open_settings() -> void:
	if settings_memo.is_open():
		return
	prepare_memo()
	settings_memo.open()


func open_exit_memo() -> void:
	if exit_memo.is_open():
		return
	_exit_return_focus = get_viewport().gui_get_focus_owner()
	prepare_memo()
	exit_memo.open()


func return_focus_to(top_bar_item: StringName) -> void:
	_set_menu_interactive(true)
	focus_top_bar(top_bar_item)


## Falls back to the primary rail button when the item can't take focus.
func focus_top_bar(item: StringName) -> void:
	if not top_bar.focus_item(item):
		menu_rail.focus_first_action()


## Beside the focused control, or the primary rail button when nothing on the menu has focus.
func show_status(message: String) -> void:
	var anchor := get_viewport().gui_get_focus_owner()
	if anchor == null or not menu.is_ancestor_of(anchor) or is_any_open():
		anchor = menu_rail.primary_button()
	status_note.set_status(message, anchor)


func anchor_panels() -> void:
	var top := top_bar.tray_rect().end.y + PANEL_GAP
	var min_left := menu_rail.get_rect().end.x + PANEL_RAIL_CLEARANCE
	var chip := top_bar.item_rect(OfficeMenuTopBar.PROFILE_ITEM)
	var bell := top_bar.item_rect(OfficeMenuTopBar.NOTICES_ITEM)
	status_note.beside_left = min_left
	status_note.under_top = top
	profile_drop_down.anchor_under(chip.end.x, top, min_left)
	notices_panel.anchor_under(bell.end.x, top, min_left)


func set_reduced_motion(enabled: bool) -> void:
	status_note.set_reduced_motion(enabled)
	exit_memo.set_reduced_motion(enabled)
	profile_file.set_reduced_motion(enabled)
	settings_memo.set_reduced_motion(enabled)
	profile_drop_down.set_reduced_motion(enabled)
	notices_panel.set_reduced_motion(enabled)


func set_large_text(enabled: bool) -> void:
	exit_memo.set_large_text(enabled)
	profile_file.set_large_text(enabled)
	settings_memo.set_large_text(enabled)
	profile_drop_down.set_large_text(enabled)
	notices_panel.set_large_text(enabled)
	status_note.set_large_text(enabled)
	# The bar's width settles after layout; the panels follow it.
	anchor_panels.call_deferred()


func _set_menu_interactive(enabled: bool) -> void:
	menu_rail.set_actions_focusable(enabled)
	top_bar.set_focusable(enabled)
	top_bar.set_pill_suppressed(not enabled)


func _on_panel_closed(panel: OfficeDropPanel) -> void:
	if panel == profile_drop_down:
		top_bar.set_profile_open(false)
	if is_any_open():
		return
	_set_menu_interactive(true)
	if _panel_returns_focus:
		focus_top_bar(
			(
				OfficeMenuTopBar.PROFILE_ITEM
				if panel == profile_drop_down
				else OfficeMenuTopBar.NOTICES_ITEM
			)
		)


func _on_settings_closed() -> void:
	return_focus_to(OfficeMenuTopBar.SETTINGS_ITEM)


func _on_exit_cancelled() -> void:
	_set_menu_interactive(true)
	var target := _exit_return_focus
	_exit_return_focus = null
	if (
		is_instance_valid(target)
		and target.is_visible_in_tree()
		and target.focus_mode == Control.FOCUS_ALL
	):
		target.grab_focus()
	else:
		menu_rail.focus_first_action()
