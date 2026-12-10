extends Control

const PANEL_BASE_WIDTH := 380.0
const BACKDROP_SIZE := Vector2(920.0, 720.0)
## Coworker shoe line as a fraction of the 192x256 character art.
const COWORKER_FOOT_RATIO := 0.965
## Coworkers draw on either side of the manager stage, which sits at z_index 1.
const COWORKER_BEHIND_Z := 0
const COWORKER_IN_FRONT_Z := 2

const MENU_MESSAGES := {
	&"play": "The first request is still in the works.",
	&"levels": "The level folders are still empty.",
	&"how_to_play": "Read the evidence, rebuild the Work Queue, and watch Pip run it.",
	&"achievements": "No stamps in the achievement file yet.",
	&"about": "A ByteWorks puzzle game about reading code through its results.",
}

@onready var _menu_rail: OfficeMenuRail = $MenuRail
@onready var _pip: MenuCharacterMotion = $PipMenu
@onready var _ana: MenuCharacterMotion = $AnaMenu
@onready var _coffee_steam: MenuCoffeeSteam = $CoffeeSteam
@onready var _manager_stage: MenuManagerStage = $ManagerStage


func _ready() -> void:
	resized.connect(_layout_menu)
	_play_menu_music()
	_menu_rail.action_selected.connect(_activate_menu_action)
	_menu_rail.click_requested.connect(_play_button_click)
	_layout_menu()
	_menu_rail.focus_first_action()


func _process(_delta: float) -> void:
	var manager_foot_y := _manager_stage.position.y + _manager_stage.get_foot_y()
	for coworker: MenuCharacterMotion in [_pip, _ana]:
		var in_front := coworker.get_rest_y(COWORKER_FOOT_RATIO) > manager_foot_y
		coworker.z_index = COWORKER_IN_FRONT_Z if in_front else COWORKER_BEHIND_Z


func _layout_menu() -> void:
	if not is_instance_valid(_menu_rail):
		return
	var scale_factor := clampf(minf(size.y / 720.0, size.x / 1280.0), 0.72, 1.3)
	var panel_width := clampf(PANEL_BASE_WIDTH * scale_factor, 318.0, size.x * 0.43)
	var stage_width := maxf(size.x - panel_width, 1.0)
	$OfficeDressing.position = Vector2(panel_width, 0.0)
	$OfficeDressing.size = Vector2(stage_width, size.y)
	_manager_stage.position = $OfficeDressing.position
	_manager_stage.size = $OfficeDressing.size
	var figure_size := Vector2(176.0, 235.0) * scale_factor
	_pip.set_rest_pose(Vector2(panel_width + stage_width * 0.14, size.y * 0.51), figure_size)
	_ana.set_rest_pose(Vector2(panel_width + stage_width * 0.60, size.y * 0.50), figure_size)
	_coffee_steam.scale = Vector2(stage_width / BACKDROP_SIZE.x, size.y / BACKDROP_SIZE.y)
	_coffee_steam.position = Vector2(
		panel_width + 356.0 * stage_width / BACKDROP_SIZE.x, 434.0 * size.y / BACKDROP_SIZE.y
	)
	_menu_rail.apply_layout(size, panel_width)


func _activate_menu_action(action: StringName) -> void:
	if action == &"exit":
		get_tree().quit()
		return
	if MENU_MESSAGES.has(action):
		_menu_rail.set_status(MENU_MESSAGES[action])


func _play_menu_music() -> void:
	var music_stream := $MenuMusic.stream as AudioStreamWAV
	if music_stream != null:
		music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	$MenuMusic.play()


func _play_button_click() -> void:
	$ButtonClickSfx.stop()
	$ButtonClickSfx.play()
