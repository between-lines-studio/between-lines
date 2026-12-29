extends SceneTree

## Usage: godot --headless --path . -s res://features/world/tests/unit/test_room_code_values.gd

var _failures: Array[String] = []
var _room: Node3D = null


func _initialize() -> void:
	_run_tests.call_deferred()


func _run_tests() -> void:
	_test_names_default_to_concept_keys()
	_test_unused_objects_have_no_value()
	_test_meta_names_the_variable()
	_test_meta_can_change_per_challenge()
	_test_copy_keeps_its_value()
	_test_reset_clears_values()
	_room.free()
	if _failures.is_empty():
		print("RoomConceptActions code value tests: PASS")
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


func _add_counter(prop_name: String) -> void:
	var text := Label3D.new()
	text.name = "Text"
	text.text = "0"
	_add_prop(prop_name).add_child(text)


## code_variables maps a prop name to its code_variable meta.
func _bind_visitor_room(code_variables: Dictionary = {}) -> RoomConceptActions:
	if _room != null:
		_room.free()
	_room = Node3D.new()
	root.add_child(_room)
	_add_prop("VisitorToken").set_meta(&"endless_supply", true)
	_add_prop("VisitorTray")
	_add_counter("VisitorCounter")
	_add_counter("GuestCounter")
	_add_prop("VisitorChair1")
	for prop_name: String in code_variables:
		_room.get_node(prop_name).set_meta(&"code_variable", code_variables[prop_name])
	var registry := WorldInteractionRegistry.new()
	var actions := RoomConceptActions.new(ConceptInteractionRegistry.new(registry), registry)
	actions.bind_room_slots(WorldFloorInteractableBinder.new().bind_floor_root(_room, registry))
	return actions


func _place_visitors(actions: RoomConceptActions, count: int) -> void:
	for index in count:
		actions.use_object(&"visitor_token")
		actions.use_object(&"visitor_tray")


func _test_names_default_to_concept_keys() -> void:
	var actions := _bind_visitor_room()
	_place_visitors(actions, 2)
	actions.use_object(&"visitor_chair_1")
	actions.confirm_group_count()
	actions.use_object(&"guest_counter")
	actions.set_counter_value(&"guest_counter", 5)
	_expect(
		RoomCodeValues.read(actions, 1) == {"visitors": 2, "chairs": 1, "guests": 5},
		"trays, chair groups and named counters must use their concept keys"
	)


func _test_unused_objects_have_no_value() -> void:
	var actions := _bind_visitor_room()
	_expect(RoomCodeValues.read(actions, 1).is_empty(), "an untouched room has no variables")
	actions.use_object(&"visitor_tray")
	_expect(RoomCodeValues.read(actions, 1) == {"visitors": 0}, "checking an empty tray assigns 0")


func _test_meta_names_the_variable() -> void:
	var actions := _bind_visitor_room({"GuestCounter": "guests", "VisitorTray": 42})
	actions.set_counter_value(&"guest_counter", 3)
	_place_visitors(actions, 1)
	_expect(
		RoomCodeValues.read(actions, 2) == {"guests": 3, "visitors": 1},
		"a String meta renames; a malformed meta falls back to the concept key"
	)


func _test_meta_can_change_per_challenge() -> void:
	var actions := _bind_visitor_room({"VisitorTray": {1: "signed", 3: "stacks"}})
	_place_visitors(actions, 2)
	_expect(
		RoomCodeValues.variable_name(actions, &"visitor_tray", 1) == "signed",
		"challenge 1 reads signed"
	)
	_expect(
		RoomCodeValues.variable_name(actions, &"visitor_tray", 3) == "stacks",
		"challenge 3 reads stacks"
	)
	_expect(
		RoomCodeValues.variable_name(actions, &"visitor_tray", 2) == "visitors",
		"others use the key"
	)
	_expect(RoomCodeValues.read(actions, 3) == {"stacks": 2}, "values follow the challenge's name")


func _test_copy_keeps_its_value() -> void:
	var actions := _bind_visitor_room({"VisitorTray": {1: "signed"}, "VisitorCounter": {1: "copy"}})
	_place_visitors(actions, 4)
	actions.use_object(&"visitor_counter")
	_place_visitors(actions, 2)
	_expect(
		RoomCodeValues.read(actions, 1) == {"signed": 6, "copy": 4},
		"the copy must keep 4 while signed becomes 6"
	)
	actions.use_object(&"visitor_counter")
	_expect(RoomCodeValues.read(actions, 1)["copy"] == 6, "copying again takes the new value")


func _test_reset_clears_values() -> void:
	var actions := _bind_visitor_room()
	_place_visitors(actions, 3)
	actions.use_object(&"visitor_counter")
	actions.reset_room_objects()
	_expect(RoomCodeValues.read(actions, 1).is_empty(), "reset forgets every assignment")
	actions.use_object(&"visitor_counter")
	_expect(RoomCodeValues.read(actions, 1)["visitor_counter"] == 0, "a fresh copy reads 0")
