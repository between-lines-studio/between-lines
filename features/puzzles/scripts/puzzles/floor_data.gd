extends Resource
## Room metadata is shared by all four challenges.

const ChallengeData = preload("res://features/puzzles/scripts/puzzles/challenge_data.gd")
const FloorSnippets = preload("res://features/puzzles/scripts/puzzles/floor_snippets.gd")

@export var floor_id: int
@export var room_name: String
@export var objective: String
@export var concept: String
@export var challenges: Array[ChallengeData] = []
@export var python: FloorSnippets
@export var javascript: FloorSnippets
@export var typescript: FloorSnippets
## Pip's closing line once the last challenge is done.
@export_multiline var ending: String
