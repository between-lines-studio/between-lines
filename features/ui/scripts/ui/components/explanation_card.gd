@tool
extends PanelContainer
## Preview a campaign question in the Inspector. Only runtime submissions create responses.

signal continued(response: Dictionary)

const Loader = preload("res://features/puzzles/scripts/puzzles/challenge_loader.gd")
const Catalog = preload("res://features/learning/resources/line_explanations.tres")
const ExplanationSession = preload(
	"res://features/learning/scripts/learning/explanation_session.gd"
)
const LANGUAGES := {"python": "Python", "javascript": "JavaScript", "typescript": "TypeScript"}

@export_group("Editor Preview", "preview_")
@export var preview_level: int = Catalog.first_level():
	set(value):
		preview_level = value
		_preview()
@export_enum("Python", "JavaScript", "TypeScript") var preview_language := "Python":
	set(value):
		preview_language = value
		_preview()
@export_enum("Question", "Correct", "Incorrect") var preview_state := "Question":
	set(value):
		preview_state = value
		_preview()

var _session: ExplanationSession


func _validate_property(property: Dictionary) -> void:
	if Engine.is_editor_hint() and property.name == "preview_level":
		var levels := PackedStringArray()
		for level: int in Catalog.questions:
			var data := Loader.load_level(level, preview_language.to_lower())
			if not data.is_empty():
				levels.append(
					"Floor %d · Challenge %d:%d" % [data.floor_id, data.challenge_id, level]
				)
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(levels)


func _ready() -> void:
	%Result.theme_changed.connect(_refresh_stamp)
	if Engine.is_editor_hint():
		Catalog.changed.connect(_preview)
		_preview()
		return
	hide()
	_session = ExplanationSession.new()
	%Choices.submitted.connect(_submit)
	%Continue.pressed.connect(_continue)


func present(question: Dictionary) -> void:
	if not Engine.is_editor_hint():
		_session.start(question)
	%Continue.hide()
	%Result.hide()
	if question.is_empty():
		hide()
		return
	%Language.text = LANGUAGES[question.language_id]
	%LineNumber.text = "LINE %d" % question.line
	%Source.text = question.source
	%Prompt.text = question.prompt
	show()
	%Choices.present(question.choices)


func _submit(choice_id: String) -> void:
	var result := _session.submit_explanation(choice_id)
	if not result.is_empty():
		_show_result(result.correct_id, choice_id, result.meaning, result.misconception)
		%Continue.grab_focus()


func _show_result(correct: String, chosen: String, meaning: String, misconception: String) -> void:
	%Choices.show_result(correct, chosen)
	if chosen == correct:
		%Result.theme_type_variation = &"ExplainCorrect"
		%Feedback.text = "Correct! " + meaning
	else:
		%Result.theme_type_variation = &"ExplainIncorrect"
		%Feedback.text = "Incorrect. %s %s" % [misconception, meaning]
	%Result.show()
	_refresh_stamp()
	%Continue.show()


func _refresh_stamp() -> void:
	if %Result.visible:
		%Stamp.texture = %Result.get_theme_icon(&"stamp")


func _continue() -> void:
	if not _session.response.is_empty():
		continued.emit(_session.response.duplicate())


func _preview() -> void:
	if not Engine.is_editor_hint() or not is_node_ready():
		return
	var data := Loader.load_level(preview_level, preview_language.to_lower())
	var question := Catalog.for_challenge(data)
	present(question)
	if not question.is_empty() and preview_state != "Question":
		var chosen: String = question.correct_id
		if preview_state == "Incorrect":
			for id: String in question.choices:
				if id != question.correct_id:
					chosen = id
					break
		var reason: String = question.choices[chosen].get("misconception", "")
		_show_result(question.correct_id, chosen, question.meaning, reason)
	if not get_parent() is Container:
		reset_size.call_deferred()


## Keep the editor's sample text and feedback out of the saved scene.
func _notification(what: int) -> void:
	if not is_node_ready() or not Engine.is_editor_hint():
		return
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		for label in [%Language, %LineNumber, %Source, %Prompt, %Feedback]:
			label.text = ""
		%Result.hide()
		%Result.theme_type_variation = &"ExplainCorrect"
		%Stamp.texture = null
		%Submit.show()
		%Continue.hide()
	elif what == NOTIFICATION_EDITOR_POST_SAVE:
		_preview.call_deferred()
