class_name RoomPropStock
extends RefCounted

## Prop stocks (spare_props): a stock sets out its own spare containers, such as boxes from a
## flat-pack stock or trays from a tray stack, and confirms how many are out to its own
## variable. Its spares' contents add up to its total variable, and Pip's equal-groups check
## compares every spare with the sample.

## The stock's spares, as object ids in set-out order.
const SPARES_META := &"spares"
## The code variable the stock's spares add up to: a String, or challenge number to String.
const TOTAL_VARIABLE_META := &"total_variable"
## The container every spare must match on RUN.
const GROUP_SAMPLE_META := &"group_sample"
const ACTION := ConceptInteractionRegistry.InteractionAction


static func register_stock(actions: RoomConceptActions, slot: InteractableObjectSlot) -> void:
	var spares: Array[StringName] = []
	for spare: Variant in slot.visual_root.get_meta(SPARES_META, []):
		var spare_id := StringName(str(spare))
		spares.append(spare_id)
		actions._spare_prop_ids.append(spare_id)
		actions._spare_store_by_id[spare_id] = slot.object_id
	actions._stock_spares_by_id[slot.object_id] = spares
	actions._concept_registry.register_concept_object(
		ConceptObjectSnapshot.new(
			slot.object_id,
			ConceptObjectSnapshot.ConceptKind.VARIABLE,
			slot.object_id,
			slot.object_label,
			"int",
			0,
			true
		)
	)


static func use_stock(actions: RoomConceptActions, stock_id: StringName) -> bool:
	var spare_id := RoomChairSupply.find_free_spare(actions, stock_id)
	if spare_id == &"":
		var reason := (
			"Nothing left to set out"
			if set_out_count(actions, stock_id) == spares_of(actions, stock_id).size()
			else "Step back to make room"
		)
		actions.show_custom_operation(stock_id, reason, true)
		actions.action_message_emitted.emit(stock_id, reason, true)
		return false
	actions._counted_prop_ids[spare_id] = true
	RoomChairSupply.set_spare_shown(actions, spare_id, true)
	RoomChairSupply.animate_set_down(actions, spare_id)
	_record_count(actions, stock_id, spare_id, &"count_prop", "set out")
	return true


## An empty hand on an empty set-out spare puts it back in its stock.
static func put_away(actions: RoomConceptActions, spare_id: StringName) -> bool:
	var stock_id := actions._spare_store_by_id.get(spare_id, &"") as StringName
	if (
		stock_id == &""
		or not actions._held_token_ids.is_empty()
		or actions.get_tray_token_count(spare_id) > 0
		or not actions._counted_prop_ids.has(spare_id)
	):
		return false
	actions._counted_prop_ids.erase(spare_id)
	actions._reset_object_indicator_idle(spare_id)
	RoomChairSupply.animate_put_away(actions, spare_id)
	_record_count(actions, stock_id, spare_id, &"put_away_prop", "put away")
	return true


static func _record_count(
	actions: RoomConceptActions,
	stock_id: StringName,
	spare_id: StringName,
	action_key: StringName,
	verb: String
) -> void:
	var count := set_out_count(actions, stock_id)
	actions._concept_registry.perform_player_action(stock_id, ACTION.SET_VALUE, count)
	RoomChairSupply.sync_chair_props(actions, actions._counted_prop_ids.size())
	var variable := RoomCodeValues.variable_name(actions, stock_id, actions.challenge_id)
	var summary := "%s %s" % [actions._get_object_label(spare_id), verb]
	actions._record_interaction_order(
		spare_id, action_key, "%s\n └── %s = %d" % [summary, variable, count]
	)
	actions.show_custom_operation(stock_id, summary)
	actions.action_message_emitted.emit(stock_id, "%s = %d" % [variable, count], false)


static func spares_of(actions: RoomConceptActions, stock_id: StringName) -> Array[StringName]:
	var spares: Array[StringName] = []
	spares.assign(actions._stock_spares_by_id.get(stock_id, []))
	return spares


static func set_out_spares(actions: RoomConceptActions, stock_id: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for spare_id in spares_of(actions, stock_id):
		if actions._counted_prop_ids.has(spare_id):
			out.append(spare_id)
	return out


static func set_out_count(actions: RoomConceptActions, stock_id: StringName) -> int:
	return set_out_spares(actions, stock_id).size()


static func total_variable(actions: RoomConceptActions, stock_id: StringName) -> String:
	return RoomCodeValues.challenge_meta(
		actions._get_visual_node(stock_id), TOTAL_VARIABLE_META, actions.challenge_id
	)


static func total_of(actions: RoomConceptActions, stock_id: StringName) -> int:
	var total := 0
	for spare_id in set_out_spares(actions, stock_id):
		total += actions.get_tray_token_count(spare_id)
	return total


## A code line about a stock's total is bound to the stock's first spare.
static func total_anchor(stock_node: Node) -> StringName:
	var spares: Array = stock_node.get_meta(SPARES_META, []) if stock_node != null else []
	return StringName(str(spares[0])) if not spares.is_empty() else &""


static func anchor_of(actions: RoomConceptActions, object_id: StringName) -> StringName:
	var stock_id := actions._spare_store_by_id.get(object_id, &"") as StringName
	return total_anchor(actions._get_visual_node(stock_id)) if stock_id != &"" else object_id


## What Enter at a spare confirms: its stock's total, or {} when the stock has none now.
static func pending_total(actions: RoomConceptActions, spare_id: StringName) -> Dictionary:
	var stock_id := actions._spare_store_by_id.get(spare_id, &"") as StringName
	var variable := total_variable(actions, stock_id) if stock_id != &"" else ""
	if variable.is_empty():
		return {}
	return {"variable": variable, "count": total_of(actions, stock_id)}


## Adds each used stock's set-out count and total to the RUN values.
static func read_values(actions: RoomConceptActions, challenge_id: int, values: Dictionary) -> void:
	for stock_id: StringName in actions._stock_spares_by_id:
		var used := actions._order_history_by_id.has(stock_id)
		for spare_id in spares_of(actions, stock_id):
			used = used or actions._order_history_by_id.has(spare_id)
		if not used:
			continue
		values[RoomCodeValues.variable_name(actions, stock_id, challenge_id)] = set_out_count(
			actions, stock_id
		)
		var total := total_variable(actions, stock_id)
		if not total.is_empty():
			values[total] = total_of(actions, stock_id)


## Multiplying means equal groups: the first stock whose set-out spares do not each match its
## sample, or {} when every group matches.
static func unequal_groups(actions: RoomConceptActions) -> Dictionary:
	for stock_id: StringName in actions._stock_spares_by_id:
		var total := total_variable(actions, stock_id)
		if total.is_empty():
			continue
		var node := actions._get_visual_node(stock_id)
		var sample_id := StringName(str(node.get_meta(GROUP_SAMPLE_META, "")))
		var sample := actions.get_tray_token_count(sample_id)
		var groups: Array[int] = []
		for spare_id in set_out_spares(actions, stock_id):
			groups.append(actions.get_tray_token_count(spare_id))
		for group in groups:
			if group != sample:
				return {
					"variable": total,
					"object_id": total_anchor(node),
					"sample": sample,
					"groups": groups,
				}
	return {}


## Pip's replay: sets out a stock's first spares, or shares a total out across the set-out
## spares as equal as it divides. False when object_id is neither a stock nor an anchor.
static func retrace(actions: RoomConceptActions, object_id: StringName, value: Variant) -> bool:
	var target := maxi(int(value), 0)
	if actions._stock_spares_by_id.has(object_id):
		var index := 0
		for spare_id in spares_of(actions, object_id):
			var out := index < target
			index += 1
			if out and not actions._counted_prop_ids.has(spare_id):
				actions._counted_prop_ids[spare_id] = true
				RoomChairSupply.set_spare_shown(actions, spare_id, true)
				RoomChairSupply.animate_set_down(actions, spare_id)
		_record_retrace(actions, object_id, object_id, set_out_count(actions, object_id))
		return true
	var stock_id := actions._spare_store_by_id.get(object_id, &"") as StringName
	if stock_id == &"" or anchor_of(actions, object_id) != object_id:
		return false
	var out := set_out_spares(actions, stock_id)
	for index in out.size():
		var share := floori(float(target) / out.size()) + (1 if index < target % out.size() else 0)
		var spare_id := out[index]
		RoomRetrace.fill_tray(actions, spare_id, share, true)
		var count := actions.get_tray_token_count(spare_id)
		actions._concept_registry.perform_player_action(spare_id, ACTION.SET_VALUE, count)
		actions._show_value(spare_id, count)
	_record_retrace(actions, object_id, stock_id, total_of(actions, stock_id))
	return true


static func _record_retrace(
	actions: RoomConceptActions, object_id: StringName, stock_id: StringName, count: int
) -> void:
	var variable := (
		RoomCodeValues.variable_name(actions, stock_id, actions.challenge_id)
		if object_id == stock_id
		else total_variable(actions, stock_id)
	)
	actions._concept_registry.perform_player_action(
		stock_id, ACTION.SET_VALUE, set_out_count(actions, stock_id)
	)
	RoomChairSupply.sync_chair_props(actions, actions._counted_prop_ids.size())
	actions._record_interaction_order(
		object_id,
		StringName("retrace_stock_%d" % actions._next_order_number),
		"%s\n └── %s = %d" % [actions._get_object_label(stock_id), variable, count]
	)
