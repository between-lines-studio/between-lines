extends Control

const EXIT_ACTION := &"exit"
const MENU_MESSAGES: Dictionary[StringName, String] = {
	&"how_to_play": "Read the evidence, rebuild the Work Queue, and watch Pip run it.",
}

## The rail action a screen that returns here wants focused. Cleared once used.
static var focus_on_open: StringName = &""

## Left and Down from the top bar lead back to this rail button.
var _last_rail_action: StringName = &""
var _settings: Node

@onready var _menu_rail: OfficeMenuRail = $MenuRail
@onready var _top_bar: OfficeMenuTopBar = $TopBar
@onready var _profile_card: OfficeProfileCard = $ProfileCard
@onready var _coffee_steam: MenuCoffeeSteam = $Stage/Desk/CoffeeSteam
@onready var _exit_memo: OfficeConfirmMemo = $ExitMemo
@onready var _settings_memo: OfficeSettingsMemo = $SettingsMemo
@onready var _status_note: OfficeStatusNote = $StatusNote
@onready var _overlays: MenuOverlays = $Overlays
@onready var _profile_flow: MenuProfileFlow = $ProfileFlow
@onready var _scene_exit: MenuSceneExit = $SceneExit


func _ready() -> void:
	resized.connect(_overlays.anchor_panels)
	_play_menu_music()
	_menu_rail.action_selected.connect(_activate_menu_action)
	_menu_rail.click_requested.connect(_play_button_click)
	_menu_rail.action_focused.connect(_on_rail_focused)
	_top_bar.click_requested.connect(_play_button_click)
	_overlays.click_requested.connect(_play_button_click)
	_exit_memo.confirmed.connect(_clock_out)
	_profile_flow.profile_changed.connect(_link_focus)
	_profile_flow.level_map_requested.connect(_scene_exit.open_level_map)
	_scene_exit.leaving.connect(_status_note.hide_note)
	_scene_exit.failed.connect(_overlays.show_status)
	_follow_user_settings()
	_profile_flow.start()
	_link_focus()
	_menu_rail.focus_first_action()
	if not focus_on_open.is_empty():
		_menu_rail.focus_action(focus_on_open)
		focus_on_open = &""


func _input(event: InputEvent) -> void:
	OfficeUiStyle.track_focus_ring(event, get_tree())
	var device := OfficeControlHints.device_of(event)
	if device != OfficeControlHints.InputDevice.NONE:
		OfficeControlHints.last_device = device
		_settings_memo.set_input_device(device)


func _unhandled_input(event: InputEvent) -> void:
	# Open panels and memos handle Esc and B themselves.
	if _overlays.is_any_open():
		return
	if event.is_action_pressed(&"ui_cancel", false, true):
		get_viewport().set_input_as_handled()
		_play_button_click()
		_overlays.open_exit_memo()


func _activate_menu_action(action: StringName) -> void:
	match action:
		EXIT_ACTION:
			_overlays.open_exit_memo()
		OfficeMenuRail.NEW_GAME_ACTION:
			_profile_flow.request_level_map()
		OfficeMenuRail.CONTINUE_ACTION:
			_scene_exit.continue_floor(_profile_flow.active_profile())
		_:
			if MENU_MESSAGES.has(action):
				_overlays.show_status(MENU_MESSAGES[action])


func _clock_out() -> void:
	get_tree().quit()


## Right and Tab past the last rail button reach the bar's first item; Left from the chip,
## Down from any item and Tab past the gear come back.
func _link_focus() -> void:
	var rail_buttons := _menu_rail.visible_buttons()
	if rail_buttons.is_empty():
		return
	var first_item := _top_bar.first_item()
	var gear := _top_bar.item(OfficeMenuTopBar.SETTINGS_ITEM)
	_menu_rail.set_outer_links(first_item, first_item, gear)
	var return_button := _menu_rail.shown_button(_last_rail_action)
	if return_button == null:
		return_button = _menu_rail.primary_button()
	_top_bar.set_rail_links(return_button, rail_buttons[0], rail_buttons[-1])


func _on_rail_focused(action: StringName) -> void:
	_last_rail_action = action
	_link_focus()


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
	_scene_exit.set_reduced_motion(enabled)
	_overlays.set_reduced_motion(enabled)


func _apply_large_text() -> void:
	var enabled: bool = _settings.get(&"large_text")
	_menu_rail.set_large_text(enabled)
	_top_bar.set_large_text(enabled)
	_profile_card.set_large_text(enabled)
	_overlays.set_large_text(enabled)


func _play_menu_music() -> void:
	var music_stream := $MenuMusic.stream as AudioStreamWAV
	if music_stream != null:
		# The import leaves loop_end at 0, which would stop a forward loop at once.
		music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		music_stream.loop_begin = 0
		music_stream.loop_end = roundi(music_stream.get_length() * music_stream.mix_rate)
	$MenuMusic.play()


func _play_button_click() -> void:
	$ButtonClickSfx.stop()
	$ButtonClickSfx.play()
