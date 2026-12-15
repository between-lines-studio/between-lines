class_name TraceFeedbackSnapshot
extends RefCounted

## Immutable feedback payload produced from a TraceValidationResult.
##
## Visual adapters (3D TraceFeedbackObjectSlot nodes, HUD stamps, sticky notes,
## or headless test doubles) consume this snapshot so presentation stays
## decoupled from trace comparison logic.
##
## Accessibility invariant:
## Every active feedback state pairs `feedback_tone` with both `status_label`
## text and a `status_glyph` so success or error is never conveyed by color alone.

enum FeedbackTone {
	NEUTRAL,
	APPROVED,
	ERROR,
}

enum StatusGlyph {
	NONE,
	CHECKMARK,
	WARNING,
}

var feedback_tone: int = FeedbackTone.NEUTRAL
var status_label: String = ""
var status_glyph: int = StatusGlyph.NONE
var summary_message: String = ""
var flagged_object_id: StringName = &""
var flagged_step_index: int = -1
var flagged_line_number: int = 0
var flagged_card_id: StringName = &""
var concept_key: StringName = &""
var can_replay: bool = false


func _init(
	p_feedback_tone: int = FeedbackTone.NEUTRAL,
	p_status_label: String = "",
	p_status_glyph: int = StatusGlyph.NONE,
	p_summary_message: String = "",
	p_flagged_object_id: StringName = &"",
	p_flagged_step_index: int = -1,
	p_flagged_line_number: int = 0,
	p_flagged_card_id: StringName = &"",
	p_concept_key: StringName = &"",
	p_can_replay: bool = false
) -> void:
	feedback_tone = p_feedback_tone
	status_label = p_status_label
	status_glyph = p_status_glyph
	summary_message = p_summary_message
	flagged_object_id = p_flagged_object_id
	flagged_step_index = p_flagged_step_index
	flagged_line_number = p_flagged_line_number
	flagged_card_id = p_flagged_card_id
	concept_key = p_concept_key
	can_replay = p_can_replay


static func create_neutral() -> TraceFeedbackSnapshot:
	return TraceFeedbackSnapshot.new(
		FeedbackTone.NEUTRAL, "", StatusGlyph.NONE, "", &"", -1, 0, &"", &"", false
	)


func is_flagged_for_object(object_id: StringName) -> bool:
	return (
		feedback_tone == FeedbackTone.ERROR and object_id != &"" and flagged_object_id == object_id
	)
