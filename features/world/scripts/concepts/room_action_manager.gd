class_name RoomConceptActions
extends RefCounted

## Global AC1 room behavior controller for interactive office objects.
## Discovers concept roles from any loaded floor's bound objects (tokens, trays,
## countable props, numeric counters, gates, boards) and executes concept behavior
## when the player interacts (`E`), with zero per-floor hardcoding.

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
}

const CONCEPT_KIND := ConceptObjectSnapshot.ConceptKind
const ACTION := ConceptInteractionRegistry.InteractionAction
const INDICATOR_STATE := InteractionIndicatorSnapshot.IndicatorState

const TRAY_DROP_SPOTS := {
	"guest":
	[
		Vector3(0.0, 0.02, 0.02),
		Vector3(-0.1, 0.02, 0.02),
		Vector3(0.1, 0.02, 0.02),
	],
	"badge":
	[
		Vector3(-0.075, 0.02, 0.0),
		Vector3(0.075, 0.02, 0.0),
		Vector3(0.0, 0.04, 0.0),
	],
	"visitor":
	[
		Vector3(0.0, 0.02, 0.0),
		Vector3(-0.08, 0.02, 0.0),
		Vector3(0.08, 0.02, 0.0),
	],
}

const CARRY_OFFSET := Vector3(0.0, 1.35, 0.0)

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
var _tray_variable_keys_by_id: Dictionary = {}
var _countable_group_by_id: Dictionary = {}
var _counted_prop_ids: Dictionary = {}
var _display_counters: Array[Node3D] = []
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
	if _held_token_ids.is_empty():
		return ""
	return String(_token_kinds_by_id.get(_held_token_ids[0], ""))


func get_held_item_label() -> String:
	if _held_token_ids.is_empty():
		return "None"
	var first_id := _held_token_ids[0]
	var base_label := _get_object_label(first_id)
	if _held_token_ids.size() > 1:
		return "%s (x%d)" % [base_label, _held_token_ids.size()]
	return base_label


func get_prop_role(object_id: StringName) -> int:
	return int(_roles_by_id.get(object_id, PropRole.NONE))


func get_interaction_type(object_id: StringName) -> int:
	return int(_interaction_types_by_id.get(object_id, ObjectInteractionType.InteractionType.NONE))


func get_tray_token_count(tray_object_id: StringName) -> int:
	if not _tray_tokens_by_id.has(tray_object_id):
		return 0
	return (_tray_tokens_by_id[tray_object_id] as Array).size()


func get_object_order_number(object_id: StringName) -> int:
	var numbers := get_object_order_numbers(object_id)
	if numbers.is_empty():
		return 0
	return numbers[numbers.size() - 1]


func get_object_order_numbers(object_id: StringName) -> Array[int]:
	var result: Array[int] = []
	if not _order_history_by_id.has(object_id):
		return result
	for entry in _order_history_by_id[object_id]:
		result.append(int((entry as Dictionary).get("step", 0)))
	return result


func get_object_order_entries(object_id: StringName) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not _order_history_by_id.has(object_id):
		return result
	for entry in _order_history_by_id[object_id]:
		result.append((entry as Dictionary).duplicate(true))
	return result


func get_recorded_steps() -> Array[Dictionary]:
	return _recorded_steps.duplicate(true)


func get_pending_group_count() -> int:
	return _pending_group_count


func confirm_group_count() -> Dictionary:
	if _pending_group_key == &"":
		return {}
	_history.push_state(_capture_state())
	var group_key := _pending_group_key
	var anchor_id := _pending_group_anchor_id
	var confirmed_count := _pending_group_count
	_pending_group_key = &""
	_pending_group_anchor_id = &""
	_pending_group_count = 0

	var group_snapshot := _concept_registry.get_concept_snapshot_by_key(group_key)
	var target_obj_id := group_snapshot.object_id if group_snapshot != null else anchor_id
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
	return {
		"object_id": target_obj_id,
		"group_key": group_key,
		"count": confirmed_count,
	}


func return_held_items() -> bool:
	if not _held_token_ids.is_empty():
		_history.push_state(_capture_state())
		var first_id := _held_token_ids[0]
		var label := get_held_item_label()
		for held_id in _held_token_ids:
			_restore_token_home(held_id)
		_held_token_ids.clear()
		var detail := "%s returned" % label
		_record_interaction_order(first_id, &"return_token", detail)
		held_item_changed.emit(get_held_item_label())
		show_custom_operation(first_id, detail)
		return true
	if _pending_group_key != &"":
		_history.push_state(_capture_state())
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
		_history.undo(_capture_state())
		if action == &"undo"
		else (_history.redo(_capture_state()) if action == &"redo" else {})
	)
	if target_state.is_empty():
		return false
	_restore_state(target_state)
	return true


func is_object_focusable(object_id: StringName) -> bool:
	if _held_token_ids.has(object_id):
		return false
	if _token_tray_by_id.has(object_id):
		return false
	var visual_node := _get_visual_node(object_id)
	if visual_node != null and not visual_node.visible:
		return false
	return true


func bind_room_slots(slots: Array[InteractableObjectSlot]) -> void:
	_clear_bindings()
	for slot in slots:
		if slot == null or not is_instance_valid(slot):
			continue
		_slots_by_id[slot.object_id] = slot
		var prop_node := slot.visual_root
		var role := _classify_prop(slot.object_id, prop_node)
		_roles_by_id[slot.object_id] = role
		_interaction_types_by_id[slot.object_id] = ObjectInteractionType.classify(
			slot.object_id, prop_node
		)
		_register_role_concept(slot, role)


func use_object(object_id: StringName) -> bool:
	if not _roles_by_id.has(object_id):
		return false

	var before_state := _capture_state()
	_clear_previous_selected_highlight(object_id)

	var handled := false
	var role := int(_roles_by_id[object_id])
	match role:
		PropRole.TOKEN:
			handled = _use_token(object_id)
		PropRole.TRAY:
			handled = _use_tray(object_id)
		PropRole.COUNTABLE:
			handled = _use_countable_prop(object_id)
		PropRole.COUNTER_DISPLAY:
			handled = _use_counter_display(object_id)
		PropRole.GATE:
			var before_gate := _concept_registry.get_concept_snapshot(object_id)
			var was_open := bool(before_gate.value_current) if before_gate != null else false
			handled = _concept_registry.perform_player_action(object_id, ACTION.TOGGLE_GATE)
			if handled:
				var gate_label := _get_object_label(object_id)
				var state_verb := "closed" if was_open else "opened"
				var detail := "%s %s" % [gate_label, state_verb]
				_record_interaction_order(object_id, &"toggle_gate", detail)
				show_custom_operation(object_id, detail)
		PropRole.INFO_BOARD:
			handled = _concept_registry.perform_player_action(object_id, ACTION.INSPECT)
			if handled:
				var board_label := _get_object_label(object_id)
				var detail := "%s checked" % board_label
				_record_interaction_order(object_id, &"check_board", detail)
				show_custom_operation(object_id, detail)
				action_message_emitted.emit(object_id, detail, false)
		_:
			handled = true
			_record_interaction_order(
				object_id, &"interact", "%s used" % _get_object_label(object_id)
			)

	if handled:
		_history.push_state(before_state)
	if handled and role != PropRole.TOKEN:
		_last_selected_object_id = object_id
	elif handled:
		_last_selected_object_id = &""

	return handled


func reset_room_objects() -> void:
	_held_token_ids.clear()
	for token_id_variant in _token_home_transforms.keys():
		var token_id := token_id_variant as StringName
		_restore_token_home(token_id)
		_token_tray_by_id.erase(token_id)

	for tray_id_variant in _tray_tokens_by_id.keys():
		var tray_id := tray_id_variant as StringName
		(_tray_tokens_by_id[tray_id] as Array).clear()
		_apply_value_display(tray_id, "0")

	for prop_id_variant in _counted_prop_ids.keys():
		var prop_id := prop_id_variant as StringName
		if _interaction_registry != null and _interaction_registry.has_object(prop_id):
			_interaction_registry.set_object_state(prop_id, INDICATOR_STATE.IDLE)
	_counted_prop_ids.clear()

	for slot_id_variant in _slots_by_id.keys():
		var slot_id := slot_id_variant as StringName
		_reset_object_indicator_idle(slot_id)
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
	held_item_changed.emit(get_held_item_label())
	recorded_steps_changed.emit(get_recorded_steps())


## Sets a named counter (e.g. GuestCounter, FormCounter) to a player-entered value
## and records each assignment as its own step so reassignments (e.g. 2 then 5) are kept.
func set_counter_value(counter_id: StringName, next_value: int) -> bool:
	var snapshot := _concept_registry.get_concept_snapshot(counter_id)
	if snapshot == null:
		return false
	var before_state := _capture_state()
	if not _concept_registry.apply_runtime_value(snapshot.concept_key, next_value, true):
		return false
	_history.push_state(before_state)
	var counter_node := _get_visual_node(counter_id)
	RoomActionHistory.set_counter_label_text(counter_node, str(next_value))
	_apply_value_display(counter_id, str(next_value))
	var detail := (
		"%s\n └── %s = %d"
		% [_get_object_label(counter_id), String(snapshot.concept_key), next_value]
	)
	_record_interaction_order(counter_id, StringName("set_counter_%d" % _next_order_number), detail)
	show_custom_operation(counter_id, "%s = %d" % [String(snapshot.concept_key), next_value])
	return true


## Replays an expected object value during Pip's execution retrace after
## `reset_room_objects()` returned all items and stored data to their initial state.
func retrace_object_value(object_id: StringName, target_value: Variant) -> void:
	if object_id == &"group_chairs":
		var target_count := maxi(int(target_value), 0)
		var marked := 0
		for prop_id_variant in _countable_group_by_id.keys():
			if marked >= target_count:
				break
			var prop_id := prop_id_variant as StringName
			_counted_prop_ids[prop_id] = true
			if _interaction_registry != null and _interaction_registry.has_object(prop_id):
				_interaction_registry.set_object_state(prop_id, INDICATOR_STATE.COMPLETE)
			marked += 1
		_concept_registry.apply_runtime_value(&"chairs", marked, true)
		RoomActionHistory.update_display_counters(_display_counters, marked)
		_record_interaction_order(
			object_id,
			StringName("retrace_chairs_%d" % _next_order_number),
			"Visitor Chairs\n └── chairs = %d" % marked
		)
		return

	var role := int(_roles_by_id.get(object_id, PropRole.NONE))
	if role == PropRole.TRAY:
		var expected_kind := String(_tray_kinds_by_id.get(object_id, ""))
		var desired_count := maxi(int(target_value), 0)
		var placed_list := _tray_tokens_by_id[object_id] as Array
		for token_id_variant in _token_kinds_by_id.keys():
			if placed_list.size() >= desired_count:
				break
			var token_id := token_id_variant as StringName
			if _token_tray_by_id.has(token_id):
				continue
			if (
				not expected_kind.is_empty()
				and String(_token_kinds_by_id[token_id]) != expected_kind
			):
				continue
			placed_list.append(token_id)
			_token_tray_by_id[token_id] = object_id
			_snap_token_into_tray(token_id, object_id, placed_list.size() - 1, expected_kind)
		var variable_key := _tray_variable_keys_by_id.get(object_id, object_id) as StringName
		_concept_registry.apply_runtime_value(variable_key, placed_list.size(), true)
		_apply_value_display(object_id, str(placed_list.size()))
		RoomActionHistory.update_display_counters(_display_counters, placed_list.size())
		var tray_label := _get_object_label(object_id)
		var detail := "%s\n └── %s = %d" % [tray_label, String(variable_key), placed_list.size()]
		_record_interaction_order(
			object_id, StringName("retrace_tray_%d" % _next_order_number), detail
		)
		return

	if role == PropRole.COUNTER_DISPLAY:
		var counter_snap := _concept_registry.get_concept_snapshot(object_id)
		var counter_key := counter_snap.concept_key if counter_snap != null else object_id
		_concept_registry.apply_runtime_value(counter_key, target_value, true)
		RoomActionHistory.set_counter_label_text(_get_visual_node(object_id), str(target_value))
		_apply_value_display(object_id, str(target_value))
		var counter_detail := (
			"%s\n └── %s = %s"
			% [_get_object_label(object_id), String(counter_key), str(target_value)]
		)
		_record_interaction_order(
			object_id, StringName("retrace_counter_%d" % _next_order_number), counter_detail
		)


func _clear_bindings() -> void:
	_slots_by_id.clear()
	_roles_by_id.clear()
	_interaction_types_by_id.clear()
	_token_kinds_by_id.clear()
	_token_home_parents.clear()
	_token_home_transforms.clear()
	_token_tray_by_id.clear()
	_tray_tokens_by_id.clear()
	_tray_kinds_by_id.clear()
	_tray_variable_keys_by_id.clear()
	_countable_group_by_id.clear()
	_counted_prop_ids.clear()
	_display_counters.clear()
	_held_token_ids.clear()
	_order_history_by_id.clear()
	_next_order_number = 1
	_last_recorded_object_id = &""
	_last_recorded_action_key = &""
	_last_selected_object_id = &""
	_recorded_steps.clear()
	_pending_group_key = &""
	_pending_group_anchor_id = &""
	_pending_group_count = 0


func _classify_prop(object_id: StringName, prop_node: Node3D) -> int:
	var id_lower := String(object_id).to_lower()
	var scene_file := prop_node.scene_file_path.get_file().to_lower() if prop_node != null else ""

	var role := PropRole.NONE
	if id_lower.contains("token") or scene_file.contains("token"):
		role = PropRole.TOKEN
	elif id_lower.contains("tray") or scene_file == "paper_tray.tscn":
		role = PropRole.TRAY
	elif id_lower.contains("visitor_chair") or scene_file == "visitor_chair.tscn":
		role = PropRole.COUNTABLE
	elif id_lower.contains("counter") or scene_file == "numeric_counter.tscn":
		role = PropRole.COUNTER_DISPLAY
	elif id_lower.contains("gate") or id_lower.contains("reader"):
		role = PropRole.GATE
	elif id_lower.contains("board") or scene_file == "display_board.tscn":
		role = PropRole.INFO_BOARD
	return role


func _register_role_concept(slot: InteractableObjectSlot, role: int) -> void:
	var object_id := slot.object_id
	var prop_node := slot.visual_root

	match role:
		PropRole.TOKEN:
			var kind := RoomActionHistory.extract_kind_prefix(object_id, "token")
			_token_kinds_by_id[object_id] = kind
			if prop_node != null:
				_token_home_parents[object_id] = prop_node.get_parent()
				_token_home_transforms[object_id] = prop_node.transform
			_concept_registry.register_concept_object(
				ConceptObjectSnapshot.new(
					object_id,
					CONCEPT_KIND.TOKEN,
					object_id,
					slot.object_label,
					"string",
					kind,
					true,
					0,
					{"token_kind": kind}
				)
			)
		PropRole.TRAY:
			var kind := RoomActionHistory.extract_kind_prefix(object_id, "tray")
			var variable_key := RoomActionHistory.pluralize_kind(kind)
			_tray_kinds_by_id[object_id] = kind
			_tray_variable_keys_by_id[object_id] = variable_key
			_tray_tokens_by_id[object_id] = []
			_concept_registry.register_concept_object(
				ConceptObjectSnapshot.new(
					object_id,
					CONCEPT_KIND.VARIABLE,
					variable_key,
					slot.object_label,
					"int",
					0,
					true,
					0,
					{"accepts_token_kind": kind}
				)
			)
			_apply_value_display(object_id, "0")
		PropRole.COUNTABLE:
			var group_key := &"chairs"
			var group_object_id := &"group_chairs"
			_countable_group_by_id[object_id] = group_key
			if not _concept_registry.has_concept_key(group_key):
				_concept_registry.register_concept_object(
					ConceptObjectSnapshot.new(
						group_object_id,
						CONCEPT_KIND.COUNTER,
						group_key,
						"Visitor Chairs",
						"int",
						0,
						true,
						0,
						{"min": 0}
					)
				)
		PropRole.COUNTER_DISPLAY:
			if prop_node != null:
				_display_counters.append(prop_node)
			if not _concept_registry.has_concept_object(object_id):
				var counter_key := object_id
				if String(object_id).to_lower() != "numeric_counter":
					var inferred := RoomActionHistory.pluralize_kind(
						RoomActionHistory.extract_kind_prefix(object_id, "counter")
					)
					if not _concept_registry.has_concept_key(inferred):
						counter_key = inferred
				_concept_registry.register_concept_object(
					ConceptObjectSnapshot.new(
						object_id,
						CONCEPT_KIND.COUNTER,
						counter_key,
						slot.object_label,
						"int",
						0,
						true,
						0,
						{"min": 0}
					)
				)
		PropRole.GATE:
			_concept_registry.register_concept_object(
				ConceptObjectSnapshot.new(
					object_id, CONCEPT_KIND.GATE, object_id, slot.object_label, "bool", false, true
				)
			)
		PropRole.INFO_BOARD:
			_concept_registry.register_concept_object(
				ConceptObjectSnapshot.new(
					object_id,
					CONCEPT_KIND.VARIABLE,
					object_id,
					slot.object_label,
					"string",
					slot.object_label,
					false
				)
			)


func _use_token(token_id: StringName) -> bool:
	if _held_token_ids.has(token_id):
		for held_id in _held_token_ids:
			_restore_token_home(held_id)
		_held_token_ids.clear()
		var return_detail := "%s returned" % _get_object_label(token_id)
		_record_interaction_order(token_id, &"return_token", return_detail)
		held_item_changed.emit(get_held_item_label())
		show_custom_operation(token_id, return_detail)
		action_message_emitted.emit(token_id, return_detail, false)
		return true

	if _token_tray_by_id.has(token_id):
		var tray_id := _token_tray_by_id[token_id] as StringName
		_remove_token_from_tray(token_id, tray_id)

	var kind := String(_token_kinds_by_id.get(token_id, ""))
	var is_stackable := ObjectInteractionType.has_purpose(
		token_id, ObjectInteractionType.InteractionType.STACKABLE, _get_visual_node(token_id)
	)
	var can_stack := (
		not _held_token_ids.is_empty() and is_stackable and _get_held_token_kind() == kind
	)
	var was_holding := not _held_token_ids.is_empty() and not can_stack
	if was_holding:
		for prev_id in _held_token_ids:
			_restore_token_home(prev_id)
		_held_token_ids.clear()

	_held_token_ids.append(token_id)
	_set_token_mesh_visible(token_id, false)
	var token_label := _get_object_label(token_id)
	var obtain_detail := (
		"Stacked %s (x%d)" % [token_label, _held_token_ids.size()]
		if can_stack
		else ("Swapped to %s" % token_label if was_holding else "%s obtained" % token_label)
	)
	if can_stack and not _recorded_steps.is_empty():
		var last_step := _recorded_steps[_recorded_steps.size() - 1]
		last_step["text"] = obtain_detail
		last_step["action"] = &"stack_token"
		recorded_steps_changed.emit(get_recorded_steps())
	else:
		var action_key := &"swap_token" if was_holding else &"pick_token"
		_record_interaction_order(token_id, action_key, obtain_detail)
	_reset_object_indicator_idle(token_id)
	token_picked_up.emit(token_id, kind)
	held_item_changed.emit(get_held_item_label())
	show_custom_operation(token_id, obtain_detail)
	action_message_emitted.emit(token_id, obtain_detail, false)
	return true


func _use_tray(tray_id: StringName) -> bool:
	var placed_list := _tray_tokens_by_id[tray_id] as Array
	if _held_token_ids.is_empty():
		if placed_list.is_empty():
			var variable_key := _tray_variable_keys_by_id[tray_id] as StringName
			var current := _concept_registry.get_concept_snapshot_by_key(variable_key)
			var count := int(current.value_current) if current != null else 0
			RoomActionHistory.update_display_counters(_display_counters, count)
			var tray_label := _get_object_label(tray_id)
			var check_detail := (
				"%s checked\n └── %s = %d" % [tray_label, String(variable_key), count]
			)
			_record_interaction_order(tray_id, &"check_tray", check_detail)
			show_custom_operation(tray_id, "%s checked" % tray_label)
			action_message_emitted.emit(tray_id, check_detail, false)
			return true
		var last_token_id := placed_list[placed_list.size() - 1] as StringName
		_remove_token_from_tray(last_token_id, tray_id)
		_held_token_ids.append(last_token_id)
		_set_token_mesh_visible(last_token_id, false)
		_reset_object_indicator_idle(last_token_id)
		var remove_count := get_tray_token_count(tray_id)
		var remove_var := String(_tray_variable_keys_by_id[tray_id])
		var remove_detail := (
			"%s obtained\n └── %s = %d"
			% [_get_object_label(last_token_id), remove_var, remove_count]
		)
		_record_interaction_order(tray_id, &"remove_token", remove_detail)
		token_picked_up.emit(last_token_id, String(_token_kinds_by_id.get(last_token_id, "")))
		held_item_changed.emit(get_held_item_label())
		show_custom_operation(tray_id, "%s obtained" % _get_object_label(last_token_id))
		return true

	var expected_kind := String(_tray_kinds_by_id.get(tray_id, ""))
	var held_kind := _get_held_token_kind()
	if not expected_kind.is_empty() and held_kind != expected_kind:
		var reason := "Needs %s token, holding %s" % [expected_kind, held_kind]
		_concept_registry.concept_action_rejected.emit(tray_id, ACTION.SET_VALUE, reason)
		show_custom_operation(tray_id, "Only %s allowed" % expected_kind, true)
		action_message_emitted.emit(tray_id, reason, true)
		return false

	var batch := _held_token_ids.duplicate()
	var next_count := placed_list.size() + batch.size()
	if not _concept_registry.perform_player_action(tray_id, ACTION.SET_VALUE, next_count):
		return false

	_held_token_ids.clear()
	for token_id in batch:
		placed_list.append(token_id)
		_token_tray_by_id[token_id] = tray_id
		_snap_token_into_tray(token_id, tray_id, placed_list.size() - 1, expected_kind)
		_reset_object_indicator_idle(token_id)
	_apply_value_display(tray_id, str(next_count))
	RoomActionHistory.update_display_counters(_display_counters, next_count)
	var variable_name := String(_tray_variable_keys_by_id[tray_id])
	var placed_label := (
		"%s (x%d)" % [_get_object_label(batch[0]), batch.size()]
		if batch.size() > 1
		else _get_object_label(batch[0])
	)
	var place_detail := "%s placed\n └── %s = %d" % [placed_label, variable_name, next_count]
	_record_interaction_order(tray_id, &"place_token", place_detail)
	show_custom_operation(tray_id, "%s placed" % placed_label)
	token_placed.emit(batch[batch.size() - 1], tray_id, next_count)
	held_item_changed.emit(get_held_item_label())
	action_message_emitted.emit(tray_id, "%s = %d" % [variable_name, next_count], false)
	return true


func _use_countable_prop(prop_id: StringName) -> bool:
	var group_key := _countable_group_by_id[prop_id] as StringName
	var group_snapshot := _concept_registry.get_concept_snapshot_by_key(group_key)
	if group_snapshot == null:
		return false
	if _pending_group_key != group_key:
		_pending_group_key = group_key
		_pending_group_anchor_id = prop_id
		_pending_group_count = maxi(int(group_snapshot.value_current), 0)
	_pending_group_count += 1
	_sync_chairs(group_key, _pending_group_count)
	prop_counted.emit(prop_id, group_key, _pending_group_count)
	group_count_changed.emit(group_key, _pending_group_count, true)
	return true


func _sync_chairs(k: StringName, n: int) -> void:
	RoomActionHistory.sync_group_highlights(
		_countable_group_by_id, _counted_prop_ids, _interaction_registry, k, n
	)


func _use_counter_display(counter_id: StringName) -> bool:
	var snapshot := _concept_registry.get_concept_snapshot(counter_id)
	if snapshot == null:
		return false
	# Standalone named counters (e.g. GuestCounter) step on interact;
	# shared NumericCounter inspects its current value.
	if String(counter_id).to_lower() == "numeric_counter":
		_concept_registry.perform_player_action(counter_id, ACTION.INSPECT)
		var inspect_detail := "%s checked" % _get_object_label(counter_id)
		_record_interaction_order(counter_id, &"check_counter", inspect_detail)
		show_custom_operation(counter_id, inspect_detail)
		action_message_emitted.emit(counter_id, inspect_detail, false)
		return true

	if not _concept_registry.perform_player_action(counter_id, ACTION.INCREMENT):
		return false
	var updated := _concept_registry.get_concept_snapshot(counter_id)
	var next_value := int(updated.value_current)
	var counter_node := _get_visual_node(counter_id)
	RoomActionHistory.set_counter_label_text(counter_node, str(next_value))
	_apply_value_display(counter_id, str(next_value))
	var step_detail := (
		"%s updated\n └── %s = %d"
		% [_get_object_label(counter_id), String(snapshot.concept_key), next_value]
	)
	_record_interaction_order(counter_id, &"step_counter", step_detail)
	show_custom_operation(counter_id, "%s updated" % _get_object_label(counter_id))
	return true


func _remove_token_from_tray(token_id: StringName, tray_id: StringName) -> void:
	var placed_list := _tray_tokens_by_id[tray_id] as Array
	placed_list.erase(token_id)
	_token_tray_by_id.erase(token_id)
	var next_count := placed_list.size()
	_concept_registry.perform_player_action(tray_id, ACTION.SET_VALUE, next_count)
	_apply_value_display(tray_id, str(next_count))
	RoomActionHistory.update_display_counters(_display_counters, next_count)
	token_removed.emit(token_id, tray_id, next_count)


func _snap_token_into_tray(
	token_id: StringName, tray_id: StringName, slot_index: int, token_kind: String
) -> void:
	var token_node := _get_visual_node(token_id)
	var tray_node := _get_visual_node(tray_id)
	if token_node == null or tray_node == null:
		return
	_set_token_mesh_visible(token_id, true)
	if not token_node.is_inside_tree() or not tray_node.is_inside_tree():
		return
	var spots: Array = TRAY_DROP_SPOTS.get(token_kind, [Vector3(0.0, 0.02, 0.0)])
	var local_spot: Vector3 = spots[mini(slot_index, spots.size() - 1)]
	token_node.global_position = tray_node.to_global(local_spot)


func _restore_token_home(token_id: StringName) -> void:
	var token_node := _get_visual_node(token_id)
	if token_node == null or not _token_home_transforms.has(token_id):
		return
	var home_parent: Node = _token_home_parents.get(token_id, null)
	if home_parent != null and is_instance_valid(home_parent):
		if token_node.get_parent() != home_parent:
			token_node.reparent(home_parent, false)
	token_node.transform = _token_home_transforms[token_id]
	_set_token_mesh_visible(token_id, true)


func _set_token_mesh_visible(token_id: StringName, is_visible: bool) -> void:
	var token_node := _get_visual_node(token_id)
	if token_node == null:
		return
	for child in token_node.get_children():
		if child is InteractableObjectSlot:
			continue
		if child is Node3D:
			(child as Node3D).visible = is_visible


func _reset_object_indicator_idle(object_id: StringName) -> void:
	if _interaction_registry != null and _interaction_registry.has_object(object_id):
		_interaction_registry.set_object_state(object_id, INDICATOR_STATE.IDLE)


func _clear_previous_selected_highlight(next_object_id: StringName) -> void:
	if _last_selected_object_id == &"" or _last_selected_object_id == next_object_id:
		return
	if (
		_interaction_registry == null
		or not _interaction_registry.has_object(_last_selected_object_id)
	):
		_last_selected_object_id = &""
		return
	var prev_snapshot := _interaction_registry.get_indicator_snapshot(_last_selected_object_id)
	if prev_snapshot != null and prev_snapshot.indicator_state == INDICATOR_STATE.SELECTED:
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
	var entries: Array = _order_history_by_id[object_id]
	var row_text := detail_text if not detail_text.is_empty() else _format_order_row_text(object_id)
	entries.append({"step": assigned, "text": row_text})
	_recorded_steps.append(
		{"step": assigned, "object_id": object_id, "action": action_key, "text": row_text}
	)
	recorded_steps_changed.emit(get_recorded_steps())
	return assigned


func _format_order_row_text(object_id: StringName) -> String:
	var label := _get_object_label(object_id)
	var role := int(_roles_by_id.get(object_id, PropRole.NONE))
	if role == PropRole.TRAY:
		return "%s: %d" % [label, get_tray_token_count(object_id)]
	if role == PropRole.COUNTER_DISPLAY and String(object_id).to_lower() != "numeric_counter":
		var snap := _concept_registry.get_concept_snapshot(object_id)
		if snap != null:
			return "%s: %s" % [label, str(snap.value_current)]
	return label


func show_custom_operation(
	object_id: StringName, operation_text: String, is_error: bool = false
) -> void:
	operation_visualized.emit(object_id, operation_text)
	if not _slots_by_id.has(object_id):
		return
	var slot := _slots_by_id[object_id] as InteractableObjectSlot
	if slot == null or not is_instance_valid(slot):
		return
	var tint := Color(0.98, 0.38, 0.34, 1.0) if is_error else Color(1.0, 0.96, 0.78, 1.0)
	for child in slot.get_children():
		if child is InteractionIndicatorVisual:
			(child as InteractionIndicatorVisual).show_operation_readout(operation_text, tint)


func _apply_value_display(object_id: StringName, value_text: String) -> void:
	if not _slots_by_id.has(object_id):
		return
	var slot := _slots_by_id[object_id] as InteractableObjectSlot
	if slot == null or not is_instance_valid(slot):
		return
	for child in slot.get_children():
		if child is InteractionIndicatorVisual:
			(child as InteractionIndicatorVisual).set_value_display(value_text)


func _get_visual_node(object_id: StringName) -> Node3D:
	if not _slots_by_id.has(object_id):
		return null
	var slot := _slots_by_id[object_id] as InteractableObjectSlot
	if slot == null or not is_instance_valid(slot):
		return null
	return slot.visual_root


func _get_object_label(object_id: StringName) -> String:
	if _slots_by_id.has(object_id):
		var slot := _slots_by_id[object_id] as InteractableObjectSlot
		if slot != null and is_instance_valid(slot) and not slot.object_label.is_empty():
			return slot.object_label
	return String(object_id)


func _capture_state() -> Dictionary:
	var concept_values: Dictionary = {}
	for snap: ConceptObjectSnapshot in _concept_registry.get_all_snapshots():
		if snap != null and snap.concept_key != &"":
			concept_values[snap.concept_key] = snap.value_current
	return {
		"held": _held_token_ids.duplicate(),
		"trays": _tray_tokens_by_id.duplicate(true),
		"counted": _counted_prop_ids.duplicate(true),
		"orders": _order_history_by_id.duplicate(true),
		"steps": _recorded_steps.duplicate(true),
		"next_order": _next_order_number,
		"last_obj": _last_recorded_object_id,
		"last_act": _last_recorded_action_key,
		"pending_key": _pending_group_key,
		"pending_anchor": _pending_group_anchor_id,
		"pending_count": _pending_group_count,
		"concepts": concept_values,
	}


func _restore_state(state: Dictionary) -> void:
	_held_token_ids.clear()
	for tid in state.get("held", []):
		_held_token_ids.append(tid as StringName)
	_token_tray_by_id.clear()
	for tok_var in _token_home_transforms.keys():
		var tok_id := tok_var as StringName
		_restore_token_home(tok_id)
		if _held_token_ids.has(tok_id):
			_set_token_mesh_visible(tok_id, false)
	var trays_saved: Dictionary = state.get("trays", {})
	for tray_var in _tray_tokens_by_id.keys():
		var tray_id := tray_var as StringName
		var placed := _tray_tokens_by_id[tray_id] as Array
		placed.clear()
		var kind := String(_tray_kinds_by_id.get(tray_id, ""))
		for tok_var in trays_saved.get(tray_id, []):
			var tok_id := tok_var as StringName
			placed.append(tok_id)
			_token_tray_by_id[tok_id] = tray_id
			_snap_token_into_tray(tok_id, tray_id, placed.size() - 1, kind)
		_apply_value_display(tray_id, str(placed.size()))
	_counted_prop_ids = (state.get("counted", {}) as Dictionary).duplicate(true)
	for slot_var in _slots_by_id.keys():
		var sid := slot_var as StringName
		var st := INDICATOR_STATE.COMPLETE if _counted_prop_ids.has(sid) else INDICATOR_STATE.IDLE
		if _interaction_registry != null and _interaction_registry.has_object(sid):
			_interaction_registry.set_object_state(sid, st)
	_order_history_by_id = (state.get("orders", {}) as Dictionary).duplicate(true)
	_recorded_steps.clear()
	for entry in state.get("steps", []):
		_recorded_steps.append(entry as Dictionary)
	_next_order_number = int(state.get("next_order", 1))
	_last_recorded_object_id = state.get("last_obj", &"") as StringName
	_last_recorded_action_key = state.get("last_act", &"") as StringName
	_pending_group_key = state.get("pending_key", &"") as StringName
	_pending_group_anchor_id = state.get("pending_anchor", &"") as StringName
	_pending_group_count = int(state.get("pending_count", 0))
	var concepts_saved: Dictionary = state.get("concepts", {})
	for key_var in concepts_saved.keys():
		var ckey := key_var as StringName
		_concept_registry.apply_runtime_value(ckey, concepts_saved[ckey], true)
		var csnap := _concept_registry.get_concept_snapshot_by_key(ckey)
		if (
			csnap != null
			and int(_roles_by_id.get(csnap.object_id, PropRole.NONE)) == PropRole.COUNTER_DISPLAY
		):
			RoomActionHistory.set_counter_label_text(
				_get_visual_node(csnap.object_id), str(concepts_saved[ckey])
			)
	held_item_changed.emit(get_held_item_label())
	recorded_steps_changed.emit(get_recorded_steps())
	group_count_changed.emit(_pending_group_key, _pending_group_count, _pending_group_count > 0)
