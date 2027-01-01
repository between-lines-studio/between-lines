extends SceneTree

## Plays floors 1-5 the way their room specs' walkthroughs describe and checks RUN.
## Usage: godot --headless --path . -s \
##   res://features/gameplay/tests/integration/test_run_check_floors.gd

const FLOOR_SCENES := {
	1: "res://features/gameplay/scenes/levels/floor_01_guest_area.tscn",
	2: "res://features/gameplay/scenes/levels/floor_02_reception_desk.tscn",
	3: "res://features/gameplay/scenes/levels/floor_03_visitor_log_nook.tscn",
	4: "res://features/gameplay/scenes/levels/floor_04_supply_counter.tscn",
	5: "res://features/gameplay/scenes/levels/floor_05_copy_prep.tscn",
}

var _failures: Array[String] = []
var _floor_root: Node3D = null
var _runtime: FloorSessionRuntime = null


func _initialize() -> void:
	_run_tests.call_deferred()


func _run_tests() -> void:
	_test_floor_1()
	_test_floor_2()
	_test_floor_3_copies()
	_test_floor_3_wrong_copy_then_retry()
	_test_floor_4_keys_and_kind_lock()
	_test_floor_4_challenges()
	_test_floor_4_take_back_then_retry()
	_test_floor_4_shelf_rows_follow_the_held_box()
	_test_floor_4_take_a_pen_box_back_off_the_shelf()
	_test_floor_5_roles()
	_test_floor_5_boxes()
	_test_floor_5_box_mistakes()
	_test_floor_5_sample_changed_between_copies()
	_test_floor_5_stock_put_away_undo_and_retry()
	_test_floor_5_departments()
	_test_floor_5_parcels_and_trolley()
	_test_floor_5_run_flow()
	await _test_reach_ignores_label_length()
	_unload()
	if _failures.is_empty():
		print("Floor RUN check tests: PASS")
		quit(0)
		return
	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _unload() -> void:
	if _runtime != null:
		_runtime.free()
	if _floor_root != null:
		_floor_root.free()
	_runtime = null
	_floor_root = null


func _load_floor(floor_number: int) -> RoomConceptActions:
	_unload()
	_floor_root = (load(FLOOR_SCENES[floor_number]) as PackedScene).instantiate() as Node3D
	root.add_child(_floor_root)
	_runtime = FloorSessionRuntime.new()
	_runtime.setup(_floor_root, floor_number)
	_runtime._bind_floor_interactables()
	return _runtime.get_concept_actions()


func _passes(challenge_id: int) -> bool:
	return bool(_runtime.check_run(challenge_id)["passed"])


func _place(actions: RoomConceptActions, token: StringName, tray: StringName, count: int) -> void:
	for index in count:
		actions.use_object(token)
		actions.use_object(tray)


func _test_floor_1() -> void:
	var actions := _load_floor(1)
	var untouched := _runtime.check_run(1)
	_expect(not bool(untouched["passed"]), "floor 1 C1 must not pass before guests is set")
	_expect(
		untouched["wrong"] == [{"variable": "guests", "expected": 0, "actual": null}],
		"floor 1 C1 must report guests as missing"
	)
	actions.set_counter_value(&"guest_counter", 3)
	_expect(not _passes(1), "floor 1 C1 must fail when 3 is typed")
	actions.set_counter_value(&"guest_counter", 0)
	_expect(_passes(1), "floor 1 C1: typing 0 at the registration screen sets guests = 0")
	_place(actions, &"badge_token", &"badge_tray", 2)
	_expect(_passes(2), "floor 1 C2: two badges")
	actions.set_counter_value(&"visitor_chair_1", 3)
	_expect(not _passes(3), "floor 1 C3 must fail when 3 chairs are typed")
	actions.set_counter_value(&"visitor_chair_1", 4)
	_expect(_passes(3), "floor 1 C3: typing 4 at the chairs sets chairs = 4")
	_place(actions, &"visitor_token", &"visitor_tray", 1)
	_expect(_passes(4), "floor 1 C4: one visitor sticker")


func _test_floor_2() -> void:
	var actions := _load_floor(2)
	actions.set_counter_value(&"guest_counter", 2)
	_expect(not _passes(1), "floor 2 C1 must fail at guests = 2")
	actions.set_counter_value(&"guest_counter", 5)
	_expect(_passes(1), "floor 2 C1: the guest monitor holds guests")
	_place(actions, &"badge_token", &"badge_tray", 4)
	_expect(_passes(2), "floor 2 C2: four badges")
	for index in 6:
		actions.use_object(&"chair_dolly")
	_expect(not _passes(3), "floor 2 C3 must fail at chairs = 6")
	for index in range(1, 4):
		actions.use_object(StringName("visitor_chair_%d" % index))
	_expect(_passes(3), "floor 2 C3: three chairs stay out")
	actions.use_object(&"form_tray")
	_place(actions, &"form_token", &"form_tray", 5)
	_expect(_passes(4), "floor 2 C4: five forms")


func _test_floor_3_copies() -> void:
	var actions := _load_floor(3)
	_place(actions, &"sign_in_token", &"sign_in_tray", 4)
	actions.use_object(&"visitor_counter")
	_place(actions, &"sign_in_token", &"sign_in_tray", 2)
	_expect(_passes(1), "floor 3 C1: copy keeps 4 while signed becomes 6")
	_place(actions, &"card_token", &"card_tray", 3)
	actions.use_object(&"card_counter")
	_place(actions, &"card_token", &"card_tray", 2)
	_expect(_passes(2), "floor 3 C2: saved 3, stock 5")
	_place(actions, &"guest_token", &"guest_tray", 2)
	actions.use_object(&"guest_counter")
	actions.use_object(&"guest_tray")
	actions.use_object(&"guest_token")
	_expect(_passes(3), "floor 3 C3: snapshot 2, queue 1")
	_runtime.challenge_number = 4
	_place(actions, &"visitor_token", &"visitor_tray", 7)
	actions.use_object(&"visitor_counter")
	_place(actions, &"visitor_token", &"visitor_tray", 2)
	_expect(_passes(4), "floor 3 C4: intake 7 from the visitor kiosk, visitors 9")


func _test_floor_3_wrong_copy_then_retry() -> void:
	var actions := _load_floor(3)
	_place(actions, &"sign_in_token", &"sign_in_tray", 6)
	actions.use_object(&"visitor_counter")
	var late_copy := _runtime.check_run(1)
	_expect(not bool(late_copy["passed"]), "copying after signed = 6 must fail")
	_expect(
		late_copy["wrong"] == [{"variable": "copy", "expected": 4, "actual": 6}],
		"only copy is wrong when it was taken late"
	)
	actions.reset_room_objects()
	_expect(not _passes(1), "a reset room must not pass")
	_place(actions, &"sign_in_token", &"sign_in_tray", 4)
	actions.use_object(&"visitor_counter")
	_place(actions, &"sign_in_token", &"sign_in_tray", 2)
	_expect(_passes(1), "the retry after reset must pass")


func _place_each(
	actions: RoomConceptActions, token_base: String, tray: StringName, first: int, last: int
) -> void:
	for index in range(first, last + 1):
		var token := token_base if index == 1 else "%s_%d" % [token_base, index]
		actions.use_object(StringName(token))
		actions.use_object(tray)


func _test_floor_4_keys_and_kind_lock() -> void:
	var actions := _load_floor(4)
	var expected_keys := {
		&"ream_tray": &"paper_reams",
		&"form_tray": &"visitor_forms",
		&"pen_box_tray": &"pen_boxes",
		&"staple_box_tray": &"staple_boxes",
		&"box_tray": &"boxes_delivered",
		&"folder_tray": &"manila_folders",
	}
	for tray: StringName in expected_keys:
		_expect(
			actions._tray_variable_keys_by_id.get(tray) == expected_keys[tray],
			"%s reports %s" % [tray, expected_keys[tray]]
		)
	var untouched := _runtime.check_run(1)
	_expect(
		untouched["wrong"] == [{"variable": "paper_reams", "expected": 5, "actual": null}],
		"floor 4 C1 reports paper_reams missing before the shelf is used"
	)
	actions.use_object(&"folder_token")
	_expect(not actions.use_object(&"ream_tray"), "ream_tray refuses a folder")
	_expect(not actions.use_object(&"pen_box_tray"), "pen_box_tray refuses a folder")
	_expect(
		actions.get_tray_token_count(&"ream_tray") == 3,
		"the shelf starts with the three leftover reams and the refused folder is not counted"
	)


func _test_floor_4_challenges() -> void:
	var actions := _load_floor(4)
	TokenAndTrayActions.confirm_count(actions, &"ream_tray")
	var short := _runtime.check_run(1)
	_expect(
		short["wrong"] == [{"variable": "paper_reams", "expected": 5, "actual": 3}],
		"floor 4 C1 must fail with only the three leftover reams"
	)
	_place_each(actions, "ream_token", &"ream_tray", 4, 5)
	_expect(_passes(1), "floor 4 C1: three left plus two delivered")

	actions = _load_floor(4)
	TokenAndTrayActions.confirm_count(actions, &"form_tray")
	short = _runtime.check_run(2)
	_expect(
		short["wrong"] == [{"variable": "visitor_forms", "expected": 7, "actual": 4}],
		"floor 4 C2 must fail with only the four leftover forms"
	)
	_place_each(actions, "form_token", &"form_tray", 5, 7)
	_expect(_passes(2), "floor 4 C2: four left plus a pad of three")

	actions = _load_floor(4)
	_place_each(actions, "pen_box_token", &"pen_box_tray", 1, 2)
	_place_each(actions, "staple_box_token", &"staple_box_tray", 1, 3)
	_place(actions, &"box_token", &"box_tray", 4)
	_expect(not _passes(3), "floor 4 C3 must fail at boxes_delivered = 4")
	_place(actions, &"box_token", &"box_tray", 1)
	_expect(_passes(3), "floor 4 C3: two pens, three staples, five boxes delivered")
	_expect(
		actions.get_tray_token_count(&"box_tray") == 5, "the endless box supply fills the mat to 5"
	)

	actions = _load_floor(4)
	TokenAndTrayActions.confirm_count(actions, &"folder_tray")
	short = _runtime.check_run(4)
	_expect(
		short["wrong"] == [{"variable": "manila_folders", "expected": 6, "actual": 2}],
		"floor 4 C4 must fail with only the two leftover folders"
	)
	_place_each(actions, "folder_token", &"folder_tray", 3, 5)
	_expect(not _passes(4), "floor 4 C4 must fail before the found folder")
	_place_each(actions, "folder_token", &"folder_tray", 6, 6)
	_expect(_passes(4), "floor 4 C4: two left, three delivered, one found")


func _test_floor_4_take_back_then_retry() -> void:
	var actions := _load_floor(4)
	TokenAndTrayActions.confirm_count(actions, &"ream_tray")
	_place_each(actions, "ream_token", &"ream_tray", 4, 5)
	_expect(_passes(1), "three left plus two delivered passes C1")
	actions.use_object(&"ream_tray")
	_expect(actions.get_held_token_id() == &"ream_token_5", "the last delivered ream is taken back")
	_expect(not _passes(1), "taking a ream back must drop paper_reams to 4")
	actions.reset_room_objects()
	_expect(actions.get_tray_token_count(&"ream_tray") == 3, "reset leaves the three leftovers")
	_expect(not _passes(1), "a reset floor 4 must not pass C1")
	TokenAndTrayActions.confirm_count(actions, &"ream_tray")
	_place_each(actions, "ream_token", &"ream_tray", 4, 5)
	_expect(_passes(1), "the C1 retry after reset must pass")


func _test_floor_4_shelf_rows_follow_the_held_box() -> void:
	var actions := _load_floor(4)
	var stand := Vector3(1.40, 0.0, -3.95)
	var ream_stand := Vector3(2.95, 0.0, -4.05)
	var range_m := PlayerFocusFinder.INTERACTION_RANGE_METERS
	for kind: String in ["pen_box", "staple_box", "ream"]:
		var tray := StringName(kind + "_tray")
		var at := ream_stand if kind == "ream" else stand
		var kind_reach := PlayerFocusFinder._measure_horizontal_clearance.bind(at)
		actions.use_object(StringName(kind + "_token"))
		_expect(
			RoomFocusTargets.find_held_kind_tray(actions, &"", kind_reach, range_m) == tray,
			"holding a %s at the shelf picks %s" % [kind, tray]
		)
		_expect(_focus_at(_runtime, at) == tray, "the picker focuses %s" % tray)
		actions.use_object(tray)
	var reach := PlayerFocusFinder._measure_horizontal_clearance.bind(stand)
	_expect(
		RoomFocusTargets.find_held_kind_tray(actions, &"", reach, range_m) == &"",
		"an empty hand at the shelf keeps the normal pick"
	)


func _test_floor_4_take_a_pen_box_back_off_the_shelf() -> void:
	var actions := _load_floor(4)
	var stand := Vector3(1.40, 0.0, -3.95)
	var pen_tray := _floor_root.get_node(^"Props/DeliveryBay/SupplyShelf/PenBoxTray") as Node3D
	var pen := pen_tray.global_position
	_runtime._player_facing_direction = Vector2(pen.x - stand.x, pen.z - stand.z).normalized()
	actions.use_object(&"pen_box_token")
	_expect(_focus_at(_runtime, stand) == &"pen_box_tray", "the held pen faces its tray")
	actions.use_object(_focus_at(_runtime, stand))
	_expect(actions.get_tray_token_count(&"pen_box_tray") == 1, "one pen box is on its tray")
	var target := _focus_at(_runtime, stand)
	_expect(target == &"pen_box_tray", "an empty hand at the shelf targets the pen tray")
	actions.use_object(target)
	_expect(actions.get_held_token_id() == &"pen_box_token", "the pen box is taken back")
	_expect(actions.get_tray_token_count(&"pen_box_tray") == 0, "the pen tray is empty again")
	_expect(not _passes(3), "C3 does not pass after the take-back")


func _load_floor_5(challenge_id: int) -> RoomConceptActions:
	var actions := _load_floor(5)
	_runtime.challenge_number = challenge_id
	return actions


func _stack_onto(actions: RoomConceptActions, tokens: Array, container: StringName) -> void:
	for token: String in tokens:
		actions.use_object(StringName(token))
	actions.use_object(container)


func _copy_into(actions: RoomConceptActions, containers: Array) -> void:
	for container: String in containers:
		actions.use_object(&"photocopier")
		actions.use_object(StringName(container))


func _set_out(actions: RoomConceptActions, stock: StringName, count: int) -> void:
	for index in count:
		actions.use_object(stock)


func _shown(path: String) -> bool:
	return (_floor_root.get_node(path) as Node3D).visible


func _loads_shown(path: String) -> int:
	var shown := 0
	for load_node: Node3D in _floor_root.get_node(path).find_children(
		"Load*", "Node3D", true, false
	):
		shown += 1 if load_node.visible else 0
	return shown


func _test_floor_5_roles() -> void:
	var actions := _load_floor_5(1)
	var roles := {
		&"box_stock": RoomConceptActions.PropRole.PROP_STOCK,
		&"tray_stack": RoomConceptActions.PropRole.PROP_STOCK,
		&"box_a": RoomConceptActions.PropRole.TRAY,
		&"tray_1": RoomConceptActions.PropRole.TRAY,
		&"sample_tray": RoomConceptActions.PropRole.TRAY,
		&"photocopier": RoomConceptActions.PropRole.COPIER,
		&"pad_1": RoomConceptActions.PropRole.TOKEN,
		&"printed_pad": RoomConceptActions.PropRole.TOKEN,
		&"parcel_7": RoomConceptActions.PropRole.TOKEN,
	}
	for object_id: StringName in roles:
		_expect(actions.get_prop_role(object_id) == roles[object_id], "%s role" % object_id)
	_expect(actions._token_kinds_by_id[&"parcel_7"] == "parcel", "every parcel is one kind")
	_expect(actions._token_kinds_by_id[&"printed_pad"] == "pad", "printed pads are pads")
	_expect(not actions.is_object_focusable(&"printed_pad"), "the printed pad is the copier's")
	_expect(not actions.is_object_focusable(&"box_a"), "a stowed box cannot be focused")
	_expect(_loads_shown("Props/BoxLine/BoxStock") == 3, "the stock starts with three blanks")
	_expect(_loads_shown("Props/Dispatch/TrayStack") == 5, "the stack starts with five trays")
	_expect(not actions.use_object(&"photocopier"), "the copier refuses an empty sample")
	_runtime._player_facing_direction = Vector2(0.0, -1.0)
	_expect(
		_focus_at(_runtime, Vector3(0.0, 0.0, -3.9)) == &"photocopier",
		"E at the copier's spot presses the copier, not its printed pad"
	)


func _test_floor_5_boxes() -> void:
	var actions := _load_floor_5(1)
	_set_out(actions, &"box_stock", 3)
	_expect(_shown("Props/BoxLine/BoxC"), "three presses set out box C")
	_expect(_loads_shown("Props/BoxLine/BoxStock") == 0, "the stock's blanks hide as boxes go out")
	_expect(not actions.use_object(&"box_stock"), "a fourth press finds no box")
	_expect(TokenAndTrayActions.confirm_count(actions, &"box_stock") == 3, "Enter confirms 3 boxes")
	_stack_onto(actions, ["pad_1", "pad_2", "pad_3", "pad_4"], &"sample_tray")
	_expect(TokenAndTrayActions.confirm_count(actions, &"sample_tray") == 4, "the sample holds 4")
	actions.use_object(&"photocopier")
	_expect(actions.get_held_item_label() == "Printed Pad (x4)", "a press prints the sample's size")
	_expect(actions.get_tray_token_count(&"sample_tray") == 4, "copying never moves the sample")
	actions.use_object(&"box_a")
	_copy_into(actions, ["box_b", "box_c"])
	var pending := TokenAndTrayActions.pending_count(actions, &"box_c")
	_expect(pending == {"variable": "forms_packed", "count": 12}, "Enter at a box offers the total")
	_expect(TokenAndTrayActions.confirm_count(actions, &"box_b") == 12, "any box confirms 12")
	var values := RoomCodeValues.read(actions, 1)
	_expect(
		values == {"boxes": 3, "forms_per_box": 4, "forms_packed": 12},
		"floor 5 C1 reads the boxes, the sample and the sum, found %s" % values
	)
	_expect(_passes(1), "floor 5 C1: three boxes of four")
	var heights: Array[float] = []
	for copy: Node3D in actions._tray_copies_by_id[&"box_a"]:
		heights.append(copy.global_position.y)
	_expect(
		heights.size() == 4 and heights[0] < heights[1] and heights[2] < heights[3],
		"a bundle piles up in its box"
	)


func _test_floor_5_box_mistakes() -> void:
	var actions := _load_floor_5(1)
	_set_out(actions, &"box_stock", 3)
	_stack_onto(actions, ["pad_1", "pad_2", "pad_3", "pad_4"], &"sample_tray")
	_copy_into(actions, ["box_a", "box_b"])
	actions.use_object(&"sample_tray")
	_expect(not actions.use_object(&"box_c"), "a box refuses a pad off the sample")
	actions.use_object(&"sample_tray")
	_expect(actions.get_tray_token_count(&"box_c") == 0, "the refused box stays empty")
	_expect(actions.get_tray_token_count(&"sample_tray") == 4, "the sample gets its pad back")

	actions = _load_floor_5(1)
	_set_out(actions, &"box_stock", 3)
	_stack_onto(actions, ["pad_1", "pad_2", "pad_3", "pad_4"], &"sample_tray")
	_copy_into(actions, ["box_a", "box_b", "box_c", "box_a"])
	var four_copies := _runtime.check_run(1)
	_expect(
		four_copies["wrong"] == [{"variable": "forms_packed", "expected": 12, "actual": 16}],
		"four copies for three boxes packs 16"
	)
	_expect(not bool(four_copies["passed"]), "four copies must fail")

	actions = _load_floor_5(1)
	_set_out(actions, &"box_stock", 3)
	_stack_onto(actions, ["pad_1", "pad_2", "pad_3", "pad_4"], &"sample_tray")
	_copy_into(actions, ["box_a", "box_a", "box_b"])
	var uneven := _runtime.check_run(1)
	_expect((uneven["wrong"] as Array).is_empty(), "uneven boxes can still total 12")
	_expect(not bool(uneven["passed"]), "the right total in uneven groups must fail")
	_expect(
		uneven.get("groups", {}).get("groups", []) == [8, 4, 0],
		"the equal-groups check reports each box against the sample"
	)


func _test_floor_5_sample_changed_between_copies() -> void:
	var actions := _load_floor_5(2)
	_set_out(actions, &"box_stock", 2)
	_stack_onto(actions, ["pad_1", "pad_2", "pad_3", "pad_4"], &"sample_tray")
	_copy_into(actions, ["box_a"])
	_stack_onto(actions, ["pad_5"], &"sample_tray")
	_copy_into(actions, ["box_b"])
	_expect(actions.get_tray_token_count(&"box_a") == 4, "the first copy keeps the old size")
	_expect(actions.get_tray_token_count(&"box_b") == 5, "the second copy has the new size")
	_expect(actions.get_tray_token_count(&"sample_tray") == 5, "the sample is never changed")
	var changed := _runtime.check_run(2)
	_expect(not bool(changed["passed"]), "a sample changed between copies must fail C2")
	_expect(changed.has("groups"), "box A no longer matches the sample")

	actions = _load_floor_5(2)
	_set_out(actions, &"box_stock", 2)
	_stack_onto(actions, ["pad_1", "pad_2", "pad_3", "pad_4", "pad_5"], &"sample_tray")
	_copy_into(actions, ["box_a", "box_b"])
	_expect(_passes(2), "floor 5 C2: two boxes of five")
	_expect(not _shown("Props/BoxLine/BoxC"), "box C stays stowed in C2")


func _test_floor_5_stock_put_away_undo_and_retry() -> void:
	var actions := _load_floor_5(1)
	_set_out(actions, &"box_stock", 3)
	_expect(actions.use_object(&"box_c"), "an empty hand folds an empty box back")
	_expect(not actions.is_object_focusable(&"box_c"), "the folded box is stowed")
	_expect(_loads_shown("Props/BoxLine/BoxStock") == 1, "its blank is back in the stock")
	_expect(RoomPropStock.set_out_count(actions, &"box_stock") == 2, "two boxes are out")
	_expect(actions.apply_history_action(&"undo"), "the fold can be undone")
	_expect(_shown("Props/BoxLine/BoxC"), "undo sets box C out again")
	_expect(_loads_shown("Props/BoxLine/BoxStock") == 0, "undo takes the blank back out")
	_stack_onto(actions, ["pad_1", "pad_2", "pad_3", "pad_4"], &"sample_tray")
	_copy_into(actions, ["box_a"])
	_expect(not actions.use_object(&"box_stock"), "the stock has none left after undo")
	actions.use_object(&"box_a")
	_expect(
		actions.get_held_item_label() == "Printed Pad" and _shown("Props/BoxLine/BoxA"),
		"an empty hand takes a pad back out of a full box instead of folding it"
	)
	actions.reset_room_objects()
	_expect(not _shown("Props/BoxLine/BoxA"), "reset stows every box")
	_expect(_loads_shown("Props/BoxLine/BoxStock") == 3, "reset refills the stock")
	_expect(actions.get_tray_token_count(&"sample_tray") == 0, "reset empties the sample")
	_expect(not _passes(1), "a reset floor 5 must not pass C1")
	_set_out(actions, &"box_stock", 3)
	_stack_onto(actions, ["pad_1", "pad_2", "pad_3", "pad_4"], &"sample_tray")
	_copy_into(actions, ["box_a", "box_b", "box_c"])
	_expect(_passes(1), "the C1 retry after reset must pass")


func _test_floor_5_departments() -> void:
	var actions := _load_floor_5(3)
	_set_out(actions, &"tray_stack", 4)
	_expect(TokenAndTrayActions.confirm_count(actions, &"tray_stack") == 4, "four trays are out")
	_stack_onto(actions, ["pad_1", "pad_2", "pad_3"], &"sample_tray")
	_copy_into(actions, ["tray_1", "tray_2", "tray_3", "tray_4"])
	_expect(TokenAndTrayActions.confirm_count(actions, &"tray_2") == 12, "any tray confirms 12")
	_expect(_passes(3), "floor 5 C3: four departments of three")
	_expect(not _shown("Props/Dispatch/Tray5"), "tray 5 stays in the stack")
	actions.use_object(&"parcel_1")
	_expect(not actions.use_object(&"tray_1"), "a department tray refuses a parcel in C3")
	_expect(RoomStockDeparture.depart(actions).is_empty(), "nothing leaves on the trolley in C3")


func _test_floor_5_parcels_and_trolley() -> void:
	var actions := _load_floor_5(4)
	_set_out(actions, &"tray_stack", 5)
	_stack_onto(actions, ["parcel_1", "parcel_2"], &"sample_tray")
	_expect(actions.get_tray_token_count(&"sample_tray") == 2, "the sample takes parcels in C4")
	_expect(not actions.use_object(&"photocopier"), "the copier can't copy parcels")
	var parcel := 3
	for tray in range(1, 6):
		_stack_onto(
			actions,
			["parcel_%d" % parcel, "parcel_%d" % (parcel + 1)],
			StringName("tray_%d" % tray)
		)
		parcel += 2
	_expect(TokenAndTrayActions.confirm_count(actions, &"tray_5") == 10, "the trays hold 10")
	_expect(_passes(4), "floor 5 C4: five trays of two")

	var trolley := _floor_root.get_node(^"Props/Obstacle/Trolley") as Node3D
	var trolley_home := trolley.transform
	var parcel_node := _floor_root.get_node(^"Props/Dispatch/Parcel3")
	var sent := RoomStockDeparture.depart(actions)
	_expect(sent.size() == 5, "all five trays load onto the trolley")
	_expect(
		sent.all(func(tray: Node3D) -> bool: return tray.get_parent() == trolley),
		"the trays ride on the trolley"
	)
	_expect(parcel_node.get_parent() == sent[0], "the parcels ride in their trays")
	_expect(RoomStockDeparture.depart(actions).is_empty(), "the trolley leaves once")
	actions.reset_room_objects()
	_expect(trolley.transform.is_equal_approx(trolley_home), "a retry brings the trolley back")
	_expect(
		_floor_root.get_node(^"Props/Dispatch/Tray1").get_parent().name == &"Dispatch",
		"a retry puts the trays back on the dispatch table"
	)
	_expect(parcel_node.get_parent().name == &"Dispatch", "a retry puts the parcels back")
	_expect(not _shown("Props/Dispatch/Tray1"), "the trays are stowed again")

	actions = _load_floor_5(4)
	_set_out(actions, &"tray_stack", 5)
	_stack_onto(actions, ["parcel_1", "parcel_2"], &"sample_tray")
	_stack_onto(actions, ["parcel_3", "parcel_4", "parcel_5", "parcel_6"], &"tray_1")
	parcel = 7
	for tray in range(3, 6):
		_stack_onto(
			actions,
			["parcel_%d" % parcel, "parcel_%d" % (parcel + 1)],
			StringName("tray_%d" % tray)
		)
		parcel += 2
	var uneven := _runtime.check_run(4)
	_expect((uneven["wrong"] as Array).is_empty(), "uneven trays can still total 10")
	_expect(not bool(uneven["passed"]), "ten parcels in uneven trays must fail C4")


## The game's own RUN path: Enter records each line's prediction on the object its code line
## is bound to, and a box confirmed at any box lands on the total line.
func _test_floor_5_run_flow() -> void:
	var actions := _load_floor_5(1)
	_runtime._setup_floor_predictions()
	var bound: Array[StringName] = []
	for step in _runtime._expected_steps:
		bound.append(step.object_id)
	_expect(bound == [&"box_stock", &"sample_tray", &"box_a"], "C1 lines bind to %s" % [bound])
	_set_out(actions, &"box_stock", 3)
	_runtime._on_count_confirmed(&"box_stock")
	_stack_onto(actions, ["pad_1", "pad_2", "pad_3", "pad_4"], &"sample_tray")
	_runtime._on_count_confirmed(&"sample_tray")
	_copy_into(actions, ["box_a", "box_b", "box_c"])
	_runtime._on_count_confirmed(&"box_c")
	var session := _runtime.get_prediction_session()
	for target: String in {"boxes": 3, "forms_per_box": 4, "forms_packed": 12}:
		var entry := session.get_entry(StringName(target))
		_expect(
			(
				entry != null
				and (
					entry.predicted_value
					== {"boxes": 3, "forms_per_box": 4, "forms_packed": 12}[target]
				)
			),
			"Enter records %s" % target
		)
	var replay := _runtime._trace_flow._build_player_retrace_steps(
		_runtime, actions.get_recorded_steps(), {}
	)
	_expect(replay.size() == 3 and replay.all(_is_expected_step), "Pip replays the three C1 lines")

	actions = _load_floor_5(4)
	_runtime._setup_floor_predictions()
	_set_out(actions, &"tray_stack", 5)
	_stack_onto(actions, ["parcel_1", "parcel_2"], &"sample_tray")
	_stack_onto(actions, ["parcel_3", "parcel_4", "parcel_5", "parcel_6"], &"tray_1")
	_runtime._trace_flow.group_issue = RoomPropStock.unequal_groups(actions)
	_runtime._trace_flow.finalize_trace_execution(_runtime, true, -1)
	var tray_1 := _floor_root.get_node(^"Props/Dispatch/Tray1")
	_expect(tray_1.get_parent().name == &"Dispatch", "uneven trays keep the trolley stuck")
	_runtime._trace_flow.group_issue = {}
	_runtime._trace_flow.finalize_trace_execution(_runtime, true, -1)
	_expect(tray_1.get_parent().name == &"Trolley", "a right C4 RUN loads the trolley")
	actions.reset_room_objects()


func _is_expected_step(step: TraceExecutionStep) -> bool:
	return str(step.expected_value) != "__wrong_object__"


func _test_reach_ignores_label_length() -> void:
	_unload()
	var room := Node3D.new()
	root.add_child(room)
	var labels := {"PenBox": "Pen Box", "DeliveredReam": "Delivered Ream Delivered Ream"}
	var x := -1.0
	for prop_name: String in labels:
		var prop := Node3D.new()
		prop.name = prop_name
		prop.add_to_group(&"interactable")
		prop.position = Vector3(x, 0.0, 0.0)
		var mesh := MeshInstance3D.new()
		mesh.mesh = BoxMesh.new()
		(mesh.mesh as BoxMesh).size = Vector3(0.2, 0.2, 0.2)
		prop.add_child(mesh)
		room.add_child(prop)
		x = 1.0
	var registry := WorldInteractionRegistry.new()
	var slots := WorldFloorInteractableBinder.new().bind_floor_root(room, registry)
	var runtime := FloorSessionRuntime.new()
	var reaches: Array[float] = []
	var widest := 0.0
	for slot in slots:
		var prompt := slot.get_node(^"IndicatorVisual/IndicatorPromptLabel") as Label3D
		prompt.text = labels[String(slot.visual_root.name)]
		prompt.visible = true
		await process_frame
		widest = maxf(widest, prompt.get_aabb().size.x)
		reaches.append(
			PlayerFocusFinder._measure_horizontal_clearance(slot, Vector3(0.0, 0.0, 1.0))
		)
	_expect(widest > 0.4, "the long label is wider than its prop")
	_expect(slots.size() == 2 and is_equal_approx(reaches[0], reaches[1]), "labels add no reach")
	_expect(is_equal_approx(reaches[0], Vector2(0.9, 0.9).length()), "reach is to the mesh")
	runtime.free()
	room.free()


func _focus_at(runtime: FloorSessionRuntime, origin: Vector3) -> StringName:
	return PlayerFocusFinder.find_nearest_slot_id(
		_floor_root.get_world_3d(),
		origin,
		runtime._player_facing_direction,
		runtime._slots_bound,
		runtime.get_concept_actions()
	)
