extends Node

## The profile the player is clocked in as. The main menu reads and switches it, and later
## gameplay records into it and the pause menu shows it. Registered as the ProfileSession
## autoload, so it has no class_name. Loads the last active profile at startup; with none,
## nobody is clocked in until the player makes or picks a profile.

signal active_profile_changed
## The active profile's notices were added to or marked read, or the active profile changed.
signal notices_changed

## Where profiles are saved. Tests point it at a temporary folder before adding the node.
var profiles_folder := "user://profiles"

var _roster: ProfileRoster
var _active: PlayerProfile
## Profile id to that profile's notices, newest first. In memory only: nothing saves
## notices until a real notice source is decided.
var _notices: Dictionary[String, Array] = {}


func _ready() -> void:
	_roster = ProfileRoster.new(profiles_folder)
	var last_id := _roster.last_active_id()
	if not last_id.is_empty():
		_active = _roster.load_profile(last_id)


func active_profile() -> PlayerProfile:
	return _active


func has_active_profile() -> bool:
	return _active != null


## Every profile on this PC, most recently played first.
func profiles() -> Array[PlayerProfile]:
	return _roster.list_profiles()


func has_profile(profile_id: String) -> bool:
	return _roster.has_profile(profile_id)


## Clocks in as the saved profile. False if it can't be loaded or the clock-in can't be saved;
## whoever was clocked in then stays clocked in.
func switch_to(profile_id: String) -> bool:
	var profile := _roster.load_profile(profile_id)
	if profile == null:
		return false
	return _activate(profile) == OK


## Makes a profile and clocks in as it. Null if the code is invalid, already taken, or the
## profile or the clock-in can't be saved. If only the clock-in failed, the new profile stays on
## disk and switch_to can retry it. An empty code makes the no-code profile.
func create_profile(participant_code: String, language: PlayerProfile.Language) -> PlayerProfile:
	var profile := _roster.create_profile(participant_code, language, _now())
	if profile == null or _activate(profile) != OK:
		return null
	return profile


## Saves the active profile, for example after gameplay has recorded into it.
func save_active() -> Error:
	if _active == null:
		return ERR_DOES_NOT_EXIST
	return _roster.save_profile(_active)


## True when the active profile has a played floor that isn't approved yet, so the main menu
## shows CONTINUE. False with nobody clocked in.
func can_continue() -> bool:
	return ProfileStats.has_unfinished_floor(_active)


## The active profile's notices, newest first. Empty with nobody clocked in.
func notices() -> Array[ProfileNotice]:
	var result: Array[ProfileNotice] = []
	if _active == null:
		return result
	var stored: Array = _notices.get(_active.id(), [])
	for notice: ProfileNotice in stored:
		result.append(notice)
	return result


func unread_notice_count() -> int:
	var count := 0
	for notice: ProfileNotice in notices():
		if not notice.read:
			count += 1
	return count


## Marks every notice of the active profile read. Emits notices_changed only if one was unread.
func mark_notices_read() -> void:
	var changed := false
	for notice: ProfileNotice in notices():
		if not notice.read:
			notice.read = true
			changed = true
	if changed:
		notices_changed.emit()


## Gives the active profile a notice, for a future notice source and for tests. False with
## nobody clocked in, for an invalid notice, or for an id the profile already has.
func add_notice(notice: ProfileNotice) -> bool:
	if _active == null or notice == null or not notice.is_valid():
		return false
	var current := notices()
	var index := current.size()
	for i in current.size():
		if current[i].id == notice.id:
			return false
		if index == current.size() and current[i].created_unix <= notice.created_unix:
			index = i
	current.insert(index, notice)
	_notices[_active.id()] = current
	notices_changed.emit()
	return true


## The profiles folder as an OS path, for researchers to copy files from.
func profiles_folder_path() -> String:
	return ProjectSettings.globalize_path(profiles_folder)


func open_profiles_folder() -> Error:
	var error := SaveStore.ensure_folder(profiles_folder)
	if error != OK:
		return error
	return OS.shell_open(profiles_folder_path())


## Saves the clock-in, then makes profile active. If either save fails, the active profile
## stays as it was and no signal is emitted.
func _activate(profile: PlayerProfile) -> Error:
	profile.last_played_unix = _now()
	var error := _roster.save_profile(profile)
	if error != OK:
		return error
	error = _roster.set_last_active_id(profile.id())
	if error != OK:
		return error
	_active = profile
	active_profile_changed.emit()
	notices_changed.emit()
	return OK


func _now() -> int:
	return int(Time.get_unix_time_from_system())
