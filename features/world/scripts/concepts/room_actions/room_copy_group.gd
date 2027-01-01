class_name RoomCopyGroup
extends RefCounted

## copy_group: each press prints one bundle the size of the sample, as it is now, into the
## player's hand from an endless supply. The sample is only read, and a bundle keeps its size.

## The container whose count each press copies.
const COPY_GROUP_META := &"copy_group"
## The endless supply the copier prints.
const COPY_SUPPLY_META := &"copy_supply"


static func register_copier(actions: RoomConceptActions, slot: InteractableObjectSlot) -> void:
	var node := slot.visual_root
	actions._copy_groups_by_id[slot.object_id] = [
		StringName(str(node.get_meta(COPY_GROUP_META, ""))),
		StringName(str(node.get_meta(COPY_SUPPLY_META, ""))),
	]


static func is_copy_supply(actions: RoomConceptActions, object_id: StringName) -> bool:
	for pair: Array in actions._copy_groups_by_id.values():
		if pair[1] == object_id:
			return true
	return false


static func use_copier(actions: RoomConceptActions, copier_id: StringName) -> bool:
	var pair: Array = actions._copy_groups_by_id[copier_id]
	var sample_id := pair[0] as StringName
	var supply_id := pair[1] as StringName
	var sample: Array = actions._tray_tokens_by_id.get(sample_id, [])
	var reason := "%s is empty" % actions._get_object_label(sample_id)
	var kind := String(actions._token_kinds_by_id.get(supply_id, ""))
	for token_id: StringName in sample:
		if actions._token_kinds_by_id.get(token_id, "") != kind:
			reason = (
				"%s can't copy %s"
				% [actions._get_object_label(copier_id), actions._get_object_label(token_id)]
			)
			sample = []
			break
	if sample.is_empty() or kind.is_empty():
		actions.show_custom_operation(copier_id, reason, true)
		actions.action_message_emitted.emit(copier_id, reason, true)
		return false
	var held := actions._held_token_ids
	var stacking := not held.is_empty() and held.count(supply_id) == held.size()
	if not stacking:
		for held_id in held:
			TokenAndTrayActions.return_token(actions, held_id)
		held.clear()
	for index in sample.size():
		held.append(supply_id)
	var detail := "%s printed" % actions.get_held_item_label()
	if stacking and not actions._recorded_steps.is_empty():
		var last_step := actions._recorded_steps[actions._recorded_steps.size() - 1]
		last_step["text"] = detail
		last_step["action"] = &"stack_token"
		actions.recorded_steps_changed.emit(actions.get_recorded_steps())
	else:
		actions._record_interaction_order(copier_id, &"pick_token", detail)
	actions.token_picked_up.emit(supply_id, String(actions._token_kinds_by_id[supply_id]))
	actions.held_item_changed.emit(actions.get_held_item_label())
	actions.show_custom_operation(copier_id, detail)
	actions.action_message_emitted.emit(copier_id, detail, false)
	return true
