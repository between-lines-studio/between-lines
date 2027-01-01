class_name FloorCard
extends PanelContainer

## The SELECTED FLOOR card: the chosen floor or level, its state, what it teaches and what to do.
## A level's task comes from level_tasks.tres, the rest from the floor's own file.

const FOG_TITLE := "Not reached yet"
const NOT_READY_NOTE := "Not ready yet. This floor's cards can't run in the game."

@export var level_tasks: LevelTasks

@onready var _number: Label = %Number
@onready var _level: Label = %Level
@onready var _title: Label = %Title
@onready var _tag: Button = %Tag
@onready var _concept: Label = %Concept
@onready var _task: Label = %Task
@onready var _note: Label = %Note
@onready var _topic_line: Panel = %TopicLine


## blocking_floor is the floor that must be approved first, for a locked one. challenge is
## 1 to 4 to show that level's task, or 0 for the floor's own.
func show_floor(stop: FloorStop, blocking_floor: int, challenge: int) -> void:
	var number := stop.floor_number
	var state := stop.state_of(challenge)
	var style := FloorStop.STYLE_NAMES[state]
	_topic_line.self_modulate = stop.topic_color
	_number.text = "Floor %02d" % number
	_level.text = "Level %d" % stop.level_number(challenge) if challenge > 0 else ""
	_title.text = FOG_TITLE if stop.is_fogged else FloorDirectory.title_for(number)
	_concept.visible = not stop.is_fogged
	_task.visible = not stop.is_fogged and state != FloorStop.State.NOT_READY
	_tag.theme_type_variation = "Tag" + style
	_tag.text = style.capitalize().to_upper()
	_concept.text = _first_sentence(FloorDirectory.concept_for(number))
	if challenge > 0:
		_task.text = level_tasks.task_for(stop.level_number(challenge))
	else:
		_task.text = _first_sentence(FloorDirectory.objective_for(number))
	# The note only says why a floor can't be entered. The tag covers the other states.
	if state == FloorStop.State.NOT_READY:
		show_note(NOT_READY_NOTE)
	elif blocking_floor > 0:
		show_note("Locked until Floor %d is approved." % blocking_floor)
	elif state == FloorStop.State.LOCKED:
		show_note("Locked until Level %d is approved." % (stop.level_number(challenge) - 1))
	else:
		show_note("")


func show_note(text: String) -> void:
	_note.text = text
	_note.visible = text != ""


static func _first_sentence(text: String) -> String:
	return text.get_slice(". ", 0).trim_suffix(".") + "."
