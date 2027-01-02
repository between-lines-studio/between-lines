class_name MenuSceneExit
extends Node

## Leaves the menu for the level map or a floor behind the lift doors (LiftTransition).

signal leaving
## The menu stays; message says why.
signal failed(message: String)

const LEVEL_MAP_SCENE := "res://features/ui/scenes/ui/menus/level_map.tscn"
const NOTHING_TO_CONTINUE_TEXT := "Nothing to resume yet. Choose NEW GAME to start a floor."
const LOCKED_TEXT := "That floor is locked. Choose NEW GAME to pick a floor."
const LOAD_FAILED_TEXT := "That floor's files are missing. Choose NEW GAME to pick another."

var _leaving := false


func open_level_map() -> void:
	if _leaving:
		return
	_leaving = true
	leaving.emit()
	_lift().change_scene(LEVEL_MAP_SCENE)


## Opens the profile's next floor, or the level map once every floor is approved.
func continue_floor(profile: PlayerProfile) -> void:
	if profile == null:
		failed.emit(NOTHING_TO_CONTINUE_TEXT)
		return
	var next_floor := LevelProgress.next_floor(profile)
	if next_floor == 0:
		open_level_map()
		return
	if _leaving:
		return
	_leaving = true
	leaving.emit()
	# Not awaited: on success this node is freed with the menu.
	_lift().run(_enter_floor.bind(profile, next_floor))


func _enter_floor(profile: PlayerProfile, floor_number: int) -> Error:
	var result := FloorEntry.enter(get_tree(), profile, floor_number)
	if result == OK:
		return result
	_leaving = false
	if result == ERR_UNAUTHORIZED:
		failed.emit(LOCKED_TEXT)
	elif result == ERR_UNAVAILABLE:
		# The floor needs interpreter features the game lacks.
		failed.emit(FloorCard.NOT_READY_NOTE)
	else:
		failed.emit(LOAD_FAILED_TEXT)
	return result


func _lift() -> Node:
	return get_node(^"/root/LiftTransition")
