class_name OfficeFloorCard
extends Control

## The floor directory's SELECTED FLOOR memo (level_map.md, "Floor card"), laid out in
## office_floor_card.tscn and styled by level_map_theme.tres: "FLOOR 04 · CH 1", the floor's
## name, its status tag, objective, concept, the C1-C4 request line and a note. Each block has
## a line limit and ends in an ellipsis past it. This script only fills the blocks in.

const HUB_TOP_TEXT := "GROUND · ENTRANCE"
const HUB_TITLE := "Lift Lobby"
const HUB_OBJECTIVE := "Each approved floor opens the next."
const NOT_READY_NOTE := "Not ready yet. This floor's cards can't run in the game."
## The request line breaks only after " · ": the space before the dot and the spaces inside a
## segment ("C4 Debug + Main + Explain") are non-breaking.
const NBSP := "\u00a0"
const REQUEST_SEPARATOR := NBSP + "· "
## The Tag child shown for each OfficeFloorNode.Progress.
const TAG_NAMES: Array[StringName] = [&"Locked", &"Open", &"NextUp", &"Approved", &"NotReady"]

@onready var _top: Label = %Number
@onready var _name: Label = %FloorName
@onready var _tag: Control = %Tag
@onready var _objective: Label = %Objective
@onready var _concept: Label = %Concept
@onready var _requests: RichTextLabel = %Requests
@onready var _note: Label = %Note
@onready var _card: PanelContainer = $Card


func _ready() -> void:
	# The root is a plain Control so the tape can overlap the card; it takes the card's height.
	_card.minimum_size_changed.connect(update_minimum_size)


func _get_minimum_size() -> Vector2:
	return _card.get_combined_minimum_size() if _card != null else Vector2.ZERO


static func top_line(number: int) -> String:
	return "Floor %02d · CH %d" % [number, FloorDirectory.chapter_for(number)]


## The guidance line for a state; blocking is the floor to get approved for a locked one.
static func note_for(state: OfficeFloorNode.Progress, blocking: int) -> String:
	match state:
		OfficeFloorNode.Progress.NEXT_UP:
			return "Your next floor."
		OfficeFloorNode.Progress.OPEN:
			return "Open. You can start it any time."
		OfficeFloorNode.Progress.APPROVED:
			return "Approved. You can visit it again."
		OfficeFloorNode.Progress.NOT_READY:
			return NOT_READY_NOTE
	return "Locked until Floor %d is approved." % blocking


static func loading_note(number: int) -> String:
	return "Taking the lift to Floor %d." % number


## Request index's kind on floor number, with the guide's long kinds shortened.
static func request_kind(number: int, index: int) -> String:
	var kinds := FloorDirectory.challenge_kinds_for(number)
	if index < 1 or index > kinds.size():
		return ""
	match kinds[index - 1]:
		"Main request and Explain":
			return "Main + Explain"
		"Debug, Main request, and Explain":
			return "Debug + Main + Explain"
	return kinds[index - 1]


## The note a focused request shows: its first listed kind's description.
static func request_description(kind: String) -> String:
	var first := kind.split(",")[0].split(" and ")[0].strip_edges()
	match first:
		"Guided":
			return "Someone points to where to start. Not to the answer."
		"Act":
			return "Read the request, act, run the code and check."
		"Explain":
			return "After the check, answer a question about what the code did."
		"Debug":
			return "Starts with a wrong result. Find the faulty value."
		"Main request":
			return "The floor's main request."
	return ""


## "C1 Guided · C2 Act · C3 Act · C4 Explain"; the focused request (1-4) is underlined.
static func request_line(number: int, focused: int = 0) -> String:
	var parts := PackedStringArray()
	for index: int in range(1, FloorDirectory.challenge_kinds_for(number).size() + 1):
		var part := "C%d%s%s" % [index, NBSP, request_kind(number, index).replace(" ", NBSP)]
		parts.append("[u]%s[/u]" % part if index == focused else part)
	return REQUEST_SEPARATOR.join(parts)


## Shows a floor. note replaces the state's guidance line when it isn't empty; focused_request
## (1-4) underlines that request and shows its description as the note. extra adds lines under
## the note (a chapter end's).
func show_floor(
	number: int,
	state: OfficeFloorNode.Progress,
	blocking: int,
	note: String = "",
	focused_request: int = 0,
	extra: String = ""
) -> void:
	_set_text(_top, top_line(number))
	_set_text(_name, FloorDirectory.title_for(number))
	_tag.visible = true
	for child: Control in _tag.get_children():
		child.visible = child.name == TAG_NAMES[state]
	_set_text(_objective, FloorDirectory.objective_for(number))
	_set_text(_concept, FloorDirectory.concept_for(number))
	_concept.tooltip_text = "Concept: " + FloorDirectory.concept_for(number)
	_requests.visible = true
	_requests.text = request_line(number, focused_request)
	var shown := note
	if shown.is_empty() and focused_request > 0:
		var kinds := FloorDirectory.challenge_kinds_for(number)
		if focused_request <= kinds.size():
			shown = request_description(kinds[focused_request - 1])
	if shown.is_empty():
		shown = note_for(state, blocking)
	_set_text(_note, shown if extra.is_empty() else shown + "\n" + extra)


## Shows START (the Lift Lobby) with note as its guidance line.
func show_hub(note: String) -> void:
	_set_text(_top, HUB_TOP_TEXT)
	_set_text(_name, HUB_TITLE)
	_tag.visible = false
	_set_text(_objective, HUB_OBJECTIVE)
	_set_text(_concept, "")
	_requests.visible = false
	_set_text(_note, note)


## A block's text, in full as its tooltip; an empty block takes no room.
func _set_text(label: Label, text: String) -> void:
	label.text = text
	label.tooltip_text = text
	label.visible = not text.is_empty()
