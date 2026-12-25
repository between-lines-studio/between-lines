class_name ConceptObjectSnapshot
extends RefCounted

## Immutable snapshot of an office object's programming-concept binding and state.
## Adapters (Node3D slots, PIP visualizers, prediction recorders, and headless tests)
## consume this value object so concept logic stays decoupled from 3D scenes and meshes.

enum ConceptKind {
	VARIABLE,
	TOKEN,
	COUNTER,
	GATE,
	CONTROL_CONSOLE,
}

var object_id: StringName = &""
var concept_kind: int = ConceptKind.VARIABLE
var concept_key: StringName = &""
var display_label: String = ""
var value_type: String = "any"
var value_initial: Variant = null
var value_current: Variant = null
var is_mutable: bool = true
var source_line: int = 0
var metadata: Dictionary = {}


func _init(
	p_object_id: StringName = &"",
	p_concept_kind: int = ConceptKind.VARIABLE,
	p_concept_key: StringName = &"",
	p_display_label: String = "",
	p_value_type: String = "any",
	p_value_initial: Variant = null,
	p_is_mutable: bool = true,
	p_source_line: int = 0,
	p_metadata: Dictionary = {}
) -> void:
	object_id = p_object_id
	concept_kind = p_concept_kind
	concept_key = p_concept_key
	display_label = p_display_label
	value_type = p_value_type if not p_value_type.is_empty() else "any"
	value_initial = p_value_initial
	value_current = p_value_initial
	is_mutable = p_is_mutable
	source_line = p_source_line
	metadata = p_metadata.duplicate(true)


func duplicate_with_value(next_value: Variant) -> ConceptObjectSnapshot:
	var copy := ConceptObjectSnapshot.new(
		object_id,
		concept_kind,
		concept_key,
		display_label,
		value_type,
		value_initial,
		is_mutable,
		source_line,
		metadata
	)
	copy.value_current = next_value
	return copy


func get_metadata_copy() -> Dictionary:
	return metadata.duplicate(true)


func format_state_summary() -> String:
	var key_display := String(concept_key) if concept_key != &"" else String(object_id)
	match concept_kind:
		ConceptKind.GATE:
			var gate_state := "OPEN" if bool(value_current) else "CLOSED"
			var condition := String(metadata.get("condition", ""))
			if not condition.is_empty():
				return "Gate [%s]: %s" % [condition, gate_state]
			return "Gate %s: %s" % [key_display, gate_state]
		ConceptKind.CONTROL_CONSOLE:
			var label_display := display_label if not display_label.is_empty() else key_display
			return "%s (%s)" % [label_display, str(value_current)]
		ConceptKind.COUNTER:
			return "%s = %s" % [key_display, str(value_current)]
		_:
			var suffix := "" if is_mutable else " (const)"
			return "%s = %s%s" % [key_display, str(value_current), suffix]


static func is_valid_kind(kind: int) -> bool:
	return kind >= ConceptKind.VARIABLE and kind <= ConceptKind.CONTROL_CONSOLE


static func default_prompt_verb_for_kind(kind: int) -> String:
	match kind:
		ConceptKind.VARIABLE:
			return "Inspect"
		ConceptKind.TOKEN:
			return "Place"
		ConceptKind.COUNTER:
			return "Step"
		ConceptKind.GATE:
			return "Toggle"
		ConceptKind.CONTROL_CONSOLE:
			return "Run"
		_:
			return "Interact"
