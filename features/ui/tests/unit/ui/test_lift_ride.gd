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
