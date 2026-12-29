class_name FloorInputHandler
extends RefCounted

## Handles floor keyboard shortcuts ([E], [Q], [Z], Ctrl+Y, [Enter], [Tab], [C],
## [Esc]), mouse-wheel zoom, Undo/Redo history sync, and world object interaction
## dispatch for FloorSessionRuntime.

const CONFIRM_HOLD_SECONDS := 0.6
const RING_DELAY_SECONDS := 0.12
const RING_HEIGHT := 0.45


static func handle_key_event(rt: FloorSessionRuntime, key_event: InputEventKey) -> void:
	if not key_event.pressed and key_event.keycode == KEY_E:
		end_confirm_hold(rt)
		return
	if not key_event.pressed or key_event.echo or rt._overlays.is_result_open():
		return
	if rt._overlays.is_input_open():
		if key_event.keycode == KEY_ESCAPE:
			rt._overlays.close_input()
			rt.get_viewport().set_input_as_handled()
		return
	if key_event.keycode == KEY_TAB:
		rt.set_sidebar_open(not rt._sidebar_open)
		rt.get_viewport().set_input_as_handled()
		return
	if rt._sidebar_open and key_event.keycode == KEY_ESCAPE:
		rt.set_sidebar_open(false)
		rt.get_viewport().set_input_as_handled()
		return
	var pip_busy := (
		rt._trace_runner.is_running() or (rt._pip_actor != null and rt._pip_actor.is_busy())
	)
	match key_event.keycode:
		KEY_E:
			if not pip_busy:
				begin_e_press(rt)
		KEY_Q:
			if not pip_busy and rt._concept_actions.return_held_items():
				rt.get_viewport().set_input_as_handled()
		KEY_Z:
			if apply_room_history(rt, &"undo"):
				rt.get_viewport().set_input_as_handled()
		KEY_Y:
			if key_event.ctrl_pressed and apply_room_history(rt, &"redo"):
				rt.get_viewport().set_input_as_handled()
		KEY_ENTER, KEY_KP_ENTER:
			var confirmed := rt._concept_actions.confirm_group_count()
			if not confirmed.is_empty():
				if not rt._prediction_session.is_locked():
					FloorPredictionSync.record_sequential_prediction(
						rt._prediction_session,
						rt._expected_steps,
						confirmed["object_id"] as StringName,
						confirmed["count"]
					)
				rt.get_viewport().set_input_as_handled()
		KEY_C:
			if not rt._trace_flow.camera_following_pip:
				rt._zoom_controller.toggle_overview_mode()
		KEY_ESCAPE:
			if rt._registry.get_focused_object_id() != &"":
				rt._registry.clear_focus()
				rt.get_viewport().set_input_as_handled()


static func handle_mouse_button_event(
	rt: FloorSessionRuntime, mouse_event: InputEventMouseButton
) -> void:
	if (
		not mouse_event.pressed
		or rt._sidebar_open
		or rt._trace_flow.camera_following_pip
		or rt._overlays.is_any_open()
	):
		return
	if mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:
		rt._zoom_controller.zoom_by_steps(-1.0)
	elif mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		rt._zoom_controller.zoom_by_steps(1.0)


static func apply_room_history(rt: FloorSessionRuntime, action: StringName) -> bool:
	if rt._trace_runner.is_running() or (rt._pip_actor != null and rt._pip_actor.is_busy()):
		return false
	if not rt._concept_actions.apply_history_action(action):
		return false
	FloorPredictionSync.resync_predictions_from_room(
		rt._prediction_session, rt._expected_steps, rt._concept_registry, rt._concept_actions
	)
	if rt._player != null and is_instance_valid(rt._player):
		rt._update_proximity_focus()
	return true


static func on_interaction_triggered(
	rt: FloorSessionRuntime, snapshot: InteractionIndicatorSnapshot
) -> void:
	if snapshot == null:
		return
	# Visual-only floors still take typed values and RUN, so their counters can be checked.
	if (
		bool(rt._floor_root.get(&"interactions_visual_only"))
		and snapshot.object_id != rt.RUN_CONSOLE_OBJECT_ID
		and (
			rt._concept_actions.get_interaction_type(snapshot.object_id)
			!= ObjectInteractionType.InteractionType.INPUT_NEEDED
		)
	):
		return
	if snapshot.object_id == rt.RUN_CONSOLE_OBJECT_ID:
		rt.activate_run_console()
		return
	if rt._trace_flow.clear_retrace_on_next_action:
		rt._trace_flow.clear_retrace_on_next_action = false
		rt._last_counter_input_by_id.clear()
		rt._concept_actions.reset_room_objects()
	if (
		(
			rt._concept_actions.get_interaction_type(snapshot.object_id)
			== ObjectInteractionType.InteractionType.INPUT_NEEDED
		)
		and not rt._prediction_session.is_locked()
	):
		if rt._player != null:
			rt._player.set_input_enabled(false)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		var placeholder := String(rt._last_counter_input_by_id.get(snapshot.object_id, ""))
		rt._overlays.open_input(snapshot.object_id, snapshot.object_label, "int", placeholder)
		return
	var handled := rt._concept_actions.use_object(snapshot.object_id)
	if handled:
		mark_acting(rt)
	var staged := TokenAndTrayActions.needs_confirm(rt._concept_actions, snapshot.object_id)
	if handled and staged and not rt._prediction_session.is_locked():
		var pending := TokenAndTrayActions.pending_count(rt._concept_actions, snapshot.object_id)
		rt._concept_actions.show_custom_operation(
			snapshot.object_id,
			"Hold E to confirm %s = %d" % [pending["variable"], pending["count"]]
		)
	if (
		handled
		and not staged
		and not rt._prediction_session.is_locked()
		and (
			rt._concept_actions.get_interaction_type(snapshot.object_id)
			!= ObjectInteractionType.InteractionType.GROUP_COUNT
		)
	):
		var target_id := snapshot.object_id
		var role := rt._concept_actions.get_prop_role(target_id)
		# Spare chairs and the chair dolly change `chairs`, which lives on its group.
		if role in [RoomConceptActions.PropRole.COUNTABLE, RoomConceptActions.PropRole.SPARE_STORE]:
			target_id = &"group_chairs"
		var snap := rt._concept_registry.get_concept_snapshot(target_id)
		if snap != null:
			FloorPredictionSync.record_sequential_prediction(
				rt._prediction_session, rt._expected_steps, target_id, snap.value_current
			)
	if rt._player != null and is_instance_valid(rt._player):
		rt._update_proximity_focus()


## On a tray, holding E confirms its count. With an empty hand the tap action (taking a
## piece back) waits for the release, so a hold never takes one.
static func begin_e_press(rt: FloorSessionRuntime) -> void:
	var focused := rt._registry.get_focused_object_id()
	if (
		rt._prediction_session.is_locked()
		or not TokenAndTrayActions.needs_confirm(rt._concept_actions, focused)
	):
		rt._registry.select_focused_object()
		return
	rt._confirm_hold_tray = focused
	rt._confirm_hold_seconds = 0.0
	rt._confirm_hold_deferred = rt._concept_actions.get_held_token_id() == &""
	if not rt._confirm_hold_deferred:
		rt._registry.select_focused_object()


static func step_confirm_hold(rt: FloorSessionRuntime, delta: float) -> void:
	if rt._confirm_hold_tray == &"":
		return
	rt._confirm_hold_seconds += delta
	if rt._confirm_hold_seconds < CONFIRM_HOLD_SECONDS:
		# A quick tap never flashes the ring.
		if rt._confirm_hold_seconds >= RING_DELAY_SECONDS:
			rt._overlays.show_hold_progress(
				_ring_screen_position(rt, rt._confirm_hold_tray),
				rt._confirm_hold_seconds / CONFIRM_HOLD_SECONDS
			)
		return
	var tray_id := rt._confirm_hold_tray
	rt._confirm_hold_tray = &""
	rt._overlays.confirm_hold_progress()
	rt._on_count_confirmed(tray_id)


static func end_confirm_hold(rt: FloorSessionRuntime) -> void:
	if rt._confirm_hold_tray == &"":
		return
	rt._confirm_hold_tray = &""
	rt._overlays.hide_hold_progress()
	if rt._confirm_hold_deferred:
		rt._registry.select_focused_object()


static func _ring_screen_position(rt: FloorSessionRuntime, tray_id: StringName) -> Vector2:
	var viewport_center := rt.get_viewport().get_visible_rect().size * 0.5
	var slot := rt._slots_by_id.get(tray_id) as InteractableObjectSlot
	var camera := rt._zoom_camera
	if slot == null or camera == null or not is_instance_valid(camera):
		return viewport_center
	var above := slot.global_position + Vector3.UP * RING_HEIGHT
	if camera.is_position_behind(above):
		return viewport_center
	return camera.unproject_position(above)


## The task panel moves from READ to ACT on the player's first action.
static func mark_acting(rt: FloorSessionRuntime) -> void:
	if rt._memo_panel != null and String(rt._memo_panel.get(&"phase")) == "READ":
		rt._memo_panel.call(&"set_phase", "ACT")
