class_name CodeSnippet
extends Resource

## Data contract consumed by CodeSnippetViewer.

@export var title: String = "Untitled snippet"
@export var language: String = "gdscript"
@export_multiline var code: String = ""
@export_file("*.txt") var code_path: String = ""
@export var initial_variables: Array[CodeVariable] = []
@export var control_flow: Array[ControlFlowNode] = []


func get_code() -> String:
	if code_path.is_empty():
		return code

	var file := FileAccess.open(code_path, FileAccess.READ)
	if file == null:
		push_error("Could not open code snippet file '%s'." % code_path)
		return ""
	return file.get_as_text()
