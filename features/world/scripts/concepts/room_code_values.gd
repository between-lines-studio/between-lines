class_name RoomCodeValues
extends RefCounted

## Reads a room's concepts as code variables for the RUN check.

## Names the code variable a placed object holds: a String, or a Dictionary of challenge
## number to String for objects whose meaning changes per challenge.
const CODE_VARIABLE_META := &"code_variable"


## Code variable name -> value for every concept the player has used since the last reset.
static func read(room: RoomConceptActions, challenge_id: int) -> Dictionary:
	var values: Dictionary = {}
	for object_id: StringName in room._order_history_by_id:
		# A stock's spares count together, as its total.
		if room._spare_store_by_id.has(object_id):
			continue
		var snapshot := room._concept_registry.get_concept_snapshot(object_id)
		if snapshot == null:
			snapshot = room._concept_registry.get_concept_snapshot_by_key(
				_concept_key(room, object_id)
			)
		if snapshot != null and snapshot.concept_kind != ConceptObjectSnapshot.ConceptKind.TOKEN:
			values[variable_name(room, object_id, challenge_id)] = snapshot.value_current
	RoomPropStock.read_values(room, challenge_id, values)
	return values


static func variable_name(
	room: RoomConceptActions, object_id: StringName, challenge_id: int
) -> String:
	var tag := challenge_meta(room._get_visual_node(object_id), CODE_VARIABLE_META, challenge_id)
	return tag if not tag.is_empty() else String(_concept_key(room, object_id))


## The object a code line about this prop is bound to: the chair group for chairs and their
## dolly, a stock's first spare for any of its spares (their total), else the prop itself.
static func line_object_id(room: RoomConceptActions, object_id: StringName) -> StringName:
	var role := room.get_prop_role(object_id)
	if role in [RoomConceptActions.PropRole.COUNTABLE, RoomConceptActions.PropRole.SPARE_STORE]:
		return &"group_chairs"
	return RoomPropStock.anchor_of(room, object_id)


## A String meta, or the entry for challenge_id when the meta is a Dictionary; "" when unset.
static func challenge_meta(node: Node, meta: StringName, challenge_id: int) -> String:
	var tag: Variant = node.get_meta(meta, "") if node != null else ""
	if tag is Dictionary:
		tag = (tag as Dictionary).get(challenge_id, "")
	return String(tag) if tag is String or tag is StringName else ""


static func copy_sections(room: RoomConceptActions, object_id: StringName) -> Variant:
	var node := room._get_visual_node(object_id)
	if node == null or not node.has_meta(RoomConceptActions.COPY_SECTIONS_META):
		return null
	return node.get_meta(RoomConceptActions.COPY_SECTIONS_META)


static func _concept_key(room: RoomConceptActions, object_id: StringName) -> StringName:
	var snapshot := room._concept_registry.get_concept_snapshot(object_id)
	var own_key := snapshot.concept_key if snapshot != null else object_id
	var group_key := room._countable_group_by_id.get(object_id, own_key) as StringName
	return room._tray_variable_keys_by_id.get(object_id, group_key) as StringName
