class_name RoomConceptActions
extends RefCounted

## Central hub for interactive office room actions across all floors.
## Delegates prop discovery to RoomPropSetup, token/tray manipulation to
## TokenAndTrayActions, and Pip retrace + Undo/Redo snapshots to RoomRetrace
## and RoomActionHistory.

signal token_picked_up(token_object_id: StringName, token_kind: String)
signal token_placed(token_object_id: StringName, tray_object_id: StringName, new_count: int)
signal token_removed(token_object_id: StringName, tray_object_id: StringName, new_count: int)
signal prop_counted(prop_object_id: StringName, group_key: StringName, new_count: int)
signal group_count_changed(group_key: StringName, pending_count: int, is_active: bool)
signal held_item_changed(item_label: String)
signal recorded_steps_changed(steps: Array[Dictionary])
signal operation_visualized(object_id: StringName, operation_text: String)
signal action_message_emitted(object_id: StringName, message: String, is_error: bool)

enum PropRole {
	NONE,
	TOKEN,
	TRAY,
	COUNTABLE,
	COUNTER_DISPLAY,
	GATE,
	INFO_BOARD,
	SPARE_STORE,
	PROP_STOCK,
	COPIER,
}

const ACTION := ConceptInteractionRegistry.InteractionAction
const INDICATOR_STATE := InteractionIndicatorSnapshot.IndicatorState
const INTERACTION := ObjectInteractionType.InteractionType
const SPARE_PROP_META := &"spare_prop"
const VARIABLE_KEY_META := &"variable_key"
const TYPED_INPUT_META := &"typed_input"
const TAP_COUNT_META := &"tap_count"
const COPY_SECTIONS_META := &"copy_sections"
const COPY_SOURCE_META := &"copy_source"
const START_TRAY_META := &"start_tray"
## A piece's kind when its name does not give it, such as "pad" or "parcel".
const TOKEN_KIND_META := &"token_kind"
## The kind a container takes: a String, or challenge number to String.
const HOLDS_META := &"holds"

var challenge_id: int = 1
var _concept_registry: ConceptInteractionRegistry = null
var _interaction_registry: WorldInteractionRegistry = null
var _slots_by_id: Dictionary = {}
var _roles_by_id: Dictionary = {}
var _interaction_types_by_id: Dictionary = {}
var _token_kinds_by_id: Dictionary = {}
var _token_home_parents: Dictionary = {}
var _token_home_transforms: Dictionary = {}
var _token_tray_by_id: Dictionary = {}
var _tray_tokens_by_id: Dictionary = {}
var _tray_kinds_by_id: Dictionary = {}
var _tray_copies_by_id: Dictionary = {}
var _tray_variable_keys_by_id: Dictionary = {}
var _countable_group_by_id: Dictionary = {}
var _counted_prop_ids: Dictionary = {}
var _spare_prop_ids: Array[StringName] = []
var _spare_stores: Array[StringName] = []
var _stock_spares_by_id: Dictionary = {}
var _spare_store_by_id: Dictionary = {}
var _copy_groups_by_id: Dictionary = {}
## Nodes a stock sent off on a right RUN -> [home parent, home transform].
var _departures: Dictionary = {}
var _prop_tweens: Dictionary = {}
## The player, so spare props are never set down on top of them.
var _player_node: Node3D = null
var _display_counters: Array[Node3D] = []
var _counter_mirror_keys: Dictionary = {}
var _held_token_ids: Array[StringName] = []
var _order_history_by_id: Dictionary = {}
var _next_order_number: int = 1
var _last_recorded_object_id: StringName = &""
var _last_recorded_action_key: StringName = &""
var _last_selected_object_id: StringName = &""
var _recorded_steps: Array[Dictionary] = []
var _pending_group_key: StringName = &""
var _pending_group_anchor_id: StringName = &""
var _pending_group_count: int = 0
var _history: RoomActionHistory = RoomActionHistory.new()
var _start_state: Dictionary = {}


func _init(
	concept_registry: ConceptInteractionRegistry = null,
	interaction_registry: WorldInteractionRegistry = null
) -> void:
	_interaction_registry = interaction_registry
	_concept_registry = (
		concept_registry
		if concept_registry != null
		else ConceptInteractionRegistry.new(interaction_registry)
	)


func get_held_token_id() -> StringName:
	return _held_token_ids[0] if not _held_token_ids.is_empty() else &""


func _get_held_token_kind() -> String:
	return (
		String(_token_kinds_by_id.get(_held_token_ids[0], ""))
		if not _held_token_ids.is_empty()
		else ""
	)


func get_held_item_label() -> String:
	if _held_token_ids.is_empty():
		return "None"
	var base := _get_object_label(_held_token_ids[0])
	return "%s (x%d)" % [base, _held_token_ids.size()] if _held_token_ids.size() > 1 else base


func get_prop_role(object_id: StringName) -> int:
	return int(_roles_by_id.get(object_id, PropRole.NONE))


func get_interaction_type(object_id: StringName) -> int:
	return int(_interaction_types_by_id.get(object_id, ObjectInteractionType.InteractionType.NONE))


func get_tray_token_count(tray_object_id: StringName) -> int:
	return (
		(_tray_tokens_by_id[tray_object_id] as Array).size()
		if _tray_tokens_by_id.has(tray_object_id)
		else 0
	)


func get_object_order_number(object_id: StringName) -> int:
	var nums := get_object_order_numbers(object_id)
	return nums[nums.size() - 1] if not nums.is_empty() else 0


func get_object_order_numbers(object_id: StringName) -> Array[int]:
	var result: Array[int] = []
	for entry in _order_history_by_id.get(object_id, []):
		result.append(int((entry as Dictionary).get("step", 0)))
	return result


func get_object_order_entries(object_id: StringName) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in _order_history_by_id.get(object_id, []):
		result.append((entry as Dictionary).duplicate())
	return result


func get_recorded_steps() -> Array[Dictionary]:
	return _recorded_steps.duplicate(true)


func get_pending_group_count() -> int:
	return _pending_group_count


func confirm_group_count() -> Dictionary:
	if _pending_group_key == &"":
		return {}
	_history.push_state(RoomRetrace.capture_state(self))
	var group_key := _pending_group_key
	var anchor_id := _pending_group_anchor_id
	var confirmed_count := _pending_group_count
	_pending_group_key = &""
	_pending_group_anchor_id = &""
	_pending_group_count = 0

	var group_snap := _concept_registry.get_concept_snapshot_by_key(group_key)
	var target_obj_id := group_snap.object_id if group_snap != null else anchor_id
	_concept_registry.apply_runtime_value(group_key, confirmed_count, true)
	RoomActionHistory.update_display_counters(_display_counters, confirmed_count)
	var detail := (
		"Visitor Chairs\n └── %s = %d" % [String(group_key), confirmed_count]
		if group_key == &"chairs"
		else "%s\n └── %s = %d" % [_get_object_label(anchor_id), String(group_key), confirmed_count]
	)
	_record_interaction_order(anchor_id, StringName("group_count_%d" % _next_order_number), detail)
	group_count_changed.emit(&"", 0, false)
	action_message_emitted.emit(anchor_id, "%s = %d" % [String(group_key), confirmed_count], false)
	return {"object_id": target_obj_id, "group_key": group_key, "count": confirmed_count}


func return_held_items() -> bool:
	if not _held_token_ids.is_empty():
		_history.push_state(RoomRetrace.capture_state(self))
		var first_id := _held_token_ids[0]
		var label := get_held_item_label()
		for held_id in _held_token_ids:
			TokenAndTrayActions.return_token(self, held_id)
		_held_token_ids.clear()
		var detail := "%s returned" % label
		_record_interaction_order(first_id, &"return_token", detail)
		held_item_changed.emit(get_held_item_label())
		show_custom_operation(first_id, detail)
		return true
	if _pending_group_key != &"":
		_history.push_state(RoomRetrace.capture_state(self))
		if _pending_group_count > 0:
			_pending_group_count -= 1
			_sync_chairs(_pending_group_key, _pending_group_count)
			group_count_changed.emit(_pending_group_key, _pending_group_count, true)
			return true
		var anchor_id := _pending_group_anchor_id
		var label := (
			"Visitor Chairs" if _pending_group_key == &"chairs" else String(_pending_group_key)
		)
		_sync_chairs(_pending_group_key, 0)
		_pending_group_key = &""
		_pending_group_anchor_id = &""
		_pending_group_count = 0
		_record_interaction_order(anchor_id, &"cancel_group_count", "%s count cleared" % label)
		group_count_changed.emit(&"", 0, false)
		return true
	return false


func apply_history_action(action: StringName) -> bool:
	var target_state := (
		_history.undo(RoomRetrace.capture_state(self))
		if action == &"undo"
		else (_history.redo(RoomRetrace.capture_state(self)) if action == &"redo" else {})
	)
	if target_state.is_empty():
		return false
	RoomRetrace.restore_state(self, target_state)
	return true


func is_object_focusable(object_id: StringName) -> bool:
	if _held_token_ids.has(object_id) or _token_tray_by_id.has(object_id):
		return false
	if _spare_prop_ids.has(object_id) and not _counted_prop_ids.has(object_id):
		return false
	# The copier is the only way to take what it prints.
	if RoomCopyGroup.is_copy_supply(self, object_id):
		return false
	var visual_node := _get_visual_node(object_id)
	return visual_node == null or visual_node.visible


func bind_room_slots(slots: Array[InteractableObjectSlot]) -> void:
	_clear_bindings()
	for slot in slots:
		if slot == null or not is_instance_valid(slot):
			continue
		_slots_by_id[slot.object_id] = slot
		var prop_node := slot.visual_root
		var role := RoomPropSetup.classify_prop(slot.object_id, prop_node)
		_roles_by_id[slot.object_id] = role
		_interaction_types_by_id[slot.object_id] = ObjectInteractionType.classify(
			slot.object_id, prop_node
		)
		RoomPropSetup.register_role_concept(self, slot, role)
	for spare_id: StringName in _spare_store_by_id:
		RoomChairSupply.set_spare_shown(self, spare_id, false)
	_refine_interaction_types()
	RoomChairSupply.sync_chair_props(self, 0)
	TokenAndTrayActions.place_start_tokens(self)


## Mirror counters copy a variable on use instead of taking typed input, and spare chairs
## and their store set chairs out at once instead of tallying a pending group count.
func _refine_interaction_types() -> void:
	for counter_id: StringName in _counter_mirror_keys:
		if _get_mirrored_snapshot(counter_id) != null:
			_interaction_types_by_id[counter_id] = INTERACTION.CHECK_ONLY
	for prop_id: StringName in _slots_by_id:
		var node := _get_visual_node(prop_id)
		if node != null and node.get_meta(TYPED_INPUT_META, false):
			_interaction_types_by_id[prop_id] = INTERACTION.INPUT_NEEDED
		if node != null and node.has_meta(COPY_SECTIONS_META):
			_interaction_types_by_id[prop_id] = INTERACTION.INPUT_NEEDED
		if node != null and node.get_meta(TAP_COUNT_META, false):
			_interaction_types_by_id[prop_id] = INTERACTION.CHECK_AND_CONTAIN
	if _spare_prop_ids.is_empty():
		return
	for prop_id: StringName in _countable_group_by_id:
		if _interaction_types_by_id[prop_id] != INTERACTION.INPUT_NEEDED:
			_interaction_types_by_id[prop_id] = INTERACTION.CHECK_AND_CONTAIN
	for store_id in _spare_stores:
		_interaction_types_by_id[store_id] = INTERACTION.CHECK_AND_CONTAIN


func use_object(object_id: StringName) -> bool:
	if not _roles_by_id.has(object_id):
		return false
	var before_state := RoomRetrace.capture_state(self)
	_clear_previous_selected_highlight(object_id)
	var role := int(_roles_by_id[object_id])
	var handled := _dispatch_role_use(object_id, role)
	if handled:
		_history.push_state(before_state)
		_last_selected_object_id = object_id if role != PropRole.TOKEN else &""
	return handled


func reset_room_objects() -> void:
	RoomStockDeparture.recall(self)
	_held_token_ids.clear()
	for tok_var in _token_home_transforms.keys():
		var tok_id := tok_var as StringName
		TokenAndTrayActions.restore_token_home(self, tok_id)
		_token_tray_by_id.erase(tok_id)
	for tray_var in _tray_tokens_by_id.keys():
		var tray_id := tray_var as StringName
		(_tray_tokens_by_id[tray_id] as Array).clear()
		TokenAndTrayActions.clear_copies(self, tray_id)
		_apply_value_display(tray_id, "0")
	_counted_prop_ids.clear()
	for spare_id in _spare_prop_ids:
		RoomChairSupply.stop_prop_tween(self, spare_id)
		RoomChairSupply.set_spare_shown(self, spare_id, false)
	RoomChairSupply.sync_chair_props(self, 0)
	for slot_var in _slots_by_id.keys():
		var slot_id := slot_var as StringName
		_reset_object_indicator_idle(slot_id)
		if get_prop_role(slot_id) == PropRole.COUNTER_DISPLAY:
			_apply_value_display(slot_id, "")
		var slot := _slots_by_id[slot_id] as InteractableObjectSlot
		if slot != null and is_instance_valid(slot):
			for child in slot.get_children():
				if child is InteractionIndicatorVisual:
					(child as InteractionIndicatorVisual).clear_operation_readout()
	_last_selected_object_id = &""
	_order_history_by_id.clear()
	_next_order_number = 1
	_last_recorded_object_id = &""
	_last_recorded_action_key = &""
	_recorded_steps.clear()
	_pending_group_key = &""
	_pending_group_anchor_id = &""
	_pending_group_count = 0
	_history.clear()
	group_count_changed.emit(&"", 0, false)
	_concept_registry.reset_all_concepts()
	for counter_node in _display_counters:
		RoomActionHistory.set_counter_label_text(counter_node, "0")
	RoomActionHistory.update_display_counters(_display_counters, 0)
	TokenAndTrayActions.place_start_tokens(self)
	held_item_changed.emit(get_held_item_label())
	recorded_steps_changed.emit(get_recorded_steps())
	if not _start_state.is_empty():
		RoomRetrace.restore_state(self, _start_state)
		_history.clear()


func set_counter_value(counter_id: StringName, next_value: int) -> bool:
	if _countable_group_by_id.has(counter_id):
		return RoomChairSupply.set_chair_count(self, counter_id, next_value)
	var snapshot := _concept_registry.get_concept_snapshot(counter_id)
	if snapshot == null or _get_mirrored_snapshot(counter_id) != null:
		return false
	var before_state := RoomRetrace.capture_state(self)
	if not _concept_registry.apply_runtime_value(snapshot.concept_key, next_value, true):
		return false
	_history.push_state(before_state)
	_show_value(counter_id, next_value)
	var detail := (
		"%s\n └── %s = %d"
		% [_get_object_label(counter_id), String(snapshot.concept_key), next_value]
	)
	_record_interaction_order(counter_id, StringName("set_counter_%d" % _next_order_number), detail)
	show_custom_operation(counter_id, "%s = %d" % [String(snapshot.concept_key), next_value])
	return true


func retrace_object_value(object_id: StringName, target_value: Variant) -> void:
	RoomRetrace.retrace_object_value(self, object_id, target_value)


func show_custom_operation(
	object_id: StringName, operation_text: String, is_error: bool = false
) -> void:
	operation_visualized.emit(object_id, operation_text)
	var slot := _slots_by_id.get(object_id) as InteractableObjectSlot
	if slot == null or not is_instance_valid(slot):
		return
	var tint := Color(0.98, 0.38, 0.34, 1.0) if is_error else Color(1.0, 0.96, 0.78, 1.0)
	for child in slot.get_children():
		if child is InteractionIndicatorVisual:
			(child as InteractionIndicatorVisual).show_operation_readout(operation_text, tint)


func _dispatch_role_use(object_id: StringName, role: int) -> bool:
	var handled := false
	match role:
		PropRole.TOKEN:
			handled = TokenAndTrayActions.use_token(self, object_id)
		PropRole.TRAY:
			handled = (
				RoomPropStock.put_away(self, object_id)
				or TokenAndTrayActions.use_tray(self, object_id)
			)
		PropRole.COUNTABLE:
			handled = _use_countable_prop(object_id)
		PropRole.COUNTER_DISPLAY:
			handled = _use_counter_display(object_id)
		PropRole.SPARE_STORE:
			handled = RoomChairSupply.use_spare_store(self, object_id)
		PropRole.PROP_STOCK:
			handled = RoomPropStock.use_stock(self, object_id)
		PropRole.COPIER:
			handled = RoomCopyGroup.use_copier(self, object_id)
		PropRole.GATE:
			var before := _concept_registry.get_concept_snapshot(object_id)
			var was_open := bool(before.value_current) if before != null else false
			handled = _concept_registry.perform_player_action(object_id, ACTION.TOGGLE_GATE)
			if handled:
				var detail := (
					"%s %s" % [_get_object_label(object_id), "closed" if was_open else "opened"]
				)
				_record_interaction_order(object_id, &"toggle_gate", detail)
				show_custom_operation(object_id, detail)
		PropRole.INFO_BOARD:
			handled = _concept_registry.perform_player_action(object_id, ACTION.INSPECT)
			if handled:
				var detail := "%s checked" % _get_object_label(object_id)
				_record_interaction_order(object_id, &"check_board", detail)
				show_custom_operation(object_id, detail)
				action_message_emitted.emit(object_id, detail, false)
		_:
			_record_interaction_order(
				object_id, &"interact", "%s used" % _get_object_label(object_id)
			)
			handled = true
	return handled


func _use_countable_prop(prop_id: StringName) -> bool:
	var group_key := _countable_group_by_id[prop_id] as StringName
	var group_snap := _concept_registry.get_concept_snapshot_by_key(group_key)
	if group_snap == null:
		return false
	if not _spare_prop_ids.is_empty():
		return RoomChairSupply.use_chair_supply(self, prop_id, group_snap)
	if _pending_group_key != group_key:
		_pending_group_key = group_key
		_pending_group_anchor_id = prop_id
		_pending_group_count = maxi(int(group_snap.value_current), 0)
	_pending_group_count += 1
	_sync_chairs(group_key, _pending_group_count)
	prop_counted.emit(prop_id, group_key, _pending_group_count)
	group_count_changed.emit(group_key, _pending_group_count, true)
	return true


func _use_counter_display(counter_id: StringName) -> bool:
	var snapshot := _concept_registry.get_concept_snapshot(counter_id)
	if snapshot == null:
		return false
	if String(counter_id).to_lower() == "numeric_counter":
		_concept_registry.perform_player_action(counter_id, ACTION.INSPECT)
		var detail := "%s checked" % _get_object_label(counter_id)
		_record_interaction_order(counter_id, &"check_counter", detail)
		show_custom_operation(counter_id, detail)
		action_message_emitted.emit(counter_id, detail, false)
		return true
	var mirrored := _get_mirrored_snapshot(counter_id)
	if mirrored != null:
		var value := int(mirrored.value_current)
		_concept_registry.perform_player_action(counter_id, ACTION.SET_VALUE, value)
		RoomActionHistory.set_counter_label_text(_get_visual_node(counter_id), str(value))
		var copy_label := "%s checked" % _get_object_label(counter_id)
		var copy_detail := "%s\n └── %s = %d" % [copy_label, String(mirrored.concept_key), value]
		_record_interaction_order(counter_id, &"check_counter", copy_detail)
		show_custom_operation(counter_id, copy_label)
		action_message_emitted.emit(counter_id, copy_detail, false)
		return true
	# A blank counter opens at 0 on its first tap; later taps count up from there.
	if _is_counter_blank(counter_id):
		_concept_registry.apply_runtime_value(snapshot.concept_key, 0, true)
	elif not _concept_registry.perform_player_action(counter_id, ACTION.INCREMENT):
		return false
	var next_val := int(_concept_registry.get_concept_snapshot(counter_id).value_current)
	_show_value(counter_id, next_val)
	var step_detail := (
		"%s updated\n └── %s = %d"
		% [_get_object_label(counter_id), String(snapshot.concept_key), next_val]
	)
	_record_interaction_order(counter_id, &"step_counter", step_detail)
	show_custom_operation(counter_id, "%s updated" % _get_object_label(counter_id))
	return true


## No number written yet: its own label (if any) is not a number and nothing showed a value.
func _is_counter_blank(counter_id: StringName) -> bool:
	var own_text := RoomActionHistory.get_counter_label_text(_get_visual_node(counter_id))
	return _get_value_display(counter_id).is_empty() and not own_text.is_valid_int()


## The variable a counter display copies on use, or null when it copies nothing.
func _get_mirrored_snapshot(counter_id: StringName) -> ConceptObjectSnapshot:
	var mirrored: ConceptObjectSnapshot = null
	var source := _get_copy_source(counter_id)
	if source != &"":
		mirrored = _concept_registry.get_concept_snapshot(source)
	else:
		var mirror_key := _counter_mirror_keys.get(counter_id, &"") as StringName
		mirrored = _concept_registry.get_concept_snapshot_by_key(mirror_key)
	return mirrored if mirrored != null and mirrored.object_id != counter_id else null


func _get_copy_source(counter_id: StringName) -> StringName:
	var node := _get_visual_node(counter_id)
	var source: Variant = node.get_meta(COPY_SOURCE_META, "") if node != null else ""
	if source is Dictionary:
		source = (source as Dictionary).get(challenge_id, "")
	return StringName(source) if source is String or source is StringName else &""


func _sync_chairs(k: StringName, n: int) -> void:
	RoomActionHistory.sync_group_highlights(
		_countable_group_by_id, _counted_prop_ids, _interaction_registry, k, n
	)


func _clear_bindings() -> void:
	for d in [
		_slots_by_id,
		_roles_by_id,
		_interaction_types_by_id,
		_token_kinds_by_id,
		_token_home_parents,
		_token_home_transforms,
		_token_tray_by_id,
		_tray_tokens_by_id,
		_tray_kinds_by_id,
		_tray_copies_by_id,
		_tray_variable_keys_by_id,
		_countable_group_by_id,
		_counted_prop_ids,
		_order_history_by_id,
		_prop_tweens,
		_counter_mirror_keys,
		_start_state,
		_stock_spares_by_id,
		_spare_store_by_id,
		_copy_groups_by_id,
		_departures,
	]:
		(d as Dictionary).clear()
	_display_counters.clear()
	_held_token_ids.clear()
	_spare_prop_ids.clear()
	_spare_stores.clear()
	_recorded_steps.clear()
	_next_order_number = 1
	_last_recorded_object_id = &""
	_last_recorded_action_key = &""
	_last_selected_object_id = &""
	_pending_group_key = &""
	_pending_group_anchor_id = &""
	_pending_group_count = 0
	_history.clear()


func _reset_object_indicator_idle(object_id: StringName) -> void:
	if _interaction_registry != null and _interaction_registry.has_object(object_id):
		_interaction_registry.set_object_state(object_id, INDICATOR_STATE.IDLE)


func _clear_previous_selected_highlight(next_object_id: StringName) -> void:
	if _last_selected_object_id == &"" or _last_selected_object_id == next_object_id:
		return
	if _interaction_registry != null and _interaction_registry.has_object(_last_selected_object_id):
		var prev := _interaction_registry.get_indicator_snapshot(_last_selected_object_id)
		if prev != null and prev.indicator_state == INDICATOR_STATE.SELECTED:
			_interaction_registry.set_object_state(_last_selected_object_id, INDICATOR_STATE.IDLE)
	_last_selected_object_id = &""


func _record_interaction_order(
	object_id: StringName, action_key: StringName, detail_text: String = ""
) -> int:
	if object_id == _last_recorded_object_id and action_key == _last_recorded_action_key:
		return get_object_order_number(object_id)
	var assigned := _next_order_number
	_next_order_number += 1
	_last_recorded_object_id = object_id
	_last_recorded_action_key = action_key
	if not _order_history_by_id.has(object_id):
		_order_history_by_id[object_id] = []
	var row_text := detail_text if not detail_text.is_empty() else _get_object_label(object_id)
	(_order_history_by_id[object_id] as Array).append({"step": assigned, "text": row_text})
	_recorded_steps.append(
		{"step": assigned, "object_id": object_id, "action": action_key, "text": row_text}
	)
	recorded_steps_changed.emit(get_recorded_steps())
	return assigned


## Writes a prop's number on its own label, its count plate and prompt, and the register.
func _show_value(object_id: StringName, value: int) -> void:
	if get_prop_role(object_id) == PropRole.COUNTER_DISPLAY:
		RoomActionHistory.set_counter_label_text(_get_visual_node(object_id), str(value))
	_apply_value_display(object_id, str(value))
	RoomActionHistory.update_display_counters(_display_counters, value)


## Pops the numbers a confirm just wrote, so the player sees the value lock in.
func _pulse_value(object_id: StringName) -> void:
	var node := _get_visual_node(object_id)
	var shown: Array[Node3D] = []
	if node != null:
		shown.append(node.get_node_or_null(^"CountPlate") as Node3D)
		if get_prop_role(object_id) == PropRole.COUNTER_DISPLAY:
			shown.append(node)
	for counter_node in _display_counters:
		if counter_node != node and counter_node.name.to_lower() == "numericcounter":
			shown.append(counter_node)
	for shown_node in shown:
		RoomActionHistory.pulse_counter_label(shown_node)


func _get_value_display(object_id: StringName) -> String:
	var slot := _slots_by_id.get(object_id) as InteractableObjectSlot
	if slot != null and is_instance_valid(slot):
		for child in slot.get_children():
			if child is InteractionIndicatorVisual:
				return (child as InteractionIndicatorVisual).get_value_display()
	return ""


func _apply_value_display(object_id: StringName, value_text: String) -> void:
	var slot := _slots_by_id.get(object_id) as InteractableObjectSlot
	if slot == null or not is_instance_valid(slot):
		return
	if slot.visual_root != null:
		RoomActionHistory.set_counter_label_text(
			slot.visual_root.get_node_or_null(^"CountPlate") as Node3D, value_text
		)
	for child in slot.get_children():
		if child is InteractionIndicatorVisual:
			(child as InteractionIndicatorVisual).set_value_display(value_text)


func _get_visual_node(object_id: StringName) -> Node3D:
	var slot := _slots_by_id.get(object_id) as InteractableObjectSlot
	return slot.visual_root if slot != null and is_instance_valid(slot) else null


func _get_object_label(object_id: StringName) -> String:
	var slot := _slots_by_id.get(object_id) as InteractableObjectSlot
	if slot != null and is_instance_valid(slot) and not slot.object_label.is_empty():
		return slot.object_label
	return String(object_id)
