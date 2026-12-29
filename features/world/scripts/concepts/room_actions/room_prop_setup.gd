class_name RoomPropSetup
extends RefCounted

## Classifies interactive 3D props on a floor into gameplay roles and registers
## their starting concept entries inside ConceptInteractionRegistry.

const CONCEPT_KIND := ConceptObjectSnapshot.ConceptKind


static func classify_prop(object_id: StringName, prop_node: Node3D) -> int:
	var id_lower := String(object_id).to_lower()
	var scene_file := prop_node.scene_file_path.get_file().to_lower() if prop_node != null else ""

	if id_lower.contains("token") or scene_file.contains("token"):
		return RoomConceptActions.PropRole.TOKEN
	if id_lower.contains("tray") or scene_file == "paper_tray.tscn":
		return RoomConceptActions.PropRole.TRAY
	if id_lower.contains("visitor_chair") or scene_file == "visitor_chair.tscn":
		return RoomConceptActions.PropRole.COUNTABLE
	if id_lower.contains("counter") or scene_file == "numeric_counter.tscn":
		return RoomConceptActions.PropRole.COUNTER_DISPLAY
	if id_lower.contains("gate") or id_lower.contains("reader"):
		return RoomConceptActions.PropRole.GATE
	if id_lower.contains("board") or scene_file == "display_board.tscn":
		return RoomConceptActions.PropRole.INFO_BOARD
	return RoomConceptActions.PropRole.NONE


static func register_role_concept(
	actions: RoomConceptActions, slot: InteractableObjectSlot, role: int
) -> void:
	var object_id := slot.object_id
	var prop_node := slot.visual_root
	var registry := actions._concept_registry

	match role:
		RoomConceptActions.PropRole.TOKEN:
			var kind := RoomActionHistory.extract_kind_prefix(object_id, "token")
			actions._token_kinds_by_id[object_id] = kind
			if prop_node != null:
				actions._token_home_parents[object_id] = prop_node.get_parent()
				actions._token_home_transforms[object_id] = prop_node.transform
			registry.register_concept_object(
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
		RoomConceptActions.PropRole.TRAY:
			var kind := RoomActionHistory.extract_kind_prefix(object_id, "tray")
			var variable_key := RoomActionHistory.pluralize_kind(kind)
			actions._tray_kinds_by_id[object_id] = kind
			actions._tray_variable_keys_by_id[object_id] = variable_key
			actions._tray_tokens_by_id[object_id] = []
			registry.register_concept_object(
				ConceptObjectSnapshot.new(
					object_id,
					CONCEPT_KIND.VARIABLE,
					variable_key,
					slot.object_label,
					"int",
					0,
					true,
					0,
					{"tray_kind": kind}
				)
			)
			actions._apply_value_display(object_id, "0")
		RoomConceptActions.PropRole.COUNTABLE:
			var group_key := &"chairs"
			var group_object_id := &"group_chairs"
			actions._countable_group_by_id[object_id] = group_key
			if not registry.has_concept_key(group_key):
				registry.register_concept_object(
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
		RoomConceptActions.PropRole.COUNTER_DISPLAY:
			if prop_node != null:
				actions._display_counters.append(prop_node)
				RoomActionHistory.set_counter_label_text(prop_node, "0")
			if not registry.has_concept_object(object_id):
				var counter_key := object_id
				if String(object_id).to_lower() != "numeric_counter":
					var inferred := RoomActionHistory.pluralize_kind(
						RoomActionHistory.extract_kind_prefix(object_id, "counter")
					)
					if not registry.has_concept_key(inferred):
						counter_key = inferred
				registry.register_concept_object(
					ConceptObjectSnapshot.new(
						object_id,
						CONCEPT_KIND.COUNTER,
						counter_key,
						slot.object_label,
						"int",
						0,
						true,
						0,
						{"min": 0}
					)
				)
		RoomConceptActions.PropRole.GATE:
			registry.register_concept_object(
				ConceptObjectSnapshot.new(
					object_id, CONCEPT_KIND.GATE, object_id, slot.object_label, "bool", false, true
				)
			)
		RoomConceptActions.PropRole.INFO_BOARD:
			registry.register_concept_object(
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
