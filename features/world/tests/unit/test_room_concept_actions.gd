extends SceneTree

## Headless tests for RoomConceptActions (AC1) using Floor 1 scene props.

const FLOOR_1_SCENE := "res://features/gameplay/scenes/levels/floor_01_guest_area.tscn"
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
	_expect(actions.get_prop_role(&"guest_tray") == ROLE.TRAY, "GuestTray must be TRAY")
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

	# Single active blue highlight: selecting numeric_counter clears guest_tray's blue highlight.
	interaction_registry.focus_object(&"guest_tray")
	interaction_registry.select_focused_object()
	_expect(actions.use_object(&"guest_tray"), "using guest_tray must succeed")
	_expect(
		(
			interaction_registry.get_indicator_snapshot(&"guest_tray").indicator_state
			== INDICATOR_STATE.SELECTED
		),
		"guest_tray must be SELECTED after press"
	)
	interaction_registry.focus_object(&"numeric_counter")
	interaction_registry.select_focused_object()
	_expect(actions.use_object(&"numeric_counter"), "using numeric_counter must succeed")
	_expect(
		(
			interaction_registry.get_indicator_snapshot(&"guest_tray").indicator_state
			== INDICATOR_STATE.IDLE
		),
		"previous blue highlight must clear when newer object is interacted"
	)
	_expect(
		(
			actions.get_object_order_number(&"numeric_counter")
			== actions.get_object_order_number(&"guest_tray") + 1
		),
		"numeric_counter must receive next sequential order number"
	)

	# Reset restores all trays, chairs, tokens, and counter.
	actions.reset_room_objects()
	_expect(actions.get_recorded_steps().is_empty(), "reset must clear recorded sidebar steps")
	_expect(actions.get_tray_token_count(&"badge_tray") == 0, "reset must clear badge_tray")
	_expect(actions.get_tray_token_count(&"visitor_tray") == 0, "reset must clear visitor_tray")
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"chairs").value_current == 0,
		"reset must restore chairs to 0"
	)
	_expect(counter_text.text == "0", "reset must restore NumericCounter to 0")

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
	_expect(labels.get(&"guest_tray") == "Registration", "the screen must read Registration")
	_expect(labels.get(&"badge_token") == "Badge Token", "unlabelled props keep their name")

	var count := floor_root.get_node(^"Props/Register/NumericCounter/Text") as Label3D
	_expect(count.text == "--", "the register must start blank")
	actions.use_object(&"guest_tray")
	_expect(count.text == "0", "using the registration screen must show 0 guests")
	for badge_id: StringName in [&"badge_token", &"badge_token"]:
		actions.use_object(badge_id)
		actions.use_object(&"badge_tray")
	_expect(count.text == "2", "two badges must show 2")
	for index in 4:
		actions.use_object(&"visitor_chair_1")
	_expect(count.text == "4", "four chairs must show 4")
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
		return actions.get_concept_registry().get_concept_snapshot_by_key(&"chairs").value_current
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
	actions.update_carried_token_visual(player)
	actions.use_object(&"visitor_chair_1")
	actions.use_object(&"visitor_chair_1")
	_expect(
		not (seating.get_node(^"VisitorChair2") as Node3D).visible,
		"a chair must not land on the player"
	)
	_expect((seating.get_node(^"VisitorChair3") as Node3D).visible, "the next spot must be used")
	player.free()
	floor_root.free()
