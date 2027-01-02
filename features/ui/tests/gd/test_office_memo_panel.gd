extends SceneTree

const Preview = preload("res://features/ui/scenes/ui/previews/office_memo_preview.tscn")
const Loader = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")
const TaskSkin = preload("res://features/ui/scripts/ui/learning_task_skin.gd")
const ACT_PHASES := ["READ", "ACT", "RUN", "CHECK"]
const DEBUG_PHASES := ["WATCH", "FIND", "FIX", "ACT", "RUN", "CHECK"]

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, context: String) -> void:
	if not condition:
		_failed = true
		push_error(context)


func _run() -> void:
	# Use the project's viewport dimensions instead of the square headless window.
	if DisplayServer.get_name() == "headless":
		root.size = root.content_scale_size
	var preview := Preview.instantiate()
	root.add_child(preview)
	var hud := preview.get_node("HUD")
	var snippet := hud.get_node("%Snippet")
	var selectors := preview.get_node("Dock/Panel/Controls/Selectors")
	await _settle()
	_check(hud.floor_id == 1 and hud.challenge_id == 1, "Campaign start")
	_check(hud.get_node("%Challenge").text == "1 · Guest Area", "First title")
	_check(not hud.has_node("%Room"), "No duplicate room label")
	_check(hud.get_node("%Memo").visible, "Show the assignment on entry")
	_check(not preview.get_node("Dock").visible, "Debug selectors hidden")
	_check(selectors.get_child(0).item_count == 30, "Only campaign floors")
	_check(selectors.get_child(1).item_count == 4, "Four challenges per floor")
	_check(snippet.line_count() == 1, "Single assignment")
	_check(_source(snippet) == "guests = 0", "First Python snippet")
	_check(hud.get_global_rect().encloses(snippet.get_global_rect()), "First snippet fits")
	var memo_rect: Rect2 = hud.get_node("%Memo").get_global_rect()
	_check(memo_rect.end.y <= snippet.global_position.y, "Memo above code")
	_check(hud.get_node("%Run").disabled and hud.get_node("%Undo").disabled, "No steps")
	await _capture("sidebar")
	_check_tabs(hud, snippet)
	hud.get_node("%Handle").pressed.emit()
	await create_timer(0.3).timeout
	_check(hud.collapsed and absf(hud.position.x + hud.size.x) < 1, "Fold sidebar")
	hud.get_node("%Handle").pressed.emit()
	await create_timer(0.3).timeout
	_check(not hud.collapsed and absf(hud.position.x) < 1, "Reopen sidebar")
	hud.get_node("%Handle").pressed.emit()
	await create_timer(0.3).timeout
	_press_key(KEY_TAB)
	await create_timer(0.3).timeout
	_check(not hud.collapsed and absf(hud.position.x) < 1, "Tab reopens the sidebar")
	_press_key(KEY_TAB)
	_check(not hud.collapsed, "Tab leaves the open sidebar visible")
	hud.get_node("%Intro").pressed.emit()
	_check(not hud.get_node("%Memo").visible, "Dismiss memo")
	hud.get_node("%Intro").pressed.emit()
	_check(hud.get_node("%Memo").visible, "Intro opens the memo")
	hud.set_steps(PackedStringArray(["Write a value"]))
	_check(not hud.get_node("%Run").disabled, "Enable Run with steps")
	_check_notes(hud)
	var requests: Array[StringName] = []
	hud.action_requested.connect(func(action): requests.append(action))
	_click(hud.get_node("%Menu"))
	_check(requests == [&"Menu"], "Menu request reaches the host")
	_check(not preview.get_node("Dock").visible, "Menu cannot open debug controls")
	_press_key(KEY_F2)
	_check(preview.get_node("Dock").visible, "F2 opens selectors")
	await _settle()
	var dock := preview.get_node("Dock/Panel") as Control
	_check(not dock.get_global_rect().intersects(hud.get_global_rect()), "No HUD overlap")
	_select(selectors.get_child(1), 1)
	_check(hud.challenge_id == 2 and _source(snippet) == "badges = 2", "Second task")
	await _check_phase_picker(hud, selectors)
	_press_key(KEY_F2)
	_check(not preview.get_node("Dock").visible, "F2 hides selectors")
	await _settle()
	_check(hud.floor_id == 1 and hud.challenge_id == 1, "Campaign start")
	_check(hud.get_node("%Memo").visible and hud.get_node("%Run").disabled, "Reset HUD")
	_check(snippet.active_line == 1, "Initial highlight")
	_check(hud.get_node("%Action").text == "Act out line 1", "Initial instruction")
	_check(snippet.size.y > 60, "Code card height")
	_check(hud.size.x <= root.get_visible_rect().size.x * 0.29, "Sidebar width")
	await _capture("guest-area")
	_select(selectors.get_child(0), 29)
	_select(selectors.get_child(1), 2)
	_select(selectors.get_child(2), 1)
	snippet.get_node("Content/Tabs/JS").pressed.emit()
	_check(hud.language_id == "javascript", "JS tab")
	_check(hud.floor_id == 30 and hud.challenge_id == 3 and hud.phase == "ACT", "Tab state")
	await _settle()
	_select(selectors.get_child(3), snippet.line_count() - 1)
	await _settle()
	_check(snippet.active_line == snippet.line_count(), "Line navigation")
	_check(selectors.get_child(3).item_count == snippet.line_count(), "Line selector")
	await _capture("recursive-records")
	snippet.get_node("Content/Tabs/TS").pressed.emit()
	_check(hud.language_id == "typescript" and snippet.active_line == 1, "TS tab")
	_check(hud.floor_id == 30 and hud.challenge_id == 3 and hud.phase == "ACT", "TS state")
	_check(_source(snippet) == Loader.load_challenge(30, 3, "typescript").code, "TS source")
	_check(selectors.get_child(3).item_count == snippet.line_count(), "TS line selector")
	snippet.get_node("Content/Tabs/Python").pressed.emit()
	_check(hud.language_id == "python" and snippet.active_line == 1, "Reset after switch")
	hud.highlight_line(999)
	_check(snippet.active_line == 0, "Invalid highlight")
	hud.set_phase("check")
	_check(hud.get_node("%Action").text == "Check your result", "Check phase")
	await _check_listings(hud, snippet)
	_check(not hud.load_challenge(31, 1), "Reject missing floor")
	_check(not hud.visible and snippet.line_count() == 0, "Clear outdated content")
	_check(hud.get_node("%Phases").get_child_count() == 0, "Clear outdated phases")
	preview.queue_free()
	await process_frame
	if not _failed:
		print("Office memo: PASS (360 listings, language tabs, preview controls, state changes)")
	quit(1 if _failed else 0)


func _check_tabs(hud: Node, snippet: Node) -> void:
	var tabs := snippet.get_node("Content/Tabs")
	_check(tabs.get_node("Code").text == "CODE", "Code heading")
	_check(hud.language_id == "python" and tabs.get_node("Python").button_pressed, "Default")
	var languages := {"JS": "javascript", "TS": "typescript", "Python": "python"}
	for label in languages:
		var button := tabs.get_node(label) as Button
		_check(button.text == label, "Tab label " + label)
		_check(snippet.get_global_rect().encloses(button.get_global_rect()), "Tab fits " + label)
		_click(button)
		_check(hud.language_id == languages[label], "Selected " + label)
		_check(_source(snippet) == Loader.load_level(1, languages[label]).code, "Listing " + label)
		for other in languages:
			_check(tabs.get_node(other).button_pressed == (other == label), "Active " + label)


func _check_phase_picker(hud: Node, selectors: Node) -> void:
	var floor_picker := selectors.get_child(0) as OptionButton
	var challenge := selectors.get_child(1) as OptionButton
	var picker := selectors.get_child(2) as OptionButton
	var action := hud.get_node("%Action") as Label
	_select(challenge, 3)
	_check(picker.item_count == 5 and picker.get_item_text(4) == "Explain", "Explain picker")
	_select(floor_picker, 7)
	_check(picker.item_count == 6 and picker.get_item_text(5) == "Check", "Debug picker")
	_check(picker.selected == 0 and action.text == "Watch the faulty run", "Start with Watch")
	hud.set_phase("explain")
	_check(hud.phase == "WATCH", "Reject unavailable phases")
	_select(picker, 1)
	_check(hud.phase == "FIND" and action.text == "Find the bug", "Find phase")
	_select(picker, 2)
	_check(hud.phase == "FIX" and action.text == "Fix the bug", "Fix phase")
	_select(floor_picker, 29)
	_check(picker.selected == 0 and hud.phase == "WATCH", "Reset on combined challenge")
	var options: Array[String] = []
	for i in range(picker.item_count):
		options.append(picker.get_item_text(i).to_upper())
	_check(options == DEBUG_PHASES + ["EXPLAIN"], "Combined picker")
	_select(picker, 6)
	_check(hud.phase == "EXPLAIN" and action.text == "Explain your result", "Explain phase")
	hud.set_language("typescript")
	_check(picker.selected == 6 and hud.phase == "EXPLAIN", "Keep Explain on language change")
	await _settle()
	_check_header_layout(hud)
	await _capture("debug-explain")
	hud.set_language("python")
	_select(floor_picker, 0)
	_select(challenge, 0)
	_check(picker.item_count == 4 and picker.selected == 0, "Reset picker for Guided")
	_check(hud.phase == "READ" and hud.phases == ACT_PHASES, "Reset Guided objectives")


func _check_header_layout(hud: Node) -> void:
	var header: Rect2 = hud.get_node("%Header").get_global_rect()
	var title := hud.get_node("%Challenge") as Label
	var phases := hud.get_node("%Phases") as HFlowContainer
	_check(hud.get_global_rect().encloses(header), "Header fits sidebar")
	_check(title.get_visible_line_count() == title.get_line_count(), "Long title fits")
	_check(title.get_global_rect().end.x <= hud.get_node("%Menu").global_position.x, "Menu fits")
	if root.get_visible_rect().size.x <= root.content_scale_size.x:
		_check(phases.get_line_count() > 1, "Seven phases wrap at the project viewport width")
	var links_top: float = hud.get_node("%Intro").global_position.y
	for chip in phases.get_children():
		_check(header.encloses(chip.get_global_rect()), "Chip fits header " + chip.text)
		_check(chip.get_global_rect().end.y <= links_top, "Links fit")
		var highlighted: bool = chip.get_theme_stylebox("normal").bg_color == TaskSkin.TAPE
		_check(highlighted == (chip.text == "EXPLAIN"), "Active chip " + chip.text)


func _check_header(hud: Node, data: Dictionary) -> void:
	var context := "Level %d (%s) " % [data.level_id, data.language_id]
	var title := "%d · %s" % [data.level_id, data.room_name]
	_check(hud.get_node("%Challenge").text == title, context + "title")
	_check(hud.get_node("%Concept").text == data.concept.trim_suffix("."), context + "concept")
	var expected := ACT_PHASES
	match data.level_id:
		32, 68:
			expected = DEBUG_PHASES
		100, 120:
			expected = DEBUG_PHASES + ["EXPLAIN"]
		_:
			if data.challenge_id == 4:
				expected = ACT_PHASES + ["EXPLAIN"]
	var displayed: Array[String] = []
	for chip in hud.get_node("%Phases").get_children():
		displayed.append(chip.text)
	_check(displayed == expected, context + "objective order")
	_check(hud.phase == expected[0], context + "initial phase")


func _check_listings(hud: Node, snippet: Node) -> void:
	_check(hud.load_challenge(1, 1, "javascript_typescript"), "Legacy picker ID")
	_check(snippet.get_node("Content/Tabs/JS").button_pressed, "Legacy picker selects JS")
	_check(_source(snippet) == "let guests = 0;", "Legacy picker shows JavaScript")
	_check(hud.load_challenge(26, 4, "typescript"), "Long memo and typed listing")
	await _settle()
	var scroll := snippet.get_node("Content/Scroll") as ScrollContainer
	_check(snippet.size.x <= hud.size.x, "Long listing fits sidebar width")
	hud.highlight_line(snippet.line_count())
	await _settle()
	var lines := scroll.get_node("Lines") as Control
	var last := lines.get_child(-1) as Control
	if lines.size.y > scroll.size.y:
		_check(scroll.scroll_vertical > 0, "Scroll to the final line")
	_check(last.get_global_rect().end.y <= scroll.get_global_rect().end.y + 1, "Last line fits")
	for level in range(1, Loader.LEVEL_COUNT + 1):
		for language in ["python", "javascript", "typescript"]:
			var data := Loader.load_level(level, language)
			_check(hud.load_challenge(data.floor_id, data.challenge_id, language), "Load level")
			_check_header(hud, data)
			_check(snippet.active_line == 1, "Reset on change")
			_check(hud.get_node("%Memo").is_visible_in_tree(), "Memo on entry")
			_check(hud.get_node("%Objective").text == data.objective, "Task objective")
			var memo_text: String = hud.get_node("%Instruction").text
			var pip_request := String(data.get("pip_request", ""))
			_check(memo_text.ends_with(data.instruction), "Memo text")
			_check(
				pip_request.is_empty() or memo_text.contains(pip_request),
				"Memo shows Pip's request"
			)
			_check(_source(snippet) == data.code, "Source at level %d %s" % [level, language])
			if level <= 4:
				_check(snippet.line_count() == 1, "One line per beginner task")
		await process_frame


func _source(snippet: Node) -> String:
	var displayed := PackedStringArray()
	for row in snippet.get_node("Content/Scroll/Lines").get_children():
		displayed.append(row.get_child(0).get_child(1).get_parsed_text())
	return "\n".join(displayed)


func _click(button: Button) -> void:
	var event := InputEventMouseButton.new()
	event.position = button.get_global_rect().get_center()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)


func _check_notes(hud: Node) -> void:
	var memo := hud.get_node("%Memo")
	var title := hud.get_node("%Objective")
	var body := hud.get_node("%Instruction")
	var objective: String = title.text
	var instruction: String = body.text
	hud.get_node("%Help").pressed.emit()
	_check(memo.visible and title.text == "Sidebar controls", "Help")
	hud.get_node("%Lesson").pressed.emit()
	_check(title.text == "Variables and assignment" and body.text == instruction, "Lesson")
	hud.get_node("%Notebook").pressed.emit()
	_check(body.text == "Write a value", "Notebook")
	hud.get_node("%Hint").pressed.emit()
	_check(body.text == objective, "Hint")
	hud.get_node("%Intro").pressed.emit()
	_check(memo.visible and body.text == instruction, "Restore intro")
	hud.get_node("%Intro").pressed.emit()
	_check(not memo.visible, "Close intro")


func _press_key(keycode: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = keycode
	key.pressed = true
	root.push_input(key)
	key.pressed = false
	root.push_input(key)


func _select(picker: OptionButton, index: int) -> void:
	picker.select(index)
	picker.item_selected.emit(index)


func _settle() -> void:
	for i in range(8):
		await process_frame


func _capture(title: String) -> void:
	if "--screenshots" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var path := "user://%s.png" % title
		var frame := root.get_texture().get_image()
		var region := Rect2i(0, 0, ceili(frame.get_width() * 0.32), frame.get_height())
		_check(frame.get_region(region).save_png(path) == OK, "Save screenshot")
		print(ProjectSettings.globalize_path(path))
