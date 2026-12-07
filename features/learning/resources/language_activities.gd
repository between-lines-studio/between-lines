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
			"example_language": "Python",
			"code": "score = 2\nscore += 3\nprint(score)",
			"question": "What value is printed?",
			"answer": "5",
			"trace":
			[
				{"line": 0, "message": "score starts at 2", "variables": {"score": "2"}},
				{"line": 1, "message": "Add 3 to score", "variables": {"score": "5"}},
				{
					"line": 2,
					"message": "Print the current score",
					"variables": {"score": "5", "output": "5"}
				},
			],
		},
		{
			"title": "Follow a condition",
			"example_language": "Python",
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
				{
					"line": 0,
					"message": "temperature starts at 18",
					"variables": {"temperature": "18"}
				},
				{
					"line": 1,
					"message": "18 > 20 is false; skip the if block",
					"variables": {"temperature": "18"}
				},
				{
					"line": 3,
					"message": "Continue into the else branch",
					"variables": {"temperature": "18"}
				},
				{
					"line": 4,
					"message": "Print cool",
					"variables": {"temperature": "18", "output": "cool"}
				},
			],
		},
	],
	JAVASCRIPT_TYPESCRIPT:
	[
		{
			"title": "Update a variable",
			"example_language": "JavaScript",
			"code": "let score = 2;\nscore += 3;\nconsole.log(score);",
			"question": "What value is printed?",
			"answer": "5",
			"trace":
			[
				{"line": 0, "message": "score starts at 2", "variables": {"score": "2"}},
				{"line": 1, "message": "Add 3 to score", "variables": {"score": "5"}},
				{
					"line": 2,
					"message": "Print the current score",
					"variables": {"score": "5", "output": "5"}
				},
			],
		},
		{
			"title": "Follow a condition",
			"example_language": "TypeScript",
			"code":
			(
				"const temperature: number = 18;\n"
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
				{
					"line": 0,
					"message": "temperature starts at 18",
					"variables": {"temperature": "18"}
				},
				{
					"line": 1,
					"message": "18 > 20 is false; skip the if block",
					"variables": {"temperature": "18"}
				},
				{
					"line": 3,
					"message": "Continue into the else branch",
					"variables": {"temperature": "18"}
				},
				{
					"line": 4,
					"message": "Print cool",
					"variables": {"temperature": "18", "output": "cool"}
				},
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
