extends SceneTree

## Headless tests for the hover readout and the hide_value_readout prop meta.

var _failures: Array[String] = []


func _initialize() -> void:
	_run_tests.call_deferred()


func _run_tests() -> void:
	_test_value_shown_by_default()
	_test_value_hidden_by_meta()
	if _failures.is_empty():
		print("Object highlight readout tests: PASS")
		quit(0)
		return
	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _build_prop(hide_value: bool) -> InteractionIndicatorVisual:
	var prop := Node3D.new()
	prop.name = "ReamTray"
	if hide_value:
		prop.set_meta(&"hide_value_readout", true)
	root.add_child(prop)
	var registry := WorldInteractionRegistry.new()
	var slot := InteractableObjectSlot.new()
	slot.object_id = &"ream_tray"
	slot.object_label = "Paper Shelf"
	slot.visual_root = prop
	prop.add_child(slot)
	var visual := InteractionIndicatorVisual.new()
	visual.object_slot = slot
	slot.add_child(visual)
	slot.bind_to_registry(registry)
	registry.focus_object(&"ream_tray")
	visual.set_value_display("3")
	return visual


func _prompt_text(visual: InteractionIndicatorVisual) -> String:
	return (visual.get_node(^"IndicatorPromptLabel") as Label3D).text


func _test_value_shown_by_default() -> void:
	var visual := _build_prop(false)
	_expect(_prompt_text(visual) == "Paper Shelf: 3", "props without the meta show Label: N")
	visual.get_parent().get_parent().free()


func _test_value_hidden_by_meta() -> void:
	var visual := _build_prop(true)
	_expect(_prompt_text(visual) == "Paper Shelf", "hide_value_readout props show only the label")
	_expect(visual.get_value_display() == "3", "the stored value is kept for other readers")
	visual.show_operation_readout("Leftover Ream placed")
	_expect(
		visual.get_last_operation_text() == "Leftover Ream placed",
		"operation readouts still show on hidden-value props"
	)
	visual.get_parent().get_parent().free()
