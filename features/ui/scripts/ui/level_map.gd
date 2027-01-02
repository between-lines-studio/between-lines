class_name LevelMap
extends Control

## The floor directory: the board of 30 floors on the right, and the selected floor's card with
## GO TO FLOOR and BACK on the left. See docs/ux/level_map.md. LevelProgress decides which floors
## are open, the lift ride plays, then FloorEntry changes the scene.

const MAIN_MENU_SCENE := "res://features/ui/scenes/ui/menus/main_menu.tscn"
const MainMenu := preload("res://features/ui/scripts/ui/main_menu.gd")
const MAP_THEME := preload("res://features/ui/resources/themes/level_map_theme.tres")
const MUSIC_FADE_TIME := 1.0
const LOAD_ERROR_NOTE := "That floor's files are missing. Try another floor."

## The floor being played, if it wasn't approved yet when the player entered it, otherwise 0.
## The map celebrates it if it is approved on return.
static var _floor_in_progress := 0

var _profile: PlayerProfile
var _selected: FloorStop
## The challenge to open, 1 to 4. Choosing the floor itself opens its next one.
var _challenge := 1
var _music_fade: Tween

@onready var _tree: FloorTree = %FloorTree
@onready var _card: FloorCard = %FloorCard
@onready var _approval_card: ApprovalCard = %ApprovalCard
@onready var _go_button: Button = %GoButton
@onready var _keyboard_hints: Control = %KeyboardHints
@onready var _joypad_hints: Control = %JoypadHints
@onready var _legend_key: Label = %LegendKey
@onready var _lift_view: LiftView = %LiftView
@onready var _entrance: MapEntrance = %Entrance
@onready var _ride: LiftRideHost = %LiftRideHost
@onready var _click: AudioStreamPlayer = %ButtonClickSfx
@onready var _music: AudioStreamPlayer = %Music
@onready var _music_volume := _music.volume_linear
@onready var _settings: Node = get_node(^"/root/UserSettings")


func _ready() -> void:
	_profile = get_node(^"/root/ProfileSession").call(&"active_profile")
	_show_hints()
	_settings.connect(&"setting_changed", _on_setting_changed)
	_apply_settings()
	_show_progress()
	if get_node(^"/root/LiftTransition").visible:
		_entrance.play()
	# The board has its size only after the first layout.
	await get_tree().process_frame
	_tree.focus_floor(first_floor(_profile, FloorEntry.last_entered_floor))
	if LevelProgress.is_approved(_profile, _floor_in_progress):
		_tree.play_approval(_floor_in_progress, LevelProgress.next_floor(_profile))
	_floor_in_progress = 0


func _input(event: InputEvent) -> void:
	if event.is_pressed():
		_tree.finish_approval()
	OfficeUiStyle.track_focus_ring(event, get_tree())
	var device := OfficeControlHints.device_of(event)
	if device != OfficeControlHints.InputDevice.NONE:
		OfficeControlHints.last_device = device
		_show_hints()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_back_pressed()


## Developer keys, never in a release build: F9 opens or locks every level, F10 opens or locks the
## selected level, F11 approves it. They last until the game closes.
func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not event.is_pressed() or event.is_echo():
		return
	var access := LevelProgress.dev_access
	match (event as InputEventKey).keycode:
		KEY_F9:
			access.unlock_all = not access.unlock_all
		KEY_F10:
			access.toggle_level(_selected.level_number(_challenge))
		KEY_F11:
			LevelProgress.mark_level_approved(_profile, _selected.floor_number, _challenge)
		_:
			return
	_show_progress()
	var focused := _selected.buttons.find(get_viewport().gui_get_focus_owner())
	_on_floor_selected(_selected, maxi(focused, 0))


## The floor to select on opening: the one just left if it isn't approved yet, otherwise the
## next floor, otherwise Floor 1.
static func first_floor(profile: PlayerProfile, last_floor: int) -> int:
	if LevelProgress.check_entry(profile, last_floor) == OK:
		if not LevelProgress.is_approved(profile, last_floor):
			return last_floor
	return maxi(LevelProgress.next_floor(profile), 1)


## The map's theme with every text and icon size scaled for the large text setting.
static func large_text_theme() -> Theme:
	var large: Theme = MAP_THEME.duplicate()
	for type: StringName in large.get_font_size_type_list():
		var text_size := large.get_font_size(&"font_size", type)
		large.set_font_size(&"font_size", type, OfficeUiStyle.text_size(text_size, true))
	for type: StringName in large.get_constant_type_list():
		if large.has_constant(&"icon_max_width", type):
			var width := large.get_constant(&"icon_max_width", type)
			large.set_constant(&"icon_max_width", type, OfficeUiStyle.text_size(width, true))
	return large


func _show_progress() -> void:
	_tree.show_progress(_profile)
	_approval_card.show_progress(_profile)


func _on_floor_selected(stop: FloorStop, challenge: int) -> void:
	_selected = stop
	_challenge = challenge
	if challenge == 0:
		_challenge = maxi(LevelProgress.next_challenge(_profile, stop.floor_number), 1)
	_go_button.disabled = not stop.can_enter(_challenge)
	_card.show_floor(stop, LevelProgress.blocking_floor(_profile, stop.floor_number), challenge)


func _on_floor_confirmed(_stop: FloorStop) -> void:
	_go_to_selected_floor()


func _go_to_selected_floor() -> void:
	_click.play()
	if not _selected.can_enter(_challenge):
		return
	match LevelProgress.check_entry(_profile, _selected.floor_number):
		OK:
			_ride.start(_selected.floor_number, _tree.reduce_motion, _joypad_hints.visible)
		ERR_FILE_NOT_FOUND:
			_card.show_note(LOAD_ERROR_NOTE)


func _on_ride_finished(floor_number: int, floor_scene: PackedScene) -> void:
	if FloorEntry.enter(get_tree(), _profile, floor_number, floor_scene, _challenge) != OK:
		_ride.close()
		_card.show_note(LOAD_ERROR_NOTE)
	elif not LevelProgress.is_approved(_profile, floor_number):
		_floor_in_progress = floor_number


func _on_ride_cancelled() -> void:
	_tree.focus_floor(_selected.floor_number)


# The ride covers the map, so the lift behind the map needn't be drawn. The music fades out for the
# ride's own sounds, and back in if the player returns to the map.
func _on_ride_visibility_changed() -> void:
	_lift_view.visible = not _ride.visible
	if _music_fade != null:
		_music_fade.kill()
	_music_fade = create_tween()
	var volume := 0.0 if _ride.visible else _music_volume
	_music_fade.tween_property(_music, ^"volume_linear", volume, MUSIC_FADE_TIME)


func _on_back_pressed() -> void:
	_click.play()
	MainMenu.focus_on_open = OfficeMenuRail.NEW_GAME_ACTION
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _on_setting_changed(_key: StringName) -> void:
	_apply_settings()


func _apply_settings() -> void:
	var large_text: bool = _settings.get(&"large_text")
	_tree.reduce_motion = _settings.get(&"reduce_motion")
	_lift_view.reduce_motion = _tree.reduce_motion
	# Every map scene has the theme on its own root, so it also shows its design when opened
	# alone. Those roots are in the map_theme group.
	var map_theme := large_text_theme() if large_text else MAP_THEME
	get_tree().set_group(&"map_theme", &"theme", map_theme)


func _show_hints() -> void:
	var joypad := OfficeControlHints.last_device == OfficeControlHints.InputDevice.JOYPAD
	_keyboard_hints.visible = not joypad
	_joypad_hints.visible = joypad
	_legend_key.text = "Y" if joypad else "L"
