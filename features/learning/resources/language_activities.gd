extends RefCounted

const PYTHON := "python"
const JAVASCRIPT_TYPESCRIPT := "javascript_typescript"

const LANGUAGES := [
	{"id": PYTHON, "label": "Python"},
	{"id": JAVASCRIPT_TYPESCRIPT, "label": "JavaScript/TypeScript"},
]

const ACTIVITIES := {
	PYTHON:
	[
		{
			"title": "Update a variable",
			"code": "score = 2\nscore += 3\nprint(score)",
			"question": "What value is printed?",
			"answer": "5",
			"trace":
			[
				"Start: score = 2",
				"After line 2: score = 5",
				"Line 3 prints 5",
			],
		},
		{
			"title": "Follow a condition",
			"code":
			(
				"temperature = 18\n"
				+ "if temperature > 20:\n"
				+ '    print("warm")\n'
				+ "else:\n"
				+ '    print("cool")'
			),
			"question": "What word is printed?",
			"answer": "cool",
			"trace":
			[
				"Start: temperature = 18",
				"18 > 20 is false, so the if body is skipped",
				"The else branch prints cool",
			],
		},
	],
	JAVASCRIPT_TYPESCRIPT:
	[
		{
			"title": "Update a variable",
			"code": "let score = 2;\nscore += 3;\nconsole.log(score);",
			"question": "What value is printed?",
			"answer": "5",
			"trace":
			[
				"Start: score = 2",
				"After line 2: score = 5",
				"Line 3 prints 5",
			],
		},
		{
			"title": "Follow a condition",
			"code":
			(
				"const temperature = 18;\n"
				+ "if (temperature > 20) {\n"
				+ '    console.log("warm");\n'
				+ "} else {\n"
				+ '    console.log("cool");\n'
				+ "}"
			),
			"question": "What word is printed?",
			"answer": "cool",
			"trace":
			[
				"Start: temperature = 18",
				"18 > 20 is false, so the if body is skipped",
				"The else branch prints cool",
			],
		},
	],
}


static func get_languages() -> Array[Dictionary]:
	var languages: Array[Dictionary] = []
	for language in LANGUAGES:
		languages.append(language.duplicate(true))
	return languages


static func get_language_label(language_id: String) -> String:
	for language in LANGUAGES:
		if language.id == language_id:
			return language.label
	return ""


static func get_activities(language_id: String) -> Array[Dictionary]:
	if not ACTIVITIES.has(language_id):
		return []
	var activities: Array[Dictionary] = []
	for activity in ACTIVITIES[language_id]:
		activities.append(activity.duplicate(true))
	return activities
