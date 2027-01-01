class_name RoomRetrace
extends RefCounted

## Handles Pip execution retrace replay (chairs, trays, counters) and full room
## state capture/restore for unlimited Undo/Redo.

const INDICATOR_STATE := InteractionIndicatorSnapshot.IndicatorState


static func retrace_object_value(
	actions: RoomConceptActions, object_id: StringName, target_value: Variant
) -> void:
	if object_id == &"group_chairs":
		var target_count := maxi(int(target_value), 0)
		var marked := 0
		for prop_id_variant in actions._countable_group_by_id.keys():
			if marked >= target_count:
				break
			var prop_id := prop_id_variant as StringName
			actions._counted_prop_ids[prop_id] = true
			if actions._spare_prop_ids.has(prop_id):
				RoomChairSupply.set_spare_shown(actions, prop_id, true)
			if (
				actions._interaction_registry != null
				and actions._interaction_registry.has_object(prop_id)
			):
				actions._interaction_registry.set_object_state(prop_id, INDICATOR_STATE.COMPLETE)
			marked += 1
		actions._concept_registry.apply_runtime_value(&"chairs", marked, true)
		RoomActionHistory.update_display_counters(actions._display_counters, marked)
		actions._record_interaction_order(
			object_id,
			StringName("retrace_chairs_%d" % actions._next_order_number),
			"Visitor Chairs\n └── chairs = %d" % marked
		)
		return

	if RoomPropStock.retrace(actions, object_id, target_value):
		return
	var role := int(actions._roles_by_id.get(object_id, RoomConceptActions.PropRole.NONE))
	if role == RoomConceptActions.PropRole.TRAY:
		fill_tray(actions, object_id, maxi(int(target_value), 0))
		var placed_list := actions._tray_tokens_by_id[object_id] as Array
		var variable_key := (
			actions._tray_variable_keys_by_id.get(object_id, object_id) as StringName
		)
		var tray_snap := actions._concept_registry.get_concept_snapshot(object_id)
		var registry_key := tray_snap.concept_key if tray_snap != null else variable_key
		actions._concept_registry.apply_runtime_value(registry_key, placed_list.size(), true)
		actions._show_value(object_id, placed_list.size())
		var tray_label := actions._get_object_label(object_id)
		var detail := "%s\n └── %s = %d" % [tray_label, String(variable_key), placed_list.size()]
		actions._record_interaction_order(
			object_id, StringName("retrace_tray_%d" % actions._next_order_number), detail
		)
		return

	if role == RoomConceptActions.PropRole.COUNTER_DISPLAY:
		var counter_snap := actions._concept_registry.get_concept_snapshot(object_id)
		var counter_key := counter_snap.concept_key if counter_snap != null else object_id
		actions._concept_registry.apply_runtime_value(counter_key, target_value, true)
		actions._show_value(object_id, int(target_value))
		var counter_detail := (
			"%s\n └── %s = %s"
			% [actions._get_object_label(object_id), String(counter_key), str(target_value)]
		)
		actions._record_interaction_order(
			object_id, StringName("retrace_counter_%d" % actions._next_order_number), counter_detail
		)


## Fills a tray up to desired with free pieces of the kind it takes, then copies of an endless
## supply of that kind; prefer_endless uses the copies first, as a copier would.
static func fill_tray(
	actions: RoomConceptActions, tray_id: StringName, desired: int, prefer_endless := false
) -> void:
	var kind := TokenAndTrayActions.tray_kind(actions, tray_id)
	var placed_list := actions._tray_tokens_by_id[tray_id] as Array
	var free_ids: Array[StringName] = []
	var endless_id: StringName = &""
	for token_id: StringName in actions._token_kinds_by_id:
		if actions._token_tray_by_id.has(token_id):
			continue
		if not kind.is_empty() and String(actions._token_kinds_by_id[token_id]) != kind:
			continue
		if TokenAndTrayActions.is_endless(actions, token_id):
			endless_id = token_id
		else:
			free_ids.append(token_id)
	if prefer_endless and endless_id != &"":
		free_ids.clear()
	for token_id in free_ids:
		if placed_list.size() >= desired:
			break
		placed_list.append(token_id)
		actions._token_tray_by_id[token_id] = tray_id
		TokenAndTrayActions.snap_token_into_tray(
			actions, token_id, tray_id, placed_list.size() - 1, kind
		)
	while endless_id != &"" and placed_list.size() < desired:
		placed_list.append(endless_id)
		TokenAndTrayActions.add_copy_to_tray(actions, endless_id, tray_id, placed_list.size() - 1)


static func capture_state(actions: RoomConceptActions) -> Dictionary:
	var concept_values: Dictionary = {}
	for snap: ConceptObjectSnapshot in actions._concept_registry.get_all_snapshots():
		if snap != null and snap.concept_key != &"":
			concept_values[snap.concept_key] = snap.value_current
	return {
		"held": actions._held_token_ids.duplicate(),
		"trays": actions._tray_tokens_by_id.duplicate(true),
		"counted": actions._counted_prop_ids.duplicate(true),
		"orders": actions._order_history_by_id.duplicate(true),
		"steps": actions._recorded_steps.duplicate(true),
		"next_order": actions._next_order_number,
		"last_obj": actions._last_recorded_object_id,
		"last_act": actions._last_recorded_action_key,
		"pending_key": actions._pending_group_key,
		"pending_anchor": actions._pending_group_anchor_id,
		"pending_count": actions._pending_group_count,
		"concepts": concept_values,
		"displays": _capture_displays(actions),
	}


## What each counter shows (its number and its prompt), so undo puts back "--" or a count
## that only reached the register.
static func _capture_displays(actions: RoomConceptActions) -> Dictionary:
	var displays: Dictionary = {}
	for object_id: StringName in actions._roles_by_id:
		if actions.get_prop_role(object_id) == RoomConceptActions.PropRole.COUNTER_DISPLAY:
			displays[object_id] = [
				RoomActionHistory.get_counter_label_text(actions._get_visual_node(object_id)),
				actions._get_value_display(object_id),
			]
	return displays


static func restore_state(actions: RoomConceptActions, state: Dictionary) -> void:
	actions._held_token_ids.clear()
	for tid in state.get("held", []):
		actions._held_token_ids.append(tid as StringName)
	actions._token_tray_by_id.clear()
	for tok_var in actions._token_home_transforms.keys():
		var tok_id := tok_var as StringName
		TokenAndTrayActions.restore_token_home(actions, tok_id)
		if actions._held_token_ids.has(tok_id):
			TokenAndTrayActions.set_token_mesh_visible(actions, tok_id, false)
	var trays_saved: Dictionary = state.get("trays", {})
	for tray_var in actions._tray_tokens_by_id.keys():
		var tray_id := tray_var as StringName
		var placed := actions._tray_tokens_by_id[tray_id] as Array
		placed.clear()
		TokenAndTrayActions.clear_copies(actions, tray_id)
		var kind := String(actions._tray_kinds_by_id.get(tray_id, ""))
		for tok_var in trays_saved.get(tray_id, []):
			var tok_id := tok_var as StringName
			placed.append(tok_id)
			if TokenAndTrayActions.is_endless(actions, tok_id):
				TokenAndTrayActions.add_copy_to_tray(actions, tok_id, tray_id, placed.size() - 1)
				continue
			actions._token_tray_by_id[tok_id] = tray_id
			TokenAndTrayActions.snap_token_into_tray(
				actions, tok_id, tray_id, placed.size() - 1, kind
			)
		actions._apply_value_display(tray_id, str(placed.size()))
	actions._counted_prop_ids = (state.get("counted", {}) as Dictionary).duplicate(true)
	for slot_var in actions._slots_by_id.keys():
		var sid := slot_var as StringName
		var st := (
			INDICATOR_STATE.COMPLETE if actions._counted_prop_ids.has(sid) else INDICATOR_STATE.IDLE
		)
		if actions._interaction_registry != null and actions._interaction_registry.has_object(sid):
			actions._interaction_registry.set_object_state(sid, st)
	for spare_id in actions._spare_prop_ids:
		RoomChairSupply.stop_prop_tween(actions, spare_id)
		RoomChairSupply.set_spare_shown(actions, spare_id, actions._counted_prop_ids.has(spare_id))
	RoomChairSupply.sync_chair_props(actions, actions._counted_prop_ids.size())
	actions._order_history_by_id = (state.get("orders", {}) as Dictionary).duplicate(true)
	actions._recorded_steps.clear()
	for entry in state.get("steps", []):
		actions._recorded_steps.append(entry as Dictionary)
	actions._next_order_number = int(state.get("next_order", 1))
	actions._last_recorded_object_id = state.get("last_obj", &"") as StringName
	actions._last_recorded_action_key = state.get("last_act", &"") as StringName
	actions._pending_group_key = state.get("pending_key", &"") as StringName
	actions._pending_group_anchor_id = state.get("pending_anchor", &"") as StringName
	actions._pending_group_count = int(state.get("pending_count", 0))
	var concepts_saved: Dictionary = state.get("concepts", {})
	for key_var in concepts_saved.keys():
		var ckey := key_var as StringName
		actions._concept_registry.apply_runtime_value(ckey, concepts_saved[ckey], true)
	var displays_saved: Dictionary = state.get("displays", {})
	for counter_id: StringName in displays_saved:
		var shown: Array = displays_saved[counter_id]
		RoomActionHistory.set_counter_label_text(
			actions._get_visual_node(counter_id), String(shown[0])
		)
		actions._apply_value_display(counter_id, String(shown[1]))
	actions.held_item_changed.emit(actions.get_held_item_label())
	actions.recorded_steps_changed.emit(actions.get_recorded_steps())
	actions.group_count_changed.emit(
		actions._pending_group_key, actions._pending_group_count, actions._pending_group_count > 0
	)


static func keep_as_start(actions: RoomConceptActions) -> void:
	var state := capture_state(actions)
	state["held"] = []
	state["orders"] = {}
	state["steps"] = []
	state["next_order"] = 1
	state["last_obj"] = &""
	state["last_act"] = &""
	state["pending_key"] = &""
	state["pending_anchor"] = &""
	state["pending_count"] = 0
	actions._start_state = state
