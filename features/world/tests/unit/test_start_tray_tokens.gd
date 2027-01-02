extends SceneTree

## Headless tests for tokens that start in a tray (start_tray meta), like floor 4's leftover reams.
## Usage: godot --headless --path . -s res://features/world/tests/unit/test_start_tray_tokens.gd

var _failures: Array[String] = []
var _room: Node3D = null
var _actions: RoomConceptActions = null


func _initialize() -> void:
	_run_tests.call_deferred()


func _run_tests() -> void:
	_test_leftovers_keep_the_scene_stack_order()
	_test_undo_and_redo_a_leftover_take()
	_test_reset_while_holding_a_leftover()
	_test_swap_returns_the_leftover_to_the_shelf()
	if _failures.is_empty():
		print("Start tray token tests: PASS")
		quit(0)
		return
	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _add_prop(prop_name: String) -> Node3D:
	var prop := Node3D.new()
	prop.name = prop_name
	prop.add_to_group(&"interactable")
	_room.add_child(prop)
	return prop


func _bind_room() -> void:
	if _room != null:
		_room.free()
	_room = Node3D.new()
	root.add_child(_room)
	var tray := _add_prop("ReamTray")
	for index in range(1, 4):
		var spot := Node3D.new()
		spot.name = "DropSpot%d" % index
		spot.position = Vector3(0.0, 0.1 * index, 0.0)
		tray.add_child(spot)
	for prop_name in ["ReamToken3", "ReamToken2", "ReamToken", "FormToken"]:
		var token := _add_prop(prop_name)
		token.position = Vector3(2.0, 0.0, 0.0)
		var model := Node3D.new()
		model.name = "Model"
		token.add_child(model)
		if prop_name.begins_with("Ream"):
			token.set_meta(RoomConceptActions.START_TRAY_META, "ream_tray")
	var registry := WorldInteractionRegistry.new()
	_actions = RoomConceptActions.new(ConceptInteractionRegistry.new(registry), registry)
	_actions.bind_room_slots(WorldFloorInteractableBinder.new().bind_floor_root(_room, registry))


func _token(prop_name: String) -> Node3D:
	return _room.get_node(prop_name) as Node3D


func _model_visible(prop_name: String) -> bool:
	return (_token(prop_name).get_node(^"Model") as Node3D).visible


func _stack_in_scene_order() -> bool:
	var bottom := _token("ReamToken").global_position.y
	var middle := _token("ReamToken2").global_position.y
	var top := _token("ReamToken3").global_position.y
	return bottom < middle and middle < top


func _test_leftovers_keep_the_scene_stack_order() -> void:
	_bind_room()
	_expect(_actions.get_tray_token_count(&"ream_tray") == 3, "the shelf starts with 3 leftovers")
	_expect(_stack_in_scene_order(), "the scene's top leftover stays on top after binding")
	_expect(_actions.use_object(&"ream_tray"), "an empty hand takes a leftover off the shelf")
	_expect(_actions.get_held_token_id() == &"ream_token_3", "the top leftover is taken first")
	_room.free()
	_room = null


func _test_undo_and_redo_a_leftover_take() -> void:
	_bind_room()
	_actions.use_object(&"ream_tray")
	_expect(_actions.get_tray_token_count(&"ream_tray") == 2, "taking a leftover leaves 2")
	_expect(not _model_visible("ReamToken3"), "the held leftover leaves the shelf")
	_expect(_actions.apply_history_action(&"undo"), "the take can be undone")
	_expect(_actions.get_held_token_id() == &"", "undo empties the hand")
	_expect(_actions.get_tray_token_count(&"ream_tray") == 3, "undo puts the leftover back")
	_expect(_model_visible("ReamToken3"), "the undone leftover is on show again")
	_expect(_stack_in_scene_order(), "undo keeps the stack order")
	_expect(_actions.apply_history_action(&"redo"), "the take can be redone")
	_expect(_actions.get_held_token_id() == &"ream_token_3", "redo holds the leftover again")
	_expect(_actions.get_tray_token_count(&"ream_tray") == 2, "redo takes it off the shelf again")
	_expect(not _model_visible("ReamToken3"), "the redone leftover is hidden again")
	_room.free()
	_room = null


func _test_reset_while_holding_a_leftover() -> void:
	_bind_room()
	_actions.use_object(&"ream_tray")
	_actions.reset_room_objects()
	_expect(_actions.get_held_token_id() == &"", "reset empties the hand")
	_expect(_actions.get_tray_token_count(&"ream_tray") == 3, "reset restores the 3 leftovers")
	_expect(_model_visible("ReamToken3"), "the held leftover is on show after reset")
	_expect(_stack_in_scene_order(), "reset keeps the stack order")
	_expect(_actions.use_object(&"ream_tray"), "the shelf can be used again after reset")
	_expect(_actions.get_held_token_id() == &"ream_token_3", "the retry takes the top leftover")
	_room.free()
	_room = null


func _test_swap_returns_the_leftover_to_the_shelf() -> void:
	_bind_room()
	_actions.use_object(&"ream_tray")
	_expect(_actions.use_object(&"form_token"), "a held leftover can be swapped for a form")
	_expect(_actions.get_held_token_id() == &"form_token", "the form is held after the swap")
	_expect(_actions.get_tray_token_count(&"ream_tray") == 3, "the swapped leftover is back")
	_expect(_model_visible("ReamToken3"), "the returned leftover's mesh is visible again")
	_expect(_stack_in_scene_order(), "the returned leftover goes back on top")
	_expect(_actions.use_object(&"form_token"), "using the held form puts it back")
	_expect(_actions.use_object(&"ream_tray"), "the leftover can be taken again")
	_expect(_actions.use_object(&"ream_token_3"), "using the held leftover returns it")
	_expect(_actions.get_held_token_id() == &"", "the hand is empty after the return")
	_expect(_actions.get_tray_token_count(&"ream_tray") == 3, "the returned leftover is counted")
	_expect(_model_visible("ReamToken3"), "the leftover returned by hand is on show")
	_room.free()
	_room = null
