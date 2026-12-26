class_name PredictionRoutePlanner
extends RefCounted

## Orders trace execution steps so Pip retraces predicted world objects with
## the minimum horizontal (XZ) travel distance from Pip's starting position.

const EXACT_SEARCH_LIMIT := 8


static func order_steps_by_shortest_distance(
	steps: Array[TraceExecutionStep], object_positions: Dictionary, start_position: Vector3
) -> Array[TraceExecutionStep]:
	if steps.size() <= 1:
		return steps.duplicate()

	var points: Array[Vector2] = []
	for step in steps:
		points.append(_resolve_xz(step, object_positions, start_position))

	var start_xz := Vector2(start_position.x, start_position.z)
	var best_indices: Array[int] = (
		_solve_exact_shortest_order(points, start_xz)
		if steps.size() <= EXACT_SEARCH_LIMIT
		else _solve_greedy_order(points, start_xz)
	)

	var ordered: Array[TraceExecutionStep] = []
	for idx in best_indices:
		ordered.append(steps[idx])
	return ordered


static func compute_route_distance(
	steps: Array[TraceExecutionStep], object_positions: Dictionary, start_position: Vector3
) -> float:
	var total := 0.0
	var current_xz := Vector2(start_position.x, start_position.z)
	for step in steps:
		var next_xz := _resolve_xz(step, object_positions, start_position)
		total += current_xz.distance_to(next_xz)
		current_xz = next_xz
	return total


static func _resolve_xz(
	step: TraceExecutionStep, object_positions: Dictionary, fallback: Vector3
) -> Vector2:
	if step != null and object_positions.has(step.object_id):
		var pos: Vector3 = object_positions[step.object_id]
		return Vector2(pos.x, pos.z)
	return Vector2(fallback.x, fallback.z)


static func _solve_exact_shortest_order(points: Array[Vector2], start_xz: Vector2) -> Array[int]:
	var count := points.size()
	var used: Array[bool] = []
	used.resize(count)
	used.fill(false)

	var current_path: Array[int] = []
	var state := {"best_distance": INF, "best_path": []}
	_search_permutations(points, start_xz, used, current_path, 0.0, state)

	var result: Array[int] = []
	for idx in state["best_path"]:
		result.append(int(idx))
	return result


static func _search_permutations(
	points: Array[Vector2],
	current_xz: Vector2,
	used: Array[bool],
	current_path: Array[int],
	distance_so_far: float,
	state: Dictionary
) -> void:
	if distance_so_far >= float(state["best_distance"]):
		return
	if current_path.size() == points.size():
		state["best_distance"] = distance_so_far
		state["best_path"] = current_path.duplicate()
		return

	for i in points.size():
		if used[i]:
			continue
		used[i] = true
		current_path.append(i)
		_search_permutations(
			points,
			points[i],
			used,
			current_path,
			distance_so_far + current_xz.distance_to(points[i]),
			state
		)
		current_path.pop_back()
		used[i] = false


static func _solve_greedy_order(points: Array[Vector2], start_xz: Vector2) -> Array[int]:
	var remaining: Array[int] = []
	for i in points.size():
		remaining.append(i)

	var order: Array[int] = []
	var current_xz := start_xz
	while not remaining.is_empty():
		var best_pos := 0
		var best_dist := INF
		for j in remaining.size():
			var candidate_dist := current_xz.distance_to(points[remaining[j]])
			if candidate_dist < best_dist:
				best_dist = candidate_dist
				best_pos = j
		var chosen := remaining[best_pos]
		remaining.remove_at(best_pos)
		order.append(chosen)
		current_xz = points[chosen]
	return order
