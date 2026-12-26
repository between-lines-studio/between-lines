class_name WorldFloorInteractableBinder
extends RefCounted

## Dynamically discovers interactable props in any loaded floor scene and binds
## them to WorldInteractionRegistry with InteractableObjectSlot + fading outline
## visuals, avoiding per-level hardcoding.
##
## Binding priority:
## 1. Explicit `InteractableObjectSlot` nodes already placed in the floor.
## 2. `FloorObjectConfig.interactive_objects` (`Array[NodePath]`) when present
##    and non-empty on the floor root.
## 3. Fallback: nodes in group `"interactable"` or world object scenes under
##    `features/world/scenes/objects/` (excluding flat floor decals).

const INTERACTABLE_GROUP := &"interactable"
const OBJECT_LABEL_META := &"object_label"
const OBJECT_SCENES_PREFIX := "res://features/world/scenes/objects/"

const EXCLUDED_FLOOR_DECAL_FILENAMES: Array[String] = [
	"rug.tscn",
	"floor_arrow.tscn",
]

const DEFAULT_OUTLINE_THICKNESS := 0.035
const DEFAULT_PROMPT_HEIGHT := 1.45


func bind_floor_root(
	floor_root: Node, registry: WorldInteractionRegistry
) -> Array[InteractableObjectSlot]:
	var slots_bound: Array[InteractableObjectSlot] = []
	if floor_root == null or registry == null:
		return slots_bound

	var claimed_nodes: Dictionary = {}
	_collect_explicit_slots(floor_root, registry, slots_bound, claimed_nodes)
	if _bind_configured_object_paths(floor_root, registry, slots_bound, claimed_nodes):
		return slots_bound

	_bind_discovered_props(floor_root, registry, slots_bound, claimed_nodes)
	return slots_bound


func _bind_configured_object_paths(
	floor_root: Node,
	registry: WorldInteractionRegistry,
	slots_bound: Array[InteractableObjectSlot],
	claimed_nodes: Dictionary
) -> bool:
	var configured_variant: Variant = floor_root.get(&"interactive_objects")
	if not (configured_variant is Array):
		return false
	var configured_paths := configured_variant as Array
	if configured_paths.is_empty():
		return false

	for path_item in configured_paths:
		var node_path := NodePath(path_item)
		var target := floor_root.get_node_or_null(node_path)
		if target == null or claimed_nodes.has(target) or not (target is Node3D):
			continue
		var prop_node := target as Node3D
		var slot := _attach_runtime_slot(prop_node, registry)
		if slot != null:
			slots_bound.append(slot)
			claimed_nodes[prop_node] = true
	return true


func _collect_explicit_slots(
	node: Node,
	registry: WorldInteractionRegistry,
	slots_bound: Array[InteractableObjectSlot],
	claimed_nodes: Dictionary
) -> void:
	if node is InteractableObjectSlot:
		var slot := node as InteractableObjectSlot
		if slot.bind_to_registry(registry):
			_ensure_indicator_visual(slot)
			slots_bound.append(slot)
			claimed_nodes[slot] = true
			if slot.visual_root != null:
				claimed_nodes[slot.visual_root] = true
		return

	for child in node.get_children():
		_collect_explicit_slots(child, registry, slots_bound, claimed_nodes)


func _bind_discovered_props(
	node: Node,
	registry: WorldInteractionRegistry,
	slots_bound: Array[InteractableObjectSlot],
	claimed_nodes: Dictionary
) -> void:
	if claimed_nodes.has(node):
		return

	if node is Node3D and _is_discoverable_interactable(node):
		var prop_node := node as Node3D
		var slot := _attach_runtime_slot(prop_node, registry)
		if slot != null:
			slots_bound.append(slot)
			claimed_nodes[prop_node] = true
			return

	for child in node.get_children():
		_bind_discovered_props(child, registry, slots_bound, claimed_nodes)


func _is_discoverable_interactable(node: Node) -> bool:
	if node.is_in_group(INTERACTABLE_GROUP):
		return true
	var scene_path := node.scene_file_path
	if not scene_path.begins_with(OBJECT_SCENES_PREFIX):
		return false
	return not EXCLUDED_FLOOR_DECAL_FILENAMES.has(scene_path.get_file())


func _attach_runtime_slot(
	prop_node: Node3D, registry: WorldInteractionRegistry
) -> InteractableObjectSlot:
	var object_id := _build_unique_object_id(prop_node, registry)
	var slot := InteractableObjectSlot.new()
	slot.name = "RuntimeInteractableSlot"
	slot.object_id = object_id
	slot.object_label = prop_node.get_meta(OBJECT_LABEL_META, _format_node_label(prop_node.name))
	slot.prompt_action_verb = "Inspect"
	slot.prompt_input_hint = "E"
	slot.visual_root = prop_node
	prop_node.add_child(slot)

	_ensure_indicator_visual(slot)
	if not slot.bind_to_registry(registry):
		slot.queue_free()
		return null
	return slot


func _ensure_indicator_visual(slot: InteractableObjectSlot) -> void:
	for child in slot.get_children():
		if child is InteractionIndicatorVisual:
			return
	var visual := InteractionIndicatorVisual.new()
	visual.name = "IndicatorVisual"
	visual.object_slot = slot
	visual.outline_thickness = DEFAULT_OUTLINE_THICKNESS
	visual.prompt_height = DEFAULT_PROMPT_HEIGHT
	slot.add_child(visual)


func _build_unique_object_id(prop_node: Node, registry: WorldInteractionRegistry) -> StringName:
	var base_id := String(prop_node.name).to_snake_case()
	if base_id.is_empty():
		base_id = "interactable_object"
	var candidate := StringName(base_id)
	var suffix := 2
	while registry.has_object(candidate):
		candidate = StringName("%s_%d" % [base_id, suffix])
		suffix += 1
	return candidate


func _format_node_label(raw_name: String) -> String:
	var spaced := raw_name.to_snake_case().replace("_", " ").strip_edges()
	var words := spaced.split(" ", false)
	var formatted: PackedStringArray = []
	for word in words:
		formatted.append(word.capitalize())
	return " ".join(formatted)
