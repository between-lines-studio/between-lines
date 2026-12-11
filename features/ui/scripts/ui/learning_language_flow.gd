extends Control

const MAIN_MENU_SCENE := "res://features/ui/scenes/ui/menus/main_menu.tscn"
const PICKER_SCENE = preload("res://features/ui/scenes/ui/menus/language_picker_view.tscn")
const ACTIVITY_SCENE = preload("res://features/ui/scenes/ui/menus/language_activity_view.tscn")
const LanguageActivities = preload("res://features/learning/resources/language_activities.gd")
const LearningSession = preload("res://features/learning/scripts/learning/learning_session.gd")

var _session = LearningSession.new()
var _active_view: Control


func _ready() -> void:
	_show_language_picker()


func _show_language_picker() -> void:
	_clear_active_view()
	_active_view = PICKER_SCENE.instantiate() as Control
	add_child(_active_view)
	_active_view.connect("language_selected", _start_language)
	_active_view.connect("back_requested", _return_to_office)


func _start_language(language_id: String) -> void:
	if not _session.start(language_id):
		return
	_show_activity()


func _show_activity() -> void:
	_clear_active_view()
	_active_view = ACTIVITY_SCENE.instantiate() as Control
	add_child(_active_view)
	_active_view.connect("prediction_submitted", _submit_prediction)
	_active_view.connect("next_requested", _advance_activity)
	_active_view.connect("finish_requested", _finish_session)
	_active_view.connect("restart_requested", _restart_session)
	_active_view.connect("change_language_requested", _show_language_picker)
	_active_view.connect("office_requested", _return_to_office)
	_active_view.call(
		"show_activity",
		_session.current_activity(),
		_session.activity_index(),
		_session.activity_count(),
		LanguageActivities.get_language_label(_session.selected_language)
	)


func _submit_prediction(prediction: String) -> void:
	var result := _session.submit_prediction(prediction)
	if not result.is_empty():
		_active_view.call("show_result", result)


func _advance_activity() -> void:
	if _session.advance():
		_show_activity()


func _finish_session() -> void:
	_active_view.call(
		"show_completion", LanguageActivities.get_language_label(_session.selected_language)
	)


func _restart_session() -> void:
	if _session.start(_session.selected_language):
		_show_activity()


func _return_to_office() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _clear_active_view() -> void:
	if is_instance_valid(_active_view):
		remove_child(_active_view)
		_active_view.queue_free()
	_active_view = null
