class_name RoomFocusTargets
extends RefCounted

## Focus rules the floor pickers share for RoomConceptActions trays.


## The nearest tray of the held piece's kind within max_reach, so a held piece goes to
## its own container even when aimed at a nearer prop or another shelf row. An aimed
## held endless supply still wins, so the piece can be put back.
static func find_held_kind_tray(
	room: RoomConceptActions, aimed_id: StringName, reach_of: Callable, max_reach: float
) -> StringName:
	var kind := room._get_held_token_kind()
	if kind.is_empty() or room._held_token_ids.has(aimed_id):
		return &""
	var best_id: StringName = &""
	var best_reach := INF
	for tray_id: StringName in room._tray_kinds_by_id:
		if (
			TokenAndTrayActions.tray_kind(room, tray_id) != kind
			or not room.is_object_focusable(tray_id)
		):
			continue
		var slot := room._slots_by_id.get(tray_id) as InteractableObjectSlot
		if slot == null or not is_instance_valid(slot):
			continue
		var reach := float(reach_of.call(slot))
		if reach <= max_reach and reach < best_reach:
			best_reach = reach
			best_id = tray_id
	return best_id


## Rows of one shelf share a footprint, so aim cannot tell them apart: an empty hand
## takes back from the row that was filled most recently.
static func pick_stacked_row(room: RoomConceptActions, object_id: StringName) -> StringName:
	if room.get_held_token_id() != &"" or not room._tray_kinds_by_id.has(object_id):
		return object_id
	var steps := room._recorded_steps
	for index in range(steps.size() - 1, -1, -1):
		var tray_id: StringName = steps[index].get("object_id", &"")
		if (
			steps[index].get("action") == &"place_token"
			and room.get_tray_token_count(tray_id) > 0
			and _shares_footprint(room, tray_id, object_id)
		):
			return tray_id
	return object_id


static func _shares_footprint(
	room: RoomConceptActions, first_id: StringName, second_id: StringName
) -> bool:
	var first := room._get_visual_node(first_id)
	var second := room._get_visual_node(second_id)
	if first == null or second == null or not first.is_inside_tree() or not second.is_inside_tree():
		return first_id == second_id
	var offset := first.global_position - second.global_position
	return Vector2(offset.x, offset.z).is_zero_approx()


## Aiming straight at a held endless supply selects it so the piece can be put back;
## the nearest-piece fallback keeps using is_object_focusable.
static func is_aimable(room: RoomConceptActions, object_id: StringName) -> bool:
	if room._held_token_ids.has(object_id) and TokenAndTrayActions.is_endless(room, object_id):
		return true
	return room.is_object_focusable(object_id)
