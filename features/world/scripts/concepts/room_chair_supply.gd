class_name RoomChairSupply
extends RefCounted

## Spare-chair set-out and put-away for RoomConceptActions: spare chairs, spare stores
## (the chair dolly) and the displays that mirror `chairs`.

const ACTION := ConceptInteractionRegistry.InteractionAction
const PLAYER_CLEARANCE := 0.8
const DROP_HEIGHT := 0.7
const DROP_SECONDS := 0.5
const LIFT_SECONDS := 0.18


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
	for store_id in room._spare_stores:
		room._apply_value_display(store_id, str(chair_count))
		_show_loads(room, store_id, _spares_left(room, &""))
	for stock_id: StringName in room._stock_spares_by_id:
		room._apply_value_display(stock_id, str(RoomPropStock.set_out_count(room, stock_id)))
		_show_loads(room, stock_id, _spares_left(room, stock_id))
	for counter_id: StringName in room._counter_mirror_keys:
		if room._counter_mirror_keys[counter_id] == &"chairs":
			RoomActionHistory.set_counter_label_text(
				room._get_visual_node(counter_id), str(chair_count)
			)


## A store shows the spares still in it as its LoadN children: LoadN is on while N <= left.
static func _show_loads(room: RoomConceptActions, store_id: StringName, left: int) -> void:
	var store := room._get_visual_node(store_id)
	if store == null:
		return
	for load_node: Node3D in store.find_children("Load*", "Node3D", true, false):
		load_node.visible = load_node.name.trim_prefix("Load").to_int() <= left


## Spare chairs have no stock (&""); a prop stock's spares name it.
static func _spares_left(room: RoomConceptActions, stock_id: StringName) -> int:
	var left := 0
	for spare_id in room._spare_prop_ids:
		if room._spare_store_by_id.get(spare_id, &"") == stock_id:
			left += 0 if room._counted_prop_ids.has(spare_id) else 1
	return left


static func find_free_spare(room: RoomConceptActions, stock_id: StringName = &"") -> StringName:
	for spare_id in room._spare_prop_ids:
		if (
			room._counted_prop_ids.has(spare_id)
			or room._spare_store_by_id.get(spare_id, &"") != stock_id
		):
			continue
		var node := room._get_visual_node(spare_id)
		if node == null:
			continue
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
		animate_put_away(room, target_id)
	else:
		room._counted_prop_ids[target_id] = true
		if target_id != prop_id:
			set_spare_shown(room, target_id, true)
		animate_set_down(room, target_id)
	var new_count := room._counted_prop_ids.size()
	RoomActionHistory.update_display_counters(room._display_counters, new_count)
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


static func set_spare_shown(room: RoomConceptActions, prop_id: StringName, shown: bool) -> void:
	var node := room._get_visual_node(prop_id)
	if node == null:
		return
	node.visible = shown
	for shape: CollisionShape3D in node.find_children("*", "CollisionShape3D", true, false):
		shape.disabled = not shown


static func stop_prop_tween(room: RoomConceptActions, prop_id: StringName) -> void:
	var tween := room._prop_tweens.get(prop_id) as Tween
	if tween != null:
		tween.kill()
	room._prop_tweens.erase(prop_id)
	var model := _get_prop_model(room, prop_id)
	if model != null:
		model.position = Vector3.ZERO
		model.scale = Vector3.ONE


static func animate_set_down(room: RoomConceptActions, prop_id: StringName) -> void:
	stop_prop_tween(room, prop_id)
	var model := _get_prop_model(room, prop_id)
	if not can_animate(model):
		return
	model.position = Vector3.UP * DROP_HEIGHT
	model.scale = Vector3.ONE * 0.6
	var tween := model.create_tween().set_parallel()
	(
		tween
		. tween_property(model, ^"position", Vector3.ZERO, DROP_SECONDS)
		. set_trans(Tween.TRANS_BOUNCE)
		. set_ease(Tween.EASE_OUT)
	)
	(
		tween
		. tween_property(model, ^"scale", Vector3.ONE, DROP_SECONDS * 0.5)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)
	room._prop_tweens[prop_id] = tween


static func animate_put_away(room: RoomConceptActions, prop_id: StringName) -> void:
	stop_prop_tween(room, prop_id)
	var model := _get_prop_model(room, prop_id)
	if not can_animate(model):
		set_spare_shown(room, prop_id, false)
		return
	var tween := model.create_tween().set_parallel()
	tween.tween_property(model, ^"position", Vector3.UP * DROP_HEIGHT, LIFT_SECONDS)
	tween.tween_property(model, ^"scale", Vector3.ONE * 0.1, LIFT_SECONDS)
	tween.chain().tween_callback(RoomChairSupply.set_spare_shown.bind(room, prop_id, false))
	room._prop_tweens[prop_id] = tween


static func _get_prop_model(room: RoomConceptActions, prop_id: StringName) -> Node3D:
	var node := room._get_visual_node(prop_id)
	return node.get_node_or_null(^"Model") as Node3D if node != null else null


static func can_animate(model: Node3D) -> bool:
	if model == null or not model.is_inside_tree():
		return false
	var settings := model.get_node_or_null(^"/root/UserSettings")
	return settings == null or not bool(settings.get(&"reduce_motion"))


## Sets chairs to a typed count: the first count spare chairs are set out and the rest
## put away; without spares the chairs are lit instead.
static func set_chair_count(room: RoomConceptActions, prop_id: StringName, count: int) -> bool:
	var group_key := room._countable_group_by_id[prop_id] as StringName
	var before := RoomRetrace.capture_state(room)
	if count < 0 or not room._concept_registry.apply_runtime_value(group_key, count, true):
		return false
	room._history.push_state(before)
	if room._spare_prop_ids.is_empty():
		room._sync_chairs(group_key, count)
	var index := 0
	for chair_id: StringName in room._countable_group_by_id:
		if room._countable_group_by_id[chair_id] != group_key or room._spare_prop_ids.is_empty():
			continue
		var set_out := index < count
		index += 1
		if set_out == room._counted_prop_ids.has(chair_id):
			continue
		if set_out:
			room._counted_prop_ids[chair_id] = true
		else:
			room._counted_prop_ids.erase(chair_id)
			room._reset_object_indicator_idle(chair_id)
		if not room._spare_prop_ids.has(chair_id):
			continue
		if set_out:
			set_spare_shown(room, chair_id, true)
			animate_set_down(room, chair_id)
		else:
			animate_put_away(room, chair_id)
	RoomActionHistory.update_display_counters(room._display_counters, count)
	sync_chair_props(room, count)
	var detail := "Chairs set\n └── %s = %d" % [String(group_key), count]
	room._record_interaction_order(
		prop_id, StringName("set_chairs_%d" % room._next_order_number), detail
	)
	room.show_custom_operation(prop_id, "%s = %d" % [String(group_key), count])
	room.prop_counted.emit(prop_id, group_key, count)
	return true
