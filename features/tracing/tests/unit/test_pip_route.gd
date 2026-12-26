extends SceneTree

## Headless unit tests for PredictionRoutePlanner shortest-distance ordering.

var _failures: Array[String] = []


func _initialize() -> void:
	_test_empty_and_single_step()
	_test_exact_shortest_order_beats_naive_zigzag()
	_test_greedy_fallback_for_large_step_count()

	if _failures.is_empty():
		print("PredictionRoutePlanner tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_empty_and_single_step() -> void:
	var empty_steps: Array[TraceExecutionStep] = []
	_expect(
		(
			PredictionRoutePlanner
			. order_steps_by_shortest_distance(empty_steps, {}, Vector3.ZERO)
			. is_empty()
		),
		"empty input must return empty output"
	)

	var single: Array[TraceExecutionStep] = [
		TraceExecutionStep.new(0, 1, &"coffee_table", 2),
	]
	var ordered := PredictionRoutePlanner.order_steps_by_shortest_distance(
		single, {&"coffee_table": Vector3(3.0, 0.0, 0.0)}, Vector3.ZERO
	)
	_expect(
		ordered.size() == 1 and ordered[0].object_id == &"coffee_table",
		"single step must be preserved"
	)


func _test_exact_shortest_order_beats_naive_zigzag() -> void:
	# Pip starts at (0, 0, 0). Naive order zigzags: far_right -> near_left -> mid_right.
	var steps: Array[TraceExecutionStep] = [
		TraceExecutionStep.new(0, 1, &"far_right", 1),
		TraceExecutionStep.new(1, 2, &"near_left", 2),
		TraceExecutionStep.new(2, 3, &"mid_right", 3),
	]
	var positions := {
		&"far_right": Vector3(8.0, 0.0, 0.0),
		&"near_left": Vector3(-1.0, 0.0, 0.0),
		&"mid_right": Vector3(3.0, 0.0, 0.0),
	}
	var start := Vector3.ZERO

	var naive_dist := PredictionRoutePlanner.compute_route_distance(steps, positions, start)
	var ordered := PredictionRoutePlanner.order_steps_by_shortest_distance(steps, positions, start)
	var optimal_dist := PredictionRoutePlanner.compute_route_distance(ordered, positions, start)

	_expect(ordered.size() == 3, "all 3 steps must be kept")
	_expect(
		(
			ordered[0].object_id == &"near_left"
			and ordered[1].object_id == &"mid_right"
			and ordered[2].object_id == &"far_right"
		),
		"shortest tour must visit near_left -> mid_right -> far_right"
	)
	_expect(
		optimal_dist < naive_dist,
		(
			"planned route distance (%.2f) must be strictly less than naive (%.2f)"
			% [optimal_dist, naive_dist]
		)
	)


func _test_greedy_fallback_for_large_step_count() -> void:
	var steps: Array[TraceExecutionStep] = []
	var positions: Dictionary = {}
	for i in range(10):
		var obj_id := StringName("obj_%d" % i)
		steps.append(TraceExecutionStep.new(i, i + 1, obj_id, i))
		positions[obj_id] = Vector3(float(10 - i), 0.0, 0.0)

	var ordered := PredictionRoutePlanner.order_steps_by_shortest_distance(
		steps, positions, Vector3.ZERO
	)
	_expect(ordered.size() == 10, "greedy fallback must preserve all 10 steps")
	_expect(
		ordered[0].object_id == &"obj_9",
		"greedy fallback must start with nearest object (obj_9 at x=1)"
	)
