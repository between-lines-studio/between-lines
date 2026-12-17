extends GutTest

const FOLDER := "user://test_save_store/nested"
const ROOT := "user://test_save_store"
## Not a ConfigFile: ConfigFile.load fails on it.
const CORRUPT_TEXT := "[a\nb = = {\n"


func before_each() -> void:
	_remove_folders()


func after_all() -> void:
	_remove_folders()


func test_write_creates_the_folder_and_read_returns_the_values() -> void:
	var file := ConfigFile.new()
	file.set_value("a", "b", 3)
	assert_eq(SaveStore.write(FOLDER.path_join("one.cfg"), file), OK)
	var read := SaveStore.read(FOLDER.path_join("one.cfg"))
	assert_not_null(read)
	assert_eq(read.get_value("a", "b"), 3)


func test_write_replaces_an_existing_file_and_leaves_no_temp_file() -> void:
	var path := FOLDER.path_join("one.cfg")
	var first := ConfigFile.new()
	first.set_value("a", "b", 1)
	SaveStore.write(path, first)
	var second := ConfigFile.new()
	second.set_value("a", "b", 2)
	assert_eq(SaveStore.write(path, second), OK)
	assert_eq(SaveStore.read(path).get_value("a", "b"), 2)
	assert_false(FileAccess.file_exists(path + SaveStore.TEMP_SUFFIX))


func test_read_of_a_missing_file_is_null() -> void:
	assert_null(SaveStore.read(FOLDER.path_join("missing.cfg")))


func test_list_names_skips_other_extensions_and_unreadable_temp_files() -> void:
	SaveStore.write(FOLDER.path_join("b.cfg"), ConfigFile.new())
	SaveStore.write(FOLDER.path_join("a.cfg"), ConfigFile.new())
	SaveStore.write(FOLDER.path_join("d.txt"), ConfigFile.new())
	_write_text(FOLDER.path_join("c.cfg" + SaveStore.TEMP_SUFFIX), CORRUPT_TEXT)
	assert_eq(SaveStore.list_names(FOLDER, "cfg"), PackedStringArray(["a", "b"]))


func test_read_recovers_a_save_left_only_as_a_temp_file() -> void:
	var path := FOLDER.path_join("one.cfg")
	_write_orphaned_temp(path, 7)
	var read := SaveStore.read(path)
	assert_not_null(read)
	assert_eq(read.get_value("a", "b"), 7)
	assert_true(FileAccess.file_exists(path))
	assert_false(FileAccess.file_exists(path + SaveStore.TEMP_SUFFIX))


func test_exists_recovers_a_save_left_only_as_a_temp_file() -> void:
	var path := FOLDER.path_join("one.cfg")
	_write_orphaned_temp(path, 7)
	assert_true(SaveStore.exists(path))
	assert_eq(SaveStore.read(path).get_value("a", "b"), 7)


func test_list_names_includes_a_save_left_only_as_a_temp_file() -> void:
	SaveStore.write(FOLDER.path_join("a.cfg"), ConfigFile.new())
	_write_orphaned_temp(FOLDER.path_join("c.cfg"), 7)
	assert_eq(SaveStore.list_names(FOLDER, "cfg"), PackedStringArray(["a", "c"]))
	assert_true(FileAccess.file_exists(FOLDER.path_join("c.cfg")))
	assert_false(FileAccess.file_exists(FOLDER.path_join("c.cfg" + SaveStore.TEMP_SUFFIX)))
	assert_eq(SaveStore.read(FOLDER.path_join("c.cfg")).get_value("a", "b"), 7)


func test_when_both_files_exist_the_real_file_wins_and_the_temp_file_is_removed() -> void:
	var path := FOLDER.path_join("one.cfg")
	var real := ConfigFile.new()
	real.set_value("a", "b", 1)
	SaveStore.write(path, real)
	var stale := ConfigFile.new()
	stale.set_value("a", "b", 2)
	stale.save(path + SaveStore.TEMP_SUFFIX)
	assert_eq(SaveStore.read(path).get_value("a", "b"), 1)
	assert_false(FileAccess.file_exists(path + SaveStore.TEMP_SUFFIX))


func test_list_names_removes_a_stale_temp_file_next_to_the_real_file() -> void:
	var path := FOLDER.path_join("one.cfg")
	var real := ConfigFile.new()
	real.set_value("a", "b", 1)
	SaveStore.write(path, real)
	_write_text(path + SaveStore.TEMP_SUFFIX, CORRUPT_TEXT)
	assert_eq(SaveStore.list_names(FOLDER, "cfg"), PackedStringArray(["one"]))
	assert_false(FileAccess.file_exists(path + SaveStore.TEMP_SUFFIX))
	assert_eq(SaveStore.read(path).get_value("a", "b"), 1)


func test_a_corrupt_temp_file_is_not_promoted() -> void:
	var path := FOLDER.path_join("one.cfg")
	SaveStore.ensure_folder(FOLDER)
	_write_text(path + SaveStore.TEMP_SUFFIX, CORRUPT_TEXT)
	assert_null(SaveStore.read(path))
	assert_false(SaveStore.exists(path))
	assert_eq(SaveStore.list_names(FOLDER, "cfg").size(), 0)
	assert_false(FileAccess.file_exists(path))
	assert_true(FileAccess.file_exists(path + SaveStore.TEMP_SUFFIX))


func test_a_later_write_replaces_a_corrupt_temp_file() -> void:
	var path := FOLDER.path_join("one.cfg")
	SaveStore.ensure_folder(FOLDER)
	_write_text(path + SaveStore.TEMP_SUFFIX, CORRUPT_TEXT)
	var file := ConfigFile.new()
	file.set_value("a", "b", 3)
	assert_eq(SaveStore.write(path, file), OK)
	assert_eq(SaveStore.read(path).get_value("a", "b"), 3)
	assert_false(FileAccess.file_exists(path + SaveStore.TEMP_SUFFIX))


func test_list_names_of_a_missing_folder_is_empty() -> void:
	assert_eq(SaveStore.list_names(ROOT.path_join("missing"), "cfg").size(), 0)


## A save whose replace was cut off on Windows: the real file is gone, the temp file is whole.
func _write_orphaned_temp(path: String, value: int) -> void:
	SaveStore.ensure_folder(path.get_base_dir())
	var file := ConfigFile.new()
	file.set_value("a", "b", value)
	file.save(path + SaveStore.TEMP_SUFFIX)
	assert_false(FileAccess.file_exists(path))


func _write_text(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _remove_folders() -> void:
	for folder: String in [FOLDER, ROOT]:
		if not DirAccess.dir_exists_absolute(folder):
			continue
		for file_name: String in DirAccess.get_files_at(folder):
			DirAccess.remove_absolute(folder.path_join(file_name))
		DirAccess.remove_absolute(folder)
