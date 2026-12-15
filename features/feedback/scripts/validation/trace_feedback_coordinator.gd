class_name TraceFeedbackCoordinator
extends RefCounted

## Translates TraceValidationResult outcomes into concise office feedback and
## dispatches updates dynamically to bound 3D object slots and global UI adapters.
##
## Seam contract for visual adapters:
## Any Object implementing `apply_trace_feedback(snapshot: TraceFeedbackSnapshot)`
## can bind either to a specific `object_id` via `bind_object_feedback_adapter()`
## or globally via `bind_global_feedback_adapter()`. Binding pushes the current
## snapshot immediately so late-loaded 3D props or HUD widgets stay synchronized.

signal feedback_published(snapshot: TraceFeedbackSnapshot)
signal object_error_flagged(object_id: StringName, snapshot: TraceFeedbackSnapshot)
signal feedback_cleared

const ADAPTER_METHOD := &"apply_trace_feedback"
const STATUS_LABEL_APPROVED := "APPROVED"
const STATUS_LABEL_MISMATCH := "CHECK TRACE"
const STATUS_LABEL_UNAVAILABLE := "UNAVAILABLE"

var _snapshot_latest: TraceFeedbackSnapshot = TraceFeedbackSnapshot.create_neutral()
var _object_adapters_bound: Dictionary = {}
var _global_adapters_bound: Array[Object] = []


func publish_validation_result(result: TraceValidationResult) -> TraceFeedbackSnapshot:
	var previous_flagged_id := _snapshot_latest.flagged_object_id
	var next_snapshot := _build_feedback_snapshot(result)
	_snapshot_latest = next_snapshot

	_dispatch_to_global_adapters(next_snapshot)
	_dispatch_object_transition(previous_flagged_id, next_snapshot)

	feedback_published.emit(next_snapshot)
	if next_snapshot.feedback_tone == TraceFeedbackSnapshot.FeedbackTone.ERROR:
		if next_snapshot.flagged_object_id != &"":
			object_error_flagged.emit(next_snapshot.flagged_object_id, next_snapshot)

	return next_snapshot


func clear_feedback() -> void:
	var previous_flagged_id := _snapshot_latest.flagged_object_id
	var neutral_snapshot := TraceFeedbackSnapshot.create_neutral()
	_snapshot_latest = neutral_snapshot

	_dispatch_to_global_adapters(neutral_snapshot)
	if previous_flagged_id != &"":
		_dispatch_to_object_adapter(previous_flagged_id, neutral_snapshot)

	feedback_cleared.emit()


func get_latest_feedback() -> TraceFeedbackSnapshot:
	return _snapshot_latest


func get_flagged_object_id() -> StringName:
	if _snapshot_latest.feedback_tone != TraceFeedbackSnapshot.FeedbackTone.ERROR:
		return &""
	return _snapshot_latest.flagged_object_id


func bind_object_feedback_adapter(object_id: StringName, adapter: Object) -> bool:
	if object_id == &"" or not _is_valid_adapter(adapter):
		return false

	_object_adapters_bound[object_id] = adapter
	var initial_snapshot := _resolve_snapshot_for_object(object_id)
	_dispatch_to_object_adapter(object_id, initial_snapshot)
	return true


func unbind_object_feedback_adapter(object_id: StringName) -> void:
	_object_adapters_bound.erase(object_id)


func bind_global_feedback_adapter(adapter: Object) -> bool:
	if not _is_valid_adapter(adapter):
		return false

	if not _global_adapters_bound.has(adapter):
		_global_adapters_bound.append(adapter)
	adapter.call(ADAPTER_METHOD, _snapshot_latest)
	return true


func unbind_global_feedback_adapter(adapter: Object) -> void:
	_global_adapters_bound.erase(adapter)


func _build_feedback_snapshot(result: TraceValidationResult) -> TraceFeedbackSnapshot:
	if result == null:
		return TraceFeedbackSnapshot.new(
			TraceFeedbackSnapshot.FeedbackTone.ERROR,
			STATUS_LABEL_UNAVAILABLE,
			TraceFeedbackSnapshot.StatusGlyph.WARNING,
			"No execution trace was available to check.",
			&"",
			-1,
			0,
			&"",
			&"",
			false
		)

	if result.validation_status == TraceValidationResult.ValidationStatus.APPROVED:
		return TraceFeedbackSnapshot.new(
			TraceFeedbackSnapshot.FeedbackTone.APPROVED,
			STATUS_LABEL_APPROVED,
			TraceFeedbackSnapshot.StatusGlyph.CHECKMARK,
			"Approved. Every office step matched your prediction.",
			&"",
			-1,
			0,
			&"",
			&"",
			true
		)

	if result.validation_status == TraceValidationResult.ValidationStatus.INVALID_INPUT:
		var reason := (
			result.validation_error_reason
			if not result.validation_error_reason.is_empty()
			else "Execution trace could not be checked."
		)
		return TraceFeedbackSnapshot.new(
			TraceFeedbackSnapshot.FeedbackTone.ERROR,
			STATUS_LABEL_UNAVAILABLE,
			TraceFeedbackSnapshot.StatusGlyph.WARNING,
			reason,
			&"",
			-1,
			0,
			&"",
			&"",
			false
		)

	var divergence := result.first_divergence
	if divergence == null or not divergence.has_divergence():
		return TraceFeedbackSnapshot.new(
			TraceFeedbackSnapshot.FeedbackTone.ERROR,
			STATUS_LABEL_MISMATCH,
			TraceFeedbackSnapshot.StatusGlyph.WARNING,
			"The office run diverged from your prediction. Replay the trace to inspect it.",
			&"",
			-1,
			0,
			&"",
			&"",
			true
		)

	var message := _format_divergence_summary(divergence)
	return TraceFeedbackSnapshot.new(
		TraceFeedbackSnapshot.FeedbackTone.ERROR,
		STATUS_LABEL_MISMATCH,
		TraceFeedbackSnapshot.StatusGlyph.WARNING,
		message,
		divergence.object_id,
		divergence.step_index,
		divergence.line_number,
		divergence.card_id,
		divergence.concept_key,
		true
	)


func _format_divergence_summary(divergence: TraceDivergence) -> String:
	var step_display: int = divergence.step_index + 1
	var object_label := _format_identifier(divergence.object_id, "the office station")
	var card_suffix := ""
	if divergence.card_id != &"":
		card_suffix = " on card '%s'" % String(divergence.card_id)

	match divergence.divergence_kind:
		TraceDivergence.DivergenceKind.OBJECT_MISMATCH:
			var predicted_label := (
				_format_identifier(divergence.predicted_step.object_id, "another station")
				if divergence.predicted_step != null
				else "another station"
			)
			return (
				"Step %d%s acted on %s instead of %s. Replay the step to see what happened."
				% [step_display, card_suffix, object_label, predicted_label]
			)
		TraceDivergence.DivergenceKind.ACTION_MISMATCH:
			var actual_action := (
				_format_identifier(divergence.actual_step.action_kind, "a different action")
				if divergence.actual_step != null
				else "a different action"
			)
			return (
				"Step %d%s ran %s at %s, which differed from your prediction."
				% [step_display, card_suffix, actual_action, object_label]
			)
		TraceDivergence.DivergenceKind.VALUE_MISMATCH:
			var keys_text := _format_key_list(divergence.differing_keys)
			return (
				"Step %d%s left %s with an unexpected %s value. Check the board on replay."
				% [step_display, card_suffix, object_label, keys_text]
			)
		TraceDivergence.DivergenceKind.MISSING_PREDICTION_STEP:
			return (
				"The office kept running at step %d%s (%s) after your prediction ended."
				% [step_display, card_suffix, object_label]
			)
		TraceDivergence.DivergenceKind.EXTRA_PREDICTION_STEP:
			return (
				"The office run finished before your predicted step %d%s at %s."
				% [step_display, card_suffix, object_label]
			)
		_:
			return (
				"Step %d%s diverged at %s. Replay the trace to inspect the state."
				% [step_display, card_suffix, object_label]
			)


func _format_identifier(identifier: StringName, fallback: String) -> String:
	if identifier == &"":
		return fallback
	return String(identifier).replace("_", " ")


func _format_key_list(keys: Array[StringName]) -> String:
	if keys.is_empty():
		return "state"
	var parts: PackedStringArray = PackedStringArray()
	for key in keys:
		parts.append(String(key))
	return ", ".join(parts)


func _resolve_snapshot_for_object(object_id: StringName) -> TraceFeedbackSnapshot:
	if _snapshot_latest.is_flagged_for_object(object_id):
		return _snapshot_latest
	if _snapshot_latest.feedback_tone == TraceFeedbackSnapshot.FeedbackTone.APPROVED:
		return _snapshot_latest
	return TraceFeedbackSnapshot.create_neutral()


func _dispatch_object_transition(
	previous_flagged_id: StringName, next_snapshot: TraceFeedbackSnapshot
) -> void:
	var neutral_snapshot := TraceFeedbackSnapshot.create_neutral()
	if (
		previous_flagged_id != &""
		and previous_flagged_id != next_snapshot.flagged_object_id
		and next_snapshot.feedback_tone != TraceFeedbackSnapshot.FeedbackTone.APPROVED
	):
		_dispatch_to_object_adapter(previous_flagged_id, neutral_snapshot)

	if next_snapshot.feedback_tone == TraceFeedbackSnapshot.FeedbackTone.APPROVED:
		for key in _object_adapters_bound.keys():
			_dispatch_to_object_adapter(key as StringName, next_snapshot)
		return

	if next_snapshot.flagged_object_id != &"":
		_dispatch_to_object_adapter(next_snapshot.flagged_object_id, next_snapshot)


func _dispatch_to_object_adapter(object_id: StringName, snapshot: TraceFeedbackSnapshot) -> void:
	if not _object_adapters_bound.has(object_id):
		return
	var adapter: Object = _object_adapters_bound[object_id]
	if not is_instance_valid(adapter):
		_object_adapters_bound.erase(object_id)
		return
	adapter.call(ADAPTER_METHOD, snapshot)


func _dispatch_to_global_adapters(snapshot: TraceFeedbackSnapshot) -> void:
	var live_adapters: Array[Object] = []
	for adapter in _global_adapters_bound:
		if not is_instance_valid(adapter):
			continue
		live_adapters.append(adapter)
		adapter.call(ADAPTER_METHOD, snapshot)
	_global_adapters_bound = live_adapters


func _is_valid_adapter(adapter: Object) -> bool:
	return adapter != null and is_instance_valid(adapter) and adapter.has_method(ADAPTER_METHOD)
