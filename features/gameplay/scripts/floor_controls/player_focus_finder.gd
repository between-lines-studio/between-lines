class_name PlayerFocusFinder
extends RefCounted

## Finds the nearest focusable interactive object in front of or near the player
## using a front-facing physics raycast with proximity + facing-angle fallback.

const INTERACTION_RANGE_METERS := 0.5
const FALLBACK_OBJECT_RADIUS := 0.55
const FORWARD_RAY_LENGTH := 1.6
const FRONT_PRIORITY_BIAS := 0.45


static func find_nearest_slot_id(
	world_3d: World3D,
	origin: Vector3,
	facing_dir: Vector2,
	slots_bound: Array[InteractableObjectSlot],
	concept_actions: RoomConceptActions
) -> StringName:
	var front_ray_id := _raycast_front_slot_id(
		world_3d, origin, facing_dir, slots_bound, concept_actions
	)
	if front_ray_id != &"":
		return front_ray_id

	var best_id: StringName = &""
	var best_score := INF
	for slot in slots_bound:
		if not is_instance_valid(slot) or not concept_actions.is_object_focusable(slot.object_id):
			continue
		var clearance := _measure_horizontal_clearance(slot, origin)
		if clearance > INTERACTION_RANGE_METERS:
			continue
		var to_slot := Vector2(slot.global_position.x - origin.x, slot.global_position.z - origin.z)
		var facing_dot := (
			to_slot.normalized().dot(facing_dir) if to_slot.length_squared() > 0.0001 else 1.0
		)
		var score := clearance - facing_dot * FRONT_PRIORITY_BIAS
		if score < best_score:
			best_score = score
			best_id = slot.object_id
	return best_id


static func compute_world_aabb(root: Node3D) -> AABB:
	var has_bounds := false
	var merged := AABB()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		if current is VisualInstance3D:
			var visual := current as VisualInstance3D
			var world_aabb := visual.global_transform * visual.get_aabb()
			merged = world_aabb if not has_bounds else merged.merge(world_aabb)
			has_bounds = true
		for child in current.get_children():
			stack.append(child)
	return merged if has_bounds else AABB()


static func _raycast_front_slot_id(
	world_3d: World3D,
	origin: Vector3,
	facing_dir: Vector2,
	slots_bound: Array[InteractableObjectSlot],
	concept_actions: RoomConceptActions
) -> StringName:
	if world_3d == null:
		return &""
	var forward_3d := Vector3(facing_dir.x, 0.0, facing_dir.y)
	if forward_3d.length_squared() <= 0.0001:
		return &""
	var space_state := world_3d.direct_space_state
	for ray_height in [0.75, 0.35]:
		var ray_from := origin + Vector3(0.0, ray_height, 0.0)
		var ray_to := ray_from + forward_3d * FORWARD_RAY_LENGTH
		var query := PhysicsRayQueryParameters3D.create(ray_from, ray_to)
		query.collide_with_bodies = true
		query.collide_with_areas = true
		var hit := space_state.intersect_ray(query)
		if hit.is_empty():
			continue
		var slot := _find_bound_slot_for_node(hit.get("collider") as Node, slots_bound)
		if (
			slot != null
			and concept_actions.is_object_focusable(slot.object_id)
			and _measure_horizontal_clearance(slot, origin) <= INTERACTION_RANGE_METERS + 0.35
		):
			return slot.object_id
	return &""


static func _find_bound_slot_for_node(
	node: Node, slots_bound: Array[InteractableObjectSlot]
) -> InteractableObjectSlot:
	var current := node
	while current != null:
		for slot in slots_bound:
			if is_instance_valid(slot) and (slot == current or slot.visual_root == current):
				return slot
		current = current.get_parent()
	return null


static func _measure_horizontal_clearance(slot: InteractableObjectSlot, origin: Vector3) -> float:
	var bounds := (
		compute_world_aabb(slot.visual_root)
		if slot.visual_root != null and is_instance_valid(slot.visual_root)
		else AABB()
	)
	if bounds.size == Vector3.ZERO:
		var center_offset := Vector2(
			slot.global_position.x - origin.x, slot.global_position.z - origin.z
		)
		return maxf(center_offset.length() - FALLBACK_OBJECT_RADIUS, 0.0)
	var clamped_x := clampf(origin.x, bounds.position.x, bounds.end.x)
	var clamped_z := clampf(origin.z, bounds.position.z, bounds.end.z)
	return Vector2(origin.x - clamped_x, origin.z - clamped_z).length()
