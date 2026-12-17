extends SceneTree

## Headless unit tests for WorldCameraZoomRig dynamic Camera3D adapter.

const ZOOM_MODE := CameraZoomSnapshot.ZoomMode

var _failures: Array[String] = []


func _initialize() -> void:
	_test_rig_works_without_camera_node()
	_test_rig_positions_camera_for_follow_and_inspect()
	_test_rig_unbind_stops_receiving_updates()

	if _failures.is_empty():
		print("WorldCameraZoomRig tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_rig_works_without_camera_node() -> void:
	var controller := WorldCameraZoomController.new()
	var rig := WorldCameraZoomRig.new()
	var applied_snapshots: Array[CameraZoomSnapshot] = []
	rig.camera_zoom_applied.connect(
		func(snapshot: CameraZoomSnapshot) -> void: applied_snapshots.append(snapshot)
	)

	_expect(rig.camera == null, "rig must work headlessly with no Camera3D assigned")
	_expect(rig.bind_to_controller(controller), "rig must bind to controller")
	_expect(applied_snapshots.size() == 1, "rig must receive initial snapshot on bind")
	_expect(
		rig.get_last_zoom_snapshot().zoom_mode == ZOOM_MODE.FOLLOW,
		"initial rig snapshot must be FOLLOW"
	)
	rig.free()


func _test_rig_positions_camera_for_follow_and_inspect() -> void:
	var controller := WorldCameraZoomController.new()
	var rig := WorldCameraZoomRig.new()
	var camera := Camera3D.new()
	var anchor := Node3D.new()
	anchor.position = Vector3(1.0, 0.0, 2.0)

	rig.camera = camera
	rig.follow_anchor = anchor
	rig.camera_axis_direction = Vector3(0.0, 0.0, 1.0)
	rig.bind_to_controller(controller)

	var expected_follow := Vector3(1.0, 0.0, 13.5)
	_expect(
		camera.position.is_equal_approx(expected_follow),
		"camera must sit at follow_anchor + axis * distance_current"
	)

	var prop_position := Vector3(3.9, 1.0, -1.9)
	controller.inspect_object(&"variable_board", prop_position, 6.0)
	controller.snap_to_target()
	var expected_inspect := Vector3(3.9, 1.0, 4.1)
	_expect(
		camera.position.is_equal_approx(expected_inspect),
		"camera must re-anchor to focus_target_position in INSPECT_OBJECT mode"
	)

	rig.free()
	camera.free()
	anchor.free()


func _test_rig_unbind_stops_receiving_updates() -> void:
	var controller := WorldCameraZoomController.new()
	var rig := WorldCameraZoomRig.new()
	rig.bind_to_controller(controller)
	rig.unbind_from_controller()

	controller.toggle_overview_mode()
	_expect(
		rig.get_last_zoom_snapshot().zoom_mode == ZOOM_MODE.FOLLOW,
		"unbound rig must not receive subsequent updates"
	)
	rig.free()
