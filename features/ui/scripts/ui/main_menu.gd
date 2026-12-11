extends Control

## The title screen: the menu rail on the left and the illustrated office with its staff on
## the right. It turns rail actions into placeholder messages or the exit memo, follows the
## player's motion and text-size settings, and never decides game state.

enum InputDevice { NONE, KEYBOARD_MOUSE, JOYPAD }

const RAIL_WIDTH := 380.0
## The office art's own size; it covers the stage at this aspect ratio.
const BACKDROP_SIZE := Vector2(920.0, 720.0)
## Where the coffee mug's steam rises, in the office art's pixels.
const STEAM_ORIGIN := Vector2(356.0, 434.0)
## Stick pushes past this count as joypad use; smaller ones are drift.
const AXIS_THRESHOLD := 0.5
const SETTINGS_ACTION := &"settings"
const EXIT_ACTION := &"exit"
const MENU_MESSAGES: Dictionary[StringName, String] = {
	&"play": "The first request is still in the works.",
	&"levels": "The level folders are still empty.",
	&"how_to_play": "Read the evidence, rebuild the Work Queue, and watch Pip run it.",
	&"about": "A ByteWorks puzzle game about reading code through its results.",
}

## The rail action that had focus when the exit memo opened; focus returns there.
var _memo_return_action: StringName = &""
var _settings: Node

@onready var _menu_rail: OfficeMenuRail = $MenuRail
@onready var _office_dressing: TextureRect = $OfficeDressing
@onready var _coffee_steam: MenuCoffeeSteam = $CoffeeSteam
@onready var _manager_stage: MenuManagerStage = $ManagerStage
@onready var _exit_memo: OfficeConfirmMemo = $ExitMemo


func _ready() -> void:
	resized.connect(_layout_stage)
	_play_menu_music()
	_menu_rail.action_selected.connect(_activate_menu_action)
	_menu_rail.click_requested.connect(_play_button_click)
	_exit_memo.click_requested.connect(_play_button_click)
	_exit_memo.cancelled.connect(_close_exit_memo)
	_exit_memo.confirmed.connect(_clock_out)
	_follow_user_settings()
	_layout_stage()
	_menu_rail.focus_first_action()


func _input(event: InputEvent) -> void:
	match input_device_of(event):
		InputDevice.JOYPAD:
			_menu_rail.set_walk_hint_visible(false)
		InputDevice.KEYBOARD_MOUSE:
			_menu_rail.set_walk_hint_visible(true)


func _unhandled_input(event: InputEvent) -> void:
	if not _exit_memo.is_open() and event.is_action_pressed(&"ui_cancel", false, true):
		get_viewport().set_input_as_handled()
		_play_button_click()
		_open_exit_memo()


## Which kind of device event shows the player is using. Joypad counts only for a button
## press or a stick push past AXIS_THRESHOLD; keyboard and mouse for a key or button press
## or any mouse motion. Everything else is NONE.
static func input_device_of(event: InputEvent) -> InputDevice:
	if event is InputEventJoypadButton:
		return InputDevice.JOYPAD if event.is_pressed() else InputDevice.NONE
	if event is InputEventJoypadMotion:
		var push := absf((event as InputEventJoypadMotion).axis_value)
		return InputDevice.JOYPAD if push > AXIS_THRESHOLD else InputDevice.NONE
	if event is InputEventMouseMotion:
		return InputDevice.KEYBOARD_MOUSE
	if event is InputEventKey or event is InputEventMouseButton:
		return InputDevice.KEYBOARD_MOUSE if event.is_pressed() else InputDevice.NONE
	return InputDevice.NONE


## Called when the settings surface hands control back, so SETTINGS has focus again.
func return_from_settings() -> void:
	if not _menu_rail.focus_action(SETTINGS_ACTION):
		_menu_rail.focus_first_action()


func _activate_menu_action(action: StringName) -> void:
	match action:
		EXIT_ACTION:
			_open_exit_memo()
		SETTINGS_ACTION:
			_open_settings()
		_:
			if MENU_MESSAGES.has(action):
				_menu_rail.set_status(MENU_MESSAGES[action])


## The settings surface (docs/ux/settings.md) opens here once it exists. Until then
## OfficeMenuRail.settings_available keeps SETTINGS hidden, so this is never reached.
func _open_settings() -> void:
	pass


func _open_exit_memo() -> void:
	if _exit_memo.is_open():
		return
	_memo_return_action = _menu_rail.focused_action()
	# Only one UI animation at a time: the memo wins.
	_menu_rail.finish_status_motion()
	_menu_rail.set_actions_focusable(false)
	_manager_stage.set_player_input_enabled(false)
	_exit_memo.open()


func _close_exit_memo() -> void:
	_menu_rail.set_actions_focusable(true)
	_manager_stage.set_player_input_enabled(true)
	if _memo_return_action.is_empty() or not _menu_rail.focus_action(_memo_return_action):
		_menu_rail.focus_action(EXIT_ACTION)


func _clock_out() -> void:
	get_tree().quit()


func _follow_user_settings() -> void:
	# Previews and tests may run without the autoload; the menu then uses its defaults.
	_settings = get_node_or_null(^"/root/UserSettings")
	if _settings == null:
		return
	_settings.connect(&"setting_changed", _on_setting_changed)
	_apply_reduce_motion()
	_apply_large_text()


func _on_setting_changed(key: StringName) -> void:
	match key:
		&"reduce_motion":
			_apply_reduce_motion()
		&"large_text":
			_apply_large_text()


func _apply_reduce_motion() -> void:
	var enabled: bool = _settings.get(&"reduce_motion")
	_coffee_steam.set_reduced_motion(enabled)
	_menu_rail.set_reduced_motion(enabled)
	_exit_memo.set_reduced_motion(enabled)


func _apply_large_text() -> void:
	var enabled: bool = _settings.get(&"large_text")
	_menu_rail.set_large_text(enabled)
	_exit_memo.set_large_text(enabled)


## The office art covers the stage without stretching: scaled to fill it, centred across
## and aligned to the bottom so the floor stays in view on wide screens. The staff stand on
## the art's floor, so their stage spans the art's height and the visible width.
func _layout_stage() -> void:
	var stage_width := maxf(size.x - RAIL_WIDTH, 1.0)
	var art_scale := maxf(stage_width / BACKDROP_SIZE.x, size.y / BACKDROP_SIZE.y)
	var art_size := BACKDROP_SIZE * art_scale
	var art_position := Vector2(RAIL_WIDTH + (stage_width - art_size.x) * 0.5, size.y - art_size.y)
	_office_dressing.position = art_position
	_office_dressing.size = art_size
	_manager_stage.position = Vector2(RAIL_WIDTH, art_position.y)
	_manager_stage.size = Vector2(stage_width, art_size.y)
	_coffee_steam.scale = Vector2.ONE * art_scale
	_coffee_steam.position = art_position + STEAM_ORIGIN * art_scale


func _play_menu_music() -> void:
	var music_stream := $MenuMusic.stream as AudioStreamWAV
	if music_stream != null:
		# The import leaves loop_end at 0, and a forward loop that ends at frame 0 stops
		# playback at once, so loop the whole track.
		music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		music_stream.loop_begin = 0
		music_stream.loop_end = roundi(music_stream.get_length() * music_stream.mix_rate)
	$MenuMusic.play()


func _play_button_click() -> void:
	$ButtonClickSfx.stop()
	$ButtonClickSfx.play()
