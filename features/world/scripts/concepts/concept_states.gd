class_name ConceptInteractionRegistry
extends RefCounted

## Owns registration, concept-level player actions, runtime state updates,
## state-table capture, and dynamic visual-adapter dispatch for world objects
## that represent programming concepts.
##
## Seam contract for visual adapters:
## Any Object implementing `apply_concept_snapshot(snapshot: ConceptObjectSnapshot)`
## can bind to an `object_id` via `bind_concept_adapter()`. Binding pushes the
## current snapshot immediately so late-loaded 3D assets stay synchronized.
##
## Integration with BLS-32:
## Optionally attach a `WorldInteractionRegistry` so registered concept objects
## mirror into the interaction indicator registry and player actions respect
## `LOCKED` / `IN_USE` / execution-lock states. Programmatic updates via
## `apply_runtime_value()` still succeed during execution lock for live tracing.

signal concept_object_registered(snapshot: ConceptObjectSnapshot)
signal concept_object_unregistered(object_id: StringName)
signal concept_state_changed(snapshot: ConceptObjectSnapshot, previous_value: Variant)
signal concept_action_performed(snapshot: ConceptObjectSnapshot, action: int)
signal concept_action_rejected(object_id: StringName, action: int, reason: String)

enum InteractionAction {
	INSPECT,
	SET_VALUE,
	INCREMENT,
	DECREMENT,
	TOGGLE_GATE,
	RESET_TO_INITIAL,
	TRIGGER_CONSOLE,
}

const ADAPTER_METHOD := &"apply_concept_snapshot"
const REASON_NOT_REGISTERED := "Concept object is not registered"
const REASON_IMMUTABLE := "Concept object is read-only"
const REASON_UNSUPPORTED_ACTION := "Action is not supported for this concept kind"
const REASON_INVALID_VALUE := "Value does not match expected concept type"
const REASON_OUT_OF_BOUNDS := "Counter value is out of bounds"
const REASON_INTERACTION_LOCKED := "Object interaction is currently locked"
const REASON_INTERACTION_IN_USE := "Object is currently in use"

var _snapshots_by_object_id: Dictionary = {}
var _object_ids_by_key: Dictionary = {}
var _adapters_bound: Dictionary = {}
var _interaction_registry: WorldInteractionRegistry = null


func _init(interaction_registry: WorldInteractionRegistry = null) -> void:
	_interaction_registry = interaction_registry


func attach_interaction_registry(interaction_registry: WorldInteractionRegistry) -> void:
	_interaction_registry = interaction_registry
	if _interaction_registry == null:
		return
	for key in _snapshots_by_object_id.keys():
		var snapshot := _snapshots_by_object_id[key] as ConceptObjectSnapshot
		_sync_with_interaction_registry(snapshot)


func get_interaction_registry() -> WorldInteractionRegistry:
	return _interaction_registry


func register_concept_object(snapshot: ConceptObjectSnapshot) -> bool:
	if snapshot == null:
		return false
	if snapshot.object_id == &"" or snapshot.concept_key == &"":
		return false
	if not ConceptObjectSnapshot.is_valid_kind(snapshot.concept_kind):
		return false
	if _snapshots_by_object_id.has(snapshot.object_id):
		return false
	if _object_ids_by_key.has(snapshot.concept_key):
		return false

	var stored_snapshot := snapshot.duplicate_with_value(snapshot.value_current)
	_snapshots_by_object_id[stored_snapshot.object_id] = stored_snapshot
	_object_ids_by_key[stored_snapshot.concept_key] = stored_snapshot.object_id
	_sync_with_interaction_registry(stored_snapshot)
	concept_object_registered.emit(stored_snapshot)
	return true


func unregister_concept_object(object_id: StringName) -> bool:
	if not _snapshots_by_object_id.has(object_id):
		return false

	var snapshot := _snapshots_by_object_id[object_id] as ConceptObjectSnapshot
	_snapshots_by_object_id.erase(object_id)
	_object_ids_by_key.erase(snapshot.concept_key)
	_adapters_bound.erase(object_id)
	concept_object_unregistered.emit(object_id)
	return true


func clear_all() -> void:
	var ids := get_object_ids()
	for object_id in ids:
		unregister_concept_object(object_id)


func has_concept_object(object_id: StringName) -> bool:
	return _snapshots_by_object_id.has(object_id)


func has_concept_key(concept_key: StringName) -> bool:
	return _object_ids_by_key.has(concept_key)


func get_object_ids() -> Array[StringName]:
	var object_ids: Array[StringName] = []
	for key in _snapshots_by_object_id.keys():
		object_ids.append(key as StringName)
	return object_ids


func get_concept_snapshot(object_id: StringName) -> ConceptObjectSnapshot:
	if not _snapshots_by_object_id.has(object_id):
		return null
	return _snapshots_by_object_id[object_id] as ConceptObjectSnapshot


func get_concept_snapshot_by_key(concept_key: StringName) -> ConceptObjectSnapshot:
	if not _object_ids_by_key.has(concept_key):
		return null
	var object_id := _object_ids_by_key[concept_key] as StringName
	return get_concept_snapshot(object_id)


func get_all_snapshots() -> Array[ConceptObjectSnapshot]:
	var snapshots: Array[ConceptObjectSnapshot] = []
	for key in _snapshots_by_object_id.keys():
		snapshots.append(_snapshots_by_object_id[key] as ConceptObjectSnapshot)
	return snapshots


func capture_state_table() -> Dictionary:
	var state_table: Dictionary = {}
	for key in _snapshots_by_object_id.keys():
		var snapshot := _snapshots_by_object_id[key] as ConceptObjectSnapshot
		state_table[snapshot.concept_key] = snapshot.value_current
	return state_table


func perform_player_action(object_id: StringName, action: int, payload: Variant = null) -> bool:
	var snapshot := get_concept_snapshot(object_id)
	if snapshot == null:
		concept_action_rejected.emit(object_id, action, REASON_NOT_REGISTERED)
		return false

	var lock_error := _check_interaction_lock(object_id)
	if not lock_error.is_empty():
		concept_action_rejected.emit(object_id, action, lock_error)
		return false

	var handled := false
	match action:
		InteractionAction.INSPECT:
			concept_action_performed.emit(snapshot, action)
			handled = true
		InteractionAction.TRIGGER_CONSOLE:
			handled = _handle_trigger_console(snapshot, action)
		InteractionAction.SET_VALUE:
			handled = _handle_set_value(snapshot, action, payload)
		InteractionAction.INCREMENT:
			handled = _handle_counter_step(snapshot, action, 1 if payload == null else int(payload))
		InteractionAction.DECREMENT:
			handled = _handle_counter_step(
				snapshot, action, -1 if payload == null else -int(payload)
			)
		InteractionAction.TOGGLE_GATE:
			handled = _handle_toggle_gate(snapshot, action)
		InteractionAction.RESET_TO_INITIAL:
			handled = _handle_reset_to_initial(snapshot, action)
		_:
			concept_action_rejected.emit(object_id, action, REASON_UNSUPPORTED_ACTION)
	return handled


func apply_runtime_value(concept_key: StringName, next_value: Variant, force: bool = false) -> bool:
	var snapshot := get_concept_snapshot_by_key(concept_key)
	if snapshot == null:
		return false
	if not snapshot.is_mutable and not force:
		return false
	if not _is_value_compatible(snapshot, next_value):
		return false
	if (
		snapshot.concept_kind == ConceptObjectSnapshot.ConceptKind.COUNTER
		and not _is_within_counter_bounds(snapshot, int(next_value))
	):
		return false

	_commit_value_change(snapshot, next_value)
	return true


func reset_all_concepts() -> void:
	for key in _snapshots_by_object_id.keys():
		var snapshot := _snapshots_by_object_id[key] as ConceptObjectSnapshot
		if snapshot.value_current != snapshot.value_initial:
			_commit_value_change(snapshot, snapshot.value_initial)


func bind_concept_adapter(object_id: StringName, adapter: Object) -> bool:
	if not _snapshots_by_object_id.has(object_id):
		return false
	if adapter == null or not adapter.has_method(ADAPTER_METHOD):
		return false

	_adapters_bound[object_id] = adapter
	_dispatch_to_adapter(object_id, get_concept_snapshot(object_id))
	return true


func unbind_concept_adapter(object_id: StringName) -> void:
	_adapters_bound.erase(object_id)


func _handle_trigger_console(snapshot: ConceptObjectSnapshot, action: int) -> bool:
	if snapshot.concept_kind != ConceptObjectSnapshot.ConceptKind.CONTROL_CONSOLE:
		concept_action_rejected.emit(snapshot.object_id, action, REASON_UNSUPPORTED_ACTION)
		return false
	concept_action_performed.emit(snapshot, action)
	return true


func _handle_reset_to_initial(snapshot: ConceptObjectSnapshot, action: int) -> bool:
	if not snapshot.is_mutable:
		concept_action_rejected.emit(snapshot.object_id, action, REASON_IMMUTABLE)
		return false
	var updated := _commit_value_change(snapshot, snapshot.value_initial)
	concept_action_performed.emit(updated, action)
	return true


func _handle_set_value(snapshot: ConceptObjectSnapshot, action: int, payload: Variant) -> bool:
	if snapshot.concept_kind == ConceptObjectSnapshot.ConceptKind.CONTROL_CONSOLE:
		concept_action_rejected.emit(snapshot.object_id, action, REASON_UNSUPPORTED_ACTION)
		return false
	if not snapshot.is_mutable:
		concept_action_rejected.emit(snapshot.object_id, action, REASON_IMMUTABLE)
		return false
	if not _is_value_compatible(snapshot, payload):
		concept_action_rejected.emit(snapshot.object_id, action, REASON_INVALID_VALUE)
		return false
	if (
		snapshot.concept_kind == ConceptObjectSnapshot.ConceptKind.COUNTER
		and not _is_within_counter_bounds(snapshot, int(payload))
	):
		concept_action_rejected.emit(snapshot.object_id, action, REASON_OUT_OF_BOUNDS)
		return false

	var updated := _commit_value_change(snapshot, payload)
	concept_action_performed.emit(updated, action)
	return true


func _handle_counter_step(snapshot: ConceptObjectSnapshot, action: int, delta: int) -> bool:
	if snapshot.concept_kind != ConceptObjectSnapshot.ConceptKind.COUNTER:
		concept_action_rejected.emit(snapshot.object_id, action, REASON_UNSUPPORTED_ACTION)
		return false
	if not snapshot.is_mutable:
		concept_action_rejected.emit(snapshot.object_id, action, REASON_IMMUTABLE)
		return false

	var next_value := int(snapshot.value_current) + delta
	if not _is_within_counter_bounds(snapshot, next_value):
		concept_action_rejected.emit(snapshot.object_id, action, REASON_OUT_OF_BOUNDS)
		return false

	var updated := _commit_value_change(snapshot, next_value)
	concept_action_performed.emit(updated, action)
	return true


func _handle_toggle_gate(snapshot: ConceptObjectSnapshot, action: int) -> bool:
	if snapshot.concept_kind != ConceptObjectSnapshot.ConceptKind.GATE:
		concept_action_rejected.emit(snapshot.object_id, action, REASON_UNSUPPORTED_ACTION)
		return false
	if not snapshot.is_mutable:
		concept_action_rejected.emit(snapshot.object_id, action, REASON_IMMUTABLE)
		return false

	var next_open := not bool(snapshot.value_current)
	var updated := _commit_value_change(snapshot, next_open)
	concept_action_performed.emit(updated, action)
	return true


func _check_interaction_lock(object_id: StringName) -> String:
	if _interaction_registry == null:
		return ""
	var indicator_snapshot := _interaction_registry.get_indicator_snapshot(object_id)
	if indicator_snapshot == null:
		return ""
	if indicator_snapshot.indicator_state == InteractionIndicatorSnapshot.IndicatorState.LOCKED:
		if not indicator_snapshot.lock_reason.is_empty():
			return indicator_snapshot.lock_reason
		return REASON_INTERACTION_LOCKED
	if indicator_snapshot.indicator_state == InteractionIndicatorSnapshot.IndicatorState.IN_USE:
		return REASON_INTERACTION_IN_USE
	return ""


func _is_value_compatible(snapshot: ConceptObjectSnapshot, candidate: Variant) -> bool:
	var candidate_type := typeof(candidate)
	if snapshot.concept_kind == ConceptObjectSnapshot.ConceptKind.GATE:
		return candidate_type == TYPE_BOOL
	if snapshot.concept_kind == ConceptObjectSnapshot.ConceptKind.COUNTER:
		return candidate_type == TYPE_INT

	var is_compatible := true
	match snapshot.value_type.to_lower():
		"int":
			is_compatible = candidate_type == TYPE_INT
		"float":
			is_compatible = candidate_type == TYPE_FLOAT or candidate_type == TYPE_INT
		"bool":
			is_compatible = candidate_type == TYPE_BOOL
		"string", "str":
			is_compatible = candidate_type == TYPE_STRING
	return is_compatible


func _is_within_counter_bounds(snapshot: ConceptObjectSnapshot, value: int) -> bool:
	if snapshot.metadata.has("min") and value < int(snapshot.metadata["min"]):
		return false
	if snapshot.metadata.has("max") and value > int(snapshot.metadata["max"]):
		return false
	return true


func _commit_value_change(
	snapshot: ConceptObjectSnapshot, next_value: Variant
) -> ConceptObjectSnapshot:
	var previous_value: Variant = snapshot.value_current
	var updated_snapshot := snapshot.duplicate_with_value(next_value)
	_snapshots_by_object_id[updated_snapshot.object_id] = updated_snapshot
	_dispatch_to_adapter(updated_snapshot.object_id, updated_snapshot)
	concept_state_changed.emit(updated_snapshot, previous_value)
	return updated_snapshot


func _sync_with_interaction_registry(snapshot: ConceptObjectSnapshot) -> void:
	if _interaction_registry == null:
		return
	if _interaction_registry.has_object(snapshot.object_id):
		return
	var label_resolved := (
		snapshot.display_label
		if not snapshot.display_label.is_empty()
		else String(snapshot.concept_key)
	)
	var verb := ConceptObjectSnapshot.default_prompt_verb_for_kind(snapshot.concept_kind)
	_interaction_registry.register_object(snapshot.object_id, label_resolved, verb)


func _dispatch_to_adapter(object_id: StringName, snapshot: ConceptObjectSnapshot) -> void:
	if not _adapters_bound.has(object_id):
		return
	var adapter: Object = _adapters_bound[object_id]
	if not is_instance_valid(adapter):
		_adapters_bound.erase(object_id)
		return
	adapter.call(ADAPTER_METHOD, snapshot)
