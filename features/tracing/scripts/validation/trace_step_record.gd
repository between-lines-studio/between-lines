class_name TraceStepRecord
extends RefCounted

## Immutable snapshot of one observable step in a predicted or actual code trace.
##
## Seam contract for upstream producers (BLS-25 Outcome Prediction, puzzle
## expected traces, or constrained interpreter runners):
## Construct directly via `TraceStepRecord.new(...)` or convert plain dictionaries
## via `TraceStepRecord.from_dictionary(data)` so prediction and execution
## modules remain decoupled from TraceValidator internals.

var step_index: int = 0
var line_number: int = 0
var card_id: StringName = &""
var object_id: StringName = &""
var concept_key: StringName = &""
var action_kind: StringName = &""
var state_values: Dictionary = {}


func _init(
	p_step_index: int = 0,
	p_line_number: int = 0,
	p_card_id: StringName = &"",
	p_object_id: StringName = &"",
	p_concept_key: StringName = &"",
	p_action_kind: StringName = &"",
	p_state_values: Dictionary = {}
) -> void:
	step_index = p_step_index
	line_number = p_line_number
	card_id = p_card_id
	object_id = p_object_id
	concept_key = p_concept_key
	action_kind = p_action_kind
	state_values = p_state_values.duplicate(true)


static func from_dictionary(data: Dictionary, fallback_step_index: int = 0) -> TraceStepRecord:
	var resolved_step_index: int = int(data.get("step_index", fallback_step_index))
	var resolved_line_number: int = int(data.get("line_number", 0))
	var resolved_card_id := StringName(str(data.get("card_id", "")))
	var resolved_object_id := StringName(str(data.get("object_id", "")))
	var resolved_concept_key := StringName(str(data.get("concept_key", "")))
	var resolved_action_kind := StringName(str(data.get("action_kind", "")))
	var raw_values: Variant = data.get("state_values", {})
	var resolved_values: Dictionary = raw_values if raw_values is Dictionary else {}
	return TraceStepRecord.new(
		resolved_step_index,
		resolved_line_number,
		resolved_card_id,
		resolved_object_id,
		resolved_concept_key,
		resolved_action_kind,
		resolved_values
	)


func get_state_values_copy() -> Dictionary:
	return state_values.duplicate(true)


func get_differing_keys(other: TraceStepRecord) -> Array[StringName]:
	var differing_keys: Array[StringName] = []
	if other == null:
		for key in state_values.keys():
			differing_keys.append(StringName(str(key)))
		differing_keys.sort()
		return differing_keys

	var all_keys: Dictionary = {}
	for key in state_values.keys():
		all_keys[str(key)] = true
	for key in other.state_values.keys():
		all_keys[str(key)] = true

	var sorted_key_names: Array[String] = []
	for key_text in all_keys.keys():
		sorted_key_names.append(str(key_text))
	sorted_key_names.sort()

	for key_text in sorted_key_names:
		var has_self_key: bool = _has_key_by_name(state_values, key_text)
		var has_other_key: bool = _has_key_by_name(other.state_values, key_text)
		if has_self_key != has_other_key:
			differing_keys.append(StringName(key_text))
			continue

		var self_value: Variant = _get_value_by_name(state_values, key_text)
		var other_value: Variant = _get_value_by_name(other.state_values, key_text)
		if not _values_match(self_value, other_value):
			differing_keys.append(StringName(key_text))

	return differing_keys


func matches_observable_step(other: TraceStepRecord) -> bool:
	if other == null:
		return false
	if object_id != other.object_id:
		return false
	if action_kind != other.action_kind:
		return false
	return get_differing_keys(other).is_empty()


static func _has_key_by_name(values: Dictionary, key_text: String) -> bool:
	return values.has(key_text) or values.has(StringName(key_text))


static func _get_value_by_name(values: Dictionary, key_text: String) -> Variant:
	if values.has(key_text):
		return values[key_text]
	return values[StringName(key_text)]


static func _values_match(left: Variant, right: Variant) -> bool:
	if typeof(left) == typeof(right):
		return left == right
	if (left is String or left is StringName) and (right is String or right is StringName):
		return str(left) == str(right)
	if (left is int or left is float) and (right is int or right is float):
		return is_equal_approx(float(left), float(right))
	return false
