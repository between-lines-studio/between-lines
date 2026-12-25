class_name MenuProfileFlow
extends Node

## Clocking in, switching and making profiles, and the notices, through ProfileSession.

signal profile_changed
## Someone clocked in after NEW GAME asked them to.
signal level_map_requested

const SWITCH_FAILED_TEXT := "That profile file couldn't be opened."
const SAVE_FAILED_TEXT := "That profile couldn't be saved. Try again."

@export var overlays: MenuOverlays
@export var menu_rail: OfficeMenuRail
@export var top_bar: OfficeMenuTopBar
@export var profile_card: OfficeProfileCard
@export var profile_drop_down: OfficeProfileDropDown
@export var profile_file: OfficeProfileFile
@export var notices_panel: OfficeNoticesPanel

var _session: Node
var _map_after_clock_in := false


func _ready() -> void:
	top_bar.profile_requested.connect(_on_profile_requested)
	top_bar.notices_requested.connect(_on_notices_requested)
	profile_drop_down.switch_requested.connect(_switch_profile)
	profile_drop_down.view_file_requested.connect(_open_profile_file)
	profile_drop_down.new_profile_requested.connect(_open_new_profile)
	profile_file.closed.connect(_on_profile_file_closed)
	profile_file.switch_requested.connect(_switch_profile)
	profile_file.code_submitted.connect(_on_code_submitted)
	profile_file.create_requested.connect(_create_profile)
	profile_file.open_folder_requested.connect(_open_profiles_folder)


## Call once the owner has connected to profile_changed.
func start() -> void:
	# Previews and tests may run without the autoload; the bar then holds the bell and gear.
	_session = get_node_or_null(^"/root/ProfileSession")
	if _session == null:
		top_bar.set_profile_available(false)
		menu_rail.set_continue_available(false)
		top_bar.set_unread_count(0)
		return
	_session.connect(&"active_profile_changed", _refresh_profile)
	_session.connect(&"notices_changed", _refresh_notices)
	_refresh_profile()
	_refresh_notices()


func active_profile() -> PlayerProfile:
	return null if _session == null else _session.active_profile()


## With nobody clocked in, the personnel file comes before the level map.
func request_level_map() -> void:
	if _session != null and active_profile() == null:
		_map_after_clock_in = true
		_open_profile_file()
		return
	level_map_requested.emit()


func _on_profile_requested() -> void:
	if _session == null:
		return
	if profile_drop_down.is_open():
		profile_drop_down.close()
		return
	var profiles: Array[PlayerProfile] = _session.profiles()
	if active_profile() == null and profiles.is_empty():
		_open_profile_file()
		return
	profile_drop_down.set_profiles(active_profile(), profiles)
	top_bar.set_profile_open(true)
	overlays.open_panel(profile_drop_down)


func _on_notices_requested() -> void:
	if notices_panel.is_open():
		notices_panel.close()
		return
	var entries: Array[Dictionary] = []
	if _session != null:
		for notice: ProfileNotice in _session.notices():
			entries.append(OfficeNoticesPanel.entry_for(notice))
	notices_panel.set_entries(entries)
	overlays.open_panel(notices_panel)
	# The NEW tags keep the state from the moment of opening; the badge hides at once.
	if _session != null:
		_session.mark_notices_read()


func _open_profile_file() -> void:
	if _session == null or profile_file.is_open():
		return
	overlays.prepare_memo()
	profile_file.open_for(active_profile(), _session.profiles())


func _open_new_profile() -> void:
	if _session == null or profile_file.is_open():
		return
	overlays.prepare_memo()
	profile_file.open_for_new_profile(active_profile(), _session.profiles())


func _on_profile_file_closed() -> void:
	if _map_after_clock_in:
		_map_after_clock_in = false
		if active_profile() != null:
			# Deferred, so the file is shut first.
			level_map_requested.emit.call_deferred()
	overlays.return_focus_to(OfficeMenuTopBar.PROFILE_ITEM)


func _switch_profile(profile_id: String) -> void:
	var switched: bool = _session.switch_to(profile_id)
	overlays.close_panels()
	profile_file.close()
	# The status note hangs from whatever has focus, so focus moves first.
	overlays.focus_top_bar(OfficeMenuTopBar.PROFILE_ITEM)
	if switched:
		_announce_clock_in()
	else:
		overlays.show_status(SWITCH_FAILED_TEXT)


## A new code is confirmed first, to catch typos; the no-code profile has nothing to mistype.
func _on_code_submitted(participant_code: String) -> void:
	var profile_id := PlayerProfile.id_for_code(participant_code)
	if _session.has_profile(profile_id):
		_switch_profile(profile_id)
	elif participant_code.is_empty():
		profile_file.choose_language(participant_code)
	else:
		profile_file.confirm_new_code(participant_code)


func _create_profile(participant_code: String, language: PlayerProfile.Language) -> void:
	if _session.create_profile(participant_code, language) == null:
		profile_file.show_code_problem(SAVE_FAILED_TEXT)
		return
	profile_file.close()
	_announce_clock_in()


func _open_profiles_folder() -> void:
	_session.open_profiles_folder()


func _announce_clock_in() -> void:
	overlays.show_status("Clocked in as %s." % active_profile().display_code())


func _refresh_profile() -> void:
	var profile := active_profile()
	var profile_count: int = _session.profiles().size()
	top_bar.set_profile(
		OfficeProfileChip.caption_for(profile), OfficeProfileChip.mode_for(profile, profile_count)
	)
	top_bar.set_profile_accessibility(
		OfficeProfileChip.accessible_name_for(profile), OfficeProfileChip.description_for(profile)
	)
	menu_rail.set_continue_available(_session.can_continue(), LevelProgress.next_floor(profile))
	profile_card.set_profile(profile)
	overlays.anchor_panels.call_deferred()
	profile_changed.emit()


func _refresh_notices() -> void:
	top_bar.set_unread_count(_session.unread_notice_count())
