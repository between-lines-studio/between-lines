extends SceneTree

## Headless unit tests for WorldCameraZoomController and CameraZoomSnapshot.

const ZOOM_MODE := CameraZoomSnapshot.ZoomMode

var _failures: Array[String] = []


class FakeCameraZoomAdapter:
	extends RefCounted

	var snapshots_received: Array[CameraZoomSnapshot] = []

	func apply_camera_zoom_snapshot(snapshot: CameraZoomSnapshot) -> void:
		snapshots_received.append(snapshot)


func _initialize() -> void:
	_test_initial_state_and_clamping()
	_test_overview_toggle_and_restore()
	_test_manual_zoom_overrides_overview_and_inspect()
	_test_inspect_object_and_exit()
	_test_step_zoom_interpolation_and_snap()
	_test_registry_binding_exits_inspect_on_focus_clear_or_unregister()
	_test_dynamic_adapter_binding_and_unbind()

	if _failures.is_empty():
		print("WorldCameraZoomController tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_initial_state_and_clamping() -> void:
	var controller := WorldCameraZoomController.new()
	var initial := controller.get_zoom_snapshot()
	_expect(initial.zoom_mode == ZOOM_MODE.FOLLOW, "initial mode must be FOLLOW")
	_expect(
		is_equal_approx(initial.distance_current, 11.5), "initial current distance must be 11.5"
	)
	_expect(is_equal_approx(initial.distance_max, 23.5), "max distance must be 23.5")

	var zoomed_in := controller.zoom_by_steps(-20.0)
	_expect(
		is_equal_approx(zoomed_in.distance_target, 5.5),
		"zooming in past min must clamp to distance_min"
	)
	_expect(zoomed_in.is_at_min_zoom(), "snapshot must report is_at_min_zoom at min limit")
	_expect(not zoomed_in.is_at_max_zoom(), "snapshot must not report max zoom at min limit")

	var zoomed_out := controller.zoom_by_steps(50.0)
	_expect(
		is_equal_approx(zoomed_out.distance_target, 23.5),
		"zooming out past max must clamp to distance_max"
	)
	_expect(zoomed_out.is_at_max_zoom(), "snapshot must report is_at_max_zoom at max limit")
	_expect(
		zoomed_out.zoom_mode == ZOOM_MODE.OVERVIEW,
		"zooming out to max limit must auto-switch to OVERVIEW mode"
	)

	var toggled_back := controller.toggle_overview_mode()
	_expect(
		toggled_back.zoom_mode == ZOOM_MODE.FOLLOW,
		"toggling overview after max zoom-out must return to FOLLOW"
	)
	_expect(
		toggled_back.distance_target < 23.5,
		"toggling overview after max zoom-out must zoom back in from overview distance"
	)

	var ratio_check := controller.set_follow_distance(5.5)
	controller.snap_to_target()
	_expect(
		is_equal_approx(controller.get_zoom_snapshot().get_zoom_ratio(), 0.0),
		"zoom ratio at min distance must be 0.0"
	)
	_expect(is_equal_approx(ratio_check.distance_target, 5.5), "follow distance must update")


func _test_overview_toggle_and_restore() -> void:
	var controller := WorldCameraZoomController.new()
	controller.set_follow_distance(14.0)

	var mode_events: Array[Array] = []
	controller.zoom_mode_changed.connect(
		func(prev_mode: int, next_mode: int) -> void: mode_events.append([prev_mode, next_mode])
	)

	var overview := controller.toggle_overview_mode()
	_expect(overview.zoom_mode == ZOOM_MODE.OVERVIEW, "toggle must enter OVERVIEW mode")
	_expect(
		is_equal_approx(overview.distance_target, 23.5), "overview target distance must be 23.5"
	)

	var restored := controller.toggle_overview_mode()
	_expect(restored.zoom_mode == ZOOM_MODE.FOLLOW, "second toggle must restore FOLLOW mode")
	_expect(
		is_equal_approx(restored.distance_target, 14.0),
		"exiting overview must restore previous follow distance"
	)
	_expect(mode_events.size() == 2, "zoom_mode_changed must emit twice")


func _test_manual_zoom_overrides_overview_and_inspect() -> void:
	var controller := WorldCameraZoomController.new()
	controller.set_overview_mode(true)
	var from_overview := controller.zoom_by_steps(-1.0)
	_expect(
		from_overview.zoom_mode == ZOOM_MODE.FOLLOW, "manual zoom from OVERVIEW must exit to FOLLOW"
	)
	_expect(
		is_equal_approx(from_overview.distance_target, 22.0),
		"manual zoom from OVERVIEW must step down from 23.5"
	)

	controller.inspect_object(&"run_console", Vector3(2.6, 0.0, -0.35), 6.5)
	var from_inspect := controller.zoom_by_steps(1.0)
	_expect(
		from_inspect.zoom_mode == ZOOM_MODE.FOLLOW,
		"manual zoom from INSPECT_OBJECT must exit to FOLLOW"
	)
	_expect(
		from_inspect.focus_object_id == &"",
		"exiting INSPECT_OBJECT via manual zoom must clear focus_object_id"
	)


func _test_inspect_object_and_exit() -> void:
	var controller := WorldCameraZoomController.new()
	controller.set_follow_distance(12.5)

	var ignored := controller.inspect_object(&"")
	_expect(ignored.zoom_mode == ZOOM_MODE.FOLLOW, "empty object_id must not enter inspect mode")

	var anchor := Vector3(3.9, 1.0, -1.9)
	var inspecting := controller.inspect_object(&"variable_board", anchor, 6.0)
	_expect(inspecting.zoom_mode == ZOOM_MODE.INSPECT_OBJECT, "must enter INSPECT_OBJECT mode")
	_expect(inspecting.focus_object_id == &"variable_board", "focus_object_id must match")
	_expect(inspecting.focus_target_position == anchor, "focus_target_position must match")
	_expect(is_equal_approx(inspecting.distance_target, 6.0), "inspect distance must apply")

	var exited := controller.exit_inspect_mode()
	_expect(exited.zoom_mode == ZOOM_MODE.FOLLOW, "exit_inspect_mode must return to FOLLOW")
	_expect(
		is_equal_approx(exited.distance_target, 12.5),
		"exit_inspect_mode must restore previous follow distance"
	)
	_expect(exited.focus_object_id == &"", "focus_object_id must be cleared on exit")


func _test_step_zoom_interpolation_and_snap() -> void:
	var controller := WorldCameraZoomController.new()
	controller.set_overview_mode(true)
	var after_step := controller.step_zoom(0.1)
	_expect(
		after_step.distance_current > 11.5 and after_step.distance_current < 23.5,
		"step_zoom must smoothly move current distance toward target"
	)

	var snapped := controller.snap_to_target()
	_expect(
		is_equal_approx(snapped.distance_current, 23.5),
		"snap_to_target must reach target immediately"
	)


func _test_registry_binding_exits_inspect_on_focus_clear_or_unregister() -> void:
	var registry := WorldInteractionRegistry.new()
	registry.register_object(&"run_console", "RUN Console", "Run", "E")
	registry.register_object(&"queue_rail", "Work Queue Rail", "Clip", "E")
	registry.focus_object(&"run_console")

	var controller := WorldCameraZoomController.new()
	controller.bind_interaction_registry(registry, true)
	controller.inspect_object(&"run_console", Vector3(2.6, 0.0, -0.35))
	_expect(
		controller.get_zoom_snapshot().zoom_mode == ZOOM_MODE.INSPECT_OBJECT,
		"controller must be in INSPECT_OBJECT before focus clear"
	)

	# Focusing another object must not abruptly cancel active inspect zoom.
	registry.focus_object(&"queue_rail")
	_expect(
		controller.get_zoom_snapshot().zoom_mode == ZOOM_MODE.INSPECT_OBJECT,
		"focusing another object must keep INSPECT_OBJECT active"
	)
	_expect(
		controller.get_zoom_snapshot().focus_object_id == &"run_console",
		"focusing another object must keep current inspected object_id"
	)

	registry.clear_focus()
	_expect(
		controller.get_zoom_snapshot().zoom_mode == ZOOM_MODE.FOLLOW,
		"clearing focus in registry must auto-exit INSPECT_OBJECT"
	)

	registry.focus_object(&"queue_rail")
	controller.inspect_object(&"queue_rail", Vector3(-1.0, 0.0, -2.3))
	registry.unregister_object(&"queue_rail")
	_expect(
		controller.get_zoom_snapshot().zoom_mode == ZOOM_MODE.FOLLOW,
		"unregistering inspected object must auto-exit INSPECT_OBJECT"
	)
	controller.unbind_interaction_registry()


func _test_dynamic_adapter_binding_and_unbind() -> void:
	var controller := WorldCameraZoomController.new()
	var adapter := FakeCameraZoomAdapter.new()
	_expect(
		not controller.bind_camera_adapter(RefCounted.new()),
		"adapter missing seam method must be rejected"
	)
	_expect(controller.bind_camera_adapter(adapter), "valid adapter must bind")
	_expect(adapter.snapshots_received.size() == 1, "bind must push initial snapshot immediately")

	controller.toggle_overview_mode()
	_expect(adapter.snapshots_received.size() == 2, "adapter must receive mode change snapshot")

	controller.unbind_camera_adapter()
	controller.toggle_overview_mode()
	_expect(adapter.snapshots_received.size() == 2, "unbound adapter must stop receiving updates")
