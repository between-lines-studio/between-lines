class_name PredictionSubmission
extends RefCounted

## Immutable bundle of player predictions locked in prior to code execution.
## Handoff contract consumed by downstream trace validation and replay systems.

var puzzle_id: StringName = &""
var attempt_number: int = 1
var entries: Array[PredictionEntry] = []

var _entries_by_target_id: Dictionary = {}


func _init(
	p_puzzle_id: StringName = &"", p_attempt_number: int = 1, p_entries: Array[PredictionEntry] = []
) -> void:
	puzzle_id = p_puzzle_id
	attempt_number = maxi(p_attempt_number, 1)
	entries = []
	_entries_by_target_id = {}
	for entry in p_entries:
		if entry == null or entry.target_id == &"":
			continue
		entries.append(entry)
		_entries_by_target_id[entry.target_id] = entry


func has_entry(target_id: StringName) -> bool:
	return _entries_by_target_id.has(target_id)


func get_entry(target_id: StringName) -> PredictionEntry:
	if not _entries_by_target_id.has(target_id):
		return null
	return _entries_by_target_id[target_id] as PredictionEntry


func get_entries_for_step(step_index: int) -> Array[PredictionEntry]:
	var step_entries: Array[PredictionEntry] = []
	for entry in entries:
		if entry.step_index == step_index:
			step_entries.append(entry)
	return step_entries


func to_value_map() -> Dictionary:
	var values_by_target_id: Dictionary = {}
	for entry in entries:
		values_by_target_id[entry.target_id] = entry.predicted_value
	return values_by_target_id
