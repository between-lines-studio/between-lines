class_name DevAccess
extends Resource

## Opens locked levels while developing. Edit dev_access.tres in the Inspector, or use the level
## map's F9 and F10 keys, which last until the game closes. Exported release builds ignore it.

## Opens every floor and level.
@export var unlock_all := false
## Opens only these levels, 1 to 120, and the floors they are on.
@export var unlocked_levels: Array[int] = []


func opens_level(level: int) -> bool:
	return OS.is_debug_build() and (unlock_all or unlocked_levels.has(level))


func toggle_level(level: int) -> void:
	if unlocked_levels.has(level):
		unlocked_levels.erase(level)
	else:
		unlocked_levels.append(level)
