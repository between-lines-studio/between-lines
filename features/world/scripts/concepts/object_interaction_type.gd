class_name ObjectInteractionType
extends RefCounted

## Explicit interaction-type classification for every interactable office object
## across all floors, determining whether an object opens a numeric input UI,
## checks/counts only, checks and contains removable items, can be picked up,
## toggles a gate, or triggers RUN execution.

enum InteractionType {
	NONE,
	INPUT_NEEDED,
	CHECK_ONLY,
	CHECK_AND_CONTAIN,
	REMOVABLE,
	STACKABLE,
	TOGGLE_GATE,
	GROUP_COUNT,
	RUN_TRIGGER,
}


static func classify(object_id: StringName, prop_node: Node3D = null) -> int:
	var id_lower := String(object_id).to_lower()
	var scene_file := prop_node.scene_file_path.get_file().to_lower() if prop_node != null else ""

	if id_lower == "run_console" or scene_file == "run_console.tscn":
		return InteractionType.RUN_TRIGGER
	if prop_node != null:
		if (
			prop_node.has_meta(RoomConceptActions.HOLDS_META)
			or prop_node.has_meta(RoomPropStock.SPARES_META)
		):
			return InteractionType.CHECK_AND_CONTAIN
		if prop_node.has_meta(RoomConceptActions.TOKEN_KIND_META):
			return InteractionType.REMOVABLE
	if id_lower == "numeric_counter":
		return InteractionType.CHECK_ONLY
	if id_lower.contains("counter") or scene_file == "numeric_counter.tscn":
		return InteractionType.INPUT_NEEDED
	if (
		id_lower.contains("tray")
		or id_lower.ends_with("_bin")
		or id_lower.begins_with("box_")
		or id_lower == "base_tile"
		or scene_file in ["paper_tray.tscn", "storage_bin.tscn", "cardboard_box.tscn"]
	):
		return InteractionType.CHECK_AND_CONTAIN
	if (
		id_lower.contains("token")
		or id_lower.begins_with("sign_in_card")
		or id_lower.begins_with("form_")
		or id_lower.begins_with("item_")
		or scene_file.contains("token")
		or scene_file in ["record_card.tscn", "job_card.tscn"]
	):
		return InteractionType.REMOVABLE
	if id_lower.contains("gate") or id_lower.contains("reader"):
		return InteractionType.TOGGLE_GATE
	if id_lower.contains("chair") or scene_file == "visitor_chair.tscn":
		return InteractionType.GROUP_COUNT
	if id_lower.contains("board") or scene_file == "display_board.tscn":
		return InteractionType.CHECK_ONLY
	return InteractionType.NONE


static func classify_purposes(object_id: StringName, prop_node: Node3D = null) -> Array[int]:
	var primary := classify(object_id, prop_node)
	if primary == InteractionType.NONE:
		return []
	if primary == InteractionType.REMOVABLE:
		return [InteractionType.REMOVABLE, InteractionType.STACKABLE]
	return [primary]


static func has_purpose(object_id: StringName, purpose: int, prop_node: Node3D = null) -> bool:
	return classify_purposes(object_id, prop_node).has(purpose)


static func is_input_needed(object_id: StringName, prop_node: Node3D = null) -> bool:
	return classify(object_id, prop_node) == InteractionType.INPUT_NEEDED


static func is_group_count(object_id: StringName, prop_node: Node3D = null) -> bool:
	return classify(object_id, prop_node) == InteractionType.GROUP_COUNT


static func get_type_name(interaction_type: int) -> String:
	match interaction_type:
		InteractionType.INPUT_NEEDED:
			return "input_needed"
		InteractionType.CHECK_ONLY:
			return "check_only"
		InteractionType.CHECK_AND_CONTAIN:
			return "check_and_contain"
		InteractionType.REMOVABLE:
			return "removable"
		InteractionType.STACKABLE:
			return "stackable"
		InteractionType.TOGGLE_GATE:
			return "toggle_gate"
		InteractionType.GROUP_COUNT:
			return "group_count"
		InteractionType.RUN_TRIGGER:
			return "run_trigger"
		_:
			return "none"
