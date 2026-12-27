class_name GameplayTraceFlow
extends RefCounted

## Handles RUN console execution, Pip step callbacks, trace finalization, and
## HUD status formatting for MainGameplay.

const ZOOM_MODE := CameraZoomSnapshot.ZoomMode

var active_retrace_step: TraceExecutionStep = null
var pending_execution_finish: Dictionary = {}
var camera_following_pip: bool = false


func activate_run_console(host: MainGameplay) -> bool:
	if host._trace_runner.is_running() or host._expected_floor_steps.is_empty():
		return false
	var pip_start := (
		host._pip_actor.global_position
		if host._pip_actor != null
		else FloorHudSetup.DEFAULT_PIP_HOME_POSITION
	)
	var result := PredictionExecutionBridge.try_run_predictions(
		host._prediction_session,
		host._trace_runner,
		host._expected_floor_steps,
		PipTraceFlow.collect_object_positions(host._slots_by_id, host._concept_actions),
		pip_start
	)
	if not bool(result["started"]):
		if String(result["reason"]) == "missing_predictions" and host._event_label != null:
			var missing: Array = result["missing_target_ids"]
			host._event_label.text = (
				"Enter predictions on objects first before pressing RUN (%d left)" % missing.size()
			)
		return false

	host._concept_actions.reset_room_objects()
	active_retrace_step = null
	pending_execution_finish.clear()
	host._registry.clear_focus()
	if host._pip_actor != null and host._zoom_rig != null:
		camera_following_pip = true
		host._zoom_controller.set_overview_mode(false)
		host._zoom_rig.set_follow_anchor_smooth(host._pip_actor)
	host._trace_runner.advance_step()
	return true


func step_camera_follow(host: MainGameplay) -> void:
	if not camera_following_pip:
		return
	if host._pip_actor != null and is_instance_valid(host._pip_actor) and host._pip_actor.is_busy():
		if host._zoom_rig != null:
			host._zoom_rig.apply_camera_zoom_snapshot(host._zoom_controller.get_zoom_snapshot())
		return
	camera_following_pip = false
	if host._zoom_rig != null:
		host._zoom_rig.set_follow_anchor_smooth(host._player)


func on_trace_active_line_changed(host: MainGameplay, line_number: int) -> void:
	if line_number <= 0 and host._pip_actor != null and host._pip_actor.is_busy():
		return
	if host._active_snippet_viewer != null and is_instance_valid(host._active_snippet_viewer):
		host._active_snippet_viewer.highlight_active_line(line_number)
	if host._event_label != null and line_number > 0:
		host._event_label.text = "Pip running line %d..." % line_number


func on_trace_pip_action_requested(
	host: MainGameplay, step: TraceExecutionStep, is_match: bool
) -> void:
	if host._pip_actor == null:
		return
	active_retrace_step = step
	var target_pos := FloorHudSetup.DEFAULT_PIP_HOME_POSITION
	if host._state_slots_by_id.has(step.object_id):
		var state_slot := host._state_slots_by_id[step.object_id] as ConceptObjectSlot
		if is_instance_valid(state_slot):
			target_pos = state_slot.global_position
	host._pip_actor.begin_step_action(target_pos, step, is_match)


func on_pip_arrived_at_target(host: MainGameplay) -> void:
	if active_retrace_step == null:
		return
	if active_retrace_step.expected_value != null:
		host._concept_actions.retrace_object_value(
			active_retrace_step.object_id, active_retrace_step.expected_value
		)
	active_retrace_step = null


func on_pip_step_animation_completed(host: MainGameplay) -> void:
	if host._trace_runner.is_running():
		host._trace_runner.advance_step()
		return
	if not pending_execution_finish.is_empty():
		var finish_data := pending_execution_finish.duplicate()
		pending_execution_finish.clear()
		finalize_trace_execution(
			host, bool(finish_data["all_matched"]), int(finish_data["first_mismatch_step"])
		)


func on_trace_execution_finished(
	host: MainGameplay, all_matched: bool, first_mismatch_step: int
) -> void:
	if host._pip_actor != null and host._pip_actor.is_busy():
		pending_execution_finish = {
			"all_matched": all_matched,
			"first_mismatch_step": first_mismatch_step,
		}
		return
	finalize_trace_execution(host, all_matched, first_mismatch_step)


func finalize_trace_execution(
	host: MainGameplay, all_matched: bool, first_mismatch_step: int
) -> void:
	host.set_sidebar_open(false)
	if not all_matched:
		host._prediction_session.reopen_for_revision()
	if host._pip_actor != null:
		host._pip_actor.return_home("Correct!" if all_matched else "Try again!", all_matched)
	if host._event_label != null:
		host._event_label.text = (
			"Prediction matched! All object states verified."
			if all_matched
			else (
				"Prediction mismatch at step %d - edit objects and press RUN again."
				% first_mismatch_step
			)
		)


static func update_status_hud(host: MainGameplay) -> void:
	if host._status_label == null:
		return
	var snap := host._zoom_controller.get_zoom_snapshot()
	var mode_name := "OVERVIEW" if snap.zoom_mode == ZOOM_MODE.OVERVIEW else "FOLLOW"
	var limit_tag := " MAX" if snap.is_at_max_zoom() else (" MIN" if snap.is_at_min_zoom() else "")
	var zoom_text := "%s (%.1fm%s)" % [mode_name, snap.distance_current, limit_tag]
	var focused_id := host._registry.get_focused_object_id()
	if focused_id == &"":
		host._status_label.text = "Focused: None | Zoom: %s" % zoom_text
		return
	var ind := host._registry.get_indicator_snapshot(focused_id)
	var focus_text := ind.object_label if ind != null else String(focused_id)
	host._status_label.text = "Focused: %s | Zoom: %s" % [focus_text, zoom_text]
