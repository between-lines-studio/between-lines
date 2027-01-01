@tool
extends Resource
## Each Explain question names a fragment of its statement shared by the language tabs.
## Repeated statements specify which match to use, counting from one.

@export var questions: Dictionary = {}:
	set(value):
		questions = value
		emit_changed()

var _tokens := RegEx.create_from_string(r"""//|"[^"]*"|'[^']*'|[\w$]+|\S""")


func first_level() -> int:
	return 0 if questions.is_empty() else questions.keys().front()


func for_challenge(data: Dictionary) -> Dictionary:
	if data.is_empty() or not data.mode.contains("Explain") or not questions.has(data.level_id):
		return {}
	var language: String = data.language_id
	if language == "javascript_typescript":
		language = "javascript"
	var content: Dictionary = questions[data.level_id]
	var source: PackedStringArray = data.code.split("\n")
	var line := find_line(source, content)
	if line == 0:
		push_warning(
			"Missing or ambiguous Explain target for level %d (%s)" % [data.level_id, language]
		)
		return {}
	var question := content.duplicate(true)
	question.erase("target")
	question.erase("occurrence")
	question.level_id = data.level_id
	question.language_id = language
	question.line = line
	question.source = source[line - 1].strip_edges()
	return question


func find_line(source: PackedStringArray, content: Dictionary) -> int:
	var target := _statement(content.get("target", ""))
	var occurrence: int = content.get("occurrence", 1)
	if target.is_empty() or occurrence < 1:
		return 0
	var matches := 0
	var line := 0
	for i in source.size():
		if not _statement(source[i]).contains(target):
			continue
		matches += 1
		if matches == occurrence:
			line = i + 1
		elif not content.has("occurrence"):
			return 0
	return line


## Match whole tokens so spacing can change and "for" never matches "forms".
func _statement(code: String) -> String:
	var tokens := PackedStringArray()
	for part in _tokens.search_all(code):
		var token := part.get_string()
		if token in ["#", "//"]:
			break
		tokens.append(token)
	if tokens.is_empty():
		return ""
	return " " + " ".join(tokens) + " "
