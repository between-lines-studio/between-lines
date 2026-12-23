extends GutTest

## complete_floor must approve the floor on the active profile and save it, so the next floor
## is still open after a restart. It uses its own ProfileSession in a temporary folder.

const ProfileSessionScript := preload("res://core/scripts/autoload/profile_session.gd")
const FOLDER := "user://test_level_progress_saving"
const PYTHON := PlayerProfile.Language.PYTHON

var _session: Node


func before_each() -> void:
	_remove_folder(FOLDER)
	_session = _open_session()
	_session.create_profile("P01", PYTHON)


func after_each() -> void:
	_remove_folder(FOLDER)


func test_completed_floor_opens_the_next_after_a_restart() -> void:
	var profile: PlayerProfile = _session.active_profile()
	assert_eq(LevelProgress.complete_floor(profile, 1, _session), OK)
	assert_true(LevelProgress.is_unlocked(profile, 2))

	var reloaded: PlayerProfile = _open_session().active_profile()
	assert_true(LevelProgress.is_approved(reloaded, 1))
	assert_true(LevelProgress.is_unlocked(reloaded, 2))
	assert_false(LevelProgress.is_unlocked(reloaded, 3))
	assert_eq(LevelProgress.next_floor(reloaded), 2)


func test_completing_again_keeps_the_floor_approved() -> void:
	var profile: PlayerProfile = _session.active_profile()
	assert_eq(LevelProgress.complete_floor(profile, 1, _session), OK)
	assert_eq(LevelProgress.complete_floor(profile, 1, _session), OK)
	assert_eq(LevelProgress.approved_count(profile), 1)


func test_a_profile_that_is_not_active_is_refused_unchanged() -> void:
	var stranger := PlayerProfile.create("P02", PYTHON, 0)
	assert_eq(LevelProgress.complete_floor(stranger, 1, _session), ERR_INVALID_PARAMETER)
	assert_true(stranger.floor_records.is_empty())


func test_null_profile_and_invalid_floor_are_refused() -> void:
	var profile: PlayerProfile = _session.active_profile()
	assert_eq(LevelProgress.complete_floor(null, 1, _session), ERR_INVALID_PARAMETER)
	assert_eq(LevelProgress.complete_floor(profile, 0, _session), ERR_INVALID_PARAMETER)
	assert_eq(LevelProgress.complete_floor(profile, 31, _session), ERR_INVALID_PARAMETER)
	assert_true(profile.floor_records.is_empty())


func _open_session() -> Node:
	var session: Node = ProfileSessionScript.new()
	session.profiles_folder = FOLDER
	add_child_autofree(session)
	return session


func _remove_folder(folder: String) -> void:
	if not DirAccess.dir_exists_absolute(folder):
		return
	for child: String in DirAccess.get_directories_at(folder):
		_remove_folder(folder.path_join(child))
	for file_name: String in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file_name))
	DirAccess.remove_absolute(folder)
