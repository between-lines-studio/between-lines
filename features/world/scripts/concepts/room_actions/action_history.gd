class_name RoomActionHistory
extends RefCounted

## Unlimited undo/redo snapshot stack for interactive office room actions.
## Each snapshot is a lightweight Dictionary of IDs, counts, and sidebar entries.

var _undo_stack: Array[Dictionary] = []
var _redo_stack: Array[Dictionary] = []


func push_state(state: Dictionary) -> void:
	_undo_stack.append(state.duplicate(true))
	_redo_stack.clear()


func undo(current_state: Dictionary) -> Dictionary:
	if _undo_stack.is_empty():
		return {}
	_redo_stack.append(current_state.duplicate(true))
	return (_undo_stack.pop_back() as Dictionary).duplicate(true)


func redo(current_state: Dictionary) -> Dictionary:
	if _redo_stack.is_empty():
		return {}
	_undo_stack.append(current_state.duplicate(true))
	return (_redo_stack.pop_back() as Dictionary).duplicate(true)


func clear() -> void:
	_undo_stack.clear()
	_redo_stack.clear()


func can_undo() -> bool:
	return not _undo_stack.is_empty()


func can_redo() -> bool:
	return not _redo_stack.is_empty()


static func extract_kind_prefix(object_id: StringName, suffix_keyword: String) -> String:
	var lower := String(object_id).to_lower()
	var idx := lower.find("_%s" % suffix_keyword)
	if idx > 0:
		return lower.substr(0, idx)
	return lower


static func pluralize_kind(kind: String) -> StringName:
	if kind.is_empty():
		return &"value"
	if kind.ends_with("s"):
		return StringName(kind)
	return StringName("%ss" % kind)


static func set_counter_label_text(counter_node: Node3D, value_text: String) -> void:
	if counter_node == null or not is_instance_valid(counter_node):
		return
	var text_node := counter_node.get_node_or_null(^"Text")
	if text_node is Label3D:
		(text_node as Label3D).text = value_text


static func update_display_counters(counters: Array[Node3D], value: int) -> void:
	for counter_node in counters:
		if counter_node == null or not is_instance_valid(counter_node):
			continue
		if counter_node.name.to_lower() == "numericcounter":
			set_counter_label_text(counter_node, str(value))


static func sync_group_highlights(
	countable_group_by_id: Dictionary,
	counted_prop_ids: Dictionary,
	interaction_registry: WorldInteractionRegistry,
	group_key: StringName,
	count: int
) -> void:
	var lit := 0
	for cid_var in countable_group_by_id.keys():
		if countable_group_by_id[cid_var] != group_key:
			continue
		var cid := cid_var as StringName
		var state := InteractionIndicatorSnapshot.IndicatorState.IDLE
		if lit < count:
			counted_prop_ids[cid] = true
			state = InteractionIndicatorSnapshot.IndicatorState.COMPLETE
			lit += 1
		else:
			counted_prop_ids.erase(cid)
		if interaction_registry != null and interaction_registry.has_object(cid):
			interaction_registry.set_object_state(cid, state)
