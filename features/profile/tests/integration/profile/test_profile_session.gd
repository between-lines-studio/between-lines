extends GutTest

## Clocking in must only succeed once it is saved. A folder that stands where SaveStore puts
## its temp file makes that one write fail.

const ProfileSessionScript := preload("res://core/scripts/autoload/profile_session.gd")
const FOLDER := "user://test_profile_session"
const INDEX_PATH := FOLDER + "/" + ProfileRoster.INDEX_FILE
const BLOCKER_FILE := "keep"
const PYTHON := PlayerProfile.Language.PYTHON

var _session: Node
var _profile_signals := 0
var _notice_signals := 0


func before_each() -> void:
	_remove_folder(FOLDER)
	_session = _open_session()
	_session.create_profile("E01", PYTHON)
	_session.create_profile("E02", PYTHON)
	_session.active_profile_changed.connect(func() -> void: _profile_signals += 1)
	_session.notices_changed.connect(func() -> void: _notice_signals += 1)
	_profile_signals = 0
	_notice_signals = 0


func after_each() -> void:
	_remove_folder(FOLDER)


func test_switch_is_signalled_and_survives_a_restart() -> void:
	assert_true(_session.switch_to("E01"))
	assert_eq(_session.active_profile().id(), "E01")
	assert_eq(_profile_signals, 1)
	assert_eq(_notice_signals, 1)
	assert_eq(_open_session().active_profile().id(), "E01")


func test_switch_fails_when_the_profile_cannot_be_saved() -> void:
	_block_write(FOLDER.path_join("E01.cfg"))
	assert_false(_session.switch_to("E01"))
	_assert_still_clocked_in_as_e02()


func test_switch_fails_when_the_roster_index_cannot_be_saved() -> void:
	_block_write(INDEX_PATH)
	assert_false(_session.switch_to("E01"))
	_assert_still_clocked_in_as_e02()


func test_create_fails_when_the_clock_in_cannot_be_saved_and_can_be_retried() -> void:
	_block_write(INDEX_PATH)
	assert_null(_session.create_profile("E03", PYTHON))
	_assert_still_clocked_in_as_e02()
	_remove_folder(INDEX_PATH + SaveStore.TEMP_SUFFIX)
	assert_true(_session.switch_to("E03"))
	assert_eq(_session.active_profile().id(), "E03")


func _assert_still_clocked_in_as_e02() -> void:
	assert_eq(_session.active_profile().id(), "E02")
	assert_eq(_profile_signals, 0)
	assert_eq(_notice_signals, 0)
	assert_eq(_open_session().active_profile().id(), "E02")


func _open_session() -> Node:
	var session: Node = ProfileSessionScript.new()
	session.profiles_folder = FOLDER
	add_child_autofree(session)
	return session


func _block_write(path: String) -> void:
	var folder := path + SaveStore.TEMP_SUFFIX
	DirAccess.make_dir_recursive_absolute(folder)
	# SaveStore removes an empty folder after the failed write, so put a file in it.
	FileAccess.open(folder.path_join(BLOCKER_FILE), FileAccess.WRITE).close()


func _remove_folder(folder: String) -> void:
	if not DirAccess.dir_exists_absolute(folder):
		return
	for child: String in DirAccess.get_directories_at(folder):
		_remove_folder(folder.path_join(child))
	for file_name: String in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file_name))
	DirAccess.remove_absolute(folder)
