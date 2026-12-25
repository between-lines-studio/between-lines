extends Control

## The title screen: the menu rail on the left, the top bar on the right and the illustrated
## office with its staff between them. It turns rail actions into placeholder messages or
## the exit memo, opens the profile drop-down, the notices panel, the personnel file and the
## settings memo, keeps focus moving between the rail and the bar, follows the player's
## motion and text-size settings, and passes profile choices to ProfileSession. It never
## decides game state.

const RAIL_WIDTH := 380.0
## The office art's own size; it covers the stage at this aspect ratio.
const BACKDROP_SIZE := Vector2(920.0, 720.0)
## Where the coffee mug's steam rises, in the office art's pixels.
const STEAM_ORIGIN := Vector2(356.0, 434.0)
## Stick pushes past this count as joypad use; smaller ones are drift.
const AXIS_THRESHOLD := 0.5
## Drop-down panels hang this far below the tray and never reach left of the rail plus this.
const PANEL_GAP := 6.0
const PANEL_RAIL_CLEARANCE := 16.0
const CONTINUE_ACTION := OfficeMenuRail.CONTINUE_ACTION
const PLAY_ACTION := &"play"
const EXIT_ACTION := &"exit"
const NEW_GAME_ACTION := OfficeMenuRail.NEW_GAME_ACTION
const LEVEL_MAP_SCENE := "res://features/ui/scenes/ui/menus/level_map.tscn"
const MENU_MESSAGES: Dictionary[StringName, String] = {
	&"how_to_play": "Read the evidence, rebuild the Work Queue, and watch Pip run it.",
}
## The fade to dark when leaving the menu for another scene.
const LEAVE_FADE_SECONDS := 0.35
const LEAVE_FADE_Z_INDEX := 10
const LEAVE_FADE_COLOR := Color(0.07, 0.06, 0.05)
const SWITCH_FAILED_TEXT := "That profile file couldn't be opened."
## Shown when CONTINUE is pressed with no unfinished floor to resume.
const NOTHING_TO_CONTINUE_TEXT := "Nothing to resume yet. Choose NEW GAME to start a floor."
## Shown when LevelProgress refuses CONTINUE's floor, or its scene can't load.
const CONTINUE_LOCKED_TEXT := "That floor is locked. Choose NEW GAME to pick a floor."
const FLOOR_LOAD_FAILED_TEXT := "That floor's files are missing. Choose NEW GAME to pick another."
## ERR_UNAVAILABLE: the floor needs interpreter features the game lacks (floors 26-30).
const CONTINUE_NOT_READY_TEXT := OfficeFloorCard.NOT_READY_NOTE

## Set by a screen that returns here (the floor directory sets NEW GAME): the rail action to
## focus when the menu opens. Cleared once used.
static var focus_on_open: StringName = &""

## True after NEW GAME opened the personnel file because nobody was clocked in: a successful
## clock-in continues to the floor directory.
var _map_after_clock_in := false
## True once a scene change has been requested, so a second press does nothing.
var _leaving := false
## The rail button that last had focus; Left and Down from the top bar lead back to it.
var _last_rail_action: StringName = &""
## The control that had focus when the exit memo opened; focus returns there.
var _memo_return_focus: Control
## False while one panel closes so another panel or a memo can open in its place.
var _panel_returns_focus := true
var _settings: Node
var _profile_session: Node
## True when the active profile has an unfinished floor; CONTINUE then resumes it.
var _can_continue := false

@onready var _menu_rail: OfficeMenuRail = $MenuRail
@onready var _top_bar: OfficeMenuTopBar = $TopBar
@onready var _profile_drop_down: OfficeProfileDropDown = $ProfileDropDown
@onready var _notices_panel: OfficeNoticesPanel = $NoticesPanel
@onready var _office_dressing: TextureRect = $OfficeDressing
@onready var _coffee_steam: MenuCoffeeSteam = $CoffeeSteam
@onready var _manager_stage: MenuManagerStage = $ManagerStage
@onready var _exit_memo: OfficeConfirmMemo = $ExitMemo
@onready var _profile_file: OfficeProfileFile = $ProfileFile
@onready var _settings_memo: OfficeSettingsMemo = $SettingsMemo
@onready var _status_note: OfficeStatusNote = $StatusNote


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	resized.connect(_layout_stage)
	resized.connect(_anchor_panels)
	_play_menu_music()
	_menu_rail.action_selected.connect(_activate_menu_action)
	_menu_rail.click_requested.connect(_play_button_click)
	_menu_rail.action_focused.connect(_on_rail_focused)
	_top_bar.click_requested.connect(_play_button_click)
	_top_bar.profile_requested.connect(_on_profile_requested)
	_top_bar.notices_requested.connect(_on_notices_requested)
	_top_bar.settings_requested.connect(_open_settings)
	for panel: OfficeDropPanel in [_profile_drop_down, _notices_panel]:
		panel.click_requested.connect(_play_button_click)
		panel.closed.connect(_on_panel_closed.bind(panel))
	_profile_drop_down.switch_requested.connect(_switch_profile)
	_profile_drop_down.view_file_requested.connect(_open_profile_file)
	_profile_drop_down.new_profile_requested.connect(_open_new_profile)
	_exit_memo.click_requested.connect(_play_button_click)
	_exit_memo.cancelled.connect(_close_exit_memo)
	_exit_memo.confirmed.connect(_clock_out)
	_profile_file.click_requested.connect(_play_button_click)
	_profile_file.closed.connect(_on_profile_file_closed)
	_profile_file.switch_requested.connect(_switch_profile)
	_profile_file.code_submitted.connect(_on_code_submitted)
	_profile_file.create_requested.connect(_create_profile)
	_profile_file.open_folder_requested.connect(_open_profiles_folder)
	_settings_memo.click_requested.connect(_play_button_click)
	_settings_memo.closed.connect(_on_settings_closed)
	_settings_memo.set_control_rows(settings_control_rows())
	_follow_user_settings()
	_follow_profile_session()
	_layout_stage()
	_link_focus()
	_menu_rail.focus_first_action()
	if not focus_on_open.is_empty():
		_menu_rail.focus_action(focus_on_open)
		focus_on_open = &""


func _input(event: InputEvent) -> void:
	# Focus rings show after keyboard or controller navigation and hide after mouse use.
	OfficeUiStyle.track_focus_ring(event, get_tree())
	var device := input_device_of(event)
	if device != OfficeControlHints.InputDevice.NONE:
		OfficeControlHints.last_device = device
		_settings_memo.set_input_device(device)


func _unhandled_input(event: InputEvent) -> void:
	# Open panels and memos handle Esc and B themselves.
	if _is_overlay_open():
		return
	if event.is_action_pressed(&"ui_cancel", false, true):
		get_viewport().set_input_as_handled()
		_play_button_click()
		_open_exit_memo()


## Which kind of device event shows the player is using. Joypad counts only for a button
## press or a stick push past AXIS_THRESHOLD; keyboard and mouse for a key or button press
## or any mouse motion. Everything else is NONE.
static func input_device_of(event: InputEvent) -> OfficeControlHints.InputDevice:
	if event is InputEventJoypadButton:
		return (
			OfficeControlHints.InputDevice.JOYPAD
			if event.is_pressed()
			else OfficeControlHints.InputDevice.NONE
		)
	if event is InputEventJoypadMotion:
		var push := absf((event as InputEventJoypadMotion).axis_value)
		return (
			OfficeControlHints.InputDevice.JOYPAD
			if push > AXIS_THRESHOLD
			else OfficeControlHints.InputDevice.NONE
		)
	if event is InputEventMouseMotion:
		return OfficeControlHints.InputDevice.KEYBOARD_MOUSE
	if event is InputEventKey or event is InputEventMouseButton:
		return (
			OfficeControlHints.InputDevice.KEYBOARD_MOUSE
			if event.is_pressed()
			else OfficeControlHints.InputDevice.NONE
		)
	return OfficeControlHints.InputDevice.NONE


## The settings memo's CONTROLS rows for the main menu (settings.md, Copy).
static func settings_control_rows() -> Array[Dictionary]:
	var rows := OfficeControlHints.menu_rows()
	var labels := ["Move and adjust", "Select", "Back", "Walk the office"]
	for index: int in rows.size():
		rows[index]["label"] = labels[index]
	return rows


## The chip's caption: "E01 · PYTHON", or CLOCK IN with nobody clocked in.
static func chip_caption(profile: PlayerProfile) -> String:
	return "CLOCK IN" if profile == null else OfficeProfileDropDown.profile_caption(profile)


static func chip_mode(profile: PlayerProfile, profile_count: int) -> OfficeProfileChip.Mode:
	if profile != null:
		return OfficeProfileChip.Mode.CLOCKED_IN
	if profile_count > 0:
		return OfficeProfileChip.Mode.CLOCK_IN
	return OfficeProfileChip.Mode.FIRST_PROFILE


## The chip's tooltip and accessible name.
static func chip_accessible_name(profile: PlayerProfile) -> String:
	if profile == null:
		return "Clock in: pick or make a profile."
	return (
		"Profile: %s, %s. Open the profile list."
		% [profile.display_code(), profile.language_name()]
	)


## The chip's accessible description; it stands in for the drop-down's on-shift card.
static func chip_description(profile: PlayerProfile) -> String:
	if profile == null:
		return "Nobody is clocked in."
	return (
		"On shift: %s, %s. %s."
		% [
			profile.display_code(),
			profile.language_name(),
			OfficeProfileDropDown.record_line(profile),
		]
	)


## Called when the settings memo hands control back: the gear has focus again, or the
## primary rail button if the gear can't take it.
func return_from_settings() -> void:
	if not _top_bar.focus_item(OfficeMenuTopBar.SETTINGS_ITEM):
		_menu_rail.focus_first_action()


func _activate_menu_action(action: StringName) -> void:
	match action:
		EXIT_ACTION:
			_open_exit_memo()
		NEW_GAME_ACTION:
			_open_floor_directory()
		CONTINUE_ACTION:
			_continue_floor()
		_:
			if MENU_MESSAGES.has(action):
				_show_status(MENU_MESSAGES[action])


## NEW GAME opens the floor directory. With nobody clocked in it opens the personnel file
## first, and a successful clock-in continues to the directory (level_map.md, Purpose).
func _open_floor_directory() -> void:
	if _profile_session != null and _profile_session.active_profile() == null:
		_map_after_clock_in = true
		_open_profile_file()
		return
	_open_level_map()


## CONTINUE goes straight into the next-up floor through LevelProgress (via FloorEntry). With
## every floor approved there is nothing next, so it opens the floor directory instead.
func _continue_floor() -> void:
	var profile: PlayerProfile = null
	if _profile_session != null:
		profile = _profile_session.active_profile()
	if profile == null:
		_show_status(NOTHING_TO_CONTINUE_TEXT)
		return
	var next_floor := LevelProgress.next_floor(profile)
	if next_floor == 0:
		_open_level_map()
		return
	if _leaving:
		return
	_status_note.hide_note()
	_leaving = true
	await _fade_out()
	var result := FloorEntry.enter(get_tree(), profile, next_floor)
	if result == OK:
		return
	_cancel_leave()
	if result == ERR_UNAUTHORIZED:
		_show_status(CONTINUE_LOCKED_TEXT)
	elif result == ERR_UNAVAILABLE:
		_show_status(CONTINUE_NOT_READY_TEXT)
	else:
		_show_status(FLOOR_LOAD_FAILED_TEXT)


## The floor directory, opened from here: it plays its lift intro once per session.
func _open_level_map() -> void:
	if not _leaving:
		LevelMap.open_reason = LevelMap.OpenReason.MAIN_MENU
	_change_scene(LEVEL_MAP_SCENE)


func _change_scene(scene_path: String) -> void:
	if _leaving:
		return
	_status_note.hide_note()
	_leaving = true
	await _fade_out()
	if get_tree().change_scene_to_file(scene_path) != OK:
		_cancel_leave()


## Fades the whole menu to dark and blocks input meanwhile, so leaving reads as one smooth
## step. Reduced motion skips the fade (the scene still changes).
func _fade_out() -> void:
	if _settings != null and _settings.get(&"reduce_motion"):
		return
	var cover := ColorRect.new()
	cover.name = "LeaveFade"
	cover.color = LEAVE_FADE_COLOR
	cover.modulate.a = 0.0
	# The menu's panels use z_index up to 4; the cover must sit above them all.
	cover.z_index = LEAVE_FADE_Z_INDEX
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cover)
	var fade := create_tween()
	fade.tween_property(cover, "modulate:a", 1.0, LEAVE_FADE_SECONDS).set_trans(Tween.TRANS_SINE)
	await fade.finished


## The scene change failed after the fade: take the cover off and let the menu work again.
func _cancel_leave() -> void:
	_leaving = false
	var cover := get_node_or_null("LeaveFade")
	if cover != null:
		cover.queue_free()


## Shows message on the status note beside the control that has focus after the action, or
## beside the primary rail button when nothing on the menu has focus.
func _show_status(message: String) -> void:
	var anchor := get_viewport().gui_get_focus_owner()
	if anchor == null or not is_ancestor_of(anchor) or _is_overlay_open():
		anchor = _menu_rail.primary_button()
	_status_note.set_status(message, anchor)


func _is_overlay_open() -> bool:
	return (
		_exit_memo.is_open()
		or _profile_file.is_open()
		or _settings_memo.is_open()
		or _profile_drop_down.is_open()
		or _notices_panel.is_open()
	)


## While false nothing on the rail or the bar takes focus, the label pill hides and the
## manager stops walking: a panel or memo has the player's attention.
func _set_menu_interactive(enabled: bool) -> void:
	_menu_rail.set_actions_focusable(enabled)
	_top_bar.set_focusable(enabled)
	_top_bar.set_pill_suppressed(not enabled)
	_manager_stage.set_player_input_enabled(enabled)


## Before a memo opens: the status note hides (one UI animation at a time), any panel closes
## without taking focus back and the menu behind stops taking focus.
func _prepare_memo() -> void:
	_status_note.hide_note()
	_close_panels(false)
	_set_menu_interactive(false)


func _close_panels(return_focus: bool) -> void:
	_panel_returns_focus = return_focus
	_profile_drop_down.close()
	_notices_panel.close()
	_panel_returns_focus = true


func _open_panel(panel: OfficeDropPanel) -> void:
	_status_note.hide_note()
	_close_panels(false)
	_set_menu_interactive(false)
	_anchor_panels()
	panel.open()


func _on_panel_closed(panel: OfficeDropPanel) -> void:
	if panel == _profile_drop_down:
		_top_bar.set_profile_open(false)
	if _is_overlay_open():
		return
	_set_menu_interactive(true)
	if not _panel_returns_focus:
		return
	var trigger := (
		OfficeMenuTopBar.PROFILE_ITEM
		if panel == _profile_drop_down
		else OfficeMenuTopBar.NOTICES_ITEM
	)
	if not _top_bar.focus_item(trigger):
		_menu_rail.focus_first_action()


func _on_profile_requested() -> void:
	if _profile_session == null:
		return
	if _profile_drop_down.is_open():
		_profile_drop_down.close()
		return
	var profiles: Array[PlayerProfile] = _profile_session.profiles()
	var active: PlayerProfile = _profile_session.active_profile()
	if active == null and profiles.is_empty():
		# Nobody to pick: the personnel file opens straight on code entry.
		_open_profile_file()
		return
	_profile_drop_down.set_profiles(active, profiles)
	_top_bar.set_profile_open(true)
	_open_panel(_profile_drop_down)


func _on_notices_requested() -> void:
	if _notices_panel.is_open():
		_notices_panel.close()
		return
	var entries: Array[Dictionary] = []
	if _profile_session != null:
		for notice: ProfileNotice in _profile_session.notices():
			entries.append(OfficeNoticesPanel.entry_for(notice))
	_notices_panel.set_entries(entries)
	_open_panel(_notices_panel)
	# The NEW tags keep the state from the moment of opening; the badge hides at once.
	if _profile_session != null:
		_profile_session.mark_notices_read()


func _open_settings() -> void:
	if _settings_memo.is_open():
		return
	_prepare_memo()
	_settings_memo.open()


func _on_settings_closed() -> void:
	_set_menu_interactive(true)
	return_from_settings()


func _open_exit_memo() -> void:
	if _exit_memo.is_open():
		return
	_memo_return_focus = get_viewport().gui_get_focus_owner()
	_prepare_memo()
	_exit_memo.open()


func _close_exit_memo() -> void:
	_set_menu_interactive(true)
	var target := _memo_return_focus
	_memo_return_focus = null
	if (
		is_instance_valid(target)
		and target.is_visible_in_tree()
		and target.focus_mode == Control.FOCUS_ALL
	):
		target.grab_focus()
	else:
		_menu_rail.focus_first_action()


func _clock_out() -> void:
	get_tree().quit()


func _open_profile_file() -> void:
	if _profile_session == null or _profile_file.is_open():
		return
	_prepare_memo()
	_profile_file.open_for(_profile_session.active_profile(), _profile_session.profiles())


func _open_new_profile() -> void:
	if _profile_session == null or _profile_file.is_open():
		return
	_prepare_memo()
	_profile_file.open_for_new_profile(
		_profile_session.active_profile(), _profile_session.profiles()
	)


func _on_profile_file_closed() -> void:
	if _map_after_clock_in:
		_map_after_clock_in = false
		if _profile_session.active_profile() != null:
			# Clocked in from NEW GAME: carry on to the floor directory once the file is shut.
			_open_level_map.call_deferred()
	_set_menu_interactive(true)
	if not _top_bar.focus_item(OfficeMenuTopBar.PROFILE_ITEM):
		_menu_rail.focus_first_action()


## From the drop-down or the personnel file. Either closes, focus lands on the chip, and the
## status note under it says who clocked in or that it failed.
func _switch_profile(profile_id: String) -> void:
	var switched: bool = _profile_session.switch_to(profile_id)
	_close_panels(false)
	_profile_file.close()
	if not _top_bar.focus_item(OfficeMenuTopBar.PROFILE_ITEM):
		_menu_rail.focus_first_action()
	if switched:
		_announce_clock_in()
	else:
		_show_status(SWITCH_FAILED_TEXT)


## An existing code clocks straight in; a new one is confirmed first, to catch typos. The
## no-code profile has nothing to mistype, so it goes straight to the language choice.
func _on_code_submitted(participant_code: String) -> void:
	var profile_id := PlayerProfile.id_for_code(participant_code)
	if _profile_session.has_profile(profile_id):
		_switch_profile(profile_id)
	elif participant_code.is_empty():
		_profile_file.choose_language(participant_code)
	else:
		_profile_file.confirm_new_code(participant_code)


func _create_profile(participant_code: String, language: PlayerProfile.Language) -> void:
	if _profile_session.create_profile(participant_code, language) == null:
		_profile_file.show_code_problem("That profile couldn't be saved. Try again.")
		return
	_profile_file.close()
	_announce_clock_in()


func _open_profiles_folder() -> void:
	_profile_session.open_profiles_folder()


func _announce_clock_in() -> void:
	var profile: PlayerProfile = _profile_session.active_profile()
	_show_status("Clocked in as %s." % profile.display_code())


func _follow_profile_session() -> void:
	# Previews and tests may run without the autoload; the bar then holds the bell and gear.
	_profile_session = get_node_or_null(^"/root/ProfileSession")
	if _profile_session == null:
		_top_bar.set_profile_available(false)
		_can_continue = false
		_menu_rail.set_continue_available(false)
		_top_bar.set_unread_count(0)
		return
	if _profile_session.has_signal(&"active_profile_changed"):
		_profile_session.connect(&"active_profile_changed", _refresh_profile)
	if _profile_session.has_signal(&"notices_changed"):
		_profile_session.connect(&"notices_changed", _refresh_notices)
	_refresh_profile()
	_refresh_notices()


func _refresh_profile() -> void:
	var profile: PlayerProfile = _profile_session.active_profile()
	var profiles: Array[PlayerProfile] = _profile_session.profiles()
	_top_bar.set_profile(chip_caption(profile), chip_mode(profile, profiles.size()))
	_top_bar.set_profile_accessibility(chip_accessible_name(profile), chip_description(profile))
	_can_continue = false
	if _profile_session.has_method(&"can_continue"):
		_can_continue = _profile_session.can_continue()
	_menu_rail.set_continue_available(_can_continue)
	_link_focus()
	_anchor_panels.call_deferred()


func _refresh_notices() -> void:
	var count := 0
	if _profile_session.has_method(&"unread_notice_count"):
		count = _profile_session.unread_notice_count()
	_top_bar.set_unread_count(count)


## Links the rail and the bar: Right and Tab past the last rail button reach the bar's first
## item; Left from the chip, Down from any item and Tab past the gear come back.
func _link_focus() -> void:
	var rail_buttons := _menu_rail.visible_buttons()
	if rail_buttons.is_empty():
		return
	var first_item := _top_bar.first_item()
	var gear := _top_bar.item(OfficeMenuTopBar.SETTINGS_ITEM)
	_menu_rail.set_outer_links(first_item, first_item, gear)
	_top_bar.set_rail_links(_rail_return_target(), rail_buttons[0], rail_buttons[-1])


## The rail button that last had focus, or the primary one if it is hidden or none had.
func _rail_return_target() -> OfficePaperButton:
	var button := _menu_rail.shown_button(_last_rail_action)
	return button if button != null else _menu_rail.primary_button()


func _on_rail_focused(action: StringName) -> void:
	_last_rail_action = action
	_link_focus()


## Hangs each panel PANEL_GAP under the tray, right-aligned with its trigger.
func _anchor_panels() -> void:
	var tray := _top_bar.tray_rect()
	var top := tray.end.y + PANEL_GAP
	var min_left := RAIL_WIDTH + PANEL_RAIL_CLEARANCE
	var chip := _top_bar.item_rect(OfficeMenuTopBar.PROFILE_ITEM)
	var bell := _top_bar.item_rect(OfficeMenuTopBar.NOTICES_ITEM)
	_status_note.beside_left = min_left
	_status_note.under_top = top
	_profile_drop_down.anchor_under(chip.end.x, top, min_left)
	_notices_panel.anchor_under(bell.end.x, top, min_left)


func _follow_user_settings() -> void:
	# Previews and tests may run without the autoload; the menu then uses its defaults.
	_settings = get_node_or_null(^"/root/UserSettings")
	if _settings == null:
		return
	_settings.connect(&"setting_changed", _on_setting_changed)
	_apply_reduce_motion()
	_apply_large_text()


func _on_setting_changed(key: StringName) -> void:
	match key:
		&"reduce_motion":
			_apply_reduce_motion()
		&"large_text":
			_apply_large_text()


func _apply_reduce_motion() -> void:
	var enabled: bool = _settings.get(&"reduce_motion")
	_coffee_steam.set_reduced_motion(enabled)
	_status_note.set_reduced_motion(enabled)
	_exit_memo.set_reduced_motion(enabled)
	_profile_file.set_reduced_motion(enabled)
	_settings_memo.set_reduced_motion(enabled)
	_profile_drop_down.set_reduced_motion(enabled)
	_notices_panel.set_reduced_motion(enabled)


func _apply_large_text() -> void:
	var enabled: bool = _settings.get(&"large_text")
	_menu_rail.set_large_text(enabled)
	_top_bar.set_large_text(enabled)
	_exit_memo.set_large_text(enabled)
	_profile_file.set_large_text(enabled)
	_settings_memo.set_large_text(enabled)
	_profile_drop_down.set_large_text(enabled)
	_notices_panel.set_large_text(enabled)
	_status_note.set_large_text(enabled)
	# The bar's width settles after layout; the panels follow it.
	_anchor_panels.call_deferred()


## The office art covers the stage without stretching: scaled to fill it, centred across
## and aligned to the bottom so the floor stays in view on wide screens. The staff stand on
## the art's floor, so their stage spans the art's height and the visible width.
func _layout_stage() -> void:
	var stage_width := maxf(size.x - RAIL_WIDTH, 1.0)
	var art_scale := maxf(stage_width / BACKDROP_SIZE.x, size.y / BACKDROP_SIZE.y)
	var art_size := BACKDROP_SIZE * art_scale
	var art_position := Vector2(RAIL_WIDTH + (stage_width - art_size.x) * 0.5, size.y - art_size.y)
	_office_dressing.position = art_position
	_office_dressing.size = art_size
	_manager_stage.position = Vector2(RAIL_WIDTH, art_position.y)
	_manager_stage.size = Vector2(stage_width, art_size.y)
	_coffee_steam.scale = Vector2.ONE * art_scale
	_coffee_steam.position = art_position + STEAM_ORIGIN * art_scale


func _play_menu_music() -> void:
	var music_stream := $MenuMusic.stream as AudioStreamWAV
	if music_stream != null:
		# The import leaves loop_end at 0, and a forward loop that ends at frame 0 stops
		# playback at once, so loop the whole track.
		music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		music_stream.loop_begin = 0
		music_stream.loop_end = roundi(music_stream.get_length() * music_stream.mix_rate)
	$MenuMusic.play()


func _play_button_click() -> void:
	$ButtonClickSfx.stop()
	$ButtonClickSfx.play()
