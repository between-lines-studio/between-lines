class_name PlayerProfile
extends RefCounted

## One player's local profile: a participant code (or none), the language chosen when it
## was made, and what they have done on each floor. No names are stored. Saved by
## ProfileRoster as one ConfigFile per profile.

enum Language { PYTHON, JAVASCRIPT }

## Bump when the file layout changes. Files from a newer build are not loaded, so this build
## never overwrites data it doesn't understand.
const FORMAT_VERSION := 1
## The id of the one profile without a participant code. Codes are upper case letters and
## digits, so no code can collide with it.
const NO_CODE_ID := "no_code"
const PROFILE_SECTION := "profile"
const FLOOR_SECTION_PREFIX := "floor."
const LANGUAGE_KEYS: Dictionary[Language, String] = {
	Language.PYTHON: "python",
	Language.JAVASCRIPT: "javascript",
}
const LANGUAGE_NAMES: Dictionary[Language, String] = {
	Language.PYTHON: "Python",
	Language.JAVASCRIPT: "JavaScript / TypeScript",
}
## For the badge, where space is short.
const LANGUAGE_SHORT_NAMES: Dictionary[Language, String] = {
	Language.PYTHON: "PYTHON",
	Language.JAVASCRIPT: "JS / TS",
}

## The participant code, or empty for the no-code profile.
var code := ""
## Chosen once, when the profile is made, and kept for the whole profile.
var language := Language.PYTHON
var created_unix := 0
var last_played_unix := 0
## Programming terms the player has met, for the Notebook count.
var notebook_terms := PackedStringArray()
## Floor id to record, in the order the floors were first played.
var floor_records: Dictionary[StringName, ProfileFloorRecord] = {}


static func create(participant_code: String, chosen: Language, now_unix: int) -> PlayerProfile:
	var profile := PlayerProfile.new()
	profile.code = participant_code
	profile.language = chosen
	profile.created_unix = now_unix
	profile.last_played_unix = now_unix
	return profile


static func id_for_code(participant_code: String) -> String:
	return NO_CODE_ID if participant_code.is_empty() else participant_code


## The file name, without extension.
func id() -> String:
	return id_for_code(code)


func has_code() -> bool:
	return not code.is_empty()


## "E01", or "NO CODE".
func display_code() -> String:
	return code if has_code() else "NO CODE"


func language_name() -> String:
	return LANGUAGE_NAMES[language]


func language_short_name() -> String:
	return LANGUAGE_SHORT_NAMES[language]


## The record for floor_id, made on first use.
func record_for(floor_id: StringName, floor_title: String = "") -> ProfileFloorRecord:
	if not floor_records.has(floor_id):
		floor_records[floor_id] = ProfileFloorRecord.create(floor_id, floor_title)
	return floor_records[floor_id]


func to_config() -> ConfigFile:
	var file := ConfigFile.new()
	file.set_value(PROFILE_SECTION, "version", FORMAT_VERSION)
	file.set_value(PROFILE_SECTION, "code", code)
	file.set_value(PROFILE_SECTION, "language", LANGUAGE_KEYS[language])
	file.set_value(PROFILE_SECTION, "created_unix", created_unix)
	file.set_value(PROFILE_SECTION, "last_played_unix", last_played_unix)
	file.set_value(PROFILE_SECTION, "notebook_terms", notebook_terms)
	for floor_id: StringName in floor_records:
		floor_records[floor_id].write_to(file, FLOOR_SECTION_PREFIX + floor_id)
	return file


## The profile in file, or null if the file has no profile section or comes from a newer
## build. Values of the wrong type keep their defaults.
static func from_config(file: ConfigFile) -> PlayerProfile:
	if not file.has_section(PROFILE_SECTION):
		return null
	var version := ProfileConfig.read_int(file, PROFILE_SECTION, "version", 0)
	if version > FORMAT_VERSION:
		push_warning("PlayerProfile: file version %d is newer than %d" % [version, FORMAT_VERSION])
		return null
	var profile := PlayerProfile.new()
	profile.code = ProfileConfig.read_string(file, PROFILE_SECTION, "code", "")
	var language_key := ProfileConfig.read_string(file, PROFILE_SECTION, "language", "python")
	var found: Variant = LANGUAGE_KEYS.find_key(language_key)
	if found != null:
		profile.language = found
	profile.created_unix = ProfileConfig.read_count(file, PROFILE_SECTION, "created_unix")
	profile.last_played_unix = ProfileConfig.read_count(file, PROFILE_SECTION, "last_played_unix")
	profile.notebook_terms = ProfileConfig.read_strings(file, PROFILE_SECTION, "notebook_terms")
	for section: String in file.get_sections():
		if section.begins_with(FLOOR_SECTION_PREFIX):
			var floor_id := StringName(section.trim_prefix(FLOOR_SECTION_PREFIX))
			profile.floor_records[floor_id] = ProfileFloorRecord.read_from(file, section, floor_id)
	return profile
