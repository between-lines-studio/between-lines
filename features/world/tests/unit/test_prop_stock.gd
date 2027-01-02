extends SceneTree

## Headless tests for prop stocks (spare_props beyond chairs) and copy_group.
## Usage: godot --headless --path . -s res://features/world/tests/unit/test_prop_stock.gd

const ROLE := RoomConceptActions.PropRole

var _failures: Array[String] = []
var _room: Node3D = null
var _actions: RoomConceptActions = null


func _initialize() -> void:
	_run_tests.call_deferred()


func _run_tests() -> void:
	_test_each_stock_sets_out_its_own_spares()
	_test_spares_hold_and_add_up()
	_test_chairs_ignore_the_stocks()
	_test_copier_copies_the_sample_as_it_is_now()
	_test_copier_refuses()
	_test_copies_only_containers_refuse_loose_pieces()
	_test_equal_groups()
	_test_retrace_sets_out_and_shares_the_total()
	_test_malformed_stock_data()
	_room.free()
	if _failures.is_empty():
		print("Prop stock tests: PASS")
		quit(0)
		return
	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _add_prop(prop_name: String, metas: Dictionary = {}, parent: Node = null) -> Node3D:
	var prop := Node3D.new()
	prop.name = prop_name
	prop.add_to_group(&"interactable")
	for meta: StringName in metas:
		prop.set_meta(meta, metas[meta])
	(parent if parent != null else _room).add_child(prop)
	var model := Node3D.new()
	model.name = "Model"
	prop.add_child(model)
	return prop


## Two stocks of two spares each, a sample, two pads, a parcel, a copier and its supply,
## and a chair with its dolly.
func _bind_room(extra_spare: String = "") -> void:
	if _room != null:
		_room.free()
	_room = Node3D.new()
	root.add_child(_room)
	var box_spares := ["box_a", "box_b"]
	if not extra_spare.is_empty():
		box_spares.append(extra_spare)
	var box_stock := _add_prop(
		"BoxStock",
		{
			RoomPropStock.SPARES_META: box_spares,
			RoomCodeValues.CODE_VARIABLE_META: "boxes",
			RoomPropStock.TOTAL_VARIABLE_META: {1: "packed"},
			RoomPropStock.GROUP_SAMPLE_META: "sample",
		}
	)
	var tray_stack := _add_prop(
		"TrayStack",
		{
			RoomPropStock.SPARES_META: ["tray_a", "tray_b"],
			RoomCodeValues.CODE_VARIABLE_META: {2: "trays"},
			RoomPropStock.TOTAL_VARIABLE_META: {2: "loaded"},
			RoomPropStock.GROUP_SAMPLE_META: "sample",
		}
	)
	for stock: Node3D in [box_stock, tray_stack]:
		for index in range(1, 3):
			var load_node := Node3D.new()
			load_node.name = "Load%d" % index
			stock.add_child(load_node)
	for box in ["BoxA", "BoxB"]:
		_add_prop(
			box, {RoomConceptActions.HOLDS_META: "pad", TokenAndTrayActions.COPIES_ONLY_META: true}
		)
	for tray in ["TrayA", "TrayB"]:
		_add_prop(
			tray,
			{
				RoomConceptActions.HOLDS_META: {2: "parcel"},
				TokenAndTrayActions.COPIES_ONLY_META: {1: true},
			}
		)
	_add_prop("Sample", {RoomConceptActions.HOLDS_META: {1: "pad", 2: "parcel"}})
	for pad in ["PadOne", "PadTwo"]:
		_add_prop(pad, {RoomConceptActions.TOKEN_KIND_META: "pad"})
	_add_prop("ParcelOne", {RoomConceptActions.TOKEN_KIND_META: "parcel"})
	_add_prop(
		"Printed",
		{RoomConceptActions.TOKEN_KIND_META: "pad", TokenAndTrayActions.ENDLESS_SUPPLY_META: true}
	)
	_add_prop(
		"Copier",
		{RoomCopyGroup.COPY_GROUP_META: "sample", RoomCopyGroup.COPY_SUPPLY_META: "printed"}
	)
	_add_prop("ChairDolly")
	_add_prop("VisitorChair1", {RoomConceptActions.SPARE_PROP_META: true})
	var registry := WorldInteractionRegistry.new()
	_actions = RoomConceptActions.new(ConceptInteractionRegistry.new(registry), registry)
	_actions.bind_room_slots(WorldFloorInteractableBinder.new().bind_floor_root(_room, registry))


func _loads_shown(stock: String) -> int:
	var shown := 0
	for load_node: Node3D in _room.get_node(stock).find_children("Load*", "Node3D", true, false):
		shown += 1 if load_node.visible else 0
	return shown


func _put(tokens: Array, container: StringName) -> void:
	for token: String in tokens:
		_actions.use_object(StringName(token))
	_actions.use_object(container)


func _test_each_stock_sets_out_its_own_spares() -> void:
	_bind_room()
	_expect(_actions.get_prop_role(&"box_stock") == ROLE.PROP_STOCK, "a spares meta makes a stock")
	_expect(_actions.get_prop_role(&"tray_a") == ROLE.TRAY, "a spare can also be a container")
	_expect(not _room.get_node(^"BoxA").visible, "spares start stowed")
	_expect(_actions.use_object(&"box_stock"), "the box stock sets a box out")
	_expect(_room.get_node(^"BoxA").visible, "the first listed spare goes out first")
	_expect(not _room.get_node(^"TrayA").visible, "a box stock never sets out a tray")
	_expect(_loads_shown("BoxStock") == 1 and _loads_shown("TrayStack") == 2, "loads per stock")
	_expect(
		(
			TokenAndTrayActions.pending_count(_actions, &"box_stock")
			== {"variable": "boxes", "count": 1}
		),
		"Enter at the box stock offers boxes"
	)
	_actions.use_object(&"box_stock")
	_expect(not _actions.use_object(&"box_stock"), "an empty stock refuses")
	_actions.challenge_id = 2
	_actions.use_object(&"tray_stack")
	_expect(
		(
			TokenAndTrayActions.pending_count(_actions, &"tray_stack")
			== {"variable": "trays", "count": 1}
		),
		"the tray stack's variable follows the challenge"
	)
	_expect(_actions.use_object(&"tray_a"), "an empty hand folds an empty spare back")
	_expect(RoomPropStock.set_out_count(_actions, &"tray_stack") == 0, "the fold counts")
	_expect(_actions.apply_history_action(&"undo"), "the fold undoes")
	_expect(RoomPropStock.set_out_count(_actions, &"tray_stack") == 1, "undo sets it out again")
	_actions.reset_room_objects()
	_expect(RoomPropStock.set_out_count(_actions, &"box_stock") == 0, "reset stows every spare")
	_expect(_loads_shown("BoxStock") == 2, "reset refills the stock")


func _test_spares_hold_and_add_up() -> void:
	_bind_room()
	_actions.use_object(&"box_stock")
	_actions.use_object(&"box_stock")
	_put(["pad_one"], &"sample")
	_put(["copier"], &"box_a")
	_put(["copier"], &"box_b")
	_expect(
		TokenAndTrayActions.pending_count(_actions, &"box_a") == {"variable": "packed", "count": 2},
		"Enter at any spare offers the stock's total"
	)
	_expect(
		RoomCodeValues.line_object_id(_actions, &"box_b") == &"box_a",
		"a total binds to the first spare"
	)
	_expect(
		RoomCodeValues.line_object_id(_actions, &"sample") == &"sample",
		"other props bind to themselves"
	)
	_expect(_actions.use_object(&"box_a"), "an empty hand at a full spare takes from it")
	_expect(_actions.get_held_token_id() == &"printed", "it hands back a printed pad, not folding")
	_expect(RoomPropStock.set_out_count(_actions, &"box_stock") == 2, "the spare stays out")
	_actions.use_object(&"box_a")
	_expect(
		RoomCodeValues.read(_actions, 1) == {"boxes": 2, "sample": 1, "packed": 2},
		(
			"RUN reads the stock's count and its spares' sum, not each spare, found %s"
			% RoomCodeValues.read(_actions, 1)
		)
	)
	_actions.use_object(&"parcel_one")
	_expect(not _actions.use_object(&"box_b"), "a box refuses a parcel")


func _test_chairs_ignore_the_stocks() -> void:
	_bind_room()
	_expect(_actions.get_prop_role(&"chair_dolly") == ROLE.SPARE_STORE, "the dolly stays a store")
	_expect(_actions.use_object(&"chair_dolly"), "the dolly sets its chair out")
	_expect(_room.get_node(^"VisitorChair1").visible, "the dolly sets out the chair")
	_expect(not _room.get_node(^"BoxA").visible, "the dolly never sets out a box")
	_expect(not _actions.use_object(&"chair_dolly"), "the dolly has no more chairs")
	_expect(
		RoomCodeValues.line_object_id(_actions, &"chair_dolly") == &"group_chairs",
		"chairs stay grouped"
	)


func _test_copier_copies_the_sample_as_it_is_now() -> void:
	_bind_room()
	_expect(_actions.get_prop_role(&"copier") == ROLE.COPIER, "a copy_group meta makes a copier")
	_expect(not _actions.is_object_focusable(&"printed"), "the printed supply is the copier's")
	_put(["pad_one"], &"sample")
	_expect(_actions.use_object(&"copier"), "the copier prints a bundle")
	_expect(_actions.get_held_item_label() == "Printed", "one pad in the sample prints one")
	_put(["pad_two"], &"sample")
	_expect(_actions.get_held_token_id() == &"", "the bundle went onto the sample")
	_expect(_actions.get_tray_token_count(&"sample") == 3, "the sample now holds three")
	_actions.use_object(&"copier")
	_expect(_actions.get_held_item_label() == "Printed (x3)", "a press copies the sample as it is")
	_actions.use_object(&"copier")
	_expect(_actions.get_held_item_label() == "Printed (x6)", "a second press stacks a bundle")
	_expect(_actions.get_tray_token_count(&"sample") == 3, "the copier never changes the sample")
	_actions.use_object(&"box_stock")
	_actions.use_object(&"box_a")
	_expect(_actions.get_tray_token_count(&"box_a") == 6, "both bundles drop in at once")
	_expect(_actions.apply_history_action(&"undo"), "the drop undoes")
	_expect(_actions.get_held_item_label() == "Printed (x6)", "undo hands the bundles back")


func _test_copier_refuses() -> void:
	_bind_room()
	_expect(not _actions.use_object(&"copier"), "an empty sample prints nothing")
	_expect(_actions.get_held_token_id() == &"", "a refused press holds nothing")
	_actions.challenge_id = 2
	_put(["parcel_one"], &"sample")
	_expect(_actions.get_tray_token_count(&"sample") == 1, "the sample takes a parcel in C2")
	_expect(not _actions.use_object(&"copier"), "the copier cannot copy a parcel")
	_actions.use_object(&"pad_one")
	_expect(not _actions.use_object(&"sample"), "the sample takes no pad in C2")


func _test_copies_only_containers_refuse_loose_pieces() -> void:
	_bind_room()
	var errors: Array[String] = []
	_actions.action_message_emitted.connect(
		func(_id: StringName, message: String, is_error: bool) -> void:
			if is_error:
				errors.append(message)
	)
	_actions.use_object(&"box_stock")
	_actions.use_object(&"pad_one")
	_expect(not _actions.use_object(&"box_a"), "a box refuses a loose pad")
	_expect(errors == ["Print a bundle at the copier"], "the refusal points to the copier")
	_expect(_actions.get_held_token_id() == &"pad_one", "the refused pad stays in hand")
	_expect(_actions.get_tray_token_count(&"box_a") == 0, "the refused box stays empty")
	_expect(_actions.use_object(&"sample"), "the sample still takes a loose pad")
	_actions.use_object(&"copier")
	_actions.use_object(&"pad_two")
	_expect(_actions.get_held_item_label() == "Printed (x2)", "a loose pad stacks on a bundle")
	_expect(not _actions.use_object(&"box_a"), "a bundle with a loose pad in it is refused")
	_actions.use_object(&"pad_two")
	_actions.use_object(&"copier")
	_expect(_actions.use_object(&"box_a"), "a printed bundle drops in after a refusal")
	_expect(_actions.get_tray_token_count(&"box_a") == 1, "the box holds the bundle")
	_actions.challenge_id = 2
	_actions.use_object(&"tray_stack")
	_put(["parcel_one"], &"tray_a")
	_expect(_actions.get_tray_token_count(&"tray_a") == 1, "copies_only off in C2: a parcel drops")


func _test_equal_groups() -> void:
	_bind_room()
	_expect(RoomPropStock.unequal_groups(_actions).is_empty(), "no spares out, nothing uneven")
	_put(["pad_one"], &"sample")
	_actions.use_object(&"box_stock")
	_actions.use_object(&"box_stock")
	_actions.use_object(&"copier")
	_actions.use_object(&"box_a")
	var issue := RoomPropStock.unequal_groups(_actions)
	_expect(
		issue == {"variable": "packed", "object_id": &"box_a", "sample": 1, "groups": [1, 0]},
		"an empty box does not match the sample, found %s" % issue
	)
	_actions.use_object(&"copier")
	_actions.use_object(&"box_b")
	_expect(RoomPropStock.unequal_groups(_actions).is_empty(), "every box matches the sample")
	_actions.challenge_id = 2
	_expect(RoomPropStock.unequal_groups(_actions).is_empty(), "C2 checks only the tray stack")


func _test_retrace_sets_out_and_shares_the_total() -> void:
	_bind_room()
	_actions.retrace_object_value(&"box_stock", 2)
	_expect(RoomPropStock.set_out_count(_actions, &"box_stock") == 2, "Pip sets out two boxes")
	_actions.retrace_object_value(&"box_a", 5)
	_expect(_actions.get_tray_token_count(&"box_a") == 3, "the first box takes the odd one")
	_expect(_actions.get_tray_token_count(&"box_b") == 2, "the total is shared out")
	_expect(
		(_actions._tray_tokens_by_id[&"box_a"] as Array).count(&"printed") == 3,
		"Pip packs copies, not the loose pads"
	)


func _test_malformed_stock_data() -> void:
	_bind_room("no_such_box")
	_actions.use_object(&"box_stock")
	_actions.use_object(&"box_stock")
	_expect(not _actions.use_object(&"box_stock"), "a spare with no prop is never set out")
	_expect(RoomPropStock.set_out_count(_actions, &"box_stock") == 2, "only real spares count")
	_expect(RoomPropStock.total_anchor(null) == &"", "a missing stock has no anchor")
