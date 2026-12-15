class_name InteractableObjectSlot
extends Node3D

## Drop-in Node3D adapter that connects any world prop or future Blender .glb
## scene to WorldInteractionRegistry by `object_id`.
##
## Usage for future 3D assets:
## 1. Place an InteractableObjectSlot in the office scene and set `object_id`
##    and `object_label`.
## 2. Attach any .glb mesh instance as a child (optionally assigning `visual_root`).
## 3. Connect visual highlight/billboard scripts to `indicator_visual_updated`.
## 4. Call `bind_to_registry(registry)` from the level or world controller.

signal indicator_visual_updated(snapshot: InteractionIndicatorSnapshot)

@export var object_id: StringName = &""
@export var object_label: String = ""
@export var prompt_action_verb: String = "Interact"
@export var prompt_input_hint: String = "E"
@export var visual_root: Node3D

var _registry_bound: WorldInteractionRegistry = null
var _snapshot_latest: InteractionIndicatorSnapshot = null


func _exit_tree() -> void:
	unbind_from_registry()


func bind_to_registry(registry: WorldInteractionRegistry) -> bool:
	if registry == null or object_id == &"":
		return false

	if _registry_bound != null and _registry_bound != registry:
		unbind_from_registry()

	if not registry.has_object(object_id):
		var label_resolved := object_label if not object_label.is_empty() else String(object_id)
		var registered := registry.register_object(
			object_id, label_resolved, prompt_action_verb, prompt_input_hint
		)
		if not registered:
			return false

	_registry_bound = registry
	return registry.bind_indicator_adapter(object_id, self)


func unbind_from_registry() -> void:
	if _registry_bound != null and object_id != &"":
		_registry_bound.unbind_indicator_adapter(object_id)
	_registry_bound = null


func apply_indicator_snapshot(snapshot: InteractionIndicatorSnapshot) -> void:
	_snapshot_latest = snapshot
	indicator_visual_updated.emit(snapshot)


func get_last_indicator_snapshot() -> InteractionIndicatorSnapshot:
	return _snapshot_latest
