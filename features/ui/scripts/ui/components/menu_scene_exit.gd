class_name MenuSceneExit
extends ColorRect

## The dark cover that fades in while the menu leaves for the level map or a floor.

signal leaving
## The menu stays; message says why.
signal failed(message: String)

const LEVEL_MAP_SCENE := "res://features/ui/scenes/ui/menus/level_map.tscn"
const FADE_SECONDS := 0.35
const NOTHING_TO_CONTINUE_TEXT := "Nothing to resume yet. Choose NEW GAME to start a floor."
const LOCKED_TEXT := "That floor is locked. Choose NEW GAME to pick a floor."
const LOAD_FAILED_TEXT := "That floor's files are missing. Choose NEW GAME to pick another."

var _reduced_motion := false
var _leaving := false


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled


func open_level_map() -> void:
	if _leaving:
		return
	LevelMap.open_reason = LevelMap.OpenReason.MAIN_MENU
	await _leave()
	if get_tree().change_scene_to_file(LEVEL_MAP_SCENE) != OK:
		_cancel()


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
	await _leave()
	var result := FloorEntry.enter(get_tree(), profile, next_floor)
	if result == OK:
		return
	_cancel()
	if result == ERR_UNAUTHORIZED:
		failed.emit(LOCKED_TEXT)
	elif result == ERR_UNAVAILABLE:
		# The floor needs interpreter features the game lacks.
		failed.emit(OfficeFloorCard.NOT_READY_NOTE)
	else:
		failed.emit(LOAD_FAILED_TEXT)


func _leave() -> void:
	_leaving = true
	leaving.emit()
	if _reduced_motion:
		return
	modulate.a = 0.0
	visible = true
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 1.0, FADE_SECONDS).set_trans(Tween.TRANS_SINE)
	await fade.finished


func _cancel() -> void:
	_leaving = false
	visible = false
