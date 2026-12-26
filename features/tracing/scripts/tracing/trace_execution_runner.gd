class_name TraceExecutionRunner
extends RefCounted

## Coordinates step-by-step code tracing validation and live visualization.
##
## For each executing instruction, this runner:
## 1. Emits `active_line_changed` so CodeSnippetViewer highlights the active line.
## 2. Checks the player's recorded action against the snippet's expected state.
## 3. Updates only the affected office object in ObjectStateVisualizer so
##    unaffected objects remain untouched.
## 4. Emits `pip_action_requested` so PipExecutionActor animates to that object.

signal execution_started(total_steps: int)
signal active_line_changed(line_number: int, step_index: int)
signal step_evaluated(
	step: TraceExecutionStep, snapshot: ObjectStateSnapshot, is_match: bool, player_value: Variant
)
signal pip_action_requested(step: TraceExecutionStep, is_match: bool)
signal execution_finished(all_matched: bool, first_mismatch_step: int)

const NO_MISMATCH := -1

var _visualizer: ObjectStateVisualizer = null
var _steps: Array[TraceExecutionStep] = []
var _player_actions: Dictionary = {}
var _current_index: int = -1
var _active_line: int = 0
var _is_running: bool = false
var _all_matched: bool = true
var _first_mismatch_step: int = NO_MISMATCH


func _init(p_visualizer: ObjectStateVisualizer = null) -> void:
	_visualizer = p_visualizer


func set_visualizer(visualizer: ObjectStateVisualizer) -> void:
	_visualizer = visualizer


func configure_trace(steps: Array[TraceExecutionStep], player_actions: Dictionary = {}) -> void:
	_steps = steps.duplicate()
	_player_actions = player_actions.duplicate(true)
	_current_index = -1
	_active_line = 0
	_is_running = false
	_all_matched = true
	_first_mismatch_step = NO_MISMATCH


func start_run() -> bool:
	if _visualizer == null or _steps.is_empty():
		return false

	_visualizer.begin_execution()
	_current_index = -1
	_active_line = 0
	_is_running = true
	_all_matched = true
	_first_mismatch_step = NO_MISMATCH
	execution_started.emit(_steps.size())
	return true


func advance_step() -> Dictionary:
	if not _is_running:
		return {}

	var next_index := _current_index + 1
	if next_index >= _steps.size():
		_finish_run()
		return {}

	_current_index = next_index
	var step := _steps[_current_index]
	_active_line = step.line_number
	active_line_changed.emit(_active_line, step.step_index)

	var player_value: Variant = _resolve_player_value(step)
	var is_match := _values_match(step.expected_value, player_value)
	var snapshot: ObjectStateSnapshot = null

	if step.object_id != &"" and _visualizer.has_object(step.object_id):
		if is_match:
			snapshot = _visualizer.apply_step_update(
				step.object_id,
				step.expected_value,
				step.line_number,
				step.visual_state,
				step.expected_state_label,
				step.step_index
			)
		else:
			_all_matched = false
			if _first_mismatch_step == NO_MISMATCH:
				_first_mismatch_step = step.step_index
			_visualizer.apply_step_update(
				step.object_id,
				player_value,
				step.line_number,
				step.visual_state,
				_format_mismatch_label(step, player_value),
				step.step_index
			)
			snapshot = _visualizer.mark_object_error(
				step.object_id, _format_mismatch_label(step, player_value), step.line_number
			)
	elif not is_match:
		_all_matched = false
		if _first_mismatch_step == NO_MISMATCH:
			_first_mismatch_step = step.step_index

	pip_action_requested.emit(step, is_match)
	step_evaluated.emit(step, snapshot, is_match, player_value)

	var result := {
		"step": step,
		"snapshot": snapshot,
		"is_match": is_match,
		"player_value": player_value,
		"is_last_step": _current_index >= _steps.size() - 1,
	}

	if _current_index >= _steps.size() - 1:
		_finish_run()

	return result


func run_all_steps() -> bool:
	if not start_run():
		return false
	while _is_running:
		advance_step()
	return _all_matched


func stop_run() -> void:
	if not _is_running:
		return
	_is_running = false
	_active_line = 0
	active_line_changed.emit(0, -1)


func is_running() -> bool:
	return _is_running


func get_active_line() -> int:
	return _active_line


func get_current_step_index() -> int:
	return _current_index


func get_first_mismatch_step() -> int:
	return _first_mismatch_step


func get_all_matched() -> bool:
	return _all_matched


func _finish_run() -> void:
	_is_running = false
	_active_line = 0
	if _visualizer != null:
		_visualizer.complete_execution()
	active_line_changed.emit(0, -1)
	execution_finished.emit(_all_matched, _first_mismatch_step)


func _resolve_player_value(step: TraceExecutionStep) -> Variant:
	if _player_actions.has(step.step_index):
		return _player_actions[step.step_index]
	if step.object_id != &"" and _player_actions.has(step.object_id):
		return _player_actions[step.object_id]
	return step.expected_value


func _values_match(expected: Variant, actual: Variant) -> bool:
	if typeof(expected) != typeof(actual):
		return str(expected) == str(actual)
	return expected == actual


func _format_mismatch_label(step: TraceExecutionStep, player_value: Variant) -> String:
	if str(step.expected_value) == "__wrong_object__":
		return "Wrong object"
	var expected_text := (
		step.expected_state_label
		if not step.expected_state_label.is_empty()
		else str(step.expected_value)
	)
	return "Got %s, want %s" % [str(player_value), expected_text]
