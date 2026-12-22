class_name ProfileRoster
extends RefCounted

## The profiles on this PC: one file per profile in profiles_folder, plus _roster.cfg, which
## remembers the last active profile. Checks participant codes and never deletes a profile.

const PROFILE_EXTENSION := "cfg"
## Codes have no underscore, so this never collides with a profile, even on Windows,
## where file names ignore case.
const INDEX_FILE := "_roster.cfg"
const INDEX_SECTION := "roster"
const CODE_MIN_LENGTH := 2
const CODE_MAX_LENGTH := 8
const CODE_CHARACTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

var profiles_folder: String


func _init(folder: String = "user://profiles") -> void:
	profiles_folder = folder


## Upper case, with every character that can't be in a code removed, and cut to the
## maximum length. Typing "e-01 " gives "E01".
static func normalize_code(text: String) -> String:
	var normalized := ""
	for character: String in text.to_upper():
		if CODE_CHARACTERS.contains(character):
			normalized += character
	return normalized.left(CODE_MAX_LENGTH)


## 2 to 8 upper case letters and digits, so the code is safe as a file name.
static func is_valid_code(participant_code: String) -> bool:
	if participant_code.length() < CODE_MIN_LENGTH or participant_code.length() > CODE_MAX_LENGTH:
		return false
	return normalize_code(participant_code) == participant_code


func path_for(profile_id: String) -> String:
	return profiles_folder.path_join("%s.%s" % [profile_id, PROFILE_EXTENSION])


func has_profile(profile_id: String) -> bool:
	return SaveStore.exists(path_for(profile_id))


## Every readable profile, most recently played first.
func list_profiles() -> Array[PlayerProfile]:
	var profiles: Array[PlayerProfile] = []
	for profile_id: String in SaveStore.list_names(profiles_folder, PROFILE_EXTENSION):
		if profile_id == INDEX_FILE.get_basename():
			continue
		var profile := load_profile(profile_id)
		if profile != null:
			profiles.append(profile)
	profiles.sort_custom(
		func(a: PlayerProfile, b: PlayerProfile) -> bool:
			return a.last_played_unix > b.last_played_unix
	)
	return profiles


## The saved profile, or null if it is missing, unreadable, or its file name doesn't match
## its code.
func load_profile(profile_id: String) -> PlayerProfile:
	var file := SaveStore.read(path_for(profile_id))
	if file == null:
		return null
	var profile := PlayerProfile.from_config(file)
	if profile == null or profile.id() != profile_id:
		return null
	return profile


func save_profile(profile: PlayerProfile) -> Error:
	return SaveStore.write(path_for(profile.id()), profile.to_config())


## A new saved profile, or null if the code is invalid, the profile already exists, or it
## can't be saved. An empty code makes the no-code profile.
func create_profile(
	participant_code: String, language: PlayerProfile.Language, now_unix: int
) -> PlayerProfile:
	if not participant_code.is_empty() and not is_valid_code(participant_code):
		return null
	var profile := PlayerProfile.create(participant_code, language, now_unix)
	if has_profile(profile.id()):
		return null
	if save_profile(profile) != OK:
		return null
	return profile


## The id saved by set_last_active_id, or empty.
func last_active_id() -> String:
	var file := SaveStore.read(profiles_folder.path_join(INDEX_FILE))
	if file == null:
		return ""
	return ProfileConfig.read_string(file, INDEX_SECTION, "last_active", "")


func set_last_active_id(profile_id: String) -> Error:
	var file := ConfigFile.new()
	file.set_value(INDEX_SECTION, "last_active", profile_id)
	return SaveStore.write(profiles_folder.path_join(INDEX_FILE), file)
