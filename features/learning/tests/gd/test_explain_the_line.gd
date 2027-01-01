extends SceneTree
## Exercise the Explain preview with the original office selectors, memo and language tabs.

const Preview = preload("res://features/ui/scenes/ui/previews/explain_the_line_preview.tscn")
const Loader = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")
const Catalog = preload("res://features/learning/resources/line_explanations.tres")
const Session = preload("res://features/learning/scripts/learning/explanation_session.gd")
const LANGUAGES := ["python", "javascript", "typescript"]

var _failed := false
var _preview := Preview.instantiate()
var _hud := _preview.get_node("HUD")
var _card := _preview.get_node("%ExplanationCard")
var _dock := _preview.get_node("Dock") as Control
var _selectors := _dock.get_node("Panel/Controls/Selectors") as GridContainer


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, context: String) -> void:
	if not ok:
		_failed = true
		push_error(context)


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		root.size = root.content_scale_size
	elif "--full-hd" in OS.get_cmdline_user_args():
		# Windows can subtract the title bar from a requested 1080p window.
		root.borderless = true
		root.size = Vector2i(1920, 1080)
	root.add_child(_preview)
	await _settle()
	_check(_card.visible and _hud.phase == "EXPLAIN", "F6 opens the first question")
	_check(not _dock.visible and _selectors.columns == 2, "Original F2 layout starts hidden")
	_check(_card.get_theme_stylebox("panel") is StyleBoxTexture, "Paper texture from the theme")
	_check_targets()
	await _check_controls()
	await _check_office_flow()
	await _check_campaign()
	_preview.queue_free()
	await process_frame
	if not _failed:
		print("Explain the Line: PASS (84 listings, 252 answers, feedback and navigation)")
	quit(1 if _failed else 0)


func _check_targets() -> void:
	var source := PackedStringArray(["subtotal = 1", "# total = 1", "  total=1", "// total = 1"])
	var target := {"target": "total = 1"}
	_check(
		Catalog.find_line(PackedStringArray(["forms = 0"]), {"target": "for"}) == 0, "Whole words"
	)
	_check(Catalog.find_line(source, target) == 3, "Skip comments and extra spaces")
	source.append("total   = 1")
	_check(Catalog.find_line(source, target) == 0, "Reject an ambiguous match")
	target.occurrence = 2
	_check(Catalog.find_line(source, target) == 5, "Use requested occurrence")
	_check(Catalog.find_line(source, {"target": "missing"}) == 0, "Reject a missing match")
	_check(Catalog.find_line(source, {}) == 0, "Reject an empty target")


func _check_office_flow() -> void:
	var floor_picker := _selectors.get_child(0) as OptionButton
	var challenge := _selectors.get_child(1) as OptionButton
	var phase := _selectors.get_child(2) as OptionButton
	var line := _selectors.get_child(3) as OptionButton
	var choices := _card.get_node("%Choices")
	var feedback := _card.get_node("%Feedback") as Label
	_press_key(KEY_F2)
	await _settle()
	_check(_dock.visible and not _card.is_visible_in_tree(), "F2 opens without overlap")
	_check(floor_picker.item_count == Loader.FLOOR_COUNT, "Original floor list")
	_check(challenge.item_count == Loader.CHALLENGES_PER_FLOOR, "Original challenge list")
	_select(floor_picker, 7)
	_select(challenge, 3)
	_check(_hud.phase == "WATCH" and "EXPLAIN" not in _hud.phases, "Keep debug-only phases")
	_select(line, 1)
	_check(_hud.get_node("%Snippet").active_line == 2, "Original line selector works")
	_press_key(KEY_F2)
	await _settle()
	_check(not _card.visible and _hud.visible, "Non-Explain tasks keep just the office memo")
	_press_key(KEY_F2)
	_select(floor_picker, 28)
	_select(challenge, 2)
	_check(_hud.phase == "READ" and "EXPLAIN" not in _hud.phases, "Keep regular phases")
	_select(challenge, 3)
	await _settle()
	await _capture("office_selector")
	_select(phase, _hud.phases.find("EXPLAIN"))
	await _settle()
	_check(not _dock.visible and _card.is_visible_in_tree(), "Choosing Explain opens the card")
	_check(_hud.floor_id == 29 and _hud.challenge_id == 4, "Use selected challenge")
	_check(_hud.language_id == "typescript" and line.selected == 14, "Use current language")
	_check(_card.get_node("%Source").text == "forms.add_items(2);", "Use selected listing")
	_click(choices.get_child(0))
	_click(choices._submit)
	await _settle()
	var previous := feedback.text
	_press_key(KEY_F2)
	await _settle()
	_press_key(KEY_F2)
	await _settle()
	_check(
		feedback.is_visible_in_tree() and feedback.text == previous,
		"F2 preserves a submitted answer"
	)
	_press_key(KEY_ENTER)
	await _settle()
	_check(floor_picker.selected == 29 and challenge.selected == 3, "Continue updates F2")
	_check(phase.selected == 6 and _hud.phase == "EXPLAIN", "Continue to Debug and Explain")
	_check(not feedback.is_visible_in_tree(), "No feedback carried into next challenge")


func _select(picker: OptionButton, index: int) -> void:
	picker.select(index)
	picker.item_selected.emit(index)


func _check_campaign() -> void:
	var count := 0
	for level in range(1, Loader.LEVEL_COUNT + 1):
		for language in LANGUAGES:
			var data := Loader.load_level(level, language)
			var context := "Level %d / %s" % [level, language]
			var question := Catalog.for_challenge(data)
			_check(not data.has("explanation"), context + " shared data unchanged")
			if not data.mode.contains("Explain"):
				_check(question.is_empty(), context + " unexpected question")
				continue
			count += 1
			_check(not question.is_empty(), context + " missing question")
			if question.is_empty():
				continue
			var shifted := data.duplicate()
			shifted.code = "\n" + data.code
			var moved := Catalog.for_challenge(shifted)
			_check(
				moved.line == question.line + 1 and moved.source == question.source,
				context + " shifts"
			)
			_check_answers(question, context)
			if language == LANGUAGES[0]:
				_check(_preview.show_level(level), context + " opens")
			_hud.set_language(language)
			await _settle()
			_check(_card.visible, context + " card")
			_check_layout()
			_check_sidebar(question.line, context)
			_check(_hud.get_node("%Snippet").active_line == question.line, context + " highlight")
			var source: String = data.code.split("\n")[question.line - 1].strip_edges()
			_check(_card.get_node("%Source").text == source and source != "", context + " source")
			_check(_card.get_node("%Prompt").text == question.prompt, context + " prompt")
			_check(not _card.get_node("%Feedback").is_visible_in_tree(), context + " reset")
			_check(_card.get_node("%Choices")._submit.disabled, context + " no initial choice")
			_check(not _card.get_node("%Continue").visible, context + " no skipping")
			await _check_result_layout(data, context)
			if language == "javascript":
				var alias := Loader.load_level(level, "javascript_typescript")
				_check(Catalog.for_challenge(alias) == question, context + " picker alias")
	_check(count == 84, "Expected 28 Explain challenges in three languages")
	_check(Catalog.questions.size() == 28, "Every question belongs to a campaign challenge")
	_check(not _preview.show_level(1), "Guided levels are unavailable")
	_check(not _card.visible and not _hud.visible, "No stale question or listing")


func _check_result_layout(data: Dictionary, context: String) -> void:
	var choices := _card.get_node("%Choices")
	var prompt := _card.get_node("%Prompt") as Label
	var before := [prompt.get_global_rect()]
	for button in choices._group.get_buttons():
		before.append(button.get_global_rect())
	# Exercise all three answers per floor, one per language.
	_click(choices.get_child(LANGUAGES.find(data.language_id)))
	_click(choices._submit)
	await _settle()
	_check(_card.get_node("%Feedback").is_visible_in_tree(), context + " graded")
	_check_layout()
	_check(before[0] == prompt.get_global_rect(), context + " stable question")
	for button: Button in choices._group.get_buttons():
		var rect := button.get_global_rect()
		_check(before[button.get_index() + 1] == rect, context + " stable answer")
		var style := button.get_theme_stylebox("disabled")
		var available := rect.size.x - style.get_minimum_size().x
		var font := button.get_theme_font("font")
		var pixels := button.get_theme_font_size("font_size")
		var width := font.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x
		_check(width <= available, context + " answer fits beside status")
	if data.floor_id == 23 and data.language_id == "typescript":
		await _capture("long_answer")
	if data.floor_id == 24 and data.language_id == "python":
		await _capture("long_feedback")


func _check_answers(question: Dictionary, context: String) -> void:
	var session := Session.new()
	_check(session.submit_explanation("A").is_empty(), context + " inactive")
	_check(question.choices.size() == 3, context + " three choices")
	_check(question.choices.has(question.correct_id), context + " answer key")
	_check(not question.prompt.is_empty() and not question.meaning.is_empty(), context + " copy")
	for id in question.choices:
		session.start(question)
		_check(session.submit_explanation("").is_empty(), context + " empty")
		_check(session.submit_explanation("unknown").is_empty(), context + " invalid")
		var result := session.submit_explanation(id)
		_check(session.response.choice_id == id, context + " recorded choice")
		_check(result.is_correct == (id == question.correct_id), context + " grading")
		_check(result.meaning == question.meaning, context + " correct explanation")
		_check(result.misconception.is_empty() == result.is_correct, context + " feedback")
		_check(session.submit_explanation(question.correct_id).is_empty(), context + " duplicate")


func _check_controls() -> void:
	var choices := _card.get_node("%Choices")
	var feedback := _card.get_node("%Feedback") as Label
	var next := _card.get_node("%Continue") as Button
	_check(_hud.floor_id == 1 and _hud.challenge_id == 4, "First Explain challenge")
	_check(_card.get_node("%Source").text == "visitors = 1", "Guest Area line")
	_check_layout()
	await _capture("question")
	_press_key(KEY_DOWN)
	_press_key(KEY_ENTER)
	await process_frame
	_check(not choices._submit.disabled, "Keyboard selection")
	await _capture("selected")
	_click(choices._submit)
	await _settle()
	_check(feedback.is_visible_in_tree() and "Correct!" in feedback.text, "Correct answer")
	_check(next.has_focus(), "Focus Continue after grading")
	var stamp := _card.get_node("%Stamp") as TextureRect
	var success := stamp.texture
	_check(stamp.is_visible_in_tree() and success != null, "Correct stamp shown")
	for button in choices._group.get_buttons():
		_check(button.disabled, "Lock submitted choices")
	_check_layout()
	await _capture("correct")
	_press_key(KEY_ENTER)
	await _settle()
	_check(_hud.floor_id == 2 and not feedback.is_visible_in_tree(), "Next Explain task")
	_click(choices.get_child(1))
	_click(choices._submit)
	await _settle()
	_check("no addition" in feedback.text and "sets forms to 5" in feedback.text, "Correction")
	_check(next.visible, "Allow continuing after a mistake")
	_check(
		stamp.is_visible_in_tree() and stamp.texture != null and stamp.texture != success,
		"Incorrect stamp shown"
	)
	await _capture("incorrect")
	_hud.set_language("typescript")
	await _settle()
	_check(choices._submit.disabled and not feedback.is_visible_in_tree(), "Reset on tab change")
	_check(_preview.show_level(116), "Open the method call")
	_hud.set_language("python")
	_check(_hud.get_node("%Snippet").active_line == 10, "Python method call")
	_hud.set_language("typescript")
	await _settle()
	_check(_hud.get_node("%Snippet").active_line == 15, "TypeScript method call")
	_check(_card.get_node("%Source").text == "forms.add_items(2);", "TypeScript target")
	var scroll := _hud.get_node("%Snippet/Content/Scroll") as ScrollContainer
	var row := scroll.get_node("Lines").get_child(14) as Control
	_check(scroll.get_global_rect().encloses(row.get_global_rect()), "Target scrolled into view")
	_check(root.get_visible_rect().encloses(row.get_global_rect()), "Target fits the sidebar")
	await _capture("typescript")
	_click(choices.get_child(1))
	_click(choices._submit)
	await _settle()
	_click(next)
	await _settle()
	_check(_hud.floor_id == 30 and _hud.phase == "EXPLAIN", "Continue to Debug and Explain")
	_click(choices.get_child(2))
	_click(choices._submit)
	await _settle()
	_check("base case" in feedback.text, "Explain the displayed faulty return")
	_check_layout()
	await _capture("debug")
	_click(next)
	await _settle()
	_check(_hud.floor_id == 1 and _card.visible, "End returns to the first question")
	_check(_hud.language_id == "typescript", "Continue keeps the selected language")
	_check(not _preview.show_level(32), "Debug without Explain")
	_check(not _card.visible, "No question for regular debug challenges")
	for floor_id in [8, 17]:
		_check(_preview.show_level((floor_id - 1) * 4), "Open task before debug floor")
		await _settle()
		_click(choices.get_child(0))
		_click(choices._submit)
		await _settle()
		_click(next)
		await _settle()
		_check(_hud.floor_id == floor_id + 1, "Skip debug-only floor %d" % floor_id)


func _check_sidebar(line: int, context: String) -> void:
	var viewport := _hud.get_node("Margin/Scroll") as ScrollContainer
	var listing := _hud.get_node("%Snippet/Content/Scroll") as ScrollContainer
	var header := _hud.get_node("%Header") as Control
	var target := listing.get_node("Lines").get_child(line - 1) as Control
	var sidebar := viewport.get_global_rect()
	_check(sidebar.encloses(header.get_global_rect()), context + " header fits")
	_check(sidebar.encloses(target.get_global_rect()), context + " target fits")
	var bounds := listing.get_global_rect()
	var row := target.get_global_rect()
	_check(bounds.encloses(row), "%s target %s outside listing %s" % [context, row, bounds])


func _check_layout() -> void:
	var bounds: Rect2 = _card.get_global_rect()
	var header := _hud.get_node("%Header") as Control
	_check(is_equal_approx(bounds.position.y, header.global_position.y), "Header and card align")
	_check(root.get_visible_rect().encloses(bounds), "Card fits the viewport")
	_check(not bounds.intersects(_hud.get_global_rect()), "Sidebar remains visible")


func _settle() -> void:
	for i in 6:
		await process_frame


func _capture(title: String) -> void:
	if "--screenshots" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if "--full-hd" in OS.get_cmdline_user_args():
			_check(image.get_size() == Vector2i(1920, 1080), "Full HD capture " + title)
		_check(image.save_png("user://explain_%s.png" % title) == OK, "Save preview")


func _press_key(code: Key) -> void:
	for pressed in [true, false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.pressed = pressed
		root.push_input(key, true)


func _click(button: Button) -> void:
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.position = button.get_global_rect().get_center()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		root.push_input(click, true)
