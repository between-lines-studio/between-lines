extends GutTest

## The lift ride between the floor directory and a floor (docs/ux/level_map.md, "Lift ride"):
## skip goes to the hand-off, Back cancels with no entry, reduce_motion cuts to the arrival,
## and the ride plays silent when the cue files are missing.

const RIDE_SCENE := preload("res://features/world/scenes/office/lift_ride.tscn")

var _ride: LiftRide


func before_each() -> void:
	_ride = RIDE_SCENE.instantiate() as LiftRide
	add_child_autofree(_ride)


func test_indicator_values_follow_the_spec() -> void:
	assert_eq(LiftRide.indicator_values(3), PackedStringArray(["G", "1", "2", "3"]))
	assert_eq(
		LiftRide.indicator_values(24),
		PackedStringArray(["G", "3", "6", "10", "13", "17", "20", "24"])
	)
	assert_eq(LiftRide.indicator_values(25), PackedStringArray(["G", "B1"]))
	assert_true(LiftRide.goes_down(25))
	assert_false(LiftRide.goes_down(24))


func test_ride_has_both_car_leaves_and_both_landing_doors() -> void:
	assert_true(_ride.door_count() >= 4, "car leaves and landing doors move together")


func test_skip_emits_skipped_and_stops_the_ride() -> void:
	watch_signals(_ride)
	_ride.play(12, false)
	assert_true(_ride.is_playing())
	_ride.skip()
	assert_signal_emitted(_ride, "ride_skipped")
	assert_signal_not_emitted(_ride, "ride_cancelled")
	assert_false(_ride.is_playing())


func test_cancel_emits_cancelled_and_never_finishes() -> void:
	watch_signals(_ride)
	_ride.play(12, false)
	_ride.cancel()
	assert_signal_emitted(_ride, "ride_cancelled")
	assert_false(_ride.is_playing())
	await wait_seconds(0.3)
	assert_signal_not_emitted(_ride, "ride_finished")
	assert_signal_not_emitted(_ride, "ride_skipped")


func test_skip_or_cancel_when_idle_does_nothing() -> void:
	watch_signals(_ride)
	_ride.skip()
	_ride.cancel()
	assert_signal_not_emitted(_ride, "ride_skipped")
	assert_signal_not_emitted(_ride, "ride_cancelled")


func test_full_ride_starts_at_ground_with_the_arrow_off() -> void:
	_ride.play(4, false)
	assert_eq(_ride.indicator_text(), "G")
	assert_eq(_ride.lit_arrow(), 0)


func test_reduce_motion_cuts_to_the_arrival_and_finishes() -> void:
	watch_signals(_ride)
	_ride.play(4, true)
	assert_eq(_ride.indicator_text(), "4", "the indicator is already on the target")
	assert_eq(_ride.lit_arrow(), 0)
	await wait_for_signal(_ride.ride_finished, 2.0)
	assert_signal_emitted(_ride, "ride_finished")


func test_plate_copy() -> void:
	assert_eq(OfficeLiftRideHost.live_line(12), "Taking the lift to Floor 12.")
	assert_eq(OfficeLiftRideHost.skip_line(false), "Press Enter or click to skip.")
	assert_eq(OfficeLiftRideHost.skip_line(true), "Press (A) to skip.")
	assert_eq(OfficeLiftRideHost.back_line(false), "Esc goes back to the map.")
	assert_eq(OfficeLiftRideHost.back_line(true), "(B) goes back to the map.")
	assert_eq(
		LiftRide.accessible_name_for(12),
		"Lift ride to Floor 12, %s." % FloorDirectory.title_for(12)
	)


func test_host_skip_hands_off_and_cancel_drops_the_entry() -> void:
	var host := OfficeLiftRideHost.new()
	add_child_autofree(host)
	watch_signals(host)
	host.start(4, true, false, false)
	host.cancel()
	await wait_for_signal(host.cancelled, 1.0)
	assert_signal_emitted_with_parameters(host, "cancelled", [4])
	assert_signal_not_emitted(host, "handed_off")
	host.start(4, true, false, false)
	host.skip()
	await wait_for_signal(host.handed_off, 1.0)
	assert_signal_emitted(host, "handed_off")


func test_camera_rests_pitched_up_and_reduce_motion_never_tilts() -> void:
	_ride.play(4, false)
	assert_almost_eq(_ride.camera_pitch(), LiftRide.REST_PITCH_DEGREES, 0.01)
	_ride.cancel()
	_ride.play(4, true)
	await wait_for_signal(_ride.ride_finished, 2.0)
	assert_almost_eq(_ride.camera_pitch(), LiftRide.REST_PITCH_DEGREES, 0.01, "no tilt")


func test_outside_view_rises_for_floors_and_sinks_for_the_basement() -> void:
	assert_eq(LiftRide.outside_height_for(1), LiftRide.FLOOR_HEIGHT)
	assert_true(LiftRide.outside_height_for(24) > LiftRide.outside_height_for(1))
	assert_true(LiftRide.outside_height_for(25) < 0.0, "B1 is below the street")


func test_window_replaces_the_car_side_wall() -> void:
	for wall_name: StringName in LiftRide.WALLS_REPLACED_BY_WINDOW:
		var wall := _ride.find_child(String(wall_name), true, false) as Node3D
		assert_not_null(wall)
		assert_false(wall.visible, "%s hidden behind the window" % wall_name)
	assert_not_null(_ride.find_child("Window_Glass", true, false))


func test_outside_view_ends_at_the_target_floor() -> void:
	_ride.play(12, false)
	assert_almost_eq(_ride.outside_height(), 0.0, 0.01, "starts at the street")
	await wait_for_signal(_ride.ride_finished, 5.0)
	assert_almost_eq(_ride.outside_height(), LiftRide.outside_height_for(12), 0.01)
	_ride.play(25, true)
	assert_almost_eq(_ride.outside_height(), LiftRide.outside_height_for(25), 0.01, "no slide")


func test_panel_has_a_numbered_button_for_every_floor() -> void:
	assert_eq(_ride.button_count(), FloorDirectory.count() + 1, "floors 1-30 with B1, plus G")
	for text: String in ["G", "B1", "1", "24", "26", "30"]:
		var label := _ride.find_child("ButtonText" + text, true, false) as Label3D
		assert_not_null(label, "button %s" % text)
		assert_eq(label.text, text)


func test_target_button_lights_until_arrival() -> void:
	assert_eq(_ride.lit_button(), "")
	_ride.play(12, false)
	assert_eq(_ride.lit_button(), "12")
	await wait_for_signal(_ride.ride_finished, 5.0)
	assert_eq(_ride.lit_button(), "", "goes out on arrival")
	_ride.play(25, false)
	assert_eq(_ride.lit_button(), "B1")
