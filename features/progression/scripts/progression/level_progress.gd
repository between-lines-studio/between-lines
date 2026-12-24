class_name LevelProgress
extends RefCounted

## Decides which floors a profile may enter, and is the only way into a floor. Floor 1 is
## always open. Floor n opens once floor n - 1 is approved. Reading progress never creates
## floor records. With no profile, floor 1 is open and every other floor is locked.

const SESSION_PATH := ^"/root/ProfileSession"

## Whether the profile may enter the floor. False for a number outside the FloorDirectory.
# static func is_unlocked(profile: PlayerProfile, floor_number: int) -> bool:
# 	if not FloorDirectory.is_valid(floor_number):
# 		return false
# 	if floor_number == 1:
# 		return true
# 	return is_approved(profile, floor_number - 1)


static func is_unlocked(_profile: PlayerProfile, floor_number: int) -> bool:
	if not FloorDirectory.is_valid(floor_number):
		return false
	return true


## temporary unlocked all levels for testing


## Whether the profile has the floor approved. Doesn't create a record.
static func is_approved(profile: PlayerProfile, floor_number: int) -> bool:
	if profile == null or not FloorDirectory.is_valid(floor_number):
		return false
	var floor_id := FloorDirectory.id_for(floor_number)
	if not profile.floor_records.has(floor_id):
		return false
	var record: ProfileFloorRecord = profile.floor_records[floor_id]
	return record.approved


## The lowest playable floor that is open but not approved, or 0 when none is left. Floors
## that FloorDirectory.needs_interpreter are skipped, so 0 also means "floors 1-25 approved,
## the rest are not ready". Floor 1 for a new profile or no profile.
static func next_floor(profile: PlayerProfile) -> int:
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		if FloorDirectory.needs_interpreter(floor_number):
			continue
		if is_unlocked(profile, floor_number) and not is_approved(profile, floor_number):
			return floor_number
	return 0


## The floor that must be approved before this one opens, or 0 if this one is open or the
## number is outside the FloorDirectory.
static func blocking_floor(profile: PlayerProfile, floor_number: int) -> int:
	if not FloorDirectory.is_valid(floor_number) or is_unlocked(profile, floor_number):
		return 0
	return floor_number - 1


## How many FloorDirectory floors the profile has approved. Records for unknown ids don't
## count.
static func approved_count(profile: PlayerProfile) -> int:
	var count := 0
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		if is_approved(profile, floor_number):
			count += 1
	return count


## Whether try_enter would change scene, without changing it. ERR_INVALID_PARAMETER for a
## number outside the FloorDirectory, ERR_UNAVAILABLE for a floor that needs interpreter
## features the game lacks (FloorDirectory.needs_interpreter; this wins over locked, since
## approving the floor before it won't make it playable), ERR_UNAUTHORIZED for a locked floor,
## ERR_FILE_NOT_FOUND when the floor's scene is missing, otherwise OK.
static func check_entry(profile: PlayerProfile, floor_number: int) -> Error:
	if not FloorDirectory.is_valid(floor_number):
		return ERR_INVALID_PARAMETER
	if FloorDirectory.needs_interpreter(floor_number):
		return ERR_UNAVAILABLE
	if not is_unlocked(profile, floor_number):
		return ERR_UNAUTHORIZED
	if not ResourceLoader.exists(FloorDirectory.scene_for(floor_number)):
		return ERR_FILE_NOT_FOUND
	return OK


## The only way into a floor. Changes scene to the floor and returns OK, or returns the
## check_entry error and leaves the scene alone, or returns the scene change error.
## preloaded is optional: a PackedScene already loaded (for example during the lift ride)
## whose resource_path is this floor's scene. It is used instead of loading from file, after
## the same check_entry. One for a different scene is refused with ERR_INVALID_PARAMETER.
static func try_enter(
	tree: SceneTree, profile: PlayerProfile, floor_number: int, preloaded: PackedScene = null
) -> Error:
	var result := check_entry(profile, floor_number)
	if result != OK:
		return result
	if tree == null:
		return ERR_INVALID_PARAMETER
	var scene_path := FloorDirectory.scene_for(floor_number)
	if preloaded == null:
		return tree.change_scene_to_file(scene_path)
	if preloaded.resource_path != scene_path:
		return ERR_INVALID_PARAMETER
	return tree.change_scene_to_packed(preloaded)


## Marks the floor approved on the profile, creating its record if needed, which opens the
## next floor. Doesn't save. Returns false for a null profile or an invalid number.
static func mark_approved(profile: PlayerProfile, floor_number: int) -> bool:
	if profile == null or not FloorDirectory.is_valid(floor_number):
		return false
	var floor_id := FloorDirectory.id_for(floor_number)
	profile.record_for(floor_id, FloorDirectory.title_for(floor_number)).approved = true
	return true


## Call when every required challenge on the floor is done. Approves the floor on the active
## profile and saves it. Refuses, changing nothing, with ERR_INVALID_PARAMETER for an invalid
## number or a profile that isn't the session's active one, and ERR_UNCONFIGURED when there
## is no session. Otherwise returns the save result. Tests pass their own session; gameplay
## leaves it null to use the ProfileSession autoload.
static func complete_floor(
	profile: PlayerProfile, floor_number: int, session: Node = null
) -> Error:
	if session == null:
		session = _autoload_session()
	if session == null:
		return ERR_UNCONFIGURED
	var active: PlayerProfile = session.call(&"active_profile")
	if profile == null or profile != active or not FloorDirectory.is_valid(floor_number):
		return ERR_INVALID_PARAMETER
	mark_approved(profile, floor_number)
	var saved: Error = session.call(&"save_active")
	return saved


static func _autoload_session() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null(SESSION_PATH)
