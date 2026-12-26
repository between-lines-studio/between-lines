class_name WorldFloorStateBinder
extends RefCounted

## Dynamically binds ObjectStateVisualSlot + ObjectStateVisualDisplay to office
## props on any loaded floor so BLS-31 works uniformly across all levels without
## hardcoded scene paths. Reuses BLS-32 InteractableObjectSlot IDs when provided.

const DEFAULT_BADGE_HEIGHT := 1.9


func bind_floor_from_interactables(
	interactable_slots: Array[InteractableObjectSlot], visualizer: ObjectStateVisualizer
) -> Array[ObjectStateVisualSlot]:
	var state_slots: Array[ObjectStateVisualSlot] = []
	if visualizer == null:
		return state_slots

	for interactable in interactable_slots:
		if not is_instance_valid(interactable) or interactable.visual_root == null:
			continue
		var slot := _attach_state_slot(
			interactable.visual_root, interactable.object_id, interactable.object_label, visualizer
		)
		if slot != null:
			state_slots.append(slot)
	return state_slots


func _attach_state_slot(
	prop_node: Node3D,
	object_id: StringName,
	object_label: String,
	visualizer: ObjectStateVisualizer
) -> ObjectStateVisualSlot:
	var slot := ObjectStateVisualSlot.new()
	slot.name = "RuntimeStateVisualSlot"
	slot.object_id = object_id
	slot.concept_key = _infer_concept_key(object_id)
	slot.object_label = object_label
	slot.initial_value_text = "0"
	slot.visual_root = prop_node
	prop_node.add_child(slot)

	var display := ObjectStateVisualDisplay.new()
	display.name = "StateVisualDisplay"
	display.state_slot = slot
	display.badge_height = DEFAULT_BADGE_HEIGHT
	slot.add_child(display)

	if not slot.bind_to_visualizer(visualizer):
		slot.queue_free()
		return null
	return slot


func _infer_concept_key(object_id: StringName) -> StringName:
	var key := String(object_id).to_lower()
	if key.contains("counter") or key.contains("board"):
		return &"variable"
	if key.contains("tray") or key.contains("box") or key.contains("stack"):
		return &"storage"
	if key.contains("token") or key.contains("badge"):
		return &"token"
	return &"object"
