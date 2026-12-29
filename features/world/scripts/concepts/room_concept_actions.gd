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
signal recorded_steps_changed(steps: Array[Dictionary])
signal operation_visualized(object_id: StringName, operation_text: String)
signal action_message_emitted(object_id: StringName, message: String, is_error: bool)
signal value_entry_requested(object_id: StringName, label: String, current_value: int)

enum PropRole {
	NONE,
	TOKEN,
	TRAY,
	COUNTABLE,
	COUNTER_DISPLAY,
	GATE,
	INFO_BOARD,
	SPARE_STORE,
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

const ENDLESS_SUPPLY_META := &"endless_supply"
const STACK_STEP := 0.022
const MAX_STACK_LAYERS := 3

## Marks a countable prop that stays hidden until the player sets it out.
const SPARE_PROP_META := &"spare_prop"
## Overrides a tray's automatic kind + "s" variable name.
const VARIABLE_KEY_META := &"variable_key"
const DROP_HEIGHT := 0.7
const DROP_SECONDS := 0.5
const LIFT_SECONDS := 0.18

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
var _tray_copies_by_id: Dictionary = {}
var _tray_variable_keys_by_id: Dictionary = {}
var _countable_group_by_id: Dictionary = {}
var _counted_prop_ids: Dictionary = {}
var _spare_prop_ids: Array[StringName] = []
var _spare_stores: Array[StringName] = []
var _prop_tweens: Dictionary = {}
var _player_node: Node3D = null
var _display_counters: Array[Node3D] = []
var _counter_mirror_keys: Dictionary = {}
var _held_token_id: StringName = &""
var _order_history_by_id: Dictionary = {}
var _next_order_number: int = 1
var _last_recorded_object_id: StringName = &""
var _last_recorded_action_key: StringName = &""
var _last_selected_object_id: StringName = &""
var _recorded_steps: Array[Dictionary] = []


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


func is_object_focusable(object_id: StringName) -> bool:
	if object_id == _held_token_id and _held_token_id != &"":
		return false
	if _is_held_twin(object_id):
		return false
	if _token_tray_by_id.has(object_id):
		return false
	if _spare_prop_ids.has(object_id) and not _counted_prop_ids.has(object_id):
		return false
	var visual_node := _get_visual_node(object_id)
	if visual_node != null and not visual_node.visible:
		return false
	return true


## Aiming straight at a held endless supply selects it so the piece can be put back;
## the nearest-piece fallback keeps using is_object_focusable.
func is_object_aimable(object_id: StringName) -> bool:
	if object_id == _held_token_id and _held_token_id != &"" and _is_endless(object_id):
		return true
	return is_object_focusable(object_id)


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
	RoomChairSupply.sync_chair_props(self, 0)


func use_object(object_id: StringName) -> bool:
	if not _roles_by_id.has(object_id):
		return false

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
		PropRole.SPARE_STORE:
			handled = RoomChairSupply.use_spare_store(self, object_id)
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

	if handled and role != PropRole.TOKEN:
		_last_selected_object_id = object_id
	elif handled:
		_last_selected_object_id = &""

	return handled


func update_carried_token_visual(carrier: Node3D) -> void:
	# Taken tokens stay hidden until placed into a tray or returned home.
	_player_node = carrier


func reset_room_objects() -> void:
	_held_token_id = &""
	for token_id_variant in _token_home_transforms.keys():
		var token_id := token_id_variant as StringName
		_restore_token_home(token_id)
		_token_tray_by_id.erase(token_id)

	for tray_id_variant in _tray_tokens_by_id.keys():
		var tray_id := tray_id_variant as StringName
		(_tray_tokens_by_id[tray_id] as Array).clear()
		while not (_tray_copies_by_id[tray_id] as Array).is_empty():
			_remove_last_copy(tray_id)
		_apply_value_display(tray_id, "0")

	for prop_id_variant in _counted_prop_ids.keys():
		var prop_id := prop_id_variant as StringName
		if _interaction_registry != null and _interaction_registry.has_object(prop_id):
			_interaction_registry.set_object_state(prop_id, INDICATOR_STATE.IDLE)
	_counted_prop_ids.clear()
	for spare_id in _spare_prop_ids:
		_stop_prop_tween(spare_id)
		_set_spare_shown(spare_id, false)
	RoomChairSupply.sync_chair_props(self, 0)

	if _last_selected_object_id != &"":
		_reset_object_indicator_idle(_last_selected_object_id)
	_last_selected_object_id = &""
	_order_history_by_id.clear()
	_next_order_number = 1
	_last_recorded_object_id = &""
	_last_recorded_action_key = &""
	_recorded_steps.clear()

	_concept_registry.reset_all_concepts()
	for counter_id: StringName in _counter_mirror_keys:
		_set_counter_label_text(_get_visual_node(counter_id), "0")
	_update_display_counters(0)
	held_item_changed.emit(get_held_item_label())
	recorded_steps_changed.emit(get_recorded_steps())


func _clear_bindings() -> void:
	_slots_by_id.clear()
	_roles_by_id.clear()
	_token_kinds_by_id.clear()
	_token_home_parents.clear()
	_token_home_transforms.clear()
	_token_tray_by_id.clear()
	_tray_tokens_by_id.clear()
	_tray_kinds_by_id.clear()
	_tray_copies_by_id.clear()
	_tray_variable_keys_by_id.clear()
	_countable_group_by_id.clear()
	_counted_prop_ids.clear()
	_spare_prop_ids.clear()
	_spare_stores.clear()
	_prop_tweens.clear()
	_display_counters.clear()
	_counter_mirror_keys.clear()
	_held_token_id = &""
	_order_history_by_id.clear()
	_next_order_number = 1
	_last_recorded_object_id = &""
	_last_recorded_action_key = &""
	_last_selected_object_id = &""
	_recorded_steps.clear()


func _classify_prop(object_id: StringName, prop_node: Node3D) -> int:
	var id_lower := String(object_id).to_lower()
	var scene_file := prop_node.scene_file_path.get_file().to_lower() if prop_node != null else ""

	var role := PropRole.NONE
	if id_lower.contains("dolly") or scene_file == "chair_dolly.tscn":
		role = PropRole.SPARE_STORE
	elif id_lower.contains("token") or scene_file.contains("token"):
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
			var key_meta := String(
				prop_node.get_meta(VARIABLE_KEY_META, "") if prop_node != null else ""
			)
			var variable_key := (
				StringName(key_meta) if not key_meta.is_empty() else _pluralize_kind(kind)
			)
			_tray_kinds_by_id[object_id] = kind
			_tray_variable_keys_by_id[object_id] = variable_key
			_tray_tokens_by_id[object_id] = []
			_tray_copies_by_id[object_id] = []
			# Two challenges can each name a container the same; the registry needs unique keys.
			var registry_key := (
				object_id if _concept_registry.has_concept_key(variable_key) else variable_key
			)
			_concept_registry.register_concept_object(
				ConceptObjectSnapshot.new(
					object_id,
					CONCEPT_KIND.VARIABLE,
					registry_key,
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
			if prop_node != null and prop_node.get_meta(SPARE_PROP_META, false):
				_spare_prop_ids.append(object_id)
				_set_spare_shown(object_id, false)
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
			var mirror_kind := _extract_kind_prefix(object_id, "counter")
			_counter_mirror_keys[object_id] = _pluralize_kind(mirror_kind)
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
		PropRole.SPARE_STORE:
			_spare_stores.append(object_id)


func _use_token(token_id: StringName) -> bool:
	if _held_token_id == token_id:
		_restore_token_home(token_id)
		_held_token_id = &""
		var return_detail := "%s returned" % _get_object_label(token_id)
		_record_interaction_order(token_id, &"return_token", return_detail)
		held_item_changed.emit(get_held_item_label())
		show_custom_operation(token_id, return_detail)
		action_message_emitted.emit(token_id, return_detail, false)
		return true

	if _is_held_twin(token_id):
		return false

	if _token_tray_by_id.has(token_id):
		var tray_id := _token_tray_by_id[token_id] as StringName
		_remove_token_from_tray(token_id, tray_id)

	var was_holding := _held_token_id != &""
	if was_holding:
		_restore_token_home(_held_token_id)

	_held_token_id = token_id
	_set_token_mesh_visible(token_id, false)
	var token_label := _get_object_label(token_id)
	var obtain_detail := (
		"Swapped to %s" % token_label if was_holding else "%s obtained" % token_label
	)
	var action_key := &"swap_token" if was_holding else &"pick_token"
	_record_interaction_order(token_id, action_key, obtain_detail)
	_reset_object_indicator_idle(token_id)
	var kind := String(_token_kinds_by_id.get(token_id, ""))
	token_picked_up.emit(token_id, kind)
	held_item_changed.emit(get_held_item_label())
	show_custom_operation(token_id, obtain_detail)
	action_message_emitted.emit(token_id, obtain_detail, false)
	return true


func _use_tray(tray_id: StringName) -> bool:
	var placed_list := _tray_tokens_by_id[tray_id] as Array
	if _held_token_id == &"":
		if placed_list.is_empty():
			var variable_key := _tray_variable_keys_by_id[tray_id] as StringName
			var current := _concept_registry.get_concept_snapshot(tray_id)
			var count := int(current.value_current) if current != null else 0
			_update_display_counters(count)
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
		_held_token_id = last_token_id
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
	_held_token_id = &""
	if _is_endless(token_id):
		_add_copy_to_tray(token_id, tray_id, placed_list.size() - 1)
	else:
		_token_tray_by_id[token_id] = tray_id
		_snap_token_into_tray(token_id, tray_id, placed_list.size() - 1, expected_kind)
	_reset_object_indicator_idle(token_id)
	_apply_value_display(tray_id, str(next_count))
	_update_display_counters(next_count)
	var variable_name := String(_tray_variable_keys_by_id[tray_id])
	var place_detail := (
		"%s placed\n └── %s = %d" % [_get_object_label(token_id), variable_name, next_count]
	)
	_record_interaction_order(tray_id, &"place_token", place_detail)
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
	if not _spare_prop_ids.is_empty():
		return RoomChairSupply.use_chair_supply(self, prop_id, group_snapshot)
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
	RoomChairSupply.sync_chair_props(self, new_count)
	var count_detail := (
		"%s counted\n └── %s = %d" % [_get_object_label(prop_id), String(group_key), new_count]
	)
	_record_interaction_order(prop_id, &"count_prop", count_detail)
	show_custom_operation(prop_id, "%s counted" % _get_object_label(prop_id))
	prop_counted.emit(prop_id, group_key, new_count)
	action_message_emitted.emit(prop_id, "%s = %d" % [String(group_key), new_count], false)
	return true


func _set_spare_shown(prop_id: StringName, shown: bool) -> void:
	var node := _get_visual_node(prop_id)
	if node == null:
		return
	node.visible = shown
	for shape: CollisionShape3D in node.find_children("*", "CollisionShape3D", true, false):
		shape.disabled = not shown


func _stop_prop_tween(prop_id: StringName) -> void:
	var tween := _prop_tweens.get(prop_id) as Tween
	if tween != null:
		tween.kill()
	_prop_tweens.erase(prop_id)
	var model := _get_prop_model(prop_id)
	if model != null:
		model.position = Vector3.ZERO
		model.scale = Vector3.ONE


func _get_prop_model(prop_id: StringName) -> Node3D:
	var node := _get_visual_node(prop_id)
	return node.get_node_or_null(^"Model") as Node3D if node != null else null


func _can_animate(model: Node3D) -> bool:
	if model == null or not model.is_inside_tree():
		return false
	var settings := model.get_node_or_null(^"/root/UserSettings")
	return settings == null or not bool(settings.get(&"reduce_motion"))


func _animate_set_down(prop_id: StringName) -> void:
	_stop_prop_tween(prop_id)
	var model := _get_prop_model(prop_id)
	if not _can_animate(model):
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
	_prop_tweens[prop_id] = tween


func _animate_put_away(prop_id: StringName) -> void:
	_stop_prop_tween(prop_id)
	var model := _get_prop_model(prop_id)
	if not _can_animate(model):
		_set_spare_shown(prop_id, false)
		return
	var tween := model.create_tween().set_parallel()
	tween.tween_property(model, ^"position", Vector3.UP * DROP_HEIGHT, LIFT_SECONDS)
	tween.tween_property(model, ^"scale", Vector3.ONE * 0.1, LIFT_SECONDS)
	tween.chain().tween_callback(_set_spare_shown.bind(prop_id, false))
	_prop_tweens[prop_id] = tween


func _use_counter_display(counter_id: StringName) -> bool:
	var snapshot := _concept_registry.get_concept_snapshot(counter_id)
	if snapshot == null:
		return false
	# Named counters step; NumericCounter and variable mirrors inspect.
	var mirror_key := _counter_mirror_keys.get(counter_id, &"") as StringName
	var mirrored := _concept_registry.get_concept_snapshot_by_key(mirror_key)
	if String(counter_id).to_lower() == "numeric_counter" or mirrored != null:
		_concept_registry.perform_player_action(counter_id, ACTION.INSPECT)
		var inspect_detail := "%s checked" % _get_object_label(counter_id)
		var log_detail := inspect_detail
		if mirrored != null:
			var value := int(mirrored.value_current)
			_concept_registry.perform_player_action(counter_id, ACTION.SET_VALUE, value)
			_set_counter_label_text(_get_visual_node(counter_id), str(value))
			log_detail += "\n └── %s = %d" % [String(mirror_key), value]
		_record_interaction_order(counter_id, &"check_counter", log_detail)
		show_custom_operation(counter_id, inspect_detail)
		action_message_emitted.emit(counter_id, log_detail, false)
		return true

	value_entry_requested.emit(
		counter_id, _get_object_label(counter_id), int(snapshot.value_current)
	)
	return true


## Sets a named counter to the value the player typed. Returns false for an
## unknown counter, a mirror display, or a value the counter rejects.
func set_counter_value(counter_id: StringName, value: int) -> bool:
	if int(_roles_by_id.get(counter_id, -1)) != PropRole.COUNTER_DISPLAY:
		return false
	var mirror_key := _counter_mirror_keys.get(counter_id, &"") as StringName
	if _concept_registry.get_concept_snapshot_by_key(mirror_key) != null:
		return false
	if not _concept_registry.perform_player_action(counter_id, ACTION.SET_VALUE, value):
		return false
	var updated := _concept_registry.get_concept_snapshot(counter_id)
	_set_counter_label_text(_get_visual_node(counter_id), str(value))
	_apply_value_display(counter_id, str(value))
	var label := _get_object_label(counter_id)
	var detail := "%s set\n └── %s = %d" % [label, String(updated.concept_key), value]
	_record_interaction_order(counter_id, &"set_counter", detail)
	show_custom_operation(counter_id, "%s set" % label)
	return true


func _remove_token_from_tray(token_id: StringName, tray_id: StringName) -> void:
	var placed_list := _tray_tokens_by_id[tray_id] as Array
	placed_list.remove_at(placed_list.rfind(token_id))
	_token_tray_by_id.erase(token_id)
	if _is_endless(token_id):
		_remove_last_copy(tray_id)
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
	var marker := tray_node.get_node_or_null("DropSpot%d" % (slot_index + 1)) as Node3D
	if marker != null:
		token_node.global_transform = marker.global_transform
		return
	var spots: Array = TRAY_DROP_SPOTS.get(token_kind, [Vector3(0.0, 0.02, 0.0)])
	var local_spot: Vector3 = spots[mini(slot_index, spots.size() - 1)]
	token_node.global_position = tray_node.to_global(local_spot)


## A finite held piece cannot swap with one of its own kind: its fixed home may sit
## above a stack spot that has since been taken, so it would float.
func _is_held_twin(token_id: StringName) -> bool:
	return (
		_held_token_id != &""
		and token_id != _held_token_id
		and _token_kinds_by_id.has(token_id)
		and String(_token_kinds_by_id[token_id]) == get_held_token_kind()
		and not _is_endless(_held_token_id)
	)


func _is_endless(token_id: StringName) -> bool:
	var token_node := _get_visual_node(token_id)
	return token_node != null and bool(token_node.get_meta(ENDLESS_SUPPLY_META, false))


func _add_copy_to_tray(token_id: StringName, tray_id: StringName, slot_index: int) -> void:
	var token_node := _get_visual_node(token_id)
	var tray_node := _get_visual_node(tray_id)
	var copy := Node3D.new()
	(_tray_copies_by_id[tray_id] as Array).append(copy)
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


func _remove_last_copy(tray_id: StringName) -> void:
	var copy := (_tray_copies_by_id[tray_id] as Array).pop_back() as Node3D
	if is_instance_valid(copy):
		copy.free()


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
	if token_node == null or _is_endless(token_id):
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


func record_custom_step(object_id: StringName, action_key: StringName, detail_text: String) -> int:
	return _record_interaction_order(object_id, action_key, detail_text)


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
	if slot.visual_root != null:
		_set_counter_label_text(
			slot.visual_root.get_node_or_null(^"CountPlate") as Node3D, value_text
		)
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
