class_name ConceptObjectSlot
extends Node3D

## Drop-in Node3D adapter that connects any world prop or future Blender .glb
## scene to ConceptInteractionRegistry (BLS-29) and ObjectStateVisualizer (BLS-31)
## by `object_id` and `concept_key`.
##
## Usage for future 3D assets:
## 1. Place a ConceptObjectSlot in the office scene and configure `object_id`,
##    `concept_kind`, and `concept_key`.
## 2. Attach any .glb mesh instance as a child (optionally assigning `visual_root`
##    and `pip_camera_anchor`).
## 3. Optionally assign a sibling `interaction_slot` (BLS-32) to bind indicator
##    visuals and concept visuals together in one call.
## 4. Connect visual state scripts to `concept_visual_updated` and/or
##    `state_visual_updated`, then call `bind_to_registries()` / `bind_to_visualizer()`.

signal concept_visual_updated(snapshot: ConceptObjectSnapshot)
signal state_visual_updated(snapshot: ObjectStateSnapshot)

@export var object_id: StringName = &""
@export
var concept_kind: ConceptObjectSnapshot.ConceptKind = ConceptObjectSnapshot.ConceptKind.VARIABLE
@export var concept_key: StringName = &""
@export var display_label: String = ""
@export var object_label: String = ""
@export var value_type: String = "any"
@export var initial_value_text: String = ""
@export var is_mutable: bool = true
@export var visual_root: Node3D
@export var interaction_slot: InteractableObjectSlot
@export var pip_camera_anchor: Node3D

var _concept_registry_bound: ConceptInteractionRegistry = null
var _snapshot_latest: ConceptObjectSnapshot = null
var _visualizer_bound: ObjectStateVisualizer = null
var _state_snapshot_latest: ObjectStateSnapshot = null


func _exit_tree() -> void:
	unbind_from_registries()
	unbind_from_visualizer()


func bind_to_registries(
	concept_registry: ConceptInteractionRegistry,
	interaction_registry: WorldInteractionRegistry = null
) -> bool:
	if concept_registry == null or object_id == &"":
		return false

	if _concept_registry_bound != null and _concept_registry_bound != concept_registry:
		unbind_from_registries()

	if not concept_registry.has_concept_object(object_id):
		var key_resolved := concept_key if concept_key != &"" else object_id
		var label_resolved := (
			display_label if not display_label.is_empty() else String(key_resolved)
		)
		var snapshot := ConceptObjectSnapshot.new(
			object_id,
			concept_kind,
			key_resolved,
			label_resolved,
			value_type,
			_resolve_initial_value(),
			is_mutable
		)
		if not concept_registry.register_concept_object(snapshot):
			return false

	_concept_registry_bound = concept_registry
	var concept_bound := concept_registry.bind_concept_adapter(object_id, self)
	if not concept_bound:
		_concept_registry_bound = null
		return false

	var resolved_interaction_registry := interaction_registry
	if resolved_interaction_registry == null:
		resolved_interaction_registry = concept_registry.get_interaction_registry()
	if interaction_slot != null and resolved_interaction_registry != null:
		if interaction_slot.object_id == &"":
			interaction_slot.object_id = object_id
		interaction_slot.bind_to_registry(resolved_interaction_registry)

	return true


func unbind_from_registries() -> void:
	if _concept_registry_bound != null and object_id != &"":
		_concept_registry_bound.unbind_concept_adapter(object_id)
	_concept_registry_bound = null
	if interaction_slot != null:
		interaction_slot.unbind_from_registry()


func apply_concept_snapshot(snapshot: ConceptObjectSnapshot) -> void:
	_snapshot_latest = snapshot
	concept_visual_updated.emit(snapshot)


func get_last_concept_snapshot() -> ConceptObjectSnapshot:
	return _snapshot_latest


func bind_to_visualizer(visualizer: ObjectStateVisualizer) -> bool:
	if visualizer == null or object_id == &"":
		return false

	if _visualizer_bound != null and _visualizer_bound != visualizer:
		unbind_from_visualizer()

	if not visualizer.has_object(object_id):
		var label_resolved := (
			object_label
			if not object_label.is_empty()
			else (display_label if not display_label.is_empty() else String(object_id))
		)
		var registered := visualizer.register_object(
			object_id, label_resolved, concept_key, initial_value_text, initial_value_text
		)
		if not registered:
			return false

	_visualizer_bound = visualizer
	return visualizer.bind_visual_adapter(object_id, self)


func unbind_from_visualizer() -> void:
	if _visualizer_bound != null and object_id != &"":
		_visualizer_bound.unbind_visual_adapter(object_id)
	_visualizer_bound = null


func apply_object_state_snapshot(snapshot: ObjectStateSnapshot) -> void:
	_state_snapshot_latest = snapshot
	state_visual_updated.emit(snapshot)


func get_last_state_snapshot() -> ObjectStateSnapshot:
	return _state_snapshot_latest


func get_pip_focus_transform() -> Transform3D:
	if pip_camera_anchor != null:
		return (
			pip_camera_anchor.global_transform
			if pip_camera_anchor.is_inside_tree()
			else pip_camera_anchor.transform
		)
	return global_transform if is_inside_tree() else transform


func _resolve_initial_value() -> Variant:
	var trimmed := initial_value_text.strip_edges()
	if concept_kind == ConceptObjectSnapshot.ConceptKind.GATE:
		return trimmed.to_lower() == "true"
	if concept_kind == ConceptObjectSnapshot.ConceptKind.COUNTER:
		return int(trimmed) if trimmed.is_valid_int() else 0
	if concept_kind == ConceptObjectSnapshot.ConceptKind.CONTROL_CONSOLE:
		return initial_value_text if not initial_value_text.is_empty() else "ready"

	var resolved: Variant = initial_value_text
	match value_type.to_lower():
		"int":
			resolved = int(trimmed) if trimmed.is_valid_int() else 0
		"float":
			resolved = float(trimmed) if trimmed.is_valid_float() else 0.0
		"bool":
			resolved = trimmed.to_lower() == "true"
	return resolved
