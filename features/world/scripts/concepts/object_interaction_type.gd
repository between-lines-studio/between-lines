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
	TOGGLE_GATE,
	RUN_TRIGGER,
}


static func classify(object_id: StringName, prop_node: Node3D = null) -> int:
	var id_lower := String(object_id).to_lower()
	var scene_file := prop_node.scene_file_path.get_file().to_lower() if prop_node != null else ""

	if id_lower == "run_console" or scene_file == "run_console.tscn":
		return InteractionType.RUN_TRIGGER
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
	if (
		id_lower.contains("board")
		or id_lower.contains("chair")
		or scene_file in ["display_board.tscn", "visitor_chair.tscn"]
	):
		return InteractionType.CHECK_ONLY
	return InteractionType.NONE


static func is_input_needed(object_id: StringName, prop_node: Node3D = null) -> bool:
	return classify(object_id, prop_node) == InteractionType.INPUT_NEEDED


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
		InteractionType.TOGGLE_GATE:
			return "toggle_gate"
		InteractionType.RUN_TRIGGER:
			return "run_trigger"
		_:
			return "none"
