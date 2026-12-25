class_name InteractionIndicatorSnapshot
extends RefCounted

## Immutable snapshot of an interactable world object's indicator state.
## Adapters (3D Node3D slots, UI prompts, or headless tests) consume this
## value object so core logic stays decoupled from scene paths and meshes.

enum IndicatorState {
	IDLE,
	FOCUSED,
	SELECTED,
	IN_USE,
	COMPLETE,
	LOCKED,
	ERROR,
}

const DEFAULT_LOCK_REASON := "Unavailable"

var object_id: StringName = &""
var object_label: String = ""
var prompt_action_verb: String = "Interact"
var prompt_input_hint: String = "E"
var indicator_state: int = IndicatorState.IDLE
var lock_reason: String = ""
var is_interactive: bool = true


func _init(
	p_object_id: StringName = &"",
	p_object_label: String = "",
	p_prompt_action_verb: String = "Interact",
	p_prompt_input_hint: String = "E",
	p_indicator_state: int = IndicatorState.IDLE,
	p_lock_reason: String = ""
) -> void:
	object_id = p_object_id
	object_label = p_object_label
	prompt_action_verb = p_prompt_action_verb
	prompt_input_hint = p_prompt_input_hint
	indicator_state = p_indicator_state
	lock_reason = p_lock_reason if p_indicator_state == IndicatorState.LOCKED else ""
	is_interactive = (
		p_indicator_state != IndicatorState.LOCKED and p_indicator_state != IndicatorState.IN_USE
	)


func duplicate_with_state(
	next_state: int, next_lock_reason: String = ""
) -> InteractionIndicatorSnapshot:
	return InteractionIndicatorSnapshot.new(
		object_id, object_label, prompt_action_verb, prompt_input_hint, next_state, next_lock_reason
	)


func format_prompt_text() -> String:
	var label_display := object_label if not object_label.is_empty() else String(object_id)
	if indicator_state == IndicatorState.LOCKED:
		var reason_display := lock_reason if not lock_reason.is_empty() else DEFAULT_LOCK_REASON
		return "Locked - %s (%s)" % [reason_display, label_display]
	if indicator_state == IndicatorState.IN_USE:
		return "In use - %s" % label_display
	if prompt_input_hint.is_empty():
		return "%s - %s" % [prompt_action_verb, label_display]
	return "[%s] %s - %s" % [prompt_input_hint, prompt_action_verb, label_display]


static func is_valid_state(state: int) -> bool:
	return state >= IndicatorState.IDLE and state <= IndicatorState.ERROR
