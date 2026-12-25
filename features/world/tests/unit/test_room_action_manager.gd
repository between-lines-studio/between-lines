extends SceneTree

## Headless tests for RoomConceptActions (AC1) using Floor 1 scene props.

const FLOOR_1_SCENE := "res://features/gameplay/scenes/levels/floor_01_guest_area.tscn"
const ROLE := RoomConceptActions.PropRole
const INDICATOR_STATE := InteractionIndicatorSnapshot.IndicatorState

var _failures: Array[String] = []


func _initialize() -> void:
	_test_floor_1_discovery_and_behaviors()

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
	_expect(actions.get_prop_role(&"badge_token_1") == ROLE.TOKEN, "BadgeToken1 must be TOKEN")
	_expect(
		actions.get_prop_role(&"visitor_chair_1") == ROLE.COUNTABLE,
		"VisitorChair1 must be COUNTABLE"
	)
	_expect(
		actions.get_prop_role(&"numeric_counter") == ROLE.COUNTER_DISPLAY,
		"NumericCounter must be COUNTER_DISPLAY"
	)
	_expect(actions.get_prop_role(&"display_board") == ROLE.INFO_BOARD, "DisplayBoard INFO_BOARD")

	var counter_text := floor_root.get_node(^"Props/Reception/NumericCounter/Text") as Label3D

	# Empty tray (1), repeat same action (stays 1), pick badge (2), place (stacks 3).
	_expect(actions.use_object(&"badge_tray"), "checking empty badge_tray must succeed")
	_expect(actions.get_object_order_numbers(&"badge_tray") == [1], "empty tray check is step 1")
	_expect(actions.use_object(&"badge_tray"), "second empty tray check still succeeds")
	_expect(
		actions.get_object_order_numbers(&"badge_tray") == [1],
		"consecutive identical action on same object must not add duplicate step"
	)

	# C2: Pick up two badge tokens and place in BadgeTray -> badges == 2.
	var badge_node_1 := floor_root.get_node(^"Props/TokenSupply/BadgeToken1") as Node3D
	var badge_model_1 := badge_node_1.get_node(^"Model") as Node3D
	_expect(actions.use_object(&"badge_token_1"), "pick up badge_token_1 must succeed")
	_expect(actions.get_held_token_id() == &"badge_token_1", "must hold badge_token_1")
	_expect(
		actions.get_object_order_number(&"badge_token_1") == 2,
		"picking up first token after tray check must receive order number 2"
	)
	_expect(not badge_model_1.visible, "taken token mesh must be hidden while carried")
	_expect(
		not actions.is_object_focusable(&"badge_token_1"),
		"hidden carried token must not steal focus"
	)
	_expect(actions.use_object(&"badge_tray"), "place badge_token_1 in badge_tray must succeed")
	_expect(badge_model_1.visible, "placed token mesh must become visible on tray")
	_expect(
		(
			interaction_registry.get_indicator_snapshot(&"badge_token_1").indicator_state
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
			and tray_entries[0]["text"] == "Badge Tray checked\n └── badges = 0"
			and tray_entries[1]["text"] == "Badge Token 1 placed\n └── badges = 1"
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
		badge_tray_visual.get_last_operation_text() == "Badge Token 1 placed",
		"BadgeTray must show placed readout"
	)
	_expect(counter_text.text == "1", "NumericCounter must display 1")

	_expect(actions.use_object(&"badge_token_2"), "pick up badge_token_2 must succeed")
	_expect(
		not actions.is_object_focusable(&"badge_token_1"),
		"placed token in tray must not steal focus while player carries another token"
	)
	_expect(actions.use_object(&"badge_tray"), "place badge_token_2 in badge_tray must succeed")
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"badges").value_current == 2,
		"badges must be 2 after second placement"
	)
	_expect(counter_text.text == "2", "NumericCounter must display 2")

	# Wrong token kind rejected by BadgeTray.
	_expect(actions.use_object(&"guest_token_1"), "pick up guest_token_1 must succeed")
	_expect(
		not actions.use_object(&"badge_tray"),
		"placing guest token into badge tray must be rejected"
	)
	_expect(
		actions.get_held_token_id() == &"guest_token_1",
		"rejected placement must keep guest token in hand"
	)
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"badges").value_current == 2,
		"badges must remain 2 after rejected placement"
	)
	# Swapping held token records "Swapped to ..."
	_expect(actions.use_object(&"guest_token_2"), "swapping to guest_token_2 must succeed")
	var swap_entries := actions.get_object_order_entries(&"guest_token_2")
	_expect(
		swap_entries.size() == 1 and swap_entries[0]["text"] == "Swapped to Guest Token 2",
		"swapping while holding another token must log Swapped to ..."
	)
	# Return guest token to supply.
	_expect(actions.use_object(&"guest_token_2"), "using held token again must return it")
	_expect(actions.get_held_token_id() == &"", "hand must be empty after return")

	# Empty hand on filled tray picks up last badge and decrements count.
	_expect(actions.use_object(&"badge_tray"), "empty-hand use on badge_tray removes last badge")
	_expect(actions.get_held_token_id() == &"badge_token_2", "must now hold removed badge_token_2")
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"badges").value_current == 1,
		"badges must decrement to 1"
	)
	_expect(counter_text.text == "1", "NumericCounter must update to 1")
	actions.use_object(&"badge_token_2")

	# C3: Count 4 visitor chairs without double-counting.
	for chair_id in [
		&"visitor_chair_1", &"visitor_chair_2", &"visitor_chair_3", &"visitor_chair_4"
	]:
		_expect(actions.use_object(chair_id), "counting %s must succeed" % String(chair_id))
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"chairs").value_current == 4,
		"chairs must be 4 after counting all four"
	)
	_expect(counter_text.text == "4", "NumericCounter must display 4")
	_expect(
		not actions.use_object(&"visitor_chair_1"), "already-counted chair must not double-count"
	)
	_expect(
		(
			interaction_registry.get_indicator_snapshot(&"visitor_chair_1").indicator_state
			== INDICATOR_STATE.COMPLETE
		),
		"counted chair must show COMPLETE indicator"
	)

	# C4: Place 1 visitor sticker into VisitorTray -> visitors == 1.
	_expect(actions.use_object(&"visitor_token_1"), "pick up visitor_token_1 must succeed")
	_expect(
		actions.use_object(&"visitor_tray"), "place visitor_token_1 in visitor_tray must succeed"
	)
	_expect(
		concept_registry.get_concept_snapshot_by_key(&"visitors").value_current == 1,
		"visitors must be 1"
	)
	_expect(counter_text.text == "1", "NumericCounter must display 1")

	# Single active blue highlight: selecting numeric_counter clears display_board's blue highlight.
	interaction_registry.focus_object(&"display_board")
	interaction_registry.select_focused_object()
	_expect(actions.use_object(&"display_board"), "using display_board must succeed")
	_expect(
		(
			interaction_registry.get_indicator_snapshot(&"display_board").indicator_state
			== INDICATOR_STATE.SELECTED
		),
		"display_board must be SELECTED after press"
	)
	interaction_registry.focus_object(&"numeric_counter")
	interaction_registry.select_focused_object()
	_expect(actions.use_object(&"numeric_counter"), "using numeric_counter must succeed")
	_expect(
		(
			interaction_registry.get_indicator_snapshot(&"display_board").indicator_state
			== INDICATOR_STATE.IDLE
		),
		"previous blue highlight must clear when newer object is interacted"
	)
	_expect(
		(
			actions.get_object_order_number(&"numeric_counter")
			== actions.get_object_order_number(&"display_board") + 1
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
