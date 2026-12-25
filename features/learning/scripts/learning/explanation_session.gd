extends RefCounted
## One response per visit to an Explain challenge. The host owns progression.

var response: Dictionary = {}
var _question: Dictionary = {}


func start(question: Dictionary) -> void:
	_question = question
	response = {}


func submit_explanation(choice_id: String) -> Dictionary:
	if _question.is_empty() or not response.is_empty():
		return {}
	var choices: Dictionary = _question.choices
	if not choices.has(choice_id):
		return {}
	response = {
		"level_id": _question.level_id,
		"language_id": _question.language_id,
		"line": _question.line,
		"choice_id": choice_id,
		"is_correct": choice_id == _question.correct_id,
		"correct_id": _question.correct_id,
		"meaning": _question.meaning,
		"misconception": choices[choice_id].get("misconception", ""),
	}
	return response.duplicate()
