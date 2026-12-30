extends SceneTree

## Plays floors 1-4 the way their room specs' walkthroughs describe and checks RUN.
## Usage: godot --headless --path . -s \
##   res://features/gameplay/tests/integration/test_run_check_floors.gd

const FLOOR_SCENES := {
	1: "res://features/gameplay/scenes/levels/floor_01_guest_area.tscn",
	2: "res://features/gameplay/scenes/levels/floor_02_reception_desk.tscn",
	3: "res://features/gameplay/scenes/levels/floor_03_visitor_log_nook.tscn",
	4: "res://features/gameplay/scenes/levels/floor_04_supply_counter.tscn",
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
	_runtime.challenge_id = 4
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
	_expect(actions.get_tray_token_count(&"ream_tray") == 0, "the refused folder is not counted")


func _test_floor_4_challenges() -> void:
	var actions := _load_floor(4)
	_place_each(actions, "ream_token", &"ream_tray", 1, 3)
	var short := _runtime.check_run(1)
	_expect(
		short["wrong"] == [{"variable": "paper_reams", "expected": 5, "actual": 3}],
		"floor 4 C1 must fail with only the three leftover reams"
	)
	_place_each(actions, "ream_token", &"ream_tray", 4, 5)
	_expect(_passes(1), "floor 4 C1: three left plus two delivered")

	actions = _load_floor(4)
	_place_each(actions, "form_token", &"form_tray", 1, 7)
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
	_place_each(actions, "folder_token", &"folder_tray", 1, 5)
	_expect(not _passes(4), "floor 4 C4 must fail before the found folder")
	_place_each(actions, "folder_token", &"folder_tray", 6, 6)
	_expect(_passes(4), "floor 4 C4: two left, three delivered, one found")


func _test_floor_4_take_back_then_retry() -> void:
	var actions := _load_floor(4)
	_place_each(actions, "ream_token", &"ream_tray", 1, 5)
	actions.use_object(&"ream_tray")
	_expect(not _passes(1), "taking a ream back must drop paper_reams to 4")
	actions.reset_room_objects()
	_expect(not _passes(1), "a reset floor 4 must not pass C1")
	_place_each(actions, "ream_token", &"ream_tray", 1, 5)
	_expect(_passes(1), "the C1 retry after reset must pass")


func _test_floor_4_shelf_rows_follow_the_held_box() -> void:
	var actions := _load_floor(4)
	var stand := Vector3(-2.85, 0.0, -4.10)
	var reach := PlayerFocusFinder._measure_horizontal_clearance.bind(stand)
	var range_m := PlayerFocusFinder.INTERACTION_RANGE_METERS
	for kind: String in ["pen_box", "staple_box", "ream"]:
		var tray := StringName(kind + "_tray")
		actions.use_object(StringName(kind + "_token"))
		_expect(
			RoomFocusTargets.find_held_kind_tray(actions, &"", reach, range_m) == tray,
			"holding a %s at the shelf picks %s" % [kind, tray]
		)
		_expect(_focus_at(_runtime, stand) == tray, "the picker focuses %s" % tray)
		actions.use_object(tray)
	_expect(
		RoomFocusTargets.find_held_kind_tray(actions, &"", reach, range_m) == &"",
		"an empty hand at the shelf keeps the normal pick"
	)


func _test_floor_4_take_a_pen_box_back_off_the_shelf() -> void:
	var actions := _load_floor(4)
	var stand := Vector3(-2.85, 0.0, -4.10)
	var shelf := (_floor_root.get_node(^"Props/DeliveryBay/SupplyShelf") as Node3D).global_position
	_runtime._player_facing_direction = Vector2(shelf.x - stand.x, shelf.z - stand.z).normalized()
	actions.use_object(&"pen_box_token")
	_expect(_focus_at(_runtime, stand) == &"pen_box_tray", "the held pen faces its row")
	actions.use_object(_focus_at(_runtime, stand))
	_expect(actions.get_tray_token_count(&"pen_box_tray") == 1, "one pen box is on its row")
	var target := _focus_at(_runtime, stand)
	_expect(target == &"pen_box_tray", "an empty hand at the shelf targets the pen row")
	actions.use_object(target)
	_expect(actions.get_held_token_id() == &"pen_box_token", "the pen box is taken back")
	_expect(actions.get_tray_token_count(&"pen_box_tray") == 0, "the pen row is empty again")
	_expect(not _passes(3), "C3 does not pass after the take-back")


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
		runtime.get_world_3d(),
		origin,
		runtime._player_facing_direction,
		runtime._slots_bound,
		runtime.get_concept_actions()
	)
