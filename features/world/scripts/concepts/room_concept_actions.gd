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
signal held_item_changed(item_label: String)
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
var _held_token_id: StringName = &""
var _order_history_by_id: Dictionary = {}
var _next_order_number: int = 1
var _last_recorded_object_id: StringName = &""
var _last_recorded_action_key: StringName = &""
var _recorded_steps: Array[Dictionary] = []
var _ghost_markers_by_token_id: Dictionary = {}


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


func get_concept_registry() -> ConceptInteractionRegistry:
	return _concept_registry


func get_held_token_id() -> StringName:
	return _held_token_id


func get_held_token_kind() -> String:
	if _held_token_id == &"":
		return ""
	return String(_token_kinds_by_id.get(_held_token_id, ""))


func get_held_item_label() -> String:
	if _held_token_id == &"":
		return "None"
	if _slots_by_id.has(_held_token_id):
		var slot := _slots_by_id[_held_token_id] as InteractableObjectSlot
		if slot != null and is_instance_valid(slot) and not slot.object_label.is_empty():
			return slot.object_label
	return String(_held_token_id)


func get_prop_role(object_id: StringName) -> int:
	return int(_roles_by_id.get(object_id, PropRole.NONE))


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


func has_ghost_marker(token_id: StringName) -> bool:
	if not _ghost_markers_by_token_id.has(token_id):
		return false
	var marker: Node = _ghost_markers_by_token_id[token_id]
	return marker != null and is_instance_valid(marker)


func is_object_focusable(object_id: StringName) -> bool:
	if object_id == _held_token_id and _held_token_id != &"":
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
		_register_role_concept(slot, role)


func use_object(object_id: StringName) -> bool:
	if not _roles_by_id.has(object_id):
		return false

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
				_record_interaction_order(object_id, &"toggle_gate")
				var gate_label := _get_object_label(object_id)
				var state_verb := "closed" if was_open else "opened"
				show_custom_operation(object_id, "%s %s" % [gate_label, state_verb])
		PropRole.INFO_BOARD:
			handled = _concept_registry.perform_player_action(object_id, ACTION.INSPECT)
			if handled:
				_record_interaction_order(object_id, &"check_board")
				var board_label := _get_object_label(object_id)
				show_custom_operation(object_id, "%s checked" % board_label)
				action_message_emitted.emit(object_id, "%s checked" % board_label, false)
		_:
			handled = true
			_record_interaction_order(object_id, &"interact")

	return handled


func update_carried_token_visual(_carrier: Node3D) -> void:
	# Taken tokens stay hidden until placed into a tray or returned home.
	pass


func reset_room_objects() -> void:
	_held_token_id = &""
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

	for ordered_id_variant in _order_history_by_id.keys():
		_apply_order_entries(ordered_id_variant as StringName, [])
	_order_history_by_id.clear()
	_next_order_number = 1
	_last_recorded_object_id = &""
	_last_recorded_action_key = &""
	_recorded_steps.clear()
	_clear_ghost_markers()

	_concept_registry.reset_all_concepts()
	_update_display_counters(0)
	held_item_changed.emit(get_held_item_label())


func _clear_bindings() -> void:
	_slots_by_id.clear()
	_roles_by_id.clear()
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
	_held_token_id = &""
	_order_history_by_id.clear()
	_next_order_number = 1
	_last_recorded_object_id = &""
	_last_recorded_action_key = &""
	_recorded_steps.clear()
	_clear_ghost_markers()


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
			var kind := _extract_kind_prefix(object_id, "token")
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
			var kind := _extract_kind_prefix(object_id, "tray")
			var variable_key := _pluralize_kind(kind)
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
				_concept_registry.register_concept_object(
					ConceptObjectSnapshot.new(
						object_id,
						CONCEPT_KIND.COUNTER,
						object_id,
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
	if _held_token_id == token_id:
		_restore_token_home(token_id)
		_held_token_id = &""
		_record_interaction_order(token_id, &"return_token")
		held_item_changed.emit(get_held_item_label())
		show_custom_operation(token_id, "%s returned" % _get_object_label(token_id))
		action_message_emitted.emit(token_id, "Returned token", false)
		return true

	if _token_tray_by_id.has(token_id):
		var tray_id := _token_tray_by_id[token_id] as StringName
		_remove_token_from_tray(token_id, tray_id)

	if _held_token_id != &"":
		_restore_token_home(_held_token_id)

	_held_token_id = token_id
	_set_token_mesh_visible(token_id, false)
	_record_interaction_order(token_id, &"pick_token")
	_spawn_or_update_ghost_marker(token_id, get_object_order_entries(token_id))
	_apply_order_entries(token_id, [])
	_reset_object_indicator_idle(token_id)
	var kind := String(_token_kinds_by_id.get(token_id, ""))
	token_picked_up.emit(token_id, kind)
	held_item_changed.emit(get_held_item_label())
	show_custom_operation(token_id, "%s obtained" % _get_object_label(token_id))
	action_message_emitted.emit(token_id, "Picked up %s token" % kind, false)
	return true


func _use_tray(tray_id: StringName) -> bool:
	var placed_list := _tray_tokens_by_id[tray_id] as Array
	if _held_token_id == &"":
		if placed_list.is_empty():
			var variable_key := _tray_variable_keys_by_id[tray_id] as StringName
			var current := _concept_registry.get_concept_snapshot_by_key(variable_key)
			var count := int(current.value_current) if current != null else 0
			_update_display_counters(count)
			_record_interaction_order(tray_id, &"check_tray")
			var tray_label := _get_object_label(tray_id)
			show_custom_operation(tray_id, "%s checked" % tray_label)
			action_message_emitted.emit(tray_id, "%s = %d" % [String(variable_key), count], false)
			return true
		var last_token_id := placed_list[placed_list.size() - 1] as StringName
		_remove_token_from_tray(last_token_id, tray_id)
		_held_token_id = last_token_id
		_set_token_mesh_visible(last_token_id, false)
		_reset_object_indicator_idle(last_token_id)
		_record_interaction_order(tray_id, &"remove_token")
		token_picked_up.emit(last_token_id, String(_token_kinds_by_id.get(last_token_id, "")))
		held_item_changed.emit(get_held_item_label())
		show_custom_operation(tray_id, "%s obtained" % _get_object_label(last_token_id))
		return true

	var expected_kind := String(_tray_kinds_by_id.get(tray_id, ""))
	var held_kind := get_held_token_kind()
	if not expected_kind.is_empty() and held_kind != expected_kind:
		var reason := "Needs %s token, holding %s" % [expected_kind, held_kind]
		_concept_registry.concept_action_rejected.emit(tray_id, ACTION.SET_VALUE, reason)
		show_custom_operation(tray_id, "Only %s allowed" % expected_kind, true)
		action_message_emitted.emit(tray_id, reason, true)
		return false

	var token_id := _held_token_id
	var next_count := placed_list.size() + 1
	if not _concept_registry.perform_player_action(tray_id, ACTION.SET_VALUE, next_count):
		return false

	placed_list.append(token_id)
	_token_tray_by_id[token_id] = tray_id
	_held_token_id = &""
	_snap_token_into_tray(token_id, tray_id, placed_list.size() - 1, expected_kind)
	_apply_order_entries(token_id, [])
	_reset_object_indicator_idle(token_id)
	_apply_value_display(tray_id, str(next_count))
	_update_display_counters(next_count)
	_record_interaction_order(tray_id, &"place_token")
	var variable_name := String(_tray_variable_keys_by_id[tray_id])
	show_custom_operation(tray_id, "%s placed" % _get_object_label(token_id))
	token_placed.emit(token_id, tray_id, next_count)
	held_item_changed.emit(get_held_item_label())
	action_message_emitted.emit(tray_id, "%s = %d" % [variable_name, next_count], false)
	return true


func _use_countable_prop(prop_id: StringName) -> bool:
	var group_key := _countable_group_by_id[prop_id] as StringName
	var group_snapshot := _concept_registry.get_concept_snapshot_by_key(group_key)
	if group_snapshot == null:
		return false
	if _counted_prop_ids.has(prop_id):
		action_message_emitted.emit(prop_id, "Already counted", false)
		return false
	if not _concept_registry.perform_player_action(group_snapshot.object_id, ACTION.INCREMENT):
		return false

	_counted_prop_ids[prop_id] = true
	if _interaction_registry != null and _interaction_registry.has_object(prop_id):
		_interaction_registry.set_object_state(prop_id, INDICATOR_STATE.COMPLETE)
	var updated := _concept_registry.get_concept_snapshot_by_key(group_key)
	var new_count := int(updated.value_current)
	_update_display_counters(new_count)
	_record_interaction_order(prop_id, &"count_prop")
	show_custom_operation(prop_id, "%s counted" % _get_object_label(prop_id))
	prop_counted.emit(prop_id, group_key, new_count)
	action_message_emitted.emit(prop_id, "%s = %d" % [String(group_key), new_count], false)
	return true


func _use_counter_display(counter_id: StringName) -> bool:
	var snapshot := _concept_registry.get_concept_snapshot(counter_id)
	if snapshot == null:
		return false
	# Standalone named counters (e.g. GuestCounter) step on interact;
	# shared NumericCounter inspects its current value.
	if String(counter_id).to_lower() == "numeric_counter":
		_concept_registry.perform_player_action(counter_id, ACTION.INSPECT)
		_record_interaction_order(counter_id, &"check_counter")
		show_custom_operation(counter_id, "%s checked" % _get_object_label(counter_id))
		action_message_emitted.emit(counter_id, "Checked counter", false)
		return true

	if not _concept_registry.perform_player_action(counter_id, ACTION.INCREMENT):
		return false
	var updated := _concept_registry.get_concept_snapshot(counter_id)
	var next_value := int(updated.value_current)
	var counter_node := _get_visual_node(counter_id)
	_set_counter_label_text(counter_node, str(next_value))
	_apply_value_display(counter_id, str(next_value))
	_record_interaction_order(counter_id, &"step_counter")
	show_custom_operation(counter_id, "%s updated" % _get_object_label(counter_id))
	return true


func _remove_token_from_tray(token_id: StringName, tray_id: StringName) -> void:
	var placed_list := _tray_tokens_by_id[tray_id] as Array
	placed_list.erase(token_id)
	_token_tray_by_id.erase(token_id)
	var next_count := placed_list.size()
	_concept_registry.perform_player_action(tray_id, ACTION.SET_VALUE, next_count)
	_apply_value_display(tray_id, str(next_count))
	_update_display_counters(next_count)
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


func _record_interaction_order(object_id: StringName, action_key: StringName) -> int:
	if object_id == _last_recorded_object_id and action_key == _last_recorded_action_key:
		return get_object_order_number(object_id)

	var assigned := _next_order_number
	_next_order_number += 1
	_last_recorded_object_id = object_id
	_last_recorded_action_key = action_key

	if not _order_history_by_id.has(object_id):
		_order_history_by_id[object_id] = []
	var entries: Array = _order_history_by_id[object_id]
	var row_text := _format_order_row_text(object_id)
	entries.append({"step": assigned, "text": row_text})
	_recorded_steps.append(
		{"step": assigned, "object_id": object_id, "action": action_key, "text": row_text}
	)

	var typed_entries := get_object_order_entries(object_id)
	if _ghost_markers_by_token_id.has(object_id):
		_spawn_or_update_ghost_marker(object_id, typed_entries)
	else:
		_apply_order_entries(object_id, typed_entries)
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


func _spawn_or_update_ghost_marker(token_id: StringName, order_entries: Array[Dictionary]) -> void:
	if _ghost_markers_by_token_id.has(token_id):
		var existing: Node = _ghost_markers_by_token_id[token_id]
		if existing != null and is_instance_valid(existing):
			var existing_visual := existing.get_node_or_null(^"IndicatorVisual")
			if existing_visual is InteractionIndicatorVisual:
				(existing_visual as InteractionIndicatorVisual).set_order_entries(order_entries)
			return
	if not _token_home_parents.has(token_id) or not _token_home_transforms.has(token_id):
		return
	var home_parent: Node = _token_home_parents[token_id]
	if home_parent == null or not is_instance_valid(home_parent):
		return

	var ghost_slot := InteractableObjectSlot.new()
	ghost_slot.name = "GhostOrderMarker_%s" % String(token_id)
	ghost_slot.object_id = token_id
	ghost_slot.object_label = _get_object_label(token_id)
	ghost_slot.transform = _token_home_transforms[token_id]

	var ghost_visual := InteractionIndicatorVisual.new()
	ghost_visual.name = "IndicatorVisual"
	ghost_visual.object_slot = ghost_slot
	ghost_visual.prompt_height = WorldFloorInteractableBinder.DEFAULT_PROMPT_HEIGHT
	ghost_slot.add_child(ghost_visual)
	home_parent.add_child(ghost_slot)

	var ghost_snapshot := InteractionIndicatorSnapshot.new(
		token_id, ghost_slot.object_label, "Inspect", "", INDICATOR_STATE.SELECTED
	)
	ghost_slot.apply_indicator_snapshot(ghost_snapshot)
	ghost_visual.set_order_entries(order_entries)
	_ghost_markers_by_token_id[token_id] = ghost_slot


func _clear_ghost_markers() -> void:
	for token_id_variant in _ghost_markers_by_token_id.keys():
		var marker: Node = _ghost_markers_by_token_id[token_id_variant]
		if marker != null and is_instance_valid(marker):
			marker.queue_free()
	_ghost_markers_by_token_id.clear()


func _apply_order_entries(object_id: StringName, order_entries: Array[Dictionary]) -> void:
	if not _slots_by_id.has(object_id):
		return
	var slot := _slots_by_id[object_id] as InteractableObjectSlot
	if slot == null or not is_instance_valid(slot):
		return
	for child in slot.get_children():
		if child is InteractionIndicatorVisual:
			(child as InteractionIndicatorVisual).set_order_entries(order_entries)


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


func _update_display_counters(value: int) -> void:
	for counter_node in _display_counters:
		if not is_instance_valid(counter_node):
			continue
		if counter_node.name.to_lower() == "numericcounter":
			_set_counter_label_text(counter_node, str(value))


func _set_counter_label_text(counter_node: Node3D, value_text: String) -> void:
	if counter_node == null or not is_instance_valid(counter_node):
		return
	var text_node := counter_node.get_node_or_null(^"Text")
	if text_node is Label3D:
		(text_node as Label3D).text = value_text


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


func _extract_kind_prefix(object_id: StringName, suffix_keyword: String) -> String:
	var lower := String(object_id).to_lower()
	var idx := lower.find("_%s" % suffix_keyword)
	if idx > 0:
		return lower.substr(0, idx)
	return lower


func _pluralize_kind(kind: String) -> StringName:
	if kind.is_empty():
		return &"value"
	if kind.ends_with("s"):
		return StringName(kind)
	return StringName("%ss" % kind)
