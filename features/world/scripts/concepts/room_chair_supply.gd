class_name RoomChairSupply
extends RefCounted

## Spare-chair set-out and put-away for RoomConceptActions: spare chairs, spare stores
## (the chair dolly) and the displays that mirror `chairs`.

const ACTION := ConceptInteractionRegistry.InteractionAction
const PLAYER_CLEARANCE := 0.8


static func use_chair_supply(
	room: RoomConceptActions, prop_id: StringName, group: ConceptObjectSnapshot
) -> bool:
	var putting_away := room._spare_prop_ids.has(prop_id)
	var target_id := prop_id
	if not putting_away and room._counted_prop_ids.has(prop_id):
		target_id = find_free_spare(room)
		if target_id == &"":
			var all_out := room._counted_prop_ids.size() > room._spare_prop_ids.size()
			var reason := "No more chairs" if all_out else "Step back to make room"
			room.show_custom_operation(prop_id, reason, true)
			room.action_message_emitted.emit(prop_id, reason, true)
			return false
	if putting_away and not room._counted_prop_ids.has(prop_id):
		return false
	return _move_chair(room, prop_id, target_id, group, putting_away)


static func use_spare_store(room: RoomConceptActions, store_id: StringName) -> bool:
	var group := room._concept_registry.get_concept_snapshot_by_key(&"chairs")
	var target_id := find_free_spare(room)
	if group != null and target_id != &"":
		return _move_chair(room, store_id, target_id, group, false)
	var all_out := room._counted_prop_ids.size() >= room._spare_prop_ids.size()
	var reason := "No chairs on the dolly" if all_out else "Step back to make room"
	room.show_custom_operation(store_id, reason, true)
	room.action_message_emitted.emit(store_id, reason, true)
	return false


static func sync_chair_props(room: RoomConceptActions, chair_count: int) -> void:
	var loaded := room._spare_prop_ids.size()
	for spare_id in room._spare_prop_ids:
		loaded -= 1 if room._counted_prop_ids.has(spare_id) else 0
	for store_id in room._spare_stores:
		room._apply_value_display(store_id, str(chair_count))
		var store := room._get_visual_node(store_id)
		if store == null:
			continue
		for load_node: Node3D in store.find_children("Load*", "Node3D", true, false):
			load_node.visible = load_node.name.trim_prefix("Load").to_int() <= loaded
	for counter_id: StringName in room._counter_mirror_keys:
		if room._counter_mirror_keys[counter_id] == &"chairs":
			room._set_counter_label_text(room._get_visual_node(counter_id), str(chair_count))


static func find_free_spare(room: RoomConceptActions) -> StringName:
	for spare_id in room._spare_prop_ids:
		if room._counted_prop_ids.has(spare_id):
			continue
		var node := room._get_visual_node(spare_id)
		var player := room._player_node
		if player != null and is_instance_valid(player):
			var offset := node.global_position - player.global_position
			if Vector2(offset.x, offset.z).length() < PLAYER_CLEARANCE:
				continue
		return spare_id
	return &""


static func _move_chair(
	room: RoomConceptActions,
	prop_id: StringName,
	target_id: StringName,
	group: ConceptObjectSnapshot,
	putting_away: bool
) -> bool:
	var action := ACTION.DECREMENT if putting_away else ACTION.INCREMENT
	if not room._concept_registry.perform_player_action(group.object_id, action):
		return false
	if putting_away:
		room._counted_prop_ids.erase(target_id)
		room._reset_object_indicator_idle(target_id)
		room._animate_put_away(target_id)
	else:
		room._counted_prop_ids[target_id] = true
		if target_id != prop_id:
			room._set_spare_shown(target_id, true)
		room._animate_set_down(target_id)
	var new_count := room._counted_prop_ids.size()
	room._update_display_counters(new_count)
	sync_chair_props(room, new_count)
	for id: StringName in room._countable_group_by_id:
		if not room._spare_prop_ids.has(id):
			room._apply_value_display(id, str(new_count))
	var summary := "Chair put away" if putting_away else "Chair placed"
	room._record_interaction_order(
		target_id,
		&"put_away_prop" if putting_away else &"count_prop",
		"%s\n └── %s = %d" % [summary, String(group.concept_key), new_count]
	)
	room.show_custom_operation(prop_id, summary)
	room.prop_counted.emit(target_id, group.concept_key, new_count)
	room.action_message_emitted.emit(
		prop_id, "%s = %d" % [String(group.concept_key), new_count], false
	)
	return true
