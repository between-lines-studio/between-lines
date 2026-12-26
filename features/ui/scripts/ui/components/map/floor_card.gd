class_name FloorCard
extends PanelContainer

## The SELECTED FLOOR card. It shows the chosen floor's name, state, objective, concept and
## challenges, all read from the floor's own file through FloorDirectory.

const NOT_READY_NOTE := "Not ready yet. This floor's cards can't run in the game."
const NOTES: Dictionary[FloorStop.State, String] = {
	FloorStop.State.OPEN: "Open. You can start it any time.",
	FloorStop.State.NEXT_UP: "Your next floor.",
	FloorStop.State.APPROVED: "Approved. You can visit it again.",
	FloorStop.State.NOT_READY: NOT_READY_NOTE,
}

@onready var _number: Label = %Number
@onready var _title: Label = %Title
@onready var _tag: Button = %Tag
@onready var _objective: Label = %Objective
@onready var _concept: Label = %Concept
@onready var _challenges: Label = %Challenges
@onready var _note: Label = %Note


## blocking_floor is the floor that must be approved first, for a locked one. challenge is
## 1 to 4 to show that challenge's instruction, or 0 for the floor's own note.
func show_floor(stop: FloorStop, blocking_floor: int, challenge: int) -> void:
	var number := stop.floor_number
	var style := FloorStop.STYLE_NAMES[stop.state]
	_number.text = "Floor %02d" % number
	_title.text = FloorDirectory.title_for(number)
	_tag.theme_type_variation = "Tag" + style
	_tag.text = style.capitalize().to_upper()
	_objective.text = FloorDirectory.objective_for(number)
	# A challenge's own instruction takes the objective's place, so the card stays short.
	_objective.visible = challenge == 0
	_concept.text = FloorDirectory.concept_for(number)
	_challenges.text = _challenge_line(number)
	if challenge > 0:
		_number.text += " · C%d" % challenge
		_note.text = FloorDirectory.challenge_instruction(number, challenge)
	elif stop.state == FloorStop.State.LOCKED:
		_note.text = "Locked until Floor %d is approved." % blocking_floor
	else:
		_note.text = NOTES[stop.state]


func show_note(text: String) -> void:
	_note.text = text


## "C1 Guided · C2 Act · C3 Act · C4 Main + Explain"
static func _challenge_line(floor_number: int) -> String:
	var parts := PackedStringArray()
	for kind: String in FloorDirectory.challenge_kinds_for(floor_number):
		var short := kind.replace("Main request", "Main").replace(", and ", " + ")
		short = short.replace(", ", " + ").replace(" and ", " + ")
		parts.append("C%d %s" % [parts.size() + 1, short])
	return " · ".join(parts)
