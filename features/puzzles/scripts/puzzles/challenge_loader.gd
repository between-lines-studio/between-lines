extends RefCounted
## Read-only campaign lookup. Floor, challenge and level IDs are one-based.
## The combined picker ID keeps the existing JS tab working.

const FloorData = preload("res://features/puzzles/scripts/puzzles/floor_data.gd")
const FLOOR_PATH := "res://features/puzzles/resources/puzzles/floors/floor_%02d.tres"
const FLOOR_COUNT := 30
const CHALLENGES_PER_FLOOR := 4
const LEVEL_COUNT := FLOOR_COUNT * CHALLENGES_PER_FLOOR


static func load_level(level_id: int, language_id: String) -> Dictionary:
	if level_id < 1 or level_id > LEVEL_COUNT:
		return {}
	var index := level_id - 1
	return load_challenge(
		floori(float(index) / CHALLENGES_PER_FLOOR) + 1,
		index % CHALLENGES_PER_FLOOR + 1,
		language_id
	)


static func load_challenge(floor_id: int, challenge_id: int, language_id: String) -> Dictionary:
	if floor_id < 1 or floor_id > FLOOR_COUNT:
		return {}
	if challenge_id < 1 or challenge_id > CHALLENGES_PER_FLOOR:
		return {}
	var floor_data := load(FLOOR_PATH % floor_id) as FloorData
	if not floor_data or floor_data.floor_id != floor_id:
		return {}
	var source: FloorData.FloorSnippets
	match language_id:
		"python":
			source = floor_data.python
		"javascript", "javascript_typescript":
			source = floor_data.javascript
		"typescript":
			source = floor_data.typescript
		_:
			return {}
	if not source or source.snippets.size() != CHALLENGES_PER_FLOOR:
		return {}
	if floor_data.challenges.size() != CHALLENGES_PER_FLOOR:
		return {}
	var challenge := floor_data.challenges[challenge_id - 1]
	var code := source.snippets[challenge_id - 1]
	if not challenge or code.strip_edges().is_empty():
		return {}
	return {
		"floor_id": floor_id,
		"challenge_id": challenge_id,
		"level_id": (floor_id - 1) * CHALLENGES_PER_FLOOR + challenge_id,
		"room_name": floor_data.room_name,
		"objective": floor_data.objective,
		"concept": floor_data.concept,
		"mode": challenge.mode,
		"instruction": challenge.instruction,
		"language_id": language_id,
		"code": code,
		"expected": challenge.expected.duplicate(true),
		"before_fix": challenge.before_fix.duplicate(true),
		"correction": challenge.correction,
		"pip_request": challenge.pip_request,
		"pip_right": challenge.pip_right,
		"pip_wrong": challenge.pip_wrong,
		"explain_question": challenge.explain_question,
		"ending": floor_data.ending,
		"requires_extended_interpreter": floor_id > 25,
	}
