extends SceneTree

const Preview = preload("res://features/ui/scenes/ui/previews/office_memo_preview.tscn")
const Loader = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, context: String) -> void:
	if not condition:
		_failed = true
		push_error(context)


func _run() -> void:
	var preview := Preview.instantiate()
	root.add_child(preview)
	var hud := preview.get_node("HUD")
	var snippet := hud.get_node("%Snippet")
	var selectors := preview.get_node("Dock/Panel/Controls/Selectors")
	await _settle()
	_check(hud.floor_id == 0 and not preview.get_node("Dock").visible, "Sample start")
	_check(hud.get_node("%Room").text == "Break Room", "Reference sample")
	_check(hud.get_node("%Run").disabled and hud.get_node("%Undo").disabled, "No steps")
	await _capture("sidebar")
	hud.get_node("%Handle").pressed.emit()
	await create_timer(0.3).timeout
	_check(hud.collapsed and absf(hud.position.x + hud.size.x) < 1, "Fold sidebar")
	hud.get_node("%Handle").pressed.emit()
	await create_timer(0.3).timeout
	_check(not hud.collapsed and absf(hud.position.x) < 1, "Reopen sidebar")
	hud.get_node("%Intro").pressed.emit()
	_check(hud.get_node("%Memo").visible, "Intro opens the memo")
	hud.set_steps(PackedStringArray(["Write a value"]))
	_check(not hud.get_node("%Run").disabled, "Enable Run with steps")
	hud.get_node("%Menu").pressed.emit()
	_check(not preview.get_node("Dock").visible, "Menu stays separate from preview controls")
	_toggle_preview()
	_check(preview.get_node("Dock").visible, "F2 opens selectors")
	_select(selectors.get_child(0), 0)
	_toggle_preview()
	_check(not preview.get_node("Dock").visible, "F2 hides selectors")
	await _settle()
	_check(hud.floor_id == 1 and hud.challenge_id == 1, "Campaign start")
	_check(not hud.get_node("%Memo").visible and hud.get_node("%Run").disabled, "Reset HUD")
	_check(snippet.active_line == 1, "Initial highlight")
	_check(hud.get_node("%Action").text == "Act out line 1", "Initial instruction")
	_check(snippet.size.y > 60, "Code card height")
	_check(hud.size.x <= root.get_visible_rect().size.x * 0.29, "Sidebar width")
	await _capture("guest-area")
	_select(selectors.get_child(0), 29)
	_select(selectors.get_child(1), 2)
	_select(selectors.get_child(2), 1)
	snippet.get_node("Content/Tabs/JS").pressed.emit()
	_check(hud.language_id == "javascript_typescript", "JS tab")
	_check(hud.floor_id == 30 and hud.challenge_id == 3 and hud.phase == "ACT", "Tab state")
	await _settle()
	_select(selectors.get_child(3), snippet.line_count() - 1)
	await _settle()
	_check(snippet.active_line == snippet.line_count(), "Line navigation")
	_check(selectors.get_child(3).item_count == snippet.line_count(), "Line selector")
	await _capture("recursive-records")
	snippet.get_node("Content/Tabs/Python").pressed.emit()
	_check(hud.language_id == "python" and snippet.active_line == 1, "Reset after switch")
	hud.highlight_line(999)
	_check(snippet.active_line == 0, "Invalid highlight")
	hud.set_phase("check")
	_check(hud.get_node("%Action").text == "Check your result", "Check phase")
	for level in range(1, Loader.LEVEL_COUNT + 1):
		for language in ["python", "javascript_typescript"]:
			var data := Loader.load_level(level, language)
			_check(hud.load_challenge(data.floor_id, data.challenge_id, language), "Load level")
			_check(hud.phase == "READ" and snippet.active_line == 1, "Reset on change")
			_check(hud.get_node("%Instruction").text == data.instruction, "Memo text")
			var displayed := PackedStringArray()
			for row in snippet.get_node("Content/Scroll/Lines").get_children():
				displayed.append(row.get_child(0).get_child(1).get_parsed_text())
			_check("\n".join(displayed) == data.code, "Source at level %d %s" % [level, language])
		await process_frame
	_check(not hud.load_challenge(31, 1), "Reject missing floor")
	_check(not hud.visible and snippet.line_count() == 0, "Clear outdated content")
	preview.queue_free()
	await process_frame
	if not _failed:
		print("Office memo: PASS (240 listings, preview controls, state changes)")
	quit(1 if _failed else 0)


func _toggle_preview() -> void:
	var key := InputEventKey.new()
	key.keycode = KEY_F2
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
