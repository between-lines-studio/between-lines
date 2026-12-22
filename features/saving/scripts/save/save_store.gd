class_name SaveStore
extends RefCounted

## Reads and writes ConfigFile saves under user://. A write saves the whole file to
## <path>.tmp first and then renames it over <path>, so a crash while saving never leaves
## half a save at <path>. It knows nothing about what a save contains.
##
## On POSIX the rename replaces <path> atomically. On Windows Godot deletes <path> before it
## moves the temp file, so a crash between those two steps leaves only <path>.tmp. Reading,
## checking and listing therefore recover such an orphaned temp file: if <path> is missing
## and <path>.tmp loads as a ConfigFile, the temp file is promoted to <path>. If both files
## exist, the rename never started, so <path> is kept and the stale temp file is removed.
## A temp file that doesn't load is left on disk untouched and is never promoted.

const TEMP_SUFFIX := ".tmp"


## The ConfigFile at path, or null if it is missing or unreadable.
static func read(path: String) -> ConfigFile:
	recover(path)
	if not FileAccess.file_exists(path):
		return null
	var file := ConfigFile.new()
	var error := file.load(path)
	if error != OK:
		push_warning("SaveStore: could not read %s (error %d)" % [path, error])
		return null
	return file


## Whether a save exists at path, after recovering an orphaned temp file.
static func exists(path: String) -> bool:
	recover(path)
	return FileAccess.file_exists(path)


## Finishes a replace that a crash interrupted. See the header for the rules.
static func recover(path: String) -> void:
	var temp_path := path + TEMP_SUFFIX
	if not FileAccess.file_exists(temp_path):
		return
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(temp_path)
		return
	var error := ConfigFile.new().load(temp_path)
	if error != OK:
		push_warning("SaveStore: ignoring unreadable %s (error %d)" % [temp_path, error])
		return
	error = DirAccess.rename_absolute(temp_path, path)
	if error != OK:
		push_warning("SaveStore: could not recover %s (error %d)" % [temp_path, error])


## Saves file to path, creating its folder if needed.
static func write(path: String, file: ConfigFile) -> Error:
	var error := ensure_folder(path.get_base_dir())
	if error != OK:
		return error
	var temp_path := path + TEMP_SUFFIX
	error = file.save(temp_path)
	if error != OK:
		push_warning("SaveStore: could not write %s (error %d)" % [temp_path, error])
		DirAccess.remove_absolute(temp_path)
		return error
	# Replaces path. Not atomic on Windows; recover() handles a crash mid-replace.
	error = DirAccess.rename_absolute(temp_path, path)
	if error != OK:
		push_warning("SaveStore: could not replace %s (error %d)" % [path, error])
		DirAccess.remove_absolute(temp_path)
	return error


static func ensure_folder(folder: String) -> Error:
	if DirAccess.dir_exists_absolute(folder):
		return OK
	var error := DirAccess.make_dir_recursive_absolute(folder)
	if error != OK:
		push_warning("SaveStore: could not create %s (error %d)" % [folder, error])
	return error


## The base names (without extension) of the files in folder that end in extension, sorted.
## Temp files are recovered first, so a save that exists only as a valid temp file is
## listed; stale or unreadable temp files are not.
static func list_names(folder: String, extension: String) -> PackedStringArray:
	var names := PackedStringArray()
	if not DirAccess.dir_exists_absolute(folder):
		return names
	var temp_ending := "." + extension + TEMP_SUFFIX
	for file_name: String in DirAccess.get_files_at(folder):
		if file_name.ends_with(temp_ending):
			recover(folder.path_join(file_name.trim_suffix(TEMP_SUFFIX)))
	for file_name: String in DirAccess.get_files_at(folder):
		if file_name.get_extension() == extension:
			names.append(file_name.get_basename())
	names.sort()
	return names
