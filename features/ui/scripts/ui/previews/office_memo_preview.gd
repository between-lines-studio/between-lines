extends Control
## Run with F6. F2 toggles the preview selectors without changing player progress.

const Loader = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")
const TaskSkin = preload("res://features/ui/scripts/ui/learning_task_skin.gd")
const SAMPLE := {
	"floor_id": 0,
	"challenge_id": 0,
	"level_id": 1,
	"mode": "Clock In",
	"room_name": "Break Room",
	"concept": "Variables",
	"objective": "Label the coffee jar.",
	"instruction": "Write coffee's value on the coffee jar.",
	"python": "coffee = 2",
	"javascript_typescript": "let coffee = 2;",
}

@onready var _hud := $HUD
@onready var _selectors := $Dock/Panel/Controls/Selectors
@onready var _status := $Dock/Panel/Controls/Status
@onready var _floor := _picker("Floor", Loader.FLOOR_COUNT)
@onready var _challenge := _picker("Challenge", Loader.CHALLENGES_PER_FLOOR)
@onready var _phase := _picker("", 0)
@onready var _line := _picker("Line", 0)


func _ready() -> void:
	var panel := TaskSkin.panel_style(&"sidebar")
	panel.set_content_margin_all(18)
	panel.set_corner_radius_all(12)
	$Dock/Panel.add_theme_stylebox_override("panel", panel)
	for title in _hud.PHASES:
		_phase.add_item(title.capitalize())
	_floor.item_selected.connect(_refresh)
	_challenge.item_selected.connect(_refresh)
	_phase.item_selected.connect(func(i): _hud.set_phase(_hud.PHASES[i]))
	_line.item_selected.connect(func(i): _hud.highlight_line(i + 1))
	_hud.language_changed.connect(_refresh_lines)
	_hud.get_node("%Handle").pressed.connect($Dock.hide)
	_floor.add_item("Sample")
	_floor.select(Loader.FLOOR_COUNT)
	_refresh(0)


func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or _hud.collapsed or not event is InputEventKey:
		return
	if event.keycode == KEY_F2 and event.pressed and not event.echo:
		$Dock.visible = not $Dock.visible
		get_viewport().set_input_as_handled()


func _picker(title: String, count: int) -> OptionButton:
	var picker := OptionButton.new()
	picker.custom_minimum_size = Vector2(150 if title == "Challenge" else 120, 38)
	picker.tooltip_text = title if title else "Phase"
	picker.get_popup().max_size = Vector2i(0, 340)
	for i in range(count):
		picker.add_item("%s %d" % [title, i + 1])
	TaskSkin.apply_button(picker, &"secondary")
	for state in [&"normal", &"pressed", &"hover"]:
		picker.get_theme_stylebox(state).content_margin_left = 10
	_selectors.add_child(picker)
	return picker


func _refresh(_index: int) -> void:
	var room: int = _floor.selected + 1
	var challenge: int = _challenge.selected + 1
	_challenge.disabled = room > Loader.FLOOR_COUNT
	if _challenge.disabled:
		_challenge.select(0)
		_hud.show_example(SAMPLE)
		_status.text = "SAMPLE    /    F2 to hide"
	elif _hud.load_challenge(room, challenge):
		var level := (room - 1) * Loader.CHALLENGES_PER_FLOOR + challenge
		_status.text = "LEVEL %d OF %d    /    F2 to hide" % [level, Loader.LEVEL_COUNT]
	else:
		_status.text = "Challenge unavailable"
		return
	_phase.select(0)
	_refresh_lines(_hud.language_id)


func _refresh_lines(_language: String) -> void:
	_line.clear()
	for i in range(_hud.get_node("%Snippet").line_count()):
		_line.add_item("Line %d" % (i + 1))
