class_name TokenAndTrayActions
extends RefCounted

## Handles removable/stackable token pickup, swapping, return, tray placement,
## tray checking, and 3D token snapping inside a floor room.

const ACTION := ConceptInteractionRegistry.InteractionAction
const ENDLESS_SUPPLY_META := &"endless_supply"
## Tray drops, take-backs and chair moves only stage a count; Pip checks the confirm.
const UNCONFIRMED_ACTIONS: Array[StringName] = [
	&"place_token", &"remove_token", &"count_prop", &"put_away_prop", &"step_counter"
]
const STACK_STEP := 0.022
const MAX_STACK_LAYERS := 3

const TRAY_DROP_SPOTS := {
	"guest":
	[
		Vector3(-0.09, 0.025, 0.0),
		Vector3(0.0, 0.025, 0.0),
		Vector3(0.09, 0.025, 0.0),
	],
	"badge":
	[
		Vector3(-0.08, 0.02, -0.05),
		Vector3(0.08, 0.02, -0.05),
		Vector3(0.0, 0.02, 0.06),
	],
	"visitor":
	[
		Vector3(-0.08, 0.02, -0.04),
		Vector3(0.08, 0.02, -0.04),
		Vector3(0.0, 0.02, 0.05),
	],
}


static func use_token(actions: RoomConceptActions, token_id: StringName) -> bool:
	if actions._held_token_ids.has(token_id):
		for held_id in actions._held_token_ids:
			restore_token_home(actions, held_id)
		actions._held_token_ids.clear()
		var return_detail := "%s returned" % actions._get_object_label(token_id)
		actions._record_interaction_order(token_id, &"return_token", return_detail)
		actions.held_item_changed.emit(actions.get_held_item_label())
		actions.show_custom_operation(token_id, return_detail)
		actions.action_message_emitted.emit(token_id, return_detail, false)
		return true

	if actions._token_tray_by_id.has(token_id):
		var tray_id := actions._token_tray_by_id[token_id] as StringName
		remove_token_from_tray(actions, token_id, tray_id)

	var kind := String(actions._token_kinds_by_id.get(token_id, ""))
	var is_stackable := ObjectInteractionType.has_purpose(
		token_id,
		ObjectInteractionType.InteractionType.STACKABLE,
		actions._get_visual_node(token_id)
	)
	var can_stack := (
		not actions._held_token_ids.is_empty()
		and is_stackable
		and actions._get_held_token_kind() == kind
	)
	var was_holding := not actions._held_token_ids.is_empty() and not can_stack
	if was_holding:
		for prev_id in actions._held_token_ids:
			restore_token_home(actions, prev_id)
		actions._held_token_ids.clear()

	actions._held_token_ids.append(token_id)
	set_token_mesh_visible(actions, token_id, false)
	var token_label := actions._get_object_label(token_id)
	var obtain_detail := (
		"Stacked %s (x%d)" % [token_label, actions._held_token_ids.size()]
		if can_stack
		else ("Swapped to %s" % token_label if was_holding else "%s obtained" % token_label)
	)
	if can_stack and not actions._recorded_steps.is_empty():
		var last_step := actions._recorded_steps[actions._recorded_steps.size() - 1]
		last_step["text"] = obtain_detail
		last_step["action"] = &"stack_token"
		actions.recorded_steps_changed.emit(actions.get_recorded_steps())
	else:
		var action_key := &"swap_token" if was_holding else &"pick_token"
		actions._record_interaction_order(token_id, action_key, obtain_detail)
	actions._reset_object_indicator_idle(token_id)
	actions.token_picked_up.emit(token_id, kind)
	actions.held_item_changed.emit(actions.get_held_item_label())
	actions.show_custom_operation(token_id, obtain_detail)
	actions.action_message_emitted.emit(token_id, obtain_detail, false)
	return true


static func use_tray(actions: RoomConceptActions, tray_id: StringName) -> bool:
	var placed_list := actions._tray_tokens_by_id[tray_id] as Array
	if actions._held_token_ids.is_empty():
		return _use_tray_empty_hand(actions, tray_id, placed_list)

	var expected_kind := String(actions._tray_kinds_by_id.get(tray_id, ""))
	var held_kind := actions._get_held_token_kind()
	if not expected_kind.is_empty() and held_kind != expected_kind:
		var reason := "Needs %s token, holding %s" % [expected_kind, held_kind]
		actions._concept_registry.concept_action_rejected.emit(tray_id, ACTION.SET_VALUE, reason)
		actions.show_custom_operation(tray_id, "Only %s allowed" % expected_kind, true)
		actions.action_message_emitted.emit(tray_id, reason, true)
		return false

	var batch := actions._held_token_ids.duplicate()
	var next_count := placed_list.size() + batch.size()
	if not actions._concept_registry.perform_player_action(tray_id, ACTION.SET_VALUE, next_count):
		return false

	actions._held_token_ids.clear()
	for token_id in batch:
		placed_list.append(token_id)
		if is_endless(actions, token_id):
			add_copy_to_tray(actions, token_id, tray_id, placed_list.size() - 1)
		else:
			actions._token_tray_by_id[token_id] = tray_id
			snap_token_into_tray(actions, token_id, tray_id, placed_list.size() - 1, expected_kind)
		actions._reset_object_indicator_idle(token_id)
	actions._apply_value_display(tray_id, str(next_count))
	RoomActionHistory.update_display_counters(actions._display_counters, next_count)
	var variable_name := String(actions._tray_variable_keys_by_id[tray_id])
	var placed_label := (
		"%s (x%d)" % [actions._get_object_label(batch[0]), batch.size()]
		if batch.size() > 1
		else actions._get_object_label(batch[0])
	)
	var place_detail := "%s placed\n └── %s = %d" % [placed_label, variable_name, next_count]
	actions._record_interaction_order(tray_id, &"place_token", place_detail)
	actions.show_custom_operation(tray_id, "%s placed" % placed_label)
	actions.token_placed.emit(batch[batch.size() - 1], tray_id, next_count)
	actions.held_item_changed.emit(actions.get_held_item_label())
	actions.action_message_emitted.emit(tray_id, "%s = %d" % [variable_name, next_count], false)
	return true


static func _use_tray_empty_hand(
	actions: RoomConceptActions, tray_id: StringName, placed_list: Array
) -> bool:
	if placed_list.is_empty():
		var variable_key := actions._tray_variable_keys_by_id[tray_id] as StringName
		var current := actions._concept_registry.get_concept_snapshot(tray_id)
		var count := int(current.value_current) if current != null else 0
		RoomActionHistory.update_display_counters(actions._display_counters, count)
		var tray_label := actions._get_object_label(tray_id)
		var check_detail := "%s checked\n └── %s = %d" % [tray_label, String(variable_key), count]
		actions._record_interaction_order(tray_id, &"check_tray", check_detail)
		actions.show_custom_operation(tray_id, "%s checked" % tray_label)
		actions.action_message_emitted.emit(tray_id, check_detail, false)
		return true

	var last_token_id := placed_list[placed_list.size() - 1] as StringName
	remove_token_from_tray(actions, last_token_id, tray_id)
	actions._held_token_ids.append(last_token_id)
	set_token_mesh_visible(actions, last_token_id, false)
	actions._reset_object_indicator_idle(last_token_id)
	var remove_count := actions.get_tray_token_count(tray_id)
	var remove_var := String(actions._tray_variable_keys_by_id[tray_id])
	var remove_detail := (
		"%s obtained\n └── %s = %d"
		% [actions._get_object_label(last_token_id), remove_var, remove_count]
	)
	actions._record_interaction_order(tray_id, &"remove_token", remove_detail)
	actions.token_picked_up.emit(
		last_token_id, String(actions._token_kinds_by_id.get(last_token_id, ""))
	)
	actions.held_item_changed.emit(actions.get_held_item_label())
	actions.show_custom_operation(tray_id, "%s obtained" % actions._get_object_label(last_token_id))
	return true


## A tray's, set-out chairs' or tap counter's count only reaches its variable once the
## player holds E to confirm it.
static func needs_confirm(actions: RoomConceptActions, object_id: StringName) -> bool:
	match actions.get_prop_role(object_id):
		RoomConceptActions.PropRole.TRAY:
			return true
		RoomConceptActions.PropRole.COUNTABLE, RoomConceptActions.PropRole.SPARE_STORE:
			return not actions._spare_prop_ids.is_empty()
		RoomConceptActions.PropRole.COUNTER_DISPLAY:
			var node := actions._get_visual_node(object_id)
			return node != null and bool(node.get_meta(RoomConceptActions.TAP_COUNT_META, false))
	return false


## The count holding E would confirm, and the variable it goes to.
static func pending_count(actions: RoomConceptActions, object_id: StringName) -> Dictionary:
	var role := actions.get_prop_role(object_id)
	if role == RoomConceptActions.PropRole.TRAY:
		return {
			"variable": String(actions._tray_variable_keys_by_id[object_id]),
			"count": actions.get_tray_token_count(object_id),
		}
	if role == RoomConceptActions.PropRole.COUNTER_DISPLAY:
		var snap := actions._concept_registry.get_concept_snapshot(object_id)
		var value: Variant = snap.value_current if snap != null else null
		return {
			"variable": String(snap.concept_key) if snap != null else String(object_id),
			"count": int(value) if typeof(value) in [TYPE_INT, TYPE_FLOAT] else 0,
		}
	var group_key := actions._countable_group_by_id.get(object_id, &"chairs") as StringName
	return {"variable": String(group_key), "count": actions._counted_prop_ids.size()}


static func confirm_count(actions: RoomConceptActions, object_id: StringName) -> int:
	actions._history.push_state(RoomRetrace.capture_state(actions))
	var pending := pending_count(actions, object_id)
	var count := int(pending["count"])
	if actions.get_prop_role(object_id) == RoomConceptActions.PropRole.COUNTER_DISPLAY:
		# An untouched counter still shows "--", so confirming 0 must write it.
		actions._concept_registry.apply_runtime_value(StringName(pending["variable"]), count, true)
		RoomActionHistory.set_counter_label_text(actions._get_visual_node(object_id), str(count))
		actions._apply_value_display(object_id, str(count))
		RoomActionHistory.update_display_counters(actions._display_counters, count)
	var result := "%s = %d" % [pending["variable"], count]
	var detail := "%s confirmed\n └── %s" % [actions._get_object_label(object_id), result]
	actions._record_interaction_order(object_id, &"confirm_count", detail)
	actions.show_custom_operation(object_id, result)
	actions.action_message_emitted.emit(object_id, result, false)
	return count


static func remove_token_from_tray(
	actions: RoomConceptActions, token_id: StringName, tray_id: StringName
) -> void:
	var placed_list := actions._tray_tokens_by_id[tray_id] as Array
	placed_list.remove_at(placed_list.rfind(token_id))
	actions._token_tray_by_id.erase(token_id)
	if is_endless(actions, token_id):
		remove_last_copy(actions, tray_id)
	var next_count := placed_list.size()
	actions._concept_registry.perform_player_action(tray_id, ACTION.SET_VALUE, next_count)
	actions._apply_value_display(tray_id, str(next_count))
	RoomActionHistory.update_display_counters(actions._display_counters, next_count)
	actions.token_removed.emit(token_id, tray_id, next_count)


static func snap_token_into_tray(
	actions: RoomConceptActions,
	token_id: StringName,
	tray_id: StringName,
	slot_index: int,
	token_kind: String
) -> void:
	var token_node := actions._get_visual_node(token_id)
	var tray_node := actions._get_visual_node(tray_id)
	if token_node == null or tray_node == null:
		return
	set_token_mesh_visible(actions, token_id, true)
	if not token_node.is_inside_tree() or not tray_node.is_inside_tree():
		return
	var marker := tray_node.get_node_or_null("DropSpot%d" % (slot_index + 1)) as Node3D
	if marker != null:
		token_node.global_transform = marker.global_transform
		return
	var spots: Array = TRAY_DROP_SPOTS.get(token_kind, [Vector3(0.0, 0.02, 0.0)])
	var local_spot: Vector3 = spots[mini(slot_index, spots.size() - 1)]
	token_node.global_position = tray_node.to_global(local_spot)


static func restore_token_home(actions: RoomConceptActions, token_id: StringName) -> void:
	var token_node := actions._get_visual_node(token_id)
	if token_node == null or not actions._token_home_transforms.has(token_id):
		return
	var home_parent: Node = actions._token_home_parents.get(token_id, null)
	if home_parent != null and is_instance_valid(home_parent):
		if token_node.get_parent() != home_parent:
			token_node.reparent(home_parent, false)
	token_node.transform = actions._token_home_transforms[token_id]
	set_token_mesh_visible(actions, token_id, true)


static func set_token_mesh_visible(
	actions: RoomConceptActions, token_id: StringName, is_visible: bool
) -> void:
	var token_node := actions._get_visual_node(token_id)
	if token_node == null or is_endless(actions, token_id):
		return
	for child in token_node.get_children():
		if child is InteractableObjectSlot:
			continue
		if child is Node3D:
			(child as Node3D).visible = is_visible


static func is_endless(actions: RoomConceptActions, token_id: StringName) -> bool:
	var token_node := actions._get_visual_node(token_id)
	return token_node != null and bool(token_node.get_meta(ENDLESS_SUPPLY_META, false))


## An endless supply never leaves home: each piece placed is a visual copy of its model.
static func add_copy_to_tray(
	actions: RoomConceptActions, token_id: StringName, tray_id: StringName, slot_index: int
) -> void:
	var token_node := actions._get_visual_node(token_id)
	var tray_node := actions._get_visual_node(tray_id)
	if token_node == null or tray_node == null:
		return
	var copy := Node3D.new()
	(actions._tray_copies_by_id[tray_id] as Array).append(copy)
	token_node.get_parent().add_child(copy)
	for child in token_node.get_children():
		if child is VisualInstance3D or child.name == &"Model":
			copy.add_child(child.duplicate())

	var spot_count := 0
	while tray_node.has_node("DropSpot%d" % (spot_count + 1)):
		spot_count += 1
	if spot_count == 0:
		copy.global_position = tray_node.global_position
		return
	var layer := floori(float(slot_index) / spot_count)
	var spot := tray_node.get_node("DropSpot%d" % (slot_index % spot_count + 1)) as Node3D
	copy.global_transform = spot.global_transform.translated_local(Vector3.UP * STACK_STEP * layer)
	# shortcut: past this height the pile stops growing and only the number goes up.
	copy.visible = layer < MAX_STACK_LAYERS


static func remove_last_copy(actions: RoomConceptActions, tray_id: StringName) -> void:
	var copies := actions._tray_copies_by_id.get(tray_id, []) as Array
	if copies.is_empty():
		return
	var copy := copies.pop_back() as Node3D
	if is_instance_valid(copy):
		copy.free()


static func clear_copies(actions: RoomConceptActions, tray_id: StringName) -> void:
	while not (actions._tray_copies_by_id.get(tray_id, []) as Array).is_empty():
		remove_last_copy(actions, tray_id)
