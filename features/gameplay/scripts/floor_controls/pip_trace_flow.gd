class_name PipTraceFlow
extends RefCounted

## Manages the RUN console execution flow, Action Order retrace step building,
## Pip walking/arrival/halt-on-mismatch callbacks, snippet line highlights,
## and post-run Retry resets for a floor session.

const HELPER_ACTIONS := [
	&"pick_token",
	&"stack_token",
	&"swap_token",
	&"return_token",
	&"cancel_group_count",
]

var active_retrace_step: TraceExecutionStep = null
var active_retrace_is_match: bool = true
var retrace_player_values: Dictionary = {}
var pending_execution_finish: Dictionary = {}
var pending_modal_result: Dictionary = {}
var clear_retrace_on_next_action: bool = false
var camera_following_pip: bool = false
## The room's uneven groups when RUN was pressed (RoomPropStock.unequal_groups), or {}.
var group_issue: Dictionary = {}


func activate_run_console(rt: FloorSessionRuntime) -> bool:
	if rt._trace_runner.is_running() or rt._expected_steps.is_empty():
		return false
	var recorded_steps := rt._concept_actions.get_recorded_steps()
	if (
		recorded_steps.is_empty()
		and (
			rt._prediction_session.get_missing_required_target_ids().size()
			== rt._prediction_session.get_targets().size()
		)
	):
		rt._concept_actions.show_custom_operation(
			rt.RUN_CONSOLE_OBJECT_ID, "Interact with objects to predict first", true
		)
		return false

	for missing_id in rt._prediction_session.get_missing_required_target_ids():
		rt._prediction_session.record_prediction(missing_id, null)

	var player_object_values := FloorPredictionSync.capture_recorded_object_values(
		recorded_steps, rt._concept_registry, rt._concept_actions, rt.RUN_CONSOLE_OBJECT_ID
	)
	retrace_player_values = player_object_values
	var retrace_steps := _build_player_retrace_steps(rt, recorded_steps, player_object_values)
	var pip_start := (
		rt._pip_actor.global_position
		if rt._pip_actor != null
		else FloorHudSetup.DEFAULT_PIP_HOME_POSITION
	)
	var result := PredictionExecutionBridge.try_run_predictions(
		rt._prediction_session,
		rt._trace_runner,
		retrace_steps,
		collect_object_positions(rt._slots_by_id, rt._concept_actions),
		pip_start,
		player_object_values
	)
	if not bool(result["started"]):
		return false

	# Read before the reset: Pip's replay rebuilds the groups evenly.
	group_issue = RoomPropStock.unequal_groups(rt._concept_actions)
	rt._concept_actions.reset_room_objects()
	rt._last_counter_input_by_id.clear()
	active_retrace_step = null
	pending_execution_finish.clear()
	pending_modal_result.clear()
	rt._registry.clear_focus()
	rt._concept_actions.show_custom_operation(rt.RUN_CONSOLE_OBJECT_ID, "Running prediction...")
	if rt._memo_panel != null and rt._memo_panel.has_method(&"set_phase"):
		rt._memo_panel.call(&"set_phase", "RUN")
	if rt._pip_actor != null and rt._zoom_rig != null:
		camera_following_pip = true
		rt._zoom_controller.set_overview_mode(false)
		rt._zoom_rig.set_camera_frozen(false)
		rt._zoom_rig.set_follow_anchor_smooth(rt._pip_actor)
	rt.set_sidebar_open(true)
	rt._trace_runner.advance_step()
	return true


func step_camera_follow(rt: FloorSessionRuntime) -> void:
	if not camera_following_pip:
		return
	if rt._pip_actor != null and is_instance_valid(rt._pip_actor) and rt._pip_actor.is_busy():
		if rt._zoom_rig != null:
			rt._zoom_rig.apply_camera_zoom_snapshot(rt._zoom_controller.get_zoom_snapshot())
		return
	camera_following_pip = false
	if not pending_modal_result.is_empty():
		var modal_data := pending_modal_result.duplicate()
		pending_modal_result.clear()
		show_result_modal(
			rt, bool(modal_data["all_matched"]), int(modal_data["first_mismatch_step"])
		)
	elif rt._zoom_rig != null:
		rt._zoom_rig.set_follow_anchor_smooth(rt._player)


func on_trace_active_line_changed(rt: FloorSessionRuntime, line_number: int) -> void:
	if line_number <= 0 and rt._pip_actor != null and rt._pip_actor.is_busy():
		return
	if rt._memo_panel != null and rt._memo_panel.has_method(&"highlight_line"):
		rt._memo_panel.call(&"highlight_line", line_number)


func on_trace_pip_action_requested(
	rt: FloorSessionRuntime, step: TraceExecutionStep, is_match: bool
) -> void:
	if rt._pip_actor == null:
		return
	active_retrace_step = step
	active_retrace_is_match = is_match
	var target_pos := FloorHudSetup.DEFAULT_PIP_HOME_POSITION
	var positions := collect_object_positions(rt._slots_by_id, rt._concept_actions)
	if positions.has(step.object_id):
		target_pos = positions[step.object_id]
	elif rt._state_slots_by_id.has(step.object_id):
		var state_slot := rt._state_slots_by_id[step.object_id] as ConceptObjectSlot
		if is_instance_valid(state_slot):
			target_pos = state_slot.global_position
	rt._pip_actor.begin_step_action(target_pos, step, is_match)


func on_pip_arrived_at_target(rt: FloorSessionRuntime) -> void:
	if active_retrace_step == null:
		return
	if (
		active_retrace_step.line_number > 0
		and rt._memo_panel != null
		and rt._memo_panel.has_method(&"highlight_line")
	):
		var highlight_state := &"correct" if active_retrace_is_match else &"error"
		rt._memo_panel.call(&"highlight_line", active_retrace_step.line_number, highlight_state)
	var retrace_val: Variant = active_retrace_step.expected_value
	if str(retrace_val) == "__wrong_object__":
		retrace_val = retrace_player_values.get(active_retrace_step.object_id, 0)
	if retrace_val != null:
		rt._concept_actions.retrace_object_value(active_retrace_step.object_id, retrace_val)
	active_retrace_step = null


func on_pip_step_animation_completed(rt: FloorSessionRuntime) -> void:
	if not active_retrace_is_match:
		rt._trace_runner.stop_run()
		pending_execution_finish.clear()
		finalize_trace_execution(rt, false, rt._trace_runner.get_first_mismatch_step())
		return
	if rt._trace_runner.is_running():
		rt._trace_runner.advance_step()
		return
	if not pending_execution_finish.is_empty():
		var finish_data := pending_execution_finish.duplicate()
		pending_execution_finish.clear()
		finalize_trace_execution(
			rt, bool(finish_data["all_matched"]), int(finish_data["first_mismatch_step"])
		)


func on_trace_execution_finished(
	rt: FloorSessionRuntime, all_matched: bool, first_mismatch_step: int
) -> void:
	if rt._pip_actor != null and rt._pip_actor.is_busy():
		pending_execution_finish = {
			"all_matched": all_matched,
			"first_mismatch_step": first_mismatch_step,
		}
		return
	finalize_trace_execution(rt, all_matched, first_mismatch_step)


func finalize_trace_execution(
	rt: FloorSessionRuntime, all_matched: bool, first_mismatch_step: int
) -> void:
	if all_matched and not group_issue.is_empty():
		all_matched = false
		first_mismatch_step = rt._expected_steps.size() - 1
		for index in rt._expected_steps.size():
			if rt._expected_steps[index].object_id == group_issue["object_id"]:
				first_mismatch_step = index
	if all_matched:
		RoomStockDeparture.depart(rt._concept_actions)
	if rt._memo_panel != null and rt._memo_panel.has_method(&"highlight_line"):
		rt._memo_panel.call(&"highlight_line", 0)
	if rt._memo_panel != null and rt._memo_panel.has_method(&"set_phase"):
		rt._memo_panel.call(&"set_phase", "CHECK")
	rt.set_sidebar_open(false)
	if not all_matched:
		rt._prediction_session.reopen_for_revision()
		clear_retrace_on_next_action = true
	if rt._pip_actor != null:
		var summary := "Correct!" if all_matched else "Try again!"
		rt._pip_actor.return_home(summary, all_matched)
		if rt._pip_actor.is_busy():
			pending_modal_result = {
				"all_matched": all_matched,
				"first_mismatch_step": first_mismatch_step,
			}
			return
	show_result_modal(rt, all_matched, first_mismatch_step)


func show_result_modal(
	rt: FloorSessionRuntime, all_matched: bool, first_mismatch_step: int
) -> void:
	if rt._zoom_rig != null:
		rt._zoom_rig.set_camera_frozen(true)
	if rt._player != null:
		rt._player.set_input_enabled(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var challenge := rt.current_challenge()
	var question := String(challenge.get("explain_question", "")) if all_matched else ""
	var goes_on := rt.has_next_challenge() or not String(challenge.get("ending", "")).is_empty()
	rt._overlays.show_result(
		all_matched,
		rt._expected_steps,
		first_mismatch_step,
		all_matched and goes_on,
		String(challenge.get("pip_right" if all_matched else "pip_wrong", "")),
		question
	)
	if not question.is_empty() and rt._memo_panel != null:
		rt._memo_panel.call(&"set_phase", "EXPLAIN")


func reset_for_retry(rt: FloorSessionRuntime) -> void:
	clear_retrace_on_next_action = false
	group_issue.clear()
	rt._last_counter_input_by_id.clear()
	active_retrace_step = null
	pending_execution_finish.clear()
	pending_modal_result.clear()
	rt._registry.clear_focus()
	rt._concept_actions.reset_room_objects()
	rt._state_visualizer.reset_to_initial_states()
	if rt._pip_actor != null:
		rt._pip_actor.reset_to_home()
	rt._setup_floor_predictions()
	FloorHudSetup.reset_player_to_spawn(
		rt._player,
		rt._player_initial_position,
		rt._player_initial_rotation,
		rt._zoom_rig,
		rt._zoom_controller
	)
	if rt._player != null:
		rt._last_player_position = rt._player.global_position
		rt._update_proximity_focus()
	if rt._memo_panel != null and rt._memo_panel.has_method(&"highlight_line"):
		rt._memo_panel.call(&"highlight_line", 0)
	if rt._memo_panel != null and rt._memo_panel.has_method(&"set_phase"):
		rt._memo_panel.call(&"set_phase", "READ")
	rt._restore_gameplay_input()


static func collect_object_positions(
	slots_by_id: Dictionary, concept_actions: RoomConceptActions
) -> Dictionary:
	var positions: Dictionary = {}
	for obj_id: StringName in slots_by_id.keys():
		var slot := slots_by_id[obj_id] as InteractableObjectSlot
		if is_instance_valid(slot):
			positions[obj_id] = slot.global_position
			if (
				not positions.has(&"group_chairs")
				and concept_actions.get_prop_role(obj_id) == RoomConceptActions.PropRole.COUNTABLE
			):
				positions[&"group_chairs"] = slot.global_position
	return positions


func _build_player_retrace_steps(
	rt: FloorSessionRuntime, recorded_steps: Array[Dictionary], player_object_values: Dictionary
) -> Array[TraceExecutionStep]:
	var expected_lists_by_object: Dictionary = {}
	for step in rt._expected_steps:
		if not expected_lists_by_object.has(step.object_id):
			expected_lists_by_object[step.object_id] = []
		(expected_lists_by_object[step.object_id] as Array).append(step)

	var steps: Array[TraceExecutionStep] = []
	var expected_cursor_by_id: Dictionary = {}
	var seen_wrong_ids: Dictionary = {}
	var first_line := rt._expected_steps[0].line_number if not rt._expected_steps.is_empty() else 1

	for entry in recorded_steps:
		var raw_id := entry.get("object_id", &"") as StringName
		var act := entry.get("action", &"") as StringName
		if (
			raw_id == &""
			or raw_id == rt.RUN_CONSOLE_OBJECT_ID
			or act in HELPER_ACTIONS
			or act in TokenAndTrayActions.UNCONFIRMED_ACTIONS
		):
			continue
		var obj_id := RoomCodeValues.line_object_id(rt._concept_actions, raw_id)
		if expected_lists_by_object.has(obj_id):
			var expected_list: Array = expected_lists_by_object[obj_id]
			var cursor := int(expected_cursor_by_id.get(obj_id, 0))
			if cursor >= expected_list.size():
				continue
			steps.append(expected_list[cursor] as TraceExecutionStep)
			expected_cursor_by_id[obj_id] = cursor + 1
		else:
			if seen_wrong_ids.has(obj_id):
				continue
			seen_wrong_ids[obj_id] = true
			var slot := rt._slots_by_id.get(raw_id) as InteractableObjectSlot
			var label := slot.object_label if slot != null else String(raw_id)
			var val: Variant = player_object_values.get(obj_id, null)
			steps.append(
				TraceExecutionStep.new(
					steps.size(),
					first_line,
					obj_id,
					"__wrong_object__",
					"Wrong object",
					ObjectStateSnapshot.VisualState.CHANGED,
					"Check %s" % label
				)
			)
			rt._prediction_session.record_prediction_by_object(obj_id, val)

	return rt._expected_steps.duplicate() if steps.is_empty() else steps
