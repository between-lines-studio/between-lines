extends Control
## Mount under a full-viewport Control and call load_challenge after ready.
## The host owns progression and execution. Line numbers are one-based.

signal action_requested(action: StringName)
signal speed_changed(multiplier: int)
signal language_changed(language_id: String)

const Loader = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")
const TaskSkin = preload("res://features/ui/scripts/ui/learning_task_skin.gd")
const Languages = preload("res://features/learning/resources/language_activities.gd")
const PHASE_PROMPTS := {
	"WATCH": "Watch the faulty run",
	"FIND": "Find the bug",
	"FIX": "Fix the bug",
	"CHECK": "Check your result",
	"EXPLAIN": "Explain your result",
}

var collapsed := false
var floor_id := 0
var challenge_id := 0
var language_id := Languages.PYTHON
var phases: Array[String] = []
var phase := ""
var _slide: Tween
var _speed := 1
var _objective := ""
var _instruction := ""
var _open_note: StringName = &""


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#61432c"))
	for x in range(0, int(size.x), 8):
		draw_rect(Rect2(x, 0, 4, size.y), Color("#42291426"))
		draw_rect(Rect2(x, 0, 1, size.y), Color("#edb6720a"))
	draw_line(Vector2(size.x - 1, 0), size - Vector2.RIGHT, Color("#362414"), 2)


func _ready() -> void:
	resized.connect(_resize_panel)
	var header := TaskSkin.panel_style(&"sidebar")
	header.bg_color = Color("#3c2919")
	header.border_color = Color("#916841")
	header.set_corner_radius_all(12)
	header.set_content_margin_all(12)
	header.content_margin_top = 8
	%Header.add_theme_stylebox_override("panel", header)
	var paper := TaskSkin.panel_style(&"paper")
	paper.set_content_margin_all(14)
	%Memo.add_theme_stylebox_override("panel", paper)
	%Snippet.language_requested.connect(set_language)
	_setup_controls()
	clear_challenge()


func load_challenge(room: int, challenge: int, language: String = language_id) -> bool:
	var data := Loader.load_challenge(room, challenge, language)
	if data.is_empty():
		clear_challenge()
		return false
	_display(data, language)
	return true


func _display(data: Dictionary, language: String) -> void:
	floor_id = data.floor_id
	challenge_id = data.challenge_id
	language_id = language
	%Challenge.text = "%d · %s" % [data.level_id, data.room_name]
	%Concept.text = data.concept.trim_suffix(".")
	set_steps([])
	_objective = data.objective
	var pip_request := String(data.get("pip_request", ""))
	_instruction = (
		'Pip: "%s"\n\n%s' % [pip_request, data.instruction]
		if not pip_request.is_empty()
		else String(data.instruction)
	)
	_show_note(&"Intro")
	%Snippet.show_code(data.code, language)
	_build_phases(data.mode)
	$Margin/Scroll.scroll_vertical = 0
	show()


func set_language(language: String) -> void:
	if language == language_id:
		return
	var source: String = Loader.load_challenge(floor_id, challenge_id, language).get("code", "")
	if source.is_empty():
		return
	language_id = language
	%Snippet.show_code(source, language)
	_update_action()
	language_changed.emit(language)


func highlight_line(number: int, state: StringName = &"active") -> void:
	%Snippet.highlight_line(number, state)
	_update_action()


func _clear_phases() -> void:
	phase = ""
	phases.clear()
	for chip in %Phases.get_children():
		%Phases.remove_child(chip)
		chip.queue_free()


func _build_phases(mode: String) -> void:
	_clear_phases()
	if mode.contains("Debug"):
		phases.append_array(["WATCH", "FIND", "FIX"])
	else:
		phases.append("READ")
	phases.append_array(["ACT", "RUN", "CHECK"])
	if mode.contains("Explain"):
		phases.append("EXPLAIN")
	for title in phases:
		var chip := Label.new()
		chip.text = title
		chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chip.add_theme_font_size_override("font_size", 12)
		chip.add_theme_font_override("font", %Action.get_theme_font("font"))
		%Phases.add_child(chip)
	set_phase(phases[0])


func set_phase(value: String) -> void:
	if value.to_upper() not in phases:
		return
	phase = value.to_upper()
	for chip in %Phases.get_children():
		var current: bool = chip.text == phase
		var style := StyleBoxFlat.new()
		style.bg_color = TaskSkin.TAPE if current else Color("#322113")
		style.border_color = TaskSkin.TAPE if current else Color("#90643a")
		style.set_border_width_all(1)
		style.set_corner_radius_all(16)
		style.set_content_margin_all(2)
		style.content_margin_left = 7
		style.content_margin_right = 7
		chip.add_theme_stylebox_override("normal", style)
		chip.add_theme_color_override("font_color", TaskSkin.INK if current else Color("#ead8b5"))
	_update_action()


func _update_action() -> void:
	var line: int = %Snippet.active_line
	if phase in PHASE_PROMPTS:
		%Action.text = PHASE_PROMPTS[phase]
	elif line > 0:
		%Action.text = ("Run line " if phase == "RUN" else "Act out line ") + str(line)
	else:
		%Action.text = "Read the memo"


func clear_challenge() -> void:
	_objective = ""
	_instruction = ""
	_open_note = &""
	%Memo.hide()
	set_steps([])
	floor_id = 0
	challenge_id = 0
	_clear_phases()
	%Snippet.show_code("", language_id)
	for label in [%Concept, %Challenge, %Objective, %Instruction, %Action]:
		label.text = ""
	hide()


func _setup_controls() -> void:
	for button in [
		%Menu, %Help, %Intro, %Lesson, %Notebook, %Undo, %Reset, %Hint, %Run, %Speed, %Handle
	]:
		var fill := Color("#5b4029")
		if button in [%Menu, %Help, %Speed, %Handle]:
			fill = Color("#906b42")
		elif button == %Hint:
			fill = TaskSkin.INFO_BLUE
		elif button == %Run:
			fill = TaskSkin.STAMP_RED
		var style := StyleBoxFlat.new()
		style.bg_color = fill
		style.border_color = fill.darkened(0.42)
		style.set_corner_radius_all(12 if button == %Run else 7)
		style.set_border_width_all(2)
		style.shadow_size = 2
		style.shadow_offset = Vector2(0, 2)
		style.shadow_color = Color("#23160a99")
		button.add_theme_stylebox_override("normal", style)
		var hover := style.duplicate() as StyleBoxFlat
		hover.bg_color = fill.lightened(0.12)
		button.add_theme_stylebox_override("hover", hover)
		var pressed := style.duplicate() as StyleBoxFlat
		pressed.bg_color = fill.darkened(0.18)
		button.add_theme_stylebox_override("pressed", pressed)
		var disabled := style.duplicate() as StyleBoxFlat
		disabled.bg_color = Color("#6c392f") if button == %Run else Color("#3c3327")
		disabled.border_color = Color("#fae6c9") if button == %Run else Color("#201a13")
		disabled.set_border_width_all(3 if button == %Run else 2)
		button.add_theme_stylebox_override("disabled", disabled)
		button.add_theme_color_override("font_color", TaskSkin.CREAM)
		button.add_theme_color_override(
			"font_disabled_color", Color("#b69381") if button == %Run else Color("#968b79")
		)
	for button in [%Menu, %Help, %Intro, %Lesson, %Notebook, %Undo, %Reset, %Hint, %Run]:
		button.pressed.connect(_request.bind(button.name))
	%Handle.pressed.connect(toggle_panel)
	%Speed.pressed.connect(_cycle_speed)
	%Menu.tooltip_text = "Menu"
	%Help.tooltip_text = "Help"
	%Speed.tooltip_text = "Playback speed"


func _request(action: StringName) -> void:
	if action in [&"Intro", &"Help", &"Lesson", &"Notebook", &"Hint"]:
		if _open_note == action:
			%Memo.hide()
			_open_note = &""
		else:
			_show_note(action)
	action_requested.emit(action)


func _show_note(action: StringName) -> void:
	_open_note = action
	%Objective.text = _objective
	%Instruction.text = _instruction
	match action:
		&"Help":
			%Objective.text = "Sidebar controls"
			%Instruction.text = "Intro shows your task. Switch tabs to compare code. H opens a hint."
		&"Lesson":
			%Objective.text = %Concept.text
		&"Notebook":
			%Objective.text = "Your steps"
			%Instruction.text = %Steps.text
		&"Hint":
			%Objective.text = %Concept.text
			%Instruction.text = _objective
	%Memo.show()


func _input(event: InputEvent) -> void:
	if not collapsed or not is_visible_in_tree() or not event is InputEventKey:
		return
	if (
		event.keycode == KEY_TAB
		and event.pressed
		and not event.echo
		and not event.get_modifiers_mask()
	):
		get_viewport().set_input_as_handled()
		toggle_panel()


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and not collapsed and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_H and not event.get_modifiers_mask():
			_request(&"Hint")
			get_viewport().set_input_as_handled()


func _cycle_speed() -> void:
	_speed = 1 if _speed == 4 else _speed * 2
	%Speed.text = "%d×" % _speed
	speed_changed.emit(_speed)


## Player actions come from the office controller, never from the answer key.
func set_steps(steps: PackedStringArray) -> void:
	%Steps.text = "No steps yet" if steps.is_empty() else "\n".join(steps)
	if _open_note == &"Notebook":
		%Instruction.text = %Steps.text
	for button in [%Undo, %Reset, %Run]:
		button.disabled = steps.is_empty()


func toggle_panel() -> void:
	collapsed = not collapsed
	%Handle.text = "▶" if collapsed else "◀"
	if _slide:
		_slide.kill()
	_slide = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_slide.tween_property(self, "position:x", -size.x if collapsed else 0.0, 0.22)


func _resize_panel() -> void:
	queue_redraw()
	if collapsed:
		position.x = -size.x
