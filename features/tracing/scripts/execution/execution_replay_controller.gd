class_name ExecutionReplayController
extends RefCounted

## Owns step-by-step execution replay state, cursor navigation, error pausing,
## playback cadence, and dynamic visual-adapter dispatch.
##
## Seam contract for visual adapters:
## Any Object implementing `apply_replay_step(step: ExecutionReplayStep)` can
## bind via `bind_visual_adapter()`. Late-bound adapters receive the current
## step immediately when replay is active so 3D props stay synchronized.

signal replay_loaded(step_count: int, first_error_step_index: int)
signal replay_status_changed(status: int)
signal replay_step_changed(step: ExecutionReplayStep)
signal replay_error_reached(step: ExecutionReplayStep)
signal replay_completed(final_step: ExecutionReplayStep)

enum ReplayStatus {
	IDLE,
	PLAYING,
	PAUSED,
	AT_ERROR,
	COMPLETED,
}

const ADAPTER_METHOD := &"apply_replay_step"
const DEFAULT_STEP_INTERVAL_SECONDS := 0.75
const MIN_STEP_INTERVAL_SECONDS := 0.05

var _steps_loaded: Array[ExecutionReplayStep] = []
var _first_error_step_index: int = -1
var _current_step_index: int = -1
var _replay_status: int = ReplayStatus.IDLE
var _pause_at_first_error: bool = true
var _error_pause_consumed: bool = false
var _step_interval_seconds: float = DEFAULT_STEP_INTERVAL_SECONDS
var _playback_elapsed_seconds: float = 0.0
var _adapters_bound: Dictionary = {}


func load_trace(steps: Array[ExecutionReplayStep], first_error_step_index: int = -1) -> bool:
	if steps.is_empty():
		return false

	var validated_steps: Array[ExecutionReplayStep] = []
	for step in steps:
		if step == null:
			return false
		validated_steps.append(step)

	if first_error_step_index < -1 or first_error_step_index >= validated_steps.size():
		return false

	_steps_loaded = validated_steps
	_first_error_step_index = first_error_step_index
	_current_step_index = -1
	_error_pause_consumed = false
	_playback_elapsed_seconds = 0.0
	_set_status(ReplayStatus.IDLE)
	replay_loaded.emit(_steps_loaded.size(), _first_error_step_index)
	return true


func start_replay(auto_play: bool = false, pause_at_first_error: bool = true) -> bool:
	if _steps_loaded.is_empty():
		return false

	_pause_at_first_error = pause_at_first_error
	_error_pause_consumed = false
	_playback_elapsed_seconds = 0.0
	_current_step_index = 0

	var target_status := ReplayStatus.PLAYING if auto_play else ReplayStatus.PAUSED
	_enter_step(0, target_status)
	return true


func step_forward() -> ExecutionReplayStep:
	return _step_forward_internal(true)


func _step_forward_internal(reset_elapsed: bool) -> ExecutionReplayStep:
	if _steps_loaded.is_empty():
		return null

	if _current_step_index < 0:
		start_replay(false, _pause_at_first_error)
		return get_current_step()

	if _current_step_index >= _steps_loaded.size() - 1:
		_set_status(ReplayStatus.COMPLETED)
		return get_current_step()

	if reset_elapsed:
		_playback_elapsed_seconds = 0.0
	var next_index := _current_step_index + 1
	var preserved_status := (
		ReplayStatus.PLAYING if _replay_status == ReplayStatus.PLAYING else ReplayStatus.PAUSED
	)
	_enter_step(next_index, preserved_status)
	return get_current_step()


func step_backward() -> ExecutionReplayStep:
	if _steps_loaded.is_empty() or _current_step_index <= 0:
		return get_current_step()

	_playback_elapsed_seconds = 0.0
	var previous_index := _current_step_index - 1
	_enter_step(previous_index, ReplayStatus.PAUSED)
	return get_current_step()


func jump_to_step(step_index: int) -> ExecutionReplayStep:
	if step_index < 0 or step_index >= _steps_loaded.size():
		return null

	_playback_elapsed_seconds = 0.0
	_enter_step(step_index, ReplayStatus.PAUSED)
	return get_current_step()


func pause_replay() -> void:
	if _replay_status == ReplayStatus.PLAYING:
		_playback_elapsed_seconds = 0.0
		_set_status(ReplayStatus.PAUSED)


func resume_replay() -> bool:
	if _steps_loaded.is_empty():
		return false

	if _current_step_index < 0:
		return start_replay(true, _pause_at_first_error)

	if _replay_status == ReplayStatus.COMPLETED:
		return false

	if _replay_status == ReplayStatus.AT_ERROR:
		_error_pause_consumed = true

	_playback_elapsed_seconds = 0.0
	_set_status(ReplayStatus.PLAYING)
	return true


func stop_replay() -> void:
	_current_step_index = -1
	_error_pause_consumed = false
	_playback_elapsed_seconds = 0.0
	_set_status(ReplayStatus.IDLE)


func set_step_interval_seconds(interval_seconds: float) -> bool:
	if interval_seconds < MIN_STEP_INTERVAL_SECONDS:
		return false
	_step_interval_seconds = interval_seconds
	return true


func advance_playback(delta: float) -> ExecutionReplayStep:
	if _replay_status != ReplayStatus.PLAYING or delta <= 0.0:
		return get_current_step()

	_playback_elapsed_seconds += delta
	while (
		_replay_status == ReplayStatus.PLAYING
		and _playback_elapsed_seconds >= _step_interval_seconds
	):
		_playback_elapsed_seconds -= _step_interval_seconds
		_step_forward_internal(false)

	return get_current_step()


func bind_visual_adapter(adapter_id: StringName, adapter: Object) -> bool:
	if adapter_id == &"" or adapter == null or not adapter.has_method(ADAPTER_METHOD):
		return false

	_adapters_bound[adapter_id] = adapter
	var active_step := get_current_step()
	if active_step != null:
		_dispatch_to_adapter(adapter_id, active_step)
	return true


func unbind_visual_adapter(adapter_id: StringName) -> void:
	_adapters_bound.erase(adapter_id)


func get_replay_status() -> int:
	return _replay_status


func get_current_step_index() -> int:
	return _current_step_index


func get_current_step() -> ExecutionReplayStep:
	if _current_step_index < 0 or _current_step_index >= _steps_loaded.size():
		return null
	return _steps_loaded[_current_step_index]


func get_step_count() -> int:
	return _steps_loaded.size()


func get_first_error_step_index() -> int:
	return _first_error_step_index


func get_step_interval_seconds() -> float:
	return _step_interval_seconds


func _enter_step(step_index: int, fallback_status: int) -> void:
	_current_step_index = step_index
	var step := _steps_loaded[step_index]
	var should_pause_on_error := _is_unconsumed_error_step(step_index, step)
	var is_last_step := step_index == _steps_loaded.size() - 1

	if should_pause_on_error:
		_error_pause_consumed = true
		_set_status(ReplayStatus.AT_ERROR)
	elif is_last_step:
		_set_status(ReplayStatus.COMPLETED)
	else:
		_set_status(fallback_status)

	_dispatch_to_all_adapters(step)
	replay_step_changed.emit(step)

	if should_pause_on_error:
		replay_error_reached.emit(step)
	elif is_last_step:
		replay_completed.emit(step)


func _is_unconsumed_error_step(step_index: int, step: ExecutionReplayStep) -> bool:
	if not _pause_at_first_error or _error_pause_consumed:
		return false
	if _first_error_step_index >= 0:
		return step_index == _first_error_step_index
	return step.is_error_step


func _set_status(next_status: int) -> void:
	if _replay_status == next_status:
		return
	_replay_status = next_status
	replay_status_changed.emit(_replay_status)


func _dispatch_to_all_adapters(step: ExecutionReplayStep) -> void:
	var adapter_ids := _adapters_bound.keys()
	for key in adapter_ids:
		_dispatch_to_adapter(key as StringName, step)


func _dispatch_to_adapter(adapter_id: StringName, step: ExecutionReplayStep) -> void:
	if not _adapters_bound.has(adapter_id):
		return
	var adapter: Object = _adapters_bound[adapter_id]
	if not is_instance_valid(adapter):
		_adapters_bound.erase(adapter_id)
		return
	adapter.call(ADAPTER_METHOD, step)
