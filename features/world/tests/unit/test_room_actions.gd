extends SceneTree

## Headless tests for RoomConceptActions (AC1) using Floor 1 scene props.

const FLOOR_1_SCENE := "res://features/gameplay/scenes/levels/floor_01_guest_area.tscn"
const FLOOR_2_SCENE := "res://features/gameplay/scenes/levels/floor_02_reception_desk.tscn"
const ROLE := RoomConceptActions.PropRole
const INDICATOR_STATE := InteractionIndicatorSnapshot.IndicatorState

var _failures: Array[String] = []


func _initialize() -> void:
	_run_tests.call_deferred()


func _run_tests() -> void:
	_test_floor_1_discovery_and_behaviors()
	_test_floor_1_count_follows_the_challenges()
	_test_endless_supply_has_no_limit()
	_test_single_tokens_still_move()
	_test_chairs_come_from_one()
	_test_dolly_sets_out_and_takes_back_chairs()
	_test_dolly_plate_shows_chairs_set_out()
	_test_named_counters_mirror_or_step()
	_test_dolly_waits_for_the_player_to_step_back()
	_test_floor_2_pieces_return_to_their_supply()
	_test_copy_counter_keeps_its_copy()
	_test_tray_variable_key_override()
	_test_held_reams_stack_in_hand()
	_test_held_piece_prefers_its_own_tray()
	_test_empty_hand_takes_back_the_last_filled_row()

	if _failures.is_empty():
		print("RoomConceptActions tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_floor_1_discovery_and_behaviors() -> void:
	var packed := ResourceLoader.load(FLOOR_1_SCENE) as PackedScene
	_expect(packed != null, "Floor 1 scene must load")
	if packed == null:
		return

	var floor_root := packed.instantiate() as Node3D
	root.add_child(floor_root)

	var interaction_registry := WorldInteractionRegistry.new()
	var binder := WorldFloorInteractableBinder.new()
	var slots := binder.bind_floor_root(floor_root, interaction_registry)
	var concept_registry := ConceptInteractionRegistry.new(interaction_registry)
	var actions := RoomConceptActions.new(concept_registry, interaction_registry)
	actions.bind_room_slots(slots)

	# Role classification check across Floor 1 props.
	_expect(
		actions.get_prop_role(&"guest_counter") == ROLE.COUNTER_DISPLAY,
		"the registration screen must be a counter"
	)
	_expect(actions.get_prop_role(&"badge_tray") == ROLE.TRAY, "BadgeTray must be TRAY")
	_expect(actions.get_prop_role(&"visitor_tray") == ROLE.TRAY, "VisitorTray must be TRAY")
	_expect(actions.get_prop_role(&"badge_token") == ROLE.TOKEN, "BadgeToken must be TOKEN")
	_expect(
		actions.get_prop_role(&"visitor_chair_1") == ROLE.COUNTABLE,
		"VisitorChair1 must be COUNTABLE"
	)
	_expect(
		actions.get_prop_role(&"numeric_counter") == ROLE.COUNTER_DISPLAY,
		"NumericCounter must be COUNTER_DISPLAY"
	)

	var counter_text := floor_root.get_node(^"Props/Register/NumericCounter/Text") as Label3D

	# Empty tray (1), repeat same action (stays 1), pick badge (2), place (stacks 3).
	_expect(actions.use_object(&"badge_tray"), "checking empty badge_tray must succeed")
	_expect(actions.get_object_order_numbers(&"badge_tray") == [1], "empty tray check is step 1")
	_expect(actions.use_object(&"badge_tray"), "second empty tray check still succeeds")
	_expect(
		actions.get_object_order_numbers(&"badge_tray") == [1],
		"consecutive identical action on same object must not add duplicate step"
	)

	# C2: Pick up two badge tokens and place in BadgeTray -> badges == 2.
	var badge_node_1 := floor_root.get_node(^"Props/TokenSupply/BadgeToken") as Node3D
	var badge_model_1 := badge_node_1.get_node(^"Model") as Node3D
	_expect(actions.use_object(&"badge_token"), "pick up badge_token must succeed")
	_expect(actions.get_held_token_id() == &"badge_token", "must hold badge_token")
	_expect(
		actions.get_object_order_number(&"badge_token") == 2,
		"picking up first token after tray check must receive order number 2"
	)
	_expect(badge_model_1.visible, "an endless supply must stay on the counter when one is taken")
	_expect(
		not actions.is_object_focusable(&"badge_token"), "hidden carried token must not steal focus"
	)
	_expect(actions.use_object(&"badge_tray"), "place badge_token in badge_tray must succeed")
	_expect(
		(
			interaction_registry.get_indicator_snapshot(&"badge_token").indicator_state
			== INDICATOR_STATE.IDLE
		),
		"placed token indicator must reset to IDLE so its label does not overlap tray"
	)
	_expect(actions.get_held_token_id() == &"", "hand must empty after placement")
	_expect(
		actions.get_object_order_numbers(&"badge_tray") == [1, 3],
		"placing into previously checked tray must stack step 3 onto [1, 3]"
	)
	var tray_entries := actions.get_object_order_entries(&"badge_tray")
	_expect(
		(
			tray_entries.size() == 2
			and tray_entries[0]["text"] == "Badge Stand checked\n └── badges = 0"
			and tray_entries[1]["text"] == "Badge Token placed\n └── badges = 1"
		),
		"FIFO rows must mirror snippet variable names with sub-line values"
	)
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"badges").value_current == 1,
		"badges must be 1 after first placement"
	)
	var badge_tray_visual := (
		floor_root.get_node(^"Props/Reception/BadgeTray/RuntimeInteractableSlot/IndicatorVisual")
		as InteractionIndicatorVisual
	)
	_expect(
		badge_tray_visual.get_value_display() == "1",
		"BadgeTray floating label must display stored value 1"
	)
	_expect(
		badge_tray_visual.get_last_operation_text() == "Badge Token placed",
		"BadgeTray must show placed readout"
	)
	_expect(counter_text.text == "1", "NumericCounter must display 1")

	_expect(actions.use_object(&"badge_token"), "pick up badge_token must succeed")
	_expect(
		not actions.is_object_focusable(&"badge_token"),
		"placed token in tray must not steal focus while player carries another token"
	)
	_expect(actions.use_object(&"badge_tray"), "place badge_token in badge_tray must succeed")
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"badges").value_current == 2,
		"badges must be 2 after second placement"
	)
	_expect(counter_text.text == "2", "NumericCounter must display 2")

	# Wrong token kind rejected by BadgeTray.
	_expect(actions.use_object(&"visitor_token"), "pick up visitor_token must succeed")
	_expect(
		not actions.use_object(&"badge_tray"),
		"placing visitor token into badge tray must be rejected"
	)
	_expect(
		actions.get_held_token_id() == &"visitor_token",
		"rejected placement must keep visitor token in hand"
	)
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"badges").value_current == 2,
		"badges must remain 2 after rejected placement"
	)
	# Swapping held token records "Swapped to ..."
	_expect(actions.use_object(&"badge_token"), "swapping to badge_token must succeed")
	var swap_entries := actions.get_object_order_entries(&"badge_token")
	_expect(
		swap_entries.back()["text"] == "Swapped to Badge Token",
		"swapping while holding another token must log Swapped to ..."
	)
	# Return the badge to its supply.
	_expect(actions.use_object(&"badge_token"), "using held token again must return it")
	_expect(actions.get_held_token_id() == &"", "hand must be empty after return")

	# Empty hand on filled tray picks up last badge and decrements count.
	_expect(actions.use_object(&"badge_tray"), "empty-hand use on badge_tray removes last badge")
	_expect(actions.get_held_token_id() == &"badge_token", "must now hold removed badge_token")
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"badges").value_current == 1,
		"badges must decrement to 1"
	)
	_expect(counter_text.text == "1", "NumericCounter must update to 1")
	actions.use_object(&"badge_token")

	# C3: Set out 4 visitor chairs from the one on show.
	for index in 4:
		_expect(actions.use_object(&"visitor_chair_1"), "chair %d must be placed" % (index + 1))
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"chairs").value_current == 4,
		"chairs must be 4 after setting out four"
	)
	_expect(counter_text.text == "4", "NumericCounter must display 4")

	# C4: Place 1 visitor sticker into VisitorTray -> visitors == 1.
	_expect(actions.use_object(&"visitor_token"), "pick up visitor_token must succeed")
	_expect(actions.use_object(&"visitor_tray"), "place visitor_token in visitor_tray must succeed")
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"visitors").value_current == 1,
		"visitors must be 1"
	)
	_expect(counter_text.text == "1", "NumericCounter must display 1")

	# Single active blue highlight: selecting numeric_counter clears guest_counter's blue highlight.
	interaction_registry.focus_object(&"guest_counter")
	interaction_registry.select_focused_object()
	_expect(actions.use_object(&"guest_counter"), "using guest_counter must succeed")
	_expect(
		(
			interaction_registry.get_indicator_snapshot(&"guest_counter").indicator_state
			== INDICATOR_STATE.SELECTED
		),
		"guest_counter must be SELECTED after press"
	)
	interaction_registry.focus_object(&"numeric_counter")
	interaction_registry.select_focused_object()
	_expect(actions.use_object(&"numeric_counter"), "using numeric_counter must succeed")
	_expect(
		(
			interaction_registry.get_indicator_snapshot(&"guest_counter").indicator_state
			== INDICATOR_STATE.IDLE
		),
		"previous blue highlight must clear when newer object is interacted"
	)
	_expect(
		(
			actions.get_object_order_number(&"numeric_counter")
			== actions.get_object_order_number(&"guest_counter") + 1
		),
		"numeric_counter must receive next sequential order number"
	)

	# Reset restores all trays, chairs, tokens, and counter.
	actions.reset_room_objects()
	_expect(actions.get_recorded_steps().is_empty(), "reset must clear recorded sidebar steps")
	_expect(actions.get_tray_token_count(&"badge_tray") == 0, "reset must clear badge_tray")
	_expect(actions.get_tray_token_count(&"visitor_tray") == 0, "reset must clear visitor_tray")

	# Unlimited Undo / Redo + Return held item ([Q]).
	_expect(actions.use_object(&"badge_token"), "pick badge_token for history test")
	_expect(actions.return_held_items(), "Q return must clear the hand")
	_expect(actions.get_held_token_id() == &"", "hand must be empty after Q return")
	var steps_after_return := actions.get_recorded_steps()
	_expect(
		(
			not steps_after_return.is_empty()
			and String(steps_after_return[steps_after_return.size() - 1]["text"]).contains(
				"returned"
			)
		),
		"Q return must appear in Action Order sidebar"
	)
	_expect(actions.apply_history_action(&"undo"), "undo #1 must restore the held badge after Q")
	_expect(actions.get_held_token_id() == &"badge_token", "undo #1 must hold the badge again")
	_expect(actions.apply_history_action(&"undo"), "undo #2 must empty hand")
	_expect(actions.get_held_token_id() == &"", "undo #2 must restore empty hand")
	_expect(actions.apply_history_action(&"redo"), "redo #1 must re-pick badge_token")
	for index in 2:
		if index > 0:
			_expect(actions.use_object(&"badge_token"), "pick a second badge from the supply")
		_expect(actions.use_object(&"badge_tray"), "place badge %d into tray" % (index + 1))
	_expect(actions.get_tray_token_count(&"badge_tray") == 2, "tray must hold 2 badges")
	_expect(_copy_count(actions, &"badge_tray") == 2, "two badge copies must sit on the stand")
	_expect(actions.apply_history_action(&"undo"), "undo the second drop")
	_expect(actions.get_tray_token_count(&"badge_tray") == 1, "tray must hold 1 badge after undo")
	_expect(_copy_count(actions, &"badge_tray") == 1, "undo must take one copy off the stand")
	_expect(actions.apply_history_action(&"redo"), "redo must re-place the second badge")
	_expect(actions.get_tray_token_count(&"badge_tray") == 2, "tray must have 2 badges after redo")
	_expect(_copy_count(actions, &"badge_tray") == 2, "redo must put the copy back")
	actions.reset_room_objects()
	_expect(_copy_count(actions, &"badge_tray") == 0, "reset must clear the badge copies")
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"chairs").value_current == 0,
		"reset must restore chairs to 0"
	)
	_expect(counter_text.text == "0", "reset must restore NumericCounter to 0")

	# Retrace on RUN: Pip replays expected values after reset returns all items home.
	actions.retrace_object_value(&"badge_tray", 2)
	_expect(
		actions.get_tray_token_count(&"badge_tray") == 2,
		"retrace_object_value must place 2 badge tokens back into badge_tray"
	)
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"badges").value_current == 2,
		"retrace_object_value must update badges concept value to 2"
	)
	actions.retrace_object_value(&"group_chairs", 4)
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"chairs").value_current == 4,
		"retrace_object_value must restore 4 counted chairs"
	)

	floor_root.queue_free()


func _test_floor_1_count_follows_the_challenges() -> void:
	var floor_root := (load(FLOOR_1_SCENE) as PackedScene).instantiate() as Node3D
	root.add_child(floor_root)
	var interaction_registry := WorldInteractionRegistry.new()
	var slots := WorldFloorInteractableBinder.new().bind_floor_root(
		floor_root, interaction_registry
	)
	var actions := RoomConceptActions.new(
		ConceptInteractionRegistry.new(interaction_registry), interaction_registry
	)
	actions.bind_room_slots(slots)

	var labels := {}
	for slot in slots:
		labels[slot.object_id] = slot.object_label
	_expect(labels.get(&"guest_counter") == "Registration", "the screen must read Registration")
	_expect(labels.get(&"badge_token") == "Badge Token", "unlabelled props keep their name")

	var count := floor_root.get_node(^"Props/Register/NumericCounter/Text") as Label3D
	_expect(count.text == "--", "the register must start blank")
	_expect(
		TokenAndTrayActions.needs_confirm(actions, &"guest_counter"),
		"the registration screen counts on E and confirms on a held E"
	)
	actions.use_object(&"guest_counter")
	_expect(
		TokenAndTrayActions.pending_count(actions, &"guest_counter")["count"] == 0,
		"the first tap at the blank registration screen opens it at 0"
	)
	_expect(count.text == "0", "the first tap shows 0 on the register at once")
	actions.use_object(&"guest_counter")
	_expect(count.text == "1", "a second tap adds a guest and shows 1")
	actions.apply_history_action(&"undo")
	_expect(count.text == "0", "undo puts the register back to 0")
	actions.apply_history_action(&"undo")
	_expect(count.text == "--", "undoing every tap leaves the register blank again")
	_expect(
		TokenAndTrayActions.confirm_count(actions, &"guest_counter") == 0,
		"undoing the tap leaves 0 guests to confirm"
	)
	_expect(count.text == "0", "confirming 0 writes it on the register")
	_expect(actions.set_counter_value(&"guest_counter", 3), "typing 3 must be accepted")
	_expect(count.text == "3", "the register must show the typed 3")
	_expect(actions.set_counter_value(&"guest_counter", 0), "typing 0 must be accepted")
	_expect(count.text == "0", "the register must show the typed 0")
	_expect(
		actions._concept_registry.get_concept_snapshot_by_key(&"guests").value_current == 0,
		"the typed value must be stored in guests"
	)
	for badge_id: StringName in [&"badge_token", &"badge_token"]:
		actions.use_object(badge_id)
		actions.use_object(&"badge_tray")
	_expect(count.text == "2", "two badges must show 2")
	_expect(
		(
			(
				actions.get_interaction_type(&"visitor_chair_1")
				!= ObjectInteractionType.InteractionType.INPUT_NEEDED
			)
			and TokenAndTrayActions.needs_confirm(actions, &"visitor_chair_1")
		),
		"the chairs are set out with E and confirmed by holding E"
	)
	_expect(actions.set_counter_value(&"visitor_chair_1", 6), "typing 6 chairs must work")
	_expect(actions._counted_prop_ids.size() == 6, "typing 6 must set out six chairs")
	_expect(actions.set_counter_value(&"visitor_chair_1", 4), "typing 4 chairs must work")
	_expect(count.text == "4", "four chairs must show 4")
	_expect(actions._counted_prop_ids.size() == 4, "typing 4 must put two chairs away")
	_expect(
		actions._concept_registry.get_concept_snapshot_by_key(&"chairs").value_current == 4,
		"the typed value must be stored in chairs"
	)
	actions.use_object(&"visitor_token")
	actions.use_object(&"visitor_tray")
	_expect(count.text == "1", "one visitor must show 1")

	floor_root.queue_free()


func _bind_floor_1(endless: bool) -> Array:
	var floor_root := (load(FLOOR_1_SCENE) as PackedScene).instantiate() as Node3D
	if not endless:
		floor_root.get_node(^"Props/TokenSupply/BadgeToken").remove_meta(&"endless_supply")
	root.add_child(floor_root)
	var registry := WorldInteractionRegistry.new()
	var actions := RoomConceptActions.new(ConceptInteractionRegistry.new(registry), registry)
	actions.bind_room_slots(
		WorldFloorInteractableBinder.new().bind_floor_root(floor_root, registry)
	)
	return [floor_root, actions]


func _test_endless_supply_has_no_limit() -> void:
	var bound := _bind_floor_1(true)
	var floor_root := bound[0] as Node3D
	var actions := bound[1] as RoomConceptActions
	var supply := floor_root.get_node(^"Props/TokenSupply")
	var start_children := supply.get_child_count()
	for kind: String in ["badge", "visitor"]:
		var holder := "Props/Reception/%sTray/CountPlate/Text" % kind.capitalize()
		var plate := floor_root.get_node(holder) as Label3D
		var token_id := StringName(kind + "_token")
		var tray_id := StringName(kind + "_tray")
		_expect(plate.text == "0", "%s plate must start at 0" % kind)
		for index in 12:
			_expect(actions.use_object(token_id), "%s %d must be available" % [kind, index + 1])
			_expect(actions.use_object(tray_id), "%s %d must be accepted" % [kind, index + 1])
			_expect(plate.text == str(index + 1), "%s plate must count %d" % [kind, index + 1])
		actions.use_object(tray_id)
		_expect(plate.text == "11", "taking one %s back must lower the plate" % kind)
		_expect(actions.get_held_token_id() == token_id, "the %s taken back must be held" % kind)
		actions.use_object(token_id)
	var badge_plate := floor_root.get_node(^"Props/Reception/BadgeTray/CountPlate/Text") as Label3D
	_expect(badge_plate.text == "11", "each holder must keep its own count")
	_expect(supply.get_child_count() == start_children + 22, "each placed piece must have a copy")
	actions.reset_room_objects()
	_expect(badge_plate.text == "0", "reset must return the plate to 0")
	_expect(actions.get_tray_token_count(&"badge_tray") == 0, "reset must empty the stand")
	floor_root.free()


func _test_single_tokens_still_move() -> void:
	var bound := _bind_floor_1(false)
	var floor_root := bound[0] as Node3D
	var actions := bound[1] as RoomConceptActions
	var token := floor_root.get_node(^"Props/TokenSupply/BadgeToken") as Node3D
	var model := token.get_node(^"Model") as Node3D
	var home := token.position
	actions.use_object(&"badge_token")
	_expect(not model.visible, "a single token must leave its place while carried")
	actions.use_object(&"badge_tray")
	_expect(model.visible and token.position != home, "a single token must move into the tray")
	_expect(not actions.is_object_focusable(&"badge_token"), "a placed token must not take focus")
	actions.reset_room_objects()
	_expect(token.position.is_equal_approx(home), "reset must return a single token home")
	floor_root.free()


func _shown_chairs(seating: Node) -> int:
	var shown := 0
	for index in range(1, 9):
		var chair := seating.get_node("VisitorChair%d" % index) as Node3D
		var shape := chair.get_node(^"Body/Collision") as CollisionShape3D
		_expect(chair.visible != shape.disabled, "a hidden chair must not block the player")
		shown += 1 if chair.visible else 0
	return shown


func _test_chairs_come_from_one() -> void:
	var bound := _bind_floor_1(true)
	var floor_root := bound[0] as Node3D
	var actions := bound[1] as RoomConceptActions
	var seating := floor_root.get_node(^"Props/Seating")
	var chairs := func() -> int:
		return actions._concept_registry.get_concept_snapshot_by_key(&"chairs").value_current
	_expect(_shown_chairs(seating) == 1, "only one chair must show at the start")
	_expect(not actions.is_object_focusable(&"visitor_chair_2"), "a hidden chair takes no focus")
	for index in range(1, 9):
		_expect(actions.use_object(&"visitor_chair_1"), "chair %d must be placed" % index)
		_expect(chairs.call() == index, "chairs must be %d" % index)
		_expect(_shown_chairs(seating) == index, "%d chairs must show" % index)
	_expect(not actions.use_object(&"visitor_chair_1"), "a ninth chair must be refused")
	_expect(chairs.call() == 8, "chairs must stop at 8")

	_expect(actions.use_object(&"visitor_chair_3"), "a placed chair can be put away")
	_expect(chairs.call() == 7, "putting a chair away must lower the count")
	_expect(actions.use_object(&"visitor_chair_1"), "the free spot must be used again")
	_expect(chairs.call() == 8, "the chair must return")

	actions.reset_room_objects()
	_expect(_shown_chairs(seating) == 1, "reset must leave one chair")
	_expect(chairs.call() == 0, "reset must clear the chair count")

	var player := Node3D.new()
	root.add_child(player)
	player.global_position = (seating.get_node(^"VisitorChair2") as Node3D).global_position
	actions._player_node = player
	actions.use_object(&"visitor_chair_1")
	actions.use_object(&"visitor_chair_1")
	_expect(
		not (seating.get_node(^"VisitorChair2") as Node3D).visible,
		"a chair must not land on the player"
	)
	_expect((seating.get_node(^"VisitorChair3") as Node3D).visible, "the next spot must be used")
	player.free()
	floor_root.free()


func _add_prop(parent: Node, prop_name: String) -> Node3D:
	var prop := Node3D.new()
	prop.name = prop_name
	prop.add_to_group(&"interactable")
	parent.add_child(prop)
	return prop


func _add_counter(parent: Node, prop_name: String) -> Label3D:
	var text := Label3D.new()
	text.name = "Text"
	text.text = "0"
	_add_prop(parent, prop_name).add_child(text)
	return text


func _bind_dolly_room(with_plate: bool = true) -> Array:
	var room := Node3D.new()
	root.add_child(room)
	var dolly := _add_prop(room, "ChairDolly")
	if with_plate:
		var plate := Node3D.new()
		plate.name = "CountPlate"
		var plate_text := Label3D.new()
		plate_text.name = "Text"
		plate_text.text = "?"
		plate.add_child(plate_text)
		dolly.add_child(plate)
	for index in range(1, 7):
		var folded := Node3D.new()
		folded.name = "Load%d" % index
		dolly.add_child(folded)
		_add_prop(room, "VisitorChair%d" % index).set_meta(&"spare_prop", true)
	_add_counter(room, "ChairCounter")
	_add_counter(room, "GuestCounter")
	var registry := WorldInteractionRegistry.new()
	var actions := RoomConceptActions.new(ConceptInteractionRegistry.new(registry), registry)
	actions.bind_room_slots(WorldFloorInteractableBinder.new().bind_floor_root(room, registry))
	return [room, actions]


func _count_visible(parent: Node, prefix: String) -> int:
	var shown := 0
	for index in range(1, 7):
		shown += 1 if (parent.get_node("%s%d" % [prefix, index]) as Node3D).visible else 0
	return shown


func _test_dolly_sets_out_and_takes_back_chairs() -> void:
	var bound := _bind_dolly_room()
	var room := bound[0] as Node3D
	var actions := bound[1] as RoomConceptActions
	var dolly := room.get_node(^"ChairDolly")
	var display := room.get_node(^"ChairCounter/Text") as Label3D
	var chairs := func() -> int:
		return actions._concept_registry.get_concept_snapshot_by_key(&"chairs").value_current
	_expect(actions.get_prop_role(&"chair_dolly") == ROLE.SPARE_STORE, "the dolly is a spare store")
	_expect(_count_visible(room, "VisitorChair") == 0, "every chair starts on the dolly")
	_expect(_count_visible(dolly, "Load") == 6, "the dolly starts with six loads")
	_expect(not actions.use_object(&"visitor_chair_1"), "a folded chair cannot be put away")
	_expect(chairs.call() == 0, "a refused put-away must not change chairs")

	for index in range(1, 7):
		_expect(actions.use_object(&"chair_dolly"), "the dolly must set out chair %d" % index)
		_expect(chairs.call() == index, "chairs must be %d" % index)
		_expect(_count_visible(room, "VisitorChair") == index, "%d chairs must stand" % index)
		_expect(_count_visible(dolly, "Load") == 6 - index, "the dolly must drop a load")
		_expect(display.text == str(index), "the chair display must read %d" % index)
	_expect(not actions.use_object(&"chair_dolly"), "an empty dolly must refuse")
	_expect(chairs.call() == 6, "a refused dolly must not change chairs")
	var last_step: Dictionary = actions.get_recorded_steps().back()
	_expect(String(last_step.get("text", "")).ends_with("chairs = 6"), "the log must read 6")

	for index in range(1, 4):
		_expect(actions.use_object(StringName("visitor_chair_%d" % index)), "chair goes back")
	_expect(chairs.call() == 3, "C3 must end with chairs = 3")
	_expect(_count_visible(room, "VisitorChair") == 3, "three chairs must stay out")
	_expect(_count_visible(dolly, "Load") == 3, "three loads must return to the dolly")
	_expect(display.text == "3", "the chair display must read 3")
	_expect(actions.use_object(&"chair_dolly"), "a reloaded dolly sets a chair out again")
	_expect(chairs.call() == 4, "the dolly must count the returned chair")

	actions.reset_room_objects()
	_expect(chairs.call() == 0, "reset must clear chairs")
	_expect(_count_visible(room, "VisitorChair") == 0, "reset must fold every chair away")
	_expect(_count_visible(dolly, "Load") == 6, "reset must reload the dolly")
	_expect(display.text == "0", "reset must return the chair display to 0")
	_expect(actions.use_object(&"chair_dolly"), "the dolly works again after reset")
	_expect(chairs.call() == 1, "a retry starts counting from 1")
	room.free()


func _test_dolly_plate_shows_chairs_set_out() -> void:
	var bound := _bind_dolly_room()
	var room := bound[0] as Node3D
	var actions := bound[1] as RoomConceptActions
	var plate := room.get_node(^"ChairDolly/CountPlate/Text") as Label3D
	_expect(plate.text == "0", "the dolly plate must read 0 on bind")
	actions.use_object(&"chair_dolly")
	_expect(plate.text == "1", "the dolly plate must read 1 after a set-out")
	actions.use_object(&"visitor_chair_1")
	_expect(plate.text == "0", "the dolly plate must read 0 after a put-back")
	_expect(not actions.use_object(&"visitor_chair_1"), "a folded chair cannot be put away")
	_expect(plate.text == "0", "a refused put-away must leave the plate at 0")
	actions.use_object(&"chair_dolly")
	actions.use_object(&"chair_dolly")
	_expect(plate.text == "2", "the dolly plate must read 2")
	actions.reset_room_objects()
	_expect(plate.text == "0", "reset must return the dolly plate to 0")
	room.free()

	bound = _bind_dolly_room(false)
	room = bound[0] as Node3D
	actions = bound[1] as RoomConceptActions
	_expect(actions.use_object(&"chair_dolly"), "a dolly without a plate still sets out")
	_expect(
		actions._concept_registry.get_concept_snapshot_by_key(&"chairs").value_current == 1,
		"a dolly without a plate still counts"
	)
	actions.reset_room_objects()
	room.free()


func _test_named_counters_mirror_or_step() -> void:
	var bound := _bind_dolly_room()
	var room := bound[0] as Node3D
	var actions := bound[1] as RoomConceptActions
	var registry := actions._concept_registry
	var chair_display := room.get_node(^"ChairCounter/Text") as Label3D
	var guest_display := room.get_node(^"GuestCounter/Text") as Label3D
	actions.use_object(&"chair_dolly")
	actions.use_object(&"chair_dolly")
	_expect(actions.use_object(&"chair_counter"), "checking the chair display must succeed")
	_expect(registry.get_concept_snapshot_by_key(&"chairs").value_current == 2, "no step")
	_expect(chair_display.text == "2", "the chair display must mirror chairs")
	var entries := actions.get_object_order_entries(&"chair_counter")
	_expect(
		entries.size() == 1 and entries[0]["text"] == "Chair Counter checked\n └── chairs = 2",
		"the check must log the mirrored value"
	)

	var types := ObjectInteractionType.InteractionType
	_expect(
		actions.get_interaction_type(&"guest_counter") == types.INPUT_NEEDED,
		"a named counter must ask for a typed value"
	)
	_expect(
		actions.get_interaction_type(&"chair_counter") == types.CHECK_ONLY,
		"a mirror display must only be checked"
	)
	_expect(actions.set_counter_value(&"guest_counter", 5), "typing 5 must set it")
	_expect(guest_display.text == "5", "the guest monitor must read 5")
	_expect(actions.set_counter_value(&"guest_counter", 2), "a lower value must also work")
	_expect(registry.get_concept_snapshot(&"guest_counter").value_current == 2, "guests = 2")
	_expect(guest_display.text == "2", "the guest monitor must read 2")
	_expect(not actions.set_counter_value(&"chair_counter", 9), "a mirror display can't be set")
	_expect(chair_display.text == "2", "setting guests must not touch the chair display")
	actions.reset_room_objects()
	_expect(guest_display.text == "0", "reset must return a typed counter to 0")
	room.free()


func _test_copy_counter_keeps_its_copy() -> void:
	var room := Node3D.new()
	root.add_child(room)
	_add_prop(room, "VisitorToken").set_meta(&"endless_supply", true)
	_add_prop(room, "VisitorTray")
	var copy_text := _add_counter(room, "VisitorCounter")
	var registry := WorldInteractionRegistry.new()
	var actions := RoomConceptActions.new(ConceptInteractionRegistry.new(registry), registry)
	actions.bind_room_slots(WorldFloorInteractableBinder.new().bind_floor_root(room, registry))
	var visitors := func() -> int:
		return actions._concept_registry.get_concept_snapshot_by_key(&"visitors").value_current
	for index in 4:
		actions.use_object(&"visitor_token")
		actions.use_object(&"visitor_tray")
	_expect(actions.use_object(&"visitor_counter"), "the bin must make a copy")
	_expect(copy_text.text == "4", "the copy must read visitors = 4")
	for index in 2:
		actions.use_object(&"visitor_token")
		actions.use_object(&"visitor_tray")
	_expect(visitors.call() == 6, "the tray must hold 6")
	_expect(actions.get_tray_token_count(&"visitor_tray") == 6, "the tray must count 6")
	_expect(copy_text.text == "4", "the copy must keep 4 while the tray moves on")
	actions.reset_room_objects()
	_expect(copy_text.text == "0", "reset must return the copy to 0")
	_expect(visitors.call() == 0, "reset must clear visitors")
	room.free()


func _test_dolly_waits_for_the_player_to_step_back() -> void:
	var bound := _bind_dolly_room()
	var room := bound[0] as Node3D
	var actions := bound[1] as RoomConceptActions
	for index in range(1, 7):
		(room.get_node("VisitorChair%d" % index) as Node3D).position = Vector3(index * 2.0, 0, 0)
	var player := Node3D.new()
	room.add_child(player)
	player.position = Vector3(6.0, 0, 0)
	actions._player_node = player
	var messages: Array[String] = []
	actions.action_message_emitted.connect(
		func(_id: StringName, text: String, _error: bool) -> void: messages.append(text)
	)
	for index in 5:
		_expect(actions.use_object(&"chair_dolly"), "the dolly must skip the blocked spot")
	_expect(not (room.get_node(^"VisitorChair3") as Node3D).visible, "no chair lands on the player")
	_expect(not actions.use_object(&"chair_dolly"), "the last spot is under the player")
	_expect(messages.back() == "Step back to make room", "the dolly must ask the player to move")
	var concepts := actions._concept_registry
	_expect(
		concepts.get_concept_snapshot_by_key(&"chairs").value_current == 5,
		"a blocked dolly must not change chairs"
	)
	player.position = Vector3(20.0, 0, 0)
	_expect(actions.use_object(&"chair_dolly"), "stepping back lets the last chair out")
	_expect(
		concepts.get_concept_snapshot_by_key(&"chairs").value_current == 6,
		"the sixth chair counts once the spot is clear"
	)
	room.free()


func _test_floor_2_pieces_return_to_their_supply() -> void:
	var floor_root := (load(FLOOR_2_SCENE) as PackedScene).instantiate() as Node3D
	root.add_child(floor_root)
	var registry := WorldInteractionRegistry.new()
	var actions := RoomConceptActions.new(ConceptInteractionRegistry.new(registry), registry)
	actions.bind_room_slots(
		WorldFloorInteractableBinder.new().bind_floor_root(floor_root, registry)
	)
	var concepts := actions._concept_registry
	for kind: String in ["badge", "form"]:
		var token_id := StringName(kind + "_token")
		var tray_id := StringName(kind + "_tray")
		var key := StringName(kind + "s")
		for index in 5:
			actions.use_object(token_id)
			actions.use_object(tray_id)
		_expect(concepts.get_concept_snapshot_by_key(key).value_current == 5, "%s at 5" % kind)
		_expect(actions.use_object(tray_id), "taking a %s back must succeed" % kind)
		_expect(actions.get_held_token_id() == token_id, "the %s taken back is held" % kind)
		_expect(
			not actions.is_object_focusable(token_id), "the held %s supply stays off focus" % kind
		)
		_expect(
			RoomFocusTargets.is_aimable(actions, token_id),
			"aiming at the %s supply must select it" % kind
		)
		_expect(actions.use_object(token_id), "the %s must return to its supply" % kind)
		_expect(actions.get_held_token_id() == &"", "the hand must be empty after the return")
		_expect(concepts.get_concept_snapshot_by_key(key).value_current == 4, "%s stay 4" % kind)
		_expect(actions.is_object_focusable(token_id), "the %s supply is focusable again" % kind)
		_expect(
			(
				not RoomFocusTargets.is_aimable(actions, tray_id)
				or actions.is_object_focusable(tray_id)
			),
			"aiming adds nothing for pieces that are not held"
		)
	floor_root.free()


func _test_tray_variable_key_override() -> void:
	var room := Node3D.new()
	root.add_child(room)
	for prop_name in ["TotalToken", "FolderTotalToken", "VisitorToken", "StockToken"]:
		_add_prop(room, prop_name).set_meta(&"endless_supply", true)
	_add_prop(room, "TotalTray").set_meta(&"variable_key", "total")
	_add_prop(room, "FolderTotalTray").set_meta(&"variable_key", "total")
	_add_prop(room, "StockTray").set_meta(&"variable_key", "")
	_add_prop(room, "VisitorTray")
	var registry := WorldInteractionRegistry.new()
	var concepts := ConceptInteractionRegistry.new(registry)
	var actions := RoomConceptActions.new(concepts, registry)
	actions.bind_room_slots(WorldFloorInteractableBinder.new().bind_floor_root(room, registry))

	_expect(concepts.has_concept_object(&"total_tray"), "C3 total tray registers")
	_expect(concepts.has_concept_object(&"folder_total_tray"), "C4 total tray also registers")
	_expect(concepts.has_concept_key(&"total"), "override replaces the plural key")
	_expect(not concepts.has_concept_key(&"totals"), "no automatic plural with an override")
	_expect(concepts.has_concept_key(&"stocks"), "empty override keeps the plural")
	_expect(concepts.has_concept_key(&"visitors"), "no override keeps the plural")

	for index in 2:
		actions.use_object(&"total_token")
		actions.use_object(&"total_tray")
	for index in 3:
		actions.use_object(&"folder_total_token")
		_expect(actions.use_object(&"folder_total_tray"), "C4 total accepts folders")
	_expect(concepts.get_concept_snapshot(&"total_tray").value_current == 2, "C3 total is 2")
	_expect(concepts.get_concept_snapshot(&"folder_total_tray").value_current == 3, "C4 total is 3")
	var entries := actions.get_object_order_entries(&"folder_total_tray")
	_expect(
		entries[entries.size() - 1]["text"] == "Folder Total Token placed\n └── total = 3",
		"the log names the C4 tray total"
	)
	_expect(RoomCodeValues.read(actions, 4)["total"] == 3, "RUN reads the C4 tray's own total")

	actions.use_object(&"total_token")
	_expect(not actions.use_object(&"folder_total_tray"), "kind lock still refuses other kinds")
	actions.use_object(&"total_token")
	_expect(actions.use_object(&"folder_total_tray"), "an empty hand takes the last folder back")

	actions.reset_room_objects()
	_expect(concepts.get_concept_snapshot(&"total_tray").value_current == 0, "reset clears C3")
	_expect(concepts.get_concept_snapshot(&"folder_total_tray").value_current == 0, "reset C4")
	actions.use_object(&"folder_total_tray")
	var after_reset := actions.get_object_order_entries(&"folder_total_tray")
	_expect(
		after_reset[0]["text"] == "Folder Total Tray checked\n └── total = 0",
		"a retry check reads the C4 tray, not C3"
	)
	room.free()


func _test_held_reams_stack_in_hand() -> void:
	var room := Node3D.new()
	root.add_child(room)
	for index in range(1, 4):
		var ream := _add_prop(room, "ReamToken%d" % index)
		ream.position = Vector3(0.0, 0.4 + 0.08 * index, 0.0)
		var model := Node3D.new()
		model.name = "Model"
		ream.add_child(model)
	_add_prop(room, "FormToken")
	_add_prop(room, "ReamTray")
	var registry := WorldInteractionRegistry.new()
	var actions := RoomConceptActions.new(ConceptInteractionRegistry.new(registry), registry)
	actions.bind_room_slots(WorldFloorInteractableBinder.new().bind_floor_root(room, registry))
	var middle := room.get_node(^"ReamToken2") as Node3D
	var middle_home := middle.position

	_expect(actions.use_object(&"ream_token_3"), "the top ream must be taken")
	_expect(actions.is_object_focusable(&"ream_token_2"), "the next ream can still be taken")
	_expect(actions.is_object_focusable(&"form_token"), "another kind stays focusable")
	_expect(actions.use_object(&"ream_token_2"), "a second ream must stack in hand")
	_expect(actions.get_held_item_label() == "Ream Token 3 (x2)", "the hand must hold two reams")
	_expect(not (middle.get_node(^"Model") as Node3D).visible, "the stacked ream leaves its spot")
	_expect(actions.use_object(&"ream_tray"), "the held reams must go into the tray")
	_expect(actions.get_tray_token_count(&"ream_tray") == 2, "the tray counts both reams")
	_expect(actions.get_held_token_id() == &"", "the hand is empty after the drop")

	_expect(actions.use_object(&"ream_token_1"), "the last ream must be taken")
	_expect(actions.use_object(&"form_token"), "swapping to another kind still works")
	_expect(actions.get_held_token_id() == &"form_token", "the form is held after the swap")
	var bottom := room.get_node(^"ReamToken1") as Node3D
	_expect((bottom.get_node(^"Model") as Node3D).visible, "the swapped ream is back on show")

	actions.reset_room_objects()
	_expect(middle.position == middle_home, "reset puts the middle ream back in the stack")
	room.free()


func _test_held_piece_prefers_its_own_tray() -> void:
	var room := Node3D.new()
	root.add_child(room)
	var places := {
		"PenBoxToken": Vector3(0.0, 0.5, 0.0),
		"StapleBoxToken": Vector3(0.3, 0.5, 0.0),
		"ReamToken": Vector3(-0.3, 0.5, 0.0),
		"BadgeToken": Vector3(0.0, 0.5, 0.3),
		"FormToken": Vector3(0.0, 0.5, -0.3),
		"StapleBoxTray": Vector3(1.0, 0.4, 0.0),
		"PenBoxTray": Vector3(1.0, 0.8, 0.0),
		"ReamTray": Vector3(1.0, 1.2, 0.0),
		"BadgeTray": Vector3(0.0, 0.4, 1.0),
	}
	for prop_name: String in places:
		_add_prop(room, prop_name).position = places[prop_name]
	room.get_node(^"BadgeToken").set_meta(&"endless_supply", true)
	var registry := WorldInteractionRegistry.new()
	var actions := RoomConceptActions.new(ConceptInteractionRegistry.new(registry), registry)
	actions.bind_room_slots(WorldFloorInteractableBinder.new().bind_floor_root(room, registry))
	var reach := func(slot: InteractableObjectSlot) -> float:
		return Vector2(slot.global_position.x, slot.global_position.z).length()
	var pick := func(aimed: StringName, max_reach: float = 1.5) -> StringName:
		return RoomFocusTargets.find_held_kind_tray(actions, aimed, reach, max_reach)

	_expect(pick.call(&"staple_box_token") == &"", "an empty hand keeps the normal pick")
	actions.use_object(&"pen_box_token")
	_expect(
		pick.call(&"staple_box_token") == &"pen_box_tray",
		"a held pen box picks its tray over a nearer staple box"
	)
	_expect(pick.call(&"", 0.5) == &"", "a tray out of reach is not picked")
	actions.use_object(&"pen_box_tray")
	actions.use_object(&"ream_token")
	_expect(pick.call(&"staple_box_tray") == &"ream_tray", "a held ream picks its row of the shelf")
	actions.use_object(&"ream_tray")
	actions.use_object(&"form_token")
	_expect(pick.call(&"ream_tray") == &"", "a kind with no tray keeps the normal pick")
	actions.use_object(&"badge_token")
	_expect(pick.call(&"form_token") == &"badge_tray", "an endless piece also goes to its tray")
	_expect(pick.call(&"badge_token") == &"", "aiming at the held supply still puts it back")
	actions.reset_room_objects()
	_expect(pick.call(&"pen_box_token") == &"", "after reset the hand is empty again")
	room.free()


func _test_empty_hand_takes_back_the_last_filled_row() -> void:
	var room := Node3D.new()
	root.add_child(room)
	var places := {
		"PenBoxToken": Vector3(-1.0, 0.5, 0.0),
		"StapleBoxToken": Vector3(-1.0, 0.5, 0.5),
		"ReamToken": Vector3(-1.0, 0.5, -0.5),
		"FormToken": Vector3(0.0, 0.5, 2.0),
		"StapleBoxTray": Vector3(1.0, 0.4, 0.0),
		"PenBoxTray": Vector3(1.0, 0.8, 0.0),
		"ReamTray": Vector3(1.0, 1.2, 0.0),
		"FormTray": Vector3(0.0, 0.4, 3.0),
	}
	for prop_name: String in places:
		_add_prop(room, prop_name).position = places[prop_name]
	var registry := WorldInteractionRegistry.new()
	var actions := RoomConceptActions.new(ConceptInteractionRegistry.new(registry), registry)
	actions.bind_room_slots(WorldFloorInteractableBinder.new().bind_floor_root(room, registry))

	_expect(
		RoomFocusTargets.pick_stacked_row(actions, &"staple_box_tray") == &"staple_box_tray",
		"empty rows keep the row the picker chose"
	)
	actions.use_object(&"pen_box_token")
	actions.use_object(&"pen_box_tray")
	_expect(
		RoomFocusTargets.pick_stacked_row(actions, &"staple_box_tray") == &"pen_box_tray",
		"an empty hand at the shelf targets the filled pen row"
	)
	_expect(
		RoomFocusTargets.pick_stacked_row(actions, &"ream_token") == &"ream_token",
		"a token is never replaced"
	)
	actions.use_object(&"ream_token")
	_expect(
		RoomFocusTargets.pick_stacked_row(actions, &"staple_box_tray") == &"staple_box_tray",
		"a full hand keeps the picker's choice"
	)
	actions.use_object(&"ream_tray")
	actions.use_object(&"form_token")
	actions.use_object(&"form_tray")
	_expect(
		RoomFocusTargets.pick_stacked_row(actions, &"pen_box_tray") == &"ream_tray",
		"the last filled row of this shelf wins, not another table's tray"
	)
	_expect(
		RoomFocusTargets.pick_stacked_row(actions, &"form_tray") == &"form_tray",
		"a lone tray is unchanged"
	)
	_expect(
		actions.use_object(RoomFocusTargets.pick_stacked_row(actions, &"staple_box_tray")),
		"take the ream back"
	)
	_expect(actions.get_held_token_id() == &"ream_token", "the ream is held again")
	_expect(actions.get_tray_token_count(&"ream_tray") == 0, "the ream row is empty")
	actions.use_object(&"ream_token")
	_expect(
		RoomFocusTargets.pick_stacked_row(actions, &"staple_box_tray") == &"pen_box_tray",
		"with the ream gone the pen row is next"
	)
	_expect(actions.use_object(&"pen_box_tray"), "the pen box comes back")
	_expect(actions.get_held_token_id() == &"pen_box_token", "the pen box is held")
	actions.reset_room_objects()
	_expect(
		RoomFocusTargets.pick_stacked_row(actions, &"staple_box_tray") == &"staple_box_tray",
		"after reset the shelf is empty again"
	)
	room.free()


func _copy_count(actions: RoomConceptActions, tray_id: StringName) -> int:
	var live := 0
	for copy: Node3D in actions._tray_copies_by_id.get(tray_id, []):
		live += 1 if is_instance_valid(copy) else 0
	return live
