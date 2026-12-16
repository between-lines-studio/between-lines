extends RefCounted

const LanguageActivities = preload("res://features/learning/resources/language_activities.gd")

var selected_language: String = ""
var _activities: Array[Dictionary] = []
var _activity_index := 0
var _has_submitted := false


func start(language_id: String) -> bool:
	var activities := LanguageActivities.get_activities(language_id)
	if activities.is_empty():
		return false
	selected_language = language_id
	_activities = activities
	_activity_index = 0
	_has_submitted = false
	return true


func current_activity() -> Dictionary:
	if _activity_index >= _activities.size():
		return {}
	return _activities[_activity_index].duplicate(true)


func activity_index() -> int:
	return _activity_index


func activity_count() -> int:
	return _activities.size()


func submit_prediction(prediction: String) -> Dictionary:
	var activity := current_activity()
	if activity.is_empty():
		return {}
	_has_submitted = true
	return {
		"is_correct": prediction.strip_edges().to_lower() == str(activity.answer).to_lower(),
		"trace": activity.trace.duplicate(true),
		"answer": activity.answer,
	}


func advance() -> bool:
	if not _has_submitted or _activity_index + 1 >= _activities.size():
		return false
	_activity_index += 1
	_has_submitted = false
	return true


func is_complete() -> bool:
	return not _activities.is_empty() and _activity_index == _activities.size() - 1
