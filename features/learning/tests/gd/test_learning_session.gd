extends SceneTree

const LanguageActivities = preload("res://features/learning/resources/language_activities.gd")
const LearningSession = preload("res://features/learning/scripts/learning/learning_session.gd")


func _initialize() -> void:
	_test_language_options_and_content()
	_test_python_session()
	_test_javascript_session()
	print("Learning session tests: PASS")
	quit(0)


func _test_language_options_and_content() -> void:
	var languages := LanguageActivities.get_languages()
	assert(languages.size() == 2)
	assert(languages[0].label == "Python")
	assert(languages[1].label == "JavaScript/TypeScript")
	assert(LanguageActivities.get_activities(LanguageActivities.PYTHON).size() == 2)
	assert(LanguageActivities.get_activities(LanguageActivities.JAVASCRIPT_TYPESCRIPT).size() == 2)
	assert(LanguageActivities.get_activities("unsupported").is_empty())
	var js_ts_activities := LanguageActivities.get_activities(
		LanguageActivities.JAVASCRIPT_TYPESCRIPT
	)
	assert(js_ts_activities[0].example_language == "JavaScript")
	assert("console.log(score)" in js_ts_activities[0].code)
	assert(js_ts_activities[1].example_language == "TypeScript")
	assert("temperature: number" in js_ts_activities[1].code)


func _test_python_session() -> void:
	var session = LearningSession.new()
	assert(session.start(LanguageActivities.PYTHON))
	assert("print(score)" in session.current_activity().code)
	assert(not session.advance())
	var first_result := session.submit_prediction("5")
	assert(first_result.is_correct)
	assert(first_result.trace.size() == 3)
	assert(first_result.trace[1].variables.score == "5")
	assert(first_result.trace[2].variables.output == "5")
	assert(session.advance())
	assert(session.selected_language == LanguageActivities.PYTHON)
	assert('print("cool")' in session.current_activity().code)
	assert(session.submit_prediction("warm").is_correct == false)
	assert(session.is_complete())
	assert(not session.advance())


func _test_javascript_session() -> void:
	var session = LearningSession.new()
	assert(session.start(LanguageActivities.JAVASCRIPT_TYPESCRIPT))
	assert("console.log(score)" in session.current_activity().code)
	assert(session.submit_prediction("5").is_correct)
	assert(session.advance())
	assert(session.selected_language == LanguageActivities.JAVASCRIPT_TYPESCRIPT)
	assert('console.log("cool")' in session.current_activity().code)
	assert(session.submit_prediction("cool").is_correct)
